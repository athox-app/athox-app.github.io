-- Cuentas y liga de Athox. Pegar entero en Supabase > SQL Editor > Run.

create table if not exists public.saves (
  user_id uuid primary key references auth.users on delete cascade,
  data jsonb not null,
  updated_at timestamptz not null default now(),
  check (pg_column_size(data) < 1000000)
);

create table if not exists public.players (
  id uuid primary key references auth.users on delete cascade,
  code text not null unique default upper(substr(md5(random()::text), 1, 8)),
  name text not null default '' check (char_length(name) <= 24),
  week text not null default '',
  week_xp int not null default 0 check (week_xp between 0 and 20000),
  form real not null default 0 check (form between 0 and 1),
  look jsonb not null default '{}'
);

create table if not exists public.friends (
  user_id uuid not null references auth.users on delete cascade,
  friend_id uuid not null references auth.users on delete cascade,
  primary key (user_id, friend_id)
);

alter table public.saves enable row level security;
alter table public.players enable row level security;
alter table public.friends enable row level security;

drop policy if exists "mi copia" on public.saves;
create policy "mi copia" on public.saves for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "mis amigos" on public.friends;
create policy "mis amigos" on public.friends for select to authenticated
  using (user_id = auth.uid());

drop policy if exists "ver ficha" on public.players;
create policy "ver ficha" on public.players for select to authenticated
  using (id = auth.uid() or exists (
    select 1 from public.friends f
    where f.user_id = auth.uid() and f.friend_id = players.id));
drop policy if exists "crear ficha" on public.players;
create policy "crear ficha" on public.players for insert to authenticated
  with check (id = auth.uid());
drop policy if exists "cambiar ficha" on public.players;
create policy "cambiar ficha" on public.players for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid());

grant select, insert, update, delete on public.saves to authenticated;
grant select, insert, update on public.players to authenticated;
grant select on public.friends to authenticated;

create or replace function public.add_friend(friend_code text)
returns boolean language plpgsql security definer set search_path = '' as $$
declare other uuid;
begin
  if auth.uid() is null then return false; end if;
  select id into other from public.players where code = upper(friend_code);
  if other is null or other = auth.uid() then return false; end if;
  insert into public.friends values (auth.uid(), other), (other, auth.uid())
    on conflict do nothing;
  return true;
end $$;

create or replace function public.delete_me()
returns void language sql security definer set search_path = '' as $$
  delete from auth.users where id = auth.uid();
$$;

revoke all on function public.add_friend(text) from public, anon;
revoke all on function public.delete_me() from public, anon;
grant execute on function public.add_friend(text) to authenticated;
grant execute on function public.delete_me() to authenticated;

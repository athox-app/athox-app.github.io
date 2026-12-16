-- Tabla de opiniones de la web de Athox. Ejecutar en el SQL editor de Supabase.
create table if not exists public.feedback (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  answers jsonb not null default '{}'::jsonb,
  idea text check (char_length(idea) <= 1500),
  email text check (char_length(email) <= 200),
  check (pg_column_size(answers) < 4000)
);

alter table public.feedback enable row level security;

-- Cualquiera puede ENVIAR; nadie puede leer con la anon key (se lee desde el panel).
create policy "anon can insert feedback" on public.feedback
  for insert to anon with check (true);

grant insert on public.feedback to anon;

import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import '../missions/domain/mission.dart';
import '../progress/domain/extras.dart';
import '../progress/domain/game.dart';
import '../../core/character.dart';

/// Cuenta y liga sobre Supabase. La clave publishable es pública por diseño:
/// la seguridad la ponen las políticas de supabase/accounts.sql.
const _url = 'https://wtrzxqxofkltrwzsmbzh.supabase.co';
const _key = 'sb_publishable_D96fzAYEpPVBsLddy8pjUg_B1ruwdtO';

class CloudError implements Exception {
  const CloudError(this.message);
  final String message;
  @override
  String toString() => message;
}

class Player {
  const Player(
    this.id,
    this.name,
    this.code,
    this.weekXp,
    this.form,
    this.look,
  );
  final String id, name, code;
  final int weekXp;
  final double form;
  final Map<String, String> look;
}

class Duel {
  const Duel(this.rival, this.week, this.mine, this.theirs);
  final String rival, week;
  final int mine, theirs;
}

class Cloud {
  Cloud(this.box, [http.Client? client]) : _http = client ?? http.Client();
  final Box<String> box;
  final http.Client _http;
  Future<void> _queue = Future.value();

  Map<String, dynamic>? get _session {
    final raw = box.get('session');
    return raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
  }

  String? get email => _session?['email'] as String?;
  String? get userId => _session?['id'] as String?;
  bool get signedIn => _session != null;

  /// Falso hasta decidir qué copia manda, para no pisar la de internet.
  bool get linked => _session?['linked'] == true;

  Future<void> _store(Map<String, dynamic> session) =>
      box.put('session', jsonEncode(session));
  Future<void> markLinked() async {
    final session = _session;
    if (session != null) await _store({...session, 'linked': true});
  }

  Future<void> signOut() => box.delete('session');

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    String? token,
    Map<String, String> extra = const {},
  }) async {
    final request = http.Request(method, Uri.parse('$_url$path'))
      ..headers.addAll({
        'apikey': _key,
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
        ...extra,
      });
    if (body != null) request.body = jsonEncode(body);
    final http.Response response;
    try {
      response = await http.Response.fromStream(
        await _http.send(request).timeout(const Duration(seconds: 15)),
      );
    } catch (_) {
      throw const CloudError('Sin conexión. Inténtalo de nuevo.');
    }
    final text = utf8.decode(response.bodyBytes);
    if (response.statusCode >= 400) {
      throw CloudError(switch (response.statusCode) {
        429 => 'Demasiados intentos. Espera unos minutos.',
        401 || 403 => 'El código no vale o la sesión ha caducado.',
        404 => 'El servidor aún no está preparado.',
        _ when path.startsWith('/auth/v1/otp') =>
          'No se ha podido enviar el correo.',
        _ => 'Algo ha fallado (${response.statusCode}).',
      });
    }
    return text.isEmpty ? null : jsonDecode(text);
  }

  Future<void> sendCode(String email) => _send(
    'POST',
    '/auth/v1/otp',
    body: {'email': email, 'create_user': true},
  );

  Future<void> verify(String email, String code) async {
    final data = await _send(
      'POST',
      '/auth/v1/verify',
      body: {'type': 'email', 'email': email, 'token': code},
    );
    await _keep(data as Map<String, dynamic>, false);
  }

  Future<void> _keep(Map<String, dynamic> data, bool linked) => _store({
    'access': data['access_token'],
    'refresh': data['refresh_token'],
    'until':
        DateTime.now().millisecondsSinceEpoch +
        ((data['expires_in'] as int) - 60) * 1000,
    'id': (data['user'] as Map)['id'],
    'email': (data['user'] as Map)['email'],
    'linked': linked,
  });

  Future<String> _token() async {
    var session = _session;
    if (session == null) throw const CloudError('Inicia sesión primero.');
    if (DateTime.now().millisecondsSinceEpoch >= (session['until'] as int)) {
      final data = await _send(
        'POST',
        '/auth/v1/token?grant_type=refresh_token',
        body: {'refresh_token': session['refresh']},
      );
      await _keep(data as Map<String, dynamic>, linked);
      session = _session!;
    }
    return session['access'] as String;
  }

  /// La copia guardada, o null si esta cuenta aún no tiene.
  Future<GameState?> download() async {
    final rows =
        await _send('GET', '/rest/v1/saves?select=data', token: await _token())
            as List;
    if (rows.isEmpty) return null;
    return GameState.fromJson(
      Map<String, dynamic>.from((rows.first as Map)['data'] as Map),
    );
  }

  /// Sube la copia (sin nada privado, que no sale del móvil) y la
  /// ficha que ven tus amigos.
  Future<void> upload(GameState game) async {
    final token = await _token();
    const merge = {'Prefer': 'resolution=merge-duplicates'};
    final now = DateTime.now();
    final week = weekStart(now);
    await _send(
      'POST',
      '/rest/v1/saves',
      token: token,
      extra: merge,
      body: {
        'user_id': userId,
        'data': game.toJson()
          ..remove('moods')
          ..remove('letter')
          ..remove('care')
          ..remove('bedtime')
          ..remove('exams')
          ..remove('notes'),
      },
    );
    final weekXp = game.completions
        .where((c) => weekStart(DateTime.parse('${c.day}T00:00:00Z')) == week)
        .fold(0, (a, c) => a + c.xp);
    await _send(
      'POST',
      '/rest/v1/players',
      token: token,
      extra: merge,
      body: {
        'id': userId,
        'name': game.profile?.name ?? '',
        'week': dayKey(week),
        'week_xp': weekXp,
        'form': decayedForm(game.xp, idleDays(game, now)),
        'look': game.look,
      },
    );
    // Si los duelos aún no están en el servidor, la copia vale igual.
    try {
      await _send(
        'POST',
        '/rest/v1/rpc/duel_score',
        token: token,
        body: {'duel_week': dayKey(week), 'xp': weekXp},
      );
    } on CloudError catch (_) {}
  }

  /// Reta a un amigo a ver quién suma más XP esta semana.
  Future<void> challenge(String friendId) async {
    final made = await _send(
      'POST',
      '/rest/v1/rpc/start_duel',
      token: await _token(),
      body: {
        'friend': friendId,
        'duel_week': dayKey(weekStart(DateTime.now())),
      },
    );
    if (made != true) throw const CloudError('Solo puedes retar a un amigo.');
  }

  /// Mis duelos, del más reciente al más antiguo.
  Future<List<Duel>> duels() async {
    final rows =
        await _send(
              'GET',
              '/rest/v1/duels?select=*&order=week.desc&limit=30',
              token: await _token(),
            )
            as List;
    return [
      for (final r in rows.cast<Map>())
        if (r['a'] == userId)
          Duel(
            r['b'] as String,
            r['week'] as String,
            r['a_xp'] as int,
            r['b_xp'] as int,
          )
        else
          Duel(
            r['a'] as String,
            r['week'] as String,
            r['b_xp'] as int,
            r['a_xp'] as int,
          ),
    ];
  }

  /// Copia automática: si falla, se reintentará con el siguiente cambio.
  Future<void> push(GameState game) => _queue = _queue.then((_) async {
    if (!linked) return;
    try {
      await upload(game);
    } catch (_) {}
  });

  /// Tú y tus amigos, de más a menos XP esta semana.
  Future<List<Player>> league() async {
    final rows =
        await _send('GET', '/rest/v1/players?select=*', token: await _token())
            as List;
    final week = dayKey(weekStart(DateTime.now()));
    return [
      for (final r in rows.cast<Map>())
        Player(
          r['id'] as String,
          r['name'] as String,
          r['code'] as String,
          r['week'] == week ? r['week_xp'] as int : 0,
          (r['form'] as num).toDouble(),
          Map<String, String>.from((r['look'] ?? {}) as Map),
        ),
    ]..sort((a, b) => b.weekXp.compareTo(a.weekXp));
  }

  Future<void> addFriend(String code) async {
    final added = await _send(
      'POST',
      '/rest/v1/rpc/add_friend',
      token: await _token(),
      body: {'friend_code': code.trim().toUpperCase()},
    );
    if (added != true) throw const CloudError('No existe ese código.');
  }

  /// Borra la cuenta y todo lo que hay en internet.
  Future<void> deleteAccount() async {
    await _send(
      'POST',
      '/rest/v1/rpc/delete_me',
      token: await _token(),
      body: {},
    );
    await signOut();
  }
}

/// Null en las pruebas: la app funciona igual sin cuenta.
final cloudProvider = Provider<Cloud?>((ref) => null);

import 'dart:convert';
import 'dart:io';
import 'package:athox/features/onboarding/domain/profile.dart';
import 'package:athox/features/progress/domain/game.dart';
import 'package:athox/features/social/cloud.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('entrar, subir sin el diario y traducir los errores', () async {
    final dir = Directory.systemTemp.createTempSync('athox');
    Hive.init(dir.path);
    final box = await Hive.openBox<String>('cloud');
    final sent = <http.Request>[];
    final cloud = Cloud(
      box,
      MockClient((request) async {
        sent.add(request);
        if (request.url.path.endsWith('/verify')) {
          return http.Response(
            jsonEncode({
              'access_token': 'a',
              'refresh_token': 'r',
              'expires_in': 3600,
              'user': {'id': 'u1', 'email': 'x@y.z'},
            }),
            200,
          );
        }
        if (request.url.path.endsWith('/add_friend')) {
          return http.Response('false', 200);
        }
        return http.Response('', 201);
      }),
    );
    await cloud.verify('x@y.z', '123456');
    expect(cloud.signedIn, isTrue);
    final game = GameState(
      profile: const PlayerProfile(name: 'Ana'),
    ).withMood(5, DateTime(2026, 1, 1)).writeLetter('secreto', DateTime(2026));

    await cloud.push(game); // Sin vincular todavía: no sube nada.
    expect(sent, hasLength(1));
    await cloud.markLinked();
    await cloud.push(game);
    final save = sent.firstWhere((r) => r.url.path.endsWith('/saves'));
    expect(save.body, isNot(contains('secreto')));
    expect((jsonDecode(save.body) as Map)['data'], isNot(contains('moods')));
    expect(sent.last.url.path, endsWith('/rpc/duel_score'));
    await expectLater(cloud.addFriend('nope'), throwsA(isA<CloudError>()));
    await cloud.signOut();
    expect(cloud.signedIn, isFalse);
    await Hive.close();
    dir.deleteSync(recursive: true);
  });
}

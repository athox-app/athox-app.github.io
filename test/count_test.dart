import 'package:athox/features/missions/domain/mission.dart';
import 'package:athox/features/onboarding/domain/profile.dart';
import 'package:athox/features/progress/domain/game.dart';
import 'package:athox/features/progress/domain/month.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('las misiones del test cuentan, el agua y el foco no', () {
    final now = DateTime(2026, 3, 20, 12);
    const profile = PlayerProfile(areas: [LifeStat.mind], interests: ['read']);
    var game = GameState().onboard(profile, missionsFor(profile));
    for (final m in game.missions) {
      game = game.complete(m.id, now);
    }
    final real = game.missions.length;
    game = game
        .reward('water', 10, LifeStat.health, now)
        .focus(15, LifeStat.mind, now);
    expect(game.missionDone, hasLength(real));
    expect(MonthRecap.of(game, now).missions, real);
  });
}

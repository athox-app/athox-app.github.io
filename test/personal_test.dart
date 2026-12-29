import 'package:athox/core/reminders.dart';
import 'package:athox/features/grow/day.dart';
import 'package:athox/features/onboarding/domain/profile.dart';
import 'package:athox/features/progress/domain/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'game_test.dart' show mission;

PlayerProfile profile({
  String chrono = '',
  String tone = '',
  String goal = '',
  String stress = '',
  int mood = 0,
  String phone = '',
}) => PlayerProfile(
  name: 'Ana',
  areas: const [],
  interests: const [],
  obstacle: 'start',
  minutes: 30,
  chrono: chrono,
  tone: tone,
  goal: goal,
  stress: stress,
  mood: mood,
  phone: phone,
);

void main() {
  final now = DateTime(2026, 1, 5, 10);
  GameState game(PlayerProfile p) =>
      GameState(missions: [mission()], profile: p);

  test('los perfiles antiguos, sin las claves nuevas, se siguen leyendo', () {
    final json = profile().toJson()
      ..removeWhere(
        (k, _) =>
            !{'name', 'areas', 'interests', 'obstacle', 'minutes'}.contains(k),
      );
    final p = PlayerProfile.fromJson(json);
    expect(p.mood, 0);
    expect(p.diet, isEmpty);
    expect(p.soft, isFalse);
  });

  test('el aviso de la mañana llega a la hora de cada uno', () {
    int hour(String chrono) => remindersFor(
      game(profile(chrono: chrono)),
      now,
    ).firstWhere((r) => r.title.startsWith('Buenos días')).at.hour;
    expect(hour('early'), 7);
    expect(hour('late'), 11);
    expect(hour(''), 9);
  });

  test('con trato suave o mal ánimo no hay amenazas', () {
    final old = GameState(
      missions: [mission()],
      profile: profile(tone: 'soft'),
    ).complete('a', DateTime(2026, 1, 1, 10));
    final titles = remindersFor(old, now).map((r) => r.title);
    expect(titles, isNot(contains('Tu personaje está empeorando')));
    final sad = GameState(
      missions: [mission()],
      profile: profile(mood: 2),
    ).complete('a', DateTime(2026, 1, 1, 10));
    expect(
      remindersFor(sad, now).map((r) => r.title),
      isNot(contains('Tu personaje está empeorando')),
    );
  });

  test('Tu día usa las respuestas del test', () {
    final tasks = dayPlan(game(profile(goal: 'study')), now);
    expect(tasks.any((t) => t.route == '/study'), isTrue);
    final phone = dayPlan(game(profile(phone: 'h6')), now);
    expect(phone.any((t) => t.route == '/focus'), isTrue);
    final calm = dayPlan(game(profile(stress: 'high')), now);
    expect(calm.first.route, '/water');
    expect(calm[1].route, '/breathe');
  });
}

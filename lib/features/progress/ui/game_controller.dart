import 'dart:math';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../missions/domain/mission.dart';
import '../../onboarding/domain/profile.dart';
import '../domain/cosmetics.dart';
import '../data/game_repository.dart';
import '../domain/game.dart';

final repositoryProvider = Provider<GameRepository>(
  (ref) => throw UnimplementedError(),
);
final gameProvider = NotifierProvider<GameController, GameState>(
  GameController.new,
);

class GameController extends Notifier<GameState> {
  Future<void> _tail = Future.value();
  @override
  GameState build() => ref.read(repositoryProvider).load();
  Future<void> _commit(GameState Function(GameState) transform) {
    final result = _tail.then((_) async {
      final next = transform(state);
      if (identical(next, state)) return;
      await ref.read(repositoryProvider).save(next);
      state = next;
    });
    _tail = result.catchError((Object _) {});
    return result;
  }

  Future<void> complete(String id, DateTime now) =>
      _commit((s) => s.protect(now).complete(id, now).synced());
  Future<void> undo(String id, DateTime now) =>
      _commit((s) => s.undo(id, now).synced());
  Future<void> add(Mission mission) => _commit((s) => s.add(mission));
  Future<void> wear(String id) => _commit((s) => s.wear(id));
  Future<ChestPrize?> openChest(DateTime now) async {
    ChestPrize? prize;
    await _commit((s) {
      final (next, won) = s.openChest(now, Random());
      prize = won;
      return next;
    });
    return prize;
  }

  Future<int> focus(int minutes, LifeStat stat, DateTime now) async {
    final before = state.xp;
    await _commit((s) => s.focus(minutes, stat, now).synced());
    return state.xp - before;
  }

  Future<void> protect(DateTime now) => _commit((s) => s.protect(now));
  Future<void> writeLetter(String text, DateTime now) =>
      _commit((s) => s.writeLetter(text, now));
  Future<void> apply(GameState Function(GameState) change) =>
      _commit((s) => change(s).synced());
  Future<void> buy(String id) => _commit((s) => s.buy(id));
  Future<void> setGlass(bool on) => _commit((s) => s.withGlass(on));
  Future<void> setMood(int mood, DateTime now) =>
      _commit((s) => s.withMood(mood, now));
  Future<void> checkChallenge(String id, DateTime now) =>
      _commit((s) => s.checkChallenge(id, now));
  Future<void> restore(GameState copy) =>
      _commit((s) => s.restoredFrom(copy).synced());
  Future<void> setProfile(PlayerProfile profile, List<Mission> plan) =>
      _commit((s) => s.onboard(profile, plan));
  Future<void> redeem(String id) => _commit((s) => s.redeem(id));
  Future<void> freeze(DateTime now) => _commit((s) => s.freeze(now));
}

final clockProvider = StreamProvider<DateTime>((ref) async* {
  yield DateTime.now();
  yield* Stream.periodic(const Duration(seconds: 15), (_) => DateTime.now());
});

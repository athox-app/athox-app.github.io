import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../missions/domain/mission.dart';
import '../../onboarding/domain/profile.dart';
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

  Future<void> add(Mission mission) => _commit((s) => s.add(mission));
  Future<void> addAll(List<Mission> missions) =>
      _commit((s) => missions.fold(s, (game, m) => game.add(m)));
  Future<void> complete(String id, DateTime now) =>
      _commit((s) => s.complete(id, now));
  Future<void> undo(String id, DateTime now) => _commit((s) => s.undo(id, now));
  Future<void> setProfile(PlayerProfile profile, List<Mission> plan) =>
      _commit((s) => s.onboard(profile, plan));
  Future<void> redeem(String id) => _commit((s) => s.redeem(id));
  Future<void> freeze(DateTime now) => _commit((s) => s.freeze(now));
  Future<void> archive(String id) => _commit((s) => s.archive(id));
}

final clockProvider = StreamProvider<DateTime>((ref) async* {
  yield DateTime.now();
  yield* Stream.periodic(const Duration(seconds: 15), (_) => DateTime.now());
});

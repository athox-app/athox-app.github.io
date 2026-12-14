import 'dart:convert';
import 'package:hive/hive.dart';
import '../domain/game.dart';

abstract interface class GameRepository {
  GameState load();
  Future<void> save(GameState game);
}

class HiveGameRepository implements GameRepository {
  HiveGameRepository(this.box);
  final Box<String> box;
  static const snapshotKey = 'game.v1';
  @override
  GameState load() {
    final raw = box.get(snapshotKey);
    return raw == null
        ? GameState()
        : GameState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> save(GameState game) async {
    // One record commits history and all derived rewards together.
    await box.put(snapshotKey, jsonEncode(game.toJson()));
  }
}

import 'dart:io';
import 'package:athox/features/progress/data/game_repository.dart';
import 'package:athox/features/progress/domain/game.dart';
import 'package:athox/features/progress/ui/game_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'game_test.dart' show mission;

class MemoryRepository implements GameRepository {
  GameState game = GameState();
  bool fail = false;
  @override
  GameState load() => game;
  @override
  Future<void> save(GameState next) async {
    await Future<void>.delayed(Duration.zero);
    if (fail) throw const FileSystemException('Disk full');
    game = next;
  }
}

void main() {
  test('Hive conserva datos al cerrar y reabrir el almacenamiento', () async {
    final directory = await Directory.systemTemp.createTemp('athox_test_');
    Hive.init(directory.path);
    try {
      var box = await Hive.openBox<String>('athox_test');
      final repository = HiveGameRepository(box);
      expect(repository.load().xp, 0);
      final game = GameState(
        missions: [mission()],
      ).complete('a', DateTime(2026, 12, 12));
      await repository.save(game);
      await box.close();
      box = await Hive.openBox<String>('athox_test');
      final restored = HiveGameRepository(box).load();
      expect(restored.toJson(), game.toJson());
      expect(restored.complete('a', DateTime(2026, 12, 12)).xp, 25);
      await box.put(HiveGameRepository.snapshotKey, '{broken');
      expect(() => HiveGameRepository(box).load(), throwsFormatException);
      expect(box.get(HiveGameRepository.snapshotKey), '{broken');
      await box.close();
    } finally {
      await Hive.close();
      await directory.delete(recursive: true);
    }
  });
  test(
    'acciones simultáneas se serializan sin duplicar ni perder misiones',
    () async {
      final repository = MemoryRepository();
      final container = ProviderContainer(
        overrides: [repositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      final controller = container.read(gameProvider.notifier);
      await Future.wait([
        controller.add(mission()),
        controller.add(mission(id: 'b')),
      ]);
      await Future.wait(
        List.generate(10, (_) => controller.complete('a', DateTime(2026))),
      );
      expect(container.read(gameProvider).xp, 25);
      expect(repository.game.missions, hasLength(2));
    },
  );
  test(
    'un fallo de disco no publica recompensas y permite reintentar',
    () async {
      final repository = MemoryRepository();
      final container = ProviderContainer(
        overrides: [repositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      final controller = container.read(gameProvider.notifier);
      await controller.add(mission());
      repository.fail = true;
      await expectLater(
        controller.complete('a', DateTime(2026)),
        throwsA(isA<FileSystemException>()),
      );
      expect(container.read(gameProvider).xp, 0);
      repository.fail = false;
      await controller.complete('a', DateTime(2026));
      expect(container.read(gameProvider).xp, 25);
    },
  );
}

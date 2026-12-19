import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:athox/core/fx.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final config =
      jsonDecode(await File('.dart_tool/package_config.json').readAsString())
          as Map;
  final packages = config['packages'] as List;
  Uri packageRoot(String name) {
    final root =
        (packages.cast<Map>().singleWhere((p) => p['name'] == name)['rootUri'])
            as String;
    return File(
      '.dart_tool/package_config.json',
    ).absolute.uri.resolve('$root/');
  }

  final fonts = packageRoot(
    'flutter',
  ).resolve('../../bin/cache/artifacts/material_fonts/');
  Future<void> load(String family, List<Uri> files) async {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(
        File.fromUri(file).readAsBytes().then((b) => ByteData.sublistView(b)),
      );
    }
    await loader.load();
  }

  await load('Roboto', [
    for (final weight in ['regular', 'light', 'medium', 'bold'])
      fonts.resolve('roboto-$weight.ttf'),
  ]);
  await load('MaterialIcons', [fonts.resolve('materialicons-regular.otf')]);
  await load('packages/cupertino_icons/CupertinoIcons', [
    packageRoot('cupertino_icons').resolve('assets/CupertinoIcons.ttf'),
  ]);
  ambientMotion = false;
  await testMain();
}

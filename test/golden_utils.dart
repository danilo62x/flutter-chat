import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads real fonts so generated screenshots show actual glyphs and icons
/// instead of the empty boxes the test renderer uses by default.
///
/// * Bundled/icon fonts (MaterialIcons, Cupertino, app fonts) are read from the
///   test asset manifest — fully portable.
/// * Latin text glyphs are borrowed from a system font on the dev machine
///   (screenshot generation only; the shipped app uses the platform font).
Future<void> loadGoldenFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();

  // 1) Everything declared in the asset manifest (icons + any bundled font).
  try {
    final manifest =
        json.decode(await rootBundle.loadString('FontManifest.json')) as List<dynamic>;
    for (final entry in manifest) {
      final family = entry['family'] as String;
      final loader = FontLoader(family);
      for (final font in (entry['fonts'] as List<dynamic>)) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
  } catch (_) {
    // No manifest in this test context — ignore.
  }

  // 2) Real text glyphs from a system font, registered under the app families.
  //    Load exactly one regular + one bold face; intermediate weights (w500/
  //    w600) resolve to the nearest, avoiding unmapped-weight `.notdef` boxes.
  const facePairs = <List<String>>[
    [r'C:\Windows\Fonts\segoeui.ttf', r'C:\Windows\Fonts\segoeuib.ttf'],
    [r'C:\Windows\Fonts\arial.ttf', r'C:\Windows\Fonts\arialbd.ttf'],
  ];
  final faces = <String>[];
  for (final pair in facePairs) {
    if (pair.every((p) => File(p).existsSync())) {
      faces.addAll(pair);
      break;
    }
  }
  if (faces.isEmpty) return;

  for (final family in <String>['Roboto', 'Inter', 'SF Pro Text', 'sans-serif']) {
    final loader = FontLoader(family);
    for (final path in faces) {
      loader.addFont(_bytes(path));
    }
    await loader.load();
  }
}

// Synchronous read: an async `File.readAsBytes()` would never complete inside
// the fake-async zone of `testWidgets`. Reading sync keeps the returned Future
// on the microtask queue, which the test binding does drain.
Future<ByteData> _bytes(String path) async {
  final bytes = File(path).readAsBytesSync();
  return ByteData.view(bytes.buffer);
}

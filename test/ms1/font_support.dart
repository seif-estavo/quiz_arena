import 'dart:io';

import 'package:flutter/services.dart';

Future<void> loadMs1Fonts() async {
  var directory = File(Platform.resolvedExecutable).parent;
  Directory? fonts;
  while (directory.parent.path != directory.path) {
    final candidate = Directory(
      '${directory.path}/bin/cache/artifacts/material_fonts',
    );
    if (candidate.existsSync()) {
      fonts = candidate;
      break;
    }
    directory = directory.parent;
  }
  if (fonts == null) throw StateError('Cannot locate Flutter material fonts');
  for (final family in ['Roboto', 'MaterialIcons']) {
    final loader = FontLoader(family);
    final filenames = family == 'Roboto'
        ? ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf']
        : ['MaterialIcons-Regular.otf'];
    for (final name in filenames) {
      loader.addFont(
        File('${fonts.path}/$name').readAsBytes().then(ByteData.sublistView),
      );
    }
    await loader.load();
  }
}

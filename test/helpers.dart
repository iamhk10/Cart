import 'dart:io';

import 'package:cart/main.dart';
import 'package:cart/utils/storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Loads the real Material fonts so text is measured as on a device.
Future<void> loadFonts() async {
  final String? root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final String dir = '$root/bin/cache/artifacts/material_fonts';

  Future<void> load(String family, List<String> files) async {
    final FontLoader loader = FontLoader(family);
    bool any = false;
    for (final String name in files) {
      final File file = File('$dir/$name');
      if (!file.existsSync()) continue;
      any = true;
      loader.addFont(
        Future<ByteData>.value(ByteData.sublistView(file.readAsBytesSync())),
      );
    }
    if (any) await loader.load();
  }

  await load('Roboto', <String>[
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
    'Roboto-Black.ttf',
  ]);
  await load('MaterialIcons', <String>['MaterialIcons-Regular.otf']);
}

Future<Storage> freshStorage() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  return Storage.open();
}

Future<void> pumpApp(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(CartApp(await freshStorage()));
  await tester.pumpAndSettle();
}

/// A context below the providers and the navigator.
BuildContext appContext(WidgetTester tester) =>
    tester.element(find.byType(Scaffold).last);

Future<void> open(
  WidgetTester tester,
  String route, {
  Object? arguments,
}) async {
  tester
      .state<NavigatorState>(find.byType(Navigator).first)
      .pushNamed(route, arguments: arguments);
  await tester.pumpAndSettle();
}

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

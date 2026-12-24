import 'package:flutter_test/flutter_test.dart';
import 'package:lernzeit/screens/level_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  Future<Size> layoutSize(WidgetTester tester, Size screen) async {
    final app = await TestApp.start(
      tester,
      prefs: {
        'language': 'de',
        'profile': '{"name":"Uli","avatar":"🦊","grade":"vs1"}',
        'subject': 'german',
      },
    );
    await app.pump(tester);
    // TestApp starts with a phone screen; switch to the size under test.
    tester.view.physicalSize = screen;
    tester.view.devicePixelRatio = 1;
    await tester.pumpAndSettle();
    return MediaQuery.sizeOf(tester.element(find.byType(LevelScreen)));
  }

  testWidgets('a tablet shows the same layout, scaled up', (tester) async {
    final size = await layoutSize(tester, const Size(820, 1180));
    // 820 / 1.28 ≈ 640: laid out like a large phone, drawn 1.28× bigger.
    expect(size.width, closeTo(640, 1));
    expect(size.height / size.width, closeTo(1180 / 820, 0.01));
  });

  testWidgets('a phone is not scaled', (tester) async {
    final size = await layoutSize(tester, const Size(400, 860));
    expect(size, const Size(400, 860));
  });
}

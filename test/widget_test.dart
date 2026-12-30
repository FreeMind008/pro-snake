import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pro_snake/config/brand.dart';
import 'package:pro_snake/screens/home_screen.dart';
import 'package:pro_snake/services/sound_service.dart';
import 'package:pro_snake/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('HomeScreen displays ProDreems branding and all 4 modes', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.init();
    final sound = SoundService(storage);

    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(storage: storage, sound: sound),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(BrandConfig.brandBadge), findsOneWidget);
    expect(find.text('PRO SNAKE'), findsOneWidget);
    expect(find.text('CHALLENGE'), findsOneWidget);
    expect(find.text('Classic'), findsOneWidget);
    expect(find.text('Obstacles'), findsOneWidget);
    expect(find.text('Time Attack'), findsOneWidget);
    expect(find.text('Challenge'), findsOneWidget);
  });
}

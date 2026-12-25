import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smartlabel/core/l10n/locale_controller.dart';

import 'package:smartlabel/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LocaleController.instance.reset();
  });

  testWidgets('Splash menampilkan nama aplikasi lalu beranda', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SmartLabelApp());
    await tester.pump();

    expect(find.text('SmartLabel'), findsOneWidget);

    // Lewati timer splash tanpa pumpAndSettle (ada indikator animasi).
    await tester.pump(const Duration(milliseconds: 3000));
    await tester.pump();

    expect(find.text('Mulai Scan'), findsOneWidget);
    expect(find.text('ID'), findsOneWidget);
    expect(find.text('EN'), findsOneWidget);
  });

  testWidgets('Tombol bahasa mengganti teks ke Inggris', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SmartLabelApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 3000));
    await tester.pump();

    await tester.tap(find.text('EN'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Start Scan'), findsOneWidget);
    expect(find.text('Guide'), findsWidgets);
    expect(find.text('Mulai Scan'), findsNothing);
  });
}

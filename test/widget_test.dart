import 'package:flutter_test/flutter_test.dart';

import 'package:smartlabelar/main.dart';

void main() {
  testWidgets('Splash menampilkan nama aplikasi lalu beranda', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SmartLabelApp());

    expect(find.text('SmartLabel AR'), findsOneWidget);

    // Lewati timer splash tanpa pumpAndSettle (ada indikator animasi).
    await tester.pump(const Duration(milliseconds: 3000));
    await tester.pump();

    expect(find.text('Mulai Scan'), findsOneWidget);
  });
}

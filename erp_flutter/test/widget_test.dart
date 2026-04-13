import 'package:erp_flutter/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('auth page renders', (tester) async {
    await tester.pumpWidget(const ErpApp(isFirebaseReady: false));

    expect(find.text('ERP Toko & Pengeluaran'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}

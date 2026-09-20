import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:moto_diag_app/main.dart';
import 'package:moto_diag_app/data/repositories/bluetooth_obd_repository.dart';

void main() {
  testWidgets('MotoDiag App smoke test', (WidgetTester tester) async {
    // Uygulamamız artık repository'sini kendi içinde dinamik yönettiği için
    // dışarıdan parametre vermemize gerek yok. Direkt başlatıyoruz:
    await tester.pumpWidget(const RidebaseMotoDiagApp());

    // Temel bir widget kontrolü (Uygulamanın açılıp açılmadığını test eder)
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
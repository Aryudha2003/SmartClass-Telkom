import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:inst4class_web/main.dart';

void main() {
  testWidgets('Inst4Class home renders and simulation button works', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const Inst4ClassApp());

    expect(find.text('Masuk Inst4Class'), findsOneWidget);
    expect(find.text('Masuk dashboard'), findsOneWidget);

    await tester.ensureVisible(find.text('Isi akun demo'));
    await tester.tap(find.text('Isi akun demo'));
    await tester.pump();

    await tester.ensureVisible(find.text('Masuk dashboard'));
    await tester.tap(find.text('Masuk dashboard'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.text('Inst4Class'), findsWidgets);
    expect(find.text('PROFIL PENGGUNA'), findsOneWidget);
    expect(
      find.text('Booking ruang kosong kampus dalam hitungan detik.'),
      findsOneWidget,
    );
    expect(find.text('TULT-0601'), findsWidgets);

    await tester.ensureVisible(find.text('Lengkapi profil'));
    await tester.tap(find.text('Lengkapi profil'));
    await tester.pump();

    expect(find.text('Edit profil'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nomor WhatsApp'),
      '081234567890',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Program studi'),
      'S1 Teknologi Informasi',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Preferensi ruang'),
      'Ruang diskusi dengan projector',
    );
    await tester.ensureVisible(find.text('Simpan profil'));
    await tester.tap(find.text('Simpan profil'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('081234567890'), findsOneWidget);
    expect(find.text('S1 Teknologi Informasi'), findsOneWidget);

    await tester.ensureVisible(find.byIcon(Icons.touch_app_outlined).first);
    await tester.tap(find.byIcon(Icons.touch_app_outlined).first);
    await tester.pump();

    expect(find.text('Kirim reservasi'), findsOneWidget);
  });
}

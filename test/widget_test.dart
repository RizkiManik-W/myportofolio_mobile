import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/widgets/project_card.dart';

void main() {
  testWidgets('Home shows profile information and the six menu cards', (
    tester,
  ) async {
    await tester.pumpWidget(testApp());

    expect(find.text('MyPortfolio'), findsOneWidget);
    expect(find.text('2506621900'), findsOneWidget);
    expect(find.text('Putu Rizki Manik Widiadnyana'), findsOneWidget);
    expect(find.text('PBP B'), findsOneWidget);
    expect(find.byType(InfoCard), findsNWidgets(3));
    expect(find.byType(ItemCard), findsNWidgets(6));
    expect(find.text('Selamat datang di MyPortfolio Mobile!'), findsOneWidget);
  });

  // Tambah Proyek and Logout depend on login; see navigation_form_test.dart.
  for (final label in [
    'Lihat Proyek',
    'Lihat Pengalaman',
    'Tambah Pengalaman',
    'Lihat Skills',
  ]) {
    testWidgets('$label shows its own SnackBar message', (tester) async {
      await tester.pumpWidget(testApp());
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();

      expect(find.text('Kamu telah menekan tombol $label!'), findsOneWidget);
    });
  }

  testWidgets('Each menu card has its own background color', (tester) async {
    await tester.pumpWidget(testApp());

    Color cardColor(String label) => tester
        .widget<Material>(
          find
              .ancestor(of: find.text(label), matching: find.byType(Material))
              .first,
        )
        .color!;

    expect(cardColor('Lihat Proyek'), Colors.blue);
    expect(cardColor('Tambah Proyek'), Colors.green);
    expect(cardColor('Lihat Pengalaman'), Colors.deepOrange);
    expect(cardColor('Lihat Skills'), Colors.purple);
    expect(cardColor('Logout'), Colors.red);
  });

  for (final size in [const Size(320, 568), const Size(568, 320)]) {
    testWidgets('Home fits a ${size.width} x ${size.height} screen', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(testApp());
      await tester.ensureVisible(find.text('Logout'));
      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('You are not logged in.'), findsOneWidget);
    });
  }
}

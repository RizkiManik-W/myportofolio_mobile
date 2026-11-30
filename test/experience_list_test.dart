import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/experience_detail_screen.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/utils/format.dart';

import 'test_helpers.dart';

Future<void> openExperienceList(WidgetTester tester) async {
  final card = find.text('Lihat Pengalaman');
  await tester.ensureVisible(card);
  await tester.tap(card);
  await tester.pumpAndSettle();
}

void main() {
  group('ExperienceListScreen', () {
    testWidgets('card opens the list with experiences from the API', (
      tester,
    ) async {
      await tester.pumpWidget(testApp());
      await openExperienceList(tester);

      expect(find.byType(ExperienceListScreen), findsOneWidget);
      expect(find.text('Teaching Assistant'), findsOneWidget);
      expect(find.text('Mobile Intern'), findsOneWidget);
      expect(find.text('Part-Time · 01/02/2026 - Sekarang'), findsOneWidget);
      expect(find.text('Internship · 01/06/2025 - 31/08/2025'), findsOneWidget);
    });

    testWidgets('is public: the list loads while logged out', (tester) async {
      final requests = <http.Request>[];
      await tester.pumpWidget(
        testApp(
          api: fakeApi(
            handler: (request) async {
              requests.add(request);
              return publicData(request);
            },
          ),
        ),
      );
      await openExperienceList(tester);

      expect(requests.single.url.path, '/api/v1/experiences/');
      expect(requests.single.headers.containsKey('Authorization'), isFalse);
    });

    testWidgets('drawer View Experiences replaces the page with the list', (
      tester,
    ) async {
      await tester.pumpWidget(testApp());
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.text('View Experiences'));
      await tester.pumpAndSettle();

      expect(find.byType(ExperienceListScreen), findsOneWidget);
      expect(find.byType(MyHomePage), findsNothing);
    });

    testWidgets('shows a spinner while loading', (tester) async {
      // The fake server only answers after `reply` is completed.
      final reply = Completer<http.Response>();
      await tester.pumpWidget(
        testApp(api: fakeApi(handler: (_) => reply.future)),
      );
      final card = find.text('Lihat Pengalaman');
      await tester.ensureVisible(card);
      await tester.tap(card);
      // The spinner never stops, so pumpAndSettle would time out.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      reply.complete(http.Response('[]', 200));
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('empty list shows a message', (tester) async {
      await tester.pumpWidget(
        testApp(api: fakeApi(handler: (_) async => http.Response('[]', 200))),
      );
      await openExperienceList(tester);

      expect(find.text('No experiences found.'), findsOneWidget);
    });

    testWidgets('error shows Retry, and Retry loads the list', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        testApp(
          api: fakeApi(
            handler: (request) async {
              calls++;
              return calls == 1
                  ? http.Response('server down', 500)
                  : publicData(request);
            },
          ),
        ),
      );
      await openExperienceList(tester);

      expect(find.textContaining('Failed to load experiences'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Teaching Assistant'), findsOneWidget);
      expect(calls, 2);
    });

    testWidgets('pull to refresh fetches the list again', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        testApp(
          api: fakeApi(
            handler: (request) async {
              calls++;
              return publicData(request);
            },
          ),
        ),
      );
      await openExperienceList(tester);
      await tester.fling(
        find.text('Teaching Assistant'),
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();

      expect(calls, 2);
    });
  });

  group('ExperienceDetailScreen', () {
    testWidgets('tapping an experience shows all of its fields', (
      tester,
    ) async {
      await tester.pumpWidget(testApp());
      await openExperienceList(tester);
      await tester.tap(find.text('Mobile Intern'));
      await tester.pumpAndSettle();

      expect(find.byType(ExperienceDetailScreen), findsOneWidget);
      expect(find.text('Internship'), findsOneWidget);
      expect(find.text('Built Flutter apps for a startup'), findsOneWidget);
      expect(find.text('01/06/2025'), findsOneWidget);
      expect(find.text('31/08/2025'), findsOneWidget);
      expect(find.text('https://example.com/intern.png'), findsOneWidget);
      expect(find.text('Masih berlangsung'), findsNothing);
    });

    testWidgets('ongoing experience says so and has no image', (tester) async {
      await tester.pumpWidget(testApp());
      await openExperienceList(tester);
      await tester.tap(find.text('Teaching Assistant'));
      await tester.pumpAndSettle();

      expect(find.text('Masih berlangsung'), findsOneWidget);
      expect(find.text('Sekarang'), findsOneWidget);
      expect(find.byType(Image), findsNothing);
      expect(find.text('2'), findsOneWidget);
    });
  });

  group('format', () {
    test('formatDate pads day and month', () {
      expect(formatDate(DateTime(2026, 3, 7)), '07/03/2026');
    });

    test('formatPeriod shows Sekarang for an ongoing period', () {
      expect(formatPeriod(DateTime(2026, 1, 1), null), '01/01/2026 - Sekarang');
      expect(
        formatPeriod(DateTime(2026, 1, 1), DateTime(2026, 2, 1)),
        '01/01/2026 - 01/02/2026',
      );
    });
  });
}

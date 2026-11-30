import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:myportofolio_mobile/screens/experience_detail_screen.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';

import 'test_helpers.dart';

final deleteButton = find.byTooltip('Hapus pengalaman');

void main() {
  late List<http.Request> requests;

  setUp(() => requests = []);

  Iterable<http.Request> deletes() =>
      requests.where((r) => r.method == 'DELETE');

  Iterable<http.Request> listLoads() => requests.where(
    (r) => r.method == 'GET' && r.url.path == '/api/v1/experiences/',
  );

  /// Opens the detail page of "Mobile Intern" (id `e2`). DELETE answers
  /// with [deleteStatus].
  Future<void> openDetail(
    WidgetTester tester, {
    String? token = 'abc123',
    int deleteStatus = 204,
  }) async {
    final django = fakeDjango(requests: requests);
    await tester.pumpWidget(
      testApp(
        token: token,
        api: fakeApi(
          handler: (request) async {
            if (request.method == 'DELETE') {
              requests.add(request);
              return http.Response('', deleteStatus);
            }
            return django(request);
          },
        ),
      ),
    );
    await tester.ensureVisible(find.text('Lihat Pengalaman'));
    await tester.tap(find.text('Lihat Pengalaman'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mobile Intern'));
    await tester.pumpAndSettle();
  }

  Future<void> deleteAndConfirm(WidgetTester tester) async {
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
  }

  testWidgets('logged out: no delete button', (tester) async {
    await openDetail(tester, token: null);

    expect(find.byType(ExperienceDetailScreen), findsOneWidget);
    expect(deleteButton, findsNothing);
  });

  testWidgets('Batal keeps the experience', (tester) async {
    await openDetail(tester);
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();

    expect(find.text('Hapus pengalaman?'), findsOneWidget);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    expect(deletes(), isEmpty);
    expect(find.byType(ExperienceDetailScreen), findsOneWidget);
  });

  testWidgets('Hapus sends DELETE with the token, then the list reloads', (
    tester,
  ) async {
    await openDetail(tester);
    await deleteAndConfirm(tester);

    final request = deletes().single;
    expect(request.url.path, '/api/v1/experiences/e2/');
    expect(request.headers['Authorization'], 'Token abc123');

    expect(find.byType(ExperienceDetailScreen), findsNothing);
    expect(find.byType(ExperienceListScreen), findsOneWidget);
    expect(find.text('"Mobile Intern" sudah dihapus.'), findsOneWidget);
    expect(listLoads(), hasLength(2));
  });

  testWidgets('404 (already deleted) also goes back to the list', (
    tester,
  ) async {
    await openDetail(tester, deleteStatus: 404);
    await deleteAndConfirm(tester);

    expect(find.byType(ExperienceListScreen), findsOneWidget);
    expect(find.byType(ExperienceDetailScreen), findsNothing);
  });

  testWidgets('401: logs out, hides the button, and stays', (tester) async {
    await openDetail(tester, deleteStatus: 401);
    await deleteAndConfirm(tester);

    expect(authOf(tester).isLoggedIn, isFalse);
    expect(
      find.text('Sesi kamu sudah berakhir. Silakan login lagi.'),
      findsOneWidget,
    );
    expect(find.byType(ExperienceDetailScreen), findsOneWidget);
    expect(deleteButton, findsNothing);
  });

  testWidgets('403: explains only the owner can delete', (tester) async {
    await openDetail(tester, deleteStatus: 403);
    await deleteAndConfirm(tester);

    expect(
      find.text('Hanya pemilik portofolio yang bisa menghapus (403).'),
      findsOneWidget,
    );
    expect(find.byType(ExperienceDetailScreen), findsOneWidget);
  });
}

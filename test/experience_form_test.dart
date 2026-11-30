import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'test_helpers.dart';

import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/utils/format.dart';

Finder field(String label) => find.widgetWithText(TextFormField, label);

NavigatorState navigator(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator).first);

Future<void> openDrawer(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.menu));
  await tester.pumpAndSettle();
}

Future<void> tapField(WidgetTester tester, String label) async {
  await tester.ensureVisible(field(label));
  await tester.tap(field(label));
  await tester.pumpAndSettle();
}

Future<void> tapSimpan(WidgetTester tester) async {
  final simpan = find.widgetWithText(ElevatedButton, 'Simpan');
  await tester.ensureVisible(simpan);
  await tester.tap(simpan);
  await tester.pumpAndSettle();
}

/// Opens the start date picker and confirms today's date.
Future<void> pickStartToday(WidgetTester tester) async {
  await tapField(tester, 'Tanggal Mulai');
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

/// Opens the end date picker and picks day 1 of the previous month,
/// which is always before today.
Future<void> pickEndLastMonth(WidgetTester tester) async {
  await tapField(tester, 'Tanggal Selesai (opsional)');
  await tester.tap(find.byTooltip('Previous month'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('1').last);
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

/// Fills every required field with valid data (start date = today).
Future<void> fillValidForm(WidgetTester tester) async {
  await tester.enterText(field('Judul'), 'Asisten Dosen PBP');
  await tester.enterText(field('Deskripsi'), 'Membantu mahasiswa di lab');
  await pickStartToday(tester);
}

Future<void> logInAsOwner(WidgetTester tester) async {
  await tester.enterText(field('Username'), 'owner');
  await tester.enterText(field('Password'), 'secret');
  await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
  await tester.pumpAndSettle();
}

void main() {
  late List<http.Request> requests;

  setUp(() => requests = []);

  /// Requests that tried to create an experience.
  Iterable<http.Request> creates() => requests.where(
    (r) => r.method == 'POST' && r.url.path == '/api/v1/experiences/',
  );

  /// Requests that loaded the experience list.
  Iterable<http.Request> listLoads() => requests.where(
    (r) => r.method == 'GET' && r.url.path == '/api/v1/experiences/',
  );

  /// The form alone, with a fake Django behind it.
  Future<void> pumpForm(
    WidgetTester tester, {
    String? token = 'abc123',
    int createStatus = 201,
    String? createBody,
  }) async {
    await tester.pumpWidget(
      testPage(
        const ExperienceFormPage(),
        api: fakeApi(
          handler: fakeDjango(
            requests: requests,
            createStatus: createStatus,
            createBody: createBody,
          ),
        ),
        token: token,
      ),
    );
  }

  /// The whole app, with a fake Django behind it.
  Future<void> pumpApp(WidgetTester tester, {String? token}) async {
    await tester.pumpWidget(
      testApp(
        api: fakeApi(handler: fakeDjango(requests: requests)),
        token: token,
      ),
    );
  }

  group('Opening the Pengalaman form', () {
    testWidgets('logged in: Tambah Pengalaman card pushes the form', (
      tester,
    ) async {
      await pumpApp(tester, token: 'abc123');
      await tester.ensureVisible(find.text('Tambah Pengalaman'));
      await tester.tap(find.text('Tambah Pengalaman'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsNothing);
      expect(find.byType(ExperienceFormPage), findsOneWidget);
      // push keeps the home page underneath, so back is available.
      expect(navigator(tester).canPop(), isTrue);

      navigator(tester).pop();
      await tester.pumpAndSettle();

      expect(find.byType(MyHomePage), findsOneWidget);
      expect(find.byType(ExperienceFormPage), findsNothing);
    });

    testWidgets('logged out: the card asks for login first', (tester) async {
      await pumpApp(tester);
      await tester.ensureVisible(find.text('Tambah Pengalaman'));
      await tester.tap(find.text('Tambah Pengalaman'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(ExperienceFormPage), findsNothing);

      await logInAsOwner(tester);

      expect(find.byType(ExperienceFormPage), findsOneWidget);
    });

    testWidgets('logged out and login closed: no form', (tester) async {
      await pumpApp(tester);
      await tester.ensureVisible(find.text('Tambah Pengalaman'));
      await tester.tap(find.text('Tambah Pengalaman'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(ExperienceFormPage), findsNothing);
      expect(find.byType(MyHomePage), findsOneWidget);
    });

    testWidgets('drawer Add Experience asks for login, then opens the form', (
      tester,
    ) async {
      await pumpApp(tester);
      await openDrawer(tester);
      await tester.tap(find.text('Add Experience'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      await logInAsOwner(tester);

      expect(find.byType(ExperienceFormPage), findsOneWidget);
      expect(find.byType(MyHomePage), findsNothing);
      expect(navigator(tester).canPop(), isFalse);
    });

    testWidgets('form page has the drawer, and Home goes back home', (
      tester,
    ) async {
      await pumpForm(tester);
      await openDrawer(tester);
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();

      expect(find.byType(MyHomePage), findsOneWidget);
      expect(find.byType(ExperienceFormPage), findsNothing);
    });
  });

  group('ExperienceFormPage validation', () {
    testWidgets('shows every field and the Simpan button', (tester) async {
      await pumpForm(tester);

      expect(find.text('Tambah Pengalaman'), findsOneWidget);
      expect(field('Judul'), findsOneWidget);
      expect(field('Deskripsi'), findsOneWidget);
      expect(find.text('Kategori'), findsOneWidget);
      expect(find.text('Full-Time'), findsOneWidget);
      expect(field('Thumbnail (opsional)'), findsOneWidget);
      expect(field('Tanggal Mulai'), findsOneWidget);
      expect(field('Tanggal Selesai (opsional)'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Simpan'), findsOneWidget);
    });

    testWidgets('empty form shows required-field errors and sends nothing', (
      tester,
    ) async {
      await pumpForm(tester);
      await tapSimpan(tester);

      expect(find.text('Judul tidak boleh kosong!'), findsOneWidget);
      expect(find.text('Deskripsi tidak boleh kosong!'), findsOneWidget);
      expect(find.text('Tanggal mulai tidak boleh kosong!'), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      expect(creates(), isEmpty);
    });

    testWidgets(
      'spaces only, short text, long title, and bad URL are rejected',
      (tester) async {
        await pumpForm(tester);
        await tester.enterText(field('Judul'), '     ');
        await tester.enterText(field('Deskripsi'), 'Pendek');
        await tester.enterText(field('Thumbnail (opsional)'), 'ftp://gambar');
        await tapSimpan(tester);

        expect(find.text('Judul tidak boleh kosong!'), findsOneWidget);
        expect(find.text('Deskripsi minimal 10 karakter!'), findsOneWidget);
        expect(
          find.text('Thumbnail harus berupa URL valid (https://...)'),
          findsOneWidget,
        );

        await tester.enterText(field('Judul'), 'a' * 256);
        await tapSimpan(tester);
        expect(find.text('Judul maksimal 255 karakter!'), findsOneWidget);
        expect(creates(), isEmpty);
      },
    );

    testWidgets('end date before start date is rejected', (tester) async {
      await pumpForm(tester);
      await tester.enterText(field('Judul'), 'Asisten Dosen PBP');
      await tester.enterText(field('Deskripsi'), 'Membantu mahasiswa di lab');
      // Pick the end date first, then a later start date.
      await pickEndLastMonth(tester);
      await pickStartToday(tester);
      await tapSimpan(tester);

      expect(
        find.text('Tanggal selesai tidak boleh sebelum tanggal mulai!'),
        findsOneWidget,
      );
      expect(creates(), isEmpty);
    });
  });

  group('Saving to Django', () {
    testWidgets('POSTs the experience with the token and shows a dialog', (
      tester,
    ) async {
      await pumpForm(tester);
      await tester.enterText(field('Judul'), 'Asisten Dosen PBP');
      await tester.enterText(
        field('Deskripsi'),
        'Membantu mahasiswa di lab Flutter',
      );
      await tester.ensureVisible(find.text('Full-Time'));
      await tester.tap(find.text('Full-Time'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Research').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        field('Thumbnail (opsional)'),
        'https://contoh.com/gambar.png',
      );
      await pickStartToday(tester);
      await tapSimpan(tester);

      final request = creates().single;
      final now = DateTime.now();
      expect(request.headers['Authorization'], 'Token abc123');
      expect(jsonDecode(request.body), {
        'title': 'Asisten Dosen PBP',
        'description': 'Membantu mahasiswa di lab Flutter',
        // Django's value, not the label shown in the dropdown.
        'category': 'research',
        'thumbnail': 'https://contoh.com/gambar.png',
        // Local midnight of today, sent in UTC.
        'started_at': DateTime(
          now.year,
          now.month,
          now.day,
        ).toUtc().toIso8601String(),
        'ended_at': null,
      });

      expect(find.text('Pengalaman berhasil disimpan!'), findsOneWidget);
      expect(find.text('Judul: Asisten Dosen PBP'), findsOneWidget);
      expect(find.text('Kategori: Research'), findsOneWidget);
      expect(find.text('Mulai: ${formatDate(now)}'), findsOneWidget);
      expect(find.text('Selesai: Masih berlangsung'), findsOneWidget);
    });

    testWidgets('Tambah Lagi closes the dialog and resets the form', (
      tester,
    ) async {
      await pumpForm(tester);
      await fillValidForm(tester);
      await tapSimpan(tester);
      await tester.tap(find.text('Tambah Lagi'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(ExperienceFormPage), findsOneWidget);
      expect(find.text('Asisten Dosen PBP'), findsNothing);
      expect(find.text(formatDate(DateTime.now())), findsNothing);
      expect(find.text('Full-Time'), findsOneWidget);
    });

    testWidgets('Lihat Daftar opens the list with fresh data', (tester) async {
      await pumpForm(tester);
      await fillValidForm(tester);
      await tapSimpan(tester);
      await tester.tap(find.text('Lihat Daftar'));
      await tester.pumpAndSettle();

      expect(find.byType(ExperienceFormPage), findsNothing);
      expect(find.byType(ExperienceListScreen), findsOneWidget);
      expect(listLoads(), hasLength(1));
    });

    testWidgets('logged out on the form: asks to log in, then sends', (
      tester,
    ) async {
      await pumpForm(tester, token: null);
      await fillValidForm(tester);
      await tapSimpan(tester);

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(creates(), isEmpty);

      await logInAsOwner(tester);

      expect(creates().single.headers['Authorization'], 'Token abc123');
      expect(find.text('Pengalaman berhasil disimpan!'), findsOneWidget);
    });

    testWidgets('401: logs out and asks to log in again', (tester) async {
      await pumpForm(tester, createStatus: 401);
      await fillValidForm(tester);
      await tapSimpan(tester);

      expect(authOf(tester).isLoggedIn, isFalse);
      expect(
        find.text('Sesi kamu sudah berakhir. Silakan login lagi.'),
        findsOneWidget,
      );
      expect(find.byType(AlertDialog), findsNothing);
      // The typed data is kept, so the user can log in and send it again.
      expect(find.text('Asisten Dosen PBP'), findsOneWidget);
    });

    testWidgets('403: explains only the owner can add', (tester) async {
      await pumpForm(tester, createStatus: 403);
      await fillValidForm(tester);
      await tapSimpan(tester);

      expect(
        find.text('Hanya pemilik portofolio yang bisa menambah (403).'),
        findsOneWidget,
      );
      expect(authOf(tester).isLoggedIn, isTrue);
    });

    testWidgets('400: shows the first message from Django', (tester) async {
      await pumpForm(
        tester,
        createStatus: 400,
        createBody: jsonEncode({
          'ended_at': ['End date cannot be before the start date.'],
        }),
      );
      await fillValidForm(tester);
      await tapSimpan(tester);

      expect(
        find.text(
          'Data ditolak server: End date cannot be before the start date.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('server down: shows a connection error', (tester) async {
      await tester.pumpWidget(
        testPage(
          const ExperienceFormPage(),
          api: fakeApi(
            handler: (_) async =>
                throw http.ClientException('Connection refused'),
          ),
          token: 'abc123',
        ),
      );
      await fillValidForm(tester);
      await tapSimpan(tester);

      expect(
        find.text('Tidak bisa terhubung ke server. Apakah Django berjalan?'),
        findsOneWidget,
      );
    });
  });

  group('Add button on the experience list', () {
    Future<void> openList(WidgetTester tester) async {
      await tester.ensureVisible(find.text('Lihat Pengalaman'));
      await tester.tap(find.text('Lihat Pengalaman'));
      await tester.pumpAndSettle();
      // The card's "Kamu telah menekan..." SnackBar would cover the
      // Simpan button at the bottom of the form, so clear it.
      tester
          .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
          .removeCurrentSnackBar();
      await tester.pumpAndSettle();
    }

    testWidgets('logged out: asks for login, closing it stays on the list', (
      tester,
    ) async {
      await pumpApp(tester);
      await openList(tester);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(ExperienceListScreen), findsOneWidget);
      expect(find.byType(ExperienceFormPage), findsNothing);
    });

    testWidgets('save then Lihat Daftar goes back and reloads the list', (
      tester,
    ) async {
      await pumpApp(tester, token: 'abc123');
      await openList(tester);
      expect(listLoads(), hasLength(1));

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.byType(ExperienceFormPage), findsOneWidget);

      await fillValidForm(tester);
      await tapSimpan(tester);
      await tester.tap(find.text('Lihat Daftar'));
      await tester.pumpAndSettle();

      expect(find.byType(ExperienceFormPage), findsNothing);
      expect(find.byType(ExperienceListScreen), findsOneWidget);
      // Back on the same list, which fetched again to show the new entry.
      expect(listLoads(), hasLength(2));
      expect(navigator(tester).canPop(), isTrue);
    });
  });

  testWidgets('Simpan stays reachable on a 320 x 568 phone screen', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await pumpForm(tester);
    await tapSimpan(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Judul tidak boleh kosong!'), findsOneWidget);
  });
}

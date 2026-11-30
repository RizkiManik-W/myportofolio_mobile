import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/utils/format.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

/// Form page that creates a new experience in Django with
/// `POST /api/v1/experiences/` (only the owner may do this).
///
/// The fields follow the `Experience` model of the Django portfolio:
/// title, description, category, thumbnail, started_at, and ended_at.
class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({this.openedFromList = false, super.key});

  /// `true` when [ExperienceListScreen] opened this form. "Lihat Daftar"
  /// then pops back with `true`, so the list reloads itself; otherwise it
  /// opens a fresh list.
  final bool openedFromList;

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _formKey = GlobalKey<FormState>();

  /// Same default as `Experience.category` in Django.
  static const String _defaultCategory = 'full-time';

  /// Same limit as `CharField(max_length=255)` in the Django model.
  static const int _titleMaxLength = 255;

  String _title = '';
  String _description = '';
  String _category = _defaultCategory;
  String _thumbnail = '';
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isSubmitting = false;

  // The date fields are read-only text fields, so their text is set
  // through controllers after the user picks a date.
  final _startController = TextEditingController();
  final _endController = TextEditingController();

  @override
  void dispose() {
    _startController.dispose();
    _endController.dispose();
    super.dispose();
  }

  Future<void> _pickStartDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? now,
      firstDate: DateTime(1990),
      lastDate: now,
      helpText: 'Pilih tanggal mulai',
    );
    if (picked == null) return;
    setState(() {
      _startDate = picked;
      _startController.text = formatDate(picked);
    });
  }

  Future<void> _pickEndDate() async {
    final now = DateTime.now();
    final first = _startDate ?? DateTime(1990);
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? (now.isBefore(first) ? first : now),
      firstDate: first,
      lastDate: now.isBefore(first) ? first : now,
      helpText: 'Pilih tanggal selesai',
    );
    if (picked == null) return;
    setState(() {
      _endDate = picked;
      _endController.text = formatDate(picked);
    });
  }

  void _clearEndDate() {
    setState(() {
      _endDate = null;
      _endController.clear();
    });
  }

  void _resetForm() {
    _formKey.currentState!.reset();
    setState(() {
      _title = '';
      _description = '';
      _category = _defaultCategory;
      _thumbnail = '';
      _startDate = null;
      _endDate = null;
      _startController.clear();
      _endController.clear();
    });
  }

  /// The picker returns local midnight of the chosen day. Sending that
  /// moment in UTC lets [formatDate] turn it back into the same day.
  static DateTime _toApiDate(DateTime picked) =>
      DateTime(picked.year, picked.month, picked.day).toUtc();

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // The page is already guarded, but the token can be gone by now
    // (for example after Logout in the drawer), so check again.
    final loggedIn = await ensureLoggedIn(context);
    if (!loggedIn || !mounted) return;

    final auth = context.read<AuthState>();
    final api = context.read<ApiClient>();
    final newExperience = Experience(
      title: _title.trim(),
      description: _description.trim(),
      category: _category,
      thumbnail: _thumbnail.trim(),
      startedAt: _toApiDate(_startDate!),
      endedAt: _endDate == null ? null : _toApiDate(_endDate!),
    );

    setState(() {
      _isSubmitting = true;
    });

    try {
      final created = await api.createExperience(
        newExperience,
        token: auth.token!,
      );
      if (!mounted) return;
      // Not awaited: the finally block must stop the spinner now.
      _showSuccess(created);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        // Django no longer accepts this token: forget it and ask again.
        await auth.logout();
        _showError('Sesi kamu sudah berakhir. Silakan login lagi.');
      } else if (e.statusCode == 403) {
        _showError('Hanya pemilik portofolio yang bisa menambah (403).');
      } else if (e.statusCode == 400) {
        _showError('Data ditolak server: ${_firstError(e.message)}');
      } else {
        _showError('Gagal menyimpan pengalaman (${e.statusCode}).');
      }
    } catch (_) {
      if (!mounted) return;
      _showError('Tidak bisa terhubung ke server. Apakah Django berjalan?');
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  /// Picks the first message out of a DRF 400 body such as
  /// `{"ended_at": ["End date cannot be before the start date."]}`.
  static String _firstError(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map && decoded.isNotEmpty) {
        final first = decoded.values.first;
        return first is List && first.isNotEmpty ? '${first.first}' : '$first';
      }
    } on FormatException {
      // Not JSON; fall through to the raw body.
    }
    return body;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _showSuccess(Experience created) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Pengalaman berhasil disimpan!'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Judul: ${created.title}'),
              Text('Deskripsi: ${created.description}'),
              Text('Kategori: ${created.categoryLabel}'),
              Text(
                'Thumbnail: ${created.thumbnail.isEmpty ? '-' : created.thumbnail}',
              ),
              Text('Mulai: ${formatDate(created.startedAt)}'),
              Text(
                'Selesai: ${created.endedAt == null ? 'Masih berlangsung' : formatDate(created.endedAt!)}',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _resetForm();
            },
            child: const Text('Tambah Lagi'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _goToList();
            },
            child: const Text('Lihat Daftar'),
          ),
        ],
      ),
    );
  }

  /// Shows the list with the new experience in it.
  void _goToList() {
    if (widget.openedFromList) {
      // The list is underneath; `true` tells it to reload.
      Navigator.pop(context, true);
    } else {
      // A new list screen fetches fresh data in its initState().
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ExperienceListScreen()),
      );
    }
  }

  /// Shared look for every field on this page.
  InputDecoration _decoration(String label, String hint, {Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      suffixIcon: suffix,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(5)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tambah Pengalaman',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: const LeftDrawer(),
      body: SafeArea(
        child: Form(
          key: _formKey,
          // Scrolls when the screen is short or the keyboard is open,
          // so every field and the Simpan button stay reachable.
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                // Keeps fields a readable width on desktop and Chrome.
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      decoration: _decoration(
                        'Judul',
                        'Contoh: Asisten Dosen PBP',
                      ),
                      textInputAction: TextInputAction.next,
                      onChanged: (value) => setState(() => _title = value),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Judul tidak boleh kosong!';
                        }
                        if (value.trim().length > _titleMaxLength) {
                          return 'Judul maksimal $_titleMaxLength karakter!';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      decoration: _decoration(
                        'Deskripsi',
                        'Ceritakan peran dan kontribusimu',
                      ),
                      maxLines: 3,
                      keyboardType: TextInputType.multiline,
                      onChanged: (value) =>
                          setState(() => _description = value),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Deskripsi tidak boleh kosong!';
                        }
                        if (value.trim().length < 10) {
                          return 'Deskripsi minimal 10 karakter!';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      decoration: _decoration('Kategori', 'Pilih kategori'),
                      initialValue: _category,
                      // The value is what Django stores (`part-time`), the
                      // child is what the user sees (`Part-Time`).
                      items: Experience.categories.entries
                          .map(
                            (c) => DropdownMenuItem(
                              value: c.key,
                              child: Text(c.value),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => setState(() => _category = value!),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      decoration: _decoration(
                        'Thumbnail (opsional)',
                        'https://contoh.com/gambar.png',
                      ),
                      keyboardType: TextInputType.url,
                      onChanged: (value) => setState(() => _thumbnail = value),
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        // Thumbnail is optional, like blank=True in Django.
                        if (text.isEmpty) return null;
                        final uri = Uri.tryParse(text);
                        if (uri == null ||
                            !(uri.scheme == 'http' || uri.scheme == 'https') ||
                            !uri.hasAuthority) {
                          return 'Thumbnail harus berupa URL valid (https://...)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _startController,
                      readOnly: true,
                      decoration: _decoration(
                        'Tanggal Mulai',
                        'Pilih tanggal',
                        suffix: const Icon(Icons.calendar_today),
                      ),
                      onTap: _pickStartDate,
                      validator: (_) => _startDate == null
                          ? 'Tanggal mulai tidak boleh kosong!'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _endController,
                      readOnly: true,
                      decoration: _decoration(
                        'Tanggal Selesai (opsional)',
                        'Kosongkan jika masih berlangsung',
                        suffix: _endDate == null
                            ? const Icon(Icons.event)
                            : IconButton(
                                tooltip: 'Hapus tanggal selesai',
                                icon: const Icon(Icons.clear),
                                onPressed: _clearEndDate,
                              ),
                      ),
                      onTap: _pickEndDate,
                      validator: (_) {
                        if (_endDate != null &&
                            _startDate != null &&
                            _endDate!.isBefore(_startDate!)) {
                          return 'Tanggal selesai tidak boleh sebelum tanggal mulai!';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    Align(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .primary,
                          foregroundColor: Colors.white,
                        ),
                        // Disabled while waiting, so it isn't sent twice.
                        onPressed: _isSubmitting ? null : _submit,
                        child: _isSubmitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Simpan'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

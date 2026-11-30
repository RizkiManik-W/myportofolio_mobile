import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/utils/format.dart';
import 'package:provider/provider.dart';

/// Shows every field of one experience. The thumbnail is only shown when
/// the experience has one.
///
/// When logged in, a delete button sends `DELETE /api/v1/experiences/<id>/`
/// and pops `true`, so the list knows to reload.
class ExperienceDetailScreen extends StatefulWidget {
  const ExperienceDetailScreen({required this.experience, super.key});

  final Experience experience;

  @override
  State<ExperienceDetailScreen> createState() => _ExperienceDetailScreenState();
}

class _ExperienceDetailScreenState extends State<ExperienceDetailScreen> {
  bool _isDeleting = false;

  Future<bool> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus pengalaman?'),
        content: Text(
          '"${widget.experience.title}" akan dihapus permanen dari Django.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _delete() async {
    if (!await _confirmDelete() || !mounted) return;

    final auth = context.read<AuthState>();
    final api = context.read<ApiClient>();
    final token = auth.token;
    // Logged out while the dialog was open; the button is gone now.
    if (token == null) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      await api.deleteExperience(widget.experience.id!, token: token);
      if (!mounted) return;
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 404) {
        // Already deleted (for example from the website): same result.
        Navigator.pop(context, true);
      } else if (e.statusCode == 401) {
        await auth.logout();
        _showError('Sesi kamu sudah berakhir. Silakan login lagi.');
      } else if (e.statusCode == 403) {
        _showError('Hanya pemilik portofolio yang bisa menghapus (403).');
      } else {
        _showError('Gagal menghapus pengalaman (${e.statusCode}).');
      }
    } catch (_) {
      if (!mounted) return;
      _showError('Tidak bisa terhubung ke server. Apakah Django berjalan?');
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final experience = widget.experience;
    // watch: the delete button appears or disappears on login/logout.
    final isLoggedIn = context.watch<AuthState>().isLoggedIn;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          experience.title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (isLoggedIn && experience.id != null)
            _isDeleting
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),
                  )
                : IconButton(
                    tooltip: 'Hapus pengalaman',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: _delete,
                  ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (experience.thumbnail.isNotEmpty) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        experience.thumbnail,
                        height: 200,
                        fit: BoxFit.cover,
                        // A broken link shows an icon instead of crashing.
                        errorBuilder: (context, error, stackTrace) =>
                            const SizedBox(
                              height: 200,
                              child: Center(
                                child: Icon(Icons.broken_image, size: 48),
                              ),
                            ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Text(
                    experience.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      Chip(label: Text(experience.categoryLabel)),
                      if (experience.isOngoing)
                        const Chip(label: Text('Masih berlangsung')),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _DetailRow(
                    label: 'Description',
                    value: experience.description,
                  ),
                  _DetailRow(
                    label: 'Start Date',
                    value: formatDate(experience.startedAt),
                  ),
                  _DetailRow(
                    label: 'End Date',
                    value: experience.endedAt == null
                        ? 'Sekarang'
                        : formatDate(experience.endedAt!),
                  ),
                  _DetailRow(label: 'Thumbnail', value: experience.thumbnail),
                  _DetailRow(
                    label: 'Stars',
                    value: experience.starCount.toString(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          SelectableText(value.isEmpty ? '-' : value),
        ],
      ),
    );
  }
}

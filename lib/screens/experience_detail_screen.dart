import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/utils/format.dart';

/// Shows every field of one experience. The thumbnail is only shown when
/// the experience has one.
class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({required this.experience, super.key});

  final Experience experience;

  @override
  Widget build(BuildContext context) {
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

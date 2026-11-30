import 'package:flutter_test/flutter_test.dart';
import 'package:myportofolio_mobile/models/experience.dart';

void main() {
  group('Experience JSON', () {
    test('fromJson reads the snake_case keys from Django', () {
      final experience = Experience.fromJson({
        'id': '7f1c2a3e-0000-4000-8000-000000000002',
        'title': 'Teaching Assistant',
        'description': 'Helped run PBP labs',
        'category': 'part-time',
        'thumbnail': 'https://example.com/ta.png',
        'started_at': '2026-02-01T00:00:00Z',
        'ended_at': '2026-06-30T00:00:00Z',
        'star_count': 4,
        // Extra fields from the serializer are ignored.
        'is_starred': false,
      });

      expect(experience.id, '7f1c2a3e-0000-4000-8000-000000000002');
      expect(experience.title, 'Teaching Assistant');
      expect(experience.description, 'Helped run PBP labs');
      expect(experience.category, 'part-time');
      expect(experience.categoryLabel, 'Part-Time');
      expect(experience.thumbnail, 'https://example.com/ta.png');
      expect(experience.startedAt, DateTime.utc(2026, 2, 1));
      expect(experience.endedAt, DateTime.utc(2026, 6, 30));
      expect(experience.starCount, 4);
      expect(experience.isOngoing, isFalse);
    });

    test('null thumbnail and ended_at: empty string and ongoing', () {
      final experience = Experience.fromJson({
        'id': 'abc',
        'title': 'Current job',
        'description': 'Still working here',
        'started_at': '2026-01-01T00:00:00Z',
        'thumbnail': null,
        'ended_at': null,
      });

      expect(experience.thumbnail, '');
      expect(experience.category, 'full-time');
      expect(experience.starCount, 0);
      expect(experience.isOngoing, isTrue);
    });

    test('toJson uses snake_case and never sends read-only fields', () {
      final experience = Experience(
        id: 'should-not-be-sent',
        starCount: 9,
        title: 'Mobile Intern',
        description: 'Built Flutter apps',
        category: 'internship',
        startedAt: DateTime.utc(2026, 6, 1),
        endedAt: DateTime.utc(2026, 8, 31),
      );

      expect(experience.toJson(), {
        'title': 'Mobile Intern',
        'description': 'Built Flutter apps',
        'category': 'internship',
        'thumbnail': '',
        'started_at': '2026-06-01T00:00:00.000Z',
        'ended_at': '2026-08-31T00:00:00.000Z',
      });
    });

    test('unknown category falls back to the raw value', () {
      final experience = Experience(
        title: 'x',
        description: 'y',
        category: 'astronaut',
        startedAt: DateTime.utc(2026),
      );
      expect(experience.categoryLabel, 'astronaut');
    });
  });
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ping_my_therapist/features/breathing/guided_breathing_screen.dart';
import 'package:ping_my_therapist/features/journal/journal_entry_order.dart';
import 'package:ping_my_therapist/features/mood/mood_tracker_screen.dart';

/// FR-3.2.3 Write Your Thoughts + Access Coping Tools (breathing, mood, journal).
void main() {
  group('FR-3.2.3 guided breathing timing', () {
    BreathingExercise byTitle(String t) =>
        breathingExercises.firstWhere((e) => e.title == t);

    test('Box Breathing is a 4-4-4-4 cycle totalling 4 minutes', () {
      final box = byTitle('Box Breathing');
      expect(box.cycleSeconds, 16);
      expect(box.totalSeconds, 240); // 16s * 15 cycles
      expect(box.rhythmLabel, '4 · 4 · 4 · 4');
      expect(box.includesBreathHold, isTrue);
    });

    test('4-7-8 Breathing has the expected per-cycle length', () {
      final b = byTitle('4-7-8 Breathing');
      expect(b.cycleSeconds, 19); // 4 + 7 + 8
      expect(b.totalSeconds, 76); // 19s * 4 cycles
      expect(b.rhythmLabel, '4 · 7 · 8');
    });

    test('every bundled exercise has positive timing and at least one phase', () {
      expect(breathingExercises, isNotEmpty);
      for (final e in breathingExercises) {
        expect(e.phases, isNotEmpty, reason: e.title);
        expect(e.cycles, greaterThan(0), reason: e.title);
        expect(e.totalSeconds, greaterThan(0), reason: e.title);
      }
    });

    test('hold phases are identified, non-hold are not', () {
      expect(holdFull4.isHold, isTrue);
      expect(holdEmpty4.isHold, isTrue);
      expect(inhale4.isHold, isFalse);
      expect(exhale4.isHold, isFalse);
    });
  });

  group('FR-3.2.3 mood scoring and labelling', () {
    int scoreFor(String mood) =>
        MoodCheckinEntry.fromMap({'moods': [mood]}).wellbeingScore;

    test('each SRS mood label maps to its wellbeing score', () {
      expect(scoreFor('Grounded & Growing'), 5);
      expect(scoreFor('Light & Clear'), 4);
      expect(scoreFor('Chaotic & Scattered'), 3);
      expect(scoreFor('Wired & On edge'), 3);
      expect(scoreFor('Cloudy & Low'), 2);
      expect(scoreFor('Heavy & Drowning'), 1);
    });

    test('an unknown mood defaults to a neutral score of 3', () {
      expect(scoreFor('Something Else'), 3);
    });

    test('stored moodScale is inverted and clamped over label scoring', () {
      // moodScale 1 (best) -> 5 ; moodScale 5 (worst) -> 1 ; out of range clamps.
      expect(MoodCheckinEntry.fromMap({'moodScale': 1}).wellbeingScore, 5);
      expect(MoodCheckinEntry.fromMap({'moodScale': 5}).wellbeingScore, 1);
      expect(MoodCheckinEntry.fromMap({'moodScale': 99}).wellbeingScore, 1);
    });

    test('label joins multiple moods and falls back when empty', () {
      expect(
        MoodCheckinEntry.fromMap({'moods': ['Light & Clear', 'Cloudy & Low']}).label,
        'Light & Clear · Cloudy & Low',
      );
      expect(MoodCheckinEntry.fromMap({}).label, 'Mood check-in');
    });

    test('displayMood overrides the mood list when present', () {
      expect(
        MoodCheckinEntry.fromMap({'displayMood': 'Custom', 'moods': ['Cloudy & Low']}).label,
        'Custom',
      );
    });

    test('Firestore Timestamp is converted to DateTime', () {
      final ts = Timestamp.fromDate(DateTime.utc(2026, 1, 2, 3));
      final entry = MoodCheckinEntry.fromMap({'moods': [], 'timestamp': ts});
      // Firestore Timestamp.toDate() yields local time; compare the instant.
      expect(entry.timestamp!.toUtc(), DateTime.utc(2026, 1, 2, 3));
    });
  });

  group('FR-3.2.3 journal entry ordering', () {
    test('parses Timestamp, DateTime, ISO string and rejects junk', () {
      expect(journalEntryDate(Timestamp.fromDate(DateTime.utc(2026, 5, 1)))?.toUtc(),
          DateTime.utc(2026, 5, 1));
      expect(journalEntryDate(DateTime.utc(2026, 5, 1)), DateTime.utc(2026, 5, 1));
      expect(journalEntryDate('2026-05-01T00:00:00Z'), DateTime.utc(2026, 5, 1));
      expect(journalEntryDate('not-a-date'), isNull);
      expect(journalEntryDate(null), isNull);
      expect(journalEntryDate(42), isNull);
    });

    test('sorts newest first with undated (pending) entries last', () {
      final older = {'timestamp': '2026-01-01T00:00:00Z'};
      final newer = {'timestamp': '2026-06-01T00:00:00Z'};
      final pending = <String, dynamic>{'timestamp': null};

      final list = [older, pending, newer]..sort(compareJournalEntries);
      expect(list.first, newer);
      expect(list.last, pending);
    });

    test('two undated entries compare equal', () {
      expect(compareJournalEntries({'timestamp': null}, {'timestamp': null}), 0);
    });
  });
}

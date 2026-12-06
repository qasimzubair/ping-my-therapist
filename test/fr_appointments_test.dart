import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ping_my_therapist/features/appointments/appointment_service.dart';

/// FR-3.2.6 Browse Therapist Directory + FR-3.2.7 Book Therapist Consultation.
/// Covers the pure parsing/validation logic (TherapistInfo, AppointmentModel,
/// duplicate-request guard). Firestore reads/writes are verified manually.
void main() {
  group('FR-3.2.6 TherapistInfo.fromMap defaults', () {
    test('fills safe defaults for a sparse document', () {
      final t = TherapistInfo.fromMap({});
      expect(t.name, 'Unknown Therapist');
      expect(t.email, isEmpty);
      expect(t.specializations, isEmpty);
      expect(t.yearsOfExperience, 0);
      expect(t.availability, isEmpty);
    });

    test('reads a populated document and normalises availability', () {
      final t = TherapistInfo.fromMap({
        'uid': 'th-1',
        'name': 'Dr. A',
        'specializations': ['PTSD', 'Addiction'],
        'yearsOfExperience': 8,
        'availability': [
          {'day': 'Sunday', 'enabled': true, 'start': '10:00', 'end': '14:00'},
        ],
      });
      expect(t.uid, 'th-1');
      expect(t.specializations, ['PTSD', 'Addiction']);
      expect(t.yearsOfExperience, 8);
      expect(t.availability.single['dayOfWeek'], 0); // Sunday -> 0
    });
  });

  group('FR-3.2.6 availability normalisation edge cases', () {
    test('disabled day-name slots are dropped', () {
      final out = TherapistInfo.normalizeAvailability([
        {'day': 'Monday', 'enabled': false, 'start': '09:00', 'end': '10:00'},
      ]);
      expect(out, isEmpty);
    });

    test('out-of-range and unknown days are dropped; defaults applied', () {
      final out = TherapistInfo.normalizeAvailability([
        {'dayOfWeek': 8},
        {'day': 'Neverday'},
        {'dayOfWeek': 3}, // no times -> defaults
      ]);
      expect(out, [
        {'dayOfWeek': 3, 'startTime': '09:00', 'endTime': '17:00'},
      ]);
    });

    test('day-name Monday..Saturday map to 1..6', () {
      const names = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
      for (var i = 0; i < names.length; i++) {
        final out = TherapistInfo.normalizeAvailability([
          {'day': names[i], 'enabled': true, 'start': '09:00', 'end': '17:00'},
        ]);
        expect(out.single['dayOfWeek'], i + 1, reason: names[i]);
      }
    });
  });

  group('FR-3.2.7 AppointmentModel.fromMap', () {
    test('status is lower-cased and duration defaults to 60', () {
      final a = AppointmentModel.fromMap('id1', {'status': 'Pending'});
      expect(a.status, 'pending');
      expect(a.duration, 60);
      expect(a.type, 'individual');
      expect(a.patientId, isEmpty);
    });

    test('invalid scheduledAt falls back to a usable DateTime (not thrown)', () {
      final a = AppointmentModel.fromMap('id2', {'scheduledAt': 'garbage'});
      expect(a.scheduledAt, isA<DateTime>());
    });

    test('Firestore Timestamp scheduledAt is parsed', () {
      final when = DateTime.utc(2026, 10, 7, 13);
      final a = AppointmentModel.fromMap('id3', {'scheduledAt': Timestamp.fromDate(when)});
      expect(a.scheduledAt.toUtc(), when);
    });
  });

  group('FR-3.2.7 duplicate-request guard', () {
    final slot = DateTime.utc(2026, 10, 8, 12);

    test('a pending slot within 5 minutes for the same therapist is a duplicate', () {
      final appts = [
        {
          'therapistUid': 'th-1',
          'status': 'pending',
          'scheduledAt': Timestamp.fromDate(slot.add(const Duration(minutes: 2))),
        },
      ];
      expect(containsPendingAppointment(appts, 'th-1', slot), isTrue);
    });

    test('different therapist, confirmed status, or >=5 min are not duplicates', () {
      final appts = [
        {'therapistUid': 'other', 'status': 'pending', 'scheduledAt': Timestamp.fromDate(slot)},
        {'therapistUid': 'th-1', 'status': 'confirmed', 'scheduledAt': Timestamp.fromDate(slot)},
        {
          'therapistUid': 'th-1',
          'status': 'pending',
          'scheduledAt': Timestamp.fromDate(slot.add(const Duration(minutes: 5))),
        },
      ];
      expect(containsPendingAppointment(appts, 'th-1', slot), isFalse);
    });
  });
}

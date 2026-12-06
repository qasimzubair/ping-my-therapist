import 'package:flutter_test/flutter_test.dart';
import 'package:ping_my_therapist/core/auth/password_policy.dart';

/// FR-3.2.1 User Registration and Authentication — password policy
/// (SRS Expanded UC-01, Special Requirements: 8+ chars, upper, lower, number,
/// symbol, no spaces, no common words).
void main() {
  group('FR-3.2.1 password policy — boundaries', () {
    test('accepts the minimum valid 8-char password', () {
      // Exactly 8 chars, one of each required class, no space, not common.
      expect(validateNewPassword('Aa1\$bcde'), isNull);
    });

    test('rejects a 7-char password that is otherwise valid', () {
      expect(validateNewPassword('Aa1\$bcd'), isNotNull);
    });

    test('rejects every listed common term regardless of case', () {
      for (final term in ['Password1!', 'Qwerty1!a', 'Welcome1!', 'Letmein1!', 'Admin1!aa']) {
        expect(validateNewPassword(term), isNotNull, reason: term);
      }
    });

    test('rejects a common term embedded in a longer password', () {
      expect(validateNewPassword('MyPassword1!'), isNotNull);
    });

    test('rejects any whitespace character', () {
      for (final pw in ['Aa1\$ bcde', 'Aa1\$\tbcde', 'Aa1\$\nbcde']) {
        expect(validateNewPassword(pw), isNotNull, reason: pw);
      }
    });

    test('accepts a variety of non-alphanumeric symbols', () {
      for (final sym in ['!', '@', '#', '%', '^', '&', '*', '-', '_', '?']) {
        expect(validateNewPassword('Abcd1234$sym'), isNull, reason: sym);
      }
    });

    test('returns a non-empty user-facing message on failure', () {
      final msg = validateNewPassword('weak');
      expect(msg, isNotNull);
      expect(msg!.trim(), isNotEmpty);
    });
  });
}

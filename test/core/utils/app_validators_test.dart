import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/utils/app_validators.dart';

void main() {
  group('AppValidators Normalization & Masking', () {
    test('normalizeMobile10Digits strips +91, 91, 0 prefixes and spaces', () {
      expect(AppValidators.normalizeMobile10Digits('+91 98765 43210'), '9876543210');
      expect(AppValidators.normalizeMobile10Digits('919876543210'), '9876543210');
      expect(AppValidators.normalizeMobile10Digits('09876543210'), '9876543210');
      expect(AppValidators.normalizeMobile10Digits('9876543210'), '9876543210');
    });

    test('normalizeEmailOrMobile keeps emails and normalizes phone digits', () {
      expect(
        AppValidators.normalizeEmailOrMobile('  reader@example.com  '),
        'reader@example.com',
      );
      expect(
        AppValidators.normalizeEmailOrMobile('+91 98765-43210'),
        '9876543210',
      );
    });

    test('maskMobileForDisplay masks middle digits cleanly', () {
      expect(
        AppValidators.maskMobileForDisplay('9876543210'),
        '+91 98XXX XXX10',
      );
    });
  });

  group('AppValidators Auth & KYC Rules', () {
    test('indianMobile requires valid 10-digit number starting with 6-9', () {
      expect(AppValidators.indianMobile(''), isNotNull);
      expect(AppValidators.indianMobile('1234567890'), isNotNull);
      expect(AppValidators.indianMobile('5876543210'), isNotNull);
      expect(AppValidators.indianMobile('987654321'), isNotNull);
      expect(AppValidators.indianMobile('9876543210'), isNull);
      expect(AppValidators.indianMobile('6000000001'), isNull);
    });

    test('emailOrMobile validates email and 10-digit mobile accurately', () {
      expect(AppValidators.emailOrMobile(''), isNotNull);
      expect(AppValidators.emailOrMobile('not-an-email'), isNotNull);
      expect(AppValidators.emailOrMobile('12345'), isNotNull);
      expect(AppValidators.emailOrMobile('user@tknowage.in'), isNull);
      expect(AppValidators.emailOrMobile('9876543210'), isNull);
    });

    test('strongPassword enforces length, uppercase, lowercase, digit, symbol', () {
      expect(AppValidators.strongPassword('short'), isNotNull);
      expect(AppValidators.strongPassword('alllowercase1@'), contains('uppercase'));
      expect(AppValidators.strongPassword('ALLUPPERCASE1@'), contains('lowercase'));
      expect(AppValidators.strongPassword('NoDigitsHere@'), contains('number'));
      expect(AppValidators.strongPassword('NoSpecialChar1'), contains('special'));
      expect(AppValidators.strongPassword('SecurePass@123'), isNull);
    });

    test('dob checks calendar bounds, future dates, and minimum age >= 13', () {
      final refDate = DateTime(2026, 11, 27);
      expect(AppValidators.dob('', nowOverride: refDate), isNotNull);
      expect(AppValidators.dob('31/02/2000', nowOverride: refDate), isNotNull);
      expect(AppValidators.dob('01/01/2030', nowOverride: refDate), isNotNull);
      expect(AppValidators.dob('01/01/2020', nowOverride: refDate), isNotNull);
      expect(AppValidators.dob('15/08/1998', nowOverride: refDate), isNull);
    });

    test('pincode, otpCode, aadhaar, pan, and ifsc validators enforce rules', () {
      expect(AppValidators.pincode('208001'), isNull);
      expect(AppValidators.pincode('000001'), isNotNull);
      expect(AppValidators.otpCode('123456'), isNull);
      expect(AppValidators.otpCode('12345'), isNotNull);
      expect(AppValidators.aadhaarNumber('123456789012'), isNull);
      expect(AppValidators.aadhaarNumber('12345'), isNotNull);
      expect(AppValidators.panNumber('ABCDE1234F'), isNull);
      expect(AppValidators.panNumber('INVALID'), isNotNull);
      expect(AppValidators.ifscCode('HDFC0001234'), isNull);
      expect(AppValidators.ifscCode('HDFC1234567'), isNotNull);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/profile/data/repositories/mock_profile_repository.dart';

void main() {
  group('MockProfileRepository Tests', () {
    late MockProfileRepository repository;

    setUp(() {
      repository = MockProfileRepository();
    });

    test('getUserProfile returns default profile data', () async {
      final user = await repository.getUserProfile();

      expect(user.name, 'Alex Rivers');
      expect(user.email, 'alex.rivers@example.com');
      expect(user.membershipStatus, 'Premium Member');
      expect(user.kycStatus, 'Verified');
      expect(user.booksRented, 14);
      expect(user.booksListed, 6);
      expect(user.totalSaved, 3200.00);
      expect(user.notificationsEnabled, true);
      expect(user.darkModeEnabled, false);
      expect(user.isEmpty, false);
    });

    test('updateProfile updates name and email', () async {
      await repository.updateProfile(
        name: 'Jordan Smith',
        email: 'jordan@example.com',
      );

      final user = await repository.getUserProfile();
      expect(user.name, 'Jordan Smith');
      expect(user.email, 'jordan@example.com');
    });

    test('updatePreferences updates notifications and darkMode flags',
        () async {
      await repository.updatePreferences(
        notificationsEnabled: false,
        darkModeEnabled: true,
      );

      final user = await repository.getUserProfile();
      expect(user.notificationsEnabled, false);
      expect(user.darkModeEnabled, true);
    });

    test('throws ServerFailure when shouldThrow is true', () async {
      final failingRepo = MockProfileRepository(shouldThrow: true);

      expect(
        () => failingRepo.getUserProfile(),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('returns empty profile when returnEmpty is true', () async {
      final emptyRepo = MockProfileRepository(returnEmpty: true);

      final user = await emptyRepo.getUserProfile();
      expect(user.isEmpty, true);
      expect(user.name, isEmpty);
    });
  });
}

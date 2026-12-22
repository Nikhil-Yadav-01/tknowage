import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/auth/domain/models/auth_session.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:tknowage/features/books/data/dto/book_dtos.dart';
import 'package:tknowage/features/books/data/repositories/mock_my_books_repository.dart';
import 'package:tknowage/features/books/data/repositories/my_books_repository_provider.dart';
import 'package:tknowage/features/books/domain/repositories/my_books_repository.dart';
import 'package:tknowage/features/books/presentation/add_book_screen.dart';

class _SpyMyBooksRepository extends MockMyBooksRepository {
  AddBookRequestDto? lastRequest;

  @override
  Future<void> addListing(AddBookRequestDto request) async {
    lastRequest = request;
    await super.addListing(request);
  }
}

class _TestVerifiedSessionNotifier extends AuthSessionNotifier {
  @override
  AuthSession build() => const AuthSession(
        user: AuthUser(
          id: 'u_verified',
          name: 'Verified Lister',
          email: 'lister@example.com',
          phoneNumber: '9876543210',
          token: 'jwt_verified',
          isPhoneVerified: true,
          isKycVerified: true,
        ),
        isGuest: false,
      );
}

Widget createAddBookTestApp({MyBooksRepository? repository}) {
  return ProviderScope(
    overrides: [
      authSessionProvider.overrideWith(_TestVerifiedSessionNotifier.new),
      myBooksRepositoryProvider.overrideWithValue(
        repository ?? MockMyBooksRepository(),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const AddBookScreen(),
    ),
  );
}

void main() {
  group('AddBookScreen Widget Tests', () {
    testWidgets('renders all core listing fields and controls', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createAddBookTestApp());
      await tester.pumpAndSettle();

      expect(find.text('List a Book for Readers'), findsOneWidget);
      expect(find.text('Book Title *'), findsOneWidget);
      expect(find.text('Author Name *'), findsOneWidget);
      expect(find.text('Description & Notes *'), findsOneWidget);
      expect(find.text('ISBN (Optional)'), findsOneWidget);
      expect(find.text('Edition (Optional)'), findsOneWidget);
      expect(find.text('Translator Name (Optional)'), findsOneWidget);
      expect(find.text('Take Photo'), findsOneWidget);
      expect(find.text('From Gallery'), findsOneWidget);
      expect(find.text('Donation'), findsOneWidget);
      expect(find.text('Sale Price (₹) *'), findsOneWidget);
      expect(find.text('Rent / Day (₹) *'), findsOneWidget);
      expect(find.text('Condition'), findsOneWidget);
      expect(find.text('Available Online'), findsOneWidget);
      expect(find.text('Physical Pickup'), findsOneWidget);
      expect(find.text('Publish Listing'), findsOneWidget);
    });

    testWidgets('shows validation errors when submitting empty form', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createAddBookTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Publish Listing'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter book title'), findsOneWidget);
      expect(find.text('Please enter author name'), findsOneWidget);
      expect(find.text('Description cannot be empty.'), findsOneWidget);
    });

    testWidgets('toggles stock stepper quantity up and down', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createAddBookTestApp());
      await tester.pumpAndSettle();

      expect(find.text('1'), findsOneWidget);

      // Increment
      await tester.tap(find.byIcon(Icons.add_circle_outline_rounded));
      await tester.pumpAndSettle();
      expect(find.text('2'), findsOneWidget);

      // Decrement
      await tester.tap(find.byIcon(Icons.remove_circle_outline_rounded));
      await tester.pumpAndSettle();
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('submits valid listing request through MyBooksRepository', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final spyRepo = _SpyMyBooksRepository();
      await tester.pumpWidget(createAddBookTestApp(repository: spyRepo));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Book Title *'),
        'Clean Code',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Author Name *'),
        'Robert C. Martin',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Description & Notes *'),
        'Clean hardcover copy with minor shelf wear.',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Sale Price (₹) *'),
        '499',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Rent / Day (₹) *'),
        '20',
      );

      await tester.tap(find.text('Publish Listing'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(spyRepo.lastRequest, isNotNull);
      expect(spyRepo.lastRequest!.title, 'Clean Code');
      expect(spyRepo.lastRequest!.author, 'Robert C. Martin');
      expect(
        spyRepo.lastRequest!.description,
        'Clean hardcover copy with minor shelf wear.',
      );
      expect(spyRepo.lastRequest!.price, 499.0);
      expect(spyRepo.lastRequest!.rentPerDay, 20.0);

      // Allow snackbar progress animation timer to complete cleanly.
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('Donation listing type hides Sale Price and Rent inputs', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final spyRepo = _SpyMyBooksRepository();
      await tester.pumpWidget(createAddBookTestApp(repository: spyRepo));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Donation'));
      await tester.pumpAndSettle();

      expect(find.text('Sale Price (₹) *'), findsNothing);
      expect(find.text('Rent / Day (₹) *'), findsNothing);
      expect(
        find.text('This book will be listed as free. Readers only pay delivery.'),
        findsOneWidget,
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Book Title *'),
        'Free Classics',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Author Name *'),
        'Public Domain',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Description & Notes *'),
        'Complete classic collection in good condition.',
      );

      await tester.tap(find.text('Publish Listing'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(spyRepo.lastRequest, isNotNull);
      expect(spyRepo.lastRequest!.listingType, 4);
      expect(spyRepo.lastRequest!.price, 0.0);
      expect(spyRepo.lastRequest!.rentPerDay, isNull);

      await tester.pump(const Duration(seconds: 5));
    });
  });
}

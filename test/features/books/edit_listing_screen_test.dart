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
import 'package:tknowage/features/books/domain/models/listed_book.dart';
import 'package:tknowage/features/books/domain/models/listing_form_data.dart';
import 'package:tknowage/features/books/presentation/edit_listing_screen.dart';

class _SpyEditRepository extends MockMyBooksRepository {
  UpdateListingRequestDto? lastUpdate;

  @override
  Future<ListingEditDraft> getListingForEdit(ListedBook book) async {
    return ListingEditDraft(
      listingId: book.listingId ?? 42,
      title: book.title,
      author: 'Frank Herbert',
      status: book.status,
      price: 499.0,
      rentPerDay: 18.0,
      listingTypeId: 3,
      condition: 'Good',
      isOnlineAvailable: true,
      isPhysicalAvailable: false,
      latitude: 26.85,
      longitude: 80.95,
      stock: 3,
      coverImage: '/images/books/dune.jpg',
      images: const ['/images/books/dune_back.jpg'],
      description: 'First hardcover printing',
    );
  }

  @override
  Future<void> updateListing(
    ListedBook book,
    UpdateListingRequestDto request,
  ) async {
    lastUpdate = request;
    await super.updateListing(book, request);
  }
}

class _VerifiedAuthNotifier extends AuthSessionNotifier {
  @override
  AuthSession build() => const AuthSession(
        user: AuthUser(
          id: 'u1',
          name: 'Verified User',
          email: 'v@example.com',
          phoneNumber: '9876543210',
          token: 'jwt',
          isPhoneVerified: true,
          isKycVerified: true,
        ),
        isGuest: false,
      );
}

void main() {
  testWidgets('hydrates live draft, preserves media/location, and saves update',
      (tester) async {
    tester.view.physicalSize = const Size(1000, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final spy = _SpyEditRepository();
    const book = ListedBook(
      listingId: 42,
      title: 'Dune',
      location: 'Lucknow',
      status: 'Available',
      earned: '₹500',
      imageUrl: 'https://api.tknowage.in/images/books/dune.jpg',
      type: ListingStatus.available,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authSessionProvider.overrideWith(_VerifiedAuthNotifier.new),
          myBooksRepositoryProvider.overrideWithValue(spy),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const EditListingScreen(book: book),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Edit Listing'), findsOneWidget);
    expect(find.text('Dune'), findsOneWidget);
    expect(find.text('Frank Herbert'), findsOneWidget);
    expect(find.text('499'), findsOneWidget);
    expect(find.text('18'), findsOneWidget);
    expect(find.text('First hardcover printing'), findsOneWidget);
    expect(find.text('Save Changes'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Sale Price (₹) *'),
      '550',
    );
    await tester.tap(find.text('Save Changes'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(spy.lastUpdate, isNotNull);
    expect(spy.lastUpdate!.price, 550.0);
    expect(spy.lastUpdate!.rentPerDay, 18.0);
    expect(spy.lastUpdate!.listingTypeId, 3);
    expect(spy.lastUpdate!.isPhysicalAvailable, isFalse);
    expect(spy.lastUpdate!.latitude, 26.85);
    expect(spy.lastUpdate!.longitude, 80.95);
    expect(spy.lastUpdate!.images, ['/images/books/dune_back.jpg']);
    expect(spy.lastUpdate!.coverImage, '/images/books/dune.jpg');
    expect(spy.lastUpdate!.description, 'First hardcover printing');
  });

  testWidgets('requires non-empty description before saving edits',
      (tester) async {
    tester.view.physicalSize = const Size(1000, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final spy = _SpyEditRepository();
    const book = ListedBook(
      listingId: 42,
      title: 'Dune',
      location: 'Lucknow',
      status: 'Available',
      earned: '₹500',
      imageUrl: 'https://api.tknowage.in/images/books/dune.jpg',
      type: ListingStatus.available,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authSessionProvider.overrideWith(_VerifiedAuthNotifier.new),
          myBooksRepositoryProvider.overrideWithValue(spy),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const EditListingScreen(book: book),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Description & Notes *'), findsOneWidget);
    expect(find.text('Description & Notes (Optional)'), findsNothing);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description & Notes *'),
      '   ',
    );
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Description cannot be empty.'), findsOneWidget);
    expect(spy.lastUpdate, isNull);
  });
}

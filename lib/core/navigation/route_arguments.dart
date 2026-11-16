import '../../features/explore/presentation/widgets/search_models.dart';
import '../../features/kyc/presentation/verification_status_screen.dart';
import '../../features/wallet/presentation/widgets/payout_method_tile.dart';

class BookDetailsArgs {
  final String bookTitle;
  final String author;
  final double? buyPrice;
  final double? rentPrice;

  const BookDetailsArgs({
    required this.bookTitle,
    required this.author,
    this.buyPrice,
    this.rentPrice,
  });
}

class BookCartArgs {
  final String bookTitle;
  final String author;
  final double price;
  final bool isRental;

  const BookCartArgs({
    required this.bookTitle,
    required this.author,
    required this.price,
    this.isRental = false,
  });
}

class BookCheckoutArgs {
  final String bookTitle;
  final double total;
  final bool isRental;

  const BookCheckoutArgs({
    required this.bookTitle,
    required this.total,
    this.isRental = false,
  });
}

class ReturnBookArgs {
  final String bookTitle;
  final String author;
  final String dueText;
  final String? bookImageUrl;

  const ReturnBookArgs({
    required this.bookTitle,
    required this.author,
    required this.dueText,
    this.bookImageUrl,
  });
}

class PastRentalDetailsArgs {
  final String bookTitle;
  final String imageUrl;
  final String returnedDate;
  final String totalPaid;

  const PastRentalDetailsArgs({
    required this.bookTitle,
    required this.imageUrl,
    required this.returnedDate,
    required this.totalPaid,
  });
}

class SearchResultsArgs {
  final String initialQuery;
  final List<SearchBookItem> books;
  final List<SearchFilterChipData> activeFilters;

  const SearchResultsArgs({
    required this.initialQuery,
    required this.books,
    this.activeFilters = const [],
  });
}

class ConfirmLocationArgs {
  final String? initialAddress;
  final String? initialDetails;

  const ConfirmLocationArgs({
    this.initialAddress,
    this.initialDetails,
  });
}

class PaymentVerificationArgs {
  final String bankName;
  final String accountLast4;
  final String accountHolder;
  final String accountType;
  final String ifsc;

  const PaymentVerificationArgs({
    required this.bankName,
    required this.accountLast4,
    required this.accountHolder,
    required this.accountType,
    required this.ifsc,
  });
}

class VerificationStatusArgs {
  final KycReviewStatus status;
  final String? capturedSelfiePath;
  final bool submissionConfirmed;

  const VerificationStatusArgs({
    this.status = KycReviewStatus.underReview,
    this.capturedSelfiePath,
    this.submissionConfirmed = false,
  });
}

class PayoutMethodsArgs {
  final PayoutMethodItem? initialBank;
  final String? initialUpi;
  final bool defaultToUpi;

  const PayoutMethodsArgs({
    this.initialBank,
    this.initialUpi,
    this.defaultToUpi = false,
  });
}

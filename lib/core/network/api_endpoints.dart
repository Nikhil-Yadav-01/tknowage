/// Centralized Production API Endpoints for T9A (tknowage)
/// Matches live server: https://api.tknowage.in
class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'https://api.tknowage.in';

  /// Normalizes relative server media paths (e.g. `/images/books/a.jpg`) and
  /// cleartext `http://api.tknowage.in/...` URLs onto HTTPS [baseUrl].
  static String resolveMediaUrl(String? rawUrl) {
    final trimmed = rawUrl?.trim() ?? '';
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('https://')) return trimmed;
    if (trimmed.startsWith('http://api.tknowage.in')) {
      return trimmed.replaceFirst('http://', 'https://');
    }
    if (trimmed.startsWith('http://')) return trimmed;
    if (trimmed.startsWith('/')) return '$baseUrl$trimmed';
    return '$baseUrl/$trimmed';
  }

  // ==========================================
  // 1. Authentication & OTP
  // ==========================================
  static const String sendOtp = '/send/otp';
  static const String verifyOtp = '/verify/otp';
  static const String register = '/api/Auth/register';
  static const String login = '/api/Auth/login';
  static const String forgetPassword = '/api/Auth/forget-password';
  static const String profile = '/api/Auth/Profile';
  static const String changePassword = '/api/Auth/change-password';
  static const String roles = '/api/Auth/roles';
  static const String checkReferralCode = '/api/Auth/CheckReferralCode';
  static const String myReferrals = '/api/Auth/MyReferrals';

  // ==========================================
  // 2. Books & Catalog
  // ==========================================
  static const String nearbyBooks = '/api/books/nearby';
  static String bookDetails(int listingId) => '/api/books/details/$listingId';
  static const String categories = '/api/books/categorie';
  static const String listingTypes = '/api/books/ListingType';
  static const String addBook = '/api/books/add-book';
  static const String addBookBulk = '/api/books/add-book-bulk';
  static String updateListing(int listingId) => '/api/books/update-listing/$listingId';
  static const String userListedBooks = '/api/books/Get/user-listed-books';

  // ==========================================
  // 3. Shopping Cart
  // ==========================================
  static const String cartAdd = '/api/cart/cart/add';
  static const String cartGet = '/api/cart/cart/get';
  static const String cartRemove = '/api/cart/cart/remove';

  // ==========================================
  // 4. Wishlist
  // ==========================================
  static const String wishlistAdd = '/api/books/wishlist/add';
  static const String wishlistGet = '/api/books/wishlist';
  static const String wishlistRemove = '/api/books/wishlist/remove';

  // ==========================================
  // 5. User Delivery Addresses
  // ==========================================
  static const String addressAdd = '/api/UserAddress/add';
  static String addressUpdate(int id) => '/api/UserAddress/update/$id';
  static const String addressGet = '/api/UserAddress/get';

  // ==========================================
  // 6. Orders, Checkout & Razorpay Payments
  // ==========================================
  static const String orderCheckout = '/api/Order/Order/Checkout';
  static const String orderCreate = '/api/Order/Order/Create';
  static const String createRazorpayOrder = '/api/Order/Order/CreateRazorpayOrder';
  static const String verifyRazorpayPayment = '/api/Order/Order/VerifyRazorpayPayment';
  static const String updatePaymentStatus = '/api/Order/Order/UpdatePaymentStatus';
  static const String processRefund = '/api/Order/Order/Refund';
  static const String userOrders = '/api/Order/Order/user';
  static String orderInvoice(int orderId) => '/api/Order/Invoice/$orderId';
  static String downloadOrderInvoice(int orderId) =>
      '/api/Order/Invoice/$orderId/download';
  static const String rentRequestMyOrders = '/api/RentRequest/my-orders';
  static String rentReturnQuote(int orderId) => '/api/RentReturn/quote/$orderId';
  static const String rentReturnCreate = '/api/RentReturn/create';
  static const String rentReturnMy = '/api/RentReturn/my';
  static String rentReturnInvoiceDownload(String returnNo) =>
      '/api/RentReturn/invoice/${Uri.encodeComponent(returnNo)}/download';
  static const String hubActive = '/api/Hub/active';
  static const String myMembershipPurchases = '/api/MembershipPurchase/my';
  static String membershipQuote(int planId) =>
      '/api/MembershipPurchase/quote/$planId';
  static const String membershipPurchaseCreate =
      '/api/MembershipPurchase/create';
  static const String membershipPurchaseVerify =
      '/api/MembershipPurchase/verify';
  static String membershipInvoiceDownload(String purchaseNo) =>
      '/api/MembershipPurchase/invoice/${Uri.encodeComponent(purchaseNo)}/download';
  static const String updateRentalCondition = '/api/Order/Order/UpdateRentalBookCondition';
  static const String adminOrders = '/api/Order/Order/admin';

  // ==========================================
  // 7. Coupons & Discounts
  // ==========================================
  static const String coupons = '/api/Coupon';
  static const String applyCoupon = '/api/Coupon/apply-coupon';

  // ==========================================
  // 8. Membership Subscriptions
  // ==========================================
  static const String getMemberships = '/api/Membership/get-memberships';
  static String getMembershipById(int id) => '/api/Membership/get-membership-by-id/$id';
  static const String createMembership = '/api/Membership/create-membership';
  static String updateMembership(int id) => '/api/Membership/$id';

  // ==========================================
  // 9. Reader Dashboard & Recommendations
  // ==========================================
  static const String readerDashboard = '/api/ReaderDashboard';
  static const String membershipBenefits = '/api/ReaderDashboard/membership-benefits';
  static const String addReadingHistory = '/api/ReaderRecommendation/AddReadingHistory';
  static const String readerRecommendations = '/api/ReaderRecommendation/Recommendations';

  // ==========================================
  // 10. Book Movement Tracking
  // ==========================================
  static const String addMovement = '/api/BookTracking/AddMovement';
  static String getBookMovement(int bookId) => '/api/BookTracking/$bookId';

  // ==========================================
  // 11. KYC Verification
  // ==========================================
  static const String submitKyc = '/api/KYC/kyc/submit';

  // ==========================================
  // 12. Book Donations
  // ==========================================
  static const String submitDonation = '/api/DonationBook/SubmitDonation';
  static const String getDonations = '/api/DonationBook/GetDonations';
  static const String updateDonationStatus = '/api/DonationBook/UpdateDonationStatus';

  // ==========================================
  // 13. Feedback & Reviews
  // ==========================================
  static const String addReview = '/api/review/review/add';
  static String getReviews(int bookId) => '/api/review/reviews/$bookId';

  // ==========================================
  // 14. File Upload & Asset Management
  // ==========================================
  static const String uploadImages = '/api/FileUploadDelete/upload-images';
  static const String deleteUploadedImage = '/api/FileUploadDelete/delete-uploaded-image';

  // ==========================================
  // 15. Seller Invoices & Reports
  // ==========================================
  static const String sellerInvoices = '/api/Seller/Invoice';
  static String sellerInvoiceDetails(int orderId) => '/api/Seller/Invoice/$orderId';
  static String downloadInvoice(int orderId) => '/api/Seller/Invoice/$orderId/download';
  static const String sellerRevenue = '/api/SellerReport/Revenue';
  static const String sellerRentals = '/api/SellerReport/Rentals';
  static const String sellerSales = '/api/SellerReport/Sales';
  static const String sellerTransactions = '/api/SellerReport/Transactions';

  // ==========================================
  // 15B. GST & Business Billing
  // ==========================================
  static const String gstStates = '/api/Gst/states';
  static const String gstBillingProfile = '/api/Gst/billing-profile';

  // ==========================================
  // 16. Admin & Moderation
  // ==========================================
  static const String adminUserCounts = '/api/admin/dashboard/user-counts';
  static const String adminDailySales = '/api/admin/reports/daily-sales';
  static const String adminTransactions = '/api/admin/reports/transactions';
  static const String adminCouponApplicableOn = '/api/admin/coupon-applicable-on';
  static const String adminKycList = '/api/admin/kyc';
  static const String adminKycUpdate = '/api/admin/kyc/update';
  static const String adminBlockUser = '/api/admin/block-user';
  static const String adminGetAllUsers = '/api/admin/GetAllUser';
  static String adminDeleteReview(int reviewId) => '/api/admin/review/delete/$reviewId';
  static const String adminCreateCoupon = '/api/admin/create/coupon';
  static const String adminPricingRules = '/api/PricingRules/Create';

  // ==========================================
  // 17. Notifications & Firebase Push (Live Backend Routes)
  // ==========================================
  static const String notifications = '/api/Notification';
  static const String notificationsCount = '/api/Notification/count';
  static String markNotificationRead(String id) => '/api/Notification/$id/read';
  static const String markAllNotificationsRead = '/api/Notification/read-all';

  static const String pushRegisterToken = '/api/Push/register-token';
  static const String pushUnregisterToken = '/api/Push/unregister-token';
  static const String pushTest = '/api/Push/test';

  // ==========================================
  // 18. Book QR Scanning & Security Deposit Return
  // ==========================================
  static String listerScanLookup(String code) =>
      '/api/ListerScan/scan/${Uri.encodeComponent(code)}';
  static const String listerScanOut = '/api/ListerScan/scan-out';
  static const String listerScanIn = '/api/ListerScan/scan-in';
  static String listerOrderDelivered(int orderId) =>
      '/api/ListerScan/orders/$orderId/delivered';
  static const String listerScanChecks = '/api/ListerScan/checks';
  static String listerCheckComplete(int id) =>
      '/api/ListerScan/checks/$id/complete';

  static String bookScanLookup(String code) =>
      '/api/BookScan/scan/${Uri.encodeComponent(code)}';
  static const String bookScanOut = '/api/BookScan/scan-out';
  static const String bookScanIn = '/api/BookScan/scan-in';

  static String securityDepositOrderReturned(int orderId) =>
      '/api/SecurityDeposit/orders/$orderId/returned';
}

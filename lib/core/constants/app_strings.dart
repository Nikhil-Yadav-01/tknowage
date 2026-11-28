/// Centralized UI Strings & Content Tokens across the T9A App.
/// Facilitates consistent copy, single-point editing, and localization readiness.
class AppStrings {
  AppStrings._();

  // App & Branding
  static const String appName = 'T9A';
  static const String appTagline = 'Modern Cafe Culture & Book Sharing';

  // Navigation
  static const String navHome = 'Home';
  static const String navExplore = 'Explore';
  static const String navMyBooks = 'My Books';
  static const String navWallet = 'Wallet';
  static const String navProfile = 'Profile';

  // Common Action Buttons
  static const String continueAction = 'Continue';
  static const String login = 'Login';
  static const String signUp = 'Sign Up';
  static const String verify = 'Verify';
  static const String verifying = 'Verifying...';
  static const String saveChanges = 'Save Changes';
  static const String addAddress = 'Add Address';
  static const String delete = 'Delete';
  static const String cancel = 'Cancel';
  static const String done = 'Done';
  static const String retry = 'Retry';
  static const String search = 'Search';
  static const String clear = 'Clear';
  static const String proceedToCheckout = 'Proceed to Checkout';

  // Auth Screen Copy
  static const String welcomeBack = 'Welcome Back';
  static const String authSubtitle =
      'Continue your literary journey in our modern cafe culture space.';
  static const String usernameOrEmail = 'Username or Email';
  static const String emailOrMobileLabel = 'Email or 10-digit Mobile';
  static const String hintEnterUsername = 'Enter your username';
  static const String hintEmailOrMobile = '9876543210 or you@example.com';
  static const String password = 'Password';
  static const String forgotPassword = 'Forgot Password?';
  static const String hintPassword = '••••••••';
  static const String continueWithGoogle = 'Continue with Google';
  static const String continueWithApple = 'Continue with Apple';
  static const String newToApp = 'New to T9A? ';
  static const String alreadyHaveAccount = 'Already have an account? ';
  static const String loginAction = 'Log In';
  static const String termsNotice =
      'By continuing, you agree to our Terms of Service and Privacy Policy.';
  static const String otpTitle = 'Verify Identity';
  static const String otpSubtitle = 'Enter the 6-digit code sent to ';
  static const String resendIn = 'Resend in ';
  static const String resendNow = 'Resend Now';
  static const String changeMobileNumber = 'Change mobile number';
  static const String kycIntegrationPending = 'KYC screen integration pending';
  static const String googleLoginPending = 'Google login integration pending';
  static const String appleLoginPending = 'Apple login integration pending';

  // Signup Step 1
  static const String signupTitleStep1 = 'Create Your Account';
  static const String signupSubtitleStep1 =
      "Let's start with your personal details.";
  static const String fullName = 'Full Name';
  static const String hintFullName = 'Alex Reader';
  static const String mobileNumber = 'Mobile Number';
  static const String hintMobile = '9876543210';
  static const String emailAddress = 'Email Address';
  static const String hintEmail = 'alex@example.com';
  static const String dob = 'Date of Birth';
  static const String hintDob = 'DD/MM/YYYY';
  static const String selectDobError = 'Please select your date of birth';

  // Signup Step 2
  static const String signupTitleStep2 = 'Account Security & Role';
  static const String signupSubtitleStep2 =
      "Secure your account and tell us how you'll be participating in the T9A community.";
  static const String useCurrentLocation = 'Use Current Location';
  static const String confirmPassword = 'Confirm Password';
  static const String selectUserType = 'Select User Type';
  static const String hintUserType = 'Enter your role';
  static const String city = 'City';
  static const String hintCity = 'Enter City';
  static const String state = 'State';
  static const String hintState = 'Enter State';
  static const String pincode = 'Pincode';
  static const String hintPincode = '6 digits';
  static const String locationCoordinates = 'Location Coordinates';
  static const String goBack = 'Go Back';

  // Signup Step 3
  static const String signupTitleStep3 = 'Personalize Your Library';
  static const String signupSubtitleStep3 =
      'Help us curate the perfect bookshelf for your taste and reading habits.';
  static const String favoriteCategories = 'Favorite Book Categories';
  static const String preferredLanguages = 'Preferred Languages';
  static const String readingHabitLabel = 'Reading Habit';
  static const String stayUpdated = 'Stay Updated';
  static const String pushNotifications = 'Push Notifications';
  static const String emailNewsletters = 'Email Newsletters';
  static const String whatsAppUpdates = 'WhatsApp Updates';
  static const String back = 'Back';
  static const String communityDivider = 'T9A Community';

  // Signup Step 4
  static const String signupTitleStep4 = 'Confirm Your Location';
  static const String hintSetLocation = 'Set your location';
  static const String nearbyServiceAvailable = 'Nearby Service Available';

  // Signup Step 5
  static const String welcomeToApp = 'Welcome to T9A!';
  static const String signupSuccessMessage =
      'Your account has been created successfully. Join the community and start your reading journey.';
  static const String completeKyc = 'Complete KYC';
  static const String exploreBooks = 'Explore Books';
  static const String otpVerifiedTitle = 'Verified Successfully';
  static const String otpVerifiedSubtitle =
      'Welcome back to the T9A collection. Redirecting to your library...';
  static const String kycLaterNotice =
      'You can complete your profile and KYC later in Settings.';

  // Signup Step Titles (Main Screen)
  static const String stepPersonalDetails = 'Personal Details';
  static const String stepAccountAddress = 'Account & Address';
  static const String stepPreferences = 'Preferences';
  static const String stepLocation = 'Location';
  static const String stepCompleted = 'Completed';
  static const String stepCounter = 'Step {current} of {total}';
  static const String percentComplete = '{percent}% Complete';

  // Home & Explore
  static const String searchBooksHint = 'Search by title, author, ISBN...';
  static const String booksRented = 'Books Rented';
  static const String activeRental = 'Active Rental';
  static const String booksListed = 'Books Listed';
  static const String earnings = 'Earnings';
  static const String trendingNow = 'Trending Now';
  static const String popularCafes = 'Popular Cafes';
  static const String filterAll = 'All';

  // Book Details & Cart
  static const String reviewYourBooks = 'Review Your Books';
  static const String deliveryDetails = 'Delivery Details';
  static const String subtotal = 'Subtotal';
  static const String total = 'Total';
  static const String demoCheckoutNotice =
      'Demo checkout only. No payment or order is submitted.';

  // Wallet & Payouts
  static const String bankDetails = 'Bank Details';
  static const String verifyAccount = 'Verify Account';
  static const String payoutSchedule = 'Payout Schedule';
  static const String securePayouts = 'Secure Payouts';
  static const String addAnotherAccount = 'ADD ANOTHER ACCOUNT';

  // KYC & Location
  static const String aadhaarVerification = 'Aadhaar Verification';
  static const String kycStatus = 'KYC Status';
  static const String savedAddresses = 'Saved Addresses';
  static const String confirmLocation = 'Confirm Location';
  static const String rentalDetails = 'Rental Details';

  // Form Validation & Errors
  static const String booksIntegrationPending =
      'Books screen integration pending';
  static const String selectLocationFirst =
      'Please confirm your location first.';
  static const String locationSelected = 'Current location selected.';
  static const String selectDob = 'Select Date of Birth';

  // Form Validation & Errors
  static const String requiredField = 'Required';
  static const String enterValidName = 'Please enter your full name';
  static const String nameTooShort = 'Enter at least 3 characters';
  static const String enterValidPhone = 'Enter 10-digit mobile number';
  static const String enterEmail = 'Please enter email address';
  static const String enterValidEmail = 'Enter valid email address';
  static const String enterPassword = 'Please enter password';
  static const String passwordTooShort =
      'Password must be at least 8 characters';
  static const String confirmPasswordError = 'Please confirm password';
  static const String passwordsMismatch = 'Passwords do not match';
  static const String enterPincode = 'Please enter pincode';
  static const String enterValidPincode = 'Enter valid 6-digit pincode';
  static const String enterValidAddress = 'Enter delivery address';
  static const String accountMismatch = 'Account numbers do not match';
}

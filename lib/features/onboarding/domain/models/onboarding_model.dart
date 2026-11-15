class OnboardingModel {
  final String title;
  final String subtitle;
  final String image;
  final String buttonText;
  final bool showSecondaryButton;
  final String secondaryButtonText;
  final bool showRentalCards;

  const OnboardingModel({
    required this.title,
    required this.subtitle,
    required this.image,
    required this.buttonText,
    this.showSecondaryButton = false,
    this.secondaryButtonText = '',
    this.showRentalCards = false,
  });
}

const List<OnboardingModel> onboardingPages = <OnboardingModel>[
  OnboardingModel(
    title: 'Thousands of Books,\nOne App',
    subtitle:
        'Explore a vast library across fiction, technology, business, and competitive exams.',
    image: 'assets/images/onboarding1.png',
    buttonText: 'Next',
  ),
  OnboardingModel(
    title: 'Rent or Buy Your\nFavourite Books',
    subtitle:
        'Flexible day-wise rental periods that fit your reading pace and budget.',
    image: 'assets/images/onboarding2.png',
    buttonText: 'Next',
    showRentalCards: true,
  ),
  OnboardingModel(
    title: 'Earn From Books\nYou Already Own',
    subtitle:
        'List your books for rent or sale and drop them off at the nearest T9A partner café.',
    image: 'assets/images/onboarding3.png',
    buttonText: 'Next',
  ),
  OnboardingModel(
    title: 'Visit Nearby\nBook Cafés',
    subtitle:
        'A network of cozy cafés for seamless pickups, returns, and deep reading sessions.',
    image: 'assets/images/onboarding4.png',
    buttonText: 'Get Started',
    showSecondaryButton: true,
    secondaryButtonText: 'I Already Have an Account',
  ),
];

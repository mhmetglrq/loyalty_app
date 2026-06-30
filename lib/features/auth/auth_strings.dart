abstract class AuthStrings {
  static const String appTitle = 'LoyaltyPlus';
  static const String splashTitle = 'LoyaltyPlus';
  static const String splashSubtitle = 'Treasures await in every transaction.';
  static const String splashLoading = 'Awakening your guild profile...';
  static const String onboardingOneTitle = 'Earn like a hero';
  static const String onboardingOneBody =
      'Scan merchant codes, complete quests, and watch your points rise.';
  static const String onboardingTwoTitle = 'Claim legendary loot';
  static const String onboardingTwoBody =
      'Redeem vouchers, gifts, and discounts from the rewards vault.';
  static const String onboardingThreeTitle = 'Track every victory';
  static const String onboardingThreeBody =
      'Follow your tier journey, campaigns, and recent transactions in one place.';
  static const String onboardingSkip = 'Skip';
  static const String onboardingContinue = 'Continue';
  static const String loginTitle = 'Enter the guild';
  static const String loginSubtitle =
      'Use your email or phone number to receive a one-time verification code.';
  static const String otpTitle = 'Enter verification code';
  static const String otpSubtitle =
      'We sent a 6-digit code to your selected channel. Enter it to continue.';
  static const String profileTitle = 'Forge your profile';
  static const String profileSubtitle =
      'Complete your guild record to unlock the full loyalty experience.';
  static const String email = 'Email';
  static const String phone = 'Phone';
  static const String identifier = 'Email or phone';
  static const String identifierHint = 'hero@loyaltyplus.app';
  static const String phoneHint = '+90 555 123 45 67';
  static const String defaultPhone = '+905551110000';
  static const String displayName = 'Full name';
  static const String photo = 'Profile photo';
  static const String photoHint = 'Avatar stub';
  static const String sendCode = 'Send code';
  static const String verifyCode = 'Verify code';
  static const String completeProfile = 'Complete profile';
  static const String signOut = 'Sign out';
  static const String resendCode = 'Resend code';
  static const String switchMethod = 'Switch method';
  static const String loading = 'Loading...';
  static const String profileReady = 'Your profile is ready.';
  static const String authCompleted = 'Authentication complete.';
  static const String resendAvailable = 'You can request another code now.';
  static const String invalidIdentifier =
      'Enter a valid email or phone number.';
  static const String invalidOtp = 'Enter the 6-digit verification code.';
  static const String requestOtpFirst = 'Request a new OTP first.';
  static const String codeSent = 'Code sent successfully.';
  static const String photoAction = 'Rotate avatar';
  static const String complete = 'Complete';
  static const List<String> avatarOptions = <String>[
    'Moon crest',
    'Golden helm',
    'Ruby sigil',
  ];

  static String resendCountdown(int seconds) => 'Resend in ${seconds}s';
  static String maskedDestination(String destination) =>
      'Code sent to $destination';
  static String welcomeUser(String name) => 'Welcome, $name';
  static String otpHint(int digits) => 'Enter the $digits-digit code';
  static String profileFor(String identifier) => 'Register $identifier';
}

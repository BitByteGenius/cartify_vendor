class AppStrings {
  AppStrings._();

  static const String appName = 'OjiKart Vendor';
  static const String appTagline = 'Your Everyday Freshness Partner';

  // Auth strings
  static const String signInTitle = 'Vendor Portal Sign In';
  static const String signInSubtitle =
      'Sign in with your Super Admin–provisioned vendor credentials to manage your assigned city.';
  static const String emailOrMobileLabel = 'Email or Mobile Number';
  static const String emailOrMobileHint = 'vendor@cartify.com or 9876543210';
  static const String passwordLabel = 'Password';
  static const String rememberIdentifier = 'Remember email or mobile';
  static const String forgotPassword = 'Forgot Password?';
  static const String signIn = 'Sign In';

  static const String forgotPasswordTitle = 'Reset Vendor Password';
  static const String forgotPasswordSubtitle =
      'Enter your registered vendor email address and we will send you a password reset link.';
  static const String sendResetLink = 'Send Reset Link';
  static const String resetPasswordTitle = 'Create New Password';
  static const String resetPasswordSubtitle =
      'Enter the reset token from your email and choose a strong new password.';
  static const String resetPasswordButton = 'Update Password';

  static const String sessionExpiredMessage =
      'Your session has expired. Please sign in again.';
  static const String cityLockedTooltip =
      'Assigned by Super Admin. Vendors cannot change their assigned city.';
}

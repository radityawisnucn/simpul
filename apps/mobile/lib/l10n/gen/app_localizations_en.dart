// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Simpul';

  @override
  String get welcomeTryDemo => 'Try without an account';

  @override
  String get welcomeNotice =>
      'Personal finance tracker. Not a bank. No real money moves.';

  @override
  String get errorGeneric => 'Could not reach the server. Try again.';

  @override
  String get demoRateLimited =>
      'Too many demo starts from this network. Try again in a while.';

  @override
  String get login => 'Log in';

  @override
  String get register => 'Sign up';

  @override
  String get back => 'Back';

  @override
  String get logout => 'Log out';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldPassword => 'Password';

  @override
  String get fieldName => 'Name';

  @override
  String get loginToRegister => 'No account yet? Sign up';

  @override
  String get registerToLogin => 'Already have an account? Log in';

  @override
  String get loginInvalid => 'Wrong email or password.';

  @override
  String get registerFailed => 'Could not sign up with this email.';

  @override
  String get passwordTooShort => 'Password must be at least 10 characters.';

  @override
  String get passwordTooCommon =>
      'This password is too common. Choose another.';

  @override
  String get passwordTooLong => 'Password is too long.';

  @override
  String get emailInvalid => 'Enter a valid email address.';

  @override
  String get nameRequired => 'Enter your name.';

  @override
  String get nameTooLong => 'Name is too long.';

  @override
  String get fieldRequired => 'Required.';

  @override
  String get fieldInvalid => 'Check this field.';

  @override
  String homeGreeting(String name) {
    return 'Hi, $name';
  }

  @override
  String get googleSignIn => 'Continue with Google';

  @override
  String get googleFailed => 'Could not sign in with Google. Try again.';

  @override
  String get fieldNewPassword => 'New password';

  @override
  String get setPasswordHint => 'Add a password to also log in with email.';

  @override
  String get setPassword => 'Save password';

  @override
  String get passwordSaved =>
      'Password saved. You can now log in with email too.';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get forgotPasswordTitle => 'Forgot password';

  @override
  String get forgotPasswordHint => 'We will email you a 6-digit code.';

  @override
  String get sendCode => 'Send code';

  @override
  String get resetCodeSent =>
      'If the email is registered, a code has been sent to it.';

  @override
  String get fieldCode => 'Code';

  @override
  String get resetPassword => 'Save password';

  @override
  String get otpInvalid => 'The code is wrong or has expired.';

  @override
  String get passwordResetDone => 'Password updated. Please sign in.';

  @override
  String get fieldCurrentPassword => 'Current password';

  @override
  String get changePassword => 'Change password';

  @override
  String get passwordChanged => 'Password updated.';

  @override
  String get passwordWrong => 'Wrong password.';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete account?';

  @override
  String get deleteAccountBody => 'All your data will be deleted permanently.';

  @override
  String get deleteAccountGoogleHint => 'Sign in with Google again to confirm.';

  @override
  String get cancel => 'Cancel';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get loginSubtitle => 'Welcome back.';

  @override
  String get hintEmail => 'you@email.com';

  @override
  String get registerTitle => 'Create account';

  @override
  String get registerSubtitle => 'So your data opens on your other devices.';

  @override
  String get passwordHelper => 'At least 10 characters.';

  @override
  String get resetCodeTitle => 'Check your email';

  @override
  String get resetCodeSubtitle => 'Enter the code and a new password.';

  @override
  String resendIn(String time) {
    return 'Resend in $time';
  }

  @override
  String get resendCode => 'Resend';

  @override
  String get fieldNewPasswordShort => 'New password';

  @override
  String get welcomeHeadline => 'Your money, tied into one knot.';

  @override
  String get welcomeBody =>
      'You record your wallets, pockets, budgets and assets yourself. Simpul ties them into one number: Free Funds.';

  @override
  String get welcomeStart => 'Get started';

  @override
  String get knotWallet => 'Wallet';

  @override
  String get knotPocket => 'Pocket';

  @override
  String get knotBudget => 'Budget';

  @override
  String get knotAsset => 'Assets';

  @override
  String get hintName => 'Nickname';
}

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
  String get freeFundsLabel => 'Free Funds';

  @override
  String get freeFundsAllocate => 'Allocate';

  @override
  String get freeFundsAllSet => 'Every rupiah has an envelope';

  @override
  String get freeFundsNegative => 'Some envelopes hold more than you have';

  @override
  String get freeFundsFix => 'Fix';

  @override
  String amplopSpentOf(String spent, String budget) {
    return '$spent of $budget';
  }

  @override
  String numpadAvailable(String amount) {
    return 'Available $amount';
  }

  @override
  String get pickerCancel => 'Cancel';

  @override
  String get undoAction => 'Undo';

  @override
  String get errorRetry => 'Try again';

  @override
  String errorRequestId(String id) {
    return 'Code: $id';
  }

  @override
  String get offlineBanner =>
      'You are offline. The last loaded data is still readable.';

  @override
  String staleRate(String date) {
    return 'Rate as of $date';
  }

  @override
  String get amplopOverLabel => 'Over by';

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
}

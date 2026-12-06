import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Simpul'**
  String get appTitle;

  /// No description provided for @welcomeTryDemo.
  ///
  /// In en, this message translates to:
  /// **'Try without an account'**
  String get welcomeTryDemo;

  /// No description provided for @welcomeNotice.
  ///
  /// In en, this message translates to:
  /// **'Personal finance tracker. Not a bank. No real money moves.'**
  String get welcomeNotice;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Try again.'**
  String get errorGeneric;

  /// No description provided for @freeFundsLabel.
  ///
  /// In en, this message translates to:
  /// **'Free Funds'**
  String get freeFundsLabel;

  /// No description provided for @freeFundsAllocate.
  ///
  /// In en, this message translates to:
  /// **'Allocate'**
  String get freeFundsAllocate;

  /// No description provided for @freeFundsAllSet.
  ///
  /// In en, this message translates to:
  /// **'Every rupiah has an envelope'**
  String get freeFundsAllSet;

  /// No description provided for @freeFundsNegative.
  ///
  /// In en, this message translates to:
  /// **'Some envelopes hold more than you have'**
  String get freeFundsNegative;

  /// No description provided for @freeFundsFix.
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get freeFundsFix;

  /// No description provided for @amplopSpentOf.
  ///
  /// In en, this message translates to:
  /// **'{spent} of {budget}'**
  String amplopSpentOf(String spent, String budget);

  /// No description provided for @numpadAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available {amount}'**
  String numpadAvailable(String amount);

  /// No description provided for @pickerCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get pickerCancel;

  /// No description provided for @undoAction.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoAction;

  /// No description provided for @errorRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get errorRetry;

  /// No description provided for @errorRequestId.
  ///
  /// In en, this message translates to:
  /// **'Code: {id}'**
  String errorRequestId(String id);

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'You are offline. The last loaded data is still readable.'**
  String get offlineBanner;

  /// No description provided for @staleRate.
  ///
  /// In en, this message translates to:
  /// **'Rate as of {date}'**
  String staleRate(String date);

  /// No description provided for @amplopOverLabel.
  ///
  /// In en, this message translates to:
  /// **'Over by'**
  String get amplopOverLabel;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get login;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get register;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @fieldEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get fieldEmail;

  /// No description provided for @fieldPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get fieldPassword;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// No description provided for @loginToRegister.
  ///
  /// In en, this message translates to:
  /// **'No account yet? Sign up'**
  String get loginToRegister;

  /// No description provided for @registerToLogin.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Log in'**
  String get registerToLogin;

  /// No description provided for @loginInvalid.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password.'**
  String get loginInvalid;

  /// No description provided for @registerFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign up with this email.'**
  String get registerFailed;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 10 characters.'**
  String get passwordTooShort;

  /// No description provided for @passwordTooCommon.
  ///
  /// In en, this message translates to:
  /// **'This password is too common. Choose another.'**
  String get passwordTooCommon;

  /// No description provided for @passwordTooLong.
  ///
  /// In en, this message translates to:
  /// **'Password is too long.'**
  String get passwordTooLong;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailInvalid;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get nameRequired;

  /// No description provided for @nameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name is too long.'**
  String get nameTooLong;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required.'**
  String get fieldRequired;

  /// No description provided for @fieldInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check this field.'**
  String get fieldInvalid;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String homeGreeting(String name);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

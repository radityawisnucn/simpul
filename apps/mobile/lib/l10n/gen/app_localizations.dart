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

  /// No description provided for @stagingBanner.
  ///
  /// In en, this message translates to:
  /// **'STAGING'**
  String get stagingBanner;

  /// No description provided for @welcomeTryDemo.
  ///
  /// In en, this message translates to:
  /// **'Try sample data'**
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

  /// No description provided for @demoRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many demo starts from this network. Try again in a while.'**
  String get demoRateLimited;

  /// No description provided for @errorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in a moment.'**
  String get errorRateLimited;

  /// No description provided for @errorRateLimitedSeconds.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {count, plural, =1{1 second} other{{count} seconds}}.'**
  String errorRateLimitedSeconds(int count);

  /// No description provided for @errorRateLimitedMinutes.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {count, plural, =1{1 minute} other{{count} minutes}}.'**
  String errorRateLimitedMinutes(int count);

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

  /// No description provided for @googleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get googleSignIn;

  /// No description provided for @googleFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in with Google. Try again.'**
  String get googleFailed;

  /// No description provided for @fieldNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get fieldNewPassword;

  /// No description provided for @setPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'A Google account without a password only needs a new one.'**
  String get setPasswordHint;

  /// No description provided for @setPassword.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get setPassword;

  /// No description provided for @passwordSaved.
  ///
  /// In en, this message translates to:
  /// **'Password saved. You can now log in with email too.'**
  String get passwordSaved;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'We will email you a 6-digit code.'**
  String get forgotPasswordHint;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @resetCodeSent.
  ///
  /// In en, this message translates to:
  /// **'If the email is registered, a code has been sent to it.'**
  String get resetCodeSent;

  /// No description provided for @fieldCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get fieldCode;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get resetPassword;

  /// No description provided for @otpInvalid.
  ///
  /// In en, this message translates to:
  /// **'The code is wrong or has expired.'**
  String get otpInvalid;

  /// No description provided for @passwordResetDone.
  ///
  /// In en, this message translates to:
  /// **'Password updated. Please sign in.'**
  String get passwordResetDone;

  /// No description provided for @fieldCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Old password'**
  String get fieldCurrentPassword;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password updated.'**
  String get passwordChanged;

  /// No description provided for @passwordWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong password.'**
  String get passwordWrong;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'All your data will be deleted permanently.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountGoogleHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google again to confirm.'**
  String get deleteAccountGoogleHint;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back.'**
  String get loginSubtitle;

  /// No description provided for @hintEmail.
  ///
  /// In en, this message translates to:
  /// **'you@email.com'**
  String get hintEmail;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerTitle;

  /// No description provided for @passwordHelper.
  ///
  /// In en, this message translates to:
  /// **'At least 10 characters.'**
  String get passwordHelper;

  /// No description provided for @resetCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get resetCodeTitle;

  /// No description provided for @resetCodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the code and a new password.'**
  String get resetCodeSubtitle;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {time}'**
  String resendIn(String time);

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get resendCode;

  /// No description provided for @fieldNewPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get fieldNewPasswordShort;

  /// No description provided for @welcomeHeadline.
  ///
  /// In en, this message translates to:
  /// **'Your money, one *knot.*'**
  String get welcomeHeadline;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'A personal money tracker, not a bank.'**
  String get welcomeBody;

  /// No description provided for @welcomeStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get welcomeStart;

  /// No description provided for @knotPocket.
  ///
  /// In en, this message translates to:
  /// **'Pocket'**
  String get knotPocket;

  /// No description provided for @knotBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get knotBudget;

  /// No description provided for @knotAsset.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get knotAsset;

  /// No description provided for @hintName.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get hintName;

  /// No description provided for @setupStep.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String setupStep(int step, int total);

  /// No description provided for @setupIncomeTitle.
  ///
  /// In en, this message translates to:
  /// **'When do you get paid?'**
  String get setupIncomeTitle;

  /// No description provided for @setupCurrency.
  ///
  /// In en, this message translates to:
  /// **'Budget currency'**
  String get setupCurrency;

  /// No description provided for @setupCurrencyHint.
  ///
  /// In en, this message translates to:
  /// **'{other} Wallets are still tracked, but not split into Budgets.'**
  String setupCurrencyHint(String other);

  /// No description provided for @freqMonthly.
  ///
  /// In en, this message translates to:
  /// **'Once a month'**
  String get freqMonthly;

  /// No description provided for @freqBiweekly.
  ///
  /// In en, this message translates to:
  /// **'Every two weeks'**
  String get freqBiweekly;

  /// No description provided for @freqWeekly.
  ///
  /// In en, this message translates to:
  /// **'Once a week'**
  String get freqWeekly;

  /// No description provided for @freqDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get freqDaily;

  /// No description provided for @setupNextDate.
  ///
  /// In en, this message translates to:
  /// **'Nearest payday'**
  String get setupNextDate;

  /// No description provided for @setupPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get setupPickDate;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get next;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @walletsTitle.
  ///
  /// In en, this message translates to:
  /// **'Wallets you use'**
  String get walletsTitle;

  /// No description provided for @walletsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add them all now. Start with the ones you use most.'**
  String get walletsSubtitle;

  /// No description provided for @walletsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add wallet'**
  String get walletsAdd;

  /// No description provided for @walletsAddMore.
  ///
  /// In en, this message translates to:
  /// **'Add another wallet'**
  String get walletsAddMore;

  /// No description provided for @walletsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total assets'**
  String get walletsTotal;

  /// No description provided for @walletsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 wallet} other{{count} wallets}}'**
  String walletsCount(int count);

  /// No description provided for @walletsLimit.
  ///
  /// In en, this message translates to:
  /// **'You can have at most {max} wallets and pockets.'**
  String walletsLimit(int max);

  /// No description provided for @walletPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a wallet'**
  String get walletPickTitle;

  /// No description provided for @walletSearch.
  ///
  /// In en, this message translates to:
  /// **'Search a bank or e-wallet'**
  String get walletSearch;

  /// No description provided for @walletFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get walletFilterAll;

  /// No description provided for @walletTypeBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get walletTypeBank;

  /// No description provided for @walletTypeEwallet.
  ///
  /// In en, this message translates to:
  /// **'E-wallet'**
  String get walletTypeEwallet;

  /// No description provided for @walletTypeCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get walletTypeCash;

  /// No description provided for @walletPopular.
  ///
  /// In en, this message translates to:
  /// **'Most used'**
  String get walletPopular;

  /// No description provided for @walletOthers.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get walletOthers;

  /// No description provided for @walletNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Nothing found.'**
  String get walletNoMatch;

  /// No description provided for @walletDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get walletDefaultName;

  /// No description provided for @walletBalance.
  ///
  /// In en, this message translates to:
  /// **'Current balance'**
  String get walletBalance;

  /// No description provided for @walletCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get walletCurrency;

  /// No description provided for @walletBudgeted.
  ///
  /// In en, this message translates to:
  /// **'Include in budget'**
  String get walletBudgeted;

  /// No description provided for @walletBudgetedOff.
  ///
  /// In en, this message translates to:
  /// **'Only {currency} wallets can be budgeted.'**
  String walletBudgetedOff(String currency);

  /// No description provided for @walletNameTaken.
  ///
  /// In en, this message translates to:
  /// **'{institution} already has a wallet with this name.'**
  String walletNameTaken(String institution);

  /// No description provided for @walletBalanceMax.
  ///
  /// In en, this message translates to:
  /// **'At most {amount}.'**
  String walletBalanceMax(String amount);

  /// No description provided for @walletDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete wallet'**
  String get walletDelete;

  /// No description provided for @pocketsTitle.
  ///
  /// In en, this message translates to:
  /// **'Split wallets into pockets?'**
  String get pocketsTitle;

  /// No description provided for @pocketsSingle.
  ///
  /// In en, this message translates to:
  /// **'One pocket. You can split it later.'**
  String get pocketsSingle;

  /// No description provided for @pocketDefaultDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get pocketDefaultDaily;

  /// No description provided for @pocketDefaultSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get pocketDefaultSavings;

  /// No description provided for @pocketNumbered.
  ///
  /// In en, this message translates to:
  /// **'Pocket {number}'**
  String pocketNumbered(int number);

  /// No description provided for @pocketAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount in pocket'**
  String get pocketAmount;

  /// No description provided for @pocketAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Pocket'**
  String get pocketAdd;

  /// No description provided for @pocketRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove pocket'**
  String get pocketRemove;

  /// No description provided for @pocketOver.
  ///
  /// In en, this message translates to:
  /// **'{amount} too much.'**
  String pocketOver(String amount);

  /// No description provided for @pocketNameTaken.
  ///
  /// In en, this message translates to:
  /// **'This pocket name is already used.'**
  String get pocketNameTaken;

  /// No description provided for @budgetsTitle.
  ///
  /// In en, this message translates to:
  /// **'What is the money for?'**
  String get budgetsTitle;

  /// No description provided for @budgetsNone.
  ///
  /// In en, this message translates to:
  /// **'No wallet is included in budgets yet. Just continue.'**
  String get budgetsNone;

  /// No description provided for @budgetFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get budgetFood;

  /// No description provided for @budgetTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get budgetTransport;

  /// No description provided for @budgetInternet.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get budgetInternet;

  /// No description provided for @budgetFun.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get budgetFun;

  /// No description provided for @budgetUntilPayday.
  ///
  /// In en, this message translates to:
  /// **'Limit, until payday'**
  String get budgetUntilPayday;

  /// No description provided for @budgetBillDay.
  ///
  /// In en, this message translates to:
  /// **'Bill, monthly on day {day}'**
  String budgetBillDay(int day);

  /// No description provided for @budgetMonthly.
  ///
  /// In en, this message translates to:
  /// **'Limit, monthly'**
  String get budgetMonthly;

  /// No description provided for @budgetOther.
  ///
  /// In en, this message translates to:
  /// **'Another budget'**
  String get budgetOther;

  /// No description provided for @budgetIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get budgetIcon;

  /// No description provided for @budgetEditIcon.
  ///
  /// In en, this message translates to:
  /// **'Change icon'**
  String get budgetEditIcon;

  /// No description provided for @budgetIconName.
  ///
  /// In en, this message translates to:
  /// **'{icon, select, restaurant{Food} local_cafe{Coffee} delivery_dining{Delivery} shopping_basket{Groceries} shopping_bag{Shopping} directions_car{Car} two_wheeler{Motorbike} local_gas_station{Fuel} train{Train} flight{Travel} home{Home} wifi{Internet} smartphone{Phone} bolt{Electricity} receipt_long{Bills} smart_display{Entertainment} favorite{Health} shopping_cart{Monthly shop} egg{Fresh food} ramen_dining{Noodles} local_pizza{Pizza} icecream{Ice cream} cake{Cake} kitchen{Kitchen} directions_bus{Bus} local_taxi{Taxi} directions_bike{Bicycle} local_parking{Parking} build{Service} hotel{Hotel} beach_access{Beach} hiking{Hiking} map{Map} luggage{Luggage} camera_alt{Camera} chair{Furniture} bed{Bedroom} lightbulb{Light} water_drop{Water} propane_tank{Gas} handyman{Repairs} cleaning_services{Cleaning} local_laundry_service{Laundry} yard{Garden} key{Key} router{Home wifi} tv{TV} checkroom{Clothes} watch{Watch} diamond{Jewellery} spa{Skincare} content_cut{Haircut} face{Face} medical_services{Doctor} medication{Medicine} health_and_safety{Insurance} fitness_center{Sport} sports_soccer{Football} pool{Swimming} movie{Films} sports_esports{Games} music_note{Music} confirmation_number{Tickets} palette{Hobby} menu_book{Books} school{Education} cast_for_education{Courses} edit{Stationery} work{Work} devices{Gadgets} headphones{Accessories} apps{Apps} cloud{Cloud} autorenew{Subscriptions} credit_card{Installments} account_balance{Bank} savings{Savings} payments{Cash} gavel{Fines} groups{Friends} celebration{Party} card_giftcard{Gifts} volunteer_activism{Donations} mosque{Mosque} church{Church} elderly{Parents} child_care{Children} toys{Toys} pets{Pets} other{Tag}}'**
  String budgetIconName(String icon);

  /// No description provided for @budgetName.
  ///
  /// In en, this message translates to:
  /// **'Budget name'**
  String get budgetName;

  /// No description provided for @budgetAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get budgetAmount;

  /// No description provided for @budgetDay.
  ///
  /// In en, this message translates to:
  /// **'Due day, 1 to 31'**
  String get budgetDay;

  /// No description provided for @budgetDayInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a day from 1 to 31.'**
  String get budgetDayInvalid;

  /// No description provided for @budgetNameTaken.
  ///
  /// In en, this message translates to:
  /// **'This name is already used.'**
  String get budgetNameTaken;

  /// No description provided for @budgetOverFree.
  ///
  /// In en, this message translates to:
  /// **'Only {amount} is left.'**
  String budgetOverFree(String amount);

  /// No description provided for @budgetRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove budget'**
  String get budgetRemove;

  /// No description provided for @freeFunds.
  ///
  /// In en, this message translates to:
  /// **'Free Funds'**
  String get freeFunds;

  /// No description provided for @freeFundsIn.
  ///
  /// In en, this message translates to:
  /// **'Free Funds in {place}'**
  String freeFundsIn(String place);

  /// No description provided for @freeFundsAmount.
  ///
  /// In en, this message translates to:
  /// **'Free Funds {amount}'**
  String freeFundsAmount(String amount);

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Your money, laid out'**
  String get reviewTitle;

  /// No description provided for @reviewPocket.
  ///
  /// In en, this message translates to:
  /// **'Pocket {name}'**
  String reviewPocket(String name);

  /// No description provided for @reviewNoPocket.
  ///
  /// In en, this message translates to:
  /// **'no pockets'**
  String get reviewNoPocket;

  /// No description provided for @reviewHint.
  ///
  /// In en, this message translates to:
  /// **'You can change this any time from the Wallet tab.'**
  String get reviewHint;

  /// No description provided for @reviewSave.
  ///
  /// In en, this message translates to:
  /// **'Save and start'**
  String get reviewSave;

  /// No description provided for @reviewSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get reviewSaving;

  /// No description provided for @reviewRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get reviewRetry;

  /// No description provided for @reviewErrorLimit.
  ///
  /// In en, this message translates to:
  /// **'This setup has too many Wallets, Pockets or Budgets. Remove some and save again.'**
  String get reviewErrorLimit;

  /// No description provided for @reviewErrorFunds.
  ///
  /// In en, this message translates to:
  /// **'A Budget is larger than the Free Funds of its Pocket. Lower an amount and save again.'**
  String get reviewErrorFunds;

  /// No description provided for @reviewErrorName.
  ///
  /// In en, this message translates to:
  /// **'Two Wallets, Pockets or Budgets share a name. Change one of the names and save again.'**
  String get reviewErrorName;

  /// No description provided for @reviewErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'Something in this setup is not valid. Check the names and amounts, then try again.'**
  String get reviewErrorInvalid;

  /// No description provided for @doneWallets.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 wallet} other{{count} wallets}}, Total assets {amount}'**
  String doneWallets(int count, String amount);

  /// No description provided for @donePockets.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pocket} other{{count} pockets}}'**
  String donePockets(int count);

  /// No description provided for @doneBudgets.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 budget} other{{count} budgets}}'**
  String doneBudgets(int count);

  /// No description provided for @doneHome.
  ///
  /// In en, this message translates to:
  /// **'Go to Home'**
  String get doneHome;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get navWallet;

  /// No description provided for @navAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get navAdd;

  /// No description provided for @navActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get navActivity;

  /// No description provided for @totalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total balance'**
  String get totalBalance;

  /// No description provided for @freeFundsShort.
  ///
  /// In en, this message translates to:
  /// **'Free Funds short by {amount}'**
  String freeFundsShort(String amount);

  /// No description provided for @activeCard.
  ///
  /// In en, this message translates to:
  /// **'Active card'**
  String get activeCard;

  /// No description provided for @switchCard.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get switchCard;

  /// No description provided for @combinedWallets.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 wallet combined} other{{count} wallets combined}}'**
  String combinedWallets(int count);

  /// No description provided for @manageWallets.
  ///
  /// In en, this message translates to:
  /// **'Manage wallets'**
  String get manageWallets;

  /// No description provided for @spent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get spent;

  /// No description provided for @ofIncome.
  ///
  /// In en, this message translates to:
  /// **'of income'**
  String get ofIncome;

  /// No description provided for @ofPlan.
  ///
  /// In en, this message translates to:
  /// **'of plan'**
  String get ofPlan;

  /// No description provided for @percent.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String percent(int value);

  /// No description provided for @budgetLeftOf.
  ///
  /// In en, this message translates to:
  /// **'left of {amount}'**
  String budgetLeftOf(String amount);

  /// No description provided for @budgetOverLimit.
  ///
  /// In en, this message translates to:
  /// **'Over limit by {amount}'**
  String budgetOverLimit(String amount);

  /// No description provided for @recentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent transactions'**
  String get recentTransactions;

  /// No description provided for @noTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get noTransactions;

  /// No description provided for @moneyLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Your Wallet data could not be loaded. Check your connection, then try again.'**
  String get moneyLoadFailed;

  /// No description provided for @moneyStale.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh. The numbers below may be out of date.'**
  String get moneyStale;

  /// No description provided for @failedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load'**
  String get failedTitle;

  /// No description provided for @noTransactionsBody.
  ///
  /// In en, this message translates to:
  /// **'What you record shows up here once you save it.'**
  String get noTransactionsBody;

  /// No description provided for @noTransactionsIn.
  ///
  /// In en, this message translates to:
  /// **'Nothing is recorded in {wallet} yet.'**
  String noTransactionsIn(String wallet);

  /// No description provided for @activityNoMatchBody.
  ///
  /// In en, this message translates to:
  /// **'Change the search or the filters.'**
  String get activityNoMatchBody;

  /// No description provided for @activityAllWallets.
  ///
  /// In en, this message translates to:
  /// **'Show every Wallet'**
  String get activityAllWallets;

  /// No description provided for @activityClear.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get activityClear;

  /// No description provided for @targetsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Name it, set the amount, then put a little aside at a time.'**
  String get targetsEmptyBody;

  /// No description provided for @walletsNoneBody.
  ///
  /// In en, this message translates to:
  /// **'Add where your money is: a bank, an e-wallet or cash.'**
  String get walletsNoneBody;

  /// No description provided for @billsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add the regular ones so none is missed.'**
  String get billsEmptyBody;

  /// No description provided for @nameSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get nameSalary;

  /// No description provided for @nameBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get nameBusiness;

  /// No description provided for @moneyRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get moneyRetry;

  /// No description provided for @recordFirstHint.
  ///
  /// In en, this message translates to:
  /// **'Free Funds and Budgets change as soon as you save.'**
  String get recordFirstHint;

  /// No description provided for @sampleData.
  ///
  /// In en, this message translates to:
  /// **'Sample data'**
  String get sampleData;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @walletsNone.
  ///
  /// In en, this message translates to:
  /// **'No Wallets yet'**
  String get walletsNone;

  /// No description provided for @budgetTarget.
  ///
  /// In en, this message translates to:
  /// **'target {amount}'**
  String budgetTarget(String amount);

  /// No description provided for @moreCards.
  ///
  /// In en, this message translates to:
  /// **'Member cards'**
  String get moreCards;

  /// No description provided for @settingsYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get settingsYou;

  /// No description provided for @settingsProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get settingsProfile;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow device'**
  String get languageSystem;

  /// No description provided for @languageIndonesian.
  ///
  /// In en, this message translates to:
  /// **'Bahasa Indonesia'**
  String get languageIndonesian;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @settingsData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsData;

  /// No description provided for @settingsExport.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get settingsExport;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get addExpense;

  /// No description provided for @addIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get addIncome;

  /// No description provided for @addTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get addTransfer;

  /// No description provided for @addQuickFill.
  ///
  /// In en, this message translates to:
  /// **'Fill the form'**
  String get addQuickFill;

  /// No description provided for @addBudgetLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left of {budget} in {account}'**
  String addBudgetLeft(String budget, String account, String amount);

  /// No description provided for @addFreeAt.
  ///
  /// In en, this message translates to:
  /// **'Free Funds in {account} {amount}'**
  String addFreeAt(String account, String amount);

  /// No description provided for @addBalanceAt.
  ///
  /// In en, this message translates to:
  /// **'{account} balance {amount}'**
  String addBalanceAt(String account, String amount);

  /// No description provided for @addIntoFree.
  ///
  /// In en, this message translates to:
  /// **'Goes to Free Funds in {account}'**
  String addIntoFree(String account);

  /// No description provided for @addInto.
  ///
  /// In en, this message translates to:
  /// **'Goes to {account}'**
  String addInto(String account);

  /// No description provided for @addOverBudget.
  ///
  /// In en, this message translates to:
  /// **'{budget} will be over by {amount}. You can still save.'**
  String addOverBudget(String budget, String amount);

  /// No description provided for @addOverFree.
  ///
  /// In en, this message translates to:
  /// **'Free Funds will be short by {amount}. You can still save.'**
  String addOverFree(String amount);

  /// No description provided for @addShort.
  ///
  /// In en, this message translates to:
  /// **'{account} is short by {amount}.'**
  String addShort(String account, String amount);

  /// No description provided for @addBadAmount.
  ///
  /// In en, this message translates to:
  /// **'This amount cannot be calculated.'**
  String get addBadAmount;

  /// No description provided for @savedUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get savedUndo;

  /// No description provided for @savedUndone.
  ///
  /// In en, this message translates to:
  /// **'Undone'**
  String get savedUndone;

  /// No description provided for @messageDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get messageDone;

  /// No description provided for @messageFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not work'**
  String get messageFailed;

  /// No description provided for @savedUndoneNote.
  ///
  /// In en, this message translates to:
  /// **'Balances are back as they were'**
  String get savedUndoneNote;

  /// No description provided for @savedFrom.
  ///
  /// In en, this message translates to:
  /// **'{amount} · {place}'**
  String savedFrom(String amount, String place);

  /// No description provided for @savedInto.
  ///
  /// In en, this message translates to:
  /// **'{amount} into {place}'**
  String savedInto(String amount, String place);

  /// No description provided for @welcomeSampleNoteBody.
  ///
  /// In en, this message translates to:
  /// **'It is deleted by itself after 24 hours.'**
  String get welcomeSampleNoteBody;

  /// No description provided for @goalPartPaidNote.
  ///
  /// In en, this message translates to:
  /// **'If the money came from this goal, record the expense too.'**
  String get goalPartPaidNote;

  /// No description provided for @savedUndoRefused.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone. The money is already used or the entry has changed.'**
  String get savedUndoRefused;

  /// No description provided for @savedUndoFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not undo. Check your connection and try again.'**
  String get savedUndoFailed;

  /// No description provided for @budgetCoverOpen.
  ///
  /// In en, this message translates to:
  /// **'Cover it'**
  String get budgetCoverOpen;

  /// No description provided for @budgetShort.
  ///
  /// In en, this message translates to:
  /// **'{account} is short {amount}.'**
  String budgetShort(String account, String amount);

  /// No description provided for @budgetShortFree.
  ///
  /// In en, this message translates to:
  /// **'{account} is short {amount}. Free Funds there: {free}.'**
  String budgetShortFree(String account, String amount, String free);

  /// No description provided for @budgetCover.
  ///
  /// In en, this message translates to:
  /// **'Cover {amount} from Free Funds'**
  String budgetCover(String amount);

  /// No description provided for @budgetCoverTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer to this Wallet first'**
  String get budgetCoverTransfer;

  /// No description provided for @budgetCovered.
  ///
  /// In en, this message translates to:
  /// **'{amount} from Free Funds went to {name}'**
  String budgetCovered(String amount, String name);

  /// No description provided for @addSaved.
  ///
  /// In en, this message translates to:
  /// **'{title} {amount} saved'**
  String addSaved(String title, String amount);

  /// No description provided for @addSavedOverspent.
  ///
  /// In en, this message translates to:
  /// **'{cell} is below zero'**
  String addSavedOverspent(String cell);

  /// No description provided for @journalErrorFunds.
  ///
  /// In en, this message translates to:
  /// **'Not enough balance in this Wallet. Lower the amount and try again.'**
  String get journalErrorFunds;

  /// No description provided for @journalErrorArchived.
  ///
  /// In en, this message translates to:
  /// **'This Wallet or Budget is archived. Pick another one.'**
  String get journalErrorArchived;

  /// No description provided for @journalErrorHasPockets.
  ///
  /// In en, this message translates to:
  /// **'This Wallet has Pockets. Pick one of its Pockets.'**
  String get journalErrorHasPockets;

  /// No description provided for @journalErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This Wallet or Budget no longer exists. Pick another one.'**
  String get journalErrorNotFound;

  /// No description provided for @journalErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'Something in this entry is not valid. Check it, then try again.'**
  String get journalErrorInvalid;

  /// No description provided for @addPickBudget.
  ///
  /// In en, this message translates to:
  /// **'Budgets in {account}'**
  String addPickBudget(String account);

  /// No description provided for @categoryFoodDrinks.
  ///
  /// In en, this message translates to:
  /// **'Food & drinks'**
  String get categoryFoodDrinks;

  /// No description provided for @categoryGroceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get categoryGroceries;

  /// No description provided for @categoryTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get categoryTransport;

  /// No description provided for @categoryShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get categoryShopping;

  /// No description provided for @categoryBillsUtilities.
  ///
  /// In en, this message translates to:
  /// **'Bills & utilities'**
  String get categoryBillsUtilities;

  /// No description provided for @categoryHousing.
  ///
  /// In en, this message translates to:
  /// **'Housing'**
  String get categoryHousing;

  /// No description provided for @categoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get categoryHealth;

  /// No description provided for @categoryEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get categoryEntertainment;

  /// No description provided for @categoryEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get categoryEducation;

  /// No description provided for @categorySubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get categorySubscriptions;

  /// No description provided for @categoryFamilyGifts.
  ///
  /// In en, this message translates to:
  /// **'Family & gifts'**
  String get categoryFamilyGifts;

  /// No description provided for @categoryFeesAdmin.
  ///
  /// In en, this message translates to:
  /// **'Fees & admin'**
  String get categoryFeesAdmin;

  /// No description provided for @categoryOtherExpense.
  ///
  /// In en, this message translates to:
  /// **'Other expenses'**
  String get categoryOtherExpense;

  /// No description provided for @categorySalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get categorySalary;

  /// No description provided for @categoryFreelance.
  ///
  /// In en, this message translates to:
  /// **'Freelance'**
  String get categoryFreelance;

  /// No description provided for @categoryBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus'**
  String get categoryBonus;

  /// No description provided for @categoryGiftIncome.
  ///
  /// In en, this message translates to:
  /// **'Gifts'**
  String get categoryGiftIncome;

  /// No description provided for @categoryInterest.
  ///
  /// In en, this message translates to:
  /// **'Interest'**
  String get categoryInterest;

  /// No description provided for @categoryRefund.
  ///
  /// In en, this message translates to:
  /// **'Refunds'**
  String get categoryRefund;

  /// No description provided for @categoryOtherIncome.
  ///
  /// In en, this message translates to:
  /// **'Other income'**
  String get categoryOtherIncome;

  /// No description provided for @addBackspace.
  ///
  /// In en, this message translates to:
  /// **'Delete digit'**
  String get addBackspace;

  /// No description provided for @keyDivide.
  ///
  /// In en, this message translates to:
  /// **'Divide'**
  String get keyDivide;

  /// No description provided for @keyMultiply.
  ///
  /// In en, this message translates to:
  /// **'Multiply'**
  String get keyMultiply;

  /// No description provided for @keySubtract.
  ///
  /// In en, this message translates to:
  /// **'Subtract'**
  String get keySubtract;

  /// No description provided for @keyAdd.
  ///
  /// In en, this message translates to:
  /// **'Plus'**
  String get keyAdd;

  /// No description provided for @activityToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get activityToday;

  /// No description provided for @activityYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get activityYesterday;

  /// No description provided for @activityDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days} days ago'**
  String activityDaysAgo(int days);

  /// No description provided for @activityAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get activityAll;

  /// No description provided for @activityBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance {amount}'**
  String activityBalance(String amount);

  /// No description provided for @activityAllocation.
  ///
  /// In en, this message translates to:
  /// **'Allocated to Budgets'**
  String get activityAllocation;

  /// No description provided for @activityAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Balance adjustment'**
  String get activityAdjustment;

  /// No description provided for @activityOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get activityOpening;

  /// No description provided for @activityReversal.
  ///
  /// In en, this message translates to:
  /// **'Reversal'**
  String get activityReversal;

  /// No description provided for @activityVoided.
  ///
  /// In en, this message translates to:
  /// **'Voided'**
  String get activityVoided;

  /// No description provided for @activityWas.
  ///
  /// In en, this message translates to:
  /// **'Was {amount}'**
  String activityWas(String amount);

  /// No description provided for @reportInflow.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get reportInflow;

  /// No description provided for @reportOutflow.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get reportOutflow;

  /// No description provided for @reportNet.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get reportNet;

  /// No description provided for @reportPrevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get reportPrevMonth;

  /// No description provided for @reportNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get reportNextMonth;

  /// No description provided for @reportEmpty.
  ///
  /// In en, this message translates to:
  /// **'No income or spending.'**
  String get reportEmpty;

  /// No description provided for @reportForeignExcluded.
  ///
  /// In en, this message translates to:
  /// **'Foreign currency transactions have no exchange rate yet, so they are not counted in this report.'**
  String get reportForeignExcluded;

  /// No description provided for @reportForeignExcludedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} foreign currency transaction has no exchange rate yet, so it is not counted in this report.} other{{count} foreign currency transactions have no exchange rate yet, so they are not counted in this report.}}'**
  String reportForeignExcludedCount(int count);

  /// No description provided for @reportRatioTitle.
  ///
  /// In en, this message translates to:
  /// **'How the money is split'**
  String get reportRatioTitle;

  /// No description provided for @reportRatioPeriod.
  ///
  /// In en, this message translates to:
  /// **'This income period'**
  String get reportRatioPeriod;

  /// No description provided for @reportRatioNeeds.
  ///
  /// In en, this message translates to:
  /// **'Needs'**
  String get reportRatioNeeds;

  /// No description provided for @reportRatioWants.
  ///
  /// In en, this message translates to:
  /// **'Wants'**
  String get reportRatioWants;

  /// No description provided for @reportRatioSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get reportRatioSavings;

  /// No description provided for @reportRatioSetAside.
  ///
  /// In en, this message translates to:
  /// **'{amount} set aside'**
  String reportRatioSetAside(String amount);

  /// No description provided for @reportRatioShare.
  ///
  /// In en, this message translates to:
  /// **'{share} · target {target}%'**
  String reportRatioShare(String share, int target);

  /// No description provided for @reportRatioUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Without a Budget kind'**
  String get reportRatioUnassigned;

  /// No description provided for @reportRatioEmpty.
  ///
  /// In en, this message translates to:
  /// **'No spending or saving yet in this income period.'**
  String get reportRatioEmpty;

  /// No description provided for @reportTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'Last six months'**
  String get reportTrendTitle;

  /// No description provided for @reportTrendEmpty.
  ///
  /// In en, this message translates to:
  /// **'No income or spending in these six months.'**
  String get reportTrendEmpty;

  /// No description provided for @reportTrendBar.
  ///
  /// In en, this message translates to:
  /// **'{month}: in {inflow}, out {outflow}'**
  String reportTrendBar(String month, String inflow, String outflow);

  /// No description provided for @journalTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get journalTitle;

  /// No description provided for @journalTypeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get journalTypeIncome;

  /// No description provided for @journalTypeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get journalTypeExpense;

  /// No description provided for @journalTypeBudgets.
  ///
  /// In en, this message translates to:
  /// **'Budget transfer'**
  String get journalTypeBudgets;

  /// No description provided for @journalTypeAccounts.
  ///
  /// In en, this message translates to:
  /// **'Wallet transfer'**
  String get journalTypeAccounts;

  /// No description provided for @journalTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get journalTypeOther;

  /// No description provided for @journalNoNote.
  ///
  /// In en, this message translates to:
  /// **'No note'**
  String get journalNoNote;

  /// No description provided for @journalVoided.
  ///
  /// In en, this message translates to:
  /// **'This transaction was voided.'**
  String get journalVoided;

  /// No description provided for @journalAmended.
  ///
  /// In en, this message translates to:
  /// **'This transaction was replaced by a correction.'**
  String get journalAmended;

  /// No description provided for @journalEditNote.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get journalEditNote;

  /// No description provided for @journalEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get journalEdit;

  /// No description provided for @journalVoid.
  ///
  /// In en, this message translates to:
  /// **'Void transaction'**
  String get journalVoid;

  /// No description provided for @journalVoidTitle.
  ///
  /// In en, this message translates to:
  /// **'Void this transaction?'**
  String get journalVoidTitle;

  /// No description provided for @journalVoidBody.
  ///
  /// In en, this message translates to:
  /// **'Balances go back to how they were before it. The transaction stays in the history, marked as voided.'**
  String get journalVoidBody;

  /// No description provided for @journalVoidConfirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, void it'**
  String get journalVoidConfirm;

  /// No description provided for @journalVoidKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get journalVoidKeep;

  /// No description provided for @journalErrorNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'These choices do not fit this transaction. Check its Wallet and Budget, then try again.'**
  String get journalErrorNotAllowed;

  /// No description provided for @journalNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get journalNote;

  /// No description provided for @journalErrorReversed.
  ///
  /// In en, this message translates to:
  /// **'This transaction is already voided or cannot be voided.'**
  String get journalErrorReversed;

  /// No description provided for @walletFormInstitution.
  ///
  /// In en, this message translates to:
  /// **'Bank or e-wallet'**
  String get walletFormInstitution;

  /// No description provided for @pocketName.
  ///
  /// In en, this message translates to:
  /// **'Pocket name'**
  String get pocketName;

  /// No description provided for @walletRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get walletRename;

  /// No description provided for @walletRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Wallet name'**
  String get walletRenameTitle;

  /// No description provided for @walletAdjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust balance'**
  String get walletAdjust;

  /// No description provided for @walletAdjustTitle.
  ///
  /// In en, this message translates to:
  /// **'Real balance'**
  String get walletAdjustTitle;

  /// No description provided for @walletArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive Wallet'**
  String get walletArchive;

  /// No description provided for @walletArchiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive Wallet {name}?'**
  String walletArchiveTitle(String name);

  /// No description provided for @walletArchiveBody.
  ///
  /// In en, this message translates to:
  /// **'The Wallet and its Pockets are hidden. It must hold nothing first.'**
  String get walletArchiveBody;

  /// No description provided for @pocketErrorArchived.
  ///
  /// In en, this message translates to:
  /// **'This Pocket is already archived. Go back to its Wallet.'**
  String get pocketErrorArchived;

  /// No description provided for @pocketErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This Pocket no longer exists. Go back to its Wallet.'**
  String get pocketErrorNotFound;

  /// No description provided for @pocketErrorNotEmpty.
  ///
  /// In en, this message translates to:
  /// **'This Pocket still holds money or Budgets. Move them first, then try again.'**
  String get pocketErrorNotEmpty;

  /// No description provided for @pocketArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive Pocket'**
  String get pocketArchive;

  /// No description provided for @pocketArchiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive Pocket {name}?'**
  String pocketArchiveTitle(String name);

  /// No description provided for @pocketArchiveBody.
  ///
  /// In en, this message translates to:
  /// **'The Pocket is hidden. Its balance and Budgets must be zero first.'**
  String get pocketArchiveBody;

  /// No description provided for @walletArchiveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get walletArchiveConfirm;

  /// No description provided for @walletErrorNotEmpty.
  ///
  /// In en, this message translates to:
  /// **'This Wallet still holds money or Budgets. Move them first, then try again.'**
  String get walletErrorNotEmpty;

  /// No description provided for @walletErrorLimit.
  ///
  /// In en, this message translates to:
  /// **'The Wallet limit is reached.'**
  String get walletErrorLimit;

  /// No description provided for @errorVersion.
  ///
  /// In en, this message translates to:
  /// **'This was just changed elsewhere. Open it again, then retry.'**
  String get errorVersion;

  /// No description provided for @budgetRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get budgetRename;

  /// No description provided for @budgetRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget name'**
  String get budgetRenameTitle;

  /// No description provided for @budgetEditLimit.
  ///
  /// In en, this message translates to:
  /// **'Edit limit'**
  String get budgetEditLimit;

  /// No description provided for @budgetEditLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget limit (0 for none)'**
  String get budgetEditLimitTitle;

  /// No description provided for @budgetEditTarget.
  ///
  /// In en, this message translates to:
  /// **'Edit target'**
  String get budgetEditTarget;

  /// No description provided for @budgetEditTargetTitle.
  ///
  /// In en, this message translates to:
  /// **'Savings target'**
  String get budgetEditTargetTitle;

  /// No description provided for @budgetArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive Budget'**
  String get budgetArchive;

  /// No description provided for @budgetArchiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive Budget {name}?'**
  String budgetArchiveTitle(String name);

  /// No description provided for @budgetArchiveBody.
  ///
  /// In en, this message translates to:
  /// **'The Budget is hidden. It must hold nothing first.'**
  String get budgetArchiveBody;

  /// No description provided for @budgetArchiveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get budgetArchiveConfirm;

  /// No description provided for @budgetErrorNotEmpty.
  ///
  /// In en, this message translates to:
  /// **'This Budget still holds money. Move it first, then try again.'**
  String get budgetErrorNotEmpty;

  /// No description provided for @budgetKind.
  ///
  /// In en, this message translates to:
  /// **'Change type'**
  String get budgetKind;

  /// No description provided for @budgetKindTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget type'**
  String get budgetKindTitle;

  /// No description provided for @budgetKindDropTitle.
  ///
  /// In en, this message translates to:
  /// **'Change this Budget\'s type?'**
  String get budgetKindDropTitle;

  /// No description provided for @budgetKindDropBody.
  ///
  /// In en, this message translates to:
  /// **'The {amount} target and its date, {date}, are removed. The money in the Budget stays.'**
  String budgetKindDropBody(String amount, String date);

  /// No description provided for @budgetKindDropBodyNoDate.
  ///
  /// In en, this message translates to:
  /// **'The {amount} target is removed. The money in the Budget stays.'**
  String budgetKindDropBodyNoDate(String amount);

  /// No description provided for @budgetKindDropConfirm.
  ///
  /// In en, this message translates to:
  /// **'Change type'**
  String get budgetKindDropConfirm;

  /// No description provided for @budgetPeriod.
  ///
  /// In en, this message translates to:
  /// **'Change period'**
  String get budgetPeriod;

  /// No description provided for @budgetPeriodTitle.
  ///
  /// In en, this message translates to:
  /// **'Limit period'**
  String get budgetPeriodTitle;

  /// No description provided for @budgetPeriodHint.
  ///
  /// In en, this message translates to:
  /// **'Pick No limit to remove this Budget\'s limit.'**
  String get budgetPeriodHint;

  /// No description provided for @budgetPeriodNone.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get budgetPeriodNone;

  /// No description provided for @budgetKindNeeds.
  ///
  /// In en, this message translates to:
  /// **'Needs'**
  String get budgetKindNeeds;

  /// No description provided for @budgetKindWants.
  ///
  /// In en, this message translates to:
  /// **'Wants'**
  String get budgetKindWants;

  /// No description provided for @budgetKindSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get budgetKindSavings;

  /// No description provided for @budgetPeriodDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get budgetPeriodDaily;

  /// No description provided for @budgetPeriodWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get budgetPeriodWeekly;

  /// No description provided for @budgetPeriodMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get budgetPeriodMonthly;

  /// No description provided for @budgetTargetRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove target'**
  String get budgetTargetRemove;

  /// No description provided for @budgetTargetRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this target?'**
  String get budgetTargetRemoveTitle;

  /// No description provided for @budgetEditDate.
  ///
  /// In en, this message translates to:
  /// **'Change date'**
  String get budgetEditDate;

  /// No description provided for @budgetErrorSystem.
  ///
  /// In en, this message translates to:
  /// **'Free Funds cannot be changed.'**
  String get budgetErrorSystem;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @transferFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get transferFrom;

  /// No description provided for @transferTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get transferTo;

  /// No description provided for @transferReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get transferReview;

  /// No description provided for @transferNotSpent.
  ///
  /// In en, this message translates to:
  /// **'Not counted as spending'**
  String get transferNotSpent;

  /// No description provided for @transferAfter.
  ///
  /// In en, this message translates to:
  /// **'{amount} after'**
  String transferAfter(String amount);

  /// No description provided for @transferSame.
  ///
  /// In en, this message translates to:
  /// **'From and to are the same.'**
  String get transferSame;

  /// No description provided for @transferTitle.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String transferTitle(String from, String to);

  /// No description provided for @transferCurrency.
  ///
  /// In en, this message translates to:
  /// **'Moving between currencies is not supported yet.'**
  String get transferCurrency;

  /// No description provided for @envelopeListTitle.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get envelopeListTitle;

  /// No description provided for @budgetsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total in Budgets'**
  String get budgetsTotal;

  /// No description provided for @budgetRemaining.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get budgetRemaining;

  /// No description provided for @budgetLimit.
  ///
  /// In en, this message translates to:
  /// **'Period limit'**
  String get budgetLimit;

  /// No description provided for @budgetSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get budgetSaved;

  /// No description provided for @budgetGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get budgetGoal;

  /// No description provided for @budgetInWallets.
  ///
  /// In en, this message translates to:
  /// **'Where it is'**
  String get budgetInWallets;

  /// No description provided for @budgetHistory.
  ///
  /// In en, this message translates to:
  /// **'This period'**
  String get budgetHistory;

  /// No description provided for @envelopeListEmpty.
  ///
  /// In en, this message translates to:
  /// **'No Budgets yet.'**
  String get envelopeListEmpty;

  /// No description provided for @introPageOf.
  ///
  /// In en, this message translates to:
  /// **'Slide {current} of {total}'**
  String introPageOf(int current, int total);

  /// No description provided for @introCardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Every *account* in place.'**
  String get introCardsTitle;

  /// No description provided for @introCardsBody.
  ///
  /// In en, this message translates to:
  /// **'Banks, e-wallets and cash on one screen.'**
  String get introCardsBody;

  /// No description provided for @introChipBill.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get introChipBill;

  /// No description provided for @introChipBillDue.
  ///
  /// In en, this message translates to:
  /// **'due in 3 days'**
  String get introChipBillDue;

  /// No description provided for @introBudgetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Know what you *can spend.*'**
  String get introBudgetsTitle;

  /// No description provided for @introBudgetsBody.
  ///
  /// In en, this message translates to:
  /// **'What no Budget takes is Free Funds.'**
  String get introBudgetsBody;

  /// No description provided for @introBudgetFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get introBudgetFood;

  /// No description provided for @introBudgetTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get introBudgetTransport;

  /// No description provided for @introBudgetBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get introBudgetBills;

  /// No description provided for @introRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Say it, *it is saved.*'**
  String get introRecordTitle;

  /// No description provided for @introRecordBody.
  ///
  /// In en, this message translates to:
  /// **'Speak or type, Simpul fills it in.'**
  String get introRecordBody;

  /// No description provided for @welcomeHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get welcomeHaveAccount;

  /// No description provided for @welcomeGoToSlide.
  ///
  /// In en, this message translates to:
  /// **'Go to slide {n}'**
  String welcomeGoToSlide(int n);

  /// No description provided for @amountsHide.
  ///
  /// In en, this message translates to:
  /// **'Hide amounts'**
  String get amountsHide;

  /// No description provided for @amountsShow.
  ///
  /// In en, this message translates to:
  /// **'Show amounts'**
  String get amountsShow;

  /// No description provided for @billsUpdateAmount.
  ///
  /// In en, this message translates to:
  /// **'Update the bill\'s amount'**
  String get billsUpdateAmount;

  /// No description provided for @billsUpdateFrom.
  ///
  /// In en, this message translates to:
  /// **'From {from} to {to}, starting with the next due date.'**
  String billsUpdateFrom(Object from, Object to);

  /// No description provided for @billsUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'The payment is saved, but the bill\'s amount has not changed.'**
  String get billsUpdateFailed;

  /// No description provided for @overviewSafe.
  ///
  /// In en, this message translates to:
  /// **'Safe to spend {amount} a day'**
  String overviewSafe(Object amount);

  /// No description provided for @activityPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get activityPeriod;

  /// No description provided for @activityPeriodAll.
  ///
  /// In en, this message translates to:
  /// **'All history'**
  String get activityPeriodAll;

  /// No description provided for @periodTwoWeeks.
  ///
  /// In en, this message translates to:
  /// **'Last 14 days'**
  String get periodTwoWeeks;

  /// No description provided for @periodThirtyDays.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get periodThirtyDays;

  /// No description provided for @periodQuarter.
  ///
  /// In en, this message translates to:
  /// **'Last 3 months'**
  String get periodQuarter;

  /// No description provided for @periodCustom.
  ///
  /// In en, this message translates to:
  /// **'Pick dates'**
  String get periodCustom;

  /// No description provided for @activityPerDay.
  ///
  /// In en, this message translates to:
  /// **'{amount} a day'**
  String activityPerDay(Object amount);

  /// No description provided for @billsUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid this month'**
  String get billsUnpaid;

  /// No description provided for @billsUnpaidYear.
  ///
  /// In en, this message translates to:
  /// **'Left to pay this year'**
  String get billsUnpaidYear;

  /// No description provided for @billsLastPaid.
  ///
  /// In en, this message translates to:
  /// **'Last paid'**
  String get billsLastPaid;

  /// No description provided for @billsPrevYear.
  ///
  /// In en, this message translates to:
  /// **'Previous year'**
  String get billsPrevYear;

  /// No description provided for @billsNextYear.
  ///
  /// In en, this message translates to:
  /// **'Next year'**
  String get billsNextYear;

  /// No description provided for @billsAsCards.
  ///
  /// In en, this message translates to:
  /// **'Show as cards'**
  String get billsAsCards;

  /// No description provided for @billsAsList.
  ///
  /// In en, this message translates to:
  /// **'Show as a list'**
  String get billsAsList;

  /// No description provided for @billsToPay.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get billsToPay;

  /// No description provided for @billsComing.
  ///
  /// In en, this message translates to:
  /// **'Coming due'**
  String get billsComing;

  /// No description provided for @billsEveryWeek.
  ///
  /// In en, this message translates to:
  /// **'Every {day}'**
  String billsEveryWeek(Object day);

  /// No description provided for @billsEveryTwoWeeks.
  ///
  /// In en, this message translates to:
  /// **'Every two weeks, {day}'**
  String billsEveryTwoWeeks(Object day);

  /// No description provided for @billsEveryMonth.
  ///
  /// In en, this message translates to:
  /// **'Monthly on day {day}'**
  String billsEveryMonth(Object day);

  /// No description provided for @billsEveryQuarter.
  ///
  /// In en, this message translates to:
  /// **'Every 3 months on day {day}'**
  String billsEveryQuarter(Object day);

  /// No description provided for @billsEveryYear.
  ///
  /// In en, this message translates to:
  /// **'Every {date}'**
  String billsEveryYear(Object date);

  /// No description provided for @billsPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get billsPaid;

  /// No description provided for @billsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get billsTotal;

  /// No description provided for @billsLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get billsLater;

  /// No description provided for @billsIncome.
  ///
  /// In en, this message translates to:
  /// **'Recurring income'**
  String get billsIncome;

  /// No description provided for @billsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No bills yet'**
  String get billsEmpty;

  /// No description provided for @billsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add bill'**
  String get billsAdd;

  /// No description provided for @billsOverdueDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days overdue'**
  String billsOverdueDays(int days);

  /// No description provided for @billsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get billsToday;

  /// No description provided for @billsTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get billsTomorrow;

  /// No description provided for @billsCardDetail.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get billsCardDetail;

  /// No description provided for @billsCardClose.
  ///
  /// In en, this message translates to:
  /// **'Close bill'**
  String get billsCardClose;

  /// No description provided for @billsFrom.
  ///
  /// In en, this message translates to:
  /// **'From {wallet}'**
  String billsFrom(String wallet);

  /// No description provided for @billsFromBudget.
  ///
  /// In en, this message translates to:
  /// **'From {wallet}, Budget {budget}'**
  String billsFromBudget(String wallet, String budget);

  /// No description provided for @billsMarkPaid.
  ///
  /// In en, this message translates to:
  /// **'Mark as paid'**
  String get billsMarkPaid;

  /// No description provided for @billsMarkReceived.
  ///
  /// In en, this message translates to:
  /// **'Mark as received'**
  String get billsMarkReceived;

  /// No description provided for @billsAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get billsAmount;

  /// No description provided for @billsDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get billsDate;

  /// No description provided for @billsNextDue.
  ///
  /// In en, this message translates to:
  /// **'Next due {date}.'**
  String billsNextDue(String date);

  /// No description provided for @billsSavePayment.
  ///
  /// In en, this message translates to:
  /// **'Save payment'**
  String get billsSavePayment;

  /// No description provided for @billsSaveReceipt.
  ///
  /// In en, this message translates to:
  /// **'Save receipt'**
  String get billsSaveReceipt;

  /// No description provided for @billsFormTitle.
  ///
  /// In en, this message translates to:
  /// **'New bill'**
  String get billsFormTitle;

  /// No description provided for @billsEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit bill'**
  String get billsEditTitle;

  /// No description provided for @billsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get billsEdit;

  /// No description provided for @billsDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get billsDue;

  /// No description provided for @billsKindExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get billsKindExpense;

  /// No description provided for @billsKindIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get billsKindIncome;

  /// No description provided for @billsName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get billsName;

  /// No description provided for @billsWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get billsWallet;

  /// No description provided for @billsBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get billsBudget;

  /// No description provided for @billsNoChoice.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get billsNoChoice;

  /// No description provided for @billsCycle.
  ///
  /// In en, this message translates to:
  /// **'Cycle'**
  String get billsCycle;

  /// No description provided for @billsCycleWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get billsCycleWeekly;

  /// No description provided for @billsCycleBiweekly.
  ///
  /// In en, this message translates to:
  /// **'Every 2 weeks'**
  String get billsCycleBiweekly;

  /// No description provided for @billsCycleMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get billsCycleMonthly;

  /// No description provided for @billsCycleQuarterly.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get billsCycleQuarterly;

  /// No description provided for @billsCycleYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get billsCycleYearly;

  /// No description provided for @billsStart.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get billsStart;

  /// No description provided for @billsSaveBill.
  ///
  /// In en, this message translates to:
  /// **'Save bill'**
  String get billsSaveBill;

  /// No description provided for @billsAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount above zero.'**
  String get billsAmountInvalid;

  /// No description provided for @billsNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name for the bill.'**
  String get billsNameRequired;

  /// No description provided for @wealthNet.
  ///
  /// In en, this message translates to:
  /// **'Net worth'**
  String get wealthNet;

  /// No description provided for @wealthRowWallets.
  ///
  /// In en, this message translates to:
  /// **'Wallets'**
  String get wealthRowWallets;

  /// No description provided for @wealthRowInvestments.
  ///
  /// In en, this message translates to:
  /// **'Investments'**
  String get wealthRowInvestments;

  /// No description provided for @wealthRowDebts.
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get wealthRowDebts;

  /// No description provided for @wealthRowRate.
  ///
  /// In en, this message translates to:
  /// **'Rate {date}'**
  String wealthRowRate(String date);

  /// No description provided for @wealthInvestmentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No investments yet.'**
  String get wealthInvestmentsEmpty;

  /// No description provided for @wealthAddAsset.
  ///
  /// In en, this message translates to:
  /// **'Add asset'**
  String get wealthAddAsset;

  /// No description provided for @wealthAssetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Investments'**
  String get wealthAssetsTitle;

  /// No description provided for @wealthValueNow.
  ///
  /// In en, this message translates to:
  /// **'Current value'**
  String get wealthValueNow;

  /// No description provided for @wealthUnrealised.
  ///
  /// In en, this message translates to:
  /// **'Unrealised gain'**
  String get wealthUnrealised;

  /// No description provided for @wealthClassStock.
  ///
  /// In en, this message translates to:
  /// **'Stocks'**
  String get wealthClassStock;

  /// No description provided for @wealthClassFund.
  ///
  /// In en, this message translates to:
  /// **'Mutual funds'**
  String get wealthClassFund;

  /// No description provided for @wealthClassGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get wealthClassGold;

  /// No description provided for @wealthClassCrypto.
  ///
  /// In en, this message translates to:
  /// **'Crypto'**
  String get wealthClassCrypto;

  /// No description provided for @wealthClassDeposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get wealthClassDeposit;

  /// No description provided for @wealthUnitShare.
  ///
  /// In en, this message translates to:
  /// **'shares'**
  String get wealthUnitShare;

  /// No description provided for @wealthFieldShares.
  ///
  /// In en, this message translates to:
  /// **'Number of shares'**
  String get wealthFieldShares;

  /// No description provided for @wealthUnitLot.
  ///
  /// In en, this message translates to:
  /// **'lot'**
  String get wealthUnitLot;

  /// No description provided for @wealthUnitUnit.
  ///
  /// In en, this message translates to:
  /// **'units'**
  String get wealthUnitUnit;

  /// No description provided for @wealthUnitGram.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get wealthUnitGram;

  /// No description provided for @wealthUnitCoin.
  ///
  /// In en, this message translates to:
  /// **'coins'**
  String get wealthUnitCoin;

  /// No description provided for @wealthQuantity.
  ///
  /// In en, this message translates to:
  /// **'{amount} {unit}'**
  String wealthQuantity(String amount, String unit);

  /// No description provided for @wealthAssetSub.
  ///
  /// In en, this message translates to:
  /// **'{quantity}, price {date}'**
  String wealthAssetSub(String quantity, String date);

  /// No description provided for @wealthMatures.
  ///
  /// In en, this message translates to:
  /// **'Matures {date}'**
  String wealthMatures(String date);

  /// No description provided for @wealthRatePerYear.
  ///
  /// In en, this message translates to:
  /// **'{rate} a year'**
  String wealthRatePerYear(String rate);

  /// No description provided for @wealthFootnote.
  ///
  /// In en, this message translates to:
  /// **'Prices are filled in by you. Only the USD/IDR rate is automatic.'**
  String get wealthFootnote;

  /// No description provided for @wealthNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New asset'**
  String get wealthNewTitle;

  /// No description provided for @wealthEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated value'**
  String get wealthEstimate;

  /// No description provided for @wealthCost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get wealthCost;

  /// No description provided for @wealthFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get wealthFieldName;

  /// No description provided for @wealthFieldSymbol.
  ///
  /// In en, this message translates to:
  /// **'Symbol'**
  String get wealthFieldSymbol;

  /// No description provided for @wealthFieldLots.
  ///
  /// In en, this message translates to:
  /// **'Lots'**
  String get wealthFieldLots;

  /// No description provided for @wealthFieldUnits.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get wealthFieldUnits;

  /// No description provided for @wealthFieldGrams.
  ///
  /// In en, this message translates to:
  /// **'Grams'**
  String get wealthFieldGrams;

  /// No description provided for @wealthFieldCoins.
  ///
  /// In en, this message translates to:
  /// **'Coins'**
  String get wealthFieldCoins;

  /// No description provided for @wealthFieldBuyPrice.
  ///
  /// In en, this message translates to:
  /// **'Buy price (optional)'**
  String get wealthFieldBuyPrice;

  /// No description provided for @wealthFieldNowPrice.
  ///
  /// In en, this message translates to:
  /// **'Current price'**
  String get wealthFieldNowPrice;

  /// No description provided for @wealthFieldPrincipal.
  ///
  /// In en, this message translates to:
  /// **'Principal'**
  String get wealthFieldPrincipal;

  /// No description provided for @wealthLotHint.
  ///
  /// In en, this message translates to:
  /// **'1 lot = 100 shares.'**
  String get wealthLotHint;

  /// No description provided for @wealthSave.
  ///
  /// In en, this message translates to:
  /// **'Save asset'**
  String get wealthSave;

  /// No description provided for @wealthErrorRequired.
  ///
  /// In en, this message translates to:
  /// **'Fill this in.'**
  String get wealthErrorRequired;

  /// No description provided for @wealthErrorAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount above 0.'**
  String get wealthErrorAmount;

  /// No description provided for @wealthErrorTooLong.
  ///
  /// In en, this message translates to:
  /// **'Too long. Use at most {max} characters.'**
  String wealthErrorTooLong(int max);

  /// No description provided for @wealthClassDebt.
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get wealthClassDebt;

  /// No description provided for @wealthFieldOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original amount'**
  String get wealthFieldOriginal;

  /// No description provided for @wealthFieldOwed.
  ///
  /// In en, this message translates to:
  /// **'Amount owed'**
  String get wealthFieldOwed;

  /// No description provided for @wealthFieldCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get wealthFieldCurrency;

  /// No description provided for @wealthFieldMaturity.
  ///
  /// In en, this message translates to:
  /// **'Matures on'**
  String get wealthFieldMaturity;

  /// No description provided for @wealthPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get wealthPickDate;

  /// No description provided for @wealthFieldInterest.
  ///
  /// In en, this message translates to:
  /// **'Interest a year (%)'**
  String get wealthFieldInterest;

  /// No description provided for @wealthFieldNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get wealthFieldNote;

  /// No description provided for @wealthEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit asset'**
  String get wealthEditTitle;

  /// No description provided for @wealthLockedHint.
  ///
  /// In en, this message translates to:
  /// **'{kind}, {currency}. The type and currency cannot change after saving.'**
  String wealthLockedHint(String kind, String currency);

  /// No description provided for @wealthArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive asset'**
  String get wealthArchive;

  /// No description provided for @wealthArchiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive {name}?'**
  String wealthArchiveTitle(String name);

  /// No description provided for @wealthArchiveBody.
  ///
  /// In en, this message translates to:
  /// **'It stops counting toward your net worth. The app cannot bring it back yet.'**
  String get wealthArchiveBody;

  /// No description provided for @wealthErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'Something in this asset is not valid. Check the fields, then try again.'**
  String get wealthErrorInvalid;

  /// No description provided for @wealthErrorLimit.
  ///
  /// In en, this message translates to:
  /// **'You have reached the limit of assets. Archive one you no longer hold, then try again.'**
  String get wealthErrorLimit;

  /// No description provided for @wealthErrorConflict.
  ///
  /// In en, this message translates to:
  /// **'This asset was changed somewhere else. The latest version is loaded and your entries are still here. Save again to overwrite it, or go back to drop them.'**
  String get wealthErrorConflict;

  /// No description provided for @wealthErrorGone.
  ///
  /// In en, this message translates to:
  /// **'This asset was archived or removed. Go back to the list.'**
  String get wealthErrorGone;

  /// No description provided for @wealthRateStale.
  ///
  /// In en, this message translates to:
  /// **'The rate is from {date}, more than 4 days old. Converted figures may be off.'**
  String wealthRateStale(String date);

  /// No description provided for @wealthFxUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No USD/IDR rate is stored yet, so these figures cannot be converted. Try again later, or show your base currency.'**
  String get wealthFxUnavailable;

  /// No description provided for @wealthSummaryFailed.
  ///
  /// In en, this message translates to:
  /// **'Net worth could not be loaded. Check your connection, then try again.'**
  String get wealthSummaryFailed;

  /// No description provided for @wealthAssetsFailed.
  ///
  /// In en, this message translates to:
  /// **'Your investments could not be loaded. Check your connection, then try again.'**
  String get wealthAssetsFailed;

  /// No description provided for @totalShownIn.
  ///
  /// In en, this message translates to:
  /// **'Total shown in {currency}'**
  String totalShownIn(String currency);

  /// No description provided for @wealthShowCurrency.
  ///
  /// In en, this message translates to:
  /// **'Show in {currency}'**
  String wealthShowCurrency(String currency);

  /// No description provided for @wealthLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading wealth'**
  String get wealthLoading;

  /// No description provided for @cardsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add card'**
  String get cardsAdd;

  /// No description provided for @cardsFooter.
  ///
  /// In en, this message translates to:
  /// **'Opens without internet. Favourites on top.'**
  String get cardsFooter;

  /// No description provided for @cardsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No member cards yet'**
  String get cardsEmptyTitle;

  /// No description provided for @cardsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Save the number once, then show its code at the till.'**
  String get cardsEmptyBody;

  /// No description provided for @cardsEndsIn.
  ///
  /// In en, this message translates to:
  /// **'Ending {last4}'**
  String cardsEndsIn(String last4);

  /// No description provided for @cardsFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favourite'**
  String get cardsFavorite;

  /// No description provided for @cardsSampleShop.
  ///
  /// In en, this message translates to:
  /// **'Corner shop'**
  String get cardsSampleShop;

  /// No description provided for @cardsSampleGym.
  ///
  /// In en, this message translates to:
  /// **'Gym'**
  String get cardsSampleGym;

  /// No description provided for @cardsSampleCafe.
  ///
  /// In en, this message translates to:
  /// **'Coffee place'**
  String get cardsSampleCafe;

  /// No description provided for @cardsBought.
  ///
  /// In en, this message translates to:
  /// **'Bought here'**
  String get cardsBought;

  /// No description provided for @cardsBoughtCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction} other{{count} transactions}}'**
  String cardsBoughtCount(int count);

  /// No description provided for @cardsBoughtMore.
  ///
  /// In en, this message translates to:
  /// **'50+ transactions'**
  String get cardsBoughtMore;

  /// No description provided for @cardsBoughtAt.
  ///
  /// In en, this message translates to:
  /// **'Bought at {name}'**
  String cardsBoughtAt(String name);

  /// No description provided for @cardsFull.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get cardsFull;

  /// No description provided for @cardsClose.
  ///
  /// In en, this message translates to:
  /// **'Close card'**
  String get cardsClose;

  /// No description provided for @cardsTurnToCode.
  ///
  /// In en, this message translates to:
  /// **'Tap the card to see its code.'**
  String get cardsTurnToCode;

  /// No description provided for @cardsShowCode.
  ///
  /// In en, this message translates to:
  /// **'Show the code'**
  String get cardsShowCode;

  /// No description provided for @cardsShowFront.
  ///
  /// In en, this message translates to:
  /// **'Show the front'**
  String get cardsShowFront;

  /// No description provided for @cardsDetailHint.
  ///
  /// In en, this message translates to:
  /// **'Turn the screen brightness up so the code scans easily.'**
  String get cardsDetailHint;

  /// No description provided for @cardsMenu.
  ///
  /// In en, this message translates to:
  /// **'Card menu'**
  String get cardsMenu;

  /// No description provided for @cardsFavoriteAdd.
  ///
  /// In en, this message translates to:
  /// **'Make favourite'**
  String get cardsFavoriteAdd;

  /// No description provided for @cardsFavoriteRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get cardsFavoriteRemove;

  /// No description provided for @cardsCopyNumber.
  ///
  /// In en, this message translates to:
  /// **'Copy number'**
  String get cardsCopyNumber;

  /// No description provided for @cardsCopied.
  ///
  /// In en, this message translates to:
  /// **'Number copied'**
  String get cardsCopied;

  /// No description provided for @cardsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete card'**
  String get cardsDelete;

  /// No description provided for @cardsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete card {name}?'**
  String cardsDeleteTitle(String name);

  /// No description provided for @cardsDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Its number goes too and cannot be restored.'**
  String get cardsDeleteBody;

  /// No description provided for @cardsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New card'**
  String get cardsNewTitle;

  /// No description provided for @cardsPreviewName.
  ///
  /// In en, this message translates to:
  /// **'Card name'**
  String get cardsPreviewName;

  /// No description provided for @cardsColor.
  ///
  /// In en, this message translates to:
  /// **'Colour {n}'**
  String cardsColor(int n);

  /// No description provided for @cardsName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get cardsName;

  /// No description provided for @cardsNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get cardsNumber;

  /// No description provided for @cardsNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get cardsNote;

  /// No description provided for @cardsNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get cardsNoteHint;

  /// No description provided for @cardsFormat.
  ///
  /// In en, this message translates to:
  /// **'Code format'**
  String get cardsFormat;

  /// No description provided for @cardsFormatCode128.
  ///
  /// In en, this message translates to:
  /// **'Code128'**
  String get cardsFormatCode128;

  /// No description provided for @cardsFormatEan13.
  ///
  /// In en, this message translates to:
  /// **'EAN13'**
  String get cardsFormatEan13;

  /// No description provided for @cardsFormatCode39.
  ///
  /// In en, this message translates to:
  /// **'Code39'**
  String get cardsFormatCode39;

  /// No description provided for @cardsSave.
  ///
  /// In en, this message translates to:
  /// **'Save card'**
  String get cardsSave;

  /// No description provided for @cardsErrRequired.
  ///
  /// In en, this message translates to:
  /// **'Required.'**
  String get cardsErrRequired;

  /// No description provided for @cardsErrNameLong.
  ///
  /// In en, this message translates to:
  /// **'At most 60 characters.'**
  String get cardsErrNameLong;

  /// No description provided for @cardsErrNumberLong.
  ///
  /// In en, this message translates to:
  /// **'At most 64 characters.'**
  String get cardsErrNumberLong;

  /// No description provided for @cardsErrCharset.
  ///
  /// In en, this message translates to:
  /// **'A character this format cannot draw.'**
  String get cardsErrCharset;

  /// No description provided for @cardsErrEanLength.
  ///
  /// In en, this message translates to:
  /// **'Enter 13 digits.'**
  String get cardsErrEanLength;

  /// No description provided for @cardsErrCheckDigit.
  ///
  /// In en, this message translates to:
  /// **'The last digit does not match. Check the number.'**
  String get cardsErrCheckDigit;

  /// No description provided for @cardsErrLimit.
  ///
  /// In en, this message translates to:
  /// **'You have reached the card limit. Delete a card you no longer use, then save again.'**
  String get cardsErrLimit;

  /// No description provided for @cardsErrNumberInvalid.
  ///
  /// In en, this message translates to:
  /// **'This number does not fit the code format. Check it.'**
  String get cardsErrNumberInvalid;

  /// No description provided for @cardsErrNoteLong.
  ///
  /// In en, this message translates to:
  /// **'At most 140 characters.'**
  String get cardsErrNoteLong;

  /// No description provided for @cardsErrOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Connect to the internet, then try again.'**
  String get cardsErrOffline;

  /// No description provided for @cardsErrGone.
  ///
  /// In en, this message translates to:
  /// **'This card was deleted on another device. The list is up to date now.'**
  String get cardsErrGone;

  /// No description provided for @cardsLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading cards...'**
  String get cardsLoading;

  /// No description provided for @cardsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Cards could not be loaded. Check your connection, then try again.'**
  String get cardsLoadFailed;

  /// No description provided for @cardsRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get cardsRetry;

  /// No description provided for @cardsOffline.
  ///
  /// In en, this message translates to:
  /// **'Showing the copy saved on this device. Changing cards needs internet.'**
  String get cardsOffline;

  /// No description provided for @cardsEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit card'**
  String get cardsEditTitle;

  /// No description provided for @cardsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit card'**
  String get cardsEdit;

  /// No description provided for @cardsMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get cardsMoveUp;

  /// No description provided for @cardsMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get cardsMoveDown;

  /// No description provided for @cardsFormatQr.
  ///
  /// In en, this message translates to:
  /// **'QR'**
  String get cardsFormatQr;

  /// No description provided for @cardsCodeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This code cannot be drawn on this device yet. Use the number below.'**
  String get cardsCodeUnavailable;

  /// No description provided for @cardsBrightnessRaised.
  ///
  /// In en, this message translates to:
  /// **'Screen brightness is raised while the code shows.'**
  String get cardsBrightnessRaised;

  /// No description provided for @tourStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of {total}'**
  String tourStepOf(int n, int total);

  /// No description provided for @tourSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip tour'**
  String get tourSkip;

  /// No description provided for @tourNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tourNext;

  /// No description provided for @tourFinish.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tourFinish;

  /// No description provided for @tourNextTo.
  ///
  /// In en, this message translates to:
  /// **'Next: {place}'**
  String tourNextTo(String place);

  /// No description provided for @tourPlaceBudgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get tourPlaceBudgets;

  /// No description provided for @tourPlaceBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get tourPlaceBills;

  /// No description provided for @tourRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Record spending'**
  String get tourRecordTitle;

  /// No description provided for @tourRecordBody.
  ///
  /// In en, this message translates to:
  /// **'Bought something new? Tap +. Nothing yet, carry on.'**
  String get tourRecordBody;

  /// No description provided for @tourRecordButton.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get tourRecordButton;

  /// No description provided for @tourHint.
  ///
  /// In en, this message translates to:
  /// **'Type the amount, then Save. Wallet and Budget are already filled in.'**
  String get tourHint;

  /// No description provided for @tourRecordedTitle.
  ///
  /// In en, this message translates to:
  /// **'Recorded'**
  String get tourRecordedTitle;

  /// No description provided for @tourRecordedBody.
  ///
  /// In en, this message translates to:
  /// **'Your spending is saved and already counts against its Budget.'**
  String get tourRecordedBody;

  /// No description provided for @tourBudgetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Every Budget has a deadline'**
  String get tourBudgetsTitle;

  /// No description provided for @tourBudgetsBody.
  ///
  /// In en, this message translates to:
  /// **'Spending limits run to payday, bills to their due date, savings to their target date.'**
  String get tourBudgetsBody;

  /// No description provided for @tourBillsTitle.
  ///
  /// In en, this message translates to:
  /// **'Paid? Tap the bill'**
  String get tourBillsTitle;

  /// No description provided for @tourBillsBody.
  ///
  /// In en, this message translates to:
  /// **'Simpul records the expense and moves the due date to next month.'**
  String get tourBillsBody;

  /// No description provided for @tourDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Tour done.'**
  String get tourDoneTitle;

  /// No description provided for @tourDoneBody.
  ///
  /// In en, this message translates to:
  /// **'This is what you have set up.'**
  String get tourDoneBody;

  /// No description provided for @tourSummaryWallets.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Wallet} other{{count} Wallets}}'**
  String tourSummaryWallets(int count);

  /// No description provided for @tourSummaryBudgets.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Budget} other{{count} Budgets}}'**
  String tourSummaryBudgets(int count);

  /// No description provided for @tourSummaryBills.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bill} other{{count} bills}}'**
  String tourSummaryBills(int count);

  /// No description provided for @tourSummaryBillsNext.
  ///
  /// In en, this message translates to:
  /// **'next {date}'**
  String tourSummaryBillsNext(String date);

  /// No description provided for @tourSummaryBudgetsNote.
  ///
  /// In en, this message translates to:
  /// **'each with a deadline'**
  String get tourSummaryBudgetsNote;

  /// No description provided for @tourSummaryNone.
  ///
  /// In en, this message translates to:
  /// **'none yet'**
  String get tourSummaryNone;

  /// No description provided for @tourWhenReady.
  ///
  /// In en, this message translates to:
  /// **'When you are ready'**
  String get tourWhenReady;

  /// No description provided for @tourMoreWallet.
  ///
  /// In en, this message translates to:
  /// **'Another Wallet'**
  String get tourMoreWallet;

  /// No description provided for @tourMoreWalletNote.
  ///
  /// In en, this message translates to:
  /// **'add more'**
  String get tourMoreWalletNote;

  /// No description provided for @tourMoreAssets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get tourMoreAssets;

  /// No description provided for @tourMoreAssetsNote.
  ///
  /// In en, this message translates to:
  /// **'gold, stocks'**
  String get tourMoreAssetsNote;

  /// No description provided for @tourOpenHome.
  ///
  /// In en, this message translates to:
  /// **'Open Home'**
  String get tourOpenHome;

  /// No description provided for @tourReplayHint.
  ///
  /// In en, this message translates to:
  /// **'You can replay it from Settings.'**
  String get tourReplayHint;

  /// No description provided for @settingsTour.
  ///
  /// In en, this message translates to:
  /// **'Replay the tour'**
  String get settingsTour;

  /// No description provided for @billsMonthly.
  ///
  /// In en, this message translates to:
  /// **'Per month'**
  String get billsMonthly;

  /// No description provided for @billsMonthlyExcludes.
  ///
  /// In en, this message translates to:
  /// **'Items in another currency are not counted.'**
  String get billsMonthlyExcludes;

  /// No description provided for @billsPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get billsPaused;

  /// No description provided for @billsPausedHint.
  ///
  /// In en, this message translates to:
  /// **'Not due until resumed.'**
  String get billsPausedHint;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @loadingSlow.
  ///
  /// In en, this message translates to:
  /// **'This is taking longer than usual. Check your connection, then try again.'**
  String get loadingSlow;

  /// No description provided for @billsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Bills could not be loaded. Check your connection, then try again.'**
  String get billsLoadFailed;

  /// No description provided for @billsErrorPaused.
  ///
  /// In en, this message translates to:
  /// **'This bill is paused. Resume it first, then mark it paid.'**
  String get billsErrorPaused;

  /// No description provided for @billsErrorGone.
  ///
  /// In en, this message translates to:
  /// **'This bill changed or was deleted. The list was reloaded.'**
  String get billsErrorGone;

  /// No description provided for @billsErrorLimit.
  ///
  /// In en, this message translates to:
  /// **'You have reached the limit of {max} bills; paused ones count too. Delete the ones you no longer use, then try again.'**
  String billsErrorLimit(int max);

  /// No description provided for @billsErrorChanged.
  ///
  /// In en, this message translates to:
  /// **'This bill changed. Reload and try again.'**
  String get billsErrorChanged;

  /// No description provided for @billsErrorBudget.
  ///
  /// In en, this message translates to:
  /// **'This Wallet is for tracking only, so its bills cannot use a Budget.'**
  String get billsErrorBudget;

  /// No description provided for @billsErrorAccount.
  ///
  /// In en, this message translates to:
  /// **'This Wallet is archived or has Pockets. Pick another one.'**
  String get billsErrorAccount;

  /// No description provided for @billsErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'Something in this bill is not valid. Check the name, the amount and the start date.'**
  String get billsErrorInvalid;

  /// No description provided for @billsNeedAccount.
  ///
  /// In en, this message translates to:
  /// **'Add a Wallet first, then create a bill.'**
  String get billsNeedAccount;

  /// No description provided for @billsPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get billsPause;

  /// No description provided for @billsResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get billsResume;

  /// No description provided for @billsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get billsDelete;

  /// No description provided for @billsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete bill {name}?'**
  String billsDeleteTitle(String name);

  /// No description provided for @billsDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'What it already recorded stays in Activity. This bill will not come back.'**
  String get billsDeleteBody;

  /// No description provided for @allocateTitle.
  ///
  /// In en, this message translates to:
  /// **'Allocate income'**
  String get allocateTitle;

  /// No description provided for @allocateRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat last'**
  String get allocateRepeat;

  /// No description provided for @allocateFill.
  ///
  /// In en, this message translates to:
  /// **'Fill shortfalls'**
  String get allocateFill;

  /// No description provided for @allocateNeed.
  ///
  /// In en, this message translates to:
  /// **'Needs {amount}'**
  String allocateNeed(String amount);

  /// No description provided for @allocateTarget.
  ///
  /// In en, this message translates to:
  /// **'Target {amount}'**
  String allocateTarget(String amount);

  /// No description provided for @allocateLeft.
  ///
  /// In en, this message translates to:
  /// **'Left in Free Funds'**
  String get allocateLeft;

  /// No description provided for @allocateSave.
  ///
  /// In en, this message translates to:
  /// **'Save allocation'**
  String get allocateSave;

  /// No description provided for @allocateSaved.
  ///
  /// In en, this message translates to:
  /// **'{amount} allocated to {count, plural, =1{1 Budget} other{{count} Budgets}}'**
  String allocateSaved(String amount, int count);

  /// No description provided for @allocateErrorOver.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than Free Funds. Lower one of the amounts.'**
  String allocateErrorOver(String amount);

  /// No description provided for @allocateErrorTooMany.
  ///
  /// In en, this message translates to:
  /// **'An allocation has at most 30 Budgets. Clear some.'**
  String get allocateErrorTooMany;

  /// No description provided for @allocateErrorFunds.
  ///
  /// In en, this message translates to:
  /// **'Free Funds is not enough anymore. Check the amounts, then try again.'**
  String get allocateErrorFunds;

  /// No description provided for @allocateLastNone.
  ///
  /// In en, this message translates to:
  /// **'No earlier allocation on this Wallet.'**
  String get allocateLastNone;

  /// No description provided for @allocateFillNone.
  ///
  /// In en, this message translates to:
  /// **'No Budget lacks anything on this Wallet.'**
  String get allocateFillNone;

  /// No description provided for @allocateNoFreeFunds.
  ///
  /// In en, this message translates to:
  /// **'Free Funds is empty on this Wallet. Record an income first.'**
  String get allocateNoFreeFunds;

  /// No description provided for @allocateNoAccounts.
  ///
  /// In en, this message translates to:
  /// **'No Wallet with Budgets yet.'**
  String get allocateNoAccounts;

  /// No description provided for @allocateAction.
  ///
  /// In en, this message translates to:
  /// **'Allocate'**
  String get allocateAction;

  /// No description provided for @allocateLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load that. Check your connection, then try again.'**
  String get allocateLoadFailed;

  /// No description provided for @allocateErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'One amount is not valid. Type digits only, up to Rp 999,999,999,999.'**
  String get allocateErrorInvalid;

  /// No description provided for @transferFxSend.
  ///
  /// In en, this message translates to:
  /// **'You send'**
  String get transferFxSend;

  /// No description provided for @transferFxReceive.
  ///
  /// In en, this message translates to:
  /// **'You receive'**
  String get transferFxReceive;

  /// No description provided for @transferFxRate.
  ///
  /// In en, this message translates to:
  /// **'Your rate: 1 USD = {rate}'**
  String transferFxRate(String rate);

  /// No description provided for @fxReference.
  ///
  /// In en, this message translates to:
  /// **'Reference rate {date}: 1 USD = {rate}'**
  String fxReference(String date, String rate);

  /// No description provided for @transferFxNoRate.
  ///
  /// In en, this message translates to:
  /// **'No reference rate is stored yet. Type the amount you receive.'**
  String get transferFxNoRate;

  /// No description provided for @transferFxNeedsIn.
  ///
  /// In en, this message translates to:
  /// **'Type the amount you receive.'**
  String get transferFxNeedsIn;

  /// No description provided for @transferFxDeviation.
  ///
  /// In en, this message translates to:
  /// **'This rate is more than 5% away from the reference rate. Check both amounts.'**
  String get transferFxDeviation;

  /// No description provided for @fxStale.
  ///
  /// In en, this message translates to:
  /// **'The reference rate is from {date}, more than 4 days old.'**
  String fxStale(String date);

  /// No description provided for @transferFxUseReference.
  ///
  /// In en, this message translates to:
  /// **'Use the reference rate'**
  String get transferFxUseReference;

  /// No description provided for @transferFxSaved.
  ///
  /// In en, this message translates to:
  /// **'{out} to {into}'**
  String transferFxSaved(String out, String into);

  /// No description provided for @fxTotalPartial.
  ///
  /// In en, this message translates to:
  /// **'This total counts only Wallets in your main currency. No rate is stored to convert the others.'**
  String get fxTotalPartial;

  /// No description provided for @fxFlowExcluded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 foreign-currency transaction is not counted.} other{{count} foreign-currency transactions are not counted.}}'**
  String fxFlowExcluded(int count);

  /// No description provided for @fxFlowApproximated.
  ///
  /// In en, this message translates to:
  /// **'Some amounts use the nearest available exchange rate.'**
  String get fxFlowApproximated;

  /// No description provided for @transferFxDetail.
  ///
  /// In en, this message translates to:
  /// **'{out} to {into}'**
  String transferFxDetail(String out, String into);

  /// No description provided for @budgetsNewTarget.
  ///
  /// In en, this message translates to:
  /// **'New target'**
  String get budgetsNewTarget;

  /// No description provided for @targetFormTitle.
  ///
  /// In en, this message translates to:
  /// **'New target'**
  String get targetFormTitle;

  /// No description provided for @targetAmount.
  ///
  /// In en, this message translates to:
  /// **'Target amount'**
  String get targetAmount;

  /// No description provided for @targetDate.
  ///
  /// In en, this message translates to:
  /// **'Target date'**
  String get targetDate;

  /// No description provided for @targetDatePick.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get targetDatePick;

  /// No description provided for @targetWallet.
  ///
  /// In en, this message translates to:
  /// **'Keep it in'**
  String get targetWallet;

  /// No description provided for @targetFirst.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get targetFirst;

  /// No description provided for @targetSave.
  ///
  /// In en, this message translates to:
  /// **'Save target'**
  String get targetSave;

  /// No description provided for @targetSaved.
  ///
  /// In en, this message translates to:
  /// **'{name} created'**
  String targetSaved(String name);

  /// No description provided for @targetNoAccount.
  ///
  /// In en, this message translates to:
  /// **'A target needs a Wallet with Budgets.'**
  String get targetNoAccount;

  /// No description provided for @targetErrorName.
  ///
  /// In en, this message translates to:
  /// **'Give it a name of 1 to 40 characters.'**
  String get targetErrorName;

  /// No description provided for @targetErrorTarget.
  ///
  /// In en, this message translates to:
  /// **'Enter a target of at most {max}.'**
  String targetErrorTarget(String max);

  /// No description provided for @targetErrorDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date after today.'**
  String get targetErrorDate;

  /// No description provided for @targetErrorAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter how much to set aside.'**
  String get targetErrorAmount;

  /// No description provided for @budgetProgress.
  ///
  /// In en, this message translates to:
  /// **'{percent}% saved'**
  String budgetProgress(int percent);

  /// No description provided for @budgetNeeded.
  ///
  /// In en, this message translates to:
  /// **'Set aside each period'**
  String get budgetNeeded;

  /// No description provided for @budgetReached.
  ///
  /// In en, this message translates to:
  /// **'Target reached'**
  String get budgetReached;

  /// No description provided for @tourPlaceTargets.
  ///
  /// In en, this message translates to:
  /// **'Targets'**
  String get tourPlaceTargets;

  /// No description provided for @tourTargetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Savings targets'**
  String get tourTargetsTitle;

  /// No description provided for @tourTargetsBody.
  ///
  /// In en, this message translates to:
  /// **'A target shows how far you are and how much to set aside each income period to reach it on time.'**
  String get tourTargetsBody;

  /// No description provided for @budgetsNew.
  ///
  /// In en, this message translates to:
  /// **'New Budget'**
  String get budgetsNew;

  /// No description provided for @budgetFormSave.
  ///
  /// In en, this message translates to:
  /// **'Save Budget'**
  String get budgetFormSave;

  /// No description provided for @budgetFormErrorName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name, 40 characters at most.'**
  String get budgetFormErrorName;

  /// No description provided for @budgetFormErrorLimit.
  ///
  /// In en, this message translates to:
  /// **'Enter a limit above zero.'**
  String get budgetFormErrorLimit;

  /// No description provided for @budgetFormErrorFull.
  ///
  /// In en, this message translates to:
  /// **'You have reached the Budget limit. Archive one first.'**
  String get budgetFormErrorFull;

  /// No description provided for @budgetCreated.
  ///
  /// In en, this message translates to:
  /// **'Budget {name} created'**
  String budgetCreated(String name);

  /// No description provided for @walletAssetsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total assets'**
  String get walletAssetsTotal;

  /// No description provided for @walletDesign.
  ///
  /// In en, this message translates to:
  /// **'Change card design'**
  String get walletDesign;

  /// No description provided for @cardEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Card design'**
  String get cardEditTitle;

  /// No description provided for @cardEditDebit.
  ///
  /// In en, this message translates to:
  /// **'Debit'**
  String get cardEditDebit;

  /// No description provided for @cardEditCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get cardEditCredit;

  /// No description provided for @cardEditPlain.
  ///
  /// In en, this message translates to:
  /// **'Plain'**
  String get cardEditPlain;

  /// No description provided for @cardEditColor.
  ///
  /// In en, this message translates to:
  /// **'Colour {hex}'**
  String cardEditColor(Object hex);

  /// No description provided for @walletSeeAssets.
  ///
  /// In en, this message translates to:
  /// **'Asset details'**
  String get walletSeeAssets;

  /// No description provided for @navBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get navBills;

  /// No description provided for @addMenuQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get addMenuQuick;

  /// No description provided for @addMenuManual.
  ///
  /// In en, this message translates to:
  /// **'Manual add'**
  String get addMenuManual;

  /// No description provided for @addMenuClose.
  ///
  /// In en, this message translates to:
  /// **'Close menu'**
  String get addMenuClose;

  /// No description provided for @addMenuVoice.
  ///
  /// In en, this message translates to:
  /// **'Add by voice'**
  String get addMenuVoice;

  /// No description provided for @quickHint.
  ///
  /// In en, this message translates to:
  /// **'Type here or tap the mic'**
  String get quickHint;

  /// No description provided for @quickFull.
  ///
  /// In en, this message translates to:
  /// **'Coffee 25k x 4 with {wallet}{budget} yesterday'**
  String quickFull(String wallet, String budget);

  /// No description provided for @quickFullBudget.
  ///
  /// In en, this message translates to:
  /// **' budget {name}'**
  String quickFullBudget(String name);

  /// No description provided for @quickParts.
  ///
  /// In en, this message translates to:
  /// **'Note, price, times or divided by, Wallet, Budget, day. In any order.'**
  String get quickParts;

  /// No description provided for @quickTry.
  ///
  /// In en, this message translates to:
  /// **'Try this example'**
  String get quickTry;

  /// No description provided for @quickKeypad.
  ///
  /// In en, this message translates to:
  /// **'Back to the keypad'**
  String get quickKeypad;

  /// No description provided for @voicePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Your phone or browser handles the audio, not Simpul.'**
  String get voicePrivacy;

  /// No description provided for @voiceStart.
  ///
  /// In en, this message translates to:
  /// **'Start speaking'**
  String get voiceStart;

  /// No description provided for @voiceListening.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get voiceListening;

  /// No description provided for @voiceFailed.
  ///
  /// In en, this message translates to:
  /// **'That was not understood. Try again or type it.'**
  String get voiceFailed;

  /// No description provided for @addKind.
  ///
  /// In en, this message translates to:
  /// **'Entry type'**
  String get addKind;

  /// No description provided for @addNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get addNoteHint;

  /// No description provided for @addCategoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get addCategoryAll;

  /// No description provided for @pickClose.
  ///
  /// In en, this message translates to:
  /// **'Close choices'**
  String get pickClose;

  /// No description provided for @calendarPrevYear.
  ///
  /// In en, this message translates to:
  /// **'Previous year'**
  String get calendarPrevYear;

  /// No description provided for @calendarNextYear.
  ///
  /// In en, this message translates to:
  /// **'Next year'**
  String get calendarNextYear;

  /// No description provided for @billsPrevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get billsPrevMonth;

  /// No description provided for @billsNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get billsNextMonth;

  /// No description provided for @billsDayCount.
  ///
  /// In en, this message translates to:
  /// **'{date}, {count} bills'**
  String billsDayCount(String date, int count);

  /// No description provided for @billsPaidName.
  ///
  /// In en, this message translates to:
  /// **'{name} (paid)'**
  String billsPaidName(String name);

  /// No description provided for @billsPaidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid {date}'**
  String billsPaidOn(String date);

  /// No description provided for @billsDayNone.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{No bills on this day.} other{No bills on these days.}}'**
  String billsDayNone(int days);

  /// No description provided for @billsDaySpan.
  ///
  /// In en, this message translates to:
  /// **'{month} {from} - {to}'**
  String billsDaySpan(int from, int to, String month);

  /// No description provided for @billsDayClear.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get billsDayClear;

  /// No description provided for @billsDayHint.
  ///
  /// In en, this message translates to:
  /// **'Tap another day to pick a span'**
  String get billsDayHint;

  /// No description provided for @homeMenuOpen.
  ///
  /// In en, this message translates to:
  /// **'Open the menu'**
  String get homeMenuOpen;

  /// No description provided for @spacesTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch Space'**
  String get spacesTitle;

  /// No description provided for @spaceMain.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get spaceMain;

  /// No description provided for @spaceNew.
  ///
  /// In en, this message translates to:
  /// **'New Space'**
  String get spaceNew;

  /// No description provided for @spaceName.
  ///
  /// In en, this message translates to:
  /// **'Space name'**
  String get spaceName;

  /// No description provided for @spaceNameHint.
  ///
  /// In en, this message translates to:
  /// **'Business, Family, Holiday'**
  String get spaceNameHint;

  /// No description provided for @spaceCreate.
  ///
  /// In en, this message translates to:
  /// **'Create Space'**
  String get spaceCreate;

  /// No description provided for @spaceLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Your Spaces did not load. Check your connection and try again.'**
  String get spaceLoadFailed;

  /// No description provided for @spaceSwitchFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not switch Space. Check your connection and try again.'**
  String get spaceSwitchFailed;

  /// No description provided for @spaceLimit.
  ///
  /// In en, this message translates to:
  /// **'You have reached the limit of 5 Spaces.'**
  String get spaceLimit;

  /// No description provided for @spaceSample.
  ///
  /// In en, this message translates to:
  /// **'Try with sample data'**
  String get spaceSample;

  /// No description provided for @spaceSampleHint.
  ///
  /// In en, this message translates to:
  /// **'A separate Space. Your money stays as it is.'**
  String get spaceSampleHint;

  /// No description provided for @spaceSampleFailed.
  ///
  /// In en, this message translates to:
  /// **'The sample data could not be made. Check your connection and try again.'**
  String get spaceSampleFailed;

  /// No description provided for @spaceSampleRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove the sample data?'**
  String get spaceSampleRemoveTitle;

  /// No description provided for @spaceSampleRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'The sample Space and everything in it is deleted. Your other Spaces stay.'**
  String get spaceSampleRemoveBody;

  /// No description provided for @spaceSampleRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get spaceSampleRemoveConfirm;

  /// No description provided for @spaceNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name for the Space.'**
  String get spaceNameRequired;

  /// No description provided for @spaceSetup.
  ///
  /// In en, this message translates to:
  /// **'Not set up yet'**
  String get spaceSetup;

  /// No description provided for @activityFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get activityFilter;

  /// No description provided for @activityKindAll.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get activityKindAll;

  /// No description provided for @activityKindExpense.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get activityKindExpense;

  /// No description provided for @activityKindIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get activityKindIncome;

  /// No description provided for @activityKindTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfers'**
  String get activityKindTransfer;

  /// No description provided for @activityWalletAll.
  ///
  /// In en, this message translates to:
  /// **'All Wallets'**
  String get activityWalletAll;

  /// No description provided for @activityNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches'**
  String get activityNoMatch;

  /// No description provided for @activityWalletPick.
  ///
  /// In en, this message translates to:
  /// **'Pick a wallet'**
  String get activityWalletPick;

  /// No description provided for @activitySearchOpen.
  ///
  /// In en, this message translates to:
  /// **'Search transactions'**
  String get activitySearchOpen;

  /// No description provided for @activitySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Note, Wallet, Budget, category'**
  String get activitySearchHint;

  /// No description provided for @activityEarnedIn.
  ///
  /// In en, this message translates to:
  /// **'Income in {month}'**
  String activityEarnedIn(String month);

  /// No description provided for @activityMovedIn.
  ///
  /// In en, this message translates to:
  /// **'Transfers in {month}, by destination'**
  String activityMovedIn(String month);

  /// No description provided for @activityNoIncome.
  ///
  /// In en, this message translates to:
  /// **'No income in this period.'**
  String get activityNoIncome;

  /// No description provided for @activityNoTransfers.
  ///
  /// In en, this message translates to:
  /// **'No transfers in this period.'**
  String get activityNoTransfers;

  /// No description provided for @activityChart.
  ///
  /// In en, this message translates to:
  /// **'This month as a chart'**
  String get activityChart;

  /// No description provided for @activitySpentIn.
  ///
  /// In en, this message translates to:
  /// **'Spent in {month}'**
  String activitySpentIn(Object month);

  /// No description provided for @activityIncomeTotal.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get activityIncomeTotal;

  /// No description provided for @activitySpentToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get activitySpentToday;

  /// No description provided for @activityOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get activityOther;

  /// No description provided for @activityNoCategory.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get activityNoCategory;

  /// No description provided for @activityNoSpending.
  ///
  /// In en, this message translates to:
  /// **'Nothing spent in this period.'**
  String get activityNoSpending;

  /// No description provided for @activityChartFailed.
  ///
  /// In en, this message translates to:
  /// **'The chart did not load.'**
  String get activityChartFailed;

  /// No description provided for @activitySlice.
  ///
  /// In en, this message translates to:
  /// **'{name}, {amount}, {percent}'**
  String activitySlice(Object amount, Object name, Object percent);

  /// No description provided for @categorySheetNote.
  ///
  /// In en, this message translates to:
  /// **'{month}, {place}'**
  String categorySheetNote(String month, String place);

  /// No description provided for @categoryHidden.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction} other{{count} transactions}} in archived Wallets not shown here.'**
  String categoryHidden(int count);

  /// No description provided for @categoryNoRows.
  ///
  /// In en, this message translates to:
  /// **'No transactions here yet'**
  String get categoryNoRows;

  /// No description provided for @targetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get targetsTitle;

  /// No description provided for @targetToGo.
  ///
  /// In en, this message translates to:
  /// **'{amount} to go'**
  String targetToGo(Object amount);

  /// No description provided for @targetOf.
  ///
  /// In en, this message translates to:
  /// **'of {amount}'**
  String targetOf(Object amount);

  /// No description provided for @targetDueOn.
  ///
  /// In en, this message translates to:
  /// **'by {date}'**
  String targetDueOn(Object date);

  /// No description provided for @targetReached.
  ///
  /// In en, this message translates to:
  /// **'Reached'**
  String get targetReached;

  /// No description provided for @targetSlide.
  ///
  /// In en, this message translates to:
  /// **'Slide to save'**
  String get targetSlide;

  /// No description provided for @targetSaveAmount.
  ///
  /// In en, this message translates to:
  /// **'Save {amount}'**
  String targetSaveAmount(Object amount);

  /// No description provided for @targetSlideLabel.
  ///
  /// In en, this message translates to:
  /// **'Save into {name}'**
  String targetSlideLabel(Object name);

  /// No description provided for @targetFrom.
  ///
  /// In en, this message translates to:
  /// **'from {account} Free Funds'**
  String targetFrom(Object account);

  /// No description provided for @targetAdded.
  ///
  /// In en, this message translates to:
  /// **'{amount} saved into {name}'**
  String targetAdded(Object amount, Object name);

  /// No description provided for @targetNoFunds.
  ///
  /// In en, this message translates to:
  /// **'Free Funds are empty. Record income first.'**
  String get targetNoFunds;

  /// No description provided for @targetOpen.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get targetOpen;

  /// No description provided for @budgetsLimits.
  ///
  /// In en, this message translates to:
  /// **'Spending Budgets'**
  String get budgetsLimits;

  /// No description provided for @navGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get navGoals;

  /// No description provided for @targetsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No goals yet'**
  String get targetsEmpty;

  /// No description provided for @addMenuCard.
  ///
  /// In en, this message translates to:
  /// **'New member card'**
  String get addMenuCard;

  /// No description provided for @addMenuWallet.
  ///
  /// In en, this message translates to:
  /// **'New Wallet'**
  String get addMenuWallet;

  /// No description provided for @addMenuGoal.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get addMenuGoal;

  /// No description provided for @streakShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share streak'**
  String get streakShareTitle;

  /// No description provided for @streakShareSquare.
  ///
  /// In en, this message translates to:
  /// **'Square, for a post'**
  String get streakShareSquare;

  /// No description provided for @streakShareNote.
  ///
  /// In en, this message translates to:
  /// **'No amounts or Wallet names are on it.'**
  String get streakShareNote;

  /// No description provided for @streakShareLine.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{day recorded} other{days in a row recorded}}'**
  String streakShareLine(int count);

  /// No description provided for @streakSince.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String streakSince(String date);

  /// No description provided for @streakReachedOn.
  ///
  /// In en, this message translates to:
  /// **'{days} days, reached {date}'**
  String streakReachedOn(int days, String date);

  /// No description provided for @streakTitle.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get streakTitle;

  /// No description provided for @streakUnit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{day in a row} other{days in a row}}'**
  String streakUnit(int count);

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day in a row} other{{count} days in a row}}'**
  String streakDays(int count);

  /// No description provided for @streakStart.
  ///
  /// In en, this message translates to:
  /// **'Record one transaction to start.'**
  String get streakStart;

  /// No description provided for @streakRecord.
  ///
  /// In en, this message translates to:
  /// **'Record today'**
  String get streakRecord;

  /// No description provided for @streakFailed.
  ///
  /// In en, this message translates to:
  /// **'Your streak could not be loaded.'**
  String get streakFailed;

  /// No description provided for @streakBest.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Best: 1 day} other{Best: {days} days}}'**
  String streakBest(int days);

  /// No description provided for @streakWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get streakWeek;

  /// No description provided for @streakOfMonth.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{{done} of 1 day} other{{done} of {days} days}}'**
  String streakOfMonth(int done, int days);

  /// No description provided for @streakLogged.
  ///
  /// In en, this message translates to:
  /// **'Recorded'**
  String get streakLogged;

  /// No description provided for @streakToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get streakToday;

  /// No description provided for @streakMilestones.
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get streakMilestones;

  /// No description provided for @streakTo.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day to {goal}} other{{days} days to {goal}}}'**
  String streakTo(int days, int goal);

  /// No description provided for @streakDayWord.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get streakDayWord;

  /// No description provided for @streakMore.
  ///
  /// In en, this message translates to:
  /// **'Open fully'**
  String get streakMore;

  /// No description provided for @streakLess.
  ///
  /// In en, this message translates to:
  /// **'Make smaller'**
  String get streakLess;

  /// No description provided for @streakLit.
  ///
  /// In en, this message translates to:
  /// **'Your flame is lit!'**
  String get streakLit;

  /// No description provided for @streakLevelUp.
  ///
  /// In en, this message translates to:
  /// **'Your flame has grown!'**
  String get streakLevelUp;

  /// No description provided for @streakStir.
  ///
  /// In en, this message translates to:
  /// **'Stir the flame'**
  String get streakStir;

  /// No description provided for @settingsSound.
  ///
  /// In en, this message translates to:
  /// **'Sounds'**
  String get settingsSound;

  /// No description provided for @streakDayDone.
  ///
  /// In en, this message translates to:
  /// **'{day}, recorded'**
  String streakDayDone(Object day);

  /// No description provided for @streakDayNone.
  ///
  /// In en, this message translates to:
  /// **'{day}, nothing recorded'**
  String streakDayNone(Object day);

  /// No description provided for @overviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overviewTitle;

  /// No description provided for @overviewLeft.
  ///
  /// In en, this message translates to:
  /// **'Left in Budgets'**
  String get overviewLeft;

  /// No description provided for @overviewDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{last day} =1{1 day left} other{{count} days left}}'**
  String overviewDays(int count);

  /// No description provided for @overviewSpent.
  ///
  /// In en, this message translates to:
  /// **'{amount} spent this period'**
  String overviewSpent(Object amount);

  /// No description provided for @overviewTrend.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get overviewTrend;

  /// No description provided for @overviewChange.
  ///
  /// In en, this message translates to:
  /// **'{change} vs {month}'**
  String overviewChange(String change, String month);

  /// No description provided for @overviewCategory.
  ///
  /// In en, this message translates to:
  /// **'Top category'**
  String get overviewCategory;

  /// No description provided for @overviewFlow.
  ///
  /// In en, this message translates to:
  /// **'Money flow'**
  String get overviewFlow;

  /// No description provided for @overviewSaved.
  ///
  /// In en, this message translates to:
  /// **'{percent} of income left'**
  String overviewSaved(Object percent);

  /// No description provided for @overviewNet.
  ///
  /// In en, this message translates to:
  /// **'net this month'**
  String get overviewNet;

  /// No description provided for @overviewBillsLeft.
  ///
  /// In en, this message translates to:
  /// **'still to pay this month'**
  String get overviewBillsLeft;

  /// No description provided for @overviewAssets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get overviewAssets;

  /// No description provided for @overviewDebts.
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get overviewDebts;

  /// No description provided for @overviewFailed.
  ///
  /// In en, this message translates to:
  /// **'Some figures could not be loaded.'**
  String get overviewFailed;

  /// No description provided for @overviewStreakDone.
  ///
  /// In en, this message translates to:
  /// **'today is recorded'**
  String get overviewStreakDone;

  /// No description provided for @overviewStreakOpen.
  ///
  /// In en, this message translates to:
  /// **'nothing recorded today'**
  String get overviewStreakOpen;

  /// No description provided for @streakCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String streakCount(int count);

  /// No description provided for @homeOverview.
  ///
  /// In en, this message translates to:
  /// **'Open the overview'**
  String get homeOverview;

  /// No description provided for @homeRateHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to see the rate'**
  String get homeRateHint;

  /// No description provided for @setupIncomeHint.
  ///
  /// In en, this message translates to:
  /// **'Budgets run from payday to payday.'**
  String get setupIncomeHint;

  /// No description provided for @walletsFind.
  ///
  /// In en, this message translates to:
  /// **'Find another one'**
  String get walletsFind;

  /// No description provided for @overviewSpendingNone.
  ///
  /// In en, this message translates to:
  /// **'No spending this month yet.'**
  String get overviewSpendingNone;

  /// No description provided for @walletFormPick.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get walletFormPick;

  /// No description provided for @currencyIdr.
  ///
  /// In en, this message translates to:
  /// **'Rupiah (Rp)'**
  String get currencyIdr;

  /// No description provided for @currencyUsd.
  ///
  /// In en, this message translates to:
  /// **'US dollar (\$)'**
  String get currencyUsd;

  /// No description provided for @goalsView.
  ///
  /// In en, this message translates to:
  /// **'Goals view'**
  String get goalsView;

  /// No description provided for @goalsViewStack.
  ///
  /// In en, this message translates to:
  /// **'Stack'**
  String get goalsViewStack;

  /// No description provided for @goalsViewWheel.
  ///
  /// In en, this message translates to:
  /// **'Wheel'**
  String get goalsViewWheel;

  /// No description provided for @goalsViewTicket.
  ///
  /// In en, this message translates to:
  /// **'Tickets'**
  String get goalsViewTicket;

  /// No description provided for @goalsPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous goal'**
  String get goalsPrevious;

  /// No description provided for @goalsNext.
  ///
  /// In en, this message translates to:
  /// **'Next goal'**
  String get goalsNext;

  /// No description provided for @goalsPosition.
  ///
  /// In en, this message translates to:
  /// **'{at} of {count}'**
  String goalsPosition(int at, int count);

  /// No description provided for @goalParts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 part} other{{count} parts}}'**
  String goalParts(int count);

  /// No description provided for @goalPartsTitle.
  ///
  /// In en, this message translates to:
  /// **'Parts'**
  String get goalPartsTitle;

  /// No description provided for @goalPartsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Split this goal into what it pays for, such as tickets, lodging and food.'**
  String get goalPartsEmpty;

  /// No description provided for @goalPartsOpen.
  ///
  /// In en, this message translates to:
  /// **'Not split yet'**
  String get goalPartsOpen;

  /// No description provided for @goalPartsAdd.
  ///
  /// In en, this message translates to:
  /// **'Split this goal'**
  String get goalPartsAdd;

  /// No description provided for @goalPartsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit parts'**
  String get goalPartsEdit;

  /// No description provided for @goalPartsSave.
  ///
  /// In en, this message translates to:
  /// **'Save parts'**
  String get goalPartsSave;

  /// No description provided for @goalPartsLeft.
  ///
  /// In en, this message translates to:
  /// **'{left} of {total} is not split yet. Savings fill the top part first.'**
  String goalPartsLeft(String left, String total);

  /// No description provided for @goalPartsRaise.
  ///
  /// In en, this message translates to:
  /// **'The target goes up to {total}.'**
  String goalPartsRaise(String total);

  /// No description provided for @goalPartsIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Every part needs a name and an amount.'**
  String get goalPartsIncomplete;

  /// No description provided for @goalPartsOver.
  ///
  /// In en, this message translates to:
  /// **'The parts add up to more than the target.'**
  String get goalPartsOver;

  /// No description provided for @goalPartSaved.
  ///
  /// In en, this message translates to:
  /// **'{saved} of {amount}'**
  String goalPartSaved(String saved, String amount);

  /// No description provided for @goalPartName.
  ///
  /// In en, this message translates to:
  /// **'What for'**
  String get goalPartName;

  /// No description provided for @goalPartAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a part'**
  String get goalPartAdd;

  /// No description provided for @goalPartRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove part'**
  String get goalPartRemove;

  /// No description provided for @goalPartPaid.
  ///
  /// In en, this message translates to:
  /// **'Already paid'**
  String get goalPartPaid;

  /// No description provided for @goalPartPaidAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid'**
  String goalPartPaidAmount(String amount);

  /// No description provided for @goalPartReady.
  ///
  /// In en, this message translates to:
  /// **'{amount} saved'**
  String goalPartReady(String amount);

  /// No description provided for @goalPartMark.
  ///
  /// In en, this message translates to:
  /// **'Mark {name} as paid'**
  String goalPartMark(String name);

  /// No description provided for @goalPartUnmark.
  ///
  /// In en, this message translates to:
  /// **'Mark {name} as not paid'**
  String goalPartUnmark(String name);

  /// No description provided for @goalPartPaidSaved.
  ///
  /// In en, this message translates to:
  /// **'{name} is paid'**
  String goalPartPaidSaved(String name);

  /// No description provided for @goalPartRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get goalPartRecord;

  /// No description provided for @goalShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get goalShare;

  /// No description provided for @goalShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share goal'**
  String get goalShareTitle;

  /// No description provided for @goalShareAmounts.
  ///
  /// In en, this message translates to:
  /// **'Show amounts'**
  String get goalShareAmounts;

  /// No description provided for @goalShareSend.
  ///
  /// In en, this message translates to:
  /// **'Share picture'**
  String get goalShareSend;

  /// No description provided for @targetNewHint.
  ///
  /// In en, this message translates to:
  /// **'Type it, say it, or fill it in.'**
  String get targetNewHint;

  /// No description provided for @targetQuickHint.
  ///
  /// In en, this message translates to:
  /// **'Bali trip: flights 200, hotel 300, June'**
  String get targetQuickHint;

  /// No description provided for @goalsPick.
  ///
  /// In en, this message translates to:
  /// **'Pick a goal or make a new one.'**
  String get goalsPick;

  /// No description provided for @goalEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get goalEdit;

  /// No description provided for @targetSetAside.
  ///
  /// In en, this message translates to:
  /// **'Set aside now (optional)'**
  String get targetSetAside;

  /// No description provided for @targetDateSave.
  ///
  /// In en, this message translates to:
  /// **'Use this date'**
  String get targetDateSave;

  /// No description provided for @walletGroupAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get walletGroupAdd;

  /// No description provided for @walletGroupOpen.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get walletGroupOpen;

  /// No description provided for @walletGroupMore.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String walletGroupMore(int count);

  /// No description provided for @transferSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get transferSwap;

  /// No description provided for @transferSwipe.
  ///
  /// In en, this message translates to:
  /// **'Swipe to transfer'**
  String get transferSwipe;

  /// No description provided for @transferBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get transferBalance;

  /// No description provided for @transferTotal.
  ///
  /// In en, this message translates to:
  /// **'Total moved'**
  String get transferTotal;

  /// No description provided for @registerKept.
  ///
  /// In en, this message translates to:
  /// **'Your data stays until you delete it.'**
  String get registerKept;

  /// No description provided for @registerDevices.
  ///
  /// In en, this message translates to:
  /// **'Opens on your other devices with the same account.'**
  String get registerDevices;

  /// No description provided for @registerNoBank.
  ///
  /// In en, this message translates to:
  /// **'Not connected to any bank account.'**
  String get registerNoBank;

  /// No description provided for @welcomeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get welcomeLanguage;

  /// No description provided for @keepTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how to keep it. What you filled in comes along either way.'**
  String get keepTitle;

  /// No description provided for @keepAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get keepAccount;

  /// No description provided for @keepAnonymous.
  ///
  /// In en, this message translates to:
  /// **'Go on without an account'**
  String get keepAnonymous;

  /// No description provided for @keepAnonymousHint.
  ///
  /// In en, this message translates to:
  /// **'Your data stays on the Simpul server for 30 days. If you sign in or create an account later, it comes along.'**
  String get keepAnonymousHint;

  /// No description provided for @cardSkinChange.
  ///
  /// In en, this message translates to:
  /// **'Change card skin'**
  String get cardSkinChange;

  /// No description provided for @keepDemoLimit.
  ///
  /// In en, this message translates to:
  /// **'Without an account you can keep up to {accounts} wallets and pockets and {budgets} budgets. Create an account or remove some first.'**
  String keepDemoLimit(int accounts, int budgets);

  /// No description provided for @voiceStop.
  ///
  /// In en, this message translates to:
  /// **'Done speaking'**
  String get voiceStop;

  /// No description provided for @walletAddWhat.
  ///
  /// In en, this message translates to:
  /// **'What to add?'**
  String get walletAddWhat;

  /// No description provided for @walletAddAsset.
  ///
  /// In en, this message translates to:
  /// **'Investment or debt'**
  String get walletAddAsset;

  /// No description provided for @cardsCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get cardsCategory;

  /// No description provided for @cardsCategoryShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get cardsCategoryShopping;

  /// No description provided for @cardsCategoryFood.
  ///
  /// In en, this message translates to:
  /// **'Food & drinks'**
  String get cardsCategoryFood;

  /// No description provided for @cardsCategorySport.
  ///
  /// In en, this message translates to:
  /// **'Sport & health'**
  String get cardsCategorySport;

  /// No description provided for @cardsCategoryFun.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get cardsCategoryFun;

  /// No description provided for @cardsCategoryTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get cardsCategoryTravel;

  /// No description provided for @cardsCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get cardsCategoryOther;

  /// No description provided for @memberGrouping.
  ///
  /// In en, this message translates to:
  /// **'Card layout'**
  String get memberGrouping;

  /// No description provided for @memberOneStack.
  ///
  /// In en, this message translates to:
  /// **'One stack'**
  String get memberOneStack;

  /// No description provided for @memberByCategory.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get memberByCategory;

  /// No description provided for @memberMenuDetail.
  ///
  /// In en, this message translates to:
  /// **'Shops, the gym and others'**
  String get memberMenuDetail;

  /// No description provided for @walletGroupMoney.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get walletGroupMoney;

  /// No description provided for @walletGroupCards.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card} other{{count} cards}}'**
  String walletGroupCards(int count);

  /// No description provided for @walletSort.
  ///
  /// In en, this message translates to:
  /// **'Sort cards'**
  String get walletSort;

  /// No description provided for @walletSortOwn.
  ///
  /// In en, this message translates to:
  /// **'My order'**
  String get walletSortOwn;

  /// No description provided for @walletSortValue.
  ///
  /// In en, this message translates to:
  /// **'Highest value'**
  String get walletSortValue;

  /// No description provided for @walletSortName.
  ///
  /// In en, this message translates to:
  /// **'Name A–Z'**
  String get walletSortName;

  /// No description provided for @walletFilterNone.
  ///
  /// In en, this message translates to:
  /// **'No cards of this kind.'**
  String get walletFilterNone;

  /// No description provided for @kindsAll.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get kindsAll;

  /// No description provided for @kindsCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get kindsCash;

  /// No description provided for @kindsCashDetail.
  ///
  /// In en, this message translates to:
  /// **'Bank, e-wallet, cash in hand'**
  String get kindsCashDetail;

  /// No description provided for @kindsCashOnly.
  ///
  /// In en, this message translates to:
  /// **'Cash only'**
  String get kindsCashOnly;

  /// No description provided for @kindsInvestments.
  ///
  /// In en, this message translates to:
  /// **'Investments'**
  String get kindsInvestments;

  /// No description provided for @kindsInvestmentsDetail.
  ///
  /// In en, this message translates to:
  /// **'Stocks, crypto, funds, gold, deposits'**
  String get kindsInvestmentsDetail;

  /// No description provided for @kindsInvestmentsOnly.
  ///
  /// In en, this message translates to:
  /// **'Investments only'**
  String get kindsInvestmentsOnly;

  /// No description provided for @kindsCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get kindsCustom;

  /// No description provided for @kindsCustomDetail.
  ///
  /// In en, this message translates to:
  /// **'Tick what should count'**
  String get kindsCustomDetail;

  /// No description provided for @homeTileBudgets.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get homeTileBudgets;

  /// No description provided for @homeTileCards.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get homeTileCards;

  /// No description provided for @homeTilesPick.
  ///
  /// In en, this message translates to:
  /// **'Cards on Home'**
  String get homeTilesPick;

  /// No description provided for @homeTilesMove.
  ///
  /// In en, this message translates to:
  /// **'Move {name}'**
  String homeTilesMove(String name);

  /// No description provided for @homeTilesMost.
  ///
  /// In en, this message translates to:
  /// **'Pick up to {count}. Drag to put them in order.'**
  String homeTilesMost(int count);

  /// No description provided for @homeBudgetsUsedOn.
  ///
  /// In en, this message translates to:
  /// **'{place} only · {percent} used'**
  String homeBudgetsUsedOn(String percent, String place);

  /// No description provided for @homeBudgetsUsed.
  ///
  /// In en, this message translates to:
  /// **'{percent} used'**
  String homeBudgetsUsed(String percent);

  /// No description provided for @homeBudgetsIn.
  ///
  /// In en, this message translates to:
  /// **'Budgets in {place}'**
  String homeBudgetsIn(String place);

  /// No description provided for @homeBillsNone.
  ///
  /// In en, this message translates to:
  /// **'None in the next {days} days'**
  String homeBillsNone(int days);

  /// No description provided for @homeGoalsNone.
  ///
  /// In en, this message translates to:
  /// **'No goals yet'**
  String get homeGoalsNone;

  /// No description provided for @homeNoTransactionsThen.
  ///
  /// In en, this message translates to:
  /// **'No transactions in the last {days} days.'**
  String homeNoTransactionsThen(int days);

  /// No description provided for @homeTransactionsFailed.
  ///
  /// In en, this message translates to:
  /// **'The transactions of this period could not be loaded.'**
  String get homeTransactionsFailed;

  /// No description provided for @kindsHint.
  ///
  /// In en, this message translates to:
  /// **'Choose what counts'**
  String get kindsHint;

  /// No description provided for @kindsWithout.
  ///
  /// In en, this message translates to:
  /// **'Without {kinds}'**
  String kindsWithout(String kinds);

  /// No description provided for @walletOfAssets.
  ///
  /// In en, this message translates to:
  /// **'of total assets'**
  String get walletOfAssets;

  /// No description provided for @walletAssetsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} asset} other{{count} assets}}'**
  String walletAssetsCount(int count);

  /// No description provided for @walletDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get walletDetails;

  /// No description provided for @assetSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get assetSwap;

  /// No description provided for @assetSwapSwipe.
  ///
  /// In en, this message translates to:
  /// **'Swipe to swap'**
  String get assetSwapSwipe;

  /// No description provided for @assetSwapTitle.
  ///
  /// In en, this message translates to:
  /// **'Swap assets'**
  String get assetSwapTitle;

  /// No description provided for @assetSwapFrom.
  ///
  /// In en, this message translates to:
  /// **'From asset'**
  String get assetSwapFrom;

  /// No description provided for @assetSwapTo.
  ///
  /// In en, this message translates to:
  /// **'To asset'**
  String get assetSwapTo;

  /// No description provided for @assetSwapHeld.
  ///
  /// In en, this message translates to:
  /// **'Held'**
  String get assetSwapHeld;

  /// No description provided for @assetSwapShort.
  ///
  /// In en, this message translates to:
  /// **'Only {quantity} of {name} is held.'**
  String assetSwapShort(String name, String quantity);

  /// No description provided for @assetSwapNeedTwo.
  ///
  /// In en, this message translates to:
  /// **'Nothing to swap or sell yet. Stocks, crypto, funds and gold can be.'**
  String get assetSwapNeedTwo;

  /// No description provided for @assetSwapNote.
  ///
  /// In en, this message translates to:
  /// **'What arrives counts as bought at today\'s price. No Wallet money moves.'**
  String get assetSwapNote;

  /// No description provided for @assetSwapGone.
  ///
  /// In en, this message translates to:
  /// **'{name} is used up and archived.'**
  String assetSwapGone(String name);

  /// No description provided for @assetSwapValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get assetSwapValue;

  /// No description provided for @assetSwapSaved.
  ///
  /// In en, this message translates to:
  /// **'Swapped {from} for {to}'**
  String assetSwapSaved(String from, String to);

  /// No description provided for @assetSwapUseMarket.
  ///
  /// In en, this message translates to:
  /// **'Use today\'s prices'**
  String get assetSwapUseMarket;

  /// No description provided for @assetSwapNoRate.
  ///
  /// In en, this message translates to:
  /// **'Type what arrives: no exchange rate yet.'**
  String get assetSwapNoRate;

  /// No description provided for @assetQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get assetQuantity;

  /// No description provided for @assetPrice.
  ///
  /// In en, this message translates to:
  /// **'Price now'**
  String get assetPrice;

  /// No description provided for @assetAverage.
  ///
  /// In en, this message translates to:
  /// **'Average buy price'**
  String get assetAverage;

  /// No description provided for @assetCost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get assetCost;

  /// No description provided for @assetGain.
  ///
  /// In en, this message translates to:
  /// **'Gain or loss'**
  String get assetGain;

  /// No description provided for @assetInterest.
  ///
  /// In en, this message translates to:
  /// **'Interest a year'**
  String get assetInterest;

  /// No description provided for @assetMaturity.
  ///
  /// In en, this message translates to:
  /// **'Matures'**
  String get assetMaturity;

  /// No description provided for @assetShare.
  ///
  /// In en, this message translates to:
  /// **'Part of {group}'**
  String assetShare(String group);

  /// No description provided for @assetEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit asset'**
  String get assetEdit;

  /// No description provided for @assetNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get assetNote;

  /// No description provided for @walletMenu.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get walletMenu;

  /// No description provided for @walletInBudgets.
  ///
  /// In en, this message translates to:
  /// **'In Budgets'**
  String get walletInBudgets;

  /// No description provided for @walletRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent transactions'**
  String get walletRecent;

  /// No description provided for @homePeriodPick.
  ///
  /// In en, this message translates to:
  /// **'Set the period'**
  String get homePeriodPick;

  /// No description provided for @periodCurrent.
  ///
  /// In en, this message translates to:
  /// **'This period'**
  String get periodCurrent;

  /// No description provided for @periodWeek.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get periodMonth;

  /// No description provided for @periodLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get periodLastMonth;

  /// No description provided for @periodApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get periodApply;

  /// No description provided for @periodPickEnd.
  ///
  /// In en, this message translates to:
  /// **'Pick the last day'**
  String get periodPickEnd;

  /// No description provided for @periodFailed.
  ///
  /// In en, this message translates to:
  /// **'The figures of this period did not load.'**
  String get periodFailed;

  /// No description provided for @homeBudgetsNoneHere.
  ///
  /// In en, this message translates to:
  /// **'No Budget on this card yet.'**
  String get homeBudgetsNoneHere;

  /// No description provided for @homeBillsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} bill} other{{count} bills}}'**
  String homeBillsCount(int count);

  /// No description provided for @homeBillsTitle.
  ///
  /// In en, this message translates to:
  /// **'Bills due'**
  String get homeBillsTitle;

  /// No description provided for @allCards.
  ///
  /// In en, this message translates to:
  /// **'All cards'**
  String get allCards;

  /// No description provided for @budgetFill.
  ///
  /// In en, this message translates to:
  /// **'Fill it now'**
  String get budgetFill;

  /// No description provided for @assetSell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get assetSell;

  /// No description provided for @assetSellTitle.
  ///
  /// In en, this message translates to:
  /// **'Sell asset'**
  String get assetSellTitle;

  /// No description provided for @assetSellTo.
  ///
  /// In en, this message translates to:
  /// **'Goes to'**
  String get assetSellTo;

  /// No description provided for @assetSellSwipe.
  ///
  /// In en, this message translates to:
  /// **'Swipe to sell'**
  String get assetSellSwipe;

  /// No description provided for @assetSellNote.
  ///
  /// In en, this message translates to:
  /// **'Enter what you really received. It goes to Free Funds, does not count as income, and cannot be voided.'**
  String get assetSellNote;

  /// No description provided for @assetSellSaved.
  ///
  /// In en, this message translates to:
  /// **'{amount} from {name} went to {wallet}'**
  String assetSellSaved(String amount, String name, String wallet);

  /// No description provided for @activitySale.
  ///
  /// In en, this message translates to:
  /// **'Sold {what}'**
  String activitySale(String what);

  /// No description provided for @activitySaleBare.
  ///
  /// In en, this message translates to:
  /// **'Asset sold'**
  String get activitySaleBare;

  /// No description provided for @journalTypeSale.
  ///
  /// In en, this message translates to:
  /// **'Asset sale'**
  String get journalTypeSale;

  /// No description provided for @crashText.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on this screen. Your data is safe.'**
  String get crashText;

  /// No description provided for @crashReload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get crashReload;

  /// No description provided for @setupChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you want'**
  String get setupChooseTitle;

  /// No description provided for @setupChooseTitleRest.
  ///
  /// In en, this message translates to:
  /// **'to set up first?'**
  String get setupChooseTitleRest;

  /// No description provided for @setupChooseHint.
  ///
  /// In en, this message translates to:
  /// **'You can add the rest in the app at any time.'**
  String get setupChooseHint;

  /// No description provided for @setupPickWallets.
  ///
  /// In en, this message translates to:
  /// **'Wallets'**
  String get setupPickWallets;

  /// No description provided for @setupPickWalletsHint.
  ///
  /// In en, this message translates to:
  /// **'Bank, e-wallet, cash. Always set up.'**
  String get setupPickWalletsHint;

  /// No description provided for @setupPickBudgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get setupPickBudgets;

  /// No description provided for @setupPickBudgetsHint.
  ///
  /// In en, this message translates to:
  /// **'Payday and what you may spend.'**
  String get setupPickBudgetsHint;

  /// No description provided for @setupPickGoalsHint.
  ///
  /// In en, this message translates to:
  /// **'What you are saving for.'**
  String get setupPickGoalsHint;

  /// No description provided for @setupPickBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get setupPickBills;

  /// No description provided for @setupPickBillsHint.
  ///
  /// In en, this message translates to:
  /// **'What you pay every month.'**
  String get setupPickBillsHint;

  /// No description provided for @setupPickAssets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get setupPickAssets;

  /// No description provided for @setupPickAssetsHint.
  ///
  /// In en, this message translates to:
  /// **'Gold, stocks, deposits.'**
  String get setupPickAssetsHint;

  /// No description provided for @setupPickCardsHint.
  ///
  /// In en, this message translates to:
  /// **'The codes you show at the till.'**
  String get setupPickCardsHint;

  /// No description provided for @setupSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get setupSkip;

  /// No description provided for @setupItemName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get setupItemName;

  /// No description provided for @setupItemRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String setupItemRemove(String name);

  /// No description provided for @setupGoalsTitle.
  ///
  /// In en, this message translates to:
  /// **'What are you saving for?'**
  String get setupGoalsTitle;

  /// No description provided for @setupGoalsHint.
  ///
  /// In en, this message translates to:
  /// **'Name it, set the amount and the date. The money can come later.'**
  String get setupGoalsHint;

  /// No description provided for @setupGoalsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a goal'**
  String get setupGoalsAdd;

  /// No description provided for @setupGoalTarget.
  ///
  /// In en, this message translates to:
  /// **'Amount to reach'**
  String get setupGoalTarget;

  /// No description provided for @setupGoalEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency fund'**
  String get setupGoalEmergency;

  /// No description provided for @setupGoalHoliday.
  ///
  /// In en, this message translates to:
  /// **'Holiday'**
  String get setupGoalHoliday;

  /// No description provided for @setupGoalGadget.
  ///
  /// In en, this message translates to:
  /// **'Gadget'**
  String get setupGoalGadget;

  /// No description provided for @setupBillsTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you pay every month?'**
  String get setupBillsTitle;

  /// No description provided for @setupBillsHint.
  ///
  /// In en, this message translates to:
  /// **'Simpul shows them before they are due.'**
  String get setupBillsHint;

  /// No description provided for @setupBillsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a bill'**
  String get setupBillsAdd;

  /// No description provided for @setupBillPower.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get setupBillPower;

  /// No description provided for @setupBillRent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get setupBillRent;

  /// No description provided for @setupBillPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone credit'**
  String get setupBillPhone;

  /// No description provided for @setupAssetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Do you own assets outside your Wallets?'**
  String get setupAssetsTitle;

  /// No description provided for @setupAssetsHint.
  ///
  /// In en, this message translates to:
  /// **'They count towards your net worth.'**
  String get setupAssetsHint;

  /// No description provided for @setupAssetsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add an asset'**
  String get setupAssetsAdd;

  /// No description provided for @setupCardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Which member cards do you carry?'**
  String get setupCardsTitle;

  /// No description provided for @setupCardsHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the number, then show the code on your phone.'**
  String get setupCardsHint;

  /// No description provided for @setupCardsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a member card'**
  String get setupCardsAdd;

  /// No description provided for @doneExtras.
  ///
  /// In en, this message translates to:
  /// **'{count} {what}'**
  String doneExtras(int count, String what);

  /// No description provided for @doneUnsaved.
  ///
  /// In en, this message translates to:
  /// **'{count} entries are not saved yet. Your Wallets and Budgets are safe.'**
  String doneUnsaved(int count);

  /// No description provided for @keepHeadline.
  ///
  /// In en, this message translates to:
  /// **'All your money, in one *knot.*'**
  String get keepHeadline;

  /// No description provided for @setupBillDay.
  ///
  /// In en, this message translates to:
  /// **'Every month on day {day}'**
  String setupBillDay(int day);

  /// No description provided for @homePeriod.
  ///
  /// In en, this message translates to:
  /// **'Period {start} – {end}'**
  String homePeriod(String start, String end);

  /// No description provided for @homeMoreTransactions.
  ///
  /// In en, this message translates to:
  /// **'Older transactions are in Activity'**
  String get homeMoreTransactions;

  /// No description provided for @googleMissing.
  ///
  /// In en, this message translates to:
  /// **'Signing in with Google is not set up in this version. Use your email for now.'**
  String get googleMissing;

  /// No description provided for @accountSpacesFull.
  ///
  /// In en, this message translates to:
  /// **'That account already has 5 Spaces, so the data here does not fit. Your data here is still here.'**
  String get accountSpacesFull;

  /// No description provided for @settingsConnect.
  ///
  /// In en, this message translates to:
  /// **'Save to an account'**
  String get settingsConnect;

  /// No description provided for @settingsConnectHint.
  ///
  /// In en, this message translates to:
  /// **'Your data here moves to your account.'**
  String get settingsConnectHint;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow the phone'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @moneyKeysDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get moneyKeysDone;

  /// No description provided for @setupQuickAdd.
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get setupQuickAdd;

  /// No description provided for @setupBillDayPick.
  ///
  /// In en, this message translates to:
  /// **'Due every month on the'**
  String get setupBillDayPick;

  /// No description provided for @budgetsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit budget'**
  String get budgetsEdit;

  /// No description provided for @setupCardGym.
  ///
  /// In en, this message translates to:
  /// **'Gym'**
  String get setupCardGym;

  /// No description provided for @sheetPull.
  ///
  /// In en, this message translates to:
  /// **'Pull for full screen'**
  String get sheetPull;

  /// No description provided for @keyDecimal.
  ///
  /// In en, this message translates to:
  /// **'Decimal point'**
  String get keyDecimal;

  /// No description provided for @categoryInternet.
  ///
  /// In en, this message translates to:
  /// **'Internet & phone'**
  String get categoryInternet;

  /// No description provided for @categoryTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get categoryTravel;

  /// No description provided for @categoryTechnology.
  ///
  /// In en, this message translates to:
  /// **'Tech'**
  String get categoryTechnology;

  /// No description provided for @categoryPersonalCare.
  ///
  /// In en, this message translates to:
  /// **'Personal care'**
  String get categoryPersonalCare;

  /// No description provided for @categoryKids.
  ///
  /// In en, this message translates to:
  /// **'Kids'**
  String get categoryKids;

  /// No description provided for @categorySocialLife.
  ///
  /// In en, this message translates to:
  /// **'Social life'**
  String get categorySocialLife;

  /// No description provided for @categoryPets.
  ///
  /// In en, this message translates to:
  /// **'Pets'**
  String get categoryPets;

  /// No description provided for @categoryInstallments.
  ///
  /// In en, this message translates to:
  /// **'Installments'**
  String get categoryInstallments;

  /// No description provided for @categoryPart.
  ///
  /// In en, this message translates to:
  /// **'{part, select, food_drinks_eating_out{Eating out} food_drinks_coffee_snacks{Coffee & snacks} food_drinks_delivery{Delivery} groceries_monthly{Monthly shop} groceries_fresh{Fresh food} groceries_household{Household supplies} transport_fuel{Fuel} transport_ride_hailing{Rides} transport_public{Public transport} transport_parking_toll{Parking & tolls} transport_service{Vehicle service} shopping_clothes{Clothes} shopping_home_goods{Home goods} shopping_hobby{Hobbies} bills_utilities_electricity{Electricity} bills_utilities_water{Water} bills_utilities_gas{Gas} housing_rent{Rent} housing_repairs{Repairs} housing_helper{Home help} health_doctor{Doctor} health_medicine{Medicine} health_fitness{Fitness} health_insurance{Insurance} entertainment_movies{Movies} entertainment_games{Games} entertainment_events{Events} entertainment_books{Books} education_tuition{Tuition} education_courses{Courses} education_supplies{Supplies} subscriptions_video{Video} subscriptions_music{Music} subscriptions_software{Software} subscriptions_cloud{Cloud storage} family_gifts_parents{Parents} family_gifts_gifts{Gifts} family_gifts_donations{Donations} fees_admin_bank_fees{Bank fees} fees_admin_taxes{Taxes} fees_admin_fines{Fines} internet_home{Home wifi} internet_mobile{Mobile plan} travel_tickets{Tickets} travel_hotels{Hotels} travel_activities{Activities} technology_gadgets{Gadgets} technology_accessories{Accessories} personal_care_haircut{Haircut} personal_care_skincare{Skincare} personal_care_laundry{Laundry} kids_school{Kids school} kids_toys{Toys} kids_baby{Baby needs} social_life_hangouts{Hangouts} social_life_celebrations{Celebrations} pets_food{Pet food} pets_vet{Vet} installments_paylater{Pay later} installments_vehicle{Vehicle loan} installments_mortgage{Mortgage} other{}}'**
  String categoryPart(String part);

  /// No description provided for @categoryNarrow.
  ///
  /// In en, this message translates to:
  /// **'More exactly'**
  String get categoryNarrow;

  /// No description provided for @budgetIconsMore.
  ///
  /// In en, this message translates to:
  /// **'More icons'**
  String get budgetIconsMore;

  /// No description provided for @budgetIconsLess.
  ///
  /// In en, this message translates to:
  /// **'Fewer icons'**
  String get budgetIconsLess;

  /// No description provided for @pocketRest.
  ///
  /// In en, this message translates to:
  /// **'What is left, worked out for you'**
  String get pocketRest;

  /// No description provided for @wealthFollow.
  ///
  /// In en, this message translates to:
  /// **'Follow the market price'**
  String get wealthFollow;

  /// No description provided for @wealthFollowNote.
  ///
  /// In en, this message translates to:
  /// **'{price} · {source}'**
  String wealthFollowNote(String price, String source);

  /// No description provided for @wealthFollowGold.
  ///
  /// In en, this message translates to:
  /// **'World gold price per gram. Shop prices can differ.'**
  String get wealthFollowGold;

  /// No description provided for @wealthFollowLoading.
  ///
  /// In en, this message translates to:
  /// **'Getting the price…'**
  String get wealthFollowLoading;

  /// No description provided for @wealthFollowNone.
  ///
  /// In en, this message translates to:
  /// **'No price right now. Type one yourself.'**
  String get wealthFollowNone;

  /// No description provided for @wealthGain.
  ///
  /// In en, this message translates to:
  /// **'Gain or loss'**
  String get wealthGain;

  /// No description provided for @billsFound.
  ///
  /// In en, this message translates to:
  /// **'Looks like a regular one'**
  String get billsFound;

  /// No description provided for @billsFoundWave.
  ///
  /// In en, this message translates to:
  /// **'Not a bill: {name}'**
  String billsFoundWave(String name);

  /// No description provided for @keyClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get keyClear;

  /// No description provided for @keyEquals.
  ///
  /// In en, this message translates to:
  /// **'Work out'**
  String get keyEquals;

  /// No description provided for @wealthDetectedHint.
  ///
  /// In en, this message translates to:
  /// **'Recognised by its name. Tap to change.'**
  String get wealthDetectedHint;

  /// No description provided for @wealthPopular.
  ///
  /// In en, this message translates to:
  /// **'Type its name, or pick one'**
  String get wealthPopular;

  /// No description provided for @wealthNoteAdd.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get wealthNoteAdd;

  /// No description provided for @billsDetected.
  ///
  /// In en, this message translates to:
  /// **'Recognised: {what}'**
  String billsDetected(String what);

  /// No description provided for @targetQuickAdd.
  ///
  /// In en, this message translates to:
  /// **'Fill in from one sentence'**
  String get targetQuickAdd;

  /// No description provided for @targetNameHint.
  ///
  /// In en, this message translates to:
  /// **'Name of the goal'**
  String get targetNameHint;

  /// No description provided for @billsFirstOn.
  ///
  /// In en, this message translates to:
  /// **'First bill {date}'**
  String billsFirstOn(String date);

  /// No description provided for @billsNextOn.
  ///
  /// In en, this message translates to:
  /// **'Next one {date}'**
  String billsNextOn(String date);

  /// No description provided for @billsNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Customer number, plan or anything else'**
  String get billsNoteHint;

  /// No description provided for @billsFoundLine.
  ///
  /// In en, this message translates to:
  /// **'{name} · {amount}'**
  String billsFoundLine(String name, String amount);

  /// No description provided for @billsFoundAdd.
  ///
  /// In en, this message translates to:
  /// **'Add as bill'**
  String get billsFoundAdd;

  /// No description provided for @billsFoundNot.
  ///
  /// In en, this message translates to:
  /// **'Not a bill'**
  String get billsFoundNot;

  /// No description provided for @billsChangedUp.
  ///
  /// In en, this message translates to:
  /// **'{name} went up'**
  String billsChangedUp(String name);

  /// No description provided for @billsChangedDown.
  ///
  /// In en, this message translates to:
  /// **'{name} went down'**
  String billsChangedDown(String name);

  /// No description provided for @billsChangedBody.
  ///
  /// In en, this message translates to:
  /// **'Paid {paid} on {date}. The bill says {bill}.'**
  String billsChangedBody(String paid, String date, String bill);

  /// No description provided for @billsChangedUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update to {amount}'**
  String billsChangedUpdate(String amount);

  /// No description provided for @billsChangedIgnore.
  ///
  /// In en, this message translates to:
  /// **'Ignore'**
  String get billsChangedIgnore;

  /// No description provided for @billsPaidShare.
  ///
  /// In en, this message translates to:
  /// **'{percent}% paid'**
  String billsPaidShare(int percent);

  /// No description provided for @billsCalendarShow.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get billsCalendarShow;

  /// No description provided for @spaceRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the Space {name}?'**
  String spaceRemoveTitle(String name);

  /// No description provided for @spaceRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'All wallets, transactions, budgets and assets in this Space are deleted for good and cannot be brought back. Your other Spaces stay.'**
  String get spaceRemoveBody;

  /// No description provided for @spaceRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'The Space was not deleted. Check your connection and try again.'**
  String get spaceRemoveFailed;

  /// No description provided for @spaceMainNote.
  ///
  /// In en, this message translates to:
  /// **'The main Space belongs to your account, so it goes only with the account.'**
  String get spaceMainNote;

  /// No description provided for @introGrowthTitle.
  ///
  /// In en, this message translates to:
  /// **'Watch it *grow.*'**
  String get introGrowthTitle;

  /// No description provided for @introGrowthBody.
  ///
  /// In en, this message translates to:
  /// **'Goals, assets and bills in sight.'**
  String get introGrowthBody;

  /// No description provided for @introQuickLine.
  ///
  /// In en, this message translates to:
  /// **'coffee 25k with gopay'**
  String get introQuickLine;

  /// No description provided for @welcomeLoginEmail.
  ///
  /// In en, this message translates to:
  /// **'Log in with email'**
  String get welcomeLoginEmail;

  /// No description provided for @welcomeSampleNote.
  ///
  /// In en, this message translates to:
  /// **'This is sample data'**
  String get welcomeSampleNote;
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

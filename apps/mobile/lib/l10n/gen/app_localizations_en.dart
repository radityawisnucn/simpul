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
  String get stagingBanner => 'STAGING';

  @override
  String get welcomeTryDemo => 'Try sample data';

  @override
  String get welcomeNotice =>
      'Personal finance tracker. Not a bank. No real money moves.';

  @override
  String get errorGeneric => 'Could not reach the server. Try again.';

  @override
  String get demoRateLimited =>
      'Too many demo starts from this network. Try again in a while.';

  @override
  String get errorRateLimited => 'Too many attempts. Try again in a moment.';

  @override
  String errorRateLimitedSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seconds',
      one: '1 second',
    );
    return 'Too many attempts. Try again in $_temp0.';
  }

  @override
  String errorRateLimitedMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return 'Too many attempts. Try again in $_temp0.';
  }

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
  String get setPasswordHint =>
      'A Google account without a password only needs a new one.';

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
  String get fieldCurrentPassword => 'Old password';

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
  String get welcomeHeadline => 'Your money, one *knot.*';

  @override
  String get welcomeBody => 'A personal money tracker, not a bank.';

  @override
  String get welcomeStart => 'Get started';

  @override
  String get knotPocket => 'Pocket';

  @override
  String get knotBudget => 'Budget';

  @override
  String get knotAsset => 'Assets';

  @override
  String get hintName => 'Nickname';

  @override
  String setupStep(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get setupIncomeTitle => 'When do you get paid?';

  @override
  String get setupCurrency => 'Budget currency';

  @override
  String setupCurrencyHint(String other) {
    return '$other Wallets are still tracked, but not split into Budgets.';
  }

  @override
  String get freqMonthly => 'Once a month';

  @override
  String get freqBiweekly => 'Every two weeks';

  @override
  String get freqWeekly => 'Once a week';

  @override
  String get freqDaily => 'Every day';

  @override
  String get setupNextDate => 'Nearest payday';

  @override
  String get setupPickDate => 'Pick a date';

  @override
  String get next => 'Continue';

  @override
  String get close => 'Close';

  @override
  String get save => 'Save';

  @override
  String get walletsTitle => 'Wallets you use';

  @override
  String get walletsSubtitle =>
      'Add them all now. Start with the ones you use most.';

  @override
  String get walletsAdd => 'Add wallet';

  @override
  String get walletsAddMore => 'Add another wallet';

  @override
  String get walletsTotal => 'Total assets';

  @override
  String walletsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wallets',
      one: '1 wallet',
    );
    return '$_temp0';
  }

  @override
  String walletsLimit(int max) {
    return 'You can have at most $max wallets and pockets.';
  }

  @override
  String get walletPickTitle => 'Choose a wallet';

  @override
  String get walletSearch => 'Search a bank or e-wallet';

  @override
  String get walletFilterAll => 'All';

  @override
  String get walletTypeBank => 'Bank';

  @override
  String get walletTypeEwallet => 'E-wallet';

  @override
  String get walletTypeCash => 'Cash';

  @override
  String get walletPopular => 'Most used';

  @override
  String get walletOthers => 'Others';

  @override
  String get walletNoMatch => 'Nothing found.';

  @override
  String get walletDefaultName => 'Main';

  @override
  String get walletBalance => 'Current balance';

  @override
  String get walletCurrency => 'Currency';

  @override
  String get walletBudgeted => 'Include in budget';

  @override
  String walletBudgetedOff(String currency) {
    return 'Only $currency wallets can be budgeted.';
  }

  @override
  String walletNameTaken(String institution) {
    return '$institution already has a wallet with this name.';
  }

  @override
  String walletBalanceMax(String amount) {
    return 'At most $amount.';
  }

  @override
  String get walletDelete => 'Delete wallet';

  @override
  String get pocketsTitle => 'Split wallets into pockets?';

  @override
  String get pocketsSingle => 'One pocket. You can split it later.';

  @override
  String get pocketDefaultDaily => 'Daily';

  @override
  String get pocketDefaultSavings => 'Savings';

  @override
  String pocketNumbered(int number) {
    return 'Pocket $number';
  }

  @override
  String get pocketAmount => 'Amount in pocket';

  @override
  String get pocketAdd => 'Add Pocket';

  @override
  String get pocketRemove => 'Remove pocket';

  @override
  String pocketOver(String amount) {
    return '$amount too much.';
  }

  @override
  String get pocketNameTaken => 'This pocket name is already used.';

  @override
  String get budgetsTitle => 'What is the money for?';

  @override
  String get budgetsNone =>
      'No wallet is included in budgets yet. Just continue.';

  @override
  String get budgetFood => 'Food';

  @override
  String get budgetTransport => 'Transport';

  @override
  String get budgetInternet => 'Internet';

  @override
  String get budgetFun => 'Entertainment';

  @override
  String get budgetUntilPayday => 'Limit, until payday';

  @override
  String budgetBillDay(int day) {
    return 'Bill, monthly on day $day';
  }

  @override
  String get budgetMonthly => 'Limit, monthly';

  @override
  String get budgetOther => 'Another budget';

  @override
  String get budgetIcon => 'Icon';

  @override
  String get budgetEditIcon => 'Change icon';

  @override
  String budgetIconName(String icon) {
    String _temp0 = intl.Intl.selectLogic(icon, {
      'restaurant': 'Food',
      'local_cafe': 'Coffee',
      'delivery_dining': 'Delivery',
      'shopping_basket': 'Groceries',
      'shopping_bag': 'Shopping',
      'directions_car': 'Car',
      'two_wheeler': 'Motorbike',
      'local_gas_station': 'Fuel',
      'train': 'Train',
      'flight': 'Travel',
      'home': 'Home',
      'wifi': 'Internet',
      'smartphone': 'Phone',
      'bolt': 'Electricity',
      'receipt_long': 'Bills',
      'smart_display': 'Entertainment',
      'favorite': 'Health',
      'shopping_cart': 'Monthly shop',
      'egg': 'Fresh food',
      'ramen_dining': 'Noodles',
      'local_pizza': 'Pizza',
      'icecream': 'Ice cream',
      'cake': 'Cake',
      'kitchen': 'Kitchen',
      'directions_bus': 'Bus',
      'local_taxi': 'Taxi',
      'directions_bike': 'Bicycle',
      'local_parking': 'Parking',
      'build': 'Service',
      'hotel': 'Hotel',
      'beach_access': 'Beach',
      'hiking': 'Hiking',
      'map': 'Map',
      'luggage': 'Luggage',
      'camera_alt': 'Camera',
      'chair': 'Furniture',
      'bed': 'Bedroom',
      'lightbulb': 'Light',
      'water_drop': 'Water',
      'propane_tank': 'Gas',
      'handyman': 'Repairs',
      'cleaning_services': 'Cleaning',
      'local_laundry_service': 'Laundry',
      'yard': 'Garden',
      'key': 'Key',
      'router': 'Home wifi',
      'tv': 'TV',
      'checkroom': 'Clothes',
      'watch': 'Watch',
      'diamond': 'Jewellery',
      'spa': 'Skincare',
      'content_cut': 'Haircut',
      'face': 'Face',
      'medical_services': 'Doctor',
      'medication': 'Medicine',
      'health_and_safety': 'Insurance',
      'fitness_center': 'Sport',
      'sports_soccer': 'Football',
      'pool': 'Swimming',
      'movie': 'Films',
      'sports_esports': 'Games',
      'music_note': 'Music',
      'confirmation_number': 'Tickets',
      'palette': 'Hobby',
      'menu_book': 'Books',
      'school': 'Education',
      'cast_for_education': 'Courses',
      'edit': 'Stationery',
      'work': 'Work',
      'devices': 'Gadgets',
      'headphones': 'Accessories',
      'apps': 'Apps',
      'cloud': 'Cloud',
      'autorenew': 'Subscriptions',
      'credit_card': 'Installments',
      'account_balance': 'Bank',
      'savings': 'Savings',
      'payments': 'Cash',
      'gavel': 'Fines',
      'groups': 'Friends',
      'celebration': 'Party',
      'card_giftcard': 'Gifts',
      'volunteer_activism': 'Donations',
      'mosque': 'Mosque',
      'church': 'Church',
      'elderly': 'Parents',
      'child_care': 'Children',
      'toys': 'Toys',
      'pets': 'Pets',
      'other': 'Tag',
    });
    return '$_temp0';
  }

  @override
  String get budgetName => 'Budget name';

  @override
  String get budgetAmount => 'Amount';

  @override
  String get budgetDay => 'Due day, 1 to 31';

  @override
  String get budgetDayInvalid => 'Enter a day from 1 to 31.';

  @override
  String get budgetNameTaken => 'This name is already used.';

  @override
  String budgetOverFree(String amount) {
    return 'Only $amount is left.';
  }

  @override
  String get budgetRemove => 'Remove budget';

  @override
  String get freeFunds => 'Free Funds';

  @override
  String freeFundsIn(String place) {
    return 'Free Funds in $place';
  }

  @override
  String freeFundsAmount(String amount) {
    return 'Free Funds $amount';
  }

  @override
  String get reviewTitle => 'Your money, laid out';

  @override
  String reviewPocket(String name) {
    return 'Pocket $name';
  }

  @override
  String get reviewNoPocket => 'no pockets';

  @override
  String get reviewHint => 'You can change this any time from the Wallet tab.';

  @override
  String get reviewSave => 'Save and start';

  @override
  String get reviewSaving => 'Saving...';

  @override
  String get reviewRetry => 'Try again';

  @override
  String get reviewErrorLimit =>
      'This setup has too many Wallets, Pockets or Budgets. Remove some and save again.';

  @override
  String get reviewErrorFunds =>
      'A Budget is larger than the Free Funds of its Pocket. Lower an amount and save again.';

  @override
  String get reviewErrorName =>
      'Two Wallets, Pockets or Budgets share a name. Change one of the names and save again.';

  @override
  String get reviewErrorInvalid =>
      'Something in this setup is not valid. Check the names and amounts, then try again.';

  @override
  String doneWallets(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wallets',
      one: '1 wallet',
    );
    return '$_temp0, Total assets $amount';
  }

  @override
  String donePockets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pockets',
      one: '1 pocket',
    );
    return '$_temp0';
  }

  @override
  String doneBudgets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budgets',
      one: '1 budget',
    );
    return '$_temp0';
  }

  @override
  String get doneHome => 'Go to Home';

  @override
  String get navHome => 'Home';

  @override
  String get navWallet => 'Wallet';

  @override
  String get navAdd => 'Add';

  @override
  String get navActivity => 'Activity';

  @override
  String get totalBalance => 'Total balance';

  @override
  String freeFundsShort(String amount) {
    return 'Free Funds short by $amount';
  }

  @override
  String get activeCard => 'Active card';

  @override
  String get switchCard => 'Change';

  @override
  String combinedWallets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wallets combined',
      one: '1 wallet combined',
    );
    return '$_temp0';
  }

  @override
  String get manageWallets => 'Manage wallets';

  @override
  String get spent => 'Spent';

  @override
  String get ofIncome => 'of income';

  @override
  String get ofPlan => 'of plan';

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String budgetLeftOf(String amount) {
    return 'left of $amount';
  }

  @override
  String budgetOverLimit(String amount) {
    return 'Over limit by $amount';
  }

  @override
  String get recentTransactions => 'Recent transactions';

  @override
  String get noTransactions => 'No transactions yet';

  @override
  String get moneyLoadFailed =>
      'Your Wallet data could not be loaded. Check your connection, then try again.';

  @override
  String get moneyStale =>
      'Could not refresh. The numbers below may be out of date.';

  @override
  String get failedTitle => 'Could not load';

  @override
  String get noTransactionsBody =>
      'What you record shows up here once you save it.';

  @override
  String noTransactionsIn(String wallet) {
    return 'Nothing is recorded in $wallet yet.';
  }

  @override
  String get activityNoMatchBody => 'Change the search or the filters.';

  @override
  String get activityAllWallets => 'Show every Wallet';

  @override
  String get activityClear => 'Clear filters';

  @override
  String get targetsEmptyBody =>
      'Name it, set the amount, then put a little aside at a time.';

  @override
  String get walletsNoneBody =>
      'Add where your money is: a bank, an e-wallet or cash.';

  @override
  String get billsEmptyBody => 'Add the regular ones so none is missed.';

  @override
  String get nameSalary => 'Salary';

  @override
  String get nameBusiness => 'Business';

  @override
  String get moneyRetry => 'Try again';

  @override
  String get recordFirstHint =>
      'Free Funds and Budgets change as soon as you save.';

  @override
  String get sampleData => 'Sample data';

  @override
  String get settings => 'Settings';

  @override
  String get walletsNone => 'No Wallets yet';

  @override
  String budgetTarget(String amount) {
    return 'target $amount';
  }

  @override
  String get moreCards => 'Member cards';

  @override
  String get settingsYou => 'You';

  @override
  String get settingsProfile => 'Profile';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'Follow device';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsData => 'Data';

  @override
  String get settingsExport => 'Export CSV';

  @override
  String get addExpense => 'Expense';

  @override
  String get addIncome => 'Income';

  @override
  String get addTransfer => 'Transfer';

  @override
  String get addQuickFill => 'Fill the form';

  @override
  String addBudgetLeft(String budget, String account, String amount) {
    return '$amount left of $budget in $account';
  }

  @override
  String addFreeAt(String account, String amount) {
    return 'Free Funds in $account $amount';
  }

  @override
  String addBalanceAt(String account, String amount) {
    return '$account balance $amount';
  }

  @override
  String addIntoFree(String account) {
    return 'Goes to Free Funds in $account';
  }

  @override
  String addInto(String account) {
    return 'Goes to $account';
  }

  @override
  String addOverBudget(String budget, String amount) {
    return '$budget will be over by $amount. You can still save.';
  }

  @override
  String addOverFree(String amount) {
    return 'Free Funds will be short by $amount. You can still save.';
  }

  @override
  String addShort(String account, String amount) {
    return '$account is short by $amount.';
  }

  @override
  String get addBadAmount => 'This amount cannot be calculated.';

  @override
  String get savedUndo => 'Undo';

  @override
  String get savedUndone => 'Undone';

  @override
  String get messageDone => 'Done';

  @override
  String get messageFailed => 'That did not work';

  @override
  String get savedUndoneNote => 'Balances are back as they were';

  @override
  String savedFrom(String amount, String place) {
    return '$amount · $place';
  }

  @override
  String savedInto(String amount, String place) {
    return '$amount into $place';
  }

  @override
  String get welcomeSampleNoteBody => 'It is deleted by itself after 24 hours.';

  @override
  String get goalPartPaidNote =>
      'If the money came from this goal, record the expense too.';

  @override
  String get savedUndoRefused =>
      'This cannot be undone. The money is already used or the entry has changed.';

  @override
  String get savedUndoFailed =>
      'Could not undo. Check your connection and try again.';

  @override
  String get budgetCoverOpen => 'Cover it';

  @override
  String budgetShort(String account, String amount) {
    return '$account is short $amount.';
  }

  @override
  String budgetShortFree(String account, String amount, String free) {
    return '$account is short $amount. Free Funds there: $free.';
  }

  @override
  String budgetCover(String amount) {
    return 'Cover $amount from Free Funds';
  }

  @override
  String get budgetCoverTransfer => 'Transfer to this Wallet first';

  @override
  String budgetCovered(String amount, String name) {
    return '$amount from Free Funds went to $name';
  }

  @override
  String addSaved(String title, String amount) {
    return '$title $amount saved';
  }

  @override
  String addSavedOverspent(String cell) {
    return '$cell is below zero';
  }

  @override
  String get journalErrorFunds =>
      'Not enough balance in this Wallet. Lower the amount and try again.';

  @override
  String get journalErrorArchived =>
      'This Wallet or Budget is archived. Pick another one.';

  @override
  String get journalErrorHasPockets =>
      'This Wallet has Pockets. Pick one of its Pockets.';

  @override
  String get journalErrorNotFound =>
      'This Wallet or Budget no longer exists. Pick another one.';

  @override
  String get journalErrorInvalid =>
      'Something in this entry is not valid. Check it, then try again.';

  @override
  String addPickBudget(String account) {
    return 'Budgets in $account';
  }

  @override
  String get categoryFoodDrinks => 'Food & drinks';

  @override
  String get categoryGroceries => 'Groceries';

  @override
  String get categoryTransport => 'Transport';

  @override
  String get categoryShopping => 'Shopping';

  @override
  String get categoryBillsUtilities => 'Bills & utilities';

  @override
  String get categoryHousing => 'Housing';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryEntertainment => 'Entertainment';

  @override
  String get categoryEducation => 'Education';

  @override
  String get categorySubscriptions => 'Subscriptions';

  @override
  String get categoryFamilyGifts => 'Family & gifts';

  @override
  String get categoryFeesAdmin => 'Fees & admin';

  @override
  String get categoryOtherExpense => 'Other expenses';

  @override
  String get categorySalary => 'Salary';

  @override
  String get categoryFreelance => 'Freelance';

  @override
  String get categoryBonus => 'Bonus';

  @override
  String get categoryGiftIncome => 'Gifts';

  @override
  String get categoryInterest => 'Interest';

  @override
  String get categoryRefund => 'Refunds';

  @override
  String get categoryOtherIncome => 'Other income';

  @override
  String get addBackspace => 'Delete digit';

  @override
  String get keyDivide => 'Divide';

  @override
  String get keyMultiply => 'Multiply';

  @override
  String get keySubtract => 'Subtract';

  @override
  String get keyAdd => 'Plus';

  @override
  String get activityToday => 'Today';

  @override
  String get activityYesterday => 'Yesterday';

  @override
  String activityDaysAgo(int days) {
    return '$days days ago';
  }

  @override
  String get activityAll => 'All';

  @override
  String activityBalance(String amount) {
    return 'Balance $amount';
  }

  @override
  String get activityAllocation => 'Allocated to Budgets';

  @override
  String get activityAdjustment => 'Balance adjustment';

  @override
  String get activityOpening => 'Opening balance';

  @override
  String get activityReversal => 'Reversal';

  @override
  String get activityVoided => 'Voided';

  @override
  String activityWas(String amount) {
    return 'Was $amount';
  }

  @override
  String get reportInflow => 'In';

  @override
  String get reportOutflow => 'Out';

  @override
  String get reportNet => 'Net';

  @override
  String get reportPrevMonth => 'Previous month';

  @override
  String get reportNextMonth => 'Next month';

  @override
  String get reportEmpty => 'No income or spending.';

  @override
  String get reportForeignExcluded =>
      'Foreign currency transactions have no exchange rate yet, so they are not counted in this report.';

  @override
  String reportForeignExcludedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count foreign currency transactions have no exchange rate yet, so they are not counted in this report.',
      one:
          '$count foreign currency transaction has no exchange rate yet, so it is not counted in this report.',
    );
    return '$_temp0';
  }

  @override
  String get reportRatioTitle => 'How the money is split';

  @override
  String get reportRatioPeriod => 'This income period';

  @override
  String get reportRatioNeeds => 'Needs';

  @override
  String get reportRatioWants => 'Wants';

  @override
  String get reportRatioSavings => 'Savings';

  @override
  String reportRatioSetAside(String amount) {
    return '$amount set aside';
  }

  @override
  String reportRatioShare(String share, int target) {
    return '$share · target $target%';
  }

  @override
  String get reportRatioUnassigned => 'Without a Budget kind';

  @override
  String get reportRatioEmpty =>
      'No spending or saving yet in this income period.';

  @override
  String get reportTrendTitle => 'Last six months';

  @override
  String get reportTrendEmpty => 'No income or spending in these six months.';

  @override
  String reportTrendBar(String month, String inflow, String outflow) {
    return '$month: in $inflow, out $outflow';
  }

  @override
  String get journalTitle => 'Transaction';

  @override
  String get journalTypeIncome => 'Income';

  @override
  String get journalTypeExpense => 'Expense';

  @override
  String get journalTypeBudgets => 'Budget transfer';

  @override
  String get journalTypeAccounts => 'Wallet transfer';

  @override
  String get journalTypeOther => 'Transaction';

  @override
  String get journalNoNote => 'No note';

  @override
  String get journalVoided => 'This transaction was voided.';

  @override
  String get journalAmended => 'This transaction was replaced by a correction.';

  @override
  String get journalEditNote => 'Edit note';

  @override
  String get journalEdit => 'Edit transaction';

  @override
  String get journalVoid => 'Void transaction';

  @override
  String get journalVoidTitle => 'Void this transaction?';

  @override
  String get journalVoidBody =>
      'Balances go back to how they were before it. The transaction stays in the history, marked as voided.';

  @override
  String get journalVoidConfirm => 'Yes, void it';

  @override
  String get journalVoidKeep => 'Keep it';

  @override
  String get journalErrorNotAllowed =>
      'These choices do not fit this transaction. Check its Wallet and Budget, then try again.';

  @override
  String get journalNote => 'Note';

  @override
  String get journalErrorReversed =>
      'This transaction is already voided or cannot be voided.';

  @override
  String get walletFormInstitution => 'Bank or e-wallet';

  @override
  String get pocketName => 'Pocket name';

  @override
  String get walletRename => 'Rename';

  @override
  String get walletRenameTitle => 'Wallet name';

  @override
  String get walletAdjust => 'Adjust balance';

  @override
  String get walletAdjustTitle => 'Real balance';

  @override
  String get walletArchive => 'Archive Wallet';

  @override
  String walletArchiveTitle(String name) {
    return 'Archive Wallet $name?';
  }

  @override
  String get walletArchiveBody =>
      'The Wallet and its Pockets are hidden. It must hold nothing first.';

  @override
  String get pocketErrorArchived =>
      'This Pocket is already archived. Go back to its Wallet.';

  @override
  String get pocketErrorNotFound =>
      'This Pocket no longer exists. Go back to its Wallet.';

  @override
  String get pocketErrorNotEmpty =>
      'This Pocket still holds money or Budgets. Move them first, then try again.';

  @override
  String get pocketArchive => 'Archive Pocket';

  @override
  String pocketArchiveTitle(String name) {
    return 'Archive Pocket $name?';
  }

  @override
  String get pocketArchiveBody =>
      'The Pocket is hidden. Its balance and Budgets must be zero first.';

  @override
  String get walletArchiveConfirm => 'Archive';

  @override
  String get walletErrorNotEmpty =>
      'This Wallet still holds money or Budgets. Move them first, then try again.';

  @override
  String get walletErrorLimit => 'The Wallet limit is reached.';

  @override
  String get errorVersion =>
      'This was just changed elsewhere. Open it again, then retry.';

  @override
  String get budgetRename => 'Rename';

  @override
  String get budgetRenameTitle => 'Budget name';

  @override
  String get budgetEditLimit => 'Edit limit';

  @override
  String get budgetEditLimitTitle => 'Budget limit (0 for none)';

  @override
  String get budgetEditTarget => 'Edit target';

  @override
  String get budgetEditTargetTitle => 'Savings target';

  @override
  String get budgetArchive => 'Archive Budget';

  @override
  String budgetArchiveTitle(String name) {
    return 'Archive Budget $name?';
  }

  @override
  String get budgetArchiveBody =>
      'The Budget is hidden. It must hold nothing first.';

  @override
  String get budgetArchiveConfirm => 'Archive';

  @override
  String get budgetErrorNotEmpty =>
      'This Budget still holds money. Move it first, then try again.';

  @override
  String get budgetKind => 'Change type';

  @override
  String get budgetKindTitle => 'Budget type';

  @override
  String get budgetKindDropTitle => 'Change this Budget\'s type?';

  @override
  String budgetKindDropBody(String amount, String date) {
    return 'The $amount target and its date, $date, are removed. The money in the Budget stays.';
  }

  @override
  String budgetKindDropBodyNoDate(String amount) {
    return 'The $amount target is removed. The money in the Budget stays.';
  }

  @override
  String get budgetKindDropConfirm => 'Change type';

  @override
  String get budgetPeriod => 'Change period';

  @override
  String get budgetPeriodTitle => 'Limit period';

  @override
  String get budgetPeriodHint =>
      'Pick No limit to remove this Budget\'s limit.';

  @override
  String get budgetPeriodNone => 'No limit';

  @override
  String get budgetKindNeeds => 'Needs';

  @override
  String get budgetKindWants => 'Wants';

  @override
  String get budgetKindSavings => 'Savings';

  @override
  String get budgetPeriodDaily => 'Daily';

  @override
  String get budgetPeriodWeekly => 'Weekly';

  @override
  String get budgetPeriodMonthly => 'Monthly';

  @override
  String get budgetTargetRemove => 'Remove target';

  @override
  String get budgetTargetRemoveTitle => 'Remove this target?';

  @override
  String get budgetEditDate => 'Change date';

  @override
  String get budgetErrorSystem => 'Free Funds cannot be changed.';

  @override
  String get seeAll => 'See all';

  @override
  String get transferFrom => 'From';

  @override
  String get transferTo => 'To';

  @override
  String get transferReview => 'Review';

  @override
  String get transferNotSpent => 'Not counted as spending';

  @override
  String transferAfter(String amount) {
    return '$amount after';
  }

  @override
  String get transferSame => 'From and to are the same.';

  @override
  String transferTitle(String from, String to) {
    return '$from to $to';
  }

  @override
  String get transferCurrency =>
      'Moving between currencies is not supported yet.';

  @override
  String get envelopeListTitle => 'Budgets';

  @override
  String get budgetsTotal => 'Total in Budgets';

  @override
  String get budgetRemaining => 'Left';

  @override
  String get budgetLimit => 'Period limit';

  @override
  String get budgetSaved => 'Saved';

  @override
  String get budgetGoal => 'Goal';

  @override
  String get budgetInWallets => 'Where it is';

  @override
  String get budgetHistory => 'This period';

  @override
  String get envelopeListEmpty => 'No Budgets yet.';

  @override
  String introPageOf(int current, int total) {
    return 'Slide $current of $total';
  }

  @override
  String get introCardsTitle => 'Every *account* in place.';

  @override
  String get introCardsBody => 'Banks, e-wallets and cash on one screen.';

  @override
  String get introChipBill => 'Electricity';

  @override
  String get introChipBillDue => 'due in 3 days';

  @override
  String get introBudgetsTitle => 'Know what you *can spend.*';

  @override
  String get introBudgetsBody => 'What no Budget takes is Free Funds.';

  @override
  String get introBudgetFood => 'Food';

  @override
  String get introBudgetTransport => 'Transport';

  @override
  String get introBudgetBills => 'Bills';

  @override
  String get introRecordTitle => 'Say it, *it is saved.*';

  @override
  String get introRecordBody => 'Speak or type, Simpul fills it in.';

  @override
  String get welcomeHaveAccount => 'Already have an account?';

  @override
  String welcomeGoToSlide(int n) {
    return 'Go to slide $n';
  }

  @override
  String get amountsHide => 'Hide amounts';

  @override
  String get amountsShow => 'Show amounts';

  @override
  String get billsUpdateAmount => 'Update the bill\'s amount';

  @override
  String billsUpdateFrom(Object from, Object to) {
    return 'From $from to $to, starting with the next due date.';
  }

  @override
  String get billsUpdateFailed =>
      'The payment is saved, but the bill\'s amount has not changed.';

  @override
  String overviewSafe(Object amount) {
    return 'Safe to spend $amount a day';
  }

  @override
  String get activityPeriod => 'Period';

  @override
  String get activityPeriodAll => 'All history';

  @override
  String get periodTwoWeeks => 'Last 14 days';

  @override
  String get periodThirtyDays => 'Last 30 days';

  @override
  String get periodQuarter => 'Last 3 months';

  @override
  String get periodCustom => 'Pick dates';

  @override
  String activityPerDay(Object amount) {
    return '$amount a day';
  }

  @override
  String get billsUnpaid => 'Unpaid this month';

  @override
  String get billsUnpaidYear => 'Left to pay this year';

  @override
  String get billsLastPaid => 'Last paid';

  @override
  String get billsPrevYear => 'Previous year';

  @override
  String get billsNextYear => 'Next year';

  @override
  String get billsAsCards => 'Show as cards';

  @override
  String get billsAsList => 'Show as a list';

  @override
  String get billsToPay => 'To pay';

  @override
  String get billsComing => 'Coming due';

  @override
  String billsEveryWeek(Object day) {
    return 'Every $day';
  }

  @override
  String billsEveryTwoWeeks(Object day) {
    return 'Every two weeks, $day';
  }

  @override
  String billsEveryMonth(Object day) {
    return 'Monthly on day $day';
  }

  @override
  String billsEveryQuarter(Object day) {
    return 'Every 3 months on day $day';
  }

  @override
  String billsEveryYear(Object date) {
    return 'Every $date';
  }

  @override
  String get billsPaid => 'Paid';

  @override
  String get billsTotal => 'Total';

  @override
  String get billsLater => 'Later';

  @override
  String get billsIncome => 'Recurring income';

  @override
  String get billsEmpty => 'No bills yet';

  @override
  String get billsAdd => 'Add bill';

  @override
  String billsOverdueDays(int days) {
    return '$days days overdue';
  }

  @override
  String get billsToday => 'Today';

  @override
  String get billsTomorrow => 'Tomorrow';

  @override
  String get billsCardDetail => 'Details';

  @override
  String get billsCardClose => 'Close bill';

  @override
  String billsFrom(String wallet) {
    return 'From $wallet';
  }

  @override
  String billsFromBudget(String wallet, String budget) {
    return 'From $wallet, Budget $budget';
  }

  @override
  String get billsMarkPaid => 'Mark as paid';

  @override
  String get billsMarkReceived => 'Mark as received';

  @override
  String get billsAmount => 'Amount';

  @override
  String get billsDate => 'Date';

  @override
  String billsNextDue(String date) {
    return 'Next due $date.';
  }

  @override
  String get billsSavePayment => 'Save payment';

  @override
  String get billsSaveReceipt => 'Save receipt';

  @override
  String get billsFormTitle => 'New bill';

  @override
  String get billsEditTitle => 'Edit bill';

  @override
  String get billsEdit => 'Edit';

  @override
  String get billsDue => 'Due';

  @override
  String get billsKindExpense => 'Expense';

  @override
  String get billsKindIncome => 'Income';

  @override
  String get billsName => 'Name';

  @override
  String get billsWallet => 'Wallet';

  @override
  String get billsBudget => 'Budget';

  @override
  String get billsNoChoice => 'None';

  @override
  String get billsCycle => 'Cycle';

  @override
  String get billsCycleWeekly => 'Weekly';

  @override
  String get billsCycleBiweekly => 'Every 2 weeks';

  @override
  String get billsCycleMonthly => 'Monthly';

  @override
  String get billsCycleQuarterly => 'Quarterly';

  @override
  String get billsCycleYearly => 'Yearly';

  @override
  String get billsStart => 'Starts';

  @override
  String get billsSaveBill => 'Save bill';

  @override
  String get billsAmountInvalid => 'Enter an amount above zero.';

  @override
  String get billsNameRequired => 'Enter a name for the bill.';

  @override
  String get wealthNet => 'Net worth';

  @override
  String get wealthRowWallets => 'Wallets';

  @override
  String get wealthRowInvestments => 'Investments';

  @override
  String get wealthRowDebts => 'Debts';

  @override
  String wealthRowRate(String date) {
    return 'Rate $date';
  }

  @override
  String get wealthInvestmentsEmpty => 'No investments yet.';

  @override
  String get wealthAddAsset => 'Add asset';

  @override
  String get wealthAssetsTitle => 'Investments';

  @override
  String get wealthValueNow => 'Current value';

  @override
  String get wealthUnrealised => 'Unrealised gain';

  @override
  String get wealthClassStock => 'Stocks';

  @override
  String get wealthClassFund => 'Mutual funds';

  @override
  String get wealthClassGold => 'Gold';

  @override
  String get wealthClassCrypto => 'Crypto';

  @override
  String get wealthClassDeposit => 'Deposit';

  @override
  String get wealthUnitShare => 'shares';

  @override
  String get wealthFieldShares => 'Number of shares';

  @override
  String get wealthUnitLot => 'lot';

  @override
  String get wealthUnitUnit => 'units';

  @override
  String get wealthUnitGram => 'g';

  @override
  String get wealthUnitCoin => 'coins';

  @override
  String wealthQuantity(String amount, String unit) {
    return '$amount $unit';
  }

  @override
  String wealthAssetSub(String quantity, String date) {
    return '$quantity, price $date';
  }

  @override
  String wealthMatures(String date) {
    return 'Matures $date';
  }

  @override
  String wealthRatePerYear(String rate) {
    return '$rate a year';
  }

  @override
  String get wealthFootnote =>
      'Prices are filled in by you. Only the USD/IDR rate is automatic.';

  @override
  String get wealthNewTitle => 'New asset';

  @override
  String get wealthEstimate => 'Estimated value';

  @override
  String get wealthCost => 'Cost';

  @override
  String get wealthFieldName => 'Name';

  @override
  String get wealthFieldSymbol => 'Symbol';

  @override
  String get wealthFieldLots => 'Lots';

  @override
  String get wealthFieldUnits => 'Units';

  @override
  String get wealthFieldGrams => 'Grams';

  @override
  String get wealthFieldCoins => 'Coins';

  @override
  String get wealthFieldBuyPrice => 'Buy price (optional)';

  @override
  String get wealthFieldNowPrice => 'Current price';

  @override
  String get wealthFieldPrincipal => 'Principal';

  @override
  String get wealthLotHint => '1 lot = 100 shares.';

  @override
  String get wealthSave => 'Save asset';

  @override
  String get wealthErrorRequired => 'Fill this in.';

  @override
  String get wealthErrorAmount => 'Enter a valid amount above 0.';

  @override
  String wealthErrorTooLong(int max) {
    return 'Too long. Use at most $max characters.';
  }

  @override
  String get wealthClassDebt => 'Debts';

  @override
  String get wealthFieldOriginal => 'Original amount';

  @override
  String get wealthFieldOwed => 'Amount owed';

  @override
  String get wealthFieldCurrency => 'Currency';

  @override
  String get wealthFieldMaturity => 'Matures on';

  @override
  String get wealthPickDate => 'Pick a date';

  @override
  String get wealthFieldInterest => 'Interest a year (%)';

  @override
  String get wealthFieldNote => 'Note';

  @override
  String get wealthEditTitle => 'Edit asset';

  @override
  String wealthLockedHint(String kind, String currency) {
    return '$kind, $currency. The type and currency cannot change after saving.';
  }

  @override
  String get wealthArchive => 'Archive asset';

  @override
  String wealthArchiveTitle(String name) {
    return 'Archive $name?';
  }

  @override
  String get wealthArchiveBody =>
      'It stops counting toward your net worth. The app cannot bring it back yet.';

  @override
  String get wealthErrorInvalid =>
      'Something in this asset is not valid. Check the fields, then try again.';

  @override
  String get wealthErrorLimit =>
      'You have reached the limit of assets. Archive one you no longer hold, then try again.';

  @override
  String get wealthErrorConflict =>
      'This asset was changed somewhere else. The latest version is loaded and your entries are still here. Save again to overwrite it, or go back to drop them.';

  @override
  String get wealthErrorGone =>
      'This asset was archived or removed. Go back to the list.';

  @override
  String wealthRateStale(String date) {
    return 'The rate is from $date, more than 4 days old. Converted figures may be off.';
  }

  @override
  String get wealthFxUnavailable =>
      'No USD/IDR rate is stored yet, so these figures cannot be converted. Try again later, or show your base currency.';

  @override
  String get wealthSummaryFailed =>
      'Net worth could not be loaded. Check your connection, then try again.';

  @override
  String get wealthAssetsFailed =>
      'Your investments could not be loaded. Check your connection, then try again.';

  @override
  String totalShownIn(String currency) {
    return 'Total shown in $currency';
  }

  @override
  String wealthShowCurrency(String currency) {
    return 'Show in $currency';
  }

  @override
  String get wealthLoading => 'Loading wealth';

  @override
  String get cardsAdd => 'Add card';

  @override
  String get cardsFooter => 'Opens without internet. Favourites on top.';

  @override
  String get cardsEmptyTitle => 'No member cards yet';

  @override
  String get cardsEmptyBody =>
      'Save the number once, then show its code at the till.';

  @override
  String cardsEndsIn(String last4) {
    return 'Ending $last4';
  }

  @override
  String get cardsFavorite => 'Favourite';

  @override
  String get cardsSampleShop => 'Corner shop';

  @override
  String get cardsSampleGym => 'Gym';

  @override
  String get cardsSampleCafe => 'Coffee place';

  @override
  String get cardsBought => 'Bought here';

  @override
  String cardsBoughtCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return '$_temp0';
  }

  @override
  String get cardsBoughtMore => '50+ transactions';

  @override
  String cardsBoughtAt(String name) {
    return 'Bought at $name';
  }

  @override
  String get cardsFull => 'Full screen';

  @override
  String get cardsClose => 'Close card';

  @override
  String get cardsTurnToCode => 'Tap the card to see its code.';

  @override
  String get cardsShowCode => 'Show the code';

  @override
  String get cardsShowFront => 'Show the front';

  @override
  String get cardsDetailHint =>
      'Turn the screen brightness up so the code scans easily.';

  @override
  String get cardsMenu => 'Card menu';

  @override
  String get cardsFavoriteAdd => 'Make favourite';

  @override
  String get cardsFavoriteRemove => 'Remove from favourites';

  @override
  String get cardsCopyNumber => 'Copy number';

  @override
  String get cardsCopied => 'Number copied';

  @override
  String get cardsDelete => 'Delete card';

  @override
  String cardsDeleteTitle(String name) {
    return 'Delete card $name?';
  }

  @override
  String get cardsDeleteBody => 'Its number goes too and cannot be restored.';

  @override
  String get cardsNewTitle => 'New card';

  @override
  String get cardsPreviewName => 'Card name';

  @override
  String cardsColor(int n) {
    return 'Colour $n';
  }

  @override
  String get cardsName => 'Name';

  @override
  String get cardsNumber => 'Number';

  @override
  String get cardsNote => 'Note';

  @override
  String get cardsNoteHint => 'Optional';

  @override
  String get cardsFormat => 'Code format';

  @override
  String get cardsFormatCode128 => 'Code128';

  @override
  String get cardsFormatEan13 => 'EAN13';

  @override
  String get cardsFormatCode39 => 'Code39';

  @override
  String get cardsSave => 'Save card';

  @override
  String get cardsErrRequired => 'Required.';

  @override
  String get cardsErrNameLong => 'At most 60 characters.';

  @override
  String get cardsErrNumberLong => 'At most 64 characters.';

  @override
  String get cardsErrCharset => 'A character this format cannot draw.';

  @override
  String get cardsErrEanLength => 'Enter 13 digits.';

  @override
  String get cardsErrCheckDigit =>
      'The last digit does not match. Check the number.';

  @override
  String get cardsErrLimit =>
      'You have reached the card limit. Delete a card you no longer use, then save again.';

  @override
  String get cardsErrNumberInvalid =>
      'This number does not fit the code format. Check it.';

  @override
  String get cardsErrNoteLong => 'At most 140 characters.';

  @override
  String get cardsErrOffline =>
      'No connection. Connect to the internet, then try again.';

  @override
  String get cardsErrGone =>
      'This card was deleted on another device. The list is up to date now.';

  @override
  String get cardsLoading => 'Loading cards...';

  @override
  String get cardsLoadFailed =>
      'Cards could not be loaded. Check your connection, then try again.';

  @override
  String get cardsRetry => 'Try again';

  @override
  String get cardsOffline =>
      'Showing the copy saved on this device. Changing cards needs internet.';

  @override
  String get cardsEditTitle => 'Edit card';

  @override
  String get cardsEdit => 'Edit card';

  @override
  String get cardsMoveUp => 'Move up';

  @override
  String get cardsMoveDown => 'Move down';

  @override
  String get cardsFormatQr => 'QR';

  @override
  String get cardsCodeUnavailable =>
      'This code cannot be drawn on this device yet. Use the number below.';

  @override
  String get cardsBrightnessRaised =>
      'Screen brightness is raised while the code shows.';

  @override
  String tourStepOf(int n, int total) {
    return 'Step $n of $total';
  }

  @override
  String get tourSkip => 'Skip tour';

  @override
  String get tourNext => 'Next';

  @override
  String get tourFinish => 'Done';

  @override
  String tourNextTo(String place) {
    return 'Next: $place';
  }

  @override
  String get tourPlaceBudgets => 'Budgets';

  @override
  String get tourPlaceBills => 'Bills';

  @override
  String get tourRecordTitle => 'Record spending';

  @override
  String get tourRecordBody =>
      'Bought something new? Tap +. Nothing yet, carry on.';

  @override
  String get tourRecordButton => 'Record';

  @override
  String get tourHint =>
      'Type the amount, then Save. Wallet and Budget are already filled in.';

  @override
  String get tourRecordedTitle => 'Recorded';

  @override
  String get tourRecordedBody =>
      'Your spending is saved and already counts against its Budget.';

  @override
  String get tourBudgetsTitle => 'Every Budget has a deadline';

  @override
  String get tourBudgetsBody =>
      'Spending limits run to payday, bills to their due date, savings to their target date.';

  @override
  String get tourBillsTitle => 'Paid? Tap the bill';

  @override
  String get tourBillsBody =>
      'Simpul records the expense and moves the due date to next month.';

  @override
  String get tourDoneTitle => 'Tour done.';

  @override
  String get tourDoneBody => 'This is what you have set up.';

  @override
  String tourSummaryWallets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wallets',
      one: '1 Wallet',
    );
    return '$_temp0';
  }

  @override
  String tourSummaryBudgets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Budgets',
      one: '1 Budget',
    );
    return '$_temp0';
  }

  @override
  String tourSummaryBills(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills',
      one: '1 bill',
    );
    return '$_temp0';
  }

  @override
  String tourSummaryBillsNext(String date) {
    return 'next $date';
  }

  @override
  String get tourSummaryBudgetsNote => 'each with a deadline';

  @override
  String get tourSummaryNone => 'none yet';

  @override
  String get tourWhenReady => 'When you are ready';

  @override
  String get tourMoreWallet => 'Another Wallet';

  @override
  String get tourMoreWalletNote => 'add more';

  @override
  String get tourMoreAssets => 'Assets';

  @override
  String get tourMoreAssetsNote => 'gold, stocks';

  @override
  String get tourOpenHome => 'Open Home';

  @override
  String get tourReplayHint => 'You can replay it from Settings.';

  @override
  String get settingsTour => 'Replay the tour';

  @override
  String get billsMonthly => 'Per month';

  @override
  String get billsMonthlyExcludes =>
      'Items in another currency are not counted.';

  @override
  String get billsPaused => 'Paused';

  @override
  String get billsPausedHint => 'Not due until resumed.';

  @override
  String get loading => 'Loading';

  @override
  String get loadingSlow =>
      'This is taking longer than usual. Check your connection, then try again.';

  @override
  String get billsLoadFailed =>
      'Bills could not be loaded. Check your connection, then try again.';

  @override
  String get billsErrorPaused =>
      'This bill is paused. Resume it first, then mark it paid.';

  @override
  String get billsErrorGone =>
      'This bill changed or was deleted. The list was reloaded.';

  @override
  String billsErrorLimit(int max) {
    return 'You have reached the limit of $max bills; paused ones count too. Delete the ones you no longer use, then try again.';
  }

  @override
  String get billsErrorChanged => 'This bill changed. Reload and try again.';

  @override
  String get billsErrorBudget =>
      'This Wallet is for tracking only, so its bills cannot use a Budget.';

  @override
  String get billsErrorAccount =>
      'This Wallet is archived or has Pockets. Pick another one.';

  @override
  String get billsErrorInvalid =>
      'Something in this bill is not valid. Check the name, the amount and the start date.';

  @override
  String get billsNeedAccount => 'Add a Wallet first, then create a bill.';

  @override
  String get billsPause => 'Pause';

  @override
  String get billsResume => 'Resume';

  @override
  String get billsDelete => 'Delete';

  @override
  String billsDeleteTitle(String name) {
    return 'Delete bill $name?';
  }

  @override
  String get billsDeleteBody =>
      'What it already recorded stays in Activity. This bill will not come back.';

  @override
  String get allocateTitle => 'Allocate income';

  @override
  String get allocateRepeat => 'Repeat last';

  @override
  String get allocateFill => 'Fill shortfalls';

  @override
  String allocateNeed(String amount) {
    return 'Needs $amount';
  }

  @override
  String allocateTarget(String amount) {
    return 'Target $amount';
  }

  @override
  String get allocateLeft => 'Left in Free Funds';

  @override
  String get allocateSave => 'Save allocation';

  @override
  String allocateSaved(String amount, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Budgets',
      one: '1 Budget',
    );
    return '$amount allocated to $_temp0';
  }

  @override
  String allocateErrorOver(String amount) {
    return '$amount more than Free Funds. Lower one of the amounts.';
  }

  @override
  String get allocateErrorTooMany =>
      'An allocation has at most 30 Budgets. Clear some.';

  @override
  String get allocateErrorFunds =>
      'Free Funds is not enough anymore. Check the amounts, then try again.';

  @override
  String get allocateLastNone => 'No earlier allocation on this Wallet.';

  @override
  String get allocateFillNone => 'No Budget lacks anything on this Wallet.';

  @override
  String get allocateNoFreeFunds =>
      'Free Funds is empty on this Wallet. Record an income first.';

  @override
  String get allocateNoAccounts => 'No Wallet with Budgets yet.';

  @override
  String get allocateAction => 'Allocate';

  @override
  String get allocateLoadFailed =>
      'Could not load that. Check your connection, then try again.';

  @override
  String get allocateErrorInvalid =>
      'One amount is not valid. Type digits only, up to Rp 999,999,999,999.';

  @override
  String get transferFxSend => 'You send';

  @override
  String get transferFxReceive => 'You receive';

  @override
  String transferFxRate(String rate) {
    return 'Your rate: 1 USD = $rate';
  }

  @override
  String fxReference(String date, String rate) {
    return 'Reference rate $date: 1 USD = $rate';
  }

  @override
  String get transferFxNoRate =>
      'No reference rate is stored yet. Type the amount you receive.';

  @override
  String get transferFxNeedsIn => 'Type the amount you receive.';

  @override
  String get transferFxDeviation =>
      'This rate is more than 5% away from the reference rate. Check both amounts.';

  @override
  String fxStale(String date) {
    return 'The reference rate is from $date, more than 4 days old.';
  }

  @override
  String get transferFxUseReference => 'Use the reference rate';

  @override
  String transferFxSaved(String out, String into) {
    return '$out to $into';
  }

  @override
  String get fxTotalPartial =>
      'This total counts only Wallets in your main currency. No rate is stored to convert the others.';

  @override
  String fxFlowExcluded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foreign-currency transactions are not counted.',
      one: '1 foreign-currency transaction is not counted.',
    );
    return '$_temp0';
  }

  @override
  String get fxFlowApproximated =>
      'Some amounts use the nearest available exchange rate.';

  @override
  String transferFxDetail(String out, String into) {
    return '$out to $into';
  }

  @override
  String get budgetsNewTarget => 'New target';

  @override
  String get targetFormTitle => 'New target';

  @override
  String get targetAmount => 'Target amount';

  @override
  String get targetDate => 'Target date';

  @override
  String get targetDatePick => 'Pick a date';

  @override
  String get targetWallet => 'Keep it in';

  @override
  String get targetFirst => 'Amount';

  @override
  String get targetSave => 'Save target';

  @override
  String targetSaved(String name) {
    return '$name created';
  }

  @override
  String get targetNoAccount => 'A target needs a Wallet with Budgets.';

  @override
  String get targetErrorName => 'Give it a name of 1 to 40 characters.';

  @override
  String targetErrorTarget(String max) {
    return 'Enter a target of at most $max.';
  }

  @override
  String get targetErrorDate => 'Pick a date after today.';

  @override
  String get targetErrorAmount => 'Enter how much to set aside.';

  @override
  String budgetProgress(int percent) {
    return '$percent% saved';
  }

  @override
  String get budgetNeeded => 'Set aside each period';

  @override
  String get budgetReached => 'Target reached';

  @override
  String get tourPlaceTargets => 'Targets';

  @override
  String get tourTargetsTitle => 'Savings targets';

  @override
  String get tourTargetsBody =>
      'A target shows how far you are and how much to set aside each income period to reach it on time.';

  @override
  String get budgetsNew => 'New Budget';

  @override
  String get budgetFormSave => 'Save Budget';

  @override
  String get budgetFormErrorName => 'Enter a name, 40 characters at most.';

  @override
  String get budgetFormErrorLimit => 'Enter a limit above zero.';

  @override
  String get budgetFormErrorFull =>
      'You have reached the Budget limit. Archive one first.';

  @override
  String budgetCreated(String name) {
    return 'Budget $name created';
  }

  @override
  String get walletAssetsTotal => 'Total assets';

  @override
  String get walletDesign => 'Change card design';

  @override
  String get cardEditTitle => 'Card design';

  @override
  String get cardEditDebit => 'Debit';

  @override
  String get cardEditCredit => 'Credit';

  @override
  String get cardEditPlain => 'Plain';

  @override
  String cardEditColor(Object hex) {
    return 'Colour $hex';
  }

  @override
  String get walletSeeAssets => 'Asset details';

  @override
  String get navBills => 'Bills';

  @override
  String get addMenuQuick => 'Quick add';

  @override
  String get addMenuManual => 'Manual add';

  @override
  String get addMenuClose => 'Close menu';

  @override
  String get addMenuVoice => 'Add by voice';

  @override
  String get quickHint => 'Type here or tap the mic';

  @override
  String quickFull(String wallet, String budget) {
    return 'Coffee 25k x 4 with $wallet$budget yesterday';
  }

  @override
  String quickFullBudget(String name) {
    return ' budget $name';
  }

  @override
  String get quickParts =>
      'Note, price, times or divided by, Wallet, Budget, day. In any order.';

  @override
  String get quickTry => 'Try this example';

  @override
  String get quickKeypad => 'Back to the keypad';

  @override
  String get voicePrivacy =>
      'Your phone or browser handles the audio, not Simpul.';

  @override
  String get voiceStart => 'Start speaking';

  @override
  String get voiceListening => 'Listening';

  @override
  String get voiceFailed => 'That was not understood. Try again or type it.';

  @override
  String get addKind => 'Entry type';

  @override
  String get addNoteHint => 'Note (optional)';

  @override
  String get addCategoryAll => 'All';

  @override
  String get pickClose => 'Close choices';

  @override
  String get calendarPrevYear => 'Previous year';

  @override
  String get calendarNextYear => 'Next year';

  @override
  String get billsPrevMonth => 'Previous month';

  @override
  String get billsNextMonth => 'Next month';

  @override
  String billsDayCount(String date, int count) {
    return '$date, $count bills';
  }

  @override
  String billsPaidName(String name) {
    return '$name (paid)';
  }

  @override
  String billsPaidOn(String date) {
    return 'Paid $date';
  }

  @override
  String billsDayNone(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'No bills on these days.',
      one: 'No bills on this day.',
    );
    return '$_temp0';
  }

  @override
  String billsDaySpan(int from, int to, String month) {
    return '$month $from - $to';
  }

  @override
  String get billsDayClear => 'Show all';

  @override
  String get billsDayHint => 'Tap another day to pick a span';

  @override
  String get homeMenuOpen => 'Open the menu';

  @override
  String get spacesTitle => 'Switch Space';

  @override
  String get spaceMain => 'Main';

  @override
  String get spaceNew => 'New Space';

  @override
  String get spaceName => 'Space name';

  @override
  String get spaceNameHint => 'Business, Family, Holiday';

  @override
  String get spaceCreate => 'Create Space';

  @override
  String get spaceLoadFailed =>
      'Your Spaces did not load. Check your connection and try again.';

  @override
  String get spaceSwitchFailed =>
      'Could not switch Space. Check your connection and try again.';

  @override
  String get spaceLimit => 'You have reached the limit of 5 Spaces.';

  @override
  String get spaceSample => 'Try with sample data';

  @override
  String get spaceSampleHint => 'A separate Space. Your money stays as it is.';

  @override
  String get spaceSampleFailed =>
      'The sample data could not be made. Check your connection and try again.';

  @override
  String get spaceSampleRemoveTitle => 'Remove the sample data?';

  @override
  String get spaceSampleRemoveBody =>
      'The sample Space and everything in it is deleted. Your other Spaces stay.';

  @override
  String get spaceSampleRemoveConfirm => 'Remove';

  @override
  String get spaceNameRequired => 'Enter a name for the Space.';

  @override
  String get spaceSetup => 'Not set up yet';

  @override
  String get activityFilter => 'Filter';

  @override
  String get activityKindAll => 'All types';

  @override
  String get activityKindExpense => 'Expenses';

  @override
  String get activityKindIncome => 'Income';

  @override
  String get activityKindTransfer => 'Transfers';

  @override
  String get activityWalletAll => 'All Wallets';

  @override
  String get activityNoMatch => 'Nothing matches';

  @override
  String get activityWalletPick => 'Pick a wallet';

  @override
  String get activitySearchOpen => 'Search transactions';

  @override
  String get activitySearchHint => 'Note, Wallet, Budget, category';

  @override
  String activityEarnedIn(String month) {
    return 'Income in $month';
  }

  @override
  String activityMovedIn(String month) {
    return 'Transfers in $month, by destination';
  }

  @override
  String get activityNoIncome => 'No income in this period.';

  @override
  String get activityNoTransfers => 'No transfers in this period.';

  @override
  String get activityChart => 'This month as a chart';

  @override
  String activitySpentIn(Object month) {
    return 'Spent in $month';
  }

  @override
  String get activityIncomeTotal => 'Income';

  @override
  String get activitySpentToday => 'Today';

  @override
  String get activityOther => 'Other';

  @override
  String get activityNoCategory => 'No category';

  @override
  String get activityNoSpending => 'Nothing spent in this period.';

  @override
  String get activityChartFailed => 'The chart did not load.';

  @override
  String activitySlice(Object amount, Object name, Object percent) {
    return '$name, $amount, $percent';
  }

  @override
  String categorySheetNote(String month, String place) {
    return '$month, $place';
  }

  @override
  String categoryHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return '$_temp0 in archived Wallets not shown here.';
  }

  @override
  String get categoryNoRows => 'No transactions here yet';

  @override
  String get targetsTitle => 'Goals';

  @override
  String targetToGo(Object amount) {
    return '$amount to go';
  }

  @override
  String targetOf(Object amount) {
    return 'of $amount';
  }

  @override
  String targetDueOn(Object date) {
    return 'by $date';
  }

  @override
  String get targetReached => 'Reached';

  @override
  String get targetSlide => 'Slide to save';

  @override
  String targetSaveAmount(Object amount) {
    return 'Save $amount';
  }

  @override
  String targetSlideLabel(Object name) {
    return 'Save into $name';
  }

  @override
  String targetFrom(Object account) {
    return 'from $account Free Funds';
  }

  @override
  String targetAdded(Object amount, Object name) {
    return '$amount saved into $name';
  }

  @override
  String get targetNoFunds => 'Free Funds are empty. Record income first.';

  @override
  String get targetOpen => 'Details';

  @override
  String get budgetsLimits => 'Spending Budgets';

  @override
  String get navGoals => 'Goals';

  @override
  String get targetsEmpty => 'No goals yet';

  @override
  String get addMenuCard => 'New member card';

  @override
  String get addMenuWallet => 'New Wallet';

  @override
  String get addMenuGoal => 'New goal';

  @override
  String get streakShareTitle => 'Share streak';

  @override
  String get streakShareSquare => 'Square, for a post';

  @override
  String get streakShareNote => 'No amounts or Wallet names are on it.';

  @override
  String streakShareLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days in a row recorded',
      one: 'day recorded',
    );
    return '$_temp0';
  }

  @override
  String streakSince(String date) {
    return 'Since $date';
  }

  @override
  String streakReachedOn(int days, String date) {
    return '$days days, reached $date';
  }

  @override
  String get streakTitle => 'Streak';

  @override
  String streakUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days in a row',
      one: 'day in a row',
    );
    return '$_temp0';
  }

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in a row',
      one: '1 day in a row',
    );
    return '$_temp0';
  }

  @override
  String get streakStart => 'Record one transaction to start.';

  @override
  String get streakRecord => 'Record today';

  @override
  String get streakFailed => 'Your streak could not be loaded.';

  @override
  String streakBest(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Best: $days days',
      one: 'Best: 1 day',
    );
    return '$_temp0';
  }

  @override
  String get streakWeek => 'This week';

  @override
  String streakOfMonth(int done, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$done of $days days',
      one: '$done of 1 day',
    );
    return '$_temp0';
  }

  @override
  String get streakLogged => 'Recorded';

  @override
  String get streakToday => 'Today';

  @override
  String get streakMilestones => 'Milestones';

  @override
  String streakTo(int days, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days to $goal',
      one: '1 day to $goal',
    );
    return '$_temp0';
  }

  @override
  String get streakDayWord => 'days';

  @override
  String get streakMore => 'Open fully';

  @override
  String get streakLess => 'Make smaller';

  @override
  String get streakLit => 'Your flame is lit!';

  @override
  String get streakLevelUp => 'Your flame has grown!';

  @override
  String get streakStir => 'Stir the flame';

  @override
  String get settingsSound => 'Sounds';

  @override
  String streakDayDone(Object day) {
    return '$day, recorded';
  }

  @override
  String streakDayNone(Object day) {
    return '$day, nothing recorded';
  }

  @override
  String get overviewTitle => 'Overview';

  @override
  String get overviewLeft => 'Left in Budgets';

  @override
  String overviewDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
      zero: 'last day',
    );
    return '$_temp0';
  }

  @override
  String overviewSpent(Object amount) {
    return '$amount spent this period';
  }

  @override
  String get overviewTrend => 'Spending';

  @override
  String overviewChange(String change, String month) {
    return '$change vs $month';
  }

  @override
  String get overviewCategory => 'Top category';

  @override
  String get overviewFlow => 'Money flow';

  @override
  String overviewSaved(Object percent) {
    return '$percent of income left';
  }

  @override
  String get overviewNet => 'net this month';

  @override
  String get overviewBillsLeft => 'still to pay this month';

  @override
  String get overviewAssets => 'Assets';

  @override
  String get overviewDebts => 'Debts';

  @override
  String get overviewFailed => 'Some figures could not be loaded.';

  @override
  String get overviewStreakDone => 'today is recorded';

  @override
  String get overviewStreakOpen => 'nothing recorded today';

  @override
  String streakCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get homeOverview => 'Open the overview';

  @override
  String get homeRateHint => 'Tap to see the rate';

  @override
  String get setupIncomeHint => 'Budgets run from payday to payday.';

  @override
  String get walletsFind => 'Find another one';

  @override
  String get overviewSpendingNone => 'No spending this month yet.';

  @override
  String get walletFormPick => 'Choose';

  @override
  String get currencyIdr => 'Rupiah (Rp)';

  @override
  String get currencyUsd => 'US dollar (\$)';

  @override
  String get goalsView => 'Goals view';

  @override
  String get goalsViewStack => 'Stack';

  @override
  String get goalsViewWheel => 'Wheel';

  @override
  String get goalsViewTicket => 'Tickets';

  @override
  String get goalsPrevious => 'Previous goal';

  @override
  String get goalsNext => 'Next goal';

  @override
  String goalsPosition(int at, int count) {
    return '$at of $count';
  }

  @override
  String goalParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parts',
      one: '1 part',
    );
    return '$_temp0';
  }

  @override
  String get goalPartsTitle => 'Parts';

  @override
  String get goalPartsEmpty =>
      'Split this goal into what it pays for, such as tickets, lodging and food.';

  @override
  String get goalPartsOpen => 'Not split yet';

  @override
  String get goalPartsAdd => 'Split this goal';

  @override
  String get goalPartsEdit => 'Edit parts';

  @override
  String get goalPartsSave => 'Save parts';

  @override
  String goalPartsLeft(String left, String total) {
    return '$left of $total is not split yet. Savings fill the top part first.';
  }

  @override
  String goalPartsRaise(String total) {
    return 'The target goes up to $total.';
  }

  @override
  String get goalPartsIncomplete => 'Every part needs a name and an amount.';

  @override
  String get goalPartsOver => 'The parts add up to more than the target.';

  @override
  String goalPartSaved(String saved, String amount) {
    return '$saved of $amount';
  }

  @override
  String get goalPartName => 'What for';

  @override
  String get goalPartAdd => 'Add a part';

  @override
  String get goalPartRemove => 'Remove part';

  @override
  String get goalPartPaid => 'Already paid';

  @override
  String goalPartPaidAmount(String amount) {
    return '$amount paid';
  }

  @override
  String goalPartReady(String amount) {
    return '$amount saved';
  }

  @override
  String goalPartMark(String name) {
    return 'Mark $name as paid';
  }

  @override
  String goalPartUnmark(String name) {
    return 'Mark $name as not paid';
  }

  @override
  String goalPartPaidSaved(String name) {
    return '$name is paid';
  }

  @override
  String get goalPartRecord => 'Record';

  @override
  String get goalShare => 'Share';

  @override
  String get goalShareTitle => 'Share goal';

  @override
  String get goalShareAmounts => 'Show amounts';

  @override
  String get goalShareSend => 'Share picture';

  @override
  String get targetNewHint => 'Type it, say it, or fill it in.';

  @override
  String get targetQuickHint => 'Bali trip: flights 200, hotel 300, June';

  @override
  String get goalsPick => 'Pick a goal or make a new one.';

  @override
  String get goalEdit => 'Edit';

  @override
  String get targetSetAside => 'Set aside now (optional)';

  @override
  String get targetDateSave => 'Use this date';

  @override
  String get walletGroupAdd => 'Add';

  @override
  String get walletGroupOpen => 'Details';

  @override
  String walletGroupMore(int count) {
    return '+$count more';
  }

  @override
  String get transferSwap => 'Swap';

  @override
  String get transferSwipe => 'Swipe to transfer';

  @override
  String get transferBalance => 'Balance';

  @override
  String get transferTotal => 'Total moved';

  @override
  String get registerKept => 'Your data stays until you delete it.';

  @override
  String get registerDevices =>
      'Opens on your other devices with the same account.';

  @override
  String get registerNoBank => 'Not connected to any bank account.';

  @override
  String get welcomeLanguage => 'Language';

  @override
  String get keepTitle =>
      'Choose how to keep it. What you filled in comes along either way.';

  @override
  String get keepAccount => 'Create an account';

  @override
  String get keepAnonymous => 'Go on without an account';

  @override
  String get keepAnonymousHint =>
      'Your data stays on the Simpul server for 30 days. If you sign in or create an account later, it comes along.';

  @override
  String get cardSkinChange => 'Change card skin';

  @override
  String keepDemoLimit(int accounts, int budgets) {
    return 'Without an account you can keep up to $accounts wallets and pockets and $budgets budgets. Create an account or remove some first.';
  }

  @override
  String get voiceStop => 'Done speaking';

  @override
  String get walletAddWhat => 'What to add?';

  @override
  String get walletAddAsset => 'Investment or debt';

  @override
  String get cardsCategory => 'Category';

  @override
  String get cardsCategoryShopping => 'Shopping';

  @override
  String get cardsCategoryFood => 'Food & drinks';

  @override
  String get cardsCategorySport => 'Sport & health';

  @override
  String get cardsCategoryFun => 'Entertainment';

  @override
  String get cardsCategoryTravel => 'Travel';

  @override
  String get cardsCategoryOther => 'Other';

  @override
  String get memberGrouping => 'Card layout';

  @override
  String get memberOneStack => 'One stack';

  @override
  String get memberByCategory => 'By category';

  @override
  String get memberMenuDetail => 'Shops, the gym and others';

  @override
  String get walletGroupMoney => 'Cash';

  @override
  String walletGroupCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards',
      one: '1 card',
    );
    return '$_temp0';
  }

  @override
  String get walletSort => 'Sort cards';

  @override
  String get walletSortOwn => 'My order';

  @override
  String get walletSortValue => 'Highest value';

  @override
  String get walletSortName => 'Name A–Z';

  @override
  String get walletFilterNone => 'No cards of this kind.';

  @override
  String get kindsAll => 'Everything';

  @override
  String get kindsCash => 'Cash';

  @override
  String get kindsCashDetail => 'Bank, e-wallet, cash in hand';

  @override
  String get kindsCashOnly => 'Cash only';

  @override
  String get kindsInvestments => 'Investments';

  @override
  String get kindsInvestmentsDetail => 'Stocks, crypto, funds, gold, deposits';

  @override
  String get kindsInvestmentsOnly => 'Investments only';

  @override
  String get kindsCustom => 'Custom';

  @override
  String get kindsCustomDetail => 'Tick what should count';

  @override
  String get homeTileBudgets => 'Budget';

  @override
  String get homeTileCards => 'Member';

  @override
  String get homeTilesPick => 'Cards on Home';

  @override
  String homeTilesMove(String name) {
    return 'Move $name';
  }

  @override
  String homeTilesMost(int count) {
    return 'Pick up to $count. Drag to put them in order.';
  }

  @override
  String homeBudgetsUsedOn(String percent, String place) {
    return '$place only · $percent used';
  }

  @override
  String homeBudgetsUsed(String percent) {
    return '$percent used';
  }

  @override
  String homeBudgetsIn(String place) {
    return 'Budgets in $place';
  }

  @override
  String homeBillsNone(int days) {
    return 'None in the next $days days';
  }

  @override
  String get homeGoalsNone => 'No goals yet';

  @override
  String homeNoTransactionsThen(int days) {
    return 'No transactions in the last $days days.';
  }

  @override
  String get homeTransactionsFailed =>
      'The transactions of this period could not be loaded.';

  @override
  String get kindsHint => 'Choose what counts';

  @override
  String kindsWithout(String kinds) {
    return 'Without $kinds';
  }

  @override
  String get walletOfAssets => 'of total assets';

  @override
  String walletAssetsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count assets',
      one: '$count asset',
    );
    return '$_temp0';
  }

  @override
  String get walletDetails => 'Details';

  @override
  String get assetSwap => 'Swap';

  @override
  String get assetSwapSwipe => 'Swipe to swap';

  @override
  String get assetSwapTitle => 'Swap assets';

  @override
  String get assetSwapFrom => 'From asset';

  @override
  String get assetSwapTo => 'To asset';

  @override
  String get assetSwapHeld => 'Held';

  @override
  String assetSwapShort(String name, String quantity) {
    return 'Only $quantity of $name is held.';
  }

  @override
  String get assetSwapNeedTwo =>
      'Nothing to swap or sell yet. Stocks, crypto, funds and gold can be.';

  @override
  String get assetSwapNote =>
      'What arrives counts as bought at today\'s price. No Wallet money moves.';

  @override
  String assetSwapGone(String name) {
    return '$name is used up and archived.';
  }

  @override
  String get assetSwapValue => 'Value';

  @override
  String assetSwapSaved(String from, String to) {
    return 'Swapped $from for $to';
  }

  @override
  String get assetSwapUseMarket => 'Use today\'s prices';

  @override
  String get assetSwapNoRate => 'Type what arrives: no exchange rate yet.';

  @override
  String get assetQuantity => 'Quantity';

  @override
  String get assetPrice => 'Price now';

  @override
  String get assetAverage => 'Average buy price';

  @override
  String get assetCost => 'Cost';

  @override
  String get assetGain => 'Gain or loss';

  @override
  String get assetInterest => 'Interest a year';

  @override
  String get assetMaturity => 'Matures';

  @override
  String assetShare(String group) {
    return 'Part of $group';
  }

  @override
  String get assetEdit => 'Edit asset';

  @override
  String get assetNote => 'Note';

  @override
  String get walletMenu => 'Manage';

  @override
  String get walletInBudgets => 'In Budgets';

  @override
  String get walletRecent => 'Recent transactions';

  @override
  String get homePeriodPick => 'Set the period';

  @override
  String get periodCurrent => 'This period';

  @override
  String get periodWeek => 'Last 7 days';

  @override
  String get periodMonth => 'This month';

  @override
  String get periodLastMonth => 'Last month';

  @override
  String get periodApply => 'Apply';

  @override
  String get periodPickEnd => 'Pick the last day';

  @override
  String get periodFailed => 'The figures of this period did not load.';

  @override
  String get homeBudgetsNoneHere => 'No Budget on this card yet.';

  @override
  String homeBillsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills',
      one: '$count bill',
    );
    return '$_temp0';
  }

  @override
  String get homeBillsTitle => 'Bills due';

  @override
  String get allCards => 'All cards';

  @override
  String get budgetFill => 'Fill it now';

  @override
  String get assetSell => 'Sell';

  @override
  String get assetSellTitle => 'Sell asset';

  @override
  String get assetSellTo => 'Goes to';

  @override
  String get assetSellSwipe => 'Swipe to sell';

  @override
  String get assetSellNote =>
      'Enter what you really received. It goes to Free Funds, does not count as income, and cannot be voided.';

  @override
  String assetSellSaved(String amount, String name, String wallet) {
    return '$amount from $name went to $wallet';
  }

  @override
  String activitySale(String what) {
    return 'Sold $what';
  }

  @override
  String get activitySaleBare => 'Asset sold';

  @override
  String get journalTypeSale => 'Asset sale';

  @override
  String get crashText =>
      'Something went wrong on this screen. Your data is safe.';

  @override
  String get crashReload => 'Reload';

  @override
  String get setupChooseTitle => 'What do you want';

  @override
  String get setupChooseTitleRest => 'to set up first?';

  @override
  String get setupChooseHint => 'You can add the rest in the app at any time.';

  @override
  String get setupPickWallets => 'Wallets';

  @override
  String get setupPickWalletsHint => 'Bank, e-wallet, cash. Always set up.';

  @override
  String get setupPickBudgets => 'Budgets';

  @override
  String get setupPickBudgetsHint => 'Payday and what you may spend.';

  @override
  String get setupPickGoalsHint => 'What you are saving for.';

  @override
  String get setupPickBills => 'Bills';

  @override
  String get setupPickBillsHint => 'What you pay every month.';

  @override
  String get setupPickAssets => 'Assets';

  @override
  String get setupPickAssetsHint => 'Gold, stocks, deposits.';

  @override
  String get setupPickCardsHint => 'The codes you show at the till.';

  @override
  String get setupSkip => 'Skip';

  @override
  String get setupItemName => 'Name';

  @override
  String setupItemRemove(String name) {
    return 'Remove $name';
  }

  @override
  String get setupGoalsTitle => 'What are you saving for?';

  @override
  String get setupGoalsHint =>
      'Name it, set the amount and the date. The money can come later.';

  @override
  String get setupGoalsAdd => 'Add a goal';

  @override
  String get setupGoalTarget => 'Amount to reach';

  @override
  String get setupGoalEmergency => 'Emergency fund';

  @override
  String get setupGoalHoliday => 'Holiday';

  @override
  String get setupGoalGadget => 'Gadget';

  @override
  String get setupBillsTitle => 'What do you pay every month?';

  @override
  String get setupBillsHint => 'Simpul shows them before they are due.';

  @override
  String get setupBillsAdd => 'Add a bill';

  @override
  String get setupBillPower => 'Electricity';

  @override
  String get setupBillRent => 'Rent';

  @override
  String get setupBillPhone => 'Phone credit';

  @override
  String get setupAssetsTitle => 'Do you own assets outside your Wallets?';

  @override
  String get setupAssetsHint => 'They count towards your net worth.';

  @override
  String get setupAssetsAdd => 'Add an asset';

  @override
  String get setupCardsTitle => 'Which member cards do you carry?';

  @override
  String get setupCardsHint =>
      'Enter the number, then show the code on your phone.';

  @override
  String get setupCardsAdd => 'Add a member card';

  @override
  String doneExtras(int count, String what) {
    return '$count $what';
  }

  @override
  String doneUnsaved(int count) {
    return '$count entries are not saved yet. Your Wallets and Budgets are safe.';
  }

  @override
  String get keepHeadline => 'All your money, in one *knot.*';

  @override
  String setupBillDay(int day) {
    return 'Every month on day $day';
  }

  @override
  String homePeriod(String start, String end) {
    return 'Period $start – $end';
  }

  @override
  String get homeMoreTransactions => 'Older transactions are in Activity';

  @override
  String get googleMissing =>
      'Signing in with Google is not set up in this version. Use your email for now.';

  @override
  String get accountSpacesFull =>
      'That account already has 5 Spaces, so the data here does not fit. Your data here is still here.';

  @override
  String get settingsConnect => 'Save to an account';

  @override
  String get settingsConnectHint => 'Your data here moves to your account.';

  @override
  String get settingsTheme => 'Appearance';

  @override
  String get themeSystem => 'Follow the phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get moneyKeysDone => 'Done';

  @override
  String get setupQuickAdd => 'Quick add';

  @override
  String get setupBillDayPick => 'Due every month on the';

  @override
  String get budgetsEdit => 'Edit budget';

  @override
  String get setupCardGym => 'Gym';

  @override
  String get sheetPull => 'Pull for full screen';

  @override
  String get keyDecimal => 'Decimal point';

  @override
  String get categoryInternet => 'Internet & phone';

  @override
  String get categoryTravel => 'Travel';

  @override
  String get categoryTechnology => 'Tech';

  @override
  String get categoryPersonalCare => 'Personal care';

  @override
  String get categoryKids => 'Kids';

  @override
  String get categorySocialLife => 'Social life';

  @override
  String get categoryPets => 'Pets';

  @override
  String get categoryInstallments => 'Installments';

  @override
  String categoryPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'food_drinks_eating_out': 'Eating out',
      'food_drinks_coffee_snacks': 'Coffee & snacks',
      'food_drinks_delivery': 'Delivery',
      'groceries_monthly': 'Monthly shop',
      'groceries_fresh': 'Fresh food',
      'groceries_household': 'Household supplies',
      'transport_fuel': 'Fuel',
      'transport_ride_hailing': 'Rides',
      'transport_public': 'Public transport',
      'transport_parking_toll': 'Parking & tolls',
      'transport_service': 'Vehicle service',
      'shopping_clothes': 'Clothes',
      'shopping_home_goods': 'Home goods',
      'shopping_hobby': 'Hobbies',
      'bills_utilities_electricity': 'Electricity',
      'bills_utilities_water': 'Water',
      'bills_utilities_gas': 'Gas',
      'housing_rent': 'Rent',
      'housing_repairs': 'Repairs',
      'housing_helper': 'Home help',
      'health_doctor': 'Doctor',
      'health_medicine': 'Medicine',
      'health_fitness': 'Fitness',
      'health_insurance': 'Insurance',
      'entertainment_movies': 'Movies',
      'entertainment_games': 'Games',
      'entertainment_events': 'Events',
      'entertainment_books': 'Books',
      'education_tuition': 'Tuition',
      'education_courses': 'Courses',
      'education_supplies': 'Supplies',
      'subscriptions_video': 'Video',
      'subscriptions_music': 'Music',
      'subscriptions_software': 'Software',
      'subscriptions_cloud': 'Cloud storage',
      'family_gifts_parents': 'Parents',
      'family_gifts_gifts': 'Gifts',
      'family_gifts_donations': 'Donations',
      'fees_admin_bank_fees': 'Bank fees',
      'fees_admin_taxes': 'Taxes',
      'fees_admin_fines': 'Fines',
      'internet_home': 'Home wifi',
      'internet_mobile': 'Mobile plan',
      'travel_tickets': 'Tickets',
      'travel_hotels': 'Hotels',
      'travel_activities': 'Activities',
      'technology_gadgets': 'Gadgets',
      'technology_accessories': 'Accessories',
      'personal_care_haircut': 'Haircut',
      'personal_care_skincare': 'Skincare',
      'personal_care_laundry': 'Laundry',
      'kids_school': 'Kids school',
      'kids_toys': 'Toys',
      'kids_baby': 'Baby needs',
      'social_life_hangouts': 'Hangouts',
      'social_life_celebrations': 'Celebrations',
      'pets_food': 'Pet food',
      'pets_vet': 'Vet',
      'installments_paylater': 'Pay later',
      'installments_vehicle': 'Vehicle loan',
      'installments_mortgage': 'Mortgage',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get categoryNarrow => 'More exactly';

  @override
  String get budgetIconsMore => 'More icons';

  @override
  String get budgetIconsLess => 'Fewer icons';

  @override
  String get pocketRest => 'What is left, worked out for you';

  @override
  String get wealthFollow => 'Follow the market price';

  @override
  String wealthFollowNote(String price, String source) {
    return '$price · $source';
  }

  @override
  String get wealthFollowGold =>
      'World gold price per gram. Shop prices can differ.';

  @override
  String get wealthFollowLoading => 'Getting the price…';

  @override
  String get wealthFollowNone => 'No price right now. Type one yourself.';

  @override
  String get wealthGain => 'Gain or loss';

  @override
  String get billsFound => 'Looks like a regular one';

  @override
  String billsFoundWave(String name) {
    return 'Not a bill: $name';
  }

  @override
  String get keyClear => 'Clear';

  @override
  String get keyEquals => 'Work out';

  @override
  String get wealthDetectedHint => 'Recognised by its name. Tap to change.';

  @override
  String get wealthPopular => 'Type its name, or pick one';

  @override
  String get wealthNoteAdd => 'Note';

  @override
  String billsDetected(String what) {
    return 'Recognised: $what';
  }

  @override
  String get targetQuickAdd => 'Fill in from one sentence';

  @override
  String get targetNameHint => 'Name of the goal';

  @override
  String billsFirstOn(String date) {
    return 'First bill $date';
  }

  @override
  String billsNextOn(String date) {
    return 'Next one $date';
  }

  @override
  String get billsNoteHint => 'Customer number, plan or anything else';

  @override
  String billsFoundLine(String name, String amount) {
    return '$name · $amount';
  }

  @override
  String get billsFoundAdd => 'Add as bill';

  @override
  String get billsFoundNot => 'Not a bill';

  @override
  String billsChangedUp(String name) {
    return '$name went up';
  }

  @override
  String billsChangedDown(String name) {
    return '$name went down';
  }

  @override
  String billsChangedBody(String paid, String date, String bill) {
    return 'Paid $paid on $date. The bill says $bill.';
  }

  @override
  String billsChangedUpdate(String amount) {
    return 'Update to $amount';
  }

  @override
  String get billsChangedIgnore => 'Ignore';

  @override
  String billsPaidShare(int percent) {
    return '$percent% paid';
  }

  @override
  String get billsCalendarShow => 'Calendar';

  @override
  String spaceRemoveTitle(String name) {
    return 'Delete the Space $name?';
  }

  @override
  String get spaceRemoveBody =>
      'All wallets, transactions, budgets and assets in this Space are deleted for good and cannot be brought back. Your other Spaces stay.';

  @override
  String get spaceRemoveFailed =>
      'The Space was not deleted. Check your connection and try again.';

  @override
  String get spaceMainNote =>
      'The main Space belongs to your account, so it goes only with the account.';

  @override
  String get introGrowthTitle => 'Watch it *grow.*';

  @override
  String get introGrowthBody => 'Goals, assets and bills in sight.';

  @override
  String get introQuickLine => 'coffee 25k with gopay';

  @override
  String get welcomeLoginEmail => 'Log in with email';

  @override
  String get welcomeSampleNote => 'This is sample data';
}

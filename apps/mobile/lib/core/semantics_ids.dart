/// Semantics identifiers, `<screen>.<element>.<kind>` (spec 12.6).
/// Shared with Playwright and Maestro, so never rename one without updating those suites.
abstract final class SemanticsIds {
  static const welcomeTryDemoButton = 'welcome.tryDemo.button';
  static const welcomeLoginButton = 'welcome.login.button';
  static const welcomeRegisterButton = 'welcome.register.button';
  static const welcomeErrorText = 'welcome.error.text';
  static const welcomeNoticeText = 'welcome.notice.text';

  static const loginEmailInput = 'login.email.input';
  static const loginPasswordInput = 'login.password.input';
  static const loginSubmitButton = 'login.submit.button';
  static const loginBackButton = 'login.back.button';
  static const loginPasswordToggle = 'login.password.toggle';
  static const loginToRegisterButton = 'login.toRegister.button';
  static const loginErrorText = 'login.error.text';
  static const loginGoogleButton = 'login.google.button';
  static const loginForgotPasswordButton = 'login.forgotPassword.button';

  static const forgotPasswordBackButton = 'forgotPassword.back.button';
  static const forgotPasswordEmailInput = 'forgotPassword.email.input';
  static const forgotPasswordSendButton = 'forgotPassword.send.button';
  static const forgotPasswordCodeInput = 'forgotPassword.code.input';
  static const forgotPasswordNewPasswordInput =
      'forgotPassword.newPassword.input';
  static const forgotPasswordResetButton = 'forgotPassword.reset.button';
  static const forgotPasswordErrorText = 'forgotPassword.error.text';
  static const forgotPasswordPasswordToggle = 'forgotPassword.password.toggle';
  static const forgotPasswordResendButton = 'forgotPassword.resend.button';

  static const registerNameInput = 'register.name.input';
  static const registerEmailInput = 'register.email.input';
  static const registerPasswordInput = 'register.password.input';
  static const registerSubmitButton = 'register.submit.button';
  static const registerBackButton = 'register.back.button';
  static const registerPasswordToggle = 'register.password.toggle';
  static const registerToLoginButton = 'register.toLogin.button';
  static const registerErrorText = 'register.error.text';
  static const registerGoogleButton = 'register.google.button';

  static const homeGreetingText = 'home.greeting.text';
  static const homeLogoutButton = 'home.logout.button';
  static const homeNewPasswordInput = 'home.newPassword.input';
  static const homeSetPasswordButton = 'home.setPassword.button';
  static const homePasswordSavedText = 'home.passwordSaved.text';
  static const homeCurrentPasswordInput = 'home.currentPassword.input';
  static const homeDeleteAccountButton = 'home.deleteAccount.button';
  static const homeDeletePasswordInput = 'home.deletePassword.input';
  static const homeDeleteConfirmButton = 'home.deleteConfirm.button';
  static const homeDeleteCancelButton = 'home.deleteCancel.button';
  static const homeDeleteErrorText = 'home.deleteError.text';

  static const setupBackButton = 'setup.back.button';
  static const setupNextButton = 'setup.next.button';
  static const setupLogoutButton = 'setup.logout.button';
  // Items end in .<value>, e.g. setup.day.item.25.
  static const setupCurrencyItem = 'setup.currency.item';
  static const setupFrequencyItem = 'setup.frequency.item';
  static const setupDayItem = 'setup.day.item';
  static const setupWeekdayItem = 'setup.weekday.item';
  static const setupDateButton = 'setup.date.button';
  static const setupWalletFirstButton = 'setup.walletFirst.button';
  static const setupWalletAddButton = 'setup.walletAdd.button';
  static const setupWalletMoreButton = 'setup.walletMore.button';
  static const setupWalletTotalText = 'setup.walletTotal.text';
  static const setupWalletCardItem = 'setup.walletCard.item';
  static const setupSheetCloseButton = 'setup.sheetClose.button';
  static const setupSheetBackButton = 'setup.sheetBack.button';
  static const setupInstitutionSearchInput = 'setup.institutionSearch.input';
  static const setupInstitutionFilterItem = 'setup.institutionFilter.item';
  static const setupInstitutionItem = 'setup.institution.item';
  static const setupWalletTypeItem = 'setup.walletType.item';
  static const setupWalletNameInput = 'setup.walletName.input';
  static const setupWalletBalanceInput = 'setup.walletBalance.input';
  static const setupWalletCurrencyItem = 'setup.walletCurrency.item';
  static const setupWalletBudgetedToggle = 'setup.walletBudgeted.toggle';
  static const setupWalletSaveButton = 'setup.walletSave.button';
  static const setupWalletDeleteButton = 'setup.walletDelete.button';
  static const setupPocketSplitToggle = 'setup.pocketSplit.toggle';
  static const setupPocketNameInput = 'setup.pocketName.input';
  static const setupPocketAmountInput = 'setup.pocketAmount.input';
  static const setupPocketAddButton = 'setup.pocketAdd.button';
  static const setupPocketRemoveButton = 'setup.pocketRemove.button';
  static const setupPocketGapText = 'setup.pocketGap.text';
  static const setupBudgetLeafItem = 'setup.budgetLeaf.item';
  static const setupBudgetPresetItem = 'setup.budgetPreset.item';
  static const setupBudgetCustomItem = 'setup.budgetCustom.item';
  static const setupBudgetAddButton = 'setup.budgetAdd.button';
  static const setupBudgetNameInput = 'setup.budgetName.input';
  static const setupBudgetAmountInput = 'setup.budgetAmount.input';
  static const setupBudgetDayInput = 'setup.budgetDay.input';
  static const setupBudgetSaveButton = 'setup.budgetSave.button';
  static const setupBudgetRemoveButton = 'setup.budgetRemove.button';
  static const setupFreeFundsText = 'setup.freeFunds.text';
  static const setupReviewSaveButton = 'setup.reviewSave.button';
  static const setupReviewAddWalletButton = 'setup.reviewAddWallet.button';
  static const setupDoneHomeButton = 'setup.doneHome.button';
}

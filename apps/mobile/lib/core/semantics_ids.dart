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
}

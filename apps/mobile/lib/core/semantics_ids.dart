/// Semantics identifiers, `<screen>.<element>.<kind>` (spec 12.6).
/// Shared with Playwright and Maestro, so never rename one without updating those suites.
abstract final class SemanticsIds {
  static const welcomeTryDemoButton = 'welcome.tryDemo.button';
  static const welcomeLoginButton = 'welcome.login.button';
  static const welcomeRegisterButton = 'welcome.register.button';
  static const welcomeErrorText = 'welcome.error.text';
  static const welcomeNoticeText = 'welcome.notice.text';

  static const loginEmailField = 'login.email.field';
  static const loginPasswordField = 'login.password.field';
  static const loginSubmitButton = 'login.submit.button';
  static const loginToRegisterButton = 'login.toRegister.button';
  static const loginErrorText = 'login.error.text';

  static const registerNameField = 'register.name.field';
  static const registerEmailField = 'register.email.field';
  static const registerPasswordField = 'register.password.field';
  static const registerSubmitButton = 'register.submit.button';
  static const registerToLoginButton = 'register.toLogin.button';
  static const registerErrorText = 'register.error.text';

  static const homeGreetingText = 'home.greeting.text';
  static const homeLogoutButton = 'home.logout.button';
}

/// Semantics identifiers, `<screen>.<element>.<kind>` (spec 12.6).
/// Shared with Playwright and Maestro, so never rename one without updating those suites.
abstract final class SemanticsIds {
  static const welcomeTryDemoButton = 'welcome.tryDemo.button';
  static const welcomeDemoNameText = 'welcome.demoName.text';
  static const welcomeErrorText = 'welcome.error.text';
  static const welcomeNoticeText = 'welcome.notice.text';
}

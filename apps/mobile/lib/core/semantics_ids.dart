/// Semantics identifiers, `<screen>.<element>.<kind>` (spec 12.6).
/// Shared with Playwright and Maestro, so never rename one without updating those suites.
abstract final class SemanticsIds {
  static const welcomeTryDemoButton = 'welcome.tryDemo.button';
  static const welcomeDemoNameText = 'welcome.demoName.text';
  static const welcomeErrorText = 'welcome.error.text';
  static const welcomeNoticeText = 'welcome.notice.text';
  static const homeAllocateButton = 'home.allocate.button';
  static const homeFixFreeFundsButton = 'home.fixFreeFunds.button';
  static const galleryDarkToggle = 'gallery.dark.toggle';
  static const galleryTextScaleToggle = 'gallery.textScale.toggle';
  static const galleryEmptyStateButton = 'gallery.emptyState.button';
  static const galleryPrimaryButton = 'gallery.primary.button';
  static const galleryDisabledButton = 'gallery.disabled.button';
  static const gallerySecondaryButton = 'gallery.secondary.button';
  static const galleryTextButton = 'gallery.text.button';
}

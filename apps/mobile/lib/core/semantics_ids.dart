/// Semantics identifiers, `<screen>.<element>.<kind>` (spec 12.6).
/// Shared with Playwright and Maestro, so never rename one without updating those suites.
abstract final class SemanticsIds {
  static const welcomeTryDemoButton = 'welcome.tryDemo.button';
  static const welcomeDemoNameText = 'welcome.demoName.text';
  static const welcomeErrorText = 'welcome.error.text';
  static const welcomeNoticeText = 'welcome.notice.text';
  static const welcomeGalleryButton = 'welcome.gallery.button';
  static const homeAllocateButton = 'home.allocate.button';
  static const homeFixFreeFundsButton = 'home.fixFreeFunds.button';
  static const galleryDarkToggle = 'gallery.dark.toggle';
  static const galleryTextScaleToggle = 'gallery.textScale.toggle';
  static const galleryEnglishToggle = 'gallery.english.toggle';
  static const galleryEmptyStateButton = 'gallery.emptyState.button';
  static const galleryPrimaryButton = 'gallery.primary.button';
  static const galleryDisabledButton = 'gallery.disabled.button';
  static const gallerySecondaryButton = 'gallery.secondary.button';
  static const galleryTextButton = 'gallery.text.button';
  static const addTxnAmountDisplay = 'addTxn.amount.display';
  static String numpadKey(String key) => 'numpad.key$key.button';
  static const pickerCancelButton = 'picker.cancel.button';
  static String pickerItem(int index) => 'picker.item$index.item';
  static const snackbarUndoButton = 'snackbar.undo.button';
  static const errorRetryButton = 'error.retry.button';
  static const galleryPickerButton = 'gallery.picker.button';
  static const galleryUndoButton = 'gallery.undo.button';
  static String navTab(int index) => 'nav.tab$index.tab';
  static const navAddButton = 'nav.add.button';
  static const onboardingNextButton = 'onboarding.next.button';
  static const onboardingSignInButton = 'onboarding.signIn.button';
  static const onboardingTryButton = 'onboarding.try.button';
  static const galleryOnboardingButton = 'gallery.onboarding.button';
  static const galleryHomeButton = 'gallery.home.button';
}

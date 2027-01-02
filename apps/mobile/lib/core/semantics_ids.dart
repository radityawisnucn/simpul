/// Semantics identifiers, `<screen>.<element>.<kind>` (spec 12.6).
/// Shared with Playwright and Maestro, so never rename one without updating those suites.
abstract final class SemanticsIds {
  static const welcomeTryDemoButton = 'welcome.tryDemo.button';
  static const welcomeLoginButton = 'welcome.login.button';
  static const welcomeStartButton = 'welcome.start.button';
  static const welcomeLanguageButton = 'welcome.language.button';
  static const welcomeErrorText = 'welcome.error.text';
  // Items end in .<slide index>.
  static const welcomeDotButton = 'welcome.dot.button';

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
  static const homeAvatarButton = 'home.avatar.button';
  static const homeTotalText = 'home.total.text';
  static const homeRateText = 'home.rate.text';
  static const homeRateStaleText = 'home.rateStale.text';
  static const homeTotalNoteText = 'home.totalNote.text';
  static const homeFlowNoteText = 'home.flowNote.text';
  static const homePeriodText = 'home.period.text';
  static const homeSwitchCardButton = 'home.switchCard.button';
  static const homeActiveCardButton = 'home.activeCard.button';
  static const homeTotalHintText = 'home.totalHint.text';
  static const homeNetWorthText = 'home.netWorth.text';
  static const homeNetWorthErrorText = 'home.netWorthError.text';
  static const homeNetWorthRetryButton = 'home.netWorthRetry.button';
  static const homeNetWorthBaseButton = 'home.netWorthBase.button';
  // Items end in .idr or .usd.
  static const homeCurrencyItem = 'home.currency.item';
  // Items end in .<wallet id> or .total.
  static const homeCardOptionItem = 'home.cardOption.item';
  static const homeManageWalletsButton = 'home.manageWallets.button';
  static const homeRecordButton = 'home.record.button';

  static const settingsBackButton = 'settings.back.button';
  static const settingsSoundSwitch = 'settings.sound.switch';
  static const settingsLanguageButton = 'settings.language.button';
  static const settingsLanguageSystemOption = 'settingsLanguage.system.option';
  static const settingsLanguageIdOption = 'settingsLanguage.id.option';
  static const settingsLanguageEnOption = 'settingsLanguage.en.option';
  static const settingsPasswordButton = 'settings.password.button';
  static const settingsPasswordBackButton = 'settingsPassword.back.button';
  static const settingsPasswordCurrentToggle =
      'settingsPassword.current.toggle';
  static const settingsPasswordNewToggle = 'settingsPassword.new.toggle';

  static const walletTotalText = 'wallet.total.text';
  static const walletRateStaleText = 'wallet.rateStale.text';
  // Items end in .idr or .usd.
  static const walletCurrencyItem = 'wallet.currency.item';
  static const walletSummaryErrorText = 'wallet.summaryError.text';
  static const walletSummaryRetryButton = 'wallet.summaryRetry.button';
  static const walletSummaryBaseButton = 'wallet.summaryBase.button';
  static const walletTotalNoteText = 'wallet.totalNote.text';
  // Items end in .<wallet id>.
  // Items end in .<asset class>.
  static const goalsViewButton = 'goals.view.button';
  static const goalsViewItem = 'goals.view.item';
  static const goalsWheel = 'goals.wheel.list';
  static const goalsTickets = 'goals.tickets.list';
  static const goalsPreviousButton = 'goals.previous.button';
  static const goalsNextButton = 'goals.next.button';
  static const goalShareButton = 'goals.share.button';
  static const goalShareCloseButton = 'goalShare.close.button';
  static const goalShareAmountsSwitch = 'goalShare.amounts.switch';
  static const goalShareSendButton = 'goalShare.send.button';
  // The part items and inputs end in .<index>.
  static const goalPartItem = 'goals.part.item';
  static const goalPartPaidButton = 'goals.partPaid.button';
  static const goalPartsEditButton = 'goals.partsEdit.button';
  static const goalPartsCloseButton = 'goalParts.close.button';
  static const goalPartsSaveButton = 'goalParts.save.button';
  static const goalPartsNoteText = 'goalParts.note.text';
  static const goalPartsErrorText = 'goalParts.error.text';
  static const goalPartNameInput = 'goalParts.name.input';
  static const goalPartAmountInput = 'goalParts.amount.input';
  static const goalPartRemoveButton = 'goalParts.remove.button';
  static const goalPartAddButton = 'goalParts.add.button';
  static const budgetEditButton = 'budgetDetail.edit.button';
  static const targetAccountButton = 'target.account.button';
  static const targetDateSaveButton = 'target.dateSave.button';
  static const targetDateCloseButton = 'target.dateClose.button';
  // Ends in .<card id>.
  static const walletMemberItem = 'wallet.member.item';
  // Ends in .wallet, .asset or .member.
  static const walletAddItem = 'wallet.add.item';
  static const walletAddCloseButton = 'wallet.addClose.button';
  static const walletMemberGroupButton = 'wallet.memberGroup.button';
  static const walletMemberGroupItem = 'wallet.memberGroup.item';
  static const walletMemberAddButton = 'wallet.memberAdd.button';
  static const walletMoneyGroupButton = 'wallet.moneyGroup.button';
  static const walletFilterItem = 'wallet.filter.item';
  static const walletSortButton = 'wallet.sort.button';
  static const walletSortItem = 'wallet.sort.item';
  static const walletClassItem = 'wallet.assetClass.item';
  static const walletClassAddButton = 'wallet.assetClassAdd.button';
  static const walletClassOpenButton = 'wallet.assetClassOpen.button';
  static const walletAssetItem = 'wallet.asset.item';
  static const walletDesignButton = 'walletDetail.design.button';
  static const cardEditCloseButton = 'cardEdit.close.button';
  static const cardEditSaveButton = 'cardEdit.save.button';
  // Items end in .<design> and .<hex>.
  static const cardEditDesignItem = 'cardEdit.design.item';
  static const cardEditColorItem = 'cardEdit.color.item';
  static const walletCardItem = 'wallet.card.item';
  static const walletDetailBackButton = 'walletDetail.back.button';
  static const walletAddButton = 'wallet.add.button';
  // Ends in .<institution code>.
  static const walletInstitutionItem = 'walletForm.institution.item';
  static const walletPocketButton = 'walletDetail.pocket.button';
  // Items end in .<pocket id>.
  static const walletPocketItem = 'walletDetail.pocket.item';
  static const pocketBackButton = 'pocketDetail.back.button';
  static const pocketRenameButton = 'pocketDetail.rename.button';
  static const pocketAdjustButton = 'pocketDetail.adjust.button';
  static const pocketArchiveButton = 'pocketDetail.archive.button';
  static const walletRenameButton = 'walletDetail.rename.button';
  static const walletAdjustButton = 'walletDetail.adjust.button';
  static const walletArchiveButton = 'walletDetail.archive.button';
  static const walletArchiveConfirmButton =
      'walletDetail.archiveConfirm.button';
  static const walletArchiveCancelButton = 'walletDetail.archiveCancel.button';
  static const walletNameInput = 'walletDetail.name.input';
  static const walletBalanceInput = 'walletDetail.balance.input';
  static const walletDialogSaveButton = 'walletDetail.dialogSave.button';
  static const pocketArchiveConfirmButton =
      'pocketDetail.archiveConfirm.button';
  static const pocketArchiveCancelButton = 'pocketDetail.archiveCancel.button';
  static const pocketNameInput = 'pocketDetail.name.input';
  static const pocketBalanceInput = 'pocketDetail.balance.input';
  static const pocketDialogSaveButton = 'pocketDetail.dialogSave.button';

  static const setupBackButton = 'setup.back.button';
  static const setupNextButton = 'setup.next.button';
  static const setupKeepAccountItem = 'setupKeep.account.item';
  static const setupKeepLoginItem = 'setupKeep.login.item';
  static const setupKeepAnonymousItem = 'setupKeep.anonymous.item';
  static const setupKeepErrorText = 'setupKeep.error.text';
  static const setupWalletSkinButton = 'setupWallet.skin.button';
  static const setupLogoutButton = 'setup.logout.button';
  // Items end in .<value>, e.g. setup.day.item.25.
  static const setupCurrencyButton = 'setup.currency.button';
  static const setupFrequencyItem = 'setup.frequency.item';
  static const setupDayItem = 'setup.day.item';
  static const setupWeekdayItem = 'setup.weekday.item';
  static const setupDateItem = 'setup.date.item';
  static const setupWalletQuickItem = 'setup.walletQuick.item';
  static const crashText = 'app.crash.text';
  static const crashReloadButton = 'app.crashReload.button';
  static const setupPickItem = 'setup.pick.item';
  static const setupSkipButton = 'setup.skip.button';
  static const setupIdeaItem = 'setup.idea.item';
  static const setupItem = 'setup.entry.item';
  static const setupItemRemoveButton = 'setup.entryRemove.button';
  static const setupItemAddButton = 'setup.entryAdd.button';
  static const setupItemNameInput = 'setup.entryName.input';
  static const setupItemAmountInput = 'setup.entryAmount.input';
  static const setupItemLeafItem = 'setup.entryPlace.item';
  static const setupItemSaveButton = 'setup.entrySave.button';
  static const setupDoneUnsavedText = 'setup.doneUnsaved.text';
  static const setupDoneRetryButton = 'setup.doneRetry.button';
  static const setupSpaceButton = 'setup.space.button';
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
  static const setupWalletCurrencyButton = 'setup.walletCurrency.button';
  static const setupWalletBudgetedToggle = 'setup.walletBudgeted.toggle';
  static const setupWalletSaveButton = 'setup.walletSave.button';
  static const setupWalletDeleteButton = 'setup.walletDelete.button';
  static const setupPocketSplitToggle = 'setup.pocketSplit.toggle';
  static const setupPocketNameInput = 'setup.pocketName.input';
  static const setupPocketAmountInput = 'setup.pocketAmount.input';
  static const setupPocketAddButton = 'setup.pocketAdd.button';
  static const setupPocketRemoveButton = 'setup.pocketRemove.button';
  static const setupBudgetLeafItem = 'setup.budgetLeaf.item';
  static const setupBudgetPresetItem = 'setup.budgetPreset.item';
  static const setupBudgetCustomItem = 'setup.budgetCustom.item';
  static const setupBudgetAddButton = 'setup.budgetAdd.button';
  static const setupBudgetNameInput = 'setup.budgetName.input';
  static const setupBudgetAmountInput = 'setup.budgetAmount.input';
  static const setupBudgetIconItem = 'setup.budgetIcon.item';
  static const setupBudgetSaveButton = 'setup.budgetSave.button';
  static const setupBudgetRemoveButton = 'setup.budgetRemove.button';
  static const setupFreeFundsText = 'setup.freeFunds.text';
  static const setupReviewSaveButton = 'setup.reviewSave.button';
  static const setupReviewRetryButton = 'setup.reviewRetry.button';
  static const setupReviewAddWalletButton = 'setup.reviewAddWallet.button';
  static const setupDoneHomeButton = 'setup.doneHome.button';

  static const navHomeTab = 'nav.home.tab';
  static const navWalletTab = 'nav.wallet.tab';
  static const navAddButton = 'nav.add.button';
  static const navActivityTab = 'nav.activity.tab';
  static const navGoalsTab = 'nav.goals.tab';
  static const homeOverviewButton = 'home.overview.button';
  static const overviewBackButton = 'overview.back.button';
  static const overviewLeftTile = 'overview.left.button';
  static const overviewTrendTile = 'overview.trend.button';
  static const overviewCategoryTile = 'overview.category.button';
  static const overviewFlowTile = 'overview.flow.button';
  static const overviewGoalsTile = 'overview.goals.button';
  static const overviewCategoryCloseButton = 'overview.categoryClose.button';
  static const overviewFreeTile = 'overview.free.button';
  static const overviewBillsTile = 'overview.bills.button';
  static const overviewNetTile = 'overview.netWorth.button';
  static const overviewStreakTile = 'overview.streak.button';
  static const overviewErrorText = 'overview.error.text';
  static const overviewRetryButton = 'overview.retry.button';
  static const walletHideButton = 'wallet.hide.button';
  static const homeHideButton = 'home.hide.button';
  static const homeStreakButton = 'home.streak.button';
  static const streakFlameButton = 'streak.flame.button';
  static const streakLevelText = 'streak.level.text';
  static const streakWeekCard = 'streak.week.item';
  static const streakNextText = 'streak.next.text';
  static const streakCloseButton = 'streak.close.button';
  static const streakShareButton = 'streak.share.button';
  static const streakShareCloseButton = 'streakShare.close.button';
  static const streakShareSquareSwitch = 'streakShare.square.switch';
  static const streakShareSendButton = 'streakShare.send.button';
  static const streakPullButton = 'streak.pull.button';
  static const streakMonthText = 'streak.month.text';
  static const streakMilestoneItem = 'streak.milestone.item';
  static const streakCountText = 'streak.count.text';
  static const streakRecordButton = 'streak.record.button';
  static const streakErrorText = 'streak.error.text';
  static const streakRetryButton = 'streak.retry.button';
  static const streakLongestText = 'streak.longest.text';
  static const streakPrevButton = 'streak.prev.button';
  static const streakNextButton = 'streak.next.button';
  static const streakMonthRetryButton = 'streak.monthRetry.button';
  static const streakDayItem = 'streak.day.item';
  static const goalsEmptyText = 'goals.empty.text';
  // Any first load that takes too long.
  static const loadingSlowText = 'loading.slow.text';
  static const loadingRetryButton = 'loading.retry.button';
  static const billsBackButton = 'bills.back.button';
  // Ends in .1.
  static const quickExampleItem = 'quick.example.item';
  static const quickMicButton = 'quick.mic.button';
  static const quickVoiceErrorText = 'quick.voiceError.text';
  static const addKindButton = 'add.kind.button';
  static const addPickCloseButton = 'add.pickClose.button';

  // The Wallet filter ends in .<wallet id> or .all.
  static const activityAccountItem = 'activity.account.item';
  static const activityMoreButton = 'activity.more.button';
  static const activityRecordButton = 'activity.record.button';
  static const activityAllWalletsButton = 'activity.allWallets.button';
  static const activityClearButton = 'activity.clear.button';
  static const activityRetryButton = 'activity.retry.button';

  // Ends in .<journal id>.
  static const activityJournalItem = 'activity.journal.item';

  static const journalBackButton = 'journal.back.button';
  static const journalEditButton = 'journal.edit.button';
  static const journalVoidButton = 'journal.void.button';
  static const journalVoidConfirmButton = 'journal.voidConfirm.button';
  static const journalVoidCancelButton = 'journal.voidCancel.button';
  static const journalRetryButton = 'journal.retry.button';

  static const reportBackButton = 'report.back.button';
  static const reportPrevButton = 'report.prev.button';
  static const reportNextButton = 'report.next.button';
  static const reportRetryButton = 'report.retry.button';
  static const reportInflowText = 'report.inflow.text';
  static const reportOutflowText = 'report.outflow.text';
  static const reportNetText = 'report.net.text';
  static const reportTrendMonthItem = 'report.trend.month.item';
  static const reportTrendRetryButton = 'report.trend.retry.button';
  static const reportRatioNeedsText = 'report.ratio.needs.text';
  static const reportRatioWantsText = 'report.ratio.wants.text';
  static const reportRatioSavingsText = 'report.ratio.savings.text';
  static const reportRatioUnassignedText = 'report.ratio.unassigned.text';
  static const reportRatioRetryButton = 'report.ratio.retry.button';

  static const addWalletButton = 'add.wallet.button';
  static const addBackButton = 'add.back.button';
  // Items end in .<value>, e.g. add.key.item.000.
  static const addKindItem = 'add.kind.item';
  static const addKeyItem = 'add.key.item';
  static const addAccountOption = 'add.accountOption.item';
  static const addBudgetOption = 'add.budgetOption.item';
  static const addCategoryOption = 'add.categoryOption.item';
  static const addAccountButton = 'add.account.button';
  static const addBudgetButton = 'add.budget.button';
  static const addCategoryButton = 'add.category.button';
  static const addNoteInput = 'add.note.input';
  static const addMenuHereItem = 'addMenu.here.item';
  static const addMenuQuickItem = 'addMenu.quick.item';
  static const addMenuManualItem = 'addMenu.manual.item';
  static const addMenuAssetItem = 'addMenu.asset.item';
  static const addMenuBillItem = 'addMenu.bill.item';
  static const addMenuVoiceItem = 'addMenu.voice.item';
  static const addQuickButton = 'add.quick.button';
  static const addVoiceButton = 'add.voice.button';
  static const addQuickInput = 'add.quick.input';
  static const askCloseButton = 'ask.close.button';
  static const askIdeaItem = 'ask.idea.item';
  static const messageCard = 'message.card.item';
  static const messageNextButton = 'message.next.button';
  static const messageCloseButton = 'message.close.button';
  static const savedUndoButton = 'saved.undo.button';
  static const savedNextButton = 'saved.next.button';
  // Ends in .<account id>.
  static const budgetCoverButton = 'budgetDetail.cover.button';
  static const addDayButton = 'add.day.button';
  static const addDayItem = 'add.day.item';
  static const addAmountText = 'add.amount.text';
  static const addHintText = 'add.hint.text';
  static const addWarningText = 'add.warning.text';
  static const addErrorText = 'add.error.text';
  static const addSaveButton = 'add.save.button';

  static const homeMoreTransactionsButton = 'home.moreTransactions.button';
  static const homeAllTransactionsButton = 'home.allTransactions.button';
  // Ends in .<tile>.
  static const homeTile = 'home.tile.button';
  static const homeTilesAddButton = 'home.tilesAdd.button';
  static const homeTilesCloseButton = 'home.tilesClose.button';
  static const homeTilesHandle = 'home.tilesMove.button';
  static const homeTilesItem = 'home.tilesPick.item';
  static const homeTransactionsRetryButton = 'home.transactionsRetry.button';
  static const homeNoTransactionsText = 'home.noTransactions.text';

  static const allocateBackButton = 'allocate.back.button';
  static const allocateAccountButton = 'allocate.account.button';
  static const allocateRepeatButton = 'allocate.repeat.button';
  static const allocateFillButton = 'allocate.fill.button';
  // Ends in .<budget key>.
  static const allocateRowInput = 'allocate.row.input';
  static const allocateLeftText = 'allocate.left.text';
  static const allocateNoticeText = 'allocate.notice.text';
  static const allocateErrorText = 'allocate.error.text';
  static const allocateSaveButton = 'allocate.save.button';

  static const transferFromAccountButton = 'transfer.fromAccount.button';
  static const transferFromBudgetButton = 'transfer.fromBudget.button';
  static const transferToAccountButton = 'transfer.toAccount.button';
  static const transferToBudgetButton = 'transfer.toBudget.button';
  static const transferSwapButton = 'transfer.swap.button';
  static const transferReviewButton = 'transfer.review.button';
  static const transferConfirmButton = 'transfer.confirm.button';
  static const transferAmountOutButton = 'transfer.amountOut.button';
  static const transferAmountInButton = 'transfer.amountIn.button';
  static const transferUseReferenceButton = 'transfer.useReference.button';
  static const transferRateText = 'transfer.rate.text';
  static const transferReferenceRateText = 'transfer.referenceRate.text';
  static const transferRateStaleText = 'transfer.rateStale.text';
  static const transferDeviationText = 'transfer.deviation.text';
  static const transferHintText = 'transfer.hint.text';

  static const homeAllBudgetsButton = 'home.allBudgets.button';
  static const budgetsBackButton = 'budgets.back.button';
  static const budgetsTotalText = 'budgets.total.text';
  // Items end in .<budget key>: the server id, the name only in the sample.
  static const budgetsItem = 'budgets.budget.item';
  static const budgetDetailBackButton = 'budgetDetail.back.button';
  static const budgetRenameButton = 'budgetDetail.rename.button';
  static const budgetTargetButton = 'budgetDetail.target.button';
  static const budgetArchiveButton = 'budgetDetail.archive.button';
  static const budgetArchiveConfirmButton =
      'budgetDetail.archiveConfirm.button';
  static const budgetArchiveCancelButton = 'budgetDetail.archiveCancel.button';
  static const budgetKindButton = 'budgetDetail.kind.button';
  static const budgetDateButton = 'budgetDetail.date.button';
  static const budgetChoiceCancelButton = 'budgetDetail.choiceCancel.button';
  static const budgetKindConfirmButton = 'budgetDetail.kindConfirm.button';
  static const budgetTargetRemoveButton = 'budgetDetail.targetRemove.button';
  static const budgetTargetRemoveConfirmButton =
      'budgetDetail.targetRemoveConfirm.button';
  static const budgetTargetRemoveCancelButton =
      'budgetDetail.targetRemoveCancel.button';
  static const budgetKindCancelButton = 'budgetDetail.kindCancel.button';
  // Items end in .<NEEDS, WANTS or SAVINGS> and .<NONE, DAILY, WEEKLY or MONTHLY>.
  static const budgetKindOption = 'budgetDetail.kindOption.item';
  static const budgetNameInput = 'budgetDetail.name.input';
  static const budgetLimitInput = 'budgetDetail.limit.input';
  static const budgetDialogSaveButton = 'budgetDetail.dialogSave.button';
  static const budgetDetailProgressText = 'budgetDetail.progress.text';
  static const budgetDetailNeededText = 'budgetDetail.needed.text';
  static const budgetsNewButton = 'budgets.new.button';
  static const budgetFormBackButton = 'budgetForm.back.button';
  static const budgetFormNameInput = 'budgetForm.name.input';
  // Items end in .<NEEDS or WANTS> and .<NONE, DAILY, WEEKLY or MONTHLY>.
  static const budgetFormIconItem = 'budgetForm.icon.item';
  static const budgetFormKindItem = 'budgetForm.kind.item';
  static const budgetFormPeriodItem = 'budgetForm.period.item';
  static const budgetFormLimitInput = 'budgetForm.limit.input';
  static const budgetFormSaveButton = 'budgetForm.save.button';
  static const budgetFormErrorText = 'budgetForm.error.text';
  static const budgetsNewTargetButton = 'budgets.newTarget.button';
  static const targetBackButton = 'target.back.button';
  static const targetQuickInput = 'target.quick.input';
  static const targetQuickMicButton = 'target.quickMic.button';
  static const targetQuickFillButton = 'target.quickFill.button';
  static const targetQuickNoteText = 'target.quickNote.text';
  static const targetNameInput = 'target.name.input';
  static const targetAmountInput = 'target.amount.input';
  static const targetDayItem = 'target.day.item';
  static const targetDateButton = 'target.date.button';
  // Items end in .<account key>: the Pocket id, or the Wallet id.
  static const targetAccountItem = 'target.account.item';
  static const targetFirstInput = 'target.first.input';
  static const targetSaveButton = 'target.save.button';
  static const targetErrorText = 'target.error.text';
  static const targetEmptyText = 'target.empty.text';

  static const tabsLoadRetryButton = 'tabs.loadRetry.button';
  static const tabsBannerRetryButton = 'tabs.bannerRetry.button';
  // Items end in .<space id>.
  static const spaceItem = 'spaces.space.item';
  static const spaceNewButton = 'spaces.new.button';
  static const spaceNameInput = 'spaces.name.input';
  static const spaceCreateButton = 'spaces.create.button';
  static const spaceSampleButton = 'spaces.sample.button';
  static const spaceRemoveButton = 'space.remove.button';
  static const spaceSampleConfirmButton = 'spaces.sample_confirm.button';
  static const spaceSampleCancelButton = 'spaces.sample_cancel.button';
  static const spaceErrorText = 'spaces.error.text';
  static const spaceRetryButton = 'spaces.retry.button';
  static const spaceOverviewButton = 'spaces.overview.button';
  static const spaceBillsButton = 'spaces.bills.button';
  static const spaceCardsButton = 'spaces.cards.button';
  static const spaceSettingsButton = 'spaces.settings.button';
  static const activityFilterButton = 'activity.filter.button';
  static const activityChartButton = 'activity.chart.button';
  static const activityFoldButton = 'activity.chartFold.button';
  // Items end in .all, .expense, .income or .transfer.
  static const activityKindItem = 'activity.kind.item';
  static const activitySearchInput = 'activity.search.input';
  static const activityAccountButton = 'activity.account.button';
  static const activityAccountCloseButton = 'activity.accountClose.button';
  // Items end in .0 to .4.
  static const activitySliceItem = 'activity.slice.item';
  // Ends in .expense or .income.
  static const activityFlowItem = 'activity.flow.item';
  static const activityPeriodButton = 'activity.period.button';
  // Ends in .<ActivityPeriod>.
  static const activityPeriodItem = 'activity.period.item';
  static const activityChartRetryButton = 'activity.chartRetry.button';
  static const categoryCloseButton = 'category.close.button';
  static const categoryRetryButton = 'category.retry.button';
  static const categoryTotalText = 'category.total.text';
  static const categoryHiddenText = 'category.hidden.text';
  // Items end in .<category code> or .none.
  static const categoryPartItem = 'category.part.item';
  static const targetSlider = 'targets.save.slider';
  static const targetAddButton = 'targets.save.button';
  static const targetDetailButton = 'targets.detail.button';
  static const targetAddErrorText = 'targets.error.text';
  static const billsMonthPrevButton = 'bills.monthPrev.button';
  static const billsMonthNextButton = 'bills.monthNext.button';
  // Items end in .<yyyy-mm-dd>.
  static const billsDayItem = 'bills.day.item';
  static const billsDayText = 'bills.day.text';
  static const billsDayClearButton = 'bills.dayClear.button';
  static const billsDayEmptyText = 'bills.dayEmpty.text';
  // Ends in .month or .year.
  static const billsPeriodItem = 'bills.period.item';
  // Ends in .<yyyy-mm>.
  static const billsMonthItem = 'bills.month.item';
  static const billsViewButton = 'bills.view.button';
  static const billsDetailCloseButton = 'bills.detailClose.button';
  static const billsCardPayButton = 'bills.cardPay.button';
  static const billsCardDetailButton = 'bills.cardDetail.button';
  static const billsCardEditButton = 'bills.cardEdit.button';
  static const billsPayAction = 'bills.pay.item';
  // Ends in .<bill id>.
  static const billsPaidItem = 'bills.paid.item';
  static const billsAddButton = 'bills.add.button';
  static const billsUnpaidText = 'bills.unpaid.text';
  static const billsPaidText = 'bills.paid.text';
  static const billsEmptyAddButton = 'bills.emptyAdd.button';
  static const billsEmptyText = 'bills.empty.text';
  static const billsLoadErrorText = 'bills.loadError.text';
  static const billsRetryButton = 'bills.retry.button';
  static const billsMonthlyText = 'bills.monthly.text';
  static const billsEditAction = 'bills.edit.item';
  static const billsPauseAction = 'bills.pause.item';
  static const billsResumeAction = 'bills.resume.item';
  static const billsDeleteAction = 'bills.delete.item';
  static const billsDeleteConfirmButton = 'bills.deleteConfirm.button';
  static const billsDeleteCancelButton = 'bills.deleteCancel.button';
  static const billsMonthlyNoteText = 'bills.monthlyNote.text';
  // Items end in .<bill id>.
  static const billsItem = 'bills.row.item';
  static const billsPayAmountInput = 'bills.payAmount.input';
  static const billsPayUpdateSwitch = 'bills.payUpdate.switch';
  static const billsPayDateButton = 'bills.payDate.button';
  // Items end in .yyyy-MM-dd, .prev or .next.
  static const billsPayDayItem = 'bills.payDay.item';
  static const billsPaySaveButton = 'bills.paySave.button';
  static const billFormBackButton = 'billForm.back.button';
  static const billFormNameInput = 'billForm.name.input';
  static const billFormAmountInput = 'billForm.amount.input';
  static const billFormStartButton = 'billForm.start.button';
  // Items end in .yyyy-MM-dd, .prev or .next.
  static const billFormDayItem = 'billForm.day.item';
  static const billFormCycleButton = 'billForm.cycle.button';
  static const billFormWalletButton = 'billForm.wallet.button';
  static const billFormAllBudgetsButton = 'billForm.allBudgets.button';
  static const billFormAddBudgetButton = 'billForm.addBudget.button';
  static const billFormSaveButton = 'billForm.save.button';
  static const billFormErrorText = 'billForm.error.text';
  // Items end in .expense or .income.
  static const billFormKindItem = 'billForm.kind.item';
  // Items end in .weekly, .biweekly, .monthly, .quarterly or .yearly.
  static const billFormCycleItem = 'billForm.cycle.item';
  // Items end in .none or the Wallet id.
  static const billFormWalletItem = 'billForm.wallet.item';
  // Items end in .none or the Budget name.
  static const billFormBudgetItem = 'billForm.budget.item';

  static const wealthNetText = 'wealth.net.text';
  static const wealthWalletsText = 'wealth.wallets.text';
  static const wealthInvestmentsText = 'wealth.investments.text';
  static const wealthDebtsText = 'wealth.debts.text';
  static const wealthRateText = 'wealth.rate.text';
  static const wealthRateStaleText = 'wealth.rateStale.text';
  static const wealthErrorText = 'wealth.error.text';
  static const wealthRetryButton = 'wealth.retry.button';
  static const wealthBaseButton = 'wealth.base.button';
  static const wealthInvestmentsErrorText = 'wealth.investmentsError.text';
  static const wealthInvestmentsRetryButton = 'wealth.investmentsRetry.button';
  // Items end in .idr or .usd.
  static const wealthCurrencyItem = 'wealth.currency.item';
  static const wealthWalletItem = 'wealth.wallet.item';
  static const wealthEmptyAddButton = 'wealth.emptyAdd.button';
  // Items end in .<asset id>.
  static const wealthAssetsBackButton = 'wealthAssets.back.button';
  static const wealthAssetsAddButton = 'wealthAssets.add.button';
  static const wealthAssetsValueText = 'wealthAssets.value.text';
  static const wealthAssetsGainText = 'wealthAssets.gain.text';
  static const wealthAssetsRowItem = 'wealthAssets.row.item';
  static const wealthAssetsErrorText = 'wealthAssets.error.text';
  static const wealthAssetsRetryButton = 'wealthAssets.retry.button';
  static const wealthFormBackButton = 'wealthForm.back.button';
  static const wealthFormValueText = 'wealthForm.value.text';
  static const wealthFormCostText = 'wealthForm.cost.text';
  // Items end in .stock, .crypto, .fund, .gold, .deposit or .debt.
  static const wealthFormClassItem = 'wealthForm.class.item';
  // Items end in .idr or .usd.
  static const wealthFormCurrencyItem = 'wealthForm.currency.item';
  static const wealthFormNameInput = 'wealthForm.name.input';
  static const wealthFormSymbolInput = 'wealthForm.symbol.input';
  static const wealthFormQuantityInput = 'wealthForm.quantity.input';
  static const wealthFormBuyPriceInput = 'wealthForm.buyPrice.input';
  static const wealthFormNowPriceInput = 'wealthForm.nowPrice.input';
  static const wealthFormSaveButton = 'wealthForm.save.button';
  static const wealthFormMaturityItem = 'wealthForm.maturityDay.item';
  static const wealthFormMaturityButton = 'wealthForm.maturity.button';
  static const wealthFormInterestInput = 'wealthForm.interest.input';
  static const wealthFormNoteInput = 'wealthForm.note.input';
  static const wealthFormErrorText = 'wealthForm.error.text';
  static const wealthFormGoneText = 'wealthForm.gone.text';
  static const wealthFormArchiveButton = 'wealthForm.archive.button';
  static const wealthFormArchiveCancelButton =
      'wealthForm.archiveCancel.button';
  static const wealthFormArchiveConfirmButton =
      'wealthForm.archiveConfirm.button';

  // Member cards. Items end in .<card id>, .<colour index> or .<format>.
  static const cardsBackButton = 'cards.back.button';
  static const cardsAddButton = 'cards.add.button';
  static const cardsEmptyAddButton = 'cards.emptyAdd.button';
  static const cardsEmptyText = 'cards.empty.text';
  static const cardsLoadingIndicator = 'cards.loading.indicator';
  static const cardsErrorText = 'cards.error.text';
  static const cardsRetryButton = 'cards.retry.button';
  static const cardsOfflineText = 'cards.offline.text';
  static const cardsOfflineRetryButton = 'cards.offlineRetry.button';
  static const cardsCardItem = 'cards.card.item';
  static const cardDetailMenuButton = 'cardDetail.menu.button';
  static const cardDetailFavoriteItem = 'cardDetail.favorite.item';
  static const cardDetailEditButton = 'cardDetail.edit.button';
  static const cardDetailFullButton = 'cardDetail.full.button';
  static const cardDetailMoveUpItem = 'cardDetail.moveUp.item';
  static const cardDetailMoveDownItem = 'cardDetail.moveDown.item';
  static const cardDetailCopyButton = 'cardDetail.copy.button';
  static const cardDetailDeleteItem = 'cardDetail.delete.item';
  static const cardDetailDeleteConfirmButton =
      'cardDetail.deleteConfirm.button';
  static const cardDetailDeleteCancelButton = 'cardDetail.deleteCancel.button';
  static const cardDetailBarcodeImage = 'cardDetail.barcode.image';
  static const cardDetailNumberText = 'cardDetail.number.text';
  static const cardDetailCodeUnavailableText =
      'cardDetail.codeUnavailable.text';
  static const cardDetailHintText = 'cardDetail.hint.text';
  static const cardDetailBoughtButton = 'cardDetail.bought.button';
  static const cardDetailBoughtCloseButton = 'cardDetail.boughtClose.button';
  static const cardDetailDoneButton = 'cardDetail.done.button';
  static const cardCodeCloseButton = 'cardCode.close.button';
  static const cardCodeImage = 'cardCode.barcode.image';
  static const cardCodeNumberText = 'cardCode.number.text';
  static const cardCodeCopyButton = 'cardCode.copy.button';
  static const cardCodeHintText = 'cardCode.hint.text';
  static const cardFormCloseButton = 'cardForm.close.button';
  static const cardFormPreviewImage = 'cardForm.preview.image';
  static const cardFormColorItem = 'cardForm.color.item';
  static const cardFormNameInput = 'cardForm.name.input';
  static const cardFormNumberInput = 'cardForm.number.input';
  static const cardFormCategoryButton = 'cardForm.category.button';
  static const cardFormCategoryItem = 'cardForm.category.item';
  static const cardFormNoteInput = 'cardForm.note.input';
  static const cardFormFormatItem = 'cardForm.format.item';
  static const cardFormErrorText = 'cardForm.error.text';
  static const cardFormSaveButton = 'cardForm.save.button';
  static const tourCard = 'tour.card.container';
  static const tourNextButton = 'tour.next.button';
  static const tourRecordButton = 'tour.record.button';
  static const tourSkipButton = 'tour.skip.button';
  static const tourHintText = 'tour.hint.text';
  static const tourDoneHomeButton = 'tour.doneHome.button';
  // Items end in .wallets, .budgets or .bills.
  static const tourSummaryItem = 'tour.summary.item';
  static const tourMoreWalletButton = 'tour.moreWallet.button';
  static const tourMoreAssetsButton = 'tour.moreAssets.button';
  static const settingsTourButton = 'settings.tour.button';
  static const settingsExportButton = 'settings.export.button';

  // Wallet, asset details and swaps (ADR-0039)
  static const walletKindsButton = 'wallet.kinds.button';
  static const walletMenuButton = 'walletDetail.menu.button';
  static const walletTransferButton = 'walletDetail.transfer.button';
  static const walletHistoryButton = 'walletDetail.history.button';
  static const walletClassSwapButton = 'wallet.classSwap.button';
  static const classBackButton = 'assetClass.back.button';
  static const classSliceItem = 'assetClass.slice.item';
  static const classRowItem = 'assetClass.row.item';
  static const classSwapButton = 'assetClass.swap.button';
  static const classAddButton = 'assetClass.add.button';
  static const assetBackButton = 'assetDetail.back.button';
  static const assetValueText = 'assetDetail.value.text';
  static const assetEditButton = 'assetDetail.edit.button';
  static const assetSwapButton = 'assetDetail.swap.button';
  static const assetSellButton = 'assetDetail.sell.button';
  static const swapCloseButton = 'assetSwap.close.button';
  static const swapFromButton = 'assetSwap.from.button';
  static const swapToButton = 'assetSwap.to.button';
  static const swapFromItem = 'assetSwap.from.item';
  static const swapToItem = 'assetSwap.to.item';
  static const swapOutButton = 'assetSwap.amountOut.button';
  static const swapInButton = 'assetSwap.amountIn.button';
  static const swapTurnButton = 'assetSwap.turn.button';
  static const swapMarketButton = 'assetSwap.market.button';
  static const swapReviewButton = 'assetSwap.review.button';
  static const swapConfirmButton = 'assetSwap.confirm.button';
  static const swapWarningText = 'assetSwap.warning.text';
  static const swapKeyItem = 'assetSwap.key.item';

  // Home (ADR-0039)
  static const homeNetKindsButton = 'home.netKinds.button';
  static const homePeriodButton = 'home.period.button';
  static const homePeriodDay = 'home.periodDay';
  static const homePeriodPresetItem = 'home.periodPreset.item';
  static const homePeriodApplyButton = 'home.periodApply.button';
  static const homePeriodCloseButton = 'home.periodClose.button';
  static const homePeriodRetryButton = 'home.periodRetry.button';
  // Items end in .<budget key>.
  static const homeBudgetItem = 'home.budget.item';
  static const homeBudgetsCloseButton = 'home.budgetsClose.button';
  static const accountGoogleButton = 'account.google.button';
  static const accountErrorText = 'account.error.text';
  static const settingsConnectButton = 'settings.connect.button';
  static const settingsThemeButton = 'settings.theme.button';
  static const settingsThemeItem = 'settings.theme.item';
  static const settingsThemeCloseButton = 'settings.themeClose.button';
  static const moneyKeysDoneButton = 'moneyKeys.done.button';
  static const setupItemDayItem = 'setup.itemDay.item';
  static const budgetFormArchiveButton = 'budgetForm.archive.button';
  static const sheetPullButton = 'sheet.pull.button';
  static const moneyKeysItem = 'moneyKeys.key.item';
  static const moneyKeysSumText = 'moneyKeys.sum.text';
  static const setupPocketRestText = 'setup.pocketRest.text';
  static const setupBudgetPartItem = 'setup.budgetPart.item';
  static const budgetFormCategoryButton = 'budgetForm.category.button';
  static const budgetFormCategoryItem = 'budgetForm.category.item';
  static const targetRemoveButton = 'target.remove.button';
  static const wealthFormSuggestItem = 'wealthForm.suggest.item';
  static const wealthFormDetectedText = 'wealthForm.detected.text';
  static const wealthFormFollowToggle = 'wealthForm.follow.toggle';
  static const wealthFormGainText = 'wealthForm.gain.text';
  static const billsFoundItem = 'bills.found.item';
  static const billsFoundWaveButton = 'bills.foundWave.button';
  static const billFormSuggestItem = 'billForm.suggest.item';
  static const billFormDetectedText = 'billForm.detected.text';
  static const wealthFormNoteButton = 'wealthForm.note.button';
  static const targetQuickButton = 'target.quick.button';
  static const targetDateItem = 'target.date.item';
  static const billFormCategoryItem = 'billForm.category.item';
  static const billFormAllCategoriesButton = 'billForm.allCategories.button';
  static const billFormNoteButton = 'billForm.note.button';
  static const billFormNoteInput = 'billForm.note.input';
  static const billsFoundAddButton = 'bills.foundAdd.button';
  static const billsChangedItem = 'bills.changed.item';
  static const billsChangedUpdateButton = 'bills.changedUpdate.button';
  static const billsChangedIgnoreButton = 'bills.changedIgnore.button';
  static const billsCalendarButton = 'bills.calendar.button';
}

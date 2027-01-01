// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'serializers.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

Serializers _$serializers = (Serializers().toBuilder()
      ..add($ReportExcluded.serializer)
      ..add(Account.serializer)
      ..add(AccountAdjust.serializer)
      ..add(AccountBalance.serializer)
      ..add(AccountCell.serializer)
      ..add(AccountCreate.serializer)
      ..add(AccountGroup.serializer)
      ..add(AccountList.serializer)
      ..add(AccountTransferCreate.serializer)
      ..add(AccountType.serializer)
      ..add(AccountUpdate.serializer)
      ..add(AllocationCreate.serializer)
      ..add(AllocationLine.serializer)
      ..add(AllocationShortfall.serializer)
      ..add(AllocationShortfallBasisEnum.serializer)
      ..add(AllocationShortfalls.serializer)
      ..add(Asset.serializer)
      ..add(AssetClass.serializer)
      ..add(AssetCreate.serializer)
      ..add(AssetGroup.serializer)
      ..add(AssetList.serializer)
      ..add(AssetSale.serializer)
      ..add(AssetSell.serializer)
      ..add(AssetSwap.serializer)
      ..add(AssetSwapResult.serializer)
      ..add(AssetUpdate.serializer)
      ..add(BudgetEnvelope.serializer)
      ..add(BudgetPeriod.serializer)
      ..add(BudgetProjection.serializer)
      ..add(BudgetWindow.serializer)
      ..add(Catalog.serializer)
      ..add(CatalogCategory.serializer)
      ..add(CatalogCategoryTypeEnum.serializer)
      ..add(CatalogInstitution.serializer)
      ..add(CellBalance.serializer)
      ..add(Currency.serializer)
      ..add(CurrentBudget.serializer)
      ..add(DeleteAccountRequest.serializer)
      ..add(Envelope.serializer)
      ..add(EnvelopeCell.serializer)
      ..add(EnvelopeCreate.serializer)
      ..add(EnvelopeKind.serializer)
      ..add(EnvelopeList.serializer)
      ..add(EnvelopeTransferCreate.serializer)
      ..add(EnvelopeUpdate.serializer)
      ..add(ExpenseCreate.serializer)
      ..add(FieldError.serializer)
      ..add(FxLatest.serializer)
      ..add(FxLatestBase_Enum.serializer)
      ..add(FxLatestQuoteEnum.serializer)
      ..add(FxRef.serializer)
      ..add(FxTransferCreate.serializer)
      ..add(GoalPart.serializer)
      ..add(GoogleRequest.serializer)
      ..add(HealthStatus.serializer)
      ..add(HealthStatusStatusEnum.serializer)
      ..add(IncomeCreate.serializer)
      ..add(IncomePeriod.serializer)
      ..add(IncomePeriodFrequencyEnum.serializer)
      ..add(Journal.serializer)
      ..add(JournalAmend.serializer)
      ..add(JournalDetail.serializer)
      ..add(JournalDetailTypeEnum.serializer)
      ..add(JournalList.serializer)
      ..add(JournalListItem.serializer)
      ..add(JournalListItemTypeEnum.serializer)
      ..add(JournalPosting.serializer)
      ..add(JournalResult.serializer)
      ..add(JournalResultBalances.serializer)
      ..add(JournalResultWarningsEnum.serializer)
      ..add(JournalTypeEnum.serializer)
      ..add(JournalUpdate.serializer)
      ..add(LastAllocation.serializer)
      ..add(LoginRequest.serializer)
      ..add(MarketPrice.serializer)
      ..add(Me.serializer)
      ..add(MeBaseCurrencyEnum.serializer)
      ..add(MeIncomeFrequencyEnum.serializer)
      ..add(MeLocaleEnum.serializer)
      ..add(MeRoleEnum.serializer)
      ..add(MeUpdate.serializer)
      ..add(MeUpdateIncomeFrequencyEnum.serializer)
      ..add(MeUpdateLocaleEnum.serializer)
      ..add(MemberCard.serializer)
      ..add(MemberCardCategory.serializer)
      ..add(MemberCardCreate.serializer)
      ..add(MemberCardFormat.serializer)
      ..add(MemberCardList.serializer)
      ..add(MemberCardUpdate.serializer)
      ..add(Money.serializer)
      ..add(OnboardingAccount.serializer)
      ..add(OnboardingAllocation.serializer)
      ..add(OnboardingComplete.serializer)
      ..add(OnboardingEnvelope.serializer)
      ..add(OnboardingProfile.serializer)
      ..add(OnboardingProfileIncomeFrequencyEnum.serializer)
      ..add(OnboardingProfileLocaleEnum.serializer)
      ..add(OnboardingRecurringItem.serializer)
      ..add(OnboardingRef.serializer)
      ..add(OnboardingResult.serializer)
      ..add(OverspentCell.serializer)
      ..add(PasswordChangeRequest.serializer)
      ..add(PasswordForgotRequest.serializer)
      ..add(PasswordResetRequest.serializer)
      ..add(Problem.serializer)
      ..add(Ratio.serializer)
      ..add(ReconcileResult.serializer)
      ..add(RecurringCycle.serializer)
      ..add(RecurringItem.serializer)
      ..add(RecurringItemCreate.serializer)
      ..add(RecurringItemList.serializer)
      ..add(RecurringItemUpdate.serializer)
      ..add(RecurringKind.serializer)
      ..add(RecurringSettle.serializer)
      ..add(RefreshRequest.serializer)
      ..add(RegisterRequest.serializer)
      ..add(ReportCashflow.serializer)
      ..add(ReportCashflowGranularityEnum.serializer)
      ..add(ReportCashflowPoint.serializer)
      ..add(ReportCategories.serializer)
      ..add(ReportCategory.serializer)
      ..add(ReportPeriod.serializer)
      ..add(ReportRatio.serializer)
      ..add(ReportRatioKind.serializer)
      ..add(ReportRatioKindKindEnum.serializer)
      ..add(ReportStreak.serializer)
      ..add(ReportSummary.serializer)
      ..add(Session.serializer)
      ..add(Space.serializer)
      ..add(SpaceCreate.serializer)
      ..add(SpaceList.serializer)
      ..add(SpaceSwitchRequest.serializer)
      ..add(TransferResult.serializer)
      ..add(TransferResultBalances.serializer)
      ..add(TransferResultWarningsEnum.serializer)
      ..add(WealthAllocation.serializer)
      ..add(WealthAsset.serializer)
      ..add(WealthFx.serializer)
      ..add(WealthPnl.serializer)
      ..add(WealthSummary.serializer)
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(Account)]),
          () => ListBuilder<Account>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AccountCell)]),
          () => ListBuilder<AccountCell>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(Account)]),
          () => ListBuilder<Account>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(Money)]),
          () => ListBuilder<Money>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AccountBalance)]),
          () => ListBuilder<AccountBalance>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(CellBalance)]),
          () => ListBuilder<CellBalance>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AccountGroup)]),
          () => ListBuilder<AccountGroup>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(Money)]),
          () => ListBuilder<Money>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AllocationLine)]),
          () => ListBuilder<AllocationLine>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AllocationLine)]),
          () => ListBuilder<AllocationLine>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AllocationLine)]),
          () => ListBuilder<AllocationLine>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(AllocationShortfall)]),
          () => ListBuilder<AllocationShortfall>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(Asset)]),
          () => ListBuilder<Asset>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(AssetGroup)]),
          () => ListBuilder<AssetGroup>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(BudgetEnvelope)]),
          () => ListBuilder<BudgetEnvelope>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(CatalogInstitution)]),
          () => ListBuilder<CatalogInstitution>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(CatalogCategory)]),
          () => ListBuilder<CatalogCategory>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(Currency)]),
          () => ListBuilder<Currency>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(Date)]),
          () => ListBuilder<Date>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(Envelope)]),
          () => ListBuilder<Envelope>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(FieldError)]),
          () => ListBuilder<FieldError>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(GoalPart)]),
          () => ListBuilder<GoalPart>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(GoalPart)]),
          () => ListBuilder<GoalPart>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(GoalPart)]),
          () => ListBuilder<GoalPart>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(GoalPart)]),
          () => ListBuilder<GoalPart>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(EnvelopeCell)]),
          () => ListBuilder<EnvelopeCell>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(JournalListItem)]),
          () => ListBuilder<JournalListItem>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(JournalPosting)]),
          () => ListBuilder<JournalPosting>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(JournalPosting)]),
          () => ListBuilder<JournalPosting>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(JournalPosting)]),
          () => ListBuilder<JournalPosting>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(JournalResultWarningsEnum)]),
          () => ListBuilder<JournalResultWarningsEnum>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(MemberCard)]),
          () => ListBuilder<MemberCard>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(OnboardingAccount)]),
          () => ListBuilder<OnboardingAccount>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(OnboardingEnvelope)]),
          () => ListBuilder<OnboardingEnvelope>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(OnboardingAllocation)]),
          () => ListBuilder<OnboardingAllocation>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(JsonObject)]),
          () => ListBuilder<JsonObject>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(OnboardingRecurringItem)]),
          () => ListBuilder<OnboardingRecurringItem>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(OnboardingRef)]),
          () => ListBuilder<OnboardingRef>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(OnboardingRef)]),
          () => ListBuilder<OnboardingRef>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(OverspentCell)]),
          () => ListBuilder<OverspentCell>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(RecurringItem)]),
          () => ListBuilder<RecurringItem>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(ReportCashflowPoint)]),
          () => ListBuilder<ReportCashflowPoint>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(ReportCategory)]),
          () => ListBuilder<ReportCategory>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(ReportRatioKind)]),
          () => ListBuilder<ReportRatioKind>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(Space)]),
          () => ListBuilder<Space>())
      ..addBuilderFactory(
          const FullType(
              BuiltList, const [const FullType(TransferResultWarningsEnum)]),
          () => ListBuilder<TransferResultWarningsEnum>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(WealthAllocation)]),
          () => ListBuilder<WealthAllocation>())
      ..addBuilderFactory(
          const FullType(BuiltList, const [const FullType(WealthAsset)]),
          () => ListBuilder<WealthAsset>())
      ..addBuilderFactory(
          const FullType(BuiltMap, const [
            const FullType(String),
            const FullType(BuiltList, const [const FullType(String)])
          ]),
          () => MapBuilder<String, BuiltList<String>>()))
    .build();

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

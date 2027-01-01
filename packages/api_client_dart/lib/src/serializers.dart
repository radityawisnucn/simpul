//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_import

import 'package:one_of_serializer/any_of_serializer.dart';
import 'package:one_of_serializer/one_of_serializer.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:built_value/standard_json_plugin.dart';
import 'package:built_value/iso_8601_date_time_serializer.dart';
import 'package:simpul_api/src/date_serializer.dart';
import 'package:simpul_api/src/model/date.dart';

import 'package:simpul_api/src/model/account.dart';
import 'package:simpul_api/src/model/account_adjust.dart';
import 'package:simpul_api/src/model/account_balance.dart';
import 'package:simpul_api/src/model/account_cell.dart';
import 'package:simpul_api/src/model/account_create.dart';
import 'package:simpul_api/src/model/account_group.dart';
import 'package:simpul_api/src/model/account_list.dart';
import 'package:simpul_api/src/model/account_transfer_create.dart';
import 'package:simpul_api/src/model/account_type.dart';
import 'package:simpul_api/src/model/account_update.dart';
import 'package:simpul_api/src/model/allocation_create.dart';
import 'package:simpul_api/src/model/allocation_line.dart';
import 'package:simpul_api/src/model/allocation_shortfall.dart';
import 'package:simpul_api/src/model/allocation_shortfalls.dart';
import 'package:simpul_api/src/model/asset.dart';
import 'package:simpul_api/src/model/asset_class.dart';
import 'package:simpul_api/src/model/asset_create.dart';
import 'package:simpul_api/src/model/asset_group.dart';
import 'package:simpul_api/src/model/asset_list.dart';
import 'package:simpul_api/src/model/asset_sale.dart';
import 'package:simpul_api/src/model/asset_sell.dart';
import 'package:simpul_api/src/model/asset_swap.dart';
import 'package:simpul_api/src/model/asset_swap_result.dart';
import 'package:simpul_api/src/model/asset_update.dart';
import 'package:simpul_api/src/model/budget_envelope.dart';
import 'package:simpul_api/src/model/budget_period.dart';
import 'package:simpul_api/src/model/budget_projection.dart';
import 'package:simpul_api/src/model/budget_window.dart';
import 'package:simpul_api/src/model/catalog.dart';
import 'package:simpul_api/src/model/catalog_category.dart';
import 'package:simpul_api/src/model/catalog_institution.dart';
import 'package:simpul_api/src/model/cell_balance.dart';
import 'package:simpul_api/src/model/currency.dart';
import 'package:simpul_api/src/model/current_budget.dart';
import 'package:simpul_api/src/model/delete_account_request.dart';
import 'package:simpul_api/src/model/envelope.dart';
import 'package:simpul_api/src/model/envelope_cell.dart';
import 'package:simpul_api/src/model/envelope_create.dart';
import 'package:simpul_api/src/model/envelope_kind.dart';
import 'package:simpul_api/src/model/envelope_list.dart';
import 'package:simpul_api/src/model/envelope_transfer_create.dart';
import 'package:simpul_api/src/model/envelope_update.dart';
import 'package:simpul_api/src/model/expense_create.dart';
import 'package:simpul_api/src/model/field_error.dart';
import 'package:simpul_api/src/model/fx_latest.dart';
import 'package:simpul_api/src/model/fx_ref.dart';
import 'package:simpul_api/src/model/fx_transfer_create.dart';
import 'package:simpul_api/src/model/goal_part.dart';
import 'package:simpul_api/src/model/google_request.dart';
import 'package:simpul_api/src/model/health_status.dart';
import 'package:simpul_api/src/model/income_create.dart';
import 'package:simpul_api/src/model/income_period.dart';
import 'package:simpul_api/src/model/journal.dart';
import 'package:simpul_api/src/model/journal_amend.dart';
import 'package:simpul_api/src/model/journal_detail.dart';
import 'package:simpul_api/src/model/journal_list.dart';
import 'package:simpul_api/src/model/journal_list_item.dart';
import 'package:simpul_api/src/model/journal_posting.dart';
import 'package:simpul_api/src/model/journal_result.dart';
import 'package:simpul_api/src/model/journal_result_balances.dart';
import 'package:simpul_api/src/model/journal_update.dart';
import 'package:simpul_api/src/model/last_allocation.dart';
import 'package:simpul_api/src/model/login_request.dart';
import 'package:simpul_api/src/model/market_price.dart';
import 'package:simpul_api/src/model/me.dart';
import 'package:simpul_api/src/model/me_update.dart';
import 'package:simpul_api/src/model/member_card.dart';
import 'package:simpul_api/src/model/member_card_category.dart';
import 'package:simpul_api/src/model/member_card_create.dart';
import 'package:simpul_api/src/model/member_card_format.dart';
import 'package:simpul_api/src/model/member_card_list.dart';
import 'package:simpul_api/src/model/member_card_update.dart';
import 'package:simpul_api/src/model/money.dart';
import 'package:simpul_api/src/model/onboarding_account.dart';
import 'package:simpul_api/src/model/onboarding_allocation.dart';
import 'package:simpul_api/src/model/onboarding_complete.dart';
import 'package:simpul_api/src/model/onboarding_envelope.dart';
import 'package:simpul_api/src/model/onboarding_profile.dart';
import 'package:simpul_api/src/model/onboarding_recurring_item.dart';
import 'package:simpul_api/src/model/onboarding_ref.dart';
import 'package:simpul_api/src/model/onboarding_result.dart';
import 'package:simpul_api/src/model/overspent_cell.dart';
import 'package:simpul_api/src/model/password_change_request.dart';
import 'package:simpul_api/src/model/password_forgot_request.dart';
import 'package:simpul_api/src/model/password_reset_request.dart';
import 'package:simpul_api/src/model/problem.dart';
import 'package:simpul_api/src/model/ratio.dart';
import 'package:simpul_api/src/model/reconcile_result.dart';
import 'package:simpul_api/src/model/recurring_cycle.dart';
import 'package:simpul_api/src/model/recurring_item.dart';
import 'package:simpul_api/src/model/recurring_item_create.dart';
import 'package:simpul_api/src/model/recurring_item_list.dart';
import 'package:simpul_api/src/model/recurring_item_update.dart';
import 'package:simpul_api/src/model/recurring_kind.dart';
import 'package:simpul_api/src/model/recurring_settle.dart';
import 'package:simpul_api/src/model/refresh_request.dart';
import 'package:simpul_api/src/model/register_request.dart';
import 'package:simpul_api/src/model/report_cashflow.dart';
import 'package:simpul_api/src/model/report_cashflow_point.dart';
import 'package:simpul_api/src/model/report_categories.dart';
import 'package:simpul_api/src/model/report_category.dart';
import 'package:simpul_api/src/model/report_excluded.dart';
import 'package:simpul_api/src/model/report_period.dart';
import 'package:simpul_api/src/model/report_ratio.dart';
import 'package:simpul_api/src/model/report_ratio_kind.dart';
import 'package:simpul_api/src/model/report_streak.dart';
import 'package:simpul_api/src/model/report_summary.dart';
import 'package:simpul_api/src/model/session.dart';
import 'package:simpul_api/src/model/space.dart';
import 'package:simpul_api/src/model/space_create.dart';
import 'package:simpul_api/src/model/space_list.dart';
import 'package:simpul_api/src/model/space_switch_request.dart';
import 'package:simpul_api/src/model/transfer_result.dart';
import 'package:simpul_api/src/model/transfer_result_balances.dart';
import 'package:simpul_api/src/model/wealth_allocation.dart';
import 'package:simpul_api/src/model/wealth_asset.dart';
import 'package:simpul_api/src/model/wealth_fx.dart';
import 'package:simpul_api/src/model/wealth_pnl.dart';
import 'package:simpul_api/src/model/wealth_summary.dart';

part 'serializers.g.dart';

@SerializersFor([
  Account,
  AccountAdjust,
  AccountBalance,
  AccountCell,
  AccountCreate,
  AccountGroup,
  AccountList,
  AccountTransferCreate,
  AccountType,
  AccountUpdate,
  AllocationCreate,
  AllocationLine,
  AllocationShortfall,
  AllocationShortfalls,
  Asset,
  AssetClass,
  AssetCreate,
  AssetGroup,
  AssetList,
  AssetSale,
  AssetSell,
  AssetSwap,
  AssetSwapResult,
  AssetUpdate,
  BudgetEnvelope,
  BudgetPeriod,
  BudgetProjection,
  BudgetWindow,
  Catalog,
  CatalogCategory,
  CatalogInstitution,
  CellBalance,
  Currency,
  CurrentBudget,
  DeleteAccountRequest,
  Envelope,
  EnvelopeCell,
  EnvelopeCreate,
  EnvelopeKind,
  EnvelopeList,
  EnvelopeTransferCreate,
  EnvelopeUpdate,
  ExpenseCreate,
  FieldError,
  FxLatest,
  FxRef,
  FxTransferCreate,
  GoalPart,
  GoogleRequest,
  HealthStatus,
  IncomeCreate,
  IncomePeriod,
  Journal,
  JournalAmend,
  JournalDetail,
  JournalList,
  JournalListItem,
  JournalPosting,
  JournalResult,
  JournalResultBalances,
  JournalUpdate,
  LastAllocation,
  LoginRequest,
  MarketPrice,
  Me,
  MeUpdate,
  MemberCard,
  MemberCardCategory,
  MemberCardCreate,
  MemberCardFormat,
  MemberCardList,
  MemberCardUpdate,
  Money,
  OnboardingAccount,
  OnboardingAllocation,
  OnboardingComplete,
  OnboardingEnvelope,
  OnboardingProfile,
  OnboardingRecurringItem,
  OnboardingRef,
  OnboardingResult,
  OverspentCell,
  PasswordChangeRequest,
  PasswordForgotRequest,
  PasswordResetRequest,
  Problem,
  Ratio,
  ReconcileResult,
  RecurringCycle,
  RecurringItem,
  RecurringItemCreate,
  RecurringItemList,
  RecurringItemUpdate,
  RecurringKind,
  RecurringSettle,
  RefreshRequest,
  RegisterRequest,
  ReportCashflow,
  ReportCashflowPoint,
  ReportCategories,
  ReportCategory,
  ReportExcluded,$ReportExcluded,
  ReportPeriod,
  ReportRatio,
  ReportRatioKind,
  ReportStreak,
  ReportSummary,
  Session,
  Space,
  SpaceCreate,
  SpaceList,
  SpaceSwitchRequest,
  TransferResult,
  TransferResultBalances,
  WealthAllocation,
  WealthAsset,
  WealthFx,
  WealthPnl,
  WealthSummary,
])
Serializers serializers = (_$serializers.toBuilder()
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(OnboardingRef)]),
        () => ListBuilder<OnboardingRef>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(BudgetEnvelope)]),
        () => ListBuilder<BudgetEnvelope>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(AssetGroup)]),
        () => ListBuilder<AssetGroup>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(ReportCashflowPoint)]),
        () => ListBuilder<ReportCashflowPoint>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(AccountGroup)]),
        () => ListBuilder<AccountGroup>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(OnboardingAccount)]),
        () => ListBuilder<OnboardingAccount>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(WealthAllocation)]),
        () => ListBuilder<WealthAllocation>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(WealthAsset)]),
        () => ListBuilder<WealthAsset>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(JournalPosting)]),
        () => ListBuilder<JournalPosting>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(AllocationShortfall)]),
        () => ListBuilder<AllocationShortfall>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(MemberCard)]),
        () => ListBuilder<MemberCard>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(EnvelopeCell)]),
        () => ListBuilder<EnvelopeCell>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(AccountCell)]),
        () => ListBuilder<AccountCell>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Money)]),
        () => ListBuilder<Money>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(OnboardingRecurringItem)]),
        () => ListBuilder<OnboardingRecurringItem>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(OverspentCell)]),
        () => ListBuilder<OverspentCell>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(ReportRatioKind)]),
        () => ListBuilder<ReportRatioKind>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(CellBalance)]),
        () => ListBuilder<CellBalance>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(OnboardingEnvelope)]),
        () => ListBuilder<OnboardingEnvelope>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(ReportCategory)]),
        () => ListBuilder<ReportCategory>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(FieldError)]),
        () => ListBuilder<FieldError>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(CatalogInstitution)]),
        () => ListBuilder<CatalogInstitution>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Currency)]),
        () => ListBuilder<Currency>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(CatalogCategory)]),
        () => ListBuilder<CatalogCategory>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(JsonObject)]),
        () => ListBuilder<JsonObject>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltMap, [FullType(String), FullType(BuiltList, [FullType(String)])]),
        () => MapBuilder<String, BuiltList<String>>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Account)]),
        () => ListBuilder<Account>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Asset)]),
        () => ListBuilder<Asset>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Envelope)]),
        () => ListBuilder<Envelope>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(JournalListItem)]),
        () => ListBuilder<JournalListItem>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(RecurringItem)]),
        () => ListBuilder<RecurringItem>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Date)]),
        () => ListBuilder<Date>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(AllocationLine)]),
        () => ListBuilder<AllocationLine>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(String)]),
        () => ListBuilder<String>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Space)]),
        () => ListBuilder<Space>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(GoalPart)]),
        () => ListBuilder<GoalPart>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(AccountBalance)]),
        () => ListBuilder<AccountBalance>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(OnboardingAllocation)]),
        () => ListBuilder<OnboardingAllocation>(),
      )
      ..add(ReportExcluded.serializer)
      ..add(const OneOfSerializer())
      ..add(const AnyOfSerializer())
      ..add(const DateSerializer())
      ..add(Iso8601DateTimeSerializer())
    ).build();

Serializers standardSerializers =
    (serializers.toBuilder()..addPlugin(StandardJsonPlugin())).build();

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_categories.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ReportCategories extends ReportCategories {
  @override
  final int totalMinor;
  @override
  final Currency currency;
  @override
  final Date from;
  @override
  final Date to;
  @override
  final BuiltList<ReportCategory> items;
  @override
  final bool approximated;
  @override
  final bool foreignCurrencyExcluded;
  @override
  final int excludedJournalCount;

  factory _$ReportCategories(
          [void Function(ReportCategoriesBuilder)? updates]) =>
      (ReportCategoriesBuilder()..update(updates))._build();

  _$ReportCategories._(
      {required this.totalMinor,
      required this.currency,
      required this.from,
      required this.to,
      required this.items,
      required this.approximated,
      required this.foreignCurrencyExcluded,
      required this.excludedJournalCount})
      : super._();
  @override
  ReportCategories rebuild(void Function(ReportCategoriesBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ReportCategoriesBuilder toBuilder() =>
      ReportCategoriesBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReportCategories &&
        totalMinor == other.totalMinor &&
        currency == other.currency &&
        from == other.from &&
        to == other.to &&
        items == other.items &&
        approximated == other.approximated &&
        foreignCurrencyExcluded == other.foreignCurrencyExcluded &&
        excludedJournalCount == other.excludedJournalCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, totalMinor.hashCode);
    _$hash = $jc(_$hash, currency.hashCode);
    _$hash = $jc(_$hash, from.hashCode);
    _$hash = $jc(_$hash, to.hashCode);
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, approximated.hashCode);
    _$hash = $jc(_$hash, foreignCurrencyExcluded.hashCode);
    _$hash = $jc(_$hash, excludedJournalCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ReportCategories')
          ..add('totalMinor', totalMinor)
          ..add('currency', currency)
          ..add('from', from)
          ..add('to', to)
          ..add('items', items)
          ..add('approximated', approximated)
          ..add('foreignCurrencyExcluded', foreignCurrencyExcluded)
          ..add('excludedJournalCount', excludedJournalCount))
        .toString();
  }
}

class ReportCategoriesBuilder
    implements
        Builder<ReportCategories, ReportCategoriesBuilder>,
        ReportExcludedBuilder {
  _$ReportCategories? _$v;

  int? _totalMinor;
  int? get totalMinor => _$this._totalMinor;
  set totalMinor(covariant int? totalMinor) => _$this._totalMinor = totalMinor;

  Currency? _currency;
  Currency? get currency => _$this._currency;
  set currency(covariant Currency? currency) => _$this._currency = currency;

  Date? _from;
  Date? get from => _$this._from;
  set from(covariant Date? from) => _$this._from = from;

  Date? _to;
  Date? get to => _$this._to;
  set to(covariant Date? to) => _$this._to = to;

  ListBuilder<ReportCategory>? _items;
  ListBuilder<ReportCategory> get items =>
      _$this._items ??= ListBuilder<ReportCategory>();
  set items(covariant ListBuilder<ReportCategory>? items) =>
      _$this._items = items;

  bool? _approximated;
  bool? get approximated => _$this._approximated;
  set approximated(covariant bool? approximated) =>
      _$this._approximated = approximated;

  bool? _foreignCurrencyExcluded;
  bool? get foreignCurrencyExcluded => _$this._foreignCurrencyExcluded;
  set foreignCurrencyExcluded(covariant bool? foreignCurrencyExcluded) =>
      _$this._foreignCurrencyExcluded = foreignCurrencyExcluded;

  int? _excludedJournalCount;
  int? get excludedJournalCount => _$this._excludedJournalCount;
  set excludedJournalCount(covariant int? excludedJournalCount) =>
      _$this._excludedJournalCount = excludedJournalCount;

  ReportCategoriesBuilder() {
    ReportCategories._defaults(this);
  }

  ReportCategoriesBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _totalMinor = $v.totalMinor;
      _currency = $v.currency;
      _from = $v.from;
      _to = $v.to;
      _items = $v.items.toBuilder();
      _approximated = $v.approximated;
      _foreignCurrencyExcluded = $v.foreignCurrencyExcluded;
      _excludedJournalCount = $v.excludedJournalCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(covariant ReportCategories other) {
    _$v = other as _$ReportCategories;
  }

  @override
  void update(void Function(ReportCategoriesBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ReportCategories build() => _build();

  _$ReportCategories _build() {
    _$ReportCategories _$result;
    try {
      _$result = _$v ??
          _$ReportCategories._(
            totalMinor: BuiltValueNullFieldError.checkNotNull(
                totalMinor, r'ReportCategories', 'totalMinor'),
            currency: BuiltValueNullFieldError.checkNotNull(
                currency, r'ReportCategories', 'currency'),
            from: BuiltValueNullFieldError.checkNotNull(
                from, r'ReportCategories', 'from'),
            to: BuiltValueNullFieldError.checkNotNull(
                to, r'ReportCategories', 'to'),
            items: items.build(),
            approximated: BuiltValueNullFieldError.checkNotNull(
                approximated, r'ReportCategories', 'approximated'),
            foreignCurrencyExcluded: BuiltValueNullFieldError.checkNotNull(
                foreignCurrencyExcluded,
                r'ReportCategories',
                'foreignCurrencyExcluded'),
            excludedJournalCount: BuiltValueNullFieldError.checkNotNull(
                excludedJournalCount,
                r'ReportCategories',
                'excludedJournalCount'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ReportCategories', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

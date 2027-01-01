// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Account extends Account {
  @override
  final String id;
  @override
  final String? parentAccountId;
  @override
  final String name;
  @override
  final AccountType type;
  @override
  final String? institutionCode;
  @override
  final String institutionName;
  @override
  final Currency currency;
  @override
  final bool isBudgeted;
  @override
  final Money balance;
  @override
  final String color;
  @override
  final String? cardDesign;
  @override
  final int sortOrder;
  @override
  final bool isArchived;
  @override
  final int version;
  @override
  final DateTime createdAt;
  @override
  final BuiltList<Account>? pockets;
  @override
  final BuiltList<AccountCell>? cells;

  factory _$Account([void Function(AccountBuilder)? updates]) =>
      (AccountBuilder()..update(updates))._build();

  _$Account._(
      {required this.id,
      this.parentAccountId,
      required this.name,
      required this.type,
      this.institutionCode,
      required this.institutionName,
      required this.currency,
      required this.isBudgeted,
      required this.balance,
      required this.color,
      this.cardDesign,
      required this.sortOrder,
      required this.isArchived,
      required this.version,
      required this.createdAt,
      this.pockets,
      this.cells})
      : super._();
  @override
  Account rebuild(void Function(AccountBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AccountBuilder toBuilder() => AccountBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Account &&
        id == other.id &&
        parentAccountId == other.parentAccountId &&
        name == other.name &&
        type == other.type &&
        institutionCode == other.institutionCode &&
        institutionName == other.institutionName &&
        currency == other.currency &&
        isBudgeted == other.isBudgeted &&
        balance == other.balance &&
        color == other.color &&
        cardDesign == other.cardDesign &&
        sortOrder == other.sortOrder &&
        isArchived == other.isArchived &&
        version == other.version &&
        createdAt == other.createdAt &&
        pockets == other.pockets &&
        cells == other.cells;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, parentAccountId.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, institutionCode.hashCode);
    _$hash = $jc(_$hash, institutionName.hashCode);
    _$hash = $jc(_$hash, currency.hashCode);
    _$hash = $jc(_$hash, isBudgeted.hashCode);
    _$hash = $jc(_$hash, balance.hashCode);
    _$hash = $jc(_$hash, color.hashCode);
    _$hash = $jc(_$hash, cardDesign.hashCode);
    _$hash = $jc(_$hash, sortOrder.hashCode);
    _$hash = $jc(_$hash, isArchived.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, pockets.hashCode);
    _$hash = $jc(_$hash, cells.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Account')
          ..add('id', id)
          ..add('parentAccountId', parentAccountId)
          ..add('name', name)
          ..add('type', type)
          ..add('institutionCode', institutionCode)
          ..add('institutionName', institutionName)
          ..add('currency', currency)
          ..add('isBudgeted', isBudgeted)
          ..add('balance', balance)
          ..add('color', color)
          ..add('cardDesign', cardDesign)
          ..add('sortOrder', sortOrder)
          ..add('isArchived', isArchived)
          ..add('version', version)
          ..add('createdAt', createdAt)
          ..add('pockets', pockets)
          ..add('cells', cells))
        .toString();
  }
}

class AccountBuilder implements Builder<Account, AccountBuilder> {
  _$Account? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _parentAccountId;
  String? get parentAccountId => _$this._parentAccountId;
  set parentAccountId(String? parentAccountId) =>
      _$this._parentAccountId = parentAccountId;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  AccountType? _type;
  AccountType? get type => _$this._type;
  set type(AccountType? type) => _$this._type = type;

  String? _institutionCode;
  String? get institutionCode => _$this._institutionCode;
  set institutionCode(String? institutionCode) =>
      _$this._institutionCode = institutionCode;

  String? _institutionName;
  String? get institutionName => _$this._institutionName;
  set institutionName(String? institutionName) =>
      _$this._institutionName = institutionName;

  Currency? _currency;
  Currency? get currency => _$this._currency;
  set currency(Currency? currency) => _$this._currency = currency;

  bool? _isBudgeted;
  bool? get isBudgeted => _$this._isBudgeted;
  set isBudgeted(bool? isBudgeted) => _$this._isBudgeted = isBudgeted;

  MoneyBuilder? _balance;
  MoneyBuilder get balance => _$this._balance ??= MoneyBuilder();
  set balance(MoneyBuilder? balance) => _$this._balance = balance;

  String? _color;
  String? get color => _$this._color;
  set color(String? color) => _$this._color = color;

  String? _cardDesign;
  String? get cardDesign => _$this._cardDesign;
  set cardDesign(String? cardDesign) => _$this._cardDesign = cardDesign;

  int? _sortOrder;
  int? get sortOrder => _$this._sortOrder;
  set sortOrder(int? sortOrder) => _$this._sortOrder = sortOrder;

  bool? _isArchived;
  bool? get isArchived => _$this._isArchived;
  set isArchived(bool? isArchived) => _$this._isArchived = isArchived;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  ListBuilder<Account>? _pockets;
  ListBuilder<Account> get pockets =>
      _$this._pockets ??= ListBuilder<Account>();
  set pockets(ListBuilder<Account>? pockets) => _$this._pockets = pockets;

  ListBuilder<AccountCell>? _cells;
  ListBuilder<AccountCell> get cells =>
      _$this._cells ??= ListBuilder<AccountCell>();
  set cells(ListBuilder<AccountCell>? cells) => _$this._cells = cells;

  AccountBuilder() {
    Account._defaults(this);
  }

  AccountBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _parentAccountId = $v.parentAccountId;
      _name = $v.name;
      _type = $v.type;
      _institutionCode = $v.institutionCode;
      _institutionName = $v.institutionName;
      _currency = $v.currency;
      _isBudgeted = $v.isBudgeted;
      _balance = $v.balance.toBuilder();
      _color = $v.color;
      _cardDesign = $v.cardDesign;
      _sortOrder = $v.sortOrder;
      _isArchived = $v.isArchived;
      _version = $v.version;
      _createdAt = $v.createdAt;
      _pockets = $v.pockets?.toBuilder();
      _cells = $v.cells?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Account other) {
    _$v = other as _$Account;
  }

  @override
  void update(void Function(AccountBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Account build() => _build();

  _$Account _build() {
    _$Account _$result;
    try {
      _$result = _$v ??
          _$Account._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'Account', 'id'),
            parentAccountId: parentAccountId,
            name:
                BuiltValueNullFieldError.checkNotNull(name, r'Account', 'name'),
            type:
                BuiltValueNullFieldError.checkNotNull(type, r'Account', 'type'),
            institutionCode: institutionCode,
            institutionName: BuiltValueNullFieldError.checkNotNull(
                institutionName, r'Account', 'institutionName'),
            currency: BuiltValueNullFieldError.checkNotNull(
                currency, r'Account', 'currency'),
            isBudgeted: BuiltValueNullFieldError.checkNotNull(
                isBudgeted, r'Account', 'isBudgeted'),
            balance: balance.build(),
            color: BuiltValueNullFieldError.checkNotNull(
                color, r'Account', 'color'),
            cardDesign: cardDesign,
            sortOrder: BuiltValueNullFieldError.checkNotNull(
                sortOrder, r'Account', 'sortOrder'),
            isArchived: BuiltValueNullFieldError.checkNotNull(
                isArchived, r'Account', 'isArchived'),
            version: BuiltValueNullFieldError.checkNotNull(
                version, r'Account', 'version'),
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'Account', 'createdAt'),
            pockets: _pockets?.build(),
            cells: _cells?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'balance';
        balance.build();

        _$failedField = 'pockets';
        _pockets?.build();
        _$failedField = 'cells';
        _cells?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'Account', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

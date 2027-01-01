// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset_sell.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AssetSell extends AssetSell {
  @override
  final int version;
  @override
  final String quantity;
  @override
  final String accountId;
  @override
  final int amountMinor;
  @override
  final String? note;

  factory _$AssetSell([void Function(AssetSellBuilder)? updates]) =>
      (AssetSellBuilder()..update(updates))._build();

  _$AssetSell._(
      {required this.version,
      required this.quantity,
      required this.accountId,
      required this.amountMinor,
      this.note})
      : super._();
  @override
  AssetSell rebuild(void Function(AssetSellBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssetSellBuilder toBuilder() => AssetSellBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AssetSell &&
        version == other.version &&
        quantity == other.quantity &&
        accountId == other.accountId &&
        amountMinor == other.amountMinor &&
        note == other.note;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jc(_$hash, quantity.hashCode);
    _$hash = $jc(_$hash, accountId.hashCode);
    _$hash = $jc(_$hash, amountMinor.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AssetSell')
          ..add('version', version)
          ..add('quantity', quantity)
          ..add('accountId', accountId)
          ..add('amountMinor', amountMinor)
          ..add('note', note))
        .toString();
  }
}

class AssetSellBuilder implements Builder<AssetSell, AssetSellBuilder> {
  _$AssetSell? _$v;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  String? _quantity;
  String? get quantity => _$this._quantity;
  set quantity(String? quantity) => _$this._quantity = quantity;

  String? _accountId;
  String? get accountId => _$this._accountId;
  set accountId(String? accountId) => _$this._accountId = accountId;

  int? _amountMinor;
  int? get amountMinor => _$this._amountMinor;
  set amountMinor(int? amountMinor) => _$this._amountMinor = amountMinor;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  AssetSellBuilder() {
    AssetSell._defaults(this);
  }

  AssetSellBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _version = $v.version;
      _quantity = $v.quantity;
      _accountId = $v.accountId;
      _amountMinor = $v.amountMinor;
      _note = $v.note;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AssetSell other) {
    _$v = other as _$AssetSell;
  }

  @override
  void update(void Function(AssetSellBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AssetSell build() => _build();

  _$AssetSell _build() {
    final _$result = _$v ??
        _$AssetSell._(
          version: BuiltValueNullFieldError.checkNotNull(
              version, r'AssetSell', 'version'),
          quantity: BuiltValueNullFieldError.checkNotNull(
              quantity, r'AssetSell', 'quantity'),
          accountId: BuiltValueNullFieldError.checkNotNull(
              accountId, r'AssetSell', 'accountId'),
          amountMinor: BuiltValueNullFieldError.checkNotNull(
              amountMinor, r'AssetSell', 'amountMinor'),
          note: note,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

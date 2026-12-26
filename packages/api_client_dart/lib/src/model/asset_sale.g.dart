// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset_sale.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AssetSale extends AssetSale {
  @override
  final Asset asset;
  @override
  final String journalId;
  @override
  final int accountBalanceMinor;

  factory _$AssetSale([void Function(AssetSaleBuilder)? updates]) =>
      (AssetSaleBuilder()..update(updates))._build();

  _$AssetSale._(
      {required this.asset,
      required this.journalId,
      required this.accountBalanceMinor})
      : super._();
  @override
  AssetSale rebuild(void Function(AssetSaleBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssetSaleBuilder toBuilder() => AssetSaleBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AssetSale &&
        asset == other.asset &&
        journalId == other.journalId &&
        accountBalanceMinor == other.accountBalanceMinor;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, asset.hashCode);
    _$hash = $jc(_$hash, journalId.hashCode);
    _$hash = $jc(_$hash, accountBalanceMinor.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AssetSale')
          ..add('asset', asset)
          ..add('journalId', journalId)
          ..add('accountBalanceMinor', accountBalanceMinor))
        .toString();
  }
}

class AssetSaleBuilder implements Builder<AssetSale, AssetSaleBuilder> {
  _$AssetSale? _$v;

  AssetBuilder? _asset;
  AssetBuilder get asset => _$this._asset ??= AssetBuilder();
  set asset(AssetBuilder? asset) => _$this._asset = asset;

  String? _journalId;
  String? get journalId => _$this._journalId;
  set journalId(String? journalId) => _$this._journalId = journalId;

  int? _accountBalanceMinor;
  int? get accountBalanceMinor => _$this._accountBalanceMinor;
  set accountBalanceMinor(int? accountBalanceMinor) =>
      _$this._accountBalanceMinor = accountBalanceMinor;

  AssetSaleBuilder() {
    AssetSale._defaults(this);
  }

  AssetSaleBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _asset = $v.asset.toBuilder();
      _journalId = $v.journalId;
      _accountBalanceMinor = $v.accountBalanceMinor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AssetSale other) {
    _$v = other as _$AssetSale;
  }

  @override
  void update(void Function(AssetSaleBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AssetSale build() => _build();

  _$AssetSale _build() {
    _$AssetSale _$result;
    try {
      _$result = _$v ??
          _$AssetSale._(
            asset: asset.build(),
            journalId: BuiltValueNullFieldError.checkNotNull(
                journalId, r'AssetSale', 'journalId'),
            accountBalanceMinor: BuiltValueNullFieldError.checkNotNull(
                accountBalanceMinor, r'AssetSale', 'accountBalanceMinor'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'asset';
        asset.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AssetSale', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

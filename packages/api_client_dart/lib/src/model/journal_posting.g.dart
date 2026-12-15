// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'journal_posting.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$JournalPosting extends JournalPosting {
  @override
  final String accountId;
  @override
  final String? envelopeId;
  @override
  final int amountMinor;
  @override
  final Currency currency;

  factory _$JournalPosting([void Function(JournalPostingBuilder)? updates]) =>
      (JournalPostingBuilder()..update(updates))._build();

  _$JournalPosting._(
      {required this.accountId,
      this.envelopeId,
      required this.amountMinor,
      required this.currency})
      : super._();
  @override
  JournalPosting rebuild(void Function(JournalPostingBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  JournalPostingBuilder toBuilder() => JournalPostingBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is JournalPosting &&
        accountId == other.accountId &&
        envelopeId == other.envelopeId &&
        amountMinor == other.amountMinor &&
        currency == other.currency;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, accountId.hashCode);
    _$hash = $jc(_$hash, envelopeId.hashCode);
    _$hash = $jc(_$hash, amountMinor.hashCode);
    _$hash = $jc(_$hash, currency.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'JournalPosting')
          ..add('accountId', accountId)
          ..add('envelopeId', envelopeId)
          ..add('amountMinor', amountMinor)
          ..add('currency', currency))
        .toString();
  }
}

class JournalPostingBuilder
    implements Builder<JournalPosting, JournalPostingBuilder> {
  _$JournalPosting? _$v;

  String? _accountId;
  String? get accountId => _$this._accountId;
  set accountId(String? accountId) => _$this._accountId = accountId;

  String? _envelopeId;
  String? get envelopeId => _$this._envelopeId;
  set envelopeId(String? envelopeId) => _$this._envelopeId = envelopeId;

  int? _amountMinor;
  int? get amountMinor => _$this._amountMinor;
  set amountMinor(int? amountMinor) => _$this._amountMinor = amountMinor;

  Currency? _currency;
  Currency? get currency => _$this._currency;
  set currency(Currency? currency) => _$this._currency = currency;

  JournalPostingBuilder() {
    JournalPosting._defaults(this);
  }

  JournalPostingBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _accountId = $v.accountId;
      _envelopeId = $v.envelopeId;
      _amountMinor = $v.amountMinor;
      _currency = $v.currency;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(JournalPosting other) {
    _$v = other as _$JournalPosting;
  }

  @override
  void update(void Function(JournalPostingBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  JournalPosting build() => _build();

  _$JournalPosting _build() {
    final _$result = _$v ??
        _$JournalPosting._(
          accountId: BuiltValueNullFieldError.checkNotNull(
              accountId, r'JournalPosting', 'accountId'),
          envelopeId: envelopeId,
          amountMinor: BuiltValueNullFieldError.checkNotNull(
              amountMinor, r'JournalPosting', 'amountMinor'),
          currency: BuiltValueNullFieldError.checkNotNull(
              currency, r'JournalPosting', 'currency'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

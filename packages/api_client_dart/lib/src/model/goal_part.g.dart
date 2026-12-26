// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goal_part.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$GoalPart extends GoalPart {
  @override
  final String name;
  @override
  final int amountMinor;
  @override
  final bool? paid;

  factory _$GoalPart([void Function(GoalPartBuilder)? updates]) =>
      (GoalPartBuilder()..update(updates))._build();

  _$GoalPart._({required this.name, required this.amountMinor, this.paid})
      : super._();
  @override
  GoalPart rebuild(void Function(GoalPartBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GoalPartBuilder toBuilder() => GoalPartBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GoalPart &&
        name == other.name &&
        amountMinor == other.amountMinor &&
        paid == other.paid;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, amountMinor.hashCode);
    _$hash = $jc(_$hash, paid.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'GoalPart')
          ..add('name', name)
          ..add('amountMinor', amountMinor)
          ..add('paid', paid))
        .toString();
  }
}

class GoalPartBuilder implements Builder<GoalPart, GoalPartBuilder> {
  _$GoalPart? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  int? _amountMinor;
  int? get amountMinor => _$this._amountMinor;
  set amountMinor(int? amountMinor) => _$this._amountMinor = amountMinor;

  bool? _paid;
  bool? get paid => _$this._paid;
  set paid(bool? paid) => _$this._paid = paid;

  GoalPartBuilder() {
    GoalPart._defaults(this);
  }

  GoalPartBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _amountMinor = $v.amountMinor;
      _paid = $v.paid;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(GoalPart other) {
    _$v = other as _$GoalPart;
  }

  @override
  void update(void Function(GoalPartBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GoalPart build() => _build();

  _$GoalPart _build() {
    final _$result = _$v ??
        _$GoalPart._(
          name:
              BuiltValueNullFieldError.checkNotNull(name, r'GoalPart', 'name'),
          amountMinor: BuiltValueNullFieldError.checkNotNull(
              amountMinor, r'GoalPart', 'amountMinor'),
          paid: paid,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

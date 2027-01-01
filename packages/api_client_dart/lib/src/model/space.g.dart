// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'space.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Space extends Space {
  @override
  final String id;
  @override
  final String? name;
  @override
  final bool isOnboarded;
  @override
  final bool isSample;

  factory _$Space([void Function(SpaceBuilder)? updates]) =>
      (SpaceBuilder()..update(updates))._build();

  _$Space._(
      {required this.id,
      this.name,
      required this.isOnboarded,
      required this.isSample})
      : super._();
  @override
  Space rebuild(void Function(SpaceBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SpaceBuilder toBuilder() => SpaceBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Space &&
        id == other.id &&
        name == other.name &&
        isOnboarded == other.isOnboarded &&
        isSample == other.isSample;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, isOnboarded.hashCode);
    _$hash = $jc(_$hash, isSample.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Space')
          ..add('id', id)
          ..add('name', name)
          ..add('isOnboarded', isOnboarded)
          ..add('isSample', isSample))
        .toString();
  }
}

class SpaceBuilder implements Builder<Space, SpaceBuilder> {
  _$Space? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  bool? _isOnboarded;
  bool? get isOnboarded => _$this._isOnboarded;
  set isOnboarded(bool? isOnboarded) => _$this._isOnboarded = isOnboarded;

  bool? _isSample;
  bool? get isSample => _$this._isSample;
  set isSample(bool? isSample) => _$this._isSample = isSample;

  SpaceBuilder() {
    Space._defaults(this);
  }

  SpaceBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _isOnboarded = $v.isOnboarded;
      _isSample = $v.isSample;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Space other) {
    _$v = other as _$Space;
  }

  @override
  void update(void Function(SpaceBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Space build() => _build();

  _$Space _build() {
    final _$result = _$v ??
        _$Space._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'Space', 'id'),
          name: name,
          isOnboarded: BuiltValueNullFieldError.checkNotNull(
              isOnboarded, r'Space', 'isOnboarded'),
          isSample: BuiltValueNullFieldError.checkNotNull(
              isSample, r'Space', 'isSample'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

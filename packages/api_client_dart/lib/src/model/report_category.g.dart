// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_category.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ReportCategory extends ReportCategory {
  @override
  final String? category;
  @override
  final int spentMinor;

  factory _$ReportCategory([void Function(ReportCategoryBuilder)? updates]) =>
      (ReportCategoryBuilder()..update(updates))._build();

  _$ReportCategory._({this.category, required this.spentMinor}) : super._();
  @override
  ReportCategory rebuild(void Function(ReportCategoryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ReportCategoryBuilder toBuilder() => ReportCategoryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReportCategory &&
        category == other.category &&
        spentMinor == other.spentMinor;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, spentMinor.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ReportCategory')
          ..add('category', category)
          ..add('spentMinor', spentMinor))
        .toString();
  }
}

class ReportCategoryBuilder
    implements Builder<ReportCategory, ReportCategoryBuilder> {
  _$ReportCategory? _$v;

  String? _category;
  String? get category => _$this._category;
  set category(String? category) => _$this._category = category;

  int? _spentMinor;
  int? get spentMinor => _$this._spentMinor;
  set spentMinor(int? spentMinor) => _$this._spentMinor = spentMinor;

  ReportCategoryBuilder() {
    ReportCategory._defaults(this);
  }

  ReportCategoryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _category = $v.category;
      _spentMinor = $v.spentMinor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ReportCategory other) {
    _$v = other as _$ReportCategory;
  }

  @override
  void update(void Function(ReportCategoryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ReportCategory build() => _build();

  _$ReportCategory _build() {
    final _$result = _$v ??
        _$ReportCategory._(
          category: category,
          spentMinor: BuiltValueNullFieldError.checkNotNull(
              spentMinor, r'ReportCategory', 'spentMinor'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

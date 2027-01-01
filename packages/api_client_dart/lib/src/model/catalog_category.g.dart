// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_category.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const CatalogCategoryTypeEnum _$catalogCategoryTypeEnum_INCOME =
    const CatalogCategoryTypeEnum._('INCOME');
const CatalogCategoryTypeEnum _$catalogCategoryTypeEnum_EXPENSE =
    const CatalogCategoryTypeEnum._('EXPENSE');

CatalogCategoryTypeEnum _$catalogCategoryTypeEnumValueOf(String name) {
  switch (name) {
    case 'INCOME':
      return _$catalogCategoryTypeEnum_INCOME;
    case 'EXPENSE':
      return _$catalogCategoryTypeEnum_EXPENSE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<CatalogCategoryTypeEnum> _$catalogCategoryTypeEnumValues =
    BuiltSet<CatalogCategoryTypeEnum>(const <CatalogCategoryTypeEnum>[
  _$catalogCategoryTypeEnum_INCOME,
  _$catalogCategoryTypeEnum_EXPENSE,
]);

Serializer<CatalogCategoryTypeEnum> _$catalogCategoryTypeEnumSerializer =
    _$CatalogCategoryTypeEnumSerializer();

class _$CatalogCategoryTypeEnumSerializer
    implements PrimitiveSerializer<CatalogCategoryTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'INCOME': 'INCOME',
    'EXPENSE': 'EXPENSE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'INCOME': 'INCOME',
    'EXPENSE': 'EXPENSE',
  };

  @override
  final Iterable<Type> types = const <Type>[CatalogCategoryTypeEnum];
  @override
  final String wireName = 'CatalogCategoryTypeEnum';

  @override
  Object serialize(Serializers serializers, CatalogCategoryTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  CatalogCategoryTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      CatalogCategoryTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$CatalogCategory extends CatalogCategory {
  @override
  final String id;
  @override
  final String code;
  @override
  final String? parent;
  @override
  final CatalogCategoryTypeEnum type;
  @override
  final String icon;

  factory _$CatalogCategory([void Function(CatalogCategoryBuilder)? updates]) =>
      (CatalogCategoryBuilder()..update(updates))._build();

  _$CatalogCategory._(
      {required this.id,
      required this.code,
      this.parent,
      required this.type,
      required this.icon})
      : super._();
  @override
  CatalogCategory rebuild(void Function(CatalogCategoryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CatalogCategoryBuilder toBuilder() => CatalogCategoryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CatalogCategory &&
        id == other.id &&
        code == other.code &&
        parent == other.parent &&
        type == other.type &&
        icon == other.icon;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, parent.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, icon.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CatalogCategory')
          ..add('id', id)
          ..add('code', code)
          ..add('parent', parent)
          ..add('type', type)
          ..add('icon', icon))
        .toString();
  }
}

class CatalogCategoryBuilder
    implements Builder<CatalogCategory, CatalogCategoryBuilder> {
  _$CatalogCategory? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _parent;
  String? get parent => _$this._parent;
  set parent(String? parent) => _$this._parent = parent;

  CatalogCategoryTypeEnum? _type;
  CatalogCategoryTypeEnum? get type => _$this._type;
  set type(CatalogCategoryTypeEnum? type) => _$this._type = type;

  String? _icon;
  String? get icon => _$this._icon;
  set icon(String? icon) => _$this._icon = icon;

  CatalogCategoryBuilder() {
    CatalogCategory._defaults(this);
  }

  CatalogCategoryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _code = $v.code;
      _parent = $v.parent;
      _type = $v.type;
      _icon = $v.icon;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CatalogCategory other) {
    _$v = other as _$CatalogCategory;
  }

  @override
  void update(void Function(CatalogCategoryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CatalogCategory build() => _build();

  _$CatalogCategory _build() {
    final _$result = _$v ??
        _$CatalogCategory._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'CatalogCategory', 'id'),
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'CatalogCategory', 'code'),
          parent: parent,
          type: BuiltValueNullFieldError.checkNotNull(
              type, r'CatalogCategory', 'type'),
          icon: BuiltValueNullFieldError.checkNotNull(
              icon, r'CatalogCategory', 'icon'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

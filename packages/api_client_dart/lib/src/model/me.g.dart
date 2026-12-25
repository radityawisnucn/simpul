// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MeRoleEnum _$meRoleEnum_USER = const MeRoleEnum._('USER');
const MeRoleEnum _$meRoleEnum_DEMO = const MeRoleEnum._('DEMO');
const MeRoleEnum _$meRoleEnum_ADMIN = const MeRoleEnum._('ADMIN');

MeRoleEnum _$meRoleEnumValueOf(String name) {
  switch (name) {
    case 'USER':
      return _$meRoleEnum_USER;
    case 'DEMO':
      return _$meRoleEnum_DEMO;
    case 'ADMIN':
      return _$meRoleEnum_ADMIN;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MeRoleEnum> _$meRoleEnumValues =
    BuiltSet<MeRoleEnum>(const <MeRoleEnum>[
  _$meRoleEnum_USER,
  _$meRoleEnum_DEMO,
  _$meRoleEnum_ADMIN,
]);

const MeLocaleEnum _$meLocaleEnum_id = const MeLocaleEnum._('id');
const MeLocaleEnum _$meLocaleEnum_en = const MeLocaleEnum._('en');

MeLocaleEnum _$meLocaleEnumValueOf(String name) {
  switch (name) {
    case 'id':
      return _$meLocaleEnum_id;
    case 'en':
      return _$meLocaleEnum_en;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MeLocaleEnum> _$meLocaleEnumValues =
    BuiltSet<MeLocaleEnum>(const <MeLocaleEnum>[
  _$meLocaleEnum_id,
  _$meLocaleEnum_en,
]);

const MeBaseCurrencyEnum _$meBaseCurrencyEnum_IDR =
    const MeBaseCurrencyEnum._('IDR');
const MeBaseCurrencyEnum _$meBaseCurrencyEnum_USD =
    const MeBaseCurrencyEnum._('USD');

MeBaseCurrencyEnum _$meBaseCurrencyEnumValueOf(String name) {
  switch (name) {
    case 'IDR':
      return _$meBaseCurrencyEnum_IDR;
    case 'USD':
      return _$meBaseCurrencyEnum_USD;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MeBaseCurrencyEnum> _$meBaseCurrencyEnumValues =
    BuiltSet<MeBaseCurrencyEnum>(const <MeBaseCurrencyEnum>[
  _$meBaseCurrencyEnum_IDR,
  _$meBaseCurrencyEnum_USD,
]);

const MeIncomeFrequencyEnum _$meIncomeFrequencyEnum_DAILY =
    const MeIncomeFrequencyEnum._('DAILY');
const MeIncomeFrequencyEnum _$meIncomeFrequencyEnum_WEEKLY =
    const MeIncomeFrequencyEnum._('WEEKLY');
const MeIncomeFrequencyEnum _$meIncomeFrequencyEnum_BIWEEKLY =
    const MeIncomeFrequencyEnum._('BIWEEKLY');
const MeIncomeFrequencyEnum _$meIncomeFrequencyEnum_MONTHLY =
    const MeIncomeFrequencyEnum._('MONTHLY');

MeIncomeFrequencyEnum _$meIncomeFrequencyEnumValueOf(String name) {
  switch (name) {
    case 'DAILY':
      return _$meIncomeFrequencyEnum_DAILY;
    case 'WEEKLY':
      return _$meIncomeFrequencyEnum_WEEKLY;
    case 'BIWEEKLY':
      return _$meIncomeFrequencyEnum_BIWEEKLY;
    case 'MONTHLY':
      return _$meIncomeFrequencyEnum_MONTHLY;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MeIncomeFrequencyEnum> _$meIncomeFrequencyEnumValues =
    BuiltSet<MeIncomeFrequencyEnum>(const <MeIncomeFrequencyEnum>[
  _$meIncomeFrequencyEnum_DAILY,
  _$meIncomeFrequencyEnum_WEEKLY,
  _$meIncomeFrequencyEnum_BIWEEKLY,
  _$meIncomeFrequencyEnum_MONTHLY,
]);

Serializer<MeRoleEnum> _$meRoleEnumSerializer = _$MeRoleEnumSerializer();
Serializer<MeLocaleEnum> _$meLocaleEnumSerializer = _$MeLocaleEnumSerializer();
Serializer<MeBaseCurrencyEnum> _$meBaseCurrencyEnumSerializer =
    _$MeBaseCurrencyEnumSerializer();
Serializer<MeIncomeFrequencyEnum> _$meIncomeFrequencyEnumSerializer =
    _$MeIncomeFrequencyEnumSerializer();

class _$MeRoleEnumSerializer implements PrimitiveSerializer<MeRoleEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'USER': 'USER',
    'DEMO': 'DEMO',
    'ADMIN': 'ADMIN',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'USER': 'USER',
    'DEMO': 'DEMO',
    'ADMIN': 'ADMIN',
  };

  @override
  final Iterable<Type> types = const <Type>[MeRoleEnum];
  @override
  final String wireName = 'MeRoleEnum';

  @override
  Object serialize(Serializers serializers, MeRoleEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MeRoleEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MeRoleEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$MeLocaleEnumSerializer implements PrimitiveSerializer<MeLocaleEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'id': 'id',
    'en': 'en',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'id': 'id',
    'en': 'en',
  };

  @override
  final Iterable<Type> types = const <Type>[MeLocaleEnum];
  @override
  final String wireName = 'MeLocaleEnum';

  @override
  Object serialize(Serializers serializers, MeLocaleEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MeLocaleEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MeLocaleEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$MeBaseCurrencyEnumSerializer
    implements PrimitiveSerializer<MeBaseCurrencyEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'IDR': 'IDR',
    'USD': 'USD',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'IDR': 'IDR',
    'USD': 'USD',
  };

  @override
  final Iterable<Type> types = const <Type>[MeBaseCurrencyEnum];
  @override
  final String wireName = 'MeBaseCurrencyEnum';

  @override
  Object serialize(Serializers serializers, MeBaseCurrencyEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MeBaseCurrencyEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MeBaseCurrencyEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$MeIncomeFrequencyEnumSerializer
    implements PrimitiveSerializer<MeIncomeFrequencyEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'DAILY': 'DAILY',
    'WEEKLY': 'WEEKLY',
    'BIWEEKLY': 'BIWEEKLY',
    'MONTHLY': 'MONTHLY',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'DAILY': 'DAILY',
    'WEEKLY': 'WEEKLY',
    'BIWEEKLY': 'BIWEEKLY',
    'MONTHLY': 'MONTHLY',
  };

  @override
  final Iterable<Type> types = const <Type>[MeIncomeFrequencyEnum];
  @override
  final String wireName = 'MeIncomeFrequencyEnum';

  @override
  Object serialize(Serializers serializers, MeIncomeFrequencyEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MeIncomeFrequencyEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MeIncomeFrequencyEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$Me extends Me {
  @override
  final String id;
  @override
  final String displayName;
  @override
  final String? email;
  @override
  final MeRoleEnum role;
  @override
  final MeLocaleEnum locale;
  @override
  final MeBaseCurrencyEnum baseCurrency;
  @override
  final String timezone;
  @override
  final MeIncomeFrequencyEnum? incomeFrequency;
  @override
  final Date? incomeAnchor;
  @override
  final Ratio ratio;
  @override
  final bool isOnboarded;
  @override
  final bool isDemo;
  @override
  final bool hasPassword;
  @override
  final bool hasGoogle;
  @override
  final DateTime? demoExpiresAt;
  @override
  final String? spaceName;

  factory _$Me([void Function(MeBuilder)? updates]) =>
      (MeBuilder()..update(updates))._build();

  _$Me._(
      {required this.id,
      required this.displayName,
      this.email,
      required this.role,
      required this.locale,
      required this.baseCurrency,
      required this.timezone,
      this.incomeFrequency,
      this.incomeAnchor,
      required this.ratio,
      required this.isOnboarded,
      required this.isDemo,
      required this.hasPassword,
      required this.hasGoogle,
      this.demoExpiresAt,
      this.spaceName})
      : super._();
  @override
  Me rebuild(void Function(MeBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MeBuilder toBuilder() => MeBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Me &&
        id == other.id &&
        displayName == other.displayName &&
        email == other.email &&
        role == other.role &&
        locale == other.locale &&
        baseCurrency == other.baseCurrency &&
        timezone == other.timezone &&
        incomeFrequency == other.incomeFrequency &&
        incomeAnchor == other.incomeAnchor &&
        ratio == other.ratio &&
        isOnboarded == other.isOnboarded &&
        isDemo == other.isDemo &&
        hasPassword == other.hasPassword &&
        hasGoogle == other.hasGoogle &&
        demoExpiresAt == other.demoExpiresAt &&
        spaceName == other.spaceName;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, displayName.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, locale.hashCode);
    _$hash = $jc(_$hash, baseCurrency.hashCode);
    _$hash = $jc(_$hash, timezone.hashCode);
    _$hash = $jc(_$hash, incomeFrequency.hashCode);
    _$hash = $jc(_$hash, incomeAnchor.hashCode);
    _$hash = $jc(_$hash, ratio.hashCode);
    _$hash = $jc(_$hash, isOnboarded.hashCode);
    _$hash = $jc(_$hash, isDemo.hashCode);
    _$hash = $jc(_$hash, hasPassword.hashCode);
    _$hash = $jc(_$hash, hasGoogle.hashCode);
    _$hash = $jc(_$hash, demoExpiresAt.hashCode);
    _$hash = $jc(_$hash, spaceName.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Me')
          ..add('id', id)
          ..add('displayName', displayName)
          ..add('email', email)
          ..add('role', role)
          ..add('locale', locale)
          ..add('baseCurrency', baseCurrency)
          ..add('timezone', timezone)
          ..add('incomeFrequency', incomeFrequency)
          ..add('incomeAnchor', incomeAnchor)
          ..add('ratio', ratio)
          ..add('isOnboarded', isOnboarded)
          ..add('isDemo', isDemo)
          ..add('hasPassword', hasPassword)
          ..add('hasGoogle', hasGoogle)
          ..add('demoExpiresAt', demoExpiresAt)
          ..add('spaceName', spaceName))
        .toString();
  }
}

class MeBuilder implements Builder<Me, MeBuilder> {
  _$Me? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _displayName;
  String? get displayName => _$this._displayName;
  set displayName(String? displayName) => _$this._displayName = displayName;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  MeRoleEnum? _role;
  MeRoleEnum? get role => _$this._role;
  set role(MeRoleEnum? role) => _$this._role = role;

  MeLocaleEnum? _locale;
  MeLocaleEnum? get locale => _$this._locale;
  set locale(MeLocaleEnum? locale) => _$this._locale = locale;

  MeBaseCurrencyEnum? _baseCurrency;
  MeBaseCurrencyEnum? get baseCurrency => _$this._baseCurrency;
  set baseCurrency(MeBaseCurrencyEnum? baseCurrency) =>
      _$this._baseCurrency = baseCurrency;

  String? _timezone;
  String? get timezone => _$this._timezone;
  set timezone(String? timezone) => _$this._timezone = timezone;

  MeIncomeFrequencyEnum? _incomeFrequency;
  MeIncomeFrequencyEnum? get incomeFrequency => _$this._incomeFrequency;
  set incomeFrequency(MeIncomeFrequencyEnum? incomeFrequency) =>
      _$this._incomeFrequency = incomeFrequency;

  Date? _incomeAnchor;
  Date? get incomeAnchor => _$this._incomeAnchor;
  set incomeAnchor(Date? incomeAnchor) => _$this._incomeAnchor = incomeAnchor;

  RatioBuilder? _ratio;
  RatioBuilder get ratio => _$this._ratio ??= RatioBuilder();
  set ratio(RatioBuilder? ratio) => _$this._ratio = ratio;

  bool? _isOnboarded;
  bool? get isOnboarded => _$this._isOnboarded;
  set isOnboarded(bool? isOnboarded) => _$this._isOnboarded = isOnboarded;

  bool? _isDemo;
  bool? get isDemo => _$this._isDemo;
  set isDemo(bool? isDemo) => _$this._isDemo = isDemo;

  bool? _hasPassword;
  bool? get hasPassword => _$this._hasPassword;
  set hasPassword(bool? hasPassword) => _$this._hasPassword = hasPassword;

  bool? _hasGoogle;
  bool? get hasGoogle => _$this._hasGoogle;
  set hasGoogle(bool? hasGoogle) => _$this._hasGoogle = hasGoogle;

  DateTime? _demoExpiresAt;
  DateTime? get demoExpiresAt => _$this._demoExpiresAt;
  set demoExpiresAt(DateTime? demoExpiresAt) =>
      _$this._demoExpiresAt = demoExpiresAt;

  String? _spaceName;
  String? get spaceName => _$this._spaceName;
  set spaceName(String? spaceName) => _$this._spaceName = spaceName;

  MeBuilder() {
    Me._defaults(this);
  }

  MeBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _displayName = $v.displayName;
      _email = $v.email;
      _role = $v.role;
      _locale = $v.locale;
      _baseCurrency = $v.baseCurrency;
      _timezone = $v.timezone;
      _incomeFrequency = $v.incomeFrequency;
      _incomeAnchor = $v.incomeAnchor;
      _ratio = $v.ratio.toBuilder();
      _isOnboarded = $v.isOnboarded;
      _isDemo = $v.isDemo;
      _hasPassword = $v.hasPassword;
      _hasGoogle = $v.hasGoogle;
      _demoExpiresAt = $v.demoExpiresAt;
      _spaceName = $v.spaceName;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Me other) {
    _$v = other as _$Me;
  }

  @override
  void update(void Function(MeBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Me build() => _build();

  _$Me _build() {
    _$Me _$result;
    try {
      _$result = _$v ??
          _$Me._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'Me', 'id'),
            displayName: BuiltValueNullFieldError.checkNotNull(
                displayName, r'Me', 'displayName'),
            email: email,
            role: BuiltValueNullFieldError.checkNotNull(role, r'Me', 'role'),
            locale:
                BuiltValueNullFieldError.checkNotNull(locale, r'Me', 'locale'),
            baseCurrency: BuiltValueNullFieldError.checkNotNull(
                baseCurrency, r'Me', 'baseCurrency'),
            timezone: BuiltValueNullFieldError.checkNotNull(
                timezone, r'Me', 'timezone'),
            incomeFrequency: incomeFrequency,
            incomeAnchor: incomeAnchor,
            ratio: ratio.build(),
            isOnboarded: BuiltValueNullFieldError.checkNotNull(
                isOnboarded, r'Me', 'isOnboarded'),
            isDemo:
                BuiltValueNullFieldError.checkNotNull(isDemo, r'Me', 'isDemo'),
            hasPassword: BuiltValueNullFieldError.checkNotNull(
                hasPassword, r'Me', 'hasPassword'),
            hasGoogle: BuiltValueNullFieldError.checkNotNull(
                hasGoogle, r'Me', 'hasGoogle'),
            demoExpiresAt: demoExpiresAt,
            spaceName: spaceName,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'ratio';
        ratio.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(r'Me', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

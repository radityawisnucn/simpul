// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_profile.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const OnboardingProfileLocaleEnum _$onboardingProfileLocaleEnum_id =
    const OnboardingProfileLocaleEnum._('id');
const OnboardingProfileLocaleEnum _$onboardingProfileLocaleEnum_en =
    const OnboardingProfileLocaleEnum._('en');

OnboardingProfileLocaleEnum _$onboardingProfileLocaleEnumValueOf(String name) {
  switch (name) {
    case 'id':
      return _$onboardingProfileLocaleEnum_id;
    case 'en':
      return _$onboardingProfileLocaleEnum_en;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<OnboardingProfileLocaleEnum>
    _$onboardingProfileLocaleEnumValues =
    BuiltSet<OnboardingProfileLocaleEnum>(const <OnboardingProfileLocaleEnum>[
  _$onboardingProfileLocaleEnum_id,
  _$onboardingProfileLocaleEnum_en,
]);

const OnboardingProfileIncomeFrequencyEnum
    _$onboardingProfileIncomeFrequencyEnum_DAILY =
    const OnboardingProfileIncomeFrequencyEnum._('DAILY');
const OnboardingProfileIncomeFrequencyEnum
    _$onboardingProfileIncomeFrequencyEnum_WEEKLY =
    const OnboardingProfileIncomeFrequencyEnum._('WEEKLY');
const OnboardingProfileIncomeFrequencyEnum
    _$onboardingProfileIncomeFrequencyEnum_BIWEEKLY =
    const OnboardingProfileIncomeFrequencyEnum._('BIWEEKLY');
const OnboardingProfileIncomeFrequencyEnum
    _$onboardingProfileIncomeFrequencyEnum_MONTHLY =
    const OnboardingProfileIncomeFrequencyEnum._('MONTHLY');

OnboardingProfileIncomeFrequencyEnum
    _$onboardingProfileIncomeFrequencyEnumValueOf(String name) {
  switch (name) {
    case 'DAILY':
      return _$onboardingProfileIncomeFrequencyEnum_DAILY;
    case 'WEEKLY':
      return _$onboardingProfileIncomeFrequencyEnum_WEEKLY;
    case 'BIWEEKLY':
      return _$onboardingProfileIncomeFrequencyEnum_BIWEEKLY;
    case 'MONTHLY':
      return _$onboardingProfileIncomeFrequencyEnum_MONTHLY;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<OnboardingProfileIncomeFrequencyEnum>
    _$onboardingProfileIncomeFrequencyEnumValues = BuiltSet<
        OnboardingProfileIncomeFrequencyEnum>(const <OnboardingProfileIncomeFrequencyEnum>[
  _$onboardingProfileIncomeFrequencyEnum_DAILY,
  _$onboardingProfileIncomeFrequencyEnum_WEEKLY,
  _$onboardingProfileIncomeFrequencyEnum_BIWEEKLY,
  _$onboardingProfileIncomeFrequencyEnum_MONTHLY,
]);

Serializer<OnboardingProfileLocaleEnum>
    _$onboardingProfileLocaleEnumSerializer =
    _$OnboardingProfileLocaleEnumSerializer();
Serializer<OnboardingProfileIncomeFrequencyEnum>
    _$onboardingProfileIncomeFrequencyEnumSerializer =
    _$OnboardingProfileIncomeFrequencyEnumSerializer();

class _$OnboardingProfileLocaleEnumSerializer
    implements PrimitiveSerializer<OnboardingProfileLocaleEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'id': 'id',
    'en': 'en',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'id': 'id',
    'en': 'en',
  };

  @override
  final Iterable<Type> types = const <Type>[OnboardingProfileLocaleEnum];
  @override
  final String wireName = 'OnboardingProfileLocaleEnum';

  @override
  Object serialize(Serializers serializers, OnboardingProfileLocaleEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  OnboardingProfileLocaleEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      OnboardingProfileLocaleEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$OnboardingProfileIncomeFrequencyEnumSerializer
    implements PrimitiveSerializer<OnboardingProfileIncomeFrequencyEnum> {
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
  final Iterable<Type> types = const <Type>[
    OnboardingProfileIncomeFrequencyEnum
  ];
  @override
  final String wireName = 'OnboardingProfileIncomeFrequencyEnum';

  @override
  Object serialize(
          Serializers serializers, OnboardingProfileIncomeFrequencyEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  OnboardingProfileIncomeFrequencyEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      OnboardingProfileIncomeFrequencyEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$OnboardingProfile extends OnboardingProfile {
  @override
  final OnboardingProfileLocaleEnum locale;
  @override
  final Currency baseCurrency;
  @override
  final String? timezone;
  @override
  final OnboardingProfileIncomeFrequencyEnum incomeFrequency;
  @override
  final Date? incomeAnchor;

  factory _$OnboardingProfile(
          [void Function(OnboardingProfileBuilder)? updates]) =>
      (OnboardingProfileBuilder()..update(updates))._build();

  _$OnboardingProfile._(
      {required this.locale,
      required this.baseCurrency,
      this.timezone,
      required this.incomeFrequency,
      this.incomeAnchor})
      : super._();
  @override
  OnboardingProfile rebuild(void Function(OnboardingProfileBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OnboardingProfileBuilder toBuilder() =>
      OnboardingProfileBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OnboardingProfile &&
        locale == other.locale &&
        baseCurrency == other.baseCurrency &&
        timezone == other.timezone &&
        incomeFrequency == other.incomeFrequency &&
        incomeAnchor == other.incomeAnchor;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, locale.hashCode);
    _$hash = $jc(_$hash, baseCurrency.hashCode);
    _$hash = $jc(_$hash, timezone.hashCode);
    _$hash = $jc(_$hash, incomeFrequency.hashCode);
    _$hash = $jc(_$hash, incomeAnchor.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OnboardingProfile')
          ..add('locale', locale)
          ..add('baseCurrency', baseCurrency)
          ..add('timezone', timezone)
          ..add('incomeFrequency', incomeFrequency)
          ..add('incomeAnchor', incomeAnchor))
        .toString();
  }
}

class OnboardingProfileBuilder
    implements Builder<OnboardingProfile, OnboardingProfileBuilder> {
  _$OnboardingProfile? _$v;

  OnboardingProfileLocaleEnum? _locale;
  OnboardingProfileLocaleEnum? get locale => _$this._locale;
  set locale(OnboardingProfileLocaleEnum? locale) => _$this._locale = locale;

  Currency? _baseCurrency;
  Currency? get baseCurrency => _$this._baseCurrency;
  set baseCurrency(Currency? baseCurrency) =>
      _$this._baseCurrency = baseCurrency;

  String? _timezone;
  String? get timezone => _$this._timezone;
  set timezone(String? timezone) => _$this._timezone = timezone;

  OnboardingProfileIncomeFrequencyEnum? _incomeFrequency;
  OnboardingProfileIncomeFrequencyEnum? get incomeFrequency =>
      _$this._incomeFrequency;
  set incomeFrequency(OnboardingProfileIncomeFrequencyEnum? incomeFrequency) =>
      _$this._incomeFrequency = incomeFrequency;

  Date? _incomeAnchor;
  Date? get incomeAnchor => _$this._incomeAnchor;
  set incomeAnchor(Date? incomeAnchor) => _$this._incomeAnchor = incomeAnchor;

  OnboardingProfileBuilder() {
    OnboardingProfile._defaults(this);
  }

  OnboardingProfileBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _locale = $v.locale;
      _baseCurrency = $v.baseCurrency;
      _timezone = $v.timezone;
      _incomeFrequency = $v.incomeFrequency;
      _incomeAnchor = $v.incomeAnchor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OnboardingProfile other) {
    _$v = other as _$OnboardingProfile;
  }

  @override
  void update(void Function(OnboardingProfileBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OnboardingProfile build() => _build();

  _$OnboardingProfile _build() {
    final _$result = _$v ??
        _$OnboardingProfile._(
          locale: BuiltValueNullFieldError.checkNotNull(
              locale, r'OnboardingProfile', 'locale'),
          baseCurrency: BuiltValueNullFieldError.checkNotNull(
              baseCurrency, r'OnboardingProfile', 'baseCurrency'),
          timezone: timezone,
          incomeFrequency: BuiltValueNullFieldError.checkNotNull(
              incomeFrequency, r'OnboardingProfile', 'incomeFrequency'),
          incomeAnchor: incomeAnchor,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

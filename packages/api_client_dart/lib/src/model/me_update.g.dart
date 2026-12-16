// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_update.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MeUpdateLocaleEnum _$meUpdateLocaleEnum_id =
    const MeUpdateLocaleEnum._('id');
const MeUpdateLocaleEnum _$meUpdateLocaleEnum_en =
    const MeUpdateLocaleEnum._('en');

MeUpdateLocaleEnum _$meUpdateLocaleEnumValueOf(String name) {
  switch (name) {
    case 'id':
      return _$meUpdateLocaleEnum_id;
    case 'en':
      return _$meUpdateLocaleEnum_en;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MeUpdateLocaleEnum> _$meUpdateLocaleEnumValues =
    BuiltSet<MeUpdateLocaleEnum>(const <MeUpdateLocaleEnum>[
  _$meUpdateLocaleEnum_id,
  _$meUpdateLocaleEnum_en,
]);

const MeUpdateIncomeFrequencyEnum _$meUpdateIncomeFrequencyEnum_DAILY =
    const MeUpdateIncomeFrequencyEnum._('DAILY');
const MeUpdateIncomeFrequencyEnum _$meUpdateIncomeFrequencyEnum_WEEKLY =
    const MeUpdateIncomeFrequencyEnum._('WEEKLY');
const MeUpdateIncomeFrequencyEnum _$meUpdateIncomeFrequencyEnum_BIWEEKLY =
    const MeUpdateIncomeFrequencyEnum._('BIWEEKLY');
const MeUpdateIncomeFrequencyEnum _$meUpdateIncomeFrequencyEnum_MONTHLY =
    const MeUpdateIncomeFrequencyEnum._('MONTHLY');

MeUpdateIncomeFrequencyEnum _$meUpdateIncomeFrequencyEnumValueOf(String name) {
  switch (name) {
    case 'DAILY':
      return _$meUpdateIncomeFrequencyEnum_DAILY;
    case 'WEEKLY':
      return _$meUpdateIncomeFrequencyEnum_WEEKLY;
    case 'BIWEEKLY':
      return _$meUpdateIncomeFrequencyEnum_BIWEEKLY;
    case 'MONTHLY':
      return _$meUpdateIncomeFrequencyEnum_MONTHLY;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MeUpdateIncomeFrequencyEnum>
    _$meUpdateIncomeFrequencyEnumValues =
    BuiltSet<MeUpdateIncomeFrequencyEnum>(const <MeUpdateIncomeFrequencyEnum>[
  _$meUpdateIncomeFrequencyEnum_DAILY,
  _$meUpdateIncomeFrequencyEnum_WEEKLY,
  _$meUpdateIncomeFrequencyEnum_BIWEEKLY,
  _$meUpdateIncomeFrequencyEnum_MONTHLY,
]);

Serializer<MeUpdateLocaleEnum> _$meUpdateLocaleEnumSerializer =
    _$MeUpdateLocaleEnumSerializer();
Serializer<MeUpdateIncomeFrequencyEnum>
    _$meUpdateIncomeFrequencyEnumSerializer =
    _$MeUpdateIncomeFrequencyEnumSerializer();

class _$MeUpdateLocaleEnumSerializer
    implements PrimitiveSerializer<MeUpdateLocaleEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'id': 'id',
    'en': 'en',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'id': 'id',
    'en': 'en',
  };

  @override
  final Iterable<Type> types = const <Type>[MeUpdateLocaleEnum];
  @override
  final String wireName = 'MeUpdateLocaleEnum';

  @override
  Object serialize(Serializers serializers, MeUpdateLocaleEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MeUpdateLocaleEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MeUpdateLocaleEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$MeUpdateIncomeFrequencyEnumSerializer
    implements PrimitiveSerializer<MeUpdateIncomeFrequencyEnum> {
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
  final Iterable<Type> types = const <Type>[MeUpdateIncomeFrequencyEnum];
  @override
  final String wireName = 'MeUpdateIncomeFrequencyEnum';

  @override
  Object serialize(Serializers serializers, MeUpdateIncomeFrequencyEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MeUpdateIncomeFrequencyEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MeUpdateIncomeFrequencyEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$MeUpdate extends MeUpdate {
  @override
  final String? displayName;
  @override
  final MeUpdateLocaleEnum? locale;
  @override
  final String? timezone;
  @override
  final MeUpdateIncomeFrequencyEnum? incomeFrequency;
  @override
  final Date? incomeAnchor;

  factory _$MeUpdate([void Function(MeUpdateBuilder)? updates]) =>
      (MeUpdateBuilder()..update(updates))._build();

  _$MeUpdate._(
      {this.displayName,
      this.locale,
      this.timezone,
      this.incomeFrequency,
      this.incomeAnchor})
      : super._();
  @override
  MeUpdate rebuild(void Function(MeUpdateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MeUpdateBuilder toBuilder() => MeUpdateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MeUpdate &&
        displayName == other.displayName &&
        locale == other.locale &&
        timezone == other.timezone &&
        incomeFrequency == other.incomeFrequency &&
        incomeAnchor == other.incomeAnchor;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, displayName.hashCode);
    _$hash = $jc(_$hash, locale.hashCode);
    _$hash = $jc(_$hash, timezone.hashCode);
    _$hash = $jc(_$hash, incomeFrequency.hashCode);
    _$hash = $jc(_$hash, incomeAnchor.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MeUpdate')
          ..add('displayName', displayName)
          ..add('locale', locale)
          ..add('timezone', timezone)
          ..add('incomeFrequency', incomeFrequency)
          ..add('incomeAnchor', incomeAnchor))
        .toString();
  }
}

class MeUpdateBuilder implements Builder<MeUpdate, MeUpdateBuilder> {
  _$MeUpdate? _$v;

  String? _displayName;
  String? get displayName => _$this._displayName;
  set displayName(String? displayName) => _$this._displayName = displayName;

  MeUpdateLocaleEnum? _locale;
  MeUpdateLocaleEnum? get locale => _$this._locale;
  set locale(MeUpdateLocaleEnum? locale) => _$this._locale = locale;

  String? _timezone;
  String? get timezone => _$this._timezone;
  set timezone(String? timezone) => _$this._timezone = timezone;

  MeUpdateIncomeFrequencyEnum? _incomeFrequency;
  MeUpdateIncomeFrequencyEnum? get incomeFrequency => _$this._incomeFrequency;
  set incomeFrequency(MeUpdateIncomeFrequencyEnum? incomeFrequency) =>
      _$this._incomeFrequency = incomeFrequency;

  Date? _incomeAnchor;
  Date? get incomeAnchor => _$this._incomeAnchor;
  set incomeAnchor(Date? incomeAnchor) => _$this._incomeAnchor = incomeAnchor;

  MeUpdateBuilder() {
    MeUpdate._defaults(this);
  }

  MeUpdateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _displayName = $v.displayName;
      _locale = $v.locale;
      _timezone = $v.timezone;
      _incomeFrequency = $v.incomeFrequency;
      _incomeAnchor = $v.incomeAnchor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MeUpdate other) {
    _$v = other as _$MeUpdate;
  }

  @override
  void update(void Function(MeUpdateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MeUpdate build() => _build();

  _$MeUpdate _build() {
    final _$result = _$v ??
        _$MeUpdate._(
          displayName: displayName,
          locale: locale,
          timezone: timezone,
          incomeFrequency: incomeFrequency,
          incomeAnchor: incomeAnchor,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

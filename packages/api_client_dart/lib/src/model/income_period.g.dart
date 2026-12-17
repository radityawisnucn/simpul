// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'income_period.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const IncomePeriodFrequencyEnum _$incomePeriodFrequencyEnum_DAILY =
    const IncomePeriodFrequencyEnum._('DAILY');
const IncomePeriodFrequencyEnum _$incomePeriodFrequencyEnum_WEEKLY =
    const IncomePeriodFrequencyEnum._('WEEKLY');
const IncomePeriodFrequencyEnum _$incomePeriodFrequencyEnum_BIWEEKLY =
    const IncomePeriodFrequencyEnum._('BIWEEKLY');
const IncomePeriodFrequencyEnum _$incomePeriodFrequencyEnum_MONTHLY =
    const IncomePeriodFrequencyEnum._('MONTHLY');

IncomePeriodFrequencyEnum _$incomePeriodFrequencyEnumValueOf(String name) {
  switch (name) {
    case 'DAILY':
      return _$incomePeriodFrequencyEnum_DAILY;
    case 'WEEKLY':
      return _$incomePeriodFrequencyEnum_WEEKLY;
    case 'BIWEEKLY':
      return _$incomePeriodFrequencyEnum_BIWEEKLY;
    case 'MONTHLY':
      return _$incomePeriodFrequencyEnum_MONTHLY;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<IncomePeriodFrequencyEnum> _$incomePeriodFrequencyEnumValues =
    BuiltSet<IncomePeriodFrequencyEnum>(const <IncomePeriodFrequencyEnum>[
  _$incomePeriodFrequencyEnum_DAILY,
  _$incomePeriodFrequencyEnum_WEEKLY,
  _$incomePeriodFrequencyEnum_BIWEEKLY,
  _$incomePeriodFrequencyEnum_MONTHLY,
]);

Serializer<IncomePeriodFrequencyEnum> _$incomePeriodFrequencyEnumSerializer =
    _$IncomePeriodFrequencyEnumSerializer();

class _$IncomePeriodFrequencyEnumSerializer
    implements PrimitiveSerializer<IncomePeriodFrequencyEnum> {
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
  final Iterable<Type> types = const <Type>[IncomePeriodFrequencyEnum];
  @override
  final String wireName = 'IncomePeriodFrequencyEnum';

  @override
  Object serialize(Serializers serializers, IncomePeriodFrequencyEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  IncomePeriodFrequencyEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      IncomePeriodFrequencyEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$IncomePeriod extends IncomePeriod {
  @override
  final Date start;
  @override
  final Date end;
  @override
  final IncomePeriodFrequencyEnum frequency;

  factory _$IncomePeriod([void Function(IncomePeriodBuilder)? updates]) =>
      (IncomePeriodBuilder()..update(updates))._build();

  _$IncomePeriod._(
      {required this.start, required this.end, required this.frequency})
      : super._();
  @override
  IncomePeriod rebuild(void Function(IncomePeriodBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  IncomePeriodBuilder toBuilder() => IncomePeriodBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is IncomePeriod &&
        start == other.start &&
        end == other.end &&
        frequency == other.frequency;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, start.hashCode);
    _$hash = $jc(_$hash, end.hashCode);
    _$hash = $jc(_$hash, frequency.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'IncomePeriod')
          ..add('start', start)
          ..add('end', end)
          ..add('frequency', frequency))
        .toString();
  }
}

class IncomePeriodBuilder
    implements Builder<IncomePeriod, IncomePeriodBuilder> {
  _$IncomePeriod? _$v;

  Date? _start;
  Date? get start => _$this._start;
  set start(Date? start) => _$this._start = start;

  Date? _end;
  Date? get end => _$this._end;
  set end(Date? end) => _$this._end = end;

  IncomePeriodFrequencyEnum? _frequency;
  IncomePeriodFrequencyEnum? get frequency => _$this._frequency;
  set frequency(IncomePeriodFrequencyEnum? frequency) =>
      _$this._frequency = frequency;

  IncomePeriodBuilder() {
    IncomePeriod._defaults(this);
  }

  IncomePeriodBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _start = $v.start;
      _end = $v.end;
      _frequency = $v.frequency;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(IncomePeriod other) {
    _$v = other as _$IncomePeriod;
  }

  @override
  void update(void Function(IncomePeriodBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  IncomePeriod build() => _build();

  _$IncomePeriod _build() {
    final _$result = _$v ??
        _$IncomePeriod._(
          start: BuiltValueNullFieldError.checkNotNull(
              start, r'IncomePeriod', 'start'),
          end: BuiltValueNullFieldError.checkNotNull(
              end, r'IncomePeriod', 'end'),
          frequency: BuiltValueNullFieldError.checkNotNull(
              frequency, r'IncomePeriod', 'frequency'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

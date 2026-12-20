// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_ratio_kind.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ReportRatioKindKindEnum _$reportRatioKindKindEnum_NEEDS =
    const ReportRatioKindKindEnum._('NEEDS');
const ReportRatioKindKindEnum _$reportRatioKindKindEnum_WANTS =
    const ReportRatioKindKindEnum._('WANTS');
const ReportRatioKindKindEnum _$reportRatioKindKindEnum_SAVINGS =
    const ReportRatioKindKindEnum._('SAVINGS');

ReportRatioKindKindEnum _$reportRatioKindKindEnumValueOf(String name) {
  switch (name) {
    case 'NEEDS':
      return _$reportRatioKindKindEnum_NEEDS;
    case 'WANTS':
      return _$reportRatioKindKindEnum_WANTS;
    case 'SAVINGS':
      return _$reportRatioKindKindEnum_SAVINGS;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ReportRatioKindKindEnum> _$reportRatioKindKindEnumValues =
    BuiltSet<ReportRatioKindKindEnum>(const <ReportRatioKindKindEnum>[
  _$reportRatioKindKindEnum_NEEDS,
  _$reportRatioKindKindEnum_WANTS,
  _$reportRatioKindKindEnum_SAVINGS,
]);

Serializer<ReportRatioKindKindEnum> _$reportRatioKindKindEnumSerializer =
    _$ReportRatioKindKindEnumSerializer();

class _$ReportRatioKindKindEnumSerializer
    implements PrimitiveSerializer<ReportRatioKindKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'NEEDS': 'NEEDS',
    'WANTS': 'WANTS',
    'SAVINGS': 'SAVINGS',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'NEEDS': 'NEEDS',
    'WANTS': 'WANTS',
    'SAVINGS': 'SAVINGS',
  };

  @override
  final Iterable<Type> types = const <Type>[ReportRatioKindKindEnum];
  @override
  final String wireName = 'ReportRatioKindKindEnum';

  @override
  Object serialize(Serializers serializers, ReportRatioKindKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ReportRatioKindKindEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ReportRatioKindKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ReportRatioKind extends ReportRatioKind {
  @override
  final ReportRatioKindKindEnum kind;
  @override
  final int spentMinor;
  @override
  final int shareTenths;
  @override
  final int targetPercent;

  factory _$ReportRatioKind([void Function(ReportRatioKindBuilder)? updates]) =>
      (ReportRatioKindBuilder()..update(updates))._build();

  _$ReportRatioKind._(
      {required this.kind,
      required this.spentMinor,
      required this.shareTenths,
      required this.targetPercent})
      : super._();
  @override
  ReportRatioKind rebuild(void Function(ReportRatioKindBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ReportRatioKindBuilder toBuilder() => ReportRatioKindBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReportRatioKind &&
        kind == other.kind &&
        spentMinor == other.spentMinor &&
        shareTenths == other.shareTenths &&
        targetPercent == other.targetPercent;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, spentMinor.hashCode);
    _$hash = $jc(_$hash, shareTenths.hashCode);
    _$hash = $jc(_$hash, targetPercent.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ReportRatioKind')
          ..add('kind', kind)
          ..add('spentMinor', spentMinor)
          ..add('shareTenths', shareTenths)
          ..add('targetPercent', targetPercent))
        .toString();
  }
}

class ReportRatioKindBuilder
    implements Builder<ReportRatioKind, ReportRatioKindBuilder> {
  _$ReportRatioKind? _$v;

  ReportRatioKindKindEnum? _kind;
  ReportRatioKindKindEnum? get kind => _$this._kind;
  set kind(ReportRatioKindKindEnum? kind) => _$this._kind = kind;

  int? _spentMinor;
  int? get spentMinor => _$this._spentMinor;
  set spentMinor(int? spentMinor) => _$this._spentMinor = spentMinor;

  int? _shareTenths;
  int? get shareTenths => _$this._shareTenths;
  set shareTenths(int? shareTenths) => _$this._shareTenths = shareTenths;

  int? _targetPercent;
  int? get targetPercent => _$this._targetPercent;
  set targetPercent(int? targetPercent) =>
      _$this._targetPercent = targetPercent;

  ReportRatioKindBuilder() {
    ReportRatioKind._defaults(this);
  }

  ReportRatioKindBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _kind = $v.kind;
      _spentMinor = $v.spentMinor;
      _shareTenths = $v.shareTenths;
      _targetPercent = $v.targetPercent;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ReportRatioKind other) {
    _$v = other as _$ReportRatioKind;
  }

  @override
  void update(void Function(ReportRatioKindBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ReportRatioKind build() => _build();

  _$ReportRatioKind _build() {
    final _$result = _$v ??
        _$ReportRatioKind._(
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'ReportRatioKind', 'kind'),
          spentMinor: BuiltValueNullFieldError.checkNotNull(
              spentMinor, r'ReportRatioKind', 'spentMinor'),
          shareTenths: BuiltValueNullFieldError.checkNotNull(
              shareTenths, r'ReportRatioKind', 'shareTenths'),
          targetPercent: BuiltValueNullFieldError.checkNotNull(
              targetPercent, r'ReportRatioKind', 'targetPercent'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

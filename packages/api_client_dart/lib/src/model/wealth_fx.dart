//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'wealth_fx.g.dart';

/// WealthFx
///
/// Properties:
/// * [rate] - IDR per USD, a decimal string with at most ten decimals.
/// * [rateDate] - The date of the reference rate the converted figures used.
/// * [rateFetchedAt] - When that rate was last stored.
/// * [stale] - The rate date is more than four days old (FR-FX-03).
@BuiltValue()
abstract class WealthFx implements Built<WealthFx, WealthFxBuilder> {
  /// IDR per USD, a decimal string with at most ten decimals.
  @BuiltValueField(wireName: r'rate')
  String get rate;

  /// The date of the reference rate the converted figures used.
  @BuiltValueField(wireName: r'rateDate')
  Date get rateDate;

  /// When that rate was last stored.
  @BuiltValueField(wireName: r'rateFetchedAt')
  DateTime get rateFetchedAt;

  /// The rate date is more than four days old (FR-FX-03).
  @BuiltValueField(wireName: r'stale')
  bool get stale;

  WealthFx._();

  factory WealthFx([void updates(WealthFxBuilder b)]) = _$WealthFx;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(WealthFxBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<WealthFx> get serializer => _$WealthFxSerializer();
}

class _$WealthFxSerializer implements PrimitiveSerializer<WealthFx> {
  @override
  final Iterable<Type> types = const [WealthFx, _$WealthFx];

  @override
  final String wireName = r'WealthFx';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    WealthFx object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'rate';
    yield serializers.serialize(
      object.rate,
      specifiedType: const FullType(String),
    );
    yield r'rateDate';
    yield serializers.serialize(
      object.rateDate,
      specifiedType: const FullType(Date),
    );
    yield r'rateFetchedAt';
    yield serializers.serialize(
      object.rateFetchedAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'stale';
    yield serializers.serialize(
      object.stale,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    WealthFx object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required WealthFxBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'rate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.rate = valueDes;
          break;
        case r'rateDate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.rateDate = valueDes;
          break;
        case r'rateFetchedAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.rateFetchedAt = valueDes;
          break;
        case r'stale':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.stale = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  WealthFx deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = WealthFxBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}



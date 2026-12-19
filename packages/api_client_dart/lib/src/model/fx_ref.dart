//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'fx_ref.g.dart';

/// FxRef
///
/// Properties:
/// * [rate] - IDR per USD, a decimal string with at most ten decimals.
/// * [rateDate] 
/// * [stale] - The rate date is more than four days old (FR-FX-03).
@BuiltValue()
abstract class FxRef implements Built<FxRef, FxRefBuilder> {
  /// IDR per USD, a decimal string with at most ten decimals.
  @BuiltValueField(wireName: r'rate')
  String get rate;

  @BuiltValueField(wireName: r'rateDate')
  Date get rateDate;

  /// The rate date is more than four days old (FR-FX-03).
  @BuiltValueField(wireName: r'stale')
  bool get stale;

  FxRef._();

  factory FxRef([void updates(FxRefBuilder b)]) = _$FxRef;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FxRefBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<FxRef> get serializer => _$FxRefSerializer();
}

class _$FxRefSerializer implements PrimitiveSerializer<FxRef> {
  @override
  final Iterable<Type> types = const [FxRef, _$FxRef];

  @override
  final String wireName = r'FxRef';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    FxRef object, {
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
    yield r'stale';
    yield serializers.serialize(
      object.stale,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    FxRef object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required FxRefBuilder result,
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
  FxRef deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FxRefBuilder();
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



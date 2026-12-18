//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'fx_latest.g.dart';

/// FxLatest
///
/// Properties:
/// * [base_] 
/// * [quote] 
/// * [rate] - How many IDR one USD buys, a decimal string with at most ten decimals.
/// * [rateDate] 
/// * [source_] 
/// * [fetchedAt] 
/// * [stale] - The rate date is more than four days old (FR-FX-03).
@BuiltValue()
abstract class FxLatest implements Built<FxLatest, FxLatestBuilder> {
  @BuiltValueField(wireName: r'base')
  FxLatestBase_Enum get base_;
  // enum base_Enum {  USD,  };

  @BuiltValueField(wireName: r'quote')
  FxLatestQuoteEnum get quote;
  // enum quoteEnum {  IDR,  };

  /// How many IDR one USD buys, a decimal string with at most ten decimals.
  @BuiltValueField(wireName: r'rate')
  String get rate;

  @BuiltValueField(wireName: r'rateDate')
  Date get rateDate;

  @BuiltValueField(wireName: r'source')
  String get source_;

  @BuiltValueField(wireName: r'fetchedAt')
  DateTime get fetchedAt;

  /// The rate date is more than four days old (FR-FX-03).
  @BuiltValueField(wireName: r'stale')
  bool get stale;

  FxLatest._();

  factory FxLatest([void updates(FxLatestBuilder b)]) = _$FxLatest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FxLatestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<FxLatest> get serializer => _$FxLatestSerializer();
}

class _$FxLatestSerializer implements PrimitiveSerializer<FxLatest> {
  @override
  final Iterable<Type> types = const [FxLatest, _$FxLatest];

  @override
  final String wireName = r'FxLatest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    FxLatest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'base';
    yield serializers.serialize(
      object.base_,
      specifiedType: const FullType(FxLatestBase_Enum),
    );
    yield r'quote';
    yield serializers.serialize(
      object.quote,
      specifiedType: const FullType(FxLatestQuoteEnum),
    );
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
    yield r'source';
    yield serializers.serialize(
      object.source_,
      specifiedType: const FullType(String),
    );
    yield r'fetchedAt';
    yield serializers.serialize(
      object.fetchedAt,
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
    FxLatest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required FxLatestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'base':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(FxLatestBase_Enum),
          ) as FxLatestBase_Enum;
          result.base_ = valueDes;
          break;
        case r'quote':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(FxLatestQuoteEnum),
          ) as FxLatestQuoteEnum;
          result.quote = valueDes;
          break;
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
        case r'source':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.source_ = valueDes;
          break;
        case r'fetchedAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.fetchedAt = valueDes;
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
  FxLatest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FxLatestBuilder();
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


class FxLatestBase_Enum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'USD')
  static const FxLatestBase_Enum USD = _$fxLatestBaseEnum_USD;

  static Serializer<FxLatestBase_Enum> get serializer => _$fxLatestBaseEnumSerializer;

  const FxLatestBase_Enum._(String name): super(name);

  static BuiltSet<FxLatestBase_Enum> get values => _$fxLatestBaseEnumValues;
  static FxLatestBase_Enum valueOf(String name) => _$fxLatestBaseEnumValueOf(name);
}

class FxLatestQuoteEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'IDR')
  static const FxLatestQuoteEnum IDR = _$fxLatestQuoteEnum_IDR;

  static Serializer<FxLatestQuoteEnum> get serializer => _$fxLatestQuoteEnumSerializer;

  const FxLatestQuoteEnum._(String name): super(name);

  static BuiltSet<FxLatestQuoteEnum> get values => _$fxLatestQuoteEnumValues;
  static FxLatestQuoteEnum valueOf(String name) => _$fxLatestQuoteEnumValueOf(name);
}


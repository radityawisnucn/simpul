//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'me_update.g.dart';

/// MeUpdate
///
/// Properties:
/// * [displayName] 
/// * [locale] 
/// * [timezone] - IANA timezone name
/// * [incomeFrequency] 
/// * [incomeAnchor] 
@BuiltValue()
abstract class MeUpdate implements Built<MeUpdate, MeUpdateBuilder> {
  @BuiltValueField(wireName: r'displayName')
  String? get displayName;

  @BuiltValueField(wireName: r'locale')
  MeUpdateLocaleEnum? get locale;
  // enum localeEnum {  id,  en,  };

  /// IANA timezone name
  @BuiltValueField(wireName: r'timezone')
  String? get timezone;

  @BuiltValueField(wireName: r'incomeFrequency')
  MeUpdateIncomeFrequencyEnum? get incomeFrequency;
  // enum incomeFrequencyEnum {  DAILY,  WEEKLY,  BIWEEKLY,  MONTHLY,  };

  @BuiltValueField(wireName: r'incomeAnchor')
  Date? get incomeAnchor;

  MeUpdate._();

  factory MeUpdate([void updates(MeUpdateBuilder b)]) = _$MeUpdate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MeUpdateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MeUpdate> get serializer => _$MeUpdateSerializer();
}

class _$MeUpdateSerializer implements PrimitiveSerializer<MeUpdate> {
  @override
  final Iterable<Type> types = const [MeUpdate, _$MeUpdate];

  @override
  final String wireName = r'MeUpdate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MeUpdate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.displayName != null) {
      yield r'displayName';
      yield serializers.serialize(
        object.displayName,
        specifiedType: const FullType(String),
      );
    }
    if (object.locale != null) {
      yield r'locale';
      yield serializers.serialize(
        object.locale,
        specifiedType: const FullType(MeUpdateLocaleEnum),
      );
    }
    if (object.timezone != null) {
      yield r'timezone';
      yield serializers.serialize(
        object.timezone,
        specifiedType: const FullType(String),
      );
    }
    if (object.incomeFrequency != null) {
      yield r'incomeFrequency';
      yield serializers.serialize(
        object.incomeFrequency,
        specifiedType: const FullType(MeUpdateIncomeFrequencyEnum),
      );
    }
    if (object.incomeAnchor != null) {
      yield r'incomeAnchor';
      yield serializers.serialize(
        object.incomeAnchor,
        specifiedType: const FullType(Date),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    MeUpdate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MeUpdateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'displayName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.displayName = valueDes;
          break;
        case r'locale':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(MeUpdateLocaleEnum),
          ) as MeUpdateLocaleEnum?;
          if (valueDes == null) continue;
          result.locale = valueDes;
          break;
        case r'timezone':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.timezone = valueDes;
          break;
        case r'incomeFrequency':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(MeUpdateIncomeFrequencyEnum),
          ) as MeUpdateIncomeFrequencyEnum?;
          if (valueDes == null) continue;
          result.incomeFrequency = valueDes;
          break;
        case r'incomeAnchor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Date),
          ) as Date?;
          if (valueDes == null) continue;
          result.incomeAnchor = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MeUpdate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MeUpdateBuilder();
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


class MeUpdateLocaleEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'id')
  static const MeUpdateLocaleEnum id = _$meUpdateLocaleEnum_id;
  @BuiltValueEnumConst(wireName: r'en')
  static const MeUpdateLocaleEnum en = _$meUpdateLocaleEnum_en;

  static Serializer<MeUpdateLocaleEnum> get serializer => _$meUpdateLocaleEnumSerializer;

  const MeUpdateLocaleEnum._(String name): super(name);

  static BuiltSet<MeUpdateLocaleEnum> get values => _$meUpdateLocaleEnumValues;
  static MeUpdateLocaleEnum valueOf(String name) => _$meUpdateLocaleEnumValueOf(name);
}

class MeUpdateIncomeFrequencyEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'DAILY')
  static const MeUpdateIncomeFrequencyEnum DAILY = _$meUpdateIncomeFrequencyEnum_DAILY;
  @BuiltValueEnumConst(wireName: r'WEEKLY')
  static const MeUpdateIncomeFrequencyEnum WEEKLY = _$meUpdateIncomeFrequencyEnum_WEEKLY;
  @BuiltValueEnumConst(wireName: r'BIWEEKLY')
  static const MeUpdateIncomeFrequencyEnum BIWEEKLY = _$meUpdateIncomeFrequencyEnum_BIWEEKLY;
  @BuiltValueEnumConst(wireName: r'MONTHLY')
  static const MeUpdateIncomeFrequencyEnum MONTHLY = _$meUpdateIncomeFrequencyEnum_MONTHLY;

  static Serializer<MeUpdateIncomeFrequencyEnum> get serializer => _$meUpdateIncomeFrequencyEnumSerializer;

  const MeUpdateIncomeFrequencyEnum._(String name): super(name);

  static BuiltSet<MeUpdateIncomeFrequencyEnum> get values => _$meUpdateIncomeFrequencyEnumValues;
  static MeUpdateIncomeFrequencyEnum valueOf(String name) => _$meUpdateIncomeFrequencyEnumValueOf(name);
}


//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/ratio.dart';
import 'package:simpul_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'me.g.dart';

/// Me
///
/// Properties:
/// * [id] 
/// * [displayName] 
/// * [email] 
/// * [role] 
/// * [locale] 
/// * [baseCurrency] 
/// * [timezone] - IANA timezone name
/// * [incomeFrequency] 
/// * [incomeAnchor] 
/// * [ratio] 
/// * [isOnboarded] 
/// * [isDemo] 
/// * [hasPassword] 
/// * [hasGoogle] 
/// * [demoExpiresAt] 
/// * [spaceName] - Name of the Space this session is in; null in the main one. `id` is the Space's own user id.
@BuiltValue()
abstract class Me implements Built<Me, MeBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'displayName')
  String get displayName;

  @BuiltValueField(wireName: r'email')
  String? get email;

  @BuiltValueField(wireName: r'role')
  MeRoleEnum get role;
  // enum roleEnum {  USER,  DEMO,  ADMIN,  };

  @BuiltValueField(wireName: r'locale')
  MeLocaleEnum get locale;
  // enum localeEnum {  id,  en,  };

  @BuiltValueField(wireName: r'baseCurrency')
  MeBaseCurrencyEnum get baseCurrency;
  // enum baseCurrencyEnum {  IDR,  USD,  };

  /// IANA timezone name
  @BuiltValueField(wireName: r'timezone')
  String get timezone;

  @BuiltValueField(wireName: r'incomeFrequency')
  MeIncomeFrequencyEnum? get incomeFrequency;
  // enum incomeFrequencyEnum {  DAILY,  WEEKLY,  BIWEEKLY,  MONTHLY,  };

  @BuiltValueField(wireName: r'incomeAnchor')
  Date? get incomeAnchor;

  @BuiltValueField(wireName: r'ratio')
  Ratio get ratio;

  @BuiltValueField(wireName: r'isOnboarded')
  bool get isOnboarded;

  @BuiltValueField(wireName: r'isDemo')
  bool get isDemo;

  @BuiltValueField(wireName: r'hasPassword')
  bool get hasPassword;

  @BuiltValueField(wireName: r'hasGoogle')
  bool get hasGoogle;

  @BuiltValueField(wireName: r'demoExpiresAt')
  DateTime? get demoExpiresAt;

  /// Name of the Space this session is in; null in the main one. `id` is the Space's own user id.
  @BuiltValueField(wireName: r'spaceName')
  String? get spaceName;

  Me._();

  factory Me([void updates(MeBuilder b)]) = _$Me;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MeBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Me> get serializer => _$MeSerializer();
}

class _$MeSerializer implements PrimitiveSerializer<Me> {
  @override
  final Iterable<Type> types = const [Me, _$Me];

  @override
  final String wireName = r'Me';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Me object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'displayName';
    yield serializers.serialize(
      object.displayName,
      specifiedType: const FullType(String),
    );
    yield r'email';
    yield object.email == null ? null : serializers.serialize(
      object.email,
      specifiedType: const FullType.nullable(String),
    );
    yield r'role';
    yield serializers.serialize(
      object.role,
      specifiedType: const FullType(MeRoleEnum),
    );
    yield r'locale';
    yield serializers.serialize(
      object.locale,
      specifiedType: const FullType(MeLocaleEnum),
    );
    yield r'baseCurrency';
    yield serializers.serialize(
      object.baseCurrency,
      specifiedType: const FullType(MeBaseCurrencyEnum),
    );
    yield r'timezone';
    yield serializers.serialize(
      object.timezone,
      specifiedType: const FullType(String),
    );
    yield r'incomeFrequency';
    yield object.incomeFrequency == null ? null : serializers.serialize(
      object.incomeFrequency,
      specifiedType: const FullType.nullable(MeIncomeFrequencyEnum),
    );
    yield r'incomeAnchor';
    yield object.incomeAnchor == null ? null : serializers.serialize(
      object.incomeAnchor,
      specifiedType: const FullType.nullable(Date),
    );
    yield r'ratio';
    yield serializers.serialize(
      object.ratio,
      specifiedType: const FullType(Ratio),
    );
    yield r'isOnboarded';
    yield serializers.serialize(
      object.isOnboarded,
      specifiedType: const FullType(bool),
    );
    yield r'isDemo';
    yield serializers.serialize(
      object.isDemo,
      specifiedType: const FullType(bool),
    );
    yield r'hasPassword';
    yield serializers.serialize(
      object.hasPassword,
      specifiedType: const FullType(bool),
    );
    yield r'hasGoogle';
    yield serializers.serialize(
      object.hasGoogle,
      specifiedType: const FullType(bool),
    );
    yield r'demoExpiresAt';
    yield object.demoExpiresAt == null ? null : serializers.serialize(
      object.demoExpiresAt,
      specifiedType: const FullType.nullable(DateTime),
    );
    yield r'spaceName';
    yield object.spaceName == null ? null : serializers.serialize(
      object.spaceName,
      specifiedType: const FullType.nullable(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Me object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MeBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'displayName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.displayName = valueDes;
          break;
        case r'email':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.email = valueDes;
          break;
        case r'role':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MeRoleEnum),
          ) as MeRoleEnum;
          result.role = valueDes;
          break;
        case r'locale':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MeLocaleEnum),
          ) as MeLocaleEnum;
          result.locale = valueDes;
          break;
        case r'baseCurrency':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MeBaseCurrencyEnum),
          ) as MeBaseCurrencyEnum;
          result.baseCurrency = valueDes;
          break;
        case r'timezone':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.timezone = valueDes;
          break;
        case r'incomeFrequency':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(MeIncomeFrequencyEnum),
          ) as MeIncomeFrequencyEnum?;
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
        case r'ratio':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Ratio),
          ) as Ratio;
          result.ratio.replace(valueDes);
          break;
        case r'isOnboarded':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.isOnboarded = valueDes;
          break;
        case r'isDemo':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.isDemo = valueDes;
          break;
        case r'hasPassword':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.hasPassword = valueDes;
          break;
        case r'hasGoogle':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.hasGoogle = valueDes;
          break;
        case r'demoExpiresAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.demoExpiresAt = valueDes;
          break;
        case r'spaceName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.spaceName = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Me deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MeBuilder();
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


class MeRoleEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'USER')
  static const MeRoleEnum USER = _$meRoleEnum_USER;
  @BuiltValueEnumConst(wireName: r'DEMO')
  static const MeRoleEnum DEMO = _$meRoleEnum_DEMO;
  @BuiltValueEnumConst(wireName: r'ADMIN')
  static const MeRoleEnum ADMIN = _$meRoleEnum_ADMIN;

  static Serializer<MeRoleEnum> get serializer => _$meRoleEnumSerializer;

  const MeRoleEnum._(String name): super(name);

  static BuiltSet<MeRoleEnum> get values => _$meRoleEnumValues;
  static MeRoleEnum valueOf(String name) => _$meRoleEnumValueOf(name);
}

class MeLocaleEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'id')
  static const MeLocaleEnum id = _$meLocaleEnum_id;
  @BuiltValueEnumConst(wireName: r'en')
  static const MeLocaleEnum en = _$meLocaleEnum_en;

  static Serializer<MeLocaleEnum> get serializer => _$meLocaleEnumSerializer;

  const MeLocaleEnum._(String name): super(name);

  static BuiltSet<MeLocaleEnum> get values => _$meLocaleEnumValues;
  static MeLocaleEnum valueOf(String name) => _$meLocaleEnumValueOf(name);
}

class MeBaseCurrencyEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'IDR')
  static const MeBaseCurrencyEnum IDR = _$meBaseCurrencyEnum_IDR;
  @BuiltValueEnumConst(wireName: r'USD')
  static const MeBaseCurrencyEnum USD = _$meBaseCurrencyEnum_USD;

  static Serializer<MeBaseCurrencyEnum> get serializer => _$meBaseCurrencyEnumSerializer;

  const MeBaseCurrencyEnum._(String name): super(name);

  static BuiltSet<MeBaseCurrencyEnum> get values => _$meBaseCurrencyEnumValues;
  static MeBaseCurrencyEnum valueOf(String name) => _$meBaseCurrencyEnumValueOf(name);
}

class MeIncomeFrequencyEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'DAILY')
  static const MeIncomeFrequencyEnum DAILY = _$meIncomeFrequencyEnum_DAILY;
  @BuiltValueEnumConst(wireName: r'WEEKLY')
  static const MeIncomeFrequencyEnum WEEKLY = _$meIncomeFrequencyEnum_WEEKLY;
  @BuiltValueEnumConst(wireName: r'BIWEEKLY')
  static const MeIncomeFrequencyEnum BIWEEKLY = _$meIncomeFrequencyEnum_BIWEEKLY;
  @BuiltValueEnumConst(wireName: r'MONTHLY')
  static const MeIncomeFrequencyEnum MONTHLY = _$meIncomeFrequencyEnum_MONTHLY;

  static Serializer<MeIncomeFrequencyEnum> get serializer => _$meIncomeFrequencyEnumSerializer;

  const MeIncomeFrequencyEnum._(String name): super(name);

  static BuiltSet<MeIncomeFrequencyEnum> get values => _$meIncomeFrequencyEnumValues;
  static MeIncomeFrequencyEnum valueOf(String name) => _$meIncomeFrequencyEnumValueOf(name);
}


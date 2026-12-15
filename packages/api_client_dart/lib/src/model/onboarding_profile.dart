//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/currency.dart';
import 'package:simpul_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'onboarding_profile.g.dart';

/// OnboardingProfile
///
/// Properties:
/// * [locale] 
/// * [baseCurrency] 
/// * [timezone] - IANA timezone name; absent keeps the stored one.
/// * [incomeFrequency] 
/// * [incomeAnchor] - Required unless incomeFrequency is DAILY.
@BuiltValue()
abstract class OnboardingProfile implements Built<OnboardingProfile, OnboardingProfileBuilder> {
  @BuiltValueField(wireName: r'locale')
  OnboardingProfileLocaleEnum get locale;
  // enum localeEnum {  id,  en,  };

  @BuiltValueField(wireName: r'baseCurrency')
  Currency get baseCurrency;
  // enum baseCurrencyEnum {  IDR,  USD,  };

  /// IANA timezone name; absent keeps the stored one.
  @BuiltValueField(wireName: r'timezone')
  String? get timezone;

  @BuiltValueField(wireName: r'incomeFrequency')
  OnboardingProfileIncomeFrequencyEnum get incomeFrequency;
  // enum incomeFrequencyEnum {  DAILY,  WEEKLY,  BIWEEKLY,  MONTHLY,  };

  /// Required unless incomeFrequency is DAILY.
  @BuiltValueField(wireName: r'incomeAnchor')
  Date? get incomeAnchor;

  OnboardingProfile._();

  factory OnboardingProfile([void updates(OnboardingProfileBuilder b)]) = _$OnboardingProfile;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OnboardingProfileBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<OnboardingProfile> get serializer => _$OnboardingProfileSerializer();
}

class _$OnboardingProfileSerializer implements PrimitiveSerializer<OnboardingProfile> {
  @override
  final Iterable<Type> types = const [OnboardingProfile, _$OnboardingProfile];

  @override
  final String wireName = r'OnboardingProfile';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OnboardingProfile object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'locale';
    yield serializers.serialize(
      object.locale,
      specifiedType: const FullType(OnboardingProfileLocaleEnum),
    );
    yield r'baseCurrency';
    yield serializers.serialize(
      object.baseCurrency,
      specifiedType: const FullType(Currency),
    );
    if (object.timezone != null) {
      yield r'timezone';
      yield serializers.serialize(
        object.timezone,
        specifiedType: const FullType(String),
      );
    }
    yield r'incomeFrequency';
    yield serializers.serialize(
      object.incomeFrequency,
      specifiedType: const FullType(OnboardingProfileIncomeFrequencyEnum),
    );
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
    OnboardingProfile object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required OnboardingProfileBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'locale':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(OnboardingProfileLocaleEnum),
          ) as OnboardingProfileLocaleEnum;
          result.locale = valueDes;
          break;
        case r'baseCurrency':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Currency),
          ) as Currency;
          result.baseCurrency = valueDes;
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
            specifiedType: const FullType(OnboardingProfileIncomeFrequencyEnum),
          ) as OnboardingProfileIncomeFrequencyEnum;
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
  OnboardingProfile deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OnboardingProfileBuilder();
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


class OnboardingProfileLocaleEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'id')
  static const OnboardingProfileLocaleEnum id = _$onboardingProfileLocaleEnum_id;
  @BuiltValueEnumConst(wireName: r'en')
  static const OnboardingProfileLocaleEnum en = _$onboardingProfileLocaleEnum_en;

  static Serializer<OnboardingProfileLocaleEnum> get serializer => _$onboardingProfileLocaleEnumSerializer;

  const OnboardingProfileLocaleEnum._(String name): super(name);

  static BuiltSet<OnboardingProfileLocaleEnum> get values => _$onboardingProfileLocaleEnumValues;
  static OnboardingProfileLocaleEnum valueOf(String name) => _$onboardingProfileLocaleEnumValueOf(name);
}

class OnboardingProfileIncomeFrequencyEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'DAILY')
  static const OnboardingProfileIncomeFrequencyEnum DAILY = _$onboardingProfileIncomeFrequencyEnum_DAILY;
  @BuiltValueEnumConst(wireName: r'WEEKLY')
  static const OnboardingProfileIncomeFrequencyEnum WEEKLY = _$onboardingProfileIncomeFrequencyEnum_WEEKLY;
  @BuiltValueEnumConst(wireName: r'BIWEEKLY')
  static const OnboardingProfileIncomeFrequencyEnum BIWEEKLY = _$onboardingProfileIncomeFrequencyEnum_BIWEEKLY;
  @BuiltValueEnumConst(wireName: r'MONTHLY')
  static const OnboardingProfileIncomeFrequencyEnum MONTHLY = _$onboardingProfileIncomeFrequencyEnum_MONTHLY;

  static Serializer<OnboardingProfileIncomeFrequencyEnum> get serializer => _$onboardingProfileIncomeFrequencyEnumSerializer;

  const OnboardingProfileIncomeFrequencyEnum._(String name): super(name);

  static BuiltSet<OnboardingProfileIncomeFrequencyEnum> get values => _$onboardingProfileIncomeFrequencyEnumValues;
  static OnboardingProfileIncomeFrequencyEnum valueOf(String name) => _$onboardingProfileIncomeFrequencyEnumValueOf(name);
}


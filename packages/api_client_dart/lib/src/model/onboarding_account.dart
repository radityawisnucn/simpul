//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/currency.dart';
import 'package:simpul_api/src/model/account_type.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'onboarding_account.g.dart';

/// OnboardingAccount
///
/// Properties:
/// * [clientRef] 
/// * [parentRef] - clientRef of an earlier Wallet entry; makes this entry a Pocket.
/// * [type] 
/// * [institutionCode] 
/// * [institutionName] 
/// * [name] 
/// * [cardDesign] - The card art picked for a Wallet, lowercase words joined by hyphens; absent shows the default. 400 NOT_ALLOWED on a Pocket.
/// * [currency] 
/// * [isBudgeted] 
/// * [openingBalanceMinor] 
@BuiltValue()
abstract class OnboardingAccount implements Built<OnboardingAccount, OnboardingAccountBuilder> {
  @BuiltValueField(wireName: r'clientRef')
  String get clientRef;

  /// clientRef of an earlier Wallet entry; makes this entry a Pocket.
  @BuiltValueField(wireName: r'parentRef')
  String? get parentRef;

  @BuiltValueField(wireName: r'type')
  AccountType? get type;
  // enum typeEnum {  BANK,  EWALLET,  CASH,  };

  @BuiltValueField(wireName: r'institutionCode')
  String? get institutionCode;

  @BuiltValueField(wireName: r'institutionName')
  String? get institutionName;

  @BuiltValueField(wireName: r'name')
  String get name;

  /// The card art picked for a Wallet, lowercase words joined by hyphens; absent shows the default. 400 NOT_ALLOWED on a Pocket.
  @BuiltValueField(wireName: r'cardDesign')
  String? get cardDesign;

  @BuiltValueField(wireName: r'currency')
  Currency? get currency;
  // enum currencyEnum {  IDR,  USD,  };

  @BuiltValueField(wireName: r'isBudgeted')
  bool? get isBudgeted;

  @BuiltValueField(wireName: r'openingBalanceMinor')
  int? get openingBalanceMinor;

  OnboardingAccount._();

  factory OnboardingAccount([void updates(OnboardingAccountBuilder b)]) = _$OnboardingAccount;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OnboardingAccountBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<OnboardingAccount> get serializer => _$OnboardingAccountSerializer();
}

class _$OnboardingAccountSerializer implements PrimitiveSerializer<OnboardingAccount> {
  @override
  final Iterable<Type> types = const [OnboardingAccount, _$OnboardingAccount];

  @override
  final String wireName = r'OnboardingAccount';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OnboardingAccount object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'clientRef';
    yield serializers.serialize(
      object.clientRef,
      specifiedType: const FullType(String),
    );
    if (object.parentRef != null) {
      yield r'parentRef';
      yield serializers.serialize(
        object.parentRef,
        specifiedType: const FullType(String),
      );
    }
    if (object.type != null) {
      yield r'type';
      yield serializers.serialize(
        object.type,
        specifiedType: const FullType(AccountType),
      );
    }
    if (object.institutionCode != null) {
      yield r'institutionCode';
      yield serializers.serialize(
        object.institutionCode,
        specifiedType: const FullType(String),
      );
    }
    if (object.institutionName != null) {
      yield r'institutionName';
      yield serializers.serialize(
        object.institutionName,
        specifiedType: const FullType(String),
      );
    }
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    if (object.cardDesign != null) {
      yield r'cardDesign';
      yield serializers.serialize(
        object.cardDesign,
        specifiedType: const FullType(String),
      );
    }
    if (object.currency != null) {
      yield r'currency';
      yield serializers.serialize(
        object.currency,
        specifiedType: const FullType(Currency),
      );
    }
    if (object.isBudgeted != null) {
      yield r'isBudgeted';
      yield serializers.serialize(
        object.isBudgeted,
        specifiedType: const FullType(bool),
      );
    }
    if (object.openingBalanceMinor != null) {
      yield r'openingBalanceMinor';
      yield serializers.serialize(
        object.openingBalanceMinor,
        specifiedType: const FullType(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    OnboardingAccount object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required OnboardingAccountBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'clientRef':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.clientRef = valueDes;
          break;
        case r'parentRef':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.parentRef = valueDes;
          break;
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(AccountType),
          ) as AccountType?;
          if (valueDes == null) continue;
          result.type = valueDes;
          break;
        case r'institutionCode':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.institutionCode = valueDes;
          break;
        case r'institutionName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.institutionName = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'cardDesign':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.cardDesign = valueDes;
          break;
        case r'currency':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Currency),
          ) as Currency?;
          if (valueDes == null) continue;
          result.currency = valueDes;
          break;
        case r'isBudgeted':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.isBudgeted = valueDes;
          break;
        case r'openingBalanceMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.openingBalanceMinor = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  OnboardingAccount deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OnboardingAccountBuilder();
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



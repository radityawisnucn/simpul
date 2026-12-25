//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'onboarding_recurring_item.g.dart';

/// OnboardingRecurringItem
///
/// Properties:
/// * [name] 
/// * [accountRef] - A budgeted Pocket, or a budgeted Wallet without Pockets.
/// * [envelopeRef] 
/// * [amountMinor] 
/// * [dueDay] - 1 to 31; a shorter month clamps to its last day.
@BuiltValue()
abstract class OnboardingRecurringItem implements Built<OnboardingRecurringItem, OnboardingRecurringItemBuilder> {
  @BuiltValueField(wireName: r'name')
  String get name;

  /// A budgeted Pocket, or a budgeted Wallet without Pockets.
  @BuiltValueField(wireName: r'accountRef')
  String get accountRef;

  @BuiltValueField(wireName: r'envelopeRef')
  String get envelopeRef;

  @BuiltValueField(wireName: r'amountMinor')
  int get amountMinor;

  /// 1 to 31; a shorter month clamps to its last day.
  @BuiltValueField(wireName: r'dueDay')
  int get dueDay;

  OnboardingRecurringItem._();

  factory OnboardingRecurringItem([void updates(OnboardingRecurringItemBuilder b)]) = _$OnboardingRecurringItem;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OnboardingRecurringItemBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<OnboardingRecurringItem> get serializer => _$OnboardingRecurringItemSerializer();
}

class _$OnboardingRecurringItemSerializer implements PrimitiveSerializer<OnboardingRecurringItem> {
  @override
  final Iterable<Type> types = const [OnboardingRecurringItem, _$OnboardingRecurringItem];

  @override
  final String wireName = r'OnboardingRecurringItem';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OnboardingRecurringItem object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'accountRef';
    yield serializers.serialize(
      object.accountRef,
      specifiedType: const FullType(String),
    );
    yield r'envelopeRef';
    yield serializers.serialize(
      object.envelopeRef,
      specifiedType: const FullType(String),
    );
    yield r'amountMinor';
    yield serializers.serialize(
      object.amountMinor,
      specifiedType: const FullType(int),
    );
    yield r'dueDay';
    yield serializers.serialize(
      object.dueDay,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    OnboardingRecurringItem object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required OnboardingRecurringItemBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'accountRef':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.accountRef = valueDes;
          break;
        case r'envelopeRef':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.envelopeRef = valueDes;
          break;
        case r'amountMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.amountMinor = valueDes;
          break;
        case r'dueDay':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.dueDay = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  OnboardingRecurringItem deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OnboardingRecurringItemBuilder();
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



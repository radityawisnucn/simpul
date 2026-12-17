//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'account_adjust.g.dart';

/// AccountAdjust
///
/// Properties:
/// * [balanceMinor] - What the account really holds.
/// * [note] 
@BuiltValue()
abstract class AccountAdjust implements Built<AccountAdjust, AccountAdjustBuilder> {
  /// What the account really holds.
  @BuiltValueField(wireName: r'balanceMinor')
  int get balanceMinor;

  @BuiltValueField(wireName: r'note')
  String? get note;

  AccountAdjust._();

  factory AccountAdjust([void updates(AccountAdjustBuilder b)]) = _$AccountAdjust;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AccountAdjustBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AccountAdjust> get serializer => _$AccountAdjustSerializer();
}

class _$AccountAdjustSerializer implements PrimitiveSerializer<AccountAdjust> {
  @override
  final Iterable<Type> types = const [AccountAdjust, _$AccountAdjust];

  @override
  final String wireName = r'AccountAdjust';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AccountAdjust object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'balanceMinor';
    yield serializers.serialize(
      object.balanceMinor,
      specifiedType: const FullType(int),
    );
    if (object.note != null) {
      yield r'note';
      yield serializers.serialize(
        object.note,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AccountAdjust object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AccountAdjustBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'balanceMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.balanceMinor = valueDes;
          break;
        case r'note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.note = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AccountAdjust deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AccountAdjustBuilder();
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



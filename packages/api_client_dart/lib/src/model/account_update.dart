//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'account_update.g.dart';

/// Partial update; all fields except version are optional. institutionName without institutionCode clears the Wallet's institutionCode to null; send both to keep a code. institutionCode without institutionName is 400 REQUIRED on institutionName.
///
/// Properties:
/// * [version] 
/// * [name] 
/// * [color] 
/// * [institutionCode] 
/// * [institutionName] 
/// * [cardDesign] - Lowercase words joined by hyphens; an empty string goes back to the default. 400 NOT_ALLOWED on a Pocket.
/// * [sortOrder] 
/// * [isBudgeted] 
@BuiltValue()
abstract class AccountUpdate implements Built<AccountUpdate, AccountUpdateBuilder> {
  @BuiltValueField(wireName: r'version')
  int get version;

  @BuiltValueField(wireName: r'name')
  String? get name;

  @BuiltValueField(wireName: r'color')
  String? get color;

  @BuiltValueField(wireName: r'institutionCode')
  String? get institutionCode;

  @BuiltValueField(wireName: r'institutionName')
  String? get institutionName;

  /// Lowercase words joined by hyphens; an empty string goes back to the default. 400 NOT_ALLOWED on a Pocket.
  @BuiltValueField(wireName: r'cardDesign')
  String? get cardDesign;

  @BuiltValueField(wireName: r'sortOrder')
  int? get sortOrder;

  @BuiltValueField(wireName: r'isBudgeted')
  bool? get isBudgeted;

  AccountUpdate._();

  factory AccountUpdate([void updates(AccountUpdateBuilder b)]) = _$AccountUpdate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AccountUpdateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AccountUpdate> get serializer => _$AccountUpdateSerializer();
}

class _$AccountUpdateSerializer implements PrimitiveSerializer<AccountUpdate> {
  @override
  final Iterable<Type> types = const [AccountUpdate, _$AccountUpdate];

  @override
  final String wireName = r'AccountUpdate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AccountUpdate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'version';
    yield serializers.serialize(
      object.version,
      specifiedType: const FullType(int),
    );
    if (object.name != null) {
      yield r'name';
      yield serializers.serialize(
        object.name,
        specifiedType: const FullType(String),
      );
    }
    if (object.color != null) {
      yield r'color';
      yield serializers.serialize(
        object.color,
        specifiedType: const FullType(String),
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
    if (object.cardDesign != null) {
      yield r'cardDesign';
      yield serializers.serialize(
        object.cardDesign,
        specifiedType: const FullType(String),
      );
    }
    if (object.sortOrder != null) {
      yield r'sortOrder';
      yield serializers.serialize(
        object.sortOrder,
        specifiedType: const FullType(int),
      );
    }
    if (object.isBudgeted != null) {
      yield r'isBudgeted';
      yield serializers.serialize(
        object.isBudgeted,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AccountUpdate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AccountUpdateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.version = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.name = valueDes;
          break;
        case r'color':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.color = valueDes;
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
        case r'cardDesign':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.cardDesign = valueDes;
          break;
        case r'sortOrder':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.sortOrder = valueDes;
          break;
        case r'isBudgeted':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.isBudgeted = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AccountUpdate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AccountUpdateBuilder();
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



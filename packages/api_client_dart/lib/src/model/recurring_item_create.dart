//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/recurring_kind.dart';
import 'package:simpul_api/src/model/date.dart';
import 'package:simpul_api/src/model/recurring_cycle.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'recurring_item_create.g.dart';

/// RecurringItemCreate
///
/// Properties:
/// * [kind] 
/// * [name] - Trimmed, 1 to 60 characters.
/// * [amountMinor] - 1 to 999999999999.
/// * [accountId] 
/// * [envelopeId] 
/// * [categoryId] 
/// * [cycle] 
/// * [anchorDate] 
/// * [note] - Trimmed, 140 characters at most.
@BuiltValue()
abstract class RecurringItemCreate implements Built<RecurringItemCreate, RecurringItemCreateBuilder> {
  @BuiltValueField(wireName: r'kind')
  RecurringKind get kind;
  // enum kindEnum {  EXPENSE,  INCOME,  };

  /// Trimmed, 1 to 60 characters.
  @BuiltValueField(wireName: r'name')
  String get name;

  /// 1 to 999999999999.
  @BuiltValueField(wireName: r'amountMinor')
  int get amountMinor;

  @BuiltValueField(wireName: r'accountId')
  String get accountId;

  @BuiltValueField(wireName: r'envelopeId')
  String? get envelopeId;

  @BuiltValueField(wireName: r'categoryId')
  String? get categoryId;

  @BuiltValueField(wireName: r'cycle')
  RecurringCycle get cycle;
  // enum cycleEnum {  WEEKLY,  BIWEEKLY,  MONTHLY,  QUARTERLY,  YEARLY,  };

  @BuiltValueField(wireName: r'anchorDate')
  Date get anchorDate;

  /// Trimmed, 140 characters at most.
  @BuiltValueField(wireName: r'note')
  String? get note;

  RecurringItemCreate._();

  factory RecurringItemCreate([void updates(RecurringItemCreateBuilder b)]) = _$RecurringItemCreate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RecurringItemCreateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RecurringItemCreate> get serializer => _$RecurringItemCreateSerializer();
}

class _$RecurringItemCreateSerializer implements PrimitiveSerializer<RecurringItemCreate> {
  @override
  final Iterable<Type> types = const [RecurringItemCreate, _$RecurringItemCreate];

  @override
  final String wireName = r'RecurringItemCreate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RecurringItemCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(RecurringKind),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'amountMinor';
    yield serializers.serialize(
      object.amountMinor,
      specifiedType: const FullType(int),
    );
    yield r'accountId';
    yield serializers.serialize(
      object.accountId,
      specifiedType: const FullType(String),
    );
    if (object.envelopeId != null) {
      yield r'envelopeId';
      yield serializers.serialize(
        object.envelopeId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.categoryId != null) {
      yield r'categoryId';
      yield serializers.serialize(
        object.categoryId,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'cycle';
    yield serializers.serialize(
      object.cycle,
      specifiedType: const FullType(RecurringCycle),
    );
    yield r'anchorDate';
    yield serializers.serialize(
      object.anchorDate,
      specifiedType: const FullType(Date),
    );
    if (object.note != null) {
      yield r'note';
      yield serializers.serialize(
        object.note,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    RecurringItemCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RecurringItemCreateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(RecurringKind),
          ) as RecurringKind;
          result.kind = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'amountMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.amountMinor = valueDes;
          break;
        case r'accountId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.accountId = valueDes;
          break;
        case r'envelopeId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.envelopeId = valueDes;
          break;
        case r'categoryId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.categoryId = valueDes;
          break;
        case r'cycle':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(RecurringCycle),
          ) as RecurringCycle;
          result.cycle = valueDes;
          break;
        case r'anchorDate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.anchorDate = valueDes;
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
  RecurringItemCreate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RecurringItemCreateBuilder();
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



//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/journal.dart';
import 'package:simpul_api/src/model/journal_result_balances.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'journal_result.g.dart';

/// JournalResult
///
/// Properties:
/// * [journal] 
/// * [balances] 
/// * [warnings] 
@BuiltValue()
abstract class JournalResult implements Built<JournalResult, JournalResultBuilder> {
  @BuiltValueField(wireName: r'journal')
  Journal get journal;

  @BuiltValueField(wireName: r'balances')
  JournalResultBalances get balances;

  @BuiltValueField(wireName: r'warnings')
  BuiltList<JournalResultWarningsEnum> get warnings;
  // enum warningsEnum {  CELL_OVERSPENT,  };

  JournalResult._();

  factory JournalResult([void updates(JournalResultBuilder b)]) = _$JournalResult;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(JournalResultBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<JournalResult> get serializer => _$JournalResultSerializer();
}

class _$JournalResultSerializer implements PrimitiveSerializer<JournalResult> {
  @override
  final Iterable<Type> types = const [JournalResult, _$JournalResult];

  @override
  final String wireName = r'JournalResult';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    JournalResult object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'journal';
    yield serializers.serialize(
      object.journal,
      specifiedType: const FullType(Journal),
    );
    yield r'balances';
    yield serializers.serialize(
      object.balances,
      specifiedType: const FullType(JournalResultBalances),
    );
    yield r'warnings';
    yield serializers.serialize(
      object.warnings,
      specifiedType: const FullType(BuiltList, [FullType(JournalResultWarningsEnum)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    JournalResult object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required JournalResultBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'journal':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Journal),
          ) as Journal;
          result.journal.replace(valueDes);
          break;
        case r'balances':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(JournalResultBalances),
          ) as JournalResultBalances;
          result.balances.replace(valueDes);
          break;
        case r'warnings':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(JournalResultWarningsEnum)]),
          ) as BuiltList<JournalResultWarningsEnum>;
          result.warnings.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  JournalResult deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = JournalResultBuilder();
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


class JournalResultWarningsEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'CELL_OVERSPENT')
  static const JournalResultWarningsEnum CELL_OVERSPENT = _$journalResultWarningsEnum_CELL_OVERSPENT;

  static Serializer<JournalResultWarningsEnum> get serializer => _$journalResultWarningsEnumSerializer;

  const JournalResultWarningsEnum._(String name): super(name);

  static BuiltSet<JournalResultWarningsEnum> get values => _$journalResultWarningsEnumValues;
  static JournalResultWarningsEnum valueOf(String name) => _$journalResultWarningsEnumValueOf(name);
}


//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'journal_update.g.dart';

/// At least one of note and categoryId; with neither the answer is 400 REQUIRED on note.
///
/// Properties:
/// * [note] - Trimmed, 140 characters at most; null or empty clears it.
/// * [categoryId] - INCOME or EXPENSE journals only, of the journal type (BR-10); null clears it.
@BuiltValue()
abstract class JournalUpdate implements Built<JournalUpdate, JournalUpdateBuilder> {
  /// Trimmed, 140 characters at most; null or empty clears it.
  @BuiltValueField(wireName: r'note')
  String? get note;

  /// INCOME or EXPENSE journals only, of the journal type (BR-10); null clears it.
  @BuiltValueField(wireName: r'categoryId')
  String? get categoryId;

  JournalUpdate._();

  factory JournalUpdate([void updates(JournalUpdateBuilder b)]) = _$JournalUpdate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(JournalUpdateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<JournalUpdate> get serializer => _$JournalUpdateSerializer();
}

class _$JournalUpdateSerializer implements PrimitiveSerializer<JournalUpdate> {
  @override
  final Iterable<Type> types = const [JournalUpdate, _$JournalUpdate];

  @override
  final String wireName = r'JournalUpdate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    JournalUpdate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.note != null) {
      yield r'note';
      yield serializers.serialize(
        object.note,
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
  }

  @override
  Object serialize(
    Serializers serializers,
    JournalUpdate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required JournalUpdateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.note = valueDes;
          break;
        case r'categoryId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.categoryId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  JournalUpdate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = JournalUpdateBuilder();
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



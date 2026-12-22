//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'report_excluded.g.dart';

/// ReportExcluded
///
/// Properties:
/// * [approximated] - True when a counted foreign-currency journal used a rate dated after its own day, the oldest stored rate (BR-35).
/// * [foreignCurrencyExcluded] - A foreign-currency journal is not in the figures because no rate is stored (BR-35).
/// * [excludedJournalCount] - Live INCOME and EXPENSE journals of the range left out for want of a rate.
@BuiltValue(instantiable: false)
abstract class ReportExcluded  {
  /// True when a counted foreign-currency journal used a rate dated after its own day, the oldest stored rate (BR-35).
  @BuiltValueField(wireName: r'approximated')
  bool get approximated;

  /// A foreign-currency journal is not in the figures because no rate is stored (BR-35).
  @BuiltValueField(wireName: r'foreignCurrencyExcluded')
  bool get foreignCurrencyExcluded;

  /// Live INCOME and EXPENSE journals of the range left out for want of a rate.
  @BuiltValueField(wireName: r'excludedJournalCount')
  int get excludedJournalCount;

  @BuiltValueSerializer(custom: true)
  static Serializer<ReportExcluded> get serializer => _$ReportExcludedSerializer();
}

class _$ReportExcludedSerializer implements PrimitiveSerializer<ReportExcluded> {
  @override
  final Iterable<Type> types = const [ReportExcluded];

  @override
  final String wireName = r'ReportExcluded';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ReportExcluded object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'approximated';
    yield serializers.serialize(
      object.approximated,
      specifiedType: const FullType(bool),
    );
    yield r'foreignCurrencyExcluded';
    yield serializers.serialize(
      object.foreignCurrencyExcluded,
      specifiedType: const FullType(bool),
    );
    yield r'excludedJournalCount';
    yield serializers.serialize(
      object.excludedJournalCount,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ReportExcluded object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  @override
  ReportExcluded deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return serializers.deserialize(serialized, specifiedType: FullType($ReportExcluded)) as $ReportExcluded;
  }
}


/// a concrete implementation of [ReportExcluded], since [ReportExcluded] is not instantiable
@BuiltValue(instantiable: true)
abstract class $ReportExcluded implements ReportExcluded, Built<$ReportExcluded, $ReportExcludedBuilder> {
  $ReportExcluded._();

  factory $ReportExcluded([void Function($ReportExcludedBuilder)? updates]) = _$$ReportExcluded;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults($ReportExcludedBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<$ReportExcluded> get serializer => _$$ReportExcludedSerializer();
}

class _$$ReportExcludedSerializer implements PrimitiveSerializer<$ReportExcluded> {
  @override
  final Iterable<Type> types = const [$ReportExcluded, _$$ReportExcluded];

  @override
  final String wireName = r'$ReportExcluded';

  @override
  Object serialize(
    Serializers serializers,
    $ReportExcluded object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return serializers.serialize(object, specifiedType: FullType(ReportExcluded))!;
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ReportExcludedBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'approximated':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.approximated = valueDes;
          break;
        case r'foreignCurrencyExcluded':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.foreignCurrencyExcluded = valueDes;
          break;
        case r'excludedJournalCount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.excludedJournalCount = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  $ReportExcluded deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = $ReportExcludedBuilder();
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


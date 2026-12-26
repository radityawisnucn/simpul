//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'report_category.g.dart';

/// ReportCategory
///
/// Properties:
/// * [category] - Category code of the catalog; null for spending without a category.
/// * [spentMinor] 
@BuiltValue()
abstract class ReportCategory implements Built<ReportCategory, ReportCategoryBuilder> {
  /// Category code of the catalog; null for spending without a category.
  @BuiltValueField(wireName: r'category')
  String? get category;

  @BuiltValueField(wireName: r'spentMinor')
  int get spentMinor;

  ReportCategory._();

  factory ReportCategory([void updates(ReportCategoryBuilder b)]) = _$ReportCategory;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReportCategoryBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ReportCategory> get serializer => _$ReportCategorySerializer();
}

class _$ReportCategorySerializer implements PrimitiveSerializer<ReportCategory> {
  @override
  final Iterable<Type> types = const [ReportCategory, _$ReportCategory];

  @override
  final String wireName = r'ReportCategory';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ReportCategory object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'category';
    yield object.category == null ? null : serializers.serialize(
      object.category,
      specifiedType: const FullType.nullable(String),
    );
    yield r'spentMinor';
    yield serializers.serialize(
      object.spentMinor,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ReportCategory object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ReportCategoryBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'category':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.category = valueDes;
          break;
        case r'spentMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.spentMinor = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ReportCategory deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReportCategoryBuilder();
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



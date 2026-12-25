//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/report_excluded.dart';
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/currency.dart';
import 'package:simpul_api/src/model/report_category.dart';
import 'package:simpul_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'report_categories.g.dart';

/// ReportCategories
///
/// Properties:
/// * [approximated] - True when a counted foreign-currency journal used a rate dated after its own day, the oldest stored rate (BR-35).
/// * [foreignCurrencyExcluded] - A foreign-currency journal is not in the figures because no rate is stored (BR-35).
/// * [excludedJournalCount] - Live INCOME and EXPENSE journals of the range left out for want of a rate.
/// * [currency] 
/// * [from] 
/// * [to] 
/// * [totalMinor] - Sum of `items`.
/// * [items] 
@BuiltValue()
abstract class ReportCategories implements ReportExcluded, Built<ReportCategories, ReportCategoriesBuilder> {
  /// Sum of `items`.
  @BuiltValueField(wireName: r'totalMinor')
  int get totalMinor;

  @BuiltValueField(wireName: r'currency')
  Currency get currency;
  // enum currencyEnum {  IDR,  USD,  };

  @BuiltValueField(wireName: r'from')
  Date get from;

  @BuiltValueField(wireName: r'to')
  Date get to;

  @BuiltValueField(wireName: r'items')
  BuiltList<ReportCategory> get items;

  ReportCategories._();

  factory ReportCategories([void updates(ReportCategoriesBuilder b)]) = _$ReportCategories;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReportCategoriesBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ReportCategories> get serializer => _$ReportCategoriesSerializer();
}

class _$ReportCategoriesSerializer implements PrimitiveSerializer<ReportCategories> {
  @override
  final Iterable<Type> types = const [ReportCategories, _$ReportCategories];

  @override
  final String wireName = r'ReportCategories';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ReportCategories object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'approximated';
    yield serializers.serialize(
      object.approximated,
      specifiedType: const FullType(bool),
    );
    yield r'totalMinor';
    yield serializers.serialize(
      object.totalMinor,
      specifiedType: const FullType(int),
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
    yield r'currency';
    yield serializers.serialize(
      object.currency,
      specifiedType: const FullType(Currency),
    );
    yield r'from';
    yield serializers.serialize(
      object.from,
      specifiedType: const FullType(Date),
    );
    yield r'to';
    yield serializers.serialize(
      object.to,
      specifiedType: const FullType(Date),
    );
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(ReportCategory)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ReportCategories object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ReportCategoriesBuilder result,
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
        case r'totalMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.totalMinor = valueDes;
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
        case r'currency':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Currency),
          ) as Currency;
          result.currency = valueDes;
          break;
        case r'from':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.from = valueDes;
          break;
        case r'to':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.to = valueDes;
          break;
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ReportCategory)]),
          ) as BuiltList<ReportCategory>;
          result.items.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ReportCategories deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReportCategoriesBuilder();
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



//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/currency.dart';
import 'package:simpul_api/src/model/recurring_item.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'recurring_item_list.g.dart';

/// RecurringItemList
///
/// Properties:
/// * [items] 
/// * [currency] 
/// * [monthlyTotalMinor] - Monthly equivalents (BR-34) of the active EXPENSE items in the base currency. INCOME items are listed but not added in, so the total reads as what bills cost a month (D-80).
/// * [monthlyTotalExcludesForeign] - True when an active EXPENSE item in another currency is not in the total.
@BuiltValue()
abstract class RecurringItemList implements Built<RecurringItemList, RecurringItemListBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<RecurringItem> get items;

  @BuiltValueField(wireName: r'currency')
  Currency get currency;
  // enum currencyEnum {  IDR,  USD,  };

  /// Monthly equivalents (BR-34) of the active EXPENSE items in the base currency. INCOME items are listed but not added in, so the total reads as what bills cost a month (D-80).
  @BuiltValueField(wireName: r'monthlyTotalMinor')
  int get monthlyTotalMinor;

  /// True when an active EXPENSE item in another currency is not in the total.
  @BuiltValueField(wireName: r'monthlyTotalExcludesForeign')
  bool get monthlyTotalExcludesForeign;

  RecurringItemList._();

  factory RecurringItemList([void updates(RecurringItemListBuilder b)]) = _$RecurringItemList;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RecurringItemListBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RecurringItemList> get serializer => _$RecurringItemListSerializer();
}

class _$RecurringItemListSerializer implements PrimitiveSerializer<RecurringItemList> {
  @override
  final Iterable<Type> types = const [RecurringItemList, _$RecurringItemList];

  @override
  final String wireName = r'RecurringItemList';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RecurringItemList object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(RecurringItem)]),
    );
    yield r'currency';
    yield serializers.serialize(
      object.currency,
      specifiedType: const FullType(Currency),
    );
    yield r'monthlyTotalMinor';
    yield serializers.serialize(
      object.monthlyTotalMinor,
      specifiedType: const FullType(int),
    );
    yield r'monthlyTotalExcludesForeign';
    yield serializers.serialize(
      object.monthlyTotalExcludesForeign,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RecurringItemList object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RecurringItemListBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(RecurringItem)]),
          ) as BuiltList<RecurringItem>;
          result.items.replace(valueDes);
          break;
        case r'currency':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Currency),
          ) as Currency;
          result.currency = valueDes;
          break;
        case r'monthlyTotalMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.monthlyTotalMinor = valueDes;
          break;
        case r'monthlyTotalExcludesForeign':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.monthlyTotalExcludesForeign = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RecurringItemList deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RecurringItemListBuilder();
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



//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/report_excluded.dart';
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/currency.dart';
import 'package:simpul_api/src/model/date.dart';
import 'package:simpul_api/src/model/report_cashflow_point.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'report_cashflow.g.dart';

/// ReportCashflow
///
/// Properties:
/// * [approximated] - True when a counted foreign-currency journal used a rate dated after its own day, the oldest stored rate (BR-35).
/// * [foreignCurrencyExcluded] - A foreign-currency journal is not in the figures because no rate is stored (BR-35).
/// * [excludedJournalCount] - Live INCOME and EXPENSE journals of the range left out for want of a rate.
/// * [currency] 
/// * [granularity] 
/// * [from] 
/// * [to] 
/// * [series] 
@BuiltValue()
abstract class ReportCashflow implements ReportExcluded, Built<ReportCashflow, ReportCashflowBuilder> {
  @BuiltValueField(wireName: r'granularity')
  ReportCashflowGranularityEnum get granularity;
  // enum granularityEnum {  day,  week,  month,  };

  @BuiltValueField(wireName: r'series')
  BuiltList<ReportCashflowPoint> get series;

  @BuiltValueField(wireName: r'currency')
  Currency get currency;
  // enum currencyEnum {  IDR,  USD,  };

  @BuiltValueField(wireName: r'from')
  Date get from;

  @BuiltValueField(wireName: r'to')
  Date get to;

  ReportCashflow._();

  factory ReportCashflow([void updates(ReportCashflowBuilder b)]) = _$ReportCashflow;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReportCashflowBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ReportCashflow> get serializer => _$ReportCashflowSerializer();
}

class _$ReportCashflowSerializer implements PrimitiveSerializer<ReportCashflow> {
  @override
  final Iterable<Type> types = const [ReportCashflow, _$ReportCashflow];

  @override
  final String wireName = r'ReportCashflow';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ReportCashflow object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'approximated';
    yield serializers.serialize(
      object.approximated,
      specifiedType: const FullType(bool),
    );
    yield r'granularity';
    yield serializers.serialize(
      object.granularity,
      specifiedType: const FullType(ReportCashflowGranularityEnum),
    );
    yield r'series';
    yield serializers.serialize(
      object.series,
      specifiedType: const FullType(BuiltList, [FullType(ReportCashflowPoint)]),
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
  }

  @override
  Object serialize(
    Serializers serializers,
    ReportCashflow object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ReportCashflowBuilder result,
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
        case r'granularity':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ReportCashflowGranularityEnum),
          ) as ReportCashflowGranularityEnum;
          result.granularity = valueDes;
          break;
        case r'series':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ReportCashflowPoint)]),
          ) as BuiltList<ReportCashflowPoint>;
          result.series.replace(valueDes);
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ReportCashflow deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReportCashflowBuilder();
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


class ReportCashflowGranularityEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'day')
  static const ReportCashflowGranularityEnum day = _$reportCashflowGranularityEnum_day;
  @BuiltValueEnumConst(wireName: r'week')
  static const ReportCashflowGranularityEnum week = _$reportCashflowGranularityEnum_week;
  @BuiltValueEnumConst(wireName: r'month')
  static const ReportCashflowGranularityEnum month = _$reportCashflowGranularityEnum_month;

  static Serializer<ReportCashflowGranularityEnum> get serializer => _$reportCashflowGranularityEnumSerializer;

  const ReportCashflowGranularityEnum._(String name): super(name);

  static BuiltSet<ReportCashflowGranularityEnum> get values => _$reportCashflowGranularityEnumValues;
  static ReportCashflowGranularityEnum valueOf(String name) => _$reportCashflowGranularityEnumValueOf(name);
}


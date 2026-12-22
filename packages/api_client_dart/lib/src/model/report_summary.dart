//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/report_excluded.dart';
import 'package:simpul_api/src/model/currency.dart';
import 'package:simpul_api/src/model/report_period.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'report_summary.g.dart';

/// ReportSummary
///
/// Properties:
/// * [approximated] - True when a counted foreign-currency journal used a rate dated after its own day, the oldest stored rate (BR-35).
/// * [foreignCurrencyExcluded] - A foreign-currency journal is not in the figures because no rate is stored (BR-35).
/// * [excludedJournalCount] - Live INCOME and EXPENSE journals of the range left out for want of a rate.
/// * [currency] 
/// * [period] 
/// * [netWorthMinor] 
/// * [periodInflowMinor] 
/// * [periodOutflowMinor] 
/// * [freeFundsTotalMinor] 
@BuiltValue()
abstract class ReportSummary implements ReportExcluded, Built<ReportSummary, ReportSummaryBuilder> {
  @BuiltValueField(wireName: r'netWorthMinor')
  int get netWorthMinor;

  @BuiltValueField(wireName: r'period')
  ReportPeriod get period;

  @BuiltValueField(wireName: r'periodOutflowMinor')
  int get periodOutflowMinor;

  @BuiltValueField(wireName: r'currency')
  Currency get currency;
  // enum currencyEnum {  IDR,  USD,  };

  @BuiltValueField(wireName: r'periodInflowMinor')
  int get periodInflowMinor;

  @BuiltValueField(wireName: r'freeFundsTotalMinor')
  int get freeFundsTotalMinor;

  ReportSummary._();

  factory ReportSummary([void updates(ReportSummaryBuilder b)]) = _$ReportSummary;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReportSummaryBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ReportSummary> get serializer => _$ReportSummarySerializer();
}

class _$ReportSummarySerializer implements PrimitiveSerializer<ReportSummary> {
  @override
  final Iterable<Type> types = const [ReportSummary, _$ReportSummary];

  @override
  final String wireName = r'ReportSummary';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ReportSummary object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'netWorthMinor';
    yield serializers.serialize(
      object.netWorthMinor,
      specifiedType: const FullType(int),
    );
    yield r'approximated';
    yield serializers.serialize(
      object.approximated,
      specifiedType: const FullType(bool),
    );
    yield r'period';
    yield serializers.serialize(
      object.period,
      specifiedType: const FullType(ReportPeriod),
    );
    yield r'periodOutflowMinor';
    yield serializers.serialize(
      object.periodOutflowMinor,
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
    yield r'periodInflowMinor';
    yield serializers.serialize(
      object.periodInflowMinor,
      specifiedType: const FullType(int),
    );
    yield r'freeFundsTotalMinor';
    yield serializers.serialize(
      object.freeFundsTotalMinor,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ReportSummary object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ReportSummaryBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'netWorthMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.netWorthMinor = valueDes;
          break;
        case r'approximated':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.approximated = valueDes;
          break;
        case r'period':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ReportPeriod),
          ) as ReportPeriod;
          result.period.replace(valueDes);
          break;
        case r'periodOutflowMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.periodOutflowMinor = valueDes;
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
        case r'periodInflowMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.periodInflowMinor = valueDes;
          break;
        case r'freeFundsTotalMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.freeFundsTotalMinor = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ReportSummary deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReportSummaryBuilder();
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



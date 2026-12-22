//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/report_excluded.dart';
import 'package:simpul_api/src/model/report_ratio_kind.dart';
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/currency.dart';
import 'package:simpul_api/src/model/report_period.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'report_ratio.g.dart';

/// ReportRatio
///
/// Properties:
/// * [approximated] - True when a counted foreign-currency journal used a rate dated after its own day, the oldest stored rate (BR-35).
/// * [foreignCurrencyExcluded] - A foreign-currency journal is not in the figures because no rate is stored (BR-35).
/// * [excludedJournalCount] - Live INCOME and EXPENSE journals of the range left out for want of a rate.
/// * [currency] 
/// * [period] 
/// * [kinds] - Always NEEDS, WANTS, SAVINGS, in that order.
/// * [unassignedMinor] 
@BuiltValue()
abstract class ReportRatio implements ReportExcluded, Built<ReportRatio, ReportRatioBuilder> {
  @BuiltValueField(wireName: r'period')
  ReportPeriod get period;

  @BuiltValueField(wireName: r'currency')
  Currency get currency;
  // enum currencyEnum {  IDR,  USD,  };

  /// Always NEEDS, WANTS, SAVINGS, in that order.
  @BuiltValueField(wireName: r'kinds')
  BuiltList<ReportRatioKind> get kinds;

  @BuiltValueField(wireName: r'unassignedMinor')
  int get unassignedMinor;

  ReportRatio._();

  factory ReportRatio([void updates(ReportRatioBuilder b)]) = _$ReportRatio;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReportRatioBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ReportRatio> get serializer => _$ReportRatioSerializer();
}

class _$ReportRatioSerializer implements PrimitiveSerializer<ReportRatio> {
  @override
  final Iterable<Type> types = const [ReportRatio, _$ReportRatio];

  @override
  final String wireName = r'ReportRatio';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ReportRatio object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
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
    yield r'kinds';
    yield serializers.serialize(
      object.kinds,
      specifiedType: const FullType(BuiltList, [FullType(ReportRatioKind)]),
    );
    yield r'unassignedMinor';
    yield serializers.serialize(
      object.unassignedMinor,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ReportRatio object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ReportRatioBuilder result,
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
        case r'period':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ReportPeriod),
          ) as ReportPeriod;
          result.period.replace(valueDes);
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
        case r'kinds':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ReportRatioKind)]),
          ) as BuiltList<ReportRatioKind>;
          result.kinds.replace(valueDes);
          break;
        case r'unassignedMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.unassignedMinor = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ReportRatio deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReportRatioBuilder();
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



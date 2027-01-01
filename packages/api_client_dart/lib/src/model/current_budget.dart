//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/income_period.dart';
import 'package:simpul_api/src/model/budget_projection.dart';
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/currency.dart';
import 'package:simpul_api/src/model/budget_envelope.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'current_budget.g.dart';

/// CurrentBudget
///
/// Properties:
/// * [period] 
/// * [currency] 
/// * [freeFundsTotalMinor] - Free Funds on budgeted, active accounts.
/// * [safeToSpendPerDayMinor] - Free Funds and the positive NEEDS and WANTS cells over the days left, today included, without the Free Funds of a Pocket that holds money for a goal and none for NEEDS or WANTS (BR-46).
/// * [projection] 
/// * [envelopes] 
@BuiltValue()
abstract class CurrentBudget implements Built<CurrentBudget, CurrentBudgetBuilder> {
  @BuiltValueField(wireName: r'period')
  IncomePeriod get period;

  @BuiltValueField(wireName: r'currency')
  Currency get currency;
  // enum currencyEnum {  IDR,  USD,  };

  /// Free Funds on budgeted, active accounts.
  @BuiltValueField(wireName: r'freeFundsTotalMinor')
  int get freeFundsTotalMinor;

  /// Free Funds and the positive NEEDS and WANTS cells over the days left, today included, without the Free Funds of a Pocket that holds money for a goal and none for NEEDS or WANTS (BR-46).
  @BuiltValueField(wireName: r'safeToSpendPerDayMinor')
  int get safeToSpendPerDayMinor;

  @BuiltValueField(wireName: r'projection')
  BudgetProjection get projection;

  @BuiltValueField(wireName: r'envelopes')
  BuiltList<BudgetEnvelope> get envelopes;

  CurrentBudget._();

  factory CurrentBudget([void updates(CurrentBudgetBuilder b)]) = _$CurrentBudget;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CurrentBudgetBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CurrentBudget> get serializer => _$CurrentBudgetSerializer();
}

class _$CurrentBudgetSerializer implements PrimitiveSerializer<CurrentBudget> {
  @override
  final Iterable<Type> types = const [CurrentBudget, _$CurrentBudget];

  @override
  final String wireName = r'CurrentBudget';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CurrentBudget object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'period';
    yield serializers.serialize(
      object.period,
      specifiedType: const FullType(IncomePeriod),
    );
    yield r'currency';
    yield serializers.serialize(
      object.currency,
      specifiedType: const FullType(Currency),
    );
    yield r'freeFundsTotalMinor';
    yield serializers.serialize(
      object.freeFundsTotalMinor,
      specifiedType: const FullType(int),
    );
    yield r'safeToSpendPerDayMinor';
    yield serializers.serialize(
      object.safeToSpendPerDayMinor,
      specifiedType: const FullType(int),
    );
    yield r'projection';
    yield serializers.serialize(
      object.projection,
      specifiedType: const FullType(BudgetProjection),
    );
    yield r'envelopes';
    yield serializers.serialize(
      object.envelopes,
      specifiedType: const FullType(BuiltList, [FullType(BudgetEnvelope)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CurrentBudget object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CurrentBudgetBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'period':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(IncomePeriod),
          ) as IncomePeriod;
          result.period.replace(valueDes);
          break;
        case r'currency':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Currency),
          ) as Currency;
          result.currency = valueDes;
          break;
        case r'freeFundsTotalMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.freeFundsTotalMinor = valueDes;
          break;
        case r'safeToSpendPerDayMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.safeToSpendPerDayMinor = valueDes;
          break;
        case r'projection':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BudgetProjection),
          ) as BudgetProjection;
          result.projection.replace(valueDes);
          break;
        case r'envelopes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(BudgetEnvelope)]),
          ) as BuiltList<BudgetEnvelope>;
          result.envelopes.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CurrentBudget deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CurrentBudgetBuilder();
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



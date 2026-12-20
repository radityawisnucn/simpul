//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/wealth_pnl.dart';
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/currency.dart';
import 'package:simpul_api/src/model/wealth_allocation.dart';
import 'package:simpul_api/src/model/wealth_fx.dart';
import 'package:simpul_api/src/model/money.dart';
import 'package:simpul_api/src/model/wealth_asset.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'wealth_summary.g.dart';

/// WealthSummary
///
/// Properties:
/// * [displayCurrency] 
/// * [accountsTotal] - Active Wallets (a Wallet with Pockets counts its Pockets once), each converted then summed.
/// * [totalInvestments] - Every asset except DEBT.
/// * [debts] - DEBT assets, as a positive amount that net worth subtracts.
/// * [netWorth] - accountsTotal + totalInvestments - debts (BR-32).
/// * [allocation] - Per class of the non-debt assets, in class order; classes without assets are left out.
/// * [unrealizedPnl] - Sum of the converted PnL of the non-debt assets that have avgBuyPrice. Null when none has.
/// * [assets] 
/// * [fx] - The rate behind every converted figure. Null when nothing needed a rate.
@BuiltValue()
abstract class WealthSummary implements Built<WealthSummary, WealthSummaryBuilder> {
  @BuiltValueField(wireName: r'displayCurrency')
  Currency get displayCurrency;
  // enum displayCurrencyEnum {  IDR,  USD,  };

  /// Active Wallets (a Wallet with Pockets counts its Pockets once), each converted then summed.
  @BuiltValueField(wireName: r'accountsTotal')
  Money get accountsTotal;

  /// Every asset except DEBT.
  @BuiltValueField(wireName: r'totalInvestments')
  Money get totalInvestments;

  /// DEBT assets, as a positive amount that net worth subtracts.
  @BuiltValueField(wireName: r'debts')
  Money get debts;

  /// accountsTotal + totalInvestments - debts (BR-32).
  @BuiltValueField(wireName: r'netWorth')
  Money get netWorth;

  /// Per class of the non-debt assets, in class order; classes without assets are left out.
  @BuiltValueField(wireName: r'allocation')
  BuiltList<WealthAllocation> get allocation;

  /// Sum of the converted PnL of the non-debt assets that have avgBuyPrice. Null when none has.
  @BuiltValueField(wireName: r'unrealizedPnl')
  WealthPnl? get unrealizedPnl;

  @BuiltValueField(wireName: r'assets')
  BuiltList<WealthAsset> get assets;

  /// The rate behind every converted figure. Null when nothing needed a rate.
  @BuiltValueField(wireName: r'fx')
  WealthFx? get fx;

  WealthSummary._();

  factory WealthSummary([void updates(WealthSummaryBuilder b)]) = _$WealthSummary;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(WealthSummaryBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<WealthSummary> get serializer => _$WealthSummarySerializer();
}

class _$WealthSummarySerializer implements PrimitiveSerializer<WealthSummary> {
  @override
  final Iterable<Type> types = const [WealthSummary, _$WealthSummary];

  @override
  final String wireName = r'WealthSummary';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    WealthSummary object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'displayCurrency';
    yield serializers.serialize(
      object.displayCurrency,
      specifiedType: const FullType(Currency),
    );
    yield r'accountsTotal';
    yield serializers.serialize(
      object.accountsTotal,
      specifiedType: const FullType(Money),
    );
    yield r'totalInvestments';
    yield serializers.serialize(
      object.totalInvestments,
      specifiedType: const FullType(Money),
    );
    yield r'debts';
    yield serializers.serialize(
      object.debts,
      specifiedType: const FullType(Money),
    );
    yield r'netWorth';
    yield serializers.serialize(
      object.netWorth,
      specifiedType: const FullType(Money),
    );
    yield r'allocation';
    yield serializers.serialize(
      object.allocation,
      specifiedType: const FullType(BuiltList, [FullType(WealthAllocation)]),
    );
    yield r'unrealizedPnl';
    yield object.unrealizedPnl == null ? null : serializers.serialize(
      object.unrealizedPnl,
      specifiedType: const FullType.nullable(WealthPnl),
    );
    yield r'assets';
    yield serializers.serialize(
      object.assets,
      specifiedType: const FullType(BuiltList, [FullType(WealthAsset)]),
    );
    yield r'fx';
    yield object.fx == null ? null : serializers.serialize(
      object.fx,
      specifiedType: const FullType.nullable(WealthFx),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    WealthSummary object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required WealthSummaryBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'displayCurrency':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Currency),
          ) as Currency;
          result.displayCurrency = valueDes;
          break;
        case r'accountsTotal':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Money),
          ) as Money;
          result.accountsTotal.replace(valueDes);
          break;
        case r'totalInvestments':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Money),
          ) as Money;
          result.totalInvestments.replace(valueDes);
          break;
        case r'debts':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Money),
          ) as Money;
          result.debts.replace(valueDes);
          break;
        case r'netWorth':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Money),
          ) as Money;
          result.netWorth.replace(valueDes);
          break;
        case r'allocation':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(WealthAllocation)]),
          ) as BuiltList<WealthAllocation>;
          result.allocation.replace(valueDes);
          break;
        case r'unrealizedPnl':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(WealthPnl),
          ) as WealthPnl?;
          if (valueDes == null) continue;
          result.unrealizedPnl.replace(valueDes);
          break;
        case r'assets':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(WealthAsset)]),
          ) as BuiltList<WealthAsset>;
          result.assets.replace(valueDes);
          break;
        case r'fx':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(WealthFx),
          ) as WealthFx?;
          if (valueDes == null) continue;
          result.fx.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  WealthSummary deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = WealthSummaryBuilder();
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



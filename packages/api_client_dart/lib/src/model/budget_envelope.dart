//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/envelope_kind.dart';
import 'package:simpul_api/src/model/overspent_cell.dart';
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/budget_window.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'budget_envelope.g.dart';

/// BudgetEnvelope
///
/// Properties:
/// * [id] 
/// * [name] 
/// * [kind] 
/// * [totalMinor] - Sum of its cells on budgeted, active accounts (BR-26).
/// * [window] 
/// * [limitMinor] 
/// * [spentMinor] 
/// * [remainingMinor] 
/// * [overspentCells] - Cells below zero.
/// * [requiredPerPeriodMinor] 
@BuiltValue()
abstract class BudgetEnvelope implements Built<BudgetEnvelope, BudgetEnvelopeBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'kind')
  EnvelopeKind get kind;
  // enum kindEnum {  NEEDS,  WANTS,  SAVINGS,  };

  /// Sum of its cells on budgeted, active accounts (BR-26).
  @BuiltValueField(wireName: r'totalMinor')
  int get totalMinor;

  @BuiltValueField(wireName: r'window')
  BudgetWindow get window;

  @BuiltValueField(wireName: r'limitMinor')
  int? get limitMinor;

  @BuiltValueField(wireName: r'spentMinor')
  int get spentMinor;

  @BuiltValueField(wireName: r'remainingMinor')
  int? get remainingMinor;

  /// Cells below zero.
  @BuiltValueField(wireName: r'overspentCells')
  BuiltList<OverspentCell> get overspentCells;

  @BuiltValueField(wireName: r'requiredPerPeriodMinor')
  int? get requiredPerPeriodMinor;

  BudgetEnvelope._();

  factory BudgetEnvelope([void updates(BudgetEnvelopeBuilder b)]) = _$BudgetEnvelope;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BudgetEnvelopeBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<BudgetEnvelope> get serializer => _$BudgetEnvelopeSerializer();
}

class _$BudgetEnvelopeSerializer implements PrimitiveSerializer<BudgetEnvelope> {
  @override
  final Iterable<Type> types = const [BudgetEnvelope, _$BudgetEnvelope];

  @override
  final String wireName = r'BudgetEnvelope';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BudgetEnvelope object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(EnvelopeKind),
    );
    yield r'totalMinor';
    yield serializers.serialize(
      object.totalMinor,
      specifiedType: const FullType(int),
    );
    yield r'window';
    yield serializers.serialize(
      object.window,
      specifiedType: const FullType(BudgetWindow),
    );
    yield r'limitMinor';
    yield object.limitMinor == null ? null : serializers.serialize(
      object.limitMinor,
      specifiedType: const FullType.nullable(int),
    );
    yield r'spentMinor';
    yield serializers.serialize(
      object.spentMinor,
      specifiedType: const FullType(int),
    );
    yield r'remainingMinor';
    yield object.remainingMinor == null ? null : serializers.serialize(
      object.remainingMinor,
      specifiedType: const FullType.nullable(int),
    );
    yield r'overspentCells';
    yield serializers.serialize(
      object.overspentCells,
      specifiedType: const FullType(BuiltList, [FullType(OverspentCell)]),
    );
    yield r'requiredPerPeriodMinor';
    yield object.requiredPerPeriodMinor == null ? null : serializers.serialize(
      object.requiredPerPeriodMinor,
      specifiedType: const FullType.nullable(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    BudgetEnvelope object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BudgetEnvelopeBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(EnvelopeKind),
          ) as EnvelopeKind;
          result.kind = valueDes;
          break;
        case r'totalMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.totalMinor = valueDes;
          break;
        case r'window':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BudgetWindow),
          ) as BudgetWindow;
          result.window.replace(valueDes);
          break;
        case r'limitMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.limitMinor = valueDes;
          break;
        case r'spentMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.spentMinor = valueDes;
          break;
        case r'remainingMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.remainingMinor = valueDes;
          break;
        case r'overspentCells':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(OverspentCell)]),
          ) as BuiltList<OverspentCell>;
          result.overspentCells.replace(valueDes);
          break;
        case r'requiredPerPeriodMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.requiredPerPeriodMinor = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  BudgetEnvelope deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BudgetEnvelopeBuilder();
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



//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/envelope_cell.dart';
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/budget_period.dart';
import 'package:simpul_api/src/model/goal_part.dart';
import 'package:simpul_api/src/model/money.dart';
import 'package:simpul_api/src/model/date.dart';
import 'package:simpul_api/src/model/budget_window.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'envelope.g.dart';

/// Envelope
///
/// Properties:
/// * [id] 
/// * [name] 
/// * [isSystem] - True on Free Funds; clients show their own localized name for it.
/// * [kind] - NEEDS, WANTS or SAVINGS; null on Free Funds.
/// * [icon] 
/// * [color] 
/// * [budgetPeriod] 
/// * [budgetLimitMinor] 
/// * [targetMinor] 
/// * [targetDate] 
/// * [targetParts] - The plan of a goal, in order (BR-53); empty without one.
/// * [defaultCategoryId] - An EXPENSE category; an expense on this Budget without a category takes it (BR-10).
/// * [sortOrder] 
/// * [isArchived] 
/// * [version] 
/// * [createdAt] 
/// * [total] 
/// * [overspent] - True when any cell is below zero.
/// * [window] 
/// * [spentMinor] - Expenses from this Budget in `window`, voided ones left out (BR-24).
/// * [remainingMinor] - Limit minus spent, negative when over; null without a limit (BR-25).
/// * [requiredPerPeriodMinor] - To set aside each income period to reach the target; null without a target date (BR-29).
/// * [cells] - Only on GET /envelopes/{id}; budgeted, active accounts.
@BuiltValue()
abstract class Envelope implements Built<Envelope, EnvelopeBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'name')
  String get name;

  /// True on Free Funds; clients show their own localized name for it.
  @BuiltValueField(wireName: r'isSystem')
  bool get isSystem;

  /// NEEDS, WANTS or SAVINGS; null on Free Funds.
  @BuiltValueField(wireName: r'kind')
  String? get kind;

  @BuiltValueField(wireName: r'icon')
  String get icon;

  @BuiltValueField(wireName: r'color')
  String get color;

  @BuiltValueField(wireName: r'budgetPeriod')
  BudgetPeriod get budgetPeriod;
  // enum budgetPeriodEnum {  NONE,  DAILY,  WEEKLY,  MONTHLY,  };

  @BuiltValueField(wireName: r'budgetLimitMinor')
  int? get budgetLimitMinor;

  @BuiltValueField(wireName: r'targetMinor')
  int? get targetMinor;

  @BuiltValueField(wireName: r'targetDate')
  Date? get targetDate;

  /// The plan of a goal, in order (BR-53); empty without one.
  @BuiltValueField(wireName: r'targetParts')
  BuiltList<GoalPart> get targetParts;

  /// An EXPENSE category; an expense on this Budget without a category takes it (BR-10).
  @BuiltValueField(wireName: r'defaultCategoryId')
  String? get defaultCategoryId;

  @BuiltValueField(wireName: r'sortOrder')
  int get sortOrder;

  @BuiltValueField(wireName: r'isArchived')
  bool get isArchived;

  @BuiltValueField(wireName: r'version')
  int get version;

  @BuiltValueField(wireName: r'createdAt')
  DateTime get createdAt;

  @BuiltValueField(wireName: r'total')
  Money get total;

  /// True when any cell is below zero.
  @BuiltValueField(wireName: r'overspent')
  bool get overspent;

  @BuiltValueField(wireName: r'window')
  BudgetWindow get window;

  /// Expenses from this Budget in `window`, voided ones left out (BR-24).
  @BuiltValueField(wireName: r'spentMinor')
  int get spentMinor;

  /// Limit minus spent, negative when over; null without a limit (BR-25).
  @BuiltValueField(wireName: r'remainingMinor')
  int? get remainingMinor;

  /// To set aside each income period to reach the target; null without a target date (BR-29).
  @BuiltValueField(wireName: r'requiredPerPeriodMinor')
  int? get requiredPerPeriodMinor;

  /// Only on GET /envelopes/{id}; budgeted, active accounts.
  @BuiltValueField(wireName: r'cells')
  BuiltList<EnvelopeCell>? get cells;

  Envelope._();

  factory Envelope([void updates(EnvelopeBuilder b)]) = _$Envelope;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(EnvelopeBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Envelope> get serializer => _$EnvelopeSerializer();
}

class _$EnvelopeSerializer implements PrimitiveSerializer<Envelope> {
  @override
  final Iterable<Type> types = const [Envelope, _$Envelope];

  @override
  final String wireName = r'Envelope';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Envelope object, {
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
    yield r'isSystem';
    yield serializers.serialize(
      object.isSystem,
      specifiedType: const FullType(bool),
    );
    yield r'kind';
    yield object.kind == null ? null : serializers.serialize(
      object.kind,
      specifiedType: const FullType.nullable(String),
    );
    yield r'icon';
    yield serializers.serialize(
      object.icon,
      specifiedType: const FullType(String),
    );
    yield r'color';
    yield serializers.serialize(
      object.color,
      specifiedType: const FullType(String),
    );
    yield r'budgetPeriod';
    yield serializers.serialize(
      object.budgetPeriod,
      specifiedType: const FullType(BudgetPeriod),
    );
    yield r'budgetLimitMinor';
    yield object.budgetLimitMinor == null ? null : serializers.serialize(
      object.budgetLimitMinor,
      specifiedType: const FullType.nullable(int),
    );
    yield r'targetMinor';
    yield object.targetMinor == null ? null : serializers.serialize(
      object.targetMinor,
      specifiedType: const FullType.nullable(int),
    );
    yield r'targetDate';
    yield object.targetDate == null ? null : serializers.serialize(
      object.targetDate,
      specifiedType: const FullType.nullable(Date),
    );
    yield r'targetParts';
    yield serializers.serialize(
      object.targetParts,
      specifiedType: const FullType(BuiltList, [FullType(GoalPart)]),
    );
    yield r'defaultCategoryId';
    yield object.defaultCategoryId == null ? null : serializers.serialize(
      object.defaultCategoryId,
      specifiedType: const FullType.nullable(String),
    );
    yield r'sortOrder';
    yield serializers.serialize(
      object.sortOrder,
      specifiedType: const FullType(int),
    );
    yield r'isArchived';
    yield serializers.serialize(
      object.isArchived,
      specifiedType: const FullType(bool),
    );
    yield r'version';
    yield serializers.serialize(
      object.version,
      specifiedType: const FullType(int),
    );
    yield r'createdAt';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'total';
    yield serializers.serialize(
      object.total,
      specifiedType: const FullType(Money),
    );
    yield r'overspent';
    yield serializers.serialize(
      object.overspent,
      specifiedType: const FullType(bool),
    );
    yield r'window';
    yield serializers.serialize(
      object.window,
      specifiedType: const FullType(BudgetWindow),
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
    yield r'requiredPerPeriodMinor';
    yield object.requiredPerPeriodMinor == null ? null : serializers.serialize(
      object.requiredPerPeriodMinor,
      specifiedType: const FullType.nullable(int),
    );
    if (object.cells != null) {
      yield r'cells';
      yield serializers.serialize(
        object.cells,
        specifiedType: const FullType(BuiltList, [FullType(EnvelopeCell)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    Envelope object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required EnvelopeBuilder result,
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
        case r'isSystem':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.isSystem = valueDes;
          break;
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.kind = valueDes;
          break;
        case r'icon':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.icon = valueDes;
          break;
        case r'color':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.color = valueDes;
          break;
        case r'budgetPeriod':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BudgetPeriod),
          ) as BudgetPeriod;
          result.budgetPeriod = valueDes;
          break;
        case r'budgetLimitMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.budgetLimitMinor = valueDes;
          break;
        case r'targetMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.targetMinor = valueDes;
          break;
        case r'targetDate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Date),
          ) as Date?;
          if (valueDes == null) continue;
          result.targetDate = valueDes;
          break;
        case r'targetParts':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(GoalPart)]),
          ) as BuiltList<GoalPart>;
          result.targetParts.replace(valueDes);
          break;
        case r'defaultCategoryId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.defaultCategoryId = valueDes;
          break;
        case r'sortOrder':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.sortOrder = valueDes;
          break;
        case r'isArchived':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.isArchived = valueDes;
          break;
        case r'version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.version = valueDes;
          break;
        case r'createdAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        case r'total':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Money),
          ) as Money;
          result.total.replace(valueDes);
          break;
        case r'overspent':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.overspent = valueDes;
          break;
        case r'window':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BudgetWindow),
          ) as BudgetWindow;
          result.window.replace(valueDes);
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
        case r'requiredPerPeriodMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.requiredPerPeriodMinor = valueDes;
          break;
        case r'cells':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(EnvelopeCell)]),
          ) as BuiltList<EnvelopeCell>?;
          if (valueDes == null) continue;
          result.cells.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Envelope deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = EnvelopeBuilder();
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



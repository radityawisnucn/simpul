//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'overspent_cell.g.dart';

/// OverspentCell
///
/// Properties:
/// * [accountId] 
/// * [balanceMinor] 
@BuiltValue()
abstract class OverspentCell implements Built<OverspentCell, OverspentCellBuilder> {
  @BuiltValueField(wireName: r'accountId')
  String get accountId;

  @BuiltValueField(wireName: r'balanceMinor')
  int get balanceMinor;

  OverspentCell._();

  factory OverspentCell([void updates(OverspentCellBuilder b)]) = _$OverspentCell;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OverspentCellBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<OverspentCell> get serializer => _$OverspentCellSerializer();
}

class _$OverspentCellSerializer implements PrimitiveSerializer<OverspentCell> {
  @override
  final Iterable<Type> types = const [OverspentCell, _$OverspentCell];

  @override
  final String wireName = r'OverspentCell';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OverspentCell object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'accountId';
    yield serializers.serialize(
      object.accountId,
      specifiedType: const FullType(String),
    );
    yield r'balanceMinor';
    yield serializers.serialize(
      object.balanceMinor,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    OverspentCell object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required OverspentCellBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'accountId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.accountId = valueDes;
          break;
        case r'balanceMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.balanceMinor = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  OverspentCell deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OverspentCellBuilder();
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



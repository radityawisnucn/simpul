// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'journal_update.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$JournalUpdate extends JournalUpdate {
  @override
  final String? note;
  @override
  final String? categoryId;

  factory _$JournalUpdate([void Function(JournalUpdateBuilder)? updates]) =>
      (JournalUpdateBuilder()..update(updates))._build();

  _$JournalUpdate._({this.note, this.categoryId}) : super._();
  @override
  JournalUpdate rebuild(void Function(JournalUpdateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  JournalUpdateBuilder toBuilder() => JournalUpdateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is JournalUpdate &&
        note == other.note &&
        categoryId == other.categoryId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, categoryId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'JournalUpdate')
          ..add('note', note)
          ..add('categoryId', categoryId))
        .toString();
  }
}

class JournalUpdateBuilder
    implements Builder<JournalUpdate, JournalUpdateBuilder> {
  _$JournalUpdate? _$v;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  String? _categoryId;
  String? get categoryId => _$this._categoryId;
  set categoryId(String? categoryId) => _$this._categoryId = categoryId;

  JournalUpdateBuilder() {
    JournalUpdate._defaults(this);
  }

  JournalUpdateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _note = $v.note;
      _categoryId = $v.categoryId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(JournalUpdate other) {
    _$v = other as _$JournalUpdate;
  }

  @override
  void update(void Function(JournalUpdateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  JournalUpdate build() => _build();

  _$JournalUpdate _build() {
    final _$result = _$v ??
        _$JournalUpdate._(
          note: note,
          categoryId: categoryId,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'journal_update.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$JournalUpdate extends JournalUpdate {
  @override
  final String? note;

  factory _$JournalUpdate([void Function(JournalUpdateBuilder)? updates]) =>
      (JournalUpdateBuilder()..update(updates))._build();

  _$JournalUpdate._({this.note}) : super._();
  @override
  JournalUpdate rebuild(void Function(JournalUpdateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  JournalUpdateBuilder toBuilder() => JournalUpdateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is JournalUpdate && note == other.note;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'JournalUpdate')..add('note', note))
        .toString();
  }
}

class JournalUpdateBuilder
    implements Builder<JournalUpdate, JournalUpdateBuilder> {
  _$JournalUpdate? _$v;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  JournalUpdateBuilder() {
    JournalUpdate._defaults(this);
  }

  JournalUpdateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _note = $v.note;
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
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

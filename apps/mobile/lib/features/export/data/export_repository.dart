import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul_api/simpul_api.dart';

import '../../../core/api_client.dart';

/// A file the server made: its name and its bytes.
class ExportFile {
  const ExportFile(this.name, this.bytes);

  final String name;
  final Uint8List bytes;
}

abstract interface class ExportRepository {
  /// Every posting of the user's journals as CSV (FR-SYS-08). Failures are
  /// the generated client's `DioException`.
  Future<ExportFile> journalsCsv();
}

class ApiExportRepository implements ExportRepository {
  ApiExportRepository(this._api);

  final SimpulApi _api;

  @override
  Future<ExportFile> journalsCsv() async {
    final r = await _api.getExportApi().exportJournalsCsv();
    // `attachment; filename="simpul-journals-2026-12-22.csv"`
    final disposition = r.headers.value('content-disposition') ?? '';
    final name =
        RegExp(r'filename="([^"]+)"').firstMatch(disposition)?.group(1) ??
        'simpul-journals.csv';
    return ExportFile(name, Uint8List.fromList(utf8.encode(r.data ?? '')));
  }
}

final exportRepositoryProvider = Provider<ExportRepository>(
  (ref) => ApiExportRepository(ref.watch(simpulApiProvider)),
);

import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// What the share sheet said. The web and some Android apps cannot tell, so
/// [unknown] is a normal answer, not a failure.
enum ShareOutcome { shared, dismissed, unknown }

/// Hands a file the app holds in memory to the user: the system share sheet
/// on a phone, a plain download on a desktop browser (ADR-0026).
abstract interface class FileSharer {
  Future<ShareOutcome> shareFile({
    required String name,
    required Uint8List bytes,
    required String mimeType,
  });
}

class SharePlusFileSharer implements FileSharer {
  const SharePlusFileSharer();

  @override
  Future<ShareOutcome> shareFile({
    required String name,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: mimeType, name: name)],
        fileNameOverrides: [name],
      ),
    );
    return switch (result.status) {
      ShareResultStatus.success => ShareOutcome.shared,
      ShareResultStatus.dismissed => ShareOutcome.dismissed,
      ShareResultStatus.unavailable => ShareOutcome.unknown,
    };
  }
}

final fileSharerProvider = Provider<FileSharer>(
  (ref) => const SharePlusFileSharer(),
);

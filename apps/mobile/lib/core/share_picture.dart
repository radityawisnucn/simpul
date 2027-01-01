import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'design/message.dart';
import '../l10n/gen/app_localizations.dart';
import 'file_sharer.dart';

/// Hands the [RepaintBoundary] under [picture] to the share sheet as a PNG;
/// says so when that fails.
Future<void> sharePicture(
  BuildContext context,
  WidgetRef ref, {
  required GlobalKey picture,
  required String name,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  try {
    final box =
        picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await box.toImage(pixelRatio: 3);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    await ref
        .read(fileSharerProvider)
        .shareFile(
          name: name,
          bytes: data!.buffer.asUint8List(),
          mimeType: 'image/png',
        );
  } on Object {
    showFailure(messenger, l10n.errorGeneric);
  }
}

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/platform_capabilities.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // The PWA needs the semantics tree on from the start for Playwright (spec 12.6).
  if (PlatformCapabilities.current().isWeb) {
    SemanticsBinding.instance.ensureSemantics();
  }
  runApp(const ProviderScope(child: SimpulApp()));
}

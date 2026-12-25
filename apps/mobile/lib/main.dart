import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/platform_capabilities.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // A screen reader turns the tree on by itself; Playwright opens the PWA with
  // `?semantics` (spec 12.6). Always on, every scroll frame rewrote the DOM.
  if (PlatformCapabilities.current().isWeb &&
      Uri.base.queryParameters.containsKey('semantics')) {
    SemanticsBinding.instance.ensureSemantics();
  }
  runApp(const ProviderScope(child: SimpulApp()));
}

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../features/gallery/presentation/gallery_screen.dart';
import '../features/welcome/presentation/welcome_screen.dart';

GoRouter buildRouter() => GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const WelcomeScreen()),
    // Design gallery exists only in debug builds (ADR-0014).
    if (kDebugMode)
      GoRoute(
        path: '/dev/gallery',
        builder: (context, state) => const GalleryScreen(),
      ),
  ],
);

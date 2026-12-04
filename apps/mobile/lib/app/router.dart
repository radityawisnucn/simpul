import 'package:go_router/go_router.dart';

import 'config.dart';

import '../features/gallery/presentation/gallery_screen.dart';
import '../features/welcome/presentation/welcome_screen.dart';

GoRouter buildRouter() => GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const WelcomeScreen()),
    // Design gallery: debug builds or SIMPUL_GALLERY=true only (ADR-0014).
    if (galleryEnabled)
      GoRoute(
        path: '/dev/gallery',
        builder: (context, state) => const GalleryScreen(),
      ),
  ],
);

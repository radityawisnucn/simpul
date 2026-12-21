import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_client.dart';
import '../../money_view/money_view_provider.dart';
import '../../wealth/domain/asset.dart';
import '../data/fx_repository.dart';

/// A demo on sample data, and anyone the server does not hold yet, gets the
/// sample rate; an onboarded user the server's (D-75).
final fxRepositoryProvider = Provider<FxRepository>(
  (ref) => ref.watch(serverUserProvider) == null
      ? const SampleFxRepository()
      : ApiFxRepository(ref.watch(simpulApiProvider)),
);

/// The latest reference rate, or null when none is stored. A failure stays
/// an error: the screens ask for the amount by hand then.
final fxLatestProvider = FutureProvider.autoDispose<FxStamp?>(
  (ref) => ref.watch(fxRepositoryProvider).latest(),
  retry: (_, _) => null,
);

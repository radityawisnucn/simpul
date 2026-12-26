/// How many stops the slider has between nothing and all of it.
const slideStops = 40;

/// The amount at [stop] of [slideStops] on the way to [max], rounded down to
/// a round figure; the last stop is exactly [max].
int slideAmount(int max, int stop) {
  if (max <= 0 || stop <= 0) return 0;
  if (stop >= slideStops) return max;
  // Divided first: an amount times 40 can pass 2^53 on web.
  final raw = max ~/ slideStops * stop + max % slideStops * stop ~/ slideStops;
  final step = _roundStep(max ~/ slideStops);
  // The first stops of an odd amount can round down to nothing.
  return raw < step ? raw : raw - raw % step;
}

/// The largest of 1, 2 or 5 times a power of ten not above [n].
int _roundStep(int n) {
  var step = 1;
  while (step * 10 <= n) {
    step *= 10;
  }
  return n >= step * 5
      ? step * 5
      : n >= step * 2
      ? step * 2
      : step;
}

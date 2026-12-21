/// How much of a savings target is saved, in whole percent (D-82: a client
/// computation). Integer math: [savedMinor] is below [targetMinor] when it
/// multiplies, so it cannot overflow.
int targetProgressPercent(int savedMinor, int targetMinor) {
  if (targetMinor <= 0 || savedMinor <= 0) return 0;
  if (savedMinor >= targetMinor) return 100;
  return savedMinor * 100 ~/ targetMinor;
}

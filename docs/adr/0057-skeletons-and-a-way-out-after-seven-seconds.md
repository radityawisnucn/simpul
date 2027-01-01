# ADR-0057: Skeletons while loading, and a way out after seven seconds

Date: 2026-12-26. Status: Accepted (owner asked for it in chat on 2026-12-26: skeletons with a shimmer in the whole app, five to seven seconds at most, then "try again"; shapes and rules are the implementer's). Adds D-132.

## Context
A first load showed a spinner in the middle of an empty page, on some screens for as long as the network took to give up. Nothing said what was coming or that something was wrong.

## Decision
1. **Every first load shows a skeleton** in the shape of what is coming: `Loading` around a layout of `Bone`s, in `core/design/loading.dart`. Cards and page headers are the real ones, so little moves when the data arrives.
2. **One soft light sweeps over all bones together** every 1.6 s, as in Flutter's cookbook, painted by the bones themselves instead of a `ShaderMask`, which would also tint the cards they lie on. With reduced motion the bones stand still.
3. **After 7 seconds without data** the skeleton gives way to "This is taking longer than usual. Check your connection, then try again." and a button. The button asks again and brings the skeleton back for another 7 seconds. Data that arrives late replaces the message by itself.
4. **Reads only.** Nothing that writes is timed or repeated: buttons that are sending keep their small spinner, and the `Idempotency-Key` rules stay as they are.
5. **A reload over data stays quiet**: the figures stay, no skeleton. Another month, account or class is a first load of its own.
6. **A figure that waits inside something already on screen** keeps its "…" (the tiles of Home, the switch of Activity): the page it leads to has the skeleton and the way out. On Wallet the known total stays, with a short bone under it until the assets are in.
7. **A screen reader hears "Loading" once**, never the bones, and the message when it comes.
8. A load that fails before that shows its own error, as before.

## Consequences
- No dependency. A screen with a new first load uses `Loading` with bones, not a spinner.
- The list of bills was the one read that Riverpod retried by itself, up to ten times, so its error came late. It no longer does.
- The request that was too slow is not cancelled; its answer is dropped when the user asks again.

## Alternatives
- A package such as `shimmer` or `skeletonizer`: small, but one more dependency for about 150 lines.
- Shorter network timeouts instead: a slow write would fail as well, and may have been saved.

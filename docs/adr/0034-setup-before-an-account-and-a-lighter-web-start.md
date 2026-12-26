# ADR-0034: Setup comes before the account, and the web app starts lighter

Date: 2026-12-25. Status: Accepted (owner asked for the flow and the looks in chat on 2026-12-25, after trying the PWA on an iPhone). Changes the order of ADR-0018 and the panel of ADR-0023; replaces the splash drawing of ADR-0033 and the pill buttons of ADR-0032. Relates to FR-ONB-*, FR-SEC-02, D-104 to D-106.

## Context
On the owner's iPhone the PWA took long to open, the splash stuttered and the Welcome slides dragged. Measured on the build of that day, with a 4x slower CPU and 40 Mbps: 11.4 MB downloaded, the first Flutter frame after 4.0 s, Welcome after 6.0 s. Get started asked for an account before the user had seen anything of their own.

## Decision
1. Get started opens setup at once. The draft stays in the app's memory; nothing is sent. After the review one step asks how to keep it: create an account, log in, or go on without one. The answer signs in and the review then sends the draft once, with the same retry and errors as before. A password reset on the way does not lose it. No new endpoint.
2. Without an account means the demo session of FR-ONB-16, so the step says the data is on the server, deleted after 24 hours and cannot become an account, and refuses a draft over the demo limits (BR-41) before a session starts. Logging in to an account that is already set up opens that account and drops the draft; the step says so too.
3. "Try without an account" on Welcome stays: sample data or an empty start.
4. The draft survives signing in and a session that expires. It is dropped on log out, when another user signs in, when the account is already set up, and by Try without an account or Log in on Welcome. Reloading the page loses it (this replaces FR-ONB-12's promise).
5. Welcome has a language switch at the top, saved on the device. The not-a-bank line under the buttons is gone; slide five says it (FR-SEC-02).
6. One button shape everywhere, the app's own. The intro's titles are 24 px and its body 14/20, which leaves the 16/12 steps of ADR-0020 there only.
7. The splash borrows the streak page: a bead runs down a thread, the thread ties the knot, the thread goes, the name settles in. The page colour stays. On the web the page itself draws it in SVG and CSS while Flutter downloads, for at least the same 1.7 s, and Flutter does not play it again. The page paints first, downloads second and starts Flutter once the drawing rests (1.25 s); if the app does not load, the page says so and offers a reload: recorded in Safari on the simulator, Flutter's start blocked the thread and the knot was never drawn. For the same reason `index.html` carries the viewport tag Flutter would add later.
8. The web app builds its semantics tree only when a screen reader asks for it (Flutter's own switch) or the address has `?semantics`, which is what tests use. It was on for everyone and was rebuilt in the DOM on every scroll frame.
9. Setup picks the card skin: the picker shows the real cards, and tapping the card opens the skins. `OnboardingAccount.cardDesign` carries it. A card without art shows Simpul's knot, and its colour says the kind: cash green, brokers blue, crypto exchanges amber.
10. The tab bar's bead slides to the tab picked and the page follows from that side. The bar grows to the width it has and sits above the iPhone's home indicator. Presses in the bar show no ripple; keyboard focus still shows.

## Result
Same measurement after the change: 4.0 MB downloaded, with the development server compressing as the real host does (that is most of the difference), and half the script time per swipe. Not measured on the owner's iPhone.

## Consequences
- An account that fails to be created leaves the draft as it was, and the user can still choose another way.
- A person who goes on without an account and stays longer than a day loses what they typed. Turning a demo into an account needs a new endpoint and is not built.
- Automated browser tests must open the app with `?semantics`.

## Alternatives
- Start a demo session at Get started and turn it into an account later: needs a server change to users, limits and expiry.
- Keep the draft on the device until sign-in: money data at rest without a session, for a case (reload during setup) that costs a minute.
- The WebAssembly build (`--wasm`): experimental on Safari; to be tried if the JavaScript build is still slow.

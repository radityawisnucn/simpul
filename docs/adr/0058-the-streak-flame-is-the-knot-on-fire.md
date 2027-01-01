# ADR-0058: The streak flame is the knot on fire

Date: 2026-12-26. Status: Accepted (owner asked for it in chat on 2026-12-26: "the flame should not be generic, make it from Simpul's logo and animate that, and add micro-interactions and a sound when the streak goes up"; how it looks, moves and sounds is the implementer's). Replaces the shapes of ADR-0055; its levels, colours and the way to the next one stay. Adds D-133 and FR-SYS-09.

## Context
The flame of ADR-0055 was a drop with tongues that any app could have, and it stood still. Reaching a level looked like any other day.

## Decision
1. **The flame is the logo.** One closed thread with the same three crossings; its three loops are drawn out into three tongues. Each point of the logo has its place in the flame, so one turns into the other without a cut. Solid with the thread left open when lit, the bare thread when nothing is recorded today. Small and low at first, full from day 30, with a bright heart from day 100.
2. **The page**: the thread ties itself into the knot as before, then the knot catches fire in the colour of the level. Without a streak it stays the logo: the first day lights it.
3. **It burns for 4.5 seconds and comes to rest.** Nothing moves without end. A tap on it stirs it up again, with a light touch in the hand.
4. **Going up a level** is played once, the first time the page is open after the day that reached it: three pulls on the thread, one per loop, then the flame bursts into its new size and colour with a ring and embers. Sound and vibration follow the same clock. What was celebrated is kept on the device per user; a streak that ended and comes back is celebrated again.
5. **On Home** the chip lights from the foot up when the first record of the day comes in, with a light touch, and throws a ring when a new level waits on the page. No page or dialog opens by itself, and there is no sound there.
6. **The sound** is Simpul's own: three plucked strings and a bloom, made by `scripts/make-streak-sound.py`, so there is no licence to keep. One file, played a little higher per level.
7. **A switch in Settings** turns sounds off (on by default, kept on the device). A phone on silent stays silent: Android plays it as a system sound; an iPhone mutes web audio with its switch.
8. **Reduced motion**: no flicker, no burst, the flame changes at once. Sound and vibration stay, they are not motion.

## Consequences
- No dependency. Android plays through a channel in `MainActivity`, the web through Web Audio, as with speech (ADR-0031).
- A browser plays sound only after a touch. Opening the page by its address therefore shows a level up in silence.
- iPhones do not let web apps vibrate.

## Alternatives
- Lottie or Rive: a dependency and a file nobody can change in a review, for one drawing.
- A flame that never stops: tiring, and it drains the battery on Home.
- An audio package: far more than one short sound needs.

# ADR-0035: Cards without art look like metal, and the voice sheet shows the words

Date: 2026-12-25. Status: Accepted (owner asked for both in chat on 2026-12-25, with a reference for each). Refines ADR-0034 item 9 and the sheet of ADR-0031. Adds D-107.

## Context
A card without bank art was a flat colour with Simpul's knot in the middle, which the owner found generic. The voice sheet was a round button with a spinner: nothing showed that it heard anything until it was done.

## Decision
1. A card without art is drawn as brushed metal in the brand's or kind's colour: deep under white words and pale under dark ones, so the name keeps its contrast. A small knot stands by the name, a gold chip and the tap-to-pay arcs below it, and the knot again, large and faint, in the corner. Cash has no chip. Illustrations that name a bank carry no knot.
2. While listening, the voice sheet shows the words as they are heard, large, over dots that rain into a wave. A round button ends it. Then the words move to the field, where they can be corrected, and the dots gather into the knot.
3. The browser's recogniser is asked for interim results. Stop ends the recording and keeps what was heard; closing the sheet throws it away.
4. The wave follows the words that arrive, not loudness: the recogniser gives none, and reading the microphone ourselves would break ADR-0031 (no audio in the app).

## Consequences
- On Android the system's own dialog covers the sheet while it listens, so only the end of the drawing shows.
- Reduce motion shows a still wave and the finished knot.
- The drawings are ours; only the idea comes from the references.

## Alternatives
- Our own recorder with a real level meter: a microphone permission and audio in the app.

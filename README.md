# Sequencers

Web-based MIDI sequencer apps. Note input: Korg nanoKEY2 over USB-MIDI (Web MIDI API). Sound and sequencing run in the browser (Web Audio via Tone.js) — the nanoKEY2 is MIDI-only and makes no sound itself.

## Apps

- **loop-recorder** — live loop recorder: arm (`R`), play on the nanoKEY2 (or computer keys `A W S E D F T G Y H U J K`, `Z`/`X` for octave), notes quantize onto a looping bar; click a note or empty step and play a key to re-pitch it (`⌫` removes); scale snapping with root + mode, per-layer overdubs (mute/delete), and virtual-analog voice presets (soft keys, analog bass, acid, pluck, pad, lead).

- **flow-field** — a standalone page (no build step; lives in `public/flow-field/`): particles stream through a seeded flow field over a techno backbone. Six ringed soloist particles sing a mono lead, the low half of the stream drives the bass, crossing bursts add percussion — with Web MIDI out (lead ch 1, bass ch 2, drums split by part — kick ch 10, clap ch 11, hats ch 12 — plus the full kit on ch 13) and audio recording. - **blood-sequencer** — a standalone page plus a Blood engine (no JS build step; lives in ): the DROID v6 pattern model (4 tracks x 16 steps, pitch sliders, major/minor toggle, octave row) with the step engine written in Blood and compiled to WebAssembly (6.1 KB); WebAudio synth voices plus Web MIDI out (melody ch 1, kit ch 10, MIDI clock + start/stop). Also hosted at https://yakov.khalinsky.com/blood/sequencer/

Live at https://yakov.khalinsky.com/sequencers/flow-field/

- **blood-sequencer** — a standalone page plus a Blood engine (no JS build step; lives in ): the DROID v6 pattern model (4 tracks x 16 steps, pitch sliders, major/minor toggle, octave row) with the step engine written in Blood and compiled to WebAssembly (6.1 KB); WebAudio synth voices plus Web MIDI out (melody ch 1, kit ch 10, MIDI clock + start/stop). Also hosted at https://yakov.khalinsky.com/blood/sequencer/

Live at https://yakov.khalinsky.com/sequencers/

Web MIDI needs a secure (https) page and Chrome or Edge, with your MIDI device plugged into the computer you're browsing on. Use the https address above: the `yakovkhalinsky.github.io` address redirects over plain http, which turns Web MIDI off.

## Dev

```
npm install
npm run dev
```

Open http://localhost:5173 in a Chromium browser (Web MIDI), plug in the nanoKEY2, allow the MIDI permission prompt when asked. First press of ▶ enables audio (browser autoplay policy).

`src/core` holds shared engine pieces (MIDI input, loop engine/scheduler); `src/apps/<name>` holds each standalone sequencer app, wired up in `src/App.tsx`.
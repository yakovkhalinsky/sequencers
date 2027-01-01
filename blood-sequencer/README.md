# Blood Sequencer

A step sequencer whose engine is written in [Blood](https://blood-lang.org)
and compiled to WebAssembly (seq.wasm, 6.1 KB). The web page is only the
panel: the pattern state lives in wasm memory, the panel edits it directly,
and Blood decides every step's events.

It is the **DROID v6 pattern model** from the Techno Suitcase — the same
design as the DROID v6 web sequencer (m18-webseq) — rebuilt around a
Blood core:

- 2 bars (A + alternative) × 5 tracks × 16 steps: melody, bass, kick,
  snare, hats (hats cycle off → closed → open). Bar B defaults to A with a
  varied tail; playback can alternate A B A B
- 16 vertical pitch sliders per melodic track — pitch is a scale degree
  (0–14, two octaves), quantised by the key/mode, exactly like the P8S8
  sliders. Bass sounds an octave under the melody
- Per-track loop lengths (1–16) for polymeter, and swing on the
  off-16th steps (host scheduler)
- Per-step gate lengths: a small horizontal slider under every step
  (5–100% of the step), stored in wasm with the pattern; the per-track
  gate% dropdown sets a whole track at once
- Key selector, octave row 1–4, and editable scales: 12 presets plus a
  note toggle row — scales are a 12-bit pitch-class mask in the engine,
  and switching a note off re-voices every degree onto the notes that
  remain (sliders span two octaves of the enabled notes)
- Defaults are the v6 bar: D minor, octave 3, 122 BPM, melody all on,
  kick 1/5/9/13, snare 5/13, hats 3/7/11/15 + open hat on 16, D3–D5 contour
- **Generate** — a seeded pattern generator in Blood (deterministic per
  seed): kick on quarters + extras, snare anchored on 5/13, offbeat hats,
  random-walk melody. The checkboxes next to Generate choose which tracks
  it rewrites (`seq_generate` takes a track mask); unselected tracks keep
  their gates, notes, lengths and gate lengths, and the RNG stream is
  mask-independent, so a track generates identically alone or with all
- Sound: WebAudio synth voices (kick / snare / hats / filtered lead /
  sub bass) driven by a lookahead scheduler
- Web MIDI out: melody ch 1, bass ch 2 (the Flow Field split), kit
  ch 10 (36 kick / 38 snare / 42 closed / 46 open), plus MIDI clock
  (24 ppqn) and start/stop — so the MASTER18 patch listens the same way

Hosted at https://yakov.khalinsky.com/blood/sequencer/

## Layout

- `engine/` — the Blood package (`main.blood`, `package.blood`).
  Exports `seq_default`, `seq_generate`, `seq_step`. Buffers are
  host-owned: `gates` is 2 bars × 5 tracks × 16 i32 (tracks 0 melody,
  1 bass, 2 kick, 3 snare, 4 hats), `notes` is 2 bars × 2 melodic
  tracks × 16 i32 scale degrees, `lengths` is 5 i32 loop lengths,
  `glens` is a gates-layout buffer of per-step gate-length percents.
  `seq_step` also takes the scale as a 12-bit mask (bit i = semitone i
  enabled); a degree indexes the enabled notes, wrapping octaves.
  `seq_step` returns one packed i64 per step (gate bits + melody and
  bass MIDI notes + velocities), with each track's step wrapped by
  its own length.
- `web/` — the static page (`index.html` + built `seq.wasm`).
  No build step; serve the folder over http (file:// cannot load wasm).

## Build / run

```sh
cd engine && ./build.sh   # blood test, then rebuild ../web/seq.wasm
cd ../web && python3 -m http.server 8077
# open http://localhost:8077/
```

Status: v5 (1 Jan 2027). Engine tests: 6 passing (v6 default pattern
+ bar B tail, degree→MIDI mapping, scale-mask re-voicing incl.
pentatonic octave wrap and note-off behaviour, i64 event packing
with bass, per-track length wrapping, generator determinism/range).

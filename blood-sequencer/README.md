# Blood Sequencer

A step sequencer whose engine is written in [Blood](https://blood-lang.org)
and compiled to WebAssembly (seq.wasm, 6.1 KB). The web page is only the
panel: the pattern state lives in wasm memory, the panel edits it directly,
and Blood decides every step's events.

It is the **DROID v6 pattern model** from the Techno Suitcase — the same
design as the DROID v6 web sequencer (m18-webseq) — rebuilt around a
Blood core:

- 4 tracks × 16 steps: melody, kick, snare, hats (hats cycle off → closed → open)
- 16 vertical pitch sliders — melody pitch is a scale degree (0–14, two
  octaves), quantised by the key/mode, exactly like the P8S8 sliders
- Key selector, major/minor toggle, octave row 1–4 (the v6 controls)
- Defaults are the v6 bar: D minor, octave 3, 122 BPM, melody all on,
  kick 1/5/9/13, snare 5/13, hats 3/7/11/15 + open hat on 16, D3–D5 contour
- **Generate** — a seeded pattern generator in Blood (deterministic per
  seed): kick on quarters + extras, snare anchored on 5/13, offbeat hats,
  random-walk melody
- Sound: WebAudio synth voices (kick / snare / hats / filtered lead)
  driven by a lookahead scheduler
- Web MIDI out with the same mapping as the DROID v6 web sequencer:
  melody ch 1, kit ch 10 (36 kick / 38 snare / 42 closed / 46 open),
  plus MIDI clock (24 ppqn) and start/stop — so the MASTER18 patch
  listens the same way

Hosted at https://yakov.khalinsky.com/blood/sequencer/

## Layout

- `engine/` — the Blood package (`main.blood`, `package.blood`).
  Exports `seq_default`, `seq_generate`, `seq_step`. Buffers are
  host-owned: `gates` is 4×16 i32 (tracks 0 melody, 1 kick, 2 snare,
  3 hats), `notes` is 16 i32 scale degrees. `seq_step` returns one
  packed i32 per step (drum/melody bits + MIDI note + velocity).
- `web/` — the static page (`index.html` + built `seq.wasm`).
  No build step; serve the folder over http (file:// cannot load wasm).

## Build / run

```sh
cd engine && ./build.sh   # blood test, then rebuild ../web/seq.wasm
cd ../web && python3 -m http.server 8077
# open http://localhost:8077/
```

Status: v1 (1 Jan 2027), built and browser-verified. Engine tests:
4 passing (v6 default pattern, degree→MIDI mapping incl. clamping,
event packing, generator determinism/range).

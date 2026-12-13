// Procedural sound effects with the Web Audio API: no audio files needed.
export type Sfx =
  | "blip" | "select" | "attack" | "crit" | "wrong" | "impact"
  | "whoosh" | "roar" | "victory" | "defeat" | "heal" | "potion" | "record";

let ctx: AudioContext | null = null;
let muted = false;

export function setMuted(m: boolean) {
  muted = m;
  if (m) stopMusic();
}

function ac(): AudioContext | null {
  if (typeof window === "undefined") return null;
  ctx ??= new AudioContext();
  if (ctx.state === "suspended") void ctx.resume();
  return ctx;
}

function tone(freq: number, dur: number, type: OscillatorType, gain: number, delay = 0, slideTo?: number) {
  const a = ac();
  if (!a) return;
  const t = a.currentTime + delay;
  const o = a.createOscillator();
  const g = a.createGain();
  o.type = type;
  o.frequency.setValueAtTime(freq, t);
  if (slideTo) o.frequency.exponentialRampToValueAtTime(slideTo, t + dur);
  g.gain.setValueAtTime(gain, t);
  g.gain.exponentialRampToValueAtTime(0.0001, t + dur);
  o.connect(g).connect(a.destination);
  o.start(t);
  o.stop(t + dur + 0.02);
}

function noise(dur: number, gain: number, lowpass: number, delay = 0) {
  const a = ac();
  if (!a) return;
  const t = a.currentTime + delay;
  const buf = a.createBuffer(1, Math.floor(a.sampleRate * dur), a.sampleRate);
  const data = buf.getChannelData(0);
  for (let i = 0; i < data.length; i++) data[i] = (Math.random() * 2 - 1) * (1 - i / data.length);
  const src = a.createBufferSource();
  src.buffer = buf;
  const f = a.createBiquadFilter();
  f.type = "lowpass";
  f.frequency.value = lowpass;
  const g = a.createGain();
  g.gain.value = gain;
  src.connect(f).connect(g).connect(a.destination);
  src.start(t);
}

export function playSfx(name: Sfx) {
  if (muted) return;
  switch (name) {
    case "blip": tone(660, 0.06, "square", 0.05); break;
    case "select": tone(520, 0.08, "triangle", 0.08); tone(780, 0.1, "triangle", 0.08, 0.07); break;
    case "attack": tone(440, 0.12, "sawtooth", 0.07, 0, 880); noise(0.2, 0.15, 1800, 0.05); break;
    case "crit": tone(523, 0.1, "square", 0.07); tone(784, 0.1, "square", 0.07, 0.08); tone(1046, 0.18, "square", 0.07, 0.16); noise(0.3, 0.2, 2400, 0.1); break;
    case "wrong": tone(220, 0.25, "sawtooth", 0.08, 0, 110); break;
    case "impact": noise(0.35, 0.35, 900); tone(90, 0.3, "sine", 0.25, 0, 40); break;
    case "whoosh": noise(0.3, 0.12, 3000); break;
    case "roar": noise(0.7, 0.3, 500); tone(80, 0.7, "sawtooth", 0.12, 0, 50); break;
    case "victory": [523, 659, 784, 1046].forEach((f, i) => tone(f, 0.22, "triangle", 0.09, i * 0.14)); break;
    case "heal": [523, 659, 784, 1046, 1318].forEach((f, i) => tone(f, 0.15, "sine", 0.08, i * 0.06)); break;
    case "potion": tone(300, 0.35, "sine", 0.1, 0, 1200); noise(0.25, 0.08, 4000, 0.1); break;
    case "record": [784, 988, 1175, 1568].forEach((f, i) => tone(f, 0.18, "square", 0.05, i * 0.1)); break;
    case "defeat": [392, 330, 262, 196].forEach((f, i) => tone(f, 0.3, "triangle", 0.08, i * 0.18)); break;
  }
}

// Background music: a procedural lofi loop (jazzy 7th chords on a soft electric piano,
// lazy boom-bap drums with swung hats, a round bass and vinyl crackle), all through a warm lowpass.
// `tense` (low hearts) opens the filter and nudges the tempo up a little.
let musicTimer: number | null = null;
let tense = false;
let bus: GainNode | null = null;
let warmth: BiquadFilterNode | null = null;
let crackle: AudioBufferSourceNode | null = null;

const midi = (n: number) => 440 * 2 ** ((n - 69) / 12);
// ii-V-I-vi in C, voiced as 9ths/7ths: Dm9, G13, Cmaj9, Am9 (MIDI notes, bass first)
const CHORDS = [
  { bass: 38, notes: [53, 57, 60, 64] },
  { bass: 43, notes: [53, 57, 59, 64] },
  { bass: 36, notes: [52, 55, 59, 62] },
  { bass: 45, notes: [55, 60, 64, 67] },
];
const MELODY = [72, 74, 76, 79, 81]; // C major pentatonic

export function setMusicTension(t: boolean) {
  tense = t;
  if (warmth && ctx) warmth.frequency.setTargetAtTime(t ? 3200 : 1500, ctx.currentTime, 0.8);
}

function voice(a: AudioContext, freq: number, t: number, dur: number, gain: number, type: OscillatorType, detune = 0) {
  const o = a.createOscillator();
  const g = a.createGain();
  o.type = type;
  o.frequency.value = freq;
  o.detune.value = detune;
  g.gain.setValueAtTime(0.0001, t);
  g.gain.exponentialRampToValueAtTime(gain, t + 0.03);
  g.gain.exponentialRampToValueAtTime(0.0001, t + dur);
  o.connect(g).connect(warmth!);
  o.start(t);
  o.stop(t + dur + 0.05);
}

function hit(a: AudioContext, t: number, dur: number, gain: number, filter: BiquadFilterType, freq: number) {
  const len = Math.floor(a.sampleRate * dur);
  const buf = a.createBuffer(1, len, a.sampleRate);
  const d = buf.getChannelData(0);
  for (let i = 0; i < len; i++) d[i] = (Math.random() * 2 - 1) * (1 - i / len) ** 2;
  const src = a.createBufferSource();
  src.buffer = buf;
  const f = a.createBiquadFilter();
  f.type = filter;
  f.frequency.value = freq;
  const g = a.createGain();
  g.gain.value = gain;
  src.connect(f).connect(g).connect(warmth!);
  src.start(t);
}

function kick(a: AudioContext, t: number) {
  const o = a.createOscillator();
  const g = a.createGain();
  o.frequency.setValueAtTime(110, t);
  o.frequency.exponentialRampToValueAtTime(42, t + 0.22);
  g.gain.setValueAtTime(0.5, t);
  g.gain.exponentialRampToValueAtTime(0.0001, t + 0.35);
  o.connect(g).connect(warmth!);
  o.start(t);
  o.stop(t + 0.4);
}

function startCrackle(a: AudioContext) {
  const len = a.sampleRate * 4;
  const buf = a.createBuffer(1, len, a.sampleRate);
  const d = buf.getChannelData(0);
  for (let i = 0; i < len; i++) {
    d[i] = (Math.random() * 2 - 1) * 0.015; // hiss
    if (Math.random() < 0.0004) d[i] = (Math.random() * 2 - 1) * 0.6; // pops
  }
  crackle = a.createBufferSource();
  crackle.buffer = buf;
  crackle.loop = true;
  const g = a.createGain();
  g.gain.value = 0.35;
  crackle.connect(g).connect(bus!);
  crackle.start();
}

export function startMusic() {
  const a = ac();
  if (muted || musicTimer !== null || !a) return;
  bus = a.createGain();
  bus.gain.value = 0.55;
  bus.connect(a.destination);
  warmth = a.createBiquadFilter();
  warmth.type = "lowpass";
  warmth.frequency.value = tense ? 3200 : 1500;
  warmth.Q.value = 0.7;
  warmth.connect(bus);
  startCrackle(a);

  let bar = 0;
  let next = a.currentTime + 0.1;
  const play = () => {
    const beat = 60 / (tense ? 84 : 74);
    const swing = beat * 0.16;
    const t0 = Math.max(next, a.currentTime + 0.05); // timers run late in background tabs
    const chord = CHORDS[bar % CHORDS.length];

    // Electric piano: chord on beat 1, a softer re-strike on the "and" of 3
    for (const [at, vel] of [[0, 0.05], [2.5, 0.028]] as const) {
      chord.notes.forEach((n, i) => {
        const tt = t0 + at * beat + i * 0.012; // slight strum
        voice(a, midi(n), tt, beat * 2.4, vel, "sine", (Math.random() - 0.5) * 12);
        voice(a, midi(n), tt, beat * 1.2, vel * 0.35, "triangle", 7);
      });
    }
    // Bass on 1, the "and" of 2, and 3
    for (const at of [0, 1.5, 2]) voice(a, midi(chord.bass), t0 + at * beat, beat * 0.9, 0.16, "sine");
    // Drums: kick 1 and the "and" of 2-ish, brushed snare on 2 and 4, swung hats
    kick(a, t0);
    kick(a, t0 + 2.5 * beat);
    hit(a, t0 + beat, 0.22, 0.22, "bandpass", 1800);
    hit(a, t0 + 3 * beat, 0.22, 0.22, "bandpass", 1800);
    for (let i = 0; i < 8; i++) {
      const tt = t0 + (i / 2) * beat + (i % 2 ? swing : 0);
      hit(a, tt, 0.05, i % 2 ? 0.05 : 0.08, "highpass", 7000);
    }
    // A lazy melody note now and then
    if (bar % 2 === 1 || Math.random() < 0.4) {
      const n = MELODY[Math.floor(Math.random() * MELODY.length)];
      voice(a, midi(n), t0 + (Math.random() < 0.5 ? 1 : 1.5) * beat + swing, beat * 1.6, 0.035, "triangle");
    }

    bar++;
    next = t0 + 4 * beat;
    // Schedule the next bar shortly before this one ends.
    musicTimer = window.setTimeout(play, Math.max(0, (next - a.currentTime - 0.25) * 1000));
  };
  play();
}

export function stopMusic() {
  if (musicTimer !== null) window.clearTimeout(musicTimer);
  musicTimer = null;
  if (ctx && bus) {
    const b = bus;
    b.gain.setTargetAtTime(0.0001, ctx.currentTime, 0.15);
    window.setTimeout(() => b.disconnect(), 800);
  }
  crackle?.stop();
  crackle = null;
  bus = null;
  warmth = null;
}

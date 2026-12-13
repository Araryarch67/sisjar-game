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

// Background music: a slow minor arpeggio over a drone, scheduled a bar ahead.
// `tense` speeds it up and lifts it an octave when the hunter is low on hearts.
let musicTimer: number | null = null;
let tense = false;
const PROGRESSION = [
  [220, 261.6, 329.6], [174.6, 220, 261.6], [196, 246.9, 293.7], [164.8, 207.7, 246.9],
];

export function setMusicTension(t: boolean) {
  tense = t;
}

export function startMusic() {
  if (muted || musicTimer !== null || !ac()) return;
  let bar = 0;
  const play = () => {
    const chord = PROGRESSION[bar % PROGRESSION.length];
    const step = tense ? 0.16 : 0.24;
    tone(chord[0] / 2, step * 8, "triangle", 0.035);
    for (let i = 0; i < 8; i++) {
      const f = chord[[0, 1, 2, 1, 2, 0, 1, 2][i]] * (tense ? 2 : 1);
      tone(f, step * 0.9, "sine", 0.022, i * step);
    }
    bar++;
    musicTimer = window.setTimeout(play, step * 8 * 1000);
  };
  play();
}

export function stopMusic() {
  if (musicTimer !== null) window.clearTimeout(musicTimer);
  musicTimer = null;
}

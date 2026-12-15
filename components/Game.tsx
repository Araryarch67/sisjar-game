"use client";

import { useCallback, useEffect, useRef, useState } from "react";
import { Arena, type Theme } from "@/lib/arena";
import { playSfx, setMuted, setMusicTension, startMusic, stopMusic } from "@/lib/audio";
import {
  STAGES, buildSession, checkShortAnswer, formatCorrectAnswer, letter, stageQuestionCount,
  shuffle, typeLabel, type Question,
} from "@/lib/quiz";
import { DEFAULT_NAME, MAX_NAME, loadSave, withBest, withName, withClear, withMistake, withoutMistake, writeSave, type SaveData } from "@/lib/save";
import storyJson from "@/lib/data/story.json";
import cheatsheet from "@/lib/data/cheatsheet.json";
import Diagram from "./Diagram";
import { buildLessons, type Lesson } from "@/lib/lesson";
import { BBCode, Explanation, Glossary } from "./RichText";
import { GLOSSARY } from "@/lib/glossary";

type Line = [string, string];
const story = storyJson as unknown as {
  speakers: Record<string, { name: string; color: string }>;
  prologue: Line[];
  intro: Record<string, Line[]>;
  victory: Record<string, string>;
  defeat: Record<string, string>;
  theme: Record<string, Theme & { region: string }>;
};

const MAX_HEARTS = 5;
const START_POTIONS = 2;
const MAX_POTIONS = 3;

// Up to +50 for a quick answer: full bonus within 6 s, gone after 20 s.
function speedBonus(secs: number): number {
  return Math.round(50 * Math.min(1, Math.max(0, (20 - secs) / 14)));
}
const HINT_OFF = "Butuh petunjuk? Klik di sini (serangan berikutnya jadi lemah)";

type Screen = "name" | "menu" | "card" | "dialog" | "lesson" | "play" | "recap" | "result";
type Phase = "gate" | "popup" | "feedback" | "resolved";

interface Run {
  stageId: string;
  mistakeMode: boolean;
  practice: boolean; // study mode: no hearts lost, answers can be revealed, nothing recorded as a clear
  qs: Question[];
  idx: number;
  hearts: number;
  score: number;
  streak: number;
  maxStreak: number;
  correct: number;
  bossHp: number;
  bossMax: number;
  wrong: Question[];
  answers: Record<string, string>; // what the player answered on each wrong question
  potions: number;
  fastest: number;
  newBest: boolean;
}

interface Feedback {
  userAnswer: string;
  correct?: boolean; // study mode also explains answers the player got right
}

interface Popup {
  text: string;
  x: number;
  y: number;
  key: number;
}

export default function Game() {
  const hostRef = useRef<HTMLDivElement>(null);
  const arenaRef = useRef<Arena | null>(null);
  const [save, setSave] = useState<SaveData | null>(null);
  const [screen, setScreen] = useState<Screen>("menu");
  const [run, setRun] = useState<Run | null>(null);
  const [phase, setPhase] = useState<Phase>("gate");
  const [lane, setLaneState] = useState(-1);
  const [hintUsed, setHintUsed] = useState(false);
  const [showDiagram, setShowDiagram] = useState(false);
  const [feedback, setFeedback] = useState<Feedback | null>(null);
  const [multiSel, setMultiSel] = useState<number[]>([]);
  const [order, setOrder] = useState<string[]>([]);
  const [swapFirst, setSwapFirst] = useState(-1);
  const [shortText, setShortText] = useState("");
  const [banner, setBanner] = useState<{ text: string; color: string; key: number } | null>(null);
  const [dmg, setDmg] = useState<Popup | null>(null);
  const [hurt, setHurt] = useState(0);
  const [paused, setPaused] = useState(false);
  const [grimoire, setGrimoire] = useState<string | null>(null);
  const [dialog, setDialog] = useState<{ lines: Line[]; i: number; shown: number; done: () => void } | null>(null);
  const [cardStage, setCardStage] = useState<string | null>(null);
  const [bossTrail, setBossTrail] = useState(0);
  const [practiceOn, setPracticeOn] = useState(false);
  const [showKamus, setShowKamus] = useState(false);

  const runRef = useRef(run);
  runRef.current = run;
  const phaseRef = useRef(phase);
  phaseRef.current = phase;
  const saveRef = useRef(save);
  saveRef.current = save;
  const autoNext = useRef<number | null>(null);
  const qStart = useRef(0);
  const [lessons, setLessons] = useState<Lesson[]>([]);
  const [lessonIdx, setLessonIdx] = useState(0);
  const [recapOpen, setRecapOpen] = useState<string | null>(null);
  const [nameDraft, setNameDraft] = useState("");
  const playerName = save?.playerName || DEFAULT_NAME;
  const say = (lines: Line[]): Line[] =>
    lines.map(([who, text]) => [who, withName(text, saveRef.current?.playerName ?? "")]);

  const submitName = () => {
    const name = nameDraft.trim().slice(0, MAX_NAME);
    if (!name) return playSfx("wrong");
    playSfx("select");
    const s = { ...saveRef.current!, playerName: name };
    persist(s);
    saveRef.current = s;
    if (s.seenPrologue) return setScreen("menu");
    // First visit: the prologue plays right after the hunter is named.
    setDialog({
      lines: say(story.prologue), i: 0, shown: 0,
      done: () => {
        persist({ ...loadSave(), seenPrologue: true });
        setScreen("menu");
      },
    });
    setScreen("dialog");
  };
  const [removed, setRemoved] = useState<number[]>([]);

  const q: Question | null = run ? run.qs[run.idx] : null;

  const persist = useCallback((s: SaveData) => {
    setSave(s);
    writeSave(s);
  }, []);

  // --- 3D arena lifecycle ---------------------------------------------------
  useEffect(() => {
    const s = loadSave();
    setSave(s);
    setMuted(s.muted);
    const arena = new Arena(hostRef.current!);
    arena.setTheme("ch1", story.theme.ch1);
    arenaRef.current = arena;
    if (!s.playerName) {
      setNameDraft("");
      setScreen("name");
    }
    return () => arena.dispose();
  }, [persist]);

  // Typewriter for dialog lines
  useEffect(() => {
    if (!dialog) return;
    const full = dialog.lines[dialog.i][1].length;
    if (dialog.shown >= full) return;
    const id = window.setTimeout(() => setDialog((d) => (d ? { ...d, shown: d.shown + 2 } : d)), 16);
    return () => window.clearTimeout(id);
  }, [dialog]);

  // Boss HP trail drains after the main bar
  useEffect(() => {
    if (!run) return;
    const id = window.setTimeout(() => setBossTrail(run.bossHp), 450);
    return () => window.clearTimeout(id);
  }, [run?.bossHp, run]);

  const flashBanner = (text: string, color: string) => setBanner({ text, color, key: Date.now() });

  // --- Dialog -----------------------------------------------------------------
  const advanceDialog = useCallback(() => {
    setDialog((d) => {
      if (!d) return d;
      const full = d.lines[d.i][1].length;
      if (d.shown < full) return { ...d, shown: full };
      playSfx("blip");
      if (d.i + 1 < d.lines.length) return { ...d, i: d.i + 1, shown: 0 };
      window.setTimeout(d.done, 0);
      return null;
    });
  }, []);

  const skipDialog = () => {
    const d = dialog;
    setDialog(null);
    d?.done();
  };

  // --- Question flow -----------------------------------------------------------
  const loadQuestion = useCallback((r: Run) => {
    const question = r.qs[r.idx];
    setPhase("gate");
    setRemoved([]);
    qStart.current = performance.now();
    setLaneState(-1);
    setHintUsed(false);
    setShowDiagram(false);
    setShowKamus(false);
    setFeedback(null);
    setMultiSel([]);
    setSwapFirst(-1);
    setShortText("");
    if (question.type === "order") {
      let o = shuffle(question.items!);
      if (o.join() === question.items!.join()) o = [o[1], o[0], ...o.slice(2)];
      setOrder(o);
    }
    setScreen("play");
    const arena = arenaRef.current!;
    if (question.type === "mcq") arena.startGate("mcq");
    else {
      flashBanner("SEGEL KUNO MENGHADANG", "var(--gold)");
      arena.startGate("barrier");
    }
  }, []);

  const startRun = useCallback((stageId: string, mistakeMode: boolean, practice = false) => {
    const s = saveRef.current!;
    const qs = buildSession(stageId, mistakeMode ? s.mistakes : null);
    if (qs.length === 0) return;
    playSfx("select");
    const bossStage = mistakeMode ? "final" : stageId;
    arenaRef.current!.setTheme(bossStage, story.theme[bossStage]);
    const r: Run = {
      stageId, mistakeMode, practice, qs, idx: 0, hearts: MAX_HEARTS, score: 0, streak: 0, maxStreak: 0,
      correct: 0, bossHp: qs.length, bossMax: qs.length, wrong: [], answers: {}, potions: START_POTIONS, fastest: 0, newBest: false,
    };
    setRun(r);
    setBossTrail(qs.length);
    setMusicTension(false);
    setPaused(false);
    if (mistakeMode || practice) {
      loadQuestion(r);
      return;
    }
    setCardStage(stageId);
    setScreen("card");
    window.setTimeout(() => {
      setCardStage(null);
      setDialog({
        lines: say(story.intro[stageId]), i: 0, shown: 0,
        done: () => {
          // Study first: one slide per topic of this chapter (the final mixes every chapter, so it goes straight in).
          const ls = stageId === "final" ? [] : buildLessons(stageId);
          if (ls.length === 0) return loadQuestion(runRef.current!);
          setLessons(ls);
          setLessonIdx(0);
          setScreen("lesson");
        },
      });
      setScreen("dialog");
    }, 2400);
  }, [loadQuestion]);

  const finishRun = useCallback(() => {
    const r = runRef.current!;
    arenaRef.current!.paused = true;
    const answered = r.idx + 1;
    const acc = (r.correct / Math.max(1, answered)) * 100;
    const victory = r.hearts > 0;
    stopMusic();
    if (!r.mistakeMode && !r.practice && r.score > (saveRef.current!.best[r.stageId] ?? 0)) {
      persist(withBest(saveRef.current!, r.stageId, r.score));
      setRun({ ...r, newBest: true });
      window.setTimeout(() => playSfx("record"), 900);
    }
    if (victory) {
      if (r.bossHp > 0) arenaRef.current!.bossDefeated();
      playSfx("victory");
      if (!r.mistakeMode && !r.practice) {
        const rank = acc >= 90 ? "S" : acc >= 75 ? "A" : "B";
        persist(withClear(saveRef.current!, r.stageId, rank));
      }
      setScreen("result");
    } else {
      playSfx("defeat");
      // Losing shows a study recap of every mistake before the final score.
      setRecapOpen(null);
      setScreen("recap");
    }
  }, [persist]);

  const isOver = (r: Run) => r.hearts <= 0 || r.idx >= r.qs.length - 1;

  const nextQuestion = useCallback(() => {
    if (autoNext.current) window.clearTimeout(autoNext.current);
    autoNext.current = null;
    const r = runRef.current;
    if (!r) return;
    playSfx("blip");
    if (isOver(r)) {
      finishRun();
      return;
    }
    const nr = { ...r, idx: r.idx + 1 };
    setRun(nr);
    loadQuestion(nr);
  }, [finishRun, loadQuestion]);

  const resolve = useCallback((correct: boolean, userAnswer: string, revealed = false) => {
    const r = runRef.current!;
    const question = r.qs[r.idx];
    const arena = arenaRef.current!;
    arena.resolveGate(correct);
    let s = saveRef.current!;
    if (correct) {
      const streak = r.streak + 1;
      const crit = streak >= 3;
      let pts = crit ? 200 : 100;
      const secs = (performance.now() - qStart.current) / 1000;
      const fast = hintUsed ? 0 : speedBonus(secs);
      if (hintUsed) pts = Math.floor(pts / 2);
      const heal = streak % 5 === 0 && r.hearts < MAX_HEARTS;
      const potion = streak % 4 === 0 && r.potions < MAX_POTIONS;
      const nr: Run = {
        ...r, correct: r.correct + 1, streak, maxStreak: Math.max(r.maxStreak, streak),
        score: r.score + pts + fast, bossHp: Math.max(0, r.bossHp - 1),
        hearts: r.hearts + (heal ? 1 : 0), potions: r.potions + (potion ? 1 : 0),
        fastest: fast >= 45 ? r.fastest + 1 : r.fastest,
      };
      setMusicTension(nr.hearts <= 2);
      if (heal) window.setTimeout(() => playSfx("heal"), 500);
      const last = isOver(nr) && nr.hearts > 0;
      if (last) nr.bossHp = 0;
      setRun(nr);
      arena.attackBoss(crit);
      playSfx(crit ? "crit" : "attack");
      window.setTimeout(() => {
        const p = arena.bossScreenPos();
        setDmg({ text: crit ? "KRITIS!" : "KENA!", x: p.x, y: p.y, key: Date.now() });
        playSfx("impact");
      }, 330);
      s = { ...s, totalXp: s.totalXp + 15 };
      if (r.mistakeMode) s = withoutMistake(s, question.id);
      persist(s);
      setPhase("resolved");
      if (last) {
        arena.bossDefeated();
        flashBanner(`${story.speakers[r.mistakeMode ? "final" : r.stageId].name} BERHASIL DIBURU!`, "var(--gold)");
      } else {
        const extra = heal ? "  ·  NYAWA PULIH!" : potion ? "  ·  +1 RAMUAN!" : "";
        const quick = fast >= 45 ? "KILAT" : fast > 0 ? "CEPAT" : "";
        flashBanner(
          `SERANGAN TELAK +${pts}${quick ? `  ·  ${quick} +${fast}` : ""}  ·  COMBO x${streak}${extra}`,
          heal ? "var(--cyan)" : crit ? "var(--gold)" : "var(--green)",
        );
      }
      autoNext.current = window.setTimeout(() => {
        if (!r.practice) return nextQuestion();
        setFeedback({ userAnswer, correct: true });
        setShowDiagram(true);
        setPhase("feedback");
      }, last ? 2000 : 1000);
    } else {
      const nr: Run = { ...r, streak: 0, hearts: r.practice ? r.hearts : Math.max(0, r.hearts - 1), wrong: [...r.wrong, question],
        answers: { ...r.answers, [question.id]: userAnswer },
      };
      setRun(nr);
      setMusicTension(nr.hearts <= 2);
      if (!revealed) {
        arena.bossAttack();
        playSfx("roar");
        window.setTimeout(() => playSfx("wrong"), 250);
        setHurt(Date.now());
      }
      persist(withMistake(s, question.id));
      setFeedback({ userAnswer });
      setShowDiagram(true);
      setPhase("feedback");
    }
  }, [hintUsed, nextQuestion, persist]);

  // Arena callbacks always see the latest state through refs
  useEffect(() => {
    const arena = arenaRef.current;
    if (!arena) return;
    arena.onGateHit = (l) => {
      const r = runRef.current;
      if (!r || phaseRef.current !== "gate") return;
      const question = r.qs[r.idx];
      if (question.type !== "mcq") return;
      resolve(l === Number(question.answer), `[${letter(l)}] ${question.options![l]}`);
    };
    arena.onBarrier = () => {
      playSfx("select");
      setPhase("popup");
    };
  }, [resolve]);

  const removedRef = useRef(removed);
  removedRef.current = removed;

  const chooseLane = useCallback((i: number) => {
    if (phaseRef.current !== "gate" || !runRef.current || removedRef.current.includes(i)) return;
    const arena = arenaRef.current!;
    if (arena.lane === i) {
      playSfx("whoosh");
      arena.dash();
    } else {
      playSfx("blip");
      arena.setLane(i);
      setLaneState(i);
    }
  }, []);

  const startHunt = () => {
    playSfx("select");
    loadQuestion(runRef.current!);
  };

  const lessonStep = (dir: number) => {
    const next = lessonIdx + dir;
    if (next < 0) return;
    if (next >= lessons.length) return startHunt();
    playSfx("blip");
    setLessonIdx(next);
  };

  // Potion of Revealing: two wrong gates (MCQ) or wrong options (multi) vanish.
  const drinkPotion = () => {
    const r = runRef.current;
    if (!r || !q || r.potions <= 0 || removed.length > 0) return;
    if (!(phase === "gate" && q.type === "mcq") && !(phase === "popup" && q.type === "multi")) return;
    const right = q.type === "mcq" ? [Number(q.answer)] : (q.answers ?? []).map(Number);
    const wrongIdx = shuffle(q.options!.map((_, i) => i).filter((i) => !right.includes(i)));
    const drop = wrongIdx.slice(0, q.type === "mcq" ? 2 : Math.max(1, wrongIdx.length - 1));
    if (drop.length === 0) return;
    playSfx("potion");
    setRemoved(drop);
    setRun({ ...r, potions: r.potions - 1 });
    if (q.type === "mcq") {
      drop.forEach((i) => arenaRef.current!.hideGate(i));
      if (drop.includes(lane)) setLaneState(-1);
    } else setMultiSel((m) => m.filter((i) => !drop.includes(i)));
  };

  // Study mode only: show the answer and explanation without answering.
  const reveal = () => {
    if (!q || !run?.practice || (phase !== "gate" && phase !== "popup")) return;
    playSfx("select");
    resolve(false, "(tidak dijawab, lihat jawaban)", true);
  };

  const submitPopup = () => {
    if (!q || phase !== "popup") return;
    if (q.type === "multi") {
      if (multiSel.length === 0) return playSfx("wrong");
      const want = [...(q.answers ?? []).map(Number)].sort().join();
      const got = [...multiSel].sort().join();
      const picked = [...multiSel].sort().map((i) => `[${letter(i)}] ${q.options![i]}`);
      resolve(want === got, "\n" + picked.join("\n"));
    } else if (q.type === "order") {
      resolve(order.join("\u0000") === q.items!.join("\u0000"), "\n" + order.map((it, i) => `${i + 1}. ${it}`).join("\n"));
    } else if (q.type === "short") {
      if (!shortText.trim()) return playSfx("wrong");
      resolve(checkShortAnswer(q, shortText), shortText.trim());
    }
  };

  const toggleMulti = (i: number) => {
    playSfx("blip");
    setMultiSel((m) => (m.includes(i) ? m.filter((x) => x !== i) : [...m, i]));
  };

  const swapOrder = (a: number, b: number) => {
    if (b < 0 || b >= order.length) return;
    playSfx("blip");
    setOrder((o) => {
      const n = o.slice();
      [n[a], n[b]] = [n[b], n[a]];
      return n;
    });
    setSwapFirst(-1);
  };

  const clickOrderItem = (i: number) => {
    if (swapFirst === -1) {
      playSfx("blip");
      setSwapFirst(i);
    } else if (swapFirst === i) setSwapFirst(-1);
    else swapOrder(swapFirst, i);
  };

  const openPause = () => {
    if (screen !== "play" || paused) return;
    playSfx("blip");
    setPaused(true);
  };

  const quitToMenu = () => {
    if (autoNext.current) window.clearTimeout(autoNext.current);
    arenaRef.current!.idle();
    setPaused(false);
    setRun(null);
    setScreen("menu");
  };

  const toggleMute = () => {
    const s = { ...saveRef.current!, muted: !saveRef.current!.muted };
    setMuted(s.muted);
    persist(s);
  };

  // Lofi plays while studying and hunting, and follows the mute toggle
  useEffect(() => {
    if ((screen === "play" || screen === "lesson") && !save?.muted) startMusic();
    if (screen === "menu" || save?.muted) stopMusic();
  }, [screen, save?.muted]);

  // Pausing freezes the runner; it resumes only if a gate was still in progress
  useEffect(() => {
    const arena = arenaRef.current;
    if (!arena || screen !== "play") return;
    if (paused || grimoire) arena.paused = true;
    else if (phase === "gate") arena.paused = false;
  }, [paused, grimoire, phase, screen]);

  // --- Keyboard ---------------------------------------------------------------
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      const typing = (e.target as HTMLElement)?.tagName === "INPUT";
      if (e.key === "Escape") {
        if (grimoire) setGrimoire(null);
        else if (paused) setPaused(false);
        else openPause();
        return;
      }
      if (dialog && (e.key === " " || e.key === "Enter")) {
        e.preventDefault();
        advanceDialog();
        return;
      }
      if (screen === "lesson") {
        if (e.key === "ArrowRight" || e.key === "Enter" || e.key === " ") {
          e.preventDefault();
          lessonStep(1);
        } else if (e.key === "ArrowLeft") lessonStep(-1);
        return;
      }
      if (screen !== "play" || paused || grimoire || typing) return;
      if (phase === "feedback" && (e.key === " " || e.key === "Enter")) {
        e.preventDefault();
        nextQuestion();
        return;
      }
      if (e.key === "q" || e.key === "Q") {
        drinkPotion();
        return;
      }
      if (phase !== "gate" || q?.type !== "mcq") return;
      const cur = arenaRef.current!.lane;
      const open = [0, 1, 2, 3].filter((i) => !removed.includes(i));
      const step = (dir: number) => {
        if (cur < 0) return chooseLane(dir < 0 ? open[0] : open[open.length - 1]);
        const next = dir < 0 ? open.filter((i) => i < cur).pop() : open.find((i) => i > cur);
        if (next !== undefined) chooseLane(next);
      };
      if (["a", "A", "ArrowLeft"].includes(e.key)) step(-1);
      else if (["d", "D", "ArrowRight"].includes(e.key)) step(1);
      else if (["w", "W", " ", "ArrowUp", "Enter"].includes(e.key) && cur >= 0) {
        e.preventDefault();
        chooseLane(cur);
      } else if (["1", "2", "3", "4"].includes(e.key)) chooseLane(Number(e.key) - 1);
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  });

  // --- Render -----------------------------------------------------------------
  const theme = run ? story.theme[run.mistakeMode ? "final" : run.stageId] : null;
  const bossName = run ? story.speakers[run.mistakeMode ? "final" : run.stageId].name : "";
  const showHud = screen === "play" && !!run;
  const letterbox = screen === "card" || screen === "dialog";

  return (
    <div className="game">
      <div ref={hostRef} className="arena" />
      <div className={`vignette ${hurt ? "hurt" : ""}`} key={hurt} />
      <div className={`letterbox top ${letterbox ? "on" : ""}`} />
      <div className={`letterbox bottom ${letterbox ? "on" : ""}`} />

      {showHud && run && theme && (
        <div className="hud">
          <div className="hud-left">
            <div className="hud-name">{playerName.toUpperCase()} <span>PEMBURU SINYAL</span></div>
            {run.practice ? <div className="hud-practice">MODE BELAJAR · TANPA NYAWA</div> : <div className="hp">
              {Array.from({ length: MAX_HEARTS }, (_, i) => (
                <i key={i} className={i < run.hearts ? (run.hearts <= 2 ? "low" : "on") : ""} />
              ))}
            </div>}
            <div className="potions" title="Ramuan Penyingkap (Q): hapus 2 pilihan salah">
              {Array.from({ length: run.potions }, (_, i) => <i key={i} />)}
              <span>RAMUAN</span>
            </div>
            {run.streak >= 2 && (
              <div className="combo" key={run.streak}>x{run.streak} <span>COMBO</span></div>
            )}
          </div>
          <div className="hud-center">
            <div className="hud-region">{theme.region}</div>
            <div className="hud-boss">{bossName}</div>
            <div className="bossbar">
              <i className="cap" />
              <div className="track">
                <div className="trail" style={{ width: `${(bossTrail / run.bossMax) * 100}%` }} />
                <div className="fill" style={{ width: `${(run.bossHp / run.bossMax) * 100}%` }} />
              </div>
              <i className="cap" />
            </div>
          </div>
          <div className="hud-right">
            <div className="hud-count"><span>SOAL</span> {Math.min(run.idx + 1, run.qs.length)}/{run.qs.length}</div>
            <div className="hud-score">SKOR {run.score}</div>
            <button className="linkbtn" onClick={openPause}>ESC · JEDA</button>
          </div>
        </div>
      )}

      {banner && (
        <div className="banner" key={banner.key} style={{ color: banner.color }} onAnimationEnd={() => setBanner(null)}>
          {banner.text}
        </div>
      )}
      {dmg && (
        <div className="dmg" key={dmg.key} style={{ left: dmg.x, top: dmg.y }} onAnimationEnd={() => setDmg(null)}>
          {dmg.text}
        </div>
      )}

      {/* MCQ: question card on top, gate options at the bottom */}
      {screen === "play" && q?.type === "mcq" && phase === "gate" && (
        <>
          <div className="qcard panel">
            <div className="badges">
              <span className="badge cyan">PILIHAN GANDA</span>
              <span className="badge purple">{q.topic}</span>
              {q.trap && <span className="badge red">Anti-Jebakan</span>}
              <span className="spacer" />
              <button className="btn ghost sm" onClick={() => setShowDiagram((v) => !v)}>
                {showDiagram ? "Tutup Diagram" : "Diagram"}
              </button>
            </div>
            {showDiagram && <Diagram q={q} />}
            <p className="prompt">{q.prompt}</p>
            <div className="helpers">
              <button className="hint" onClick={() => !hintUsed && setHintUsed(true)}>
                {hintUsed ? `Hint: ${q.hint}` : HINT_OFF}
              </button>
              <PotionButton count={run!.potions} used={removed.length > 0} onUse={drinkPotion} />
              {run!.practice && <KamusButton on={showKamus} toggle={() => setShowKamus((v) => !v)} />}
              {run!.practice && <button className="btn ghost sm" onClick={reveal}>Lihat Jawaban</button>}
            </div>
            {showKamus && <Glossary text={questionText(q)} />}
            <SpeedBar key={run!.idx} off={hintUsed} />
          </div>
          <div className="lanes panel">
            <div className="lane-grid">
              {q.options!.map((opt, i) => (
                <button key={i} className={`lane ${lane === i ? "selected" : ""} ${removed.includes(i) ? "gone" : ""}`}
                  disabled={removed.includes(i)} onClick={() => chooseLane(i)}>
                  <b>[{letter(i)}]</b> {opt}
                </button>
              ))}
            </div>
            <p className="controls">A / D atau Panah: pilih gerbang · W / Space atau klik lagi gerbang yang sama: serbu</p>
          </div>
        </>
      )}

      {/* Sealed barrier popup for multi / order / short, and the wrong-answer feedback */}
      {screen === "play" && q && (phase === "popup" || phase === "feedback") && (
        <div className="overlay dim">
          <div className="popup panel">
            <div className="popup-head">
              <h2>{phase !== "feedback" ? "SEGEL KUNO" : run!.practice ? (feedback?.correct ? "BENAR! · PEMBAHASAN" : "JAWABAN & PENJELASAN") : "KAMU TERLUKA · -1 NYAWA"}</h2>
              <button className="btn ghost sm" onClick={() => setShowDiagram((v) => !v)}>
                {showDiagram ? "Tutup Diagram" : "Lihat Diagram"}
              </button>
            </div>
            <div className="badges">
              <span className="badge cyan">{typeLabel(q.type)}</span>
              <span className="badge purple">{q.topic.toUpperCase()}</span>
              {q.trap && <span className="badge red">Anti-Jebakan</span>}
            </div>
            {showDiagram && <Diagram q={q} />}
            <p className="prompt">{q.prompt}</p>

            {phase === "popup" && (
              <>
                <div className="helpers">
                  <button className="hint" onClick={() => !hintUsed && setHintUsed(true)}>
                    {hintUsed ? `Hint: ${q.hint}` : HINT_OFF}
                  </button>
                  {q.type === "multi" && <PotionButton count={run!.potions} used={removed.length > 0} onUse={drinkPotion} />}
                  {run!.practice && <KamusButton on={showKamus} toggle={() => setShowKamus((v) => !v)} />}
                  {run!.practice && <button className="btn ghost sm" onClick={reveal}>Lihat Jawaban</button>}
                </div>
                {showKamus && <Glossary text={questionText(q)} />}
                <SpeedBar key={`${run!.idx}-popup`} off={hintUsed} />
                {q.type === "multi" && (
                  <div className="answers">
                    <p className="instr">Pilih SEMUA jawaban yang benar:</p>
                    {q.options!.map((opt, i) => (
                      <button key={i} className={`opt ${multiSel.includes(i) ? "selected" : ""} ${removed.includes(i) ? "gone" : ""}`}
                        disabled={removed.includes(i)} onClick={() => toggleMulti(i)}>
                        <span className="check">{multiSel.includes(i) ? "✓" : ""}</span> {opt}
                      </button>
                    ))}
                  </div>
                )}
                {q.type === "order" && (
                  <div className="answers">
                    <p className="instr">Gunakan ▲ / ▼ atau klik 2 item untuk menukar urutan:</p>
                    {order.map((it, i) => (
                      <div className="order-row" key={it}>
                        <button className={`opt ${swapFirst === i ? "selected" : ""}`} onClick={() => clickOrderItem(i)}>
                          <b>#{i + 1}</b> {it}
                        </button>
                        <button className="btn ghost sm" disabled={i === 0} onClick={() => swapOrder(i, i - 1)} aria-label="Naikkan">▲</button>
                        <button className="btn ghost sm" disabled={i === order.length - 1} onClick={() => swapOrder(i, i + 1)} aria-label="Turunkan">▼</button>
                      </div>
                    ))}
                  </div>
                )}
                {q.type === "short" && (
                  <form className="short" onSubmit={(e) => { e.preventDefault(); submitPopup(); }}>
                    <input autoFocus value={shortText} onChange={(e) => setShortText(e.target.value)}
                      placeholder="Ketik jawabanmu lalu tekan Enter..." aria-label="Jawaban" />
                    {q.unit && <span className="badge gold">{q.unit}</span>}
                  </form>
                )}
                <div className="row-end">
                  <button className="btn primary" onClick={submitPopup}>Patahkan Segel</button>
                </div>
              </>
            )}

            {phase === "feedback" && feedback && (
              <div className={`feedback ${feedback.correct ? "ok" : ""}`}>
                <h3>Jawaban yang Benar &amp; Penjelasan</h3>
                <p className="your"><b>Jawabanmu:</b> {feedback.userAnswer}</p>
                <p className="right"><b>Jawaban benar:</b> {q.type === "short" || q.type === "mcq" ? " " : "\n"}{formatCorrectAnswer(q)}</p>
                <Glossary text={questionText(q, true)} />
                <Explanation text={q.explanation} calc={calcOf(q)} />
                <div className="row-end">
                  <button className="btn primary" onClick={nextQuestion}>
                    {run!.hearts <= 0 ? "Lihat Rangkuman" : isOver(run!) ? "Lihat Hasil" : "Lanjut Berburu (Space)"}
                  </button>
                </div>
              </div>
            )}
          </div>
        </div>
      )}

      {/* Study slides before the hunt */}
      {screen === "lesson" && lessons[lessonIdx] && run && (
        <div className="overlay dim">
          <div className="lesson panel">
            <div className="popup-head">
              <h2>PELAJARAN · {STAGES.find((s) => s.id === run.stageId)?.chapter_label}</h2>
              <button className="btn ghost sm" onClick={startHunt}>Lewati, langsung berburu »</button>
            </div>
            <div className="lesson-dots" aria-label={`Materi ${lessonIdx + 1} dari ${lessons.length}`}>
              {lessons.map((_, i) => (
                <button key={i} className={i === lessonIdx ? "on" : i < lessonIdx ? "done" : ""}
                  onClick={() => setLessonIdx(i)} aria-label={`Materi ${i + 1}`} />
              ))}
            </div>
            <p className="lesson-count">MATERI {lessonIdx + 1} / {lessons.length}</p>
            <h3 className="lesson-topic">{lessons[lessonIdx].topic}</h3>
            <Diagram q={lessons[lessonIdx].q} />
            <Glossary title="KAMUS ISTILAH MATERI INI"
              text={[lessons[lessonIdx].topic, ...lessons[lessonIdx].sections.flatMap((s) => s.lines)].join("\n")} />
            <div className="explanation">
              {lessons[lessonIdx].sections.map((s, i) => (
                <section key={i}>
                  <h4>{s.title}</h4>
                  {s.lines.map((l, j) => <p key={j}>{l}</p>)}
                </section>
              ))}
            </div>
            <div className="lesson-nav">
              <button className="btn ghost" disabled={lessonIdx === 0} onClick={() => lessonStep(-1)}>‹ Sebelumnya</button>
              <span>← / → untuk pindah materi</span>
              <button className="btn primary" onClick={() => lessonStep(1)}>
                {lessonIdx === lessons.length - 1 ? "Sudah paham, mulai berburu!" : "Berikutnya ›"}
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Region title card */}
      {screen === "card" && cardStage && (
        <div className="regioncard">
          <p>{STAGES.find((s) => s.id === cardStage)?.chapter_label} · BURUAN: {story.speakers[cardStage].name}</p>
          <h1>{story.theme[cardStage].region}</h1>
        </div>
      )}

      {/* Story dialog */}
      {dialog && (
        <div className="dialog" onClick={advanceDialog}>
          <div className="dialog-box panel">
            {(() => {
              const [who, txt] = dialog.lines[dialog.i];
              const base = story.speakers[who];
              const sp = who === "bit" ? { ...base, name: playerName.toUpperCase() } : base;
              return (
                <>
                  <div className="portrait" style={{ borderColor: sp.color, color: sp.color }}>{sp.name[0]}</div>
                  <div className="dialog-body">
                    <div className="speaker" style={{ color: sp.color }}>{sp.name}</div>
                    <p>{txt.slice(0, dialog.shown)}</p>
                    <div className="dialog-foot">
                      <span>Klik / Space untuk lanjut</span>
                      <button className="btn ghost sm" onClick={(e) => { e.stopPropagation(); skipDialog(); }}>Lewati »</button>
                    </div>
                  </div>
                </>
              );
            })()}
          </div>
        </div>
      )}

      {/* Name entry: first visit, or "Ganti nama" from the menu */}
      {screen === "name" && save && (
        <div className="overlay dim">
          <form className="namecard panel" onSubmit={(e) => { e.preventDefault(); submitName(); }}>
            <p className="tag">PEMBURU JALUR LEY</p>
            <h1 className="title sm">Siapa namamu, Pemburu?</h1>
            <p className="lore">Nama ini dipakai di cerita, dialog, dan HUD selama perburuan.</p>
            <input autoFocus value={nameDraft} maxLength={MAX_NAME} placeholder="Ketik namamu..."
              aria-label="Nama pemain" onChange={(e) => setNameDraft(e.target.value)} />
            <div className="menu-actions">
              {save.playerName && <button type="button" className="btn ghost" onClick={() => setScreen("menu")}>Batal</button>}
              <button type="submit" className="btn primary" disabled={!nameDraft.trim()}>
                {save.playerName ? "Simpan Nama" : "Mulai Petualangan"}
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Main menu */}
      {screen === "menu" && save && (
        <div className="overlay">
          <div className="menu panel">
            <h1 className="title">PACKET QUEST</h1>
            <p className="tag">PEMBURU JALUR LEY</p>
            <p className="lore">
              Jalur Ley yang menghubungkan seluruh desa dirusak SANG LAG, dan monster lahir dari jalur yang rusak.
              Kamu {playerName}, Pemburu Sinyal. Kuasai hukum jaringan, pilih gerbang yang benar, dan buru monsternya.
            </p>
            <p className="hunter">
              Pemburu: <b>{playerName}</b>
              <button className="linkbtn" onClick={() => { setNameDraft(playerName); setScreen("name"); }}>Ganti nama</button>
            </p>
            <p className="stats">TOTAL XP: {save.totalXp} · MONSTER DIBURU: {Object.keys(save.cleared).length} / {STAGES.length}</p>
            <button className={`btn ${practiceOn ? "primary" : "ghost"} practice-toggle`} aria-pressed={practiceOn}
              onClick={() => { playSfx("blip"); setPracticeOn((v) => !v); }}>
              Mode Belajar: {practiceOn ? "NYALA · tanpa nyawa, bisa lihat jawaban" : "Mati"}
            </button>
            <div className="stages">
              {STAGES.map((st) => {
                const rank = save.cleared[st.id];
                return (
                  <button key={st.id} className="stage" style={{ borderLeftColor: story.speakers[st.id].color }}
                    onClick={() => startRun(st.id, false, practiceOn)}>
                    <span className="st-top">{st.chapter_label} · {story.theme[st.id].region} · {rank ? `RANK ${rank}` : `${stageQuestionCount(st.id)} soal`}</span>
                    <span className="st-boss">{story.speakers[st.id].name}</span>
                    <span className="st-sub">{st.subtitle}</span>
                    {save.best[st.id] ? <span className="st-best">Rekor skor: {save.best[st.id]}</span> : null}
                  </button>
                );
              })}
            </div>
            <div className="menu-actions">
              <button className="btn primary" disabled={save.mistakes.length === 0} onClick={() => startRun("final", true, practiceOn)}>
                Drill Soal Salah ({save.mistakes.length})
              </button>
              <button className="btn ghost" onClick={() => setGrimoire(cheatsheet[0].id)}>Baca Grimoire Cheatsheet</button>
              <button className="btn ghost" onClick={() => {
                setDialog({ lines: say(story.prologue), i: 0, shown: 0, done: () => setScreen("menu") });
                setScreen("dialog");
              }}>Prolog Cerita</button>
            </div>
          </div>
        </div>
      )}

      {/* Defeat recap: review every mistake before the score screen */}
      {screen === "recap" && run && (
        <div className="overlay dim">
          <div className="recap panel">
            <h1 className="lose">NYAWA HABIS · RANGKUMAN DULU</h1>
            <p className="sub">
              Monster belum tumbang, tapi tiap luka adalah pelajaran. Baca lagi {run.wrong.length} soal yang salah
              sebelum berburu ulang.
            </p>
            <div className="recap-stats">
              <span><b>{run.correct}</b> benar</span>
              <span><b>{run.wrong.length}</b> salah</span>
              <span><b>{run.qs.length - run.idx - 1}</b> belum dijawab</span>
              <span><b>{run.score}</b> skor</span>
            </div>
            <p className="review-title">Topik yang perlu diulang:</p>
            <div className="badges">
              {[...new Set(run.wrong.map((w) => w.topic))].map((t) => <span key={t} className="badge purple">{t}</span>)}
            </div>
            <div className="recap-list">
              {run.wrong.map((w, i) => (
                <article key={w.id} className="recap-item">
                  <p className="recap-q"><b>{i + 1}.</b> {w.prompt}</p>
                  <p className="your"><b>Jawabanmu:</b> {run.answers[w.id]}</p>
                  <p className="right"><b>Jawaban benar:</b> {w.type === "short" || w.type === "mcq" ? " " : "\n"}{formatCorrectAnswer(w)}</p>
                  <button className="btn ghost sm" onClick={() => setRecapOpen(recapOpen === w.id ? null : w.id)}>
                    {recapOpen === w.id ? "Tutup penjelasan" : "Lihat penjelasan & diagram"}
                  </button>
                  {recapOpen === w.id && (
                    <>
                      <Diagram q={w} />
                      <Glossary text={questionText(w, true)} />
                      <Explanation text={w.explanation} calc={calcOf(w)} />
                    </>
                  )}
                </article>
              ))}
            </div>
            <div className="menu-actions">
              <button className="btn primary" onClick={() => setScreen("result")}>Lihat Hasil</button>
              <button className="btn ghost" onClick={() => startRun(run.stageId, run.mistakeMode)}>Langsung Buru Lagi</button>
            </div>
          </div>
        </div>
      )}

      {/* Result */}
      {screen === "result" && run && (
        <div className="overlay dim">
          <div className="result panel">
            {(() => {
              const answered = run.idx + 1;
              const acc = (run.correct / Math.max(1, answered)) * 100;
              const win = run.hearts > 0;
              const bossStage = run.mistakeMode ? "final" : run.stageId;
              const rank = acc >= 90 ? "S" : acc >= 75 ? "A" : "B";
              return (
                <>
                  <h1 className={win ? "win" : "lose"}>{run.practice ? "LATIHAN SELESAI" : win ? `PERBURUAN SUKSES · RANK ${rank}` : "PERBURUAN GAGAL"}</h1>
                  <p className="sub">{withName(win ? story.victory[bossStage] : story.defeat[bossStage], playerName)}</p>
                  {run.newBest && <p className="newbest">★ REKOR BARU! ★</p>}
                  <p className="stats">Skor: {run.score} · Max Streak: x{run.maxStreak} · Jawaban Kilat: {run.fastest}<br />Benar: {run.correct} / {answered} ({acc.toFixed(0)}%)</p>
                  <div className="review">
                    {run.wrong.length === 0 ? <p>Tanpa satu pun jawaban salah. Sempurna!</p> : (
                      <>
                        <p className="review-title">Materi yang perlu diulang:</p>
                        {run.wrong.map((w) => (
                          <div key={w.id} className="review-item">
                            <p>• {w.prompt}</p>
                            <p className="right">{formatCorrectAnswer(w)}</p>
                          </div>
                        ))}
                      </>
                    )}
                  </div>
                  <div className="menu-actions">
                    <button className="btn primary" onClick={() => startRun(run.stageId, run.mistakeMode, run.practice)}>{run.practice ? "Latihan Lagi" : "Buru Lagi"}</button>
                    <button className="btn ghost" onClick={quitToMenu}>Pilih Chapter</button>
                  </div>
                </>
              );
            })()}
          </div>
        </div>
      )}

      {/* Pause menu */}
      {paused && (
        <div className="overlay dim">
          <div className="pause panel">
            <h1 className="title sm">JEDA</h1>
            <button className="btn primary" onClick={() => setPaused(false)}>Lanjutkan</button>
            <button className="btn ghost" onClick={() => setGrimoire(cheatsheet[0].id)}>Grimoire (Cheatsheet)</button>
            <button className="btn ghost" onClick={toggleMute}>Suara: {save?.muted ? "Mati" : "Nyala"}</button>
            <button className="btn danger" onClick={quitToMenu}>Keluar ke Menu Utama</button>
          </div>
        </div>
      )}

      {/* Grimoire cheatsheet */}
      {grimoire && (
        <div className="overlay dim">
          <div className="grimoire panel">
            <div className="popup-head">
              <h2>GRIMOIRE</h2>
              <button className="btn ghost sm" onClick={() => setGrimoire(null)}>Tutup (Esc)</button>
            </div>
            <div className="tabs">
              {cheatsheet.map((c) => (
                <button key={c.id} className={`tab ${grimoire === c.id ? "on" : ""}`} onClick={() => setGrimoire(c.id)}>{c.label}</button>
              ))}
              <button className={`tab ${grimoire === "kamus" ? "on" : ""}`} onClick={() => setGrimoire("kamus")}>Kamus Istilah</button>
            </div>
            <div className="grimoire-body">
              {grimoire === "kamus"
                ? <Glossary terms={GLOSSARY} title={`SEMUA ISTILAH (${GLOSSARY.length})`} />
                : <BBCode src={cheatsheet.find((c) => c.id === grimoire)!.bbcode} />}
            </div>
          </div>
        </div>
      )}
    </div>
  );
}

// Text whose terms the dictionary explains; the explanation is left out while the question is still open.
const questionText = (q: Question, withExplanation = false) =>
  [q.topic, q.prompt, ...(q.options ?? []), ...(q.items ?? []), withExplanation ? q.explanation : ""].join("\n");

function KamusButton({ on, toggle }: { on: boolean; toggle: () => void }) {
  return <button className="btn ghost sm" aria-expanded={on} onClick={toggle}>{on ? "Tutup Kamus" : "Kamus Istilah"}</button>;
}

// Calculation questions (numeric answers, or worked LANGKAH steps) get the animated steps.
const calcOf = (q: Question) => (q.numeric || /^LANGKAH:/m.test(q.explanation) ? q.prompt : undefined);

function PotionButton({ count, used, onUse }: { count: number; used: boolean; onUse: () => void }) {
  return (
    <button className="btn potion sm" disabled={count <= 0 || used} onClick={onUse}>
      {used ? "Ramuan terpakai" : `Ramuan Penyingkap 50:50 (${count}) · Q`}
    </button>
  );
}

// Drains over the window in which a fast answer still earns bonus points.
function SpeedBar({ off }: { off: boolean }) {
  return (
    <div className={`speedbar ${off ? "off" : ""}`} aria-hidden>
      <i />
      <span>{off ? "Bonus kilat hangus (pakai hint)" : "BONUS KILAT"}</span>
    </div>
  );
}

import questionsJson from "./data/questions.json";
import stagesJson from "./data/stages.json";

export type QType = "mcq" | "multi" | "order" | "short";

export interface Question {
  id: string;
  chapter: string;
  type: QType;
  topic: string;
  trap?: boolean;
  level?: number;
  prompt: string;
  hint?: string;
  explanation: string;
  options?: string[];
  answer?: number;
  answers?: (string | number)[];
  items?: string[];
  unit?: string;
  numeric?: boolean;
  tolerance?: number;
}

export interface Stage {
  id: string;
  chapter_label: string;
  subtitle: string;
  desc: string;
}

export const ALL_QUESTIONS = questionsJson as Question[];
export const STAGES = stagesJson as Stage[];

export function questionsForStage(stageId: string): Question[] {
  if (stageId === "final") return ALL_QUESTIONS;
  return ALL_QUESTIONS.filter((q) => q.chapter === stageId);
}

export function stageQuestionCount(stageId: string): number {
  return stageId === "final" ? FINAL_COUNT : questionsForStage(stageId).length;
}

const FINAL_COUNT = 30;

export function shuffle<T>(arr: T[]): T[] {
  const out = arr.slice();
  for (let i = out.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [out[i], out[j]] = [out[j], out[i]];
  }
  return out;
}

// Final boss draws a balanced mix so every question type appears.
function pickBalanced(pool: Question[], target: number): Question[] {
  const quotas: Record<QType, number> = {
    short: Math.max(2, Math.round(target * 0.3)),
    mcq: Math.max(2, Math.round(target * 0.3)),
    multi: Math.max(2, Math.round(target * 0.22)),
    order: Math.max(2, Math.round(target * 0.18)),
  };
  const picked: Question[] = [];
  const used = new Set<string>();
  for (const t of ["short", "mcq", "multi", "order"] as QType[]) {
    for (const q of pool.filter((x) => x.type === t).slice(0, quotas[t])) {
      if (picked.length >= target) break;
      picked.push(q);
      used.add(q.id);
    }
  }
  for (const q of pool) {
    if (picked.length >= target) break;
    if (!used.has(q.id)) {
      picked.push(q);
      used.add(q.id);
    }
  }
  return picked;
}

const TYPE_ORDER: Record<QType, number> = { mcq: 0, multi: 1, order: 2, short: 3 };

// Single choice, multi choice, ordering, then short answer; easy to hard within each type.
export function sortForSession(qs: Question[]): Question[] {
  return qs.slice().sort((a, b) =>
    TYPE_ORDER[a.type] - TYPE_ORDER[b.type] ||
    (a.level ?? 2) - (b.level ?? 2) ||
    a.id.localeCompare(b.id));
}

// The bank stores most correct answers at the same index; shuffling per run removes that bias.
export function shuffleOptions(q: Question): Question {
  if ((q.type !== "mcq" && q.type !== "multi") || !q.options) return q;
  const order = shuffle(q.options.map((_, i) => i));
  const out: Question = { ...q, options: order.map((i) => q.options![i]) };
  if (q.type === "mcq") out.answer = order.indexOf(Number(q.answer));
  else out.answers = (q.answers ?? []).map((a) => order.indexOf(Number(a)));
  return out;
}

export function buildSession(stageId: string, mistakeIds: string[] | null): Question[] {
  let pool: Question[];
  if (mistakeIds) pool = ALL_QUESTIONS.filter((q) => mistakeIds.includes(q.id));
  else if (stageId === "final") pool = pickBalanced(shuffle(ALL_QUESTIONS), FINAL_COUNT);
  else pool = questionsForStage(stageId);
  return sortForSession(pool).map(shuffleOptions);
}

export function checkShortAnswer(q: Question, raw: string): boolean {
  const cleaned = raw.trim().toLowerCase();
  if (!cleaned) return false;
  const norm = cleaned.replace(/,/g, ".").replace(/ /g, "");
  const alnum = (s: string) => s.replace(/[-\s()]/g, "");
  const accepted = (q.answers ?? []).map(String);
  for (const a of accepted) {
    const aRaw = a.trim().toLowerCase();
    if (norm === aRaw.replace(/,/g, ".").replace(/ /g, "")) return true;
    if (!q.numeric && alnum(cleaned) === alnum(aRaw)) return true;
  }
  if (!q.numeric) return false;
  const numStr = (norm.match(/^[^0-9.-]*([0-9.-]+)/) ?? [])[1] ?? "";
  const candidates: number[] = [];
  if (numStr !== "" && !Number.isNaN(Number(numStr))) candidates.push(Number(numStr));
  // Indonesian thousands separator ("2.000" -> 2000) only when digits are grouped in threes,
  // so "0.001" stays 0.001 and a seconds-instead-of-ms answer is not accepted.
  if (/^-?[1-9]\d{0,2}(\.\d{3})+$/.test(numStr)) candidates.push(Number(numStr.replace(/\./g, "")));
  const tol = q.tolerance ?? 0.01;
  return candidates.some((v) =>
    accepted.some((a) => {
      const n = Number(a.replace(/,/g, "."));
      return !Number.isNaN(n) && Math.abs(v - n) <= tol;
    }));
}

export function typeLabel(t: QType): string {
  return { mcq: "PILIHAN GANDA", multi: "PILIH BANYAK", order: "URUTKAN", short: "ISIAN SINGKAT" }[t];
}

export const letter = (i: number) => String.fromCharCode(65 + i);

export function formatCorrectAnswer(q: Question): string {
  switch (q.type) {
    case "mcq":
      return `[${letter(Number(q.answer))}] ${q.options![Number(q.answer)]}`;
    case "multi":
      return (q.answers ?? []).map((i) => `[${letter(Number(i))}] ${q.options![Number(i)]}`).join("\n");
    case "order":
      return (q.items ?? []).map((it, i) => `${i + 1}. ${it}`).join("\n");
    case "short": {
      const unit = q.unit ?? "";
      const first = String((q.answers ?? [""])[0]);
      return unit && !unit.startsWith("(") ? `${first} ${unit}` : first;
    }
  }
}

export interface ExplanationSection {
  title: string;
  lines: string[];
}

// Splits "KONSEP: ..." style text into titled sections for display.
export function parseExplanation(raw: string): ExplanationSection[] {
  const sections: ExplanationSection[] = [];
  for (const line of raw.split("\n")) {
    const m = line.match(/^([A-Z][A-Z /&()'-]{2,40}):\s*(.*)$/);
    if (m) {
      sections.push({ title: m[1], lines: m[2] ? [m[2]] : [] });
    } else if (line.trim() !== "") {
      if (sections.length === 0) sections.push({ title: "", lines: [] });
      sections[sections.length - 1].lines.push(line);
    }
  }
  return sections;
}

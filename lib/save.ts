// Progress kept in localStorage: XP, best rank per stage, wrong-answer drill list.
export interface SaveData {
  totalXp: number;
  cleared: Record<string, string>;
  mistakes: string[];
  seenPrologue: boolean;
  muted: boolean;
  best: Record<string, number>;
  playerName: string;
}

const KEY = "packet-quest-save-v1";
const RANK_ORDER: Record<string, number> = { S: 4, A: 3, B: 2, C: 1 };

export function loadSave(): SaveData {
  const empty: SaveData = { totalXp: 0, cleared: {}, mistakes: [], seenPrologue: false, muted: false, best: {}, playerName: "" };
  if (typeof window === "undefined") return empty;
  try {
    return { ...empty, ...JSON.parse(localStorage.getItem(KEY) ?? "{}") };
  } catch {
    return empty;
  }
}

export function writeSave(s: SaveData): void {
  localStorage.setItem(KEY, JSON.stringify(s));
}

export function withMistake(s: SaveData, id: string): SaveData {
  return s.mistakes.includes(id) ? s : { ...s, mistakes: [...s.mistakes, id] };
}

export function withoutMistake(s: SaveData, id: string): SaveData {
  return { ...s, mistakes: s.mistakes.filter((m) => m !== id) };
}

export function withClear(s: SaveData, stageId: string, rank: string): SaveData {
  const prev = s.cleared[stageId];
  if (prev && (RANK_ORDER[prev] ?? 0) >= (RANK_ORDER[rank] ?? 0)) return s;
  return { ...s, cleared: { ...s.cleared, [stageId]: rank } };
}

export function withBest(s: SaveData, stageId: string, score: number): SaveData {
  if ((s.best[stageId] ?? 0) >= score) return s;
  return { ...s, best: { ...s.best, [stageId]: score } };
}

export const DEFAULT_NAME = "Arga";
export const MAX_NAME = 16;

// Story text is written for "Arga"; swap in the player's own name (and its uppercase form).
export function withName(text: string, name: string): string {
  const n = name.trim() || DEFAULT_NAME;
  return text.replace(/\bARGA\b/g, n.toUpperCase()).replace(/\bArga\b/g, n);
}

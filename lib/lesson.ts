import { parseExplanation, questionsForStage, type Question } from "./quiz";

export interface Lesson {
  topic: string;
  q: Question; // drives the diagram
  sections: { title: string; lines: string[] }[];
}

// Only general sections: LANGKAH and wrong-option notes would give away a quiz answer.
const KEEP = ["KONSEP", "TIPS INGAT", "KATA KUNCI", "PERTAHANAN"];

// One study slide per topic (easiest question of the topic), in syllabus order of the data.
export function buildLessons(stageId: string): Lesson[] {
  const byTopic = new Map<string, Question>();
  for (const q of questionsForStage(stageId)) {
    const cur = byTopic.get(q.topic);
    if (!cur || (q.level ?? 2) < (cur.level ?? 2)) byTopic.set(q.topic, q);
  }
  const seen = new Set<string>();
  const lessons: Lesson[] = [];
  for (const [topic, q] of byTopic) {
    const sections = parseExplanation(q.explanation).filter((s) => KEEP.includes(s.title));
    const key = sections.map((s) => s.lines.join()).join();
    if (!sections.length || seen.has(key)) continue;
    seen.add(key);
    lessons.push({ topic, q, sections });
  }
  return lessons;
}

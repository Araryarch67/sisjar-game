"use client";

import { useState, type ReactNode } from "react";
import { parseExplanation } from "@/lib/quiz";
import { termsIn, type Term } from "@/lib/glossary";

// Explanation text split into titled sections (KONSEP, LANGKAH, ...).
// `calc` is the question prompt of a calculation question: its numbered steps then play as an animation.
export function Explanation({ text, calc }: { text: string; calc?: string }) {
  return (
    <div className="explanation">
      {parseExplanation(text).map((s, i) => (
        <section key={i}>
          {s.title && <h4>{s.title}</h4>}
          {calc && s.lines.some((l) => STEP.test(l)) ? <CalcSteps lines={s.lines} prompt={calc} /> : s.lines.map((l, j) => (
            <p key={j} className={/^\s/.test(l) ? "mono" : undefined}>{l}</p>
          ))}
        </section>
      ))}
    </div>
  );
}

const NUM = /\d+(?:[.,]\d+)*(?:\^-?\d+)?/g;
const STEP = /^(\d+)\)\s*/;

// Number -> the words right after it ("2" -> {"mbps"}), so a bare "2 x RTT" is not mistaken for "2 Mbps".
function numbersWithUnits(text: string): Map<string, Set<string>> {
  const out = new Map<string, Set<string>>();
  for (const m of text.matchAll(NUM)) {
    const unit = (text.slice(m.index! + m[0].length).match(/^\s*([A-Za-z%]+)/)?.[1] ?? "").toLowerCase();
    if (!out.has(m[0])) out.set(m[0], new Set());
    out.get(m[0])!.add(unit);
  }
  return out;
}

// Steps appear one by one; each number is tagged with where it comes from:
// gold = given in the question, blue = result of an earlier step, green = this step's result.
export function CalcSteps({ lines, prompt }: { lines: string[]; prompt: string }) {
  const [play, setPlay] = useState(0);
  const given = numbersWithUnits(prompt);
  const results = new Map<string, number>();
  let stepNo = 0;
  const rows = lines.map((line, i) => {
    const m = line.match(STEP);
    if (m) stepNo = Number(m[1]);
    const body = m ? line.slice(m[0].length) : line;
    const eq = body.lastIndexOf("=");
    const toks = [...body.matchAll(NUM)];
    const resIdx = eq < 0 ? -1 : toks.findIndex((t) => t.index! > eq);
    const delay = i * 1.1;
    const parts: ReactNode[] = [];
    let at = 0;
    toks.forEach((t, k) => {
      const tok = t[0];
      parts.push(body.slice(at, t.index));
      at = t.index! + tok.length;
      const unit = (body.slice(at).match(/^\s*([A-Za-z%]+)/)?.[1] ?? "").toLowerCase();
      // Single digits count only with the same unit ("2 Mbps"), so "Link 2" or "2 x RTT" stay plain.
      const named = /[A-Za-z_]$/.test(body.slice(0, t.index));
      const fromQ = !named && given.has(tok) && (tok.length > 1 || (unit !== "" && unit !== "x" && given.get(tok)!.has(unit)));
      const style = { animationDelay: `${delay + (k === resIdx ? 0.7 : 0.25 + k * 0.1)}s` };
      if (k === resIdx && m) {
        parts.push(<span key={k} className="num res" style={style} title={`Hasil langkah ${stepNo}`}>{tok}</span>);
      } else if (fromQ) {
        parts.push(<span key={k} className="num given" style={style} title="Angka diambil dari soal">{tok}<sup>soal</sup></span>);
      } else if (results.has(tok)) {
        const from = results.get(tok)!;
        parts.push(<span key={k} className="num prev" style={style} title={`Hasil dari langkah ${from}`}>{tok}<sup>⟵{from}</sup></span>);
      } else parts.push(tok);
    });
    parts.push(body.slice(at));
    if (m && resIdx >= 0) results.set(toks[resIdx][0], stepNo);
    return (
      <p key={i} className="calc-step" style={{ animationDelay: `${delay}s` }}>
        {m && <b className="calc-no">{m[1]}</b>}
        <span>{parts}</span>
      </p>
    );
  });
  return (
    <div className="calc">
      <div className="calc-legend">
        <span className="num given">dari soal</span>
        <span className="num prev">hasil langkah sebelumnya</span>
        <span className="num res">hasil langkah ini</span>
        <button className="btn ghost sm" onClick={() => setPlay((p) => p + 1)}>↻ Putar ulang</button>
      </div>
      <div key={play}>{rows}</div>
    </div>
  );
}

// Plain-language meaning (and an everyday comparison) of every technical term in the text.
export function Glossary({ text, terms, title }: { text?: string; terms?: Term[]; title?: string }) {
  const list = terms ?? termsIn(text ?? "");
  if (list.length === 0) return null;
  return (
    <details className="glossary" open>
      <summary>{title ?? `KAMUS ISTILAH · ${list.length} istilah di soal ini`}</summary>
      <dl>
        {list.map((t) => (
          <div key={t.term}>
            <dt>{t.term}</dt>
            <dd>
              <p><b>Artinya:</b> {t.arti}</p>
              {t.guna && <p><b>Gunanya:</b> {t.guna}</p>}
              {t.rumus && <p className="rumus"><b>Rumus:</b> <code>{t.rumus}</code></p>}
              {t.simbol && (
                <ul className="simbol">
                  {t.simbol.map(([s, m]) => <li key={s}><code>{s}</code> = {m}</li>)}
                </ul>
              )}
              {t.ibarat && <p className="ibarat">Ibaratnya: {t.ibarat}</p>}
            </dd>
          </div>
        ))}
      </dl>
    </details>
  );
}

// Cheatsheet content uses a small BBCode subset: [b], [i], [color=#hex].
export function BBCode({ src }: { src: string }) {
  const esc = src.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
  const html = esc
    .replace(/\[b\]/g, "<b>").replace(/\[\/b\]/g, "</b>")
    .replace(/\[i\]/g, "<i>").replace(/\[\/i\]/g, "</i>")
    .replace(/\[color=(#[0-9a-fA-F]{6})\]/g, '<span style="color:$1">').replace(/\[\/color\]/g, "</span>");
  return <div className="bbcode" dangerouslySetInnerHTML={{ __html: html }} />;
}

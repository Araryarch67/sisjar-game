"use client";

import { useState, type ReactNode } from "react";
import { parseExplanation } from "@/lib/quiz";
import { termsIn, type Term } from "@/lib/glossary";

// Explanation text split into titled sections (KONSEP, LANGKAH, ...).
// `calc` is the question prompt of a calculation question: its numbered steps then play as an animation.
export function Explanation({ text, calc }: { text: string; calc?: string }) {
  const sections = parseExplanation(text);
  // Constants written in the formula sections ("1 - p", "2 x RTT", "cwnd / 2") are tagged as coming from the formula.
  const formula = sections.filter((s) => /KONSEP|RUMUS/.test(s.title)).flatMap((s) => s.lines).join("\n");
  return (
    <div className="explanation">
      {sections.map((s, i) => (
        <section key={i}>
          {s.title && <h4>{s.title}</h4>}
          {calc && s.lines.some((l) => STEP.test(l)) ? <CalcSteps lines={s.lines} prompt={calc} formula={formula} /> : s.lines.map((l, j) => (
            <p key={j} className={/^\s/.test(l) ? "mono" : undefined}>{l.replace(MARK, "")}</p>
          ))}
        </section>
      ))}
    </div>
  );
}

// "2 x 10^8" is one number, so it matches the question as a whole.
const NUM = /\d+(?:[.,]\d+)*(?: x 10\^-?\d+|\^-?\d+)?/g;
// Where a number comes from, when the text says it: "1{rumus}", "4{soal}", "1{mobil pertama}".
const MARK = /\{([^{}]+)\}/g;
const STEP = /^(\d+)\)\s*/;

const unitAfter = (s: string, at: number) => (s.slice(at).match(/^\s*([A-Za-z%]+)/)?.[1] ?? "").toLowerCase();

// Number -> the words right after it ("2" -> {"mbps"}), so a bare "2 x RTT" is not mistaken for "2 Mbps".
function numbersWithUnits(text: string): Map<string, Set<string>> {
  const out = new Map<string, Set<string>>();
  for (const m of text.matchAll(NUM)) {
    if (!out.has(m[0])) out.set(m[0], new Set());
    out.get(m[0])!.add(unitAfter(text, m.index! + m[0].length));
  }
  return out;
}

// Indonesian notation: "12.000" = 12000, "0,5" = 0.5.
function value(tok: string): number {
  if (tok.includes("^")) return NaN;
  if (tok.includes(",")) return Number(tok.replace(/\./g, "").replace(",", "."));
  return Number(/^\d{1,3}(\.\d{3})+$/.test(tok) ? tok.replace(/\./g, "") : tok);
}

// Unit-conversion constants and what they convert.
const CONVERSIONS: Record<string, string> = {
  "8": "1 byte = 8 bit",
  "1000": "1 detik = 1000 ms",
  "1.000": "1 km = 1.000 m, 1 detik = 1.000 ms, atau 1 Mbps = 1.000 kbps",
  "1.000.000": "1 Mbps = 1.000.000 bps",
  "100": "persen: 10% = 10 / 100 = 0,1",
  "10^3": "kilo (k) = 10^3 = 1.000",
  "10^6": "Mega (M) = 10^6 = 1.000.000",
  "10^9": "Giga (G) = 10^9 = 1.000.000.000",
};

interface Tag { cls: string; sup?: string; title: string }

// Steps appear one by one; every number is tagged with where it comes from:
// the question, an earlier step, this step's result, the formula, a unit conversion, or a sub-result of this step.
export function CalcSteps({ lines: raw, prompt, formula = "" }: { lines: string[]; prompt: string; formula?: string }) {
  const marks: string[][] = []; // per line: the mark after each number, "" if none
  const lines = raw.map((l) => {
    const own: string[] = [];
    const pre = l.match(STEP)?.[0] ?? ""; // the step number is not one of the numbers
    const clean = l.slice(pre.length).replace(new RegExp(`(${NUM.source})(?:\\{([^{}]+)\\})?`, "g"), (_, n: string, mk?: string) => (own.push(mk ?? ""), n));
    marks.push(own);
    return pre + clean;
  });
  const [play, setPlay] = useState(0);
  const given = numbersWithUnits(prompt);
  const givenValues = [...given.keys()].map(value).filter((v) => v > 0);
  const formulaNums = new Set(formula.match(NUM) ?? []);
  const results = new Map<string, number>();
  const seenGiven = new Set<string>();
  let stepNo = 0;
  const rows = lines.map((line, i) => {
    const m = line.match(STEP);
    if (m) stepNo = Number(m[1]);
    const body = m ? line.slice(m[0].length) : line;
    // "a menjadi b" reads like "a = b".
    const seps = [...body.matchAll(/=| menjadi /g)].map((x) => x.index!);
    const first = seps.length ? seps[0] : -1, last = seps.length ? seps[seps.length - 1] : -1;
    const toks = [...body.matchAll(NUM)];
    const resIdx = last < 0 ? -1 : toks.findIndex((t) => t.index! > last);
    const delay = i * 1.1;
    const tagOf = (tok: string, k: number, at: number): Tag | null => {
      const unit = unitAfter(body, at + tok.length);
      const mark = marks[i][k];
      if (mark) {
        const cls = mark.startsWith("soal") ? "given" : mark.startsWith("konversi") ? "conv" : "formula";
        return { cls, sup: mark.split(":")[0], title: mark };
      }
      if (/(?:[A-Za-z_]|link |ke-)$/i.test(body.slice(0, at))) return null; // part of a name: R1, Link 2, ke-7
      // Single digits count only with the same unit ("2 Mbps"), so "2 x RTT" is not read as "2 Mbps".
      const inQ = seenGiven.has(tok) || (given.has(tok) && (tok.length > 1 || (unit !== "" && unit !== "x" && given.get(tok)!.has(unit))));
      const fromQ: Tag = { cls: "given", sup: "soal", title: "Angka diambil dari soal" };
      if (k === resIdx && m) return k === 0 && inQ ? fromQ : { cls: "res", title: `Hasil langkah ${stepNo}` }; // "R_s = 40 Mbps" only restates the question
      if (results.has(tok)) return { cls: "prev", sup: `⟵${results.get(tok)}`, title: `Hasil dari langkah ${results.get(tok)}` };
      if (inQ) return fromQ;
      if (!m) return null; // prose between steps: only facts, no guessing
      const conv: Tag | null = CONVERSIONS[tok] ? { cls: "conv", sup: "konversi", title: `Konversi satuan: ${CONVERSIONS[tok]}` } : null;
      if (conv && /[x/]\s*$/.test(body.slice(0, at))) return conv; // "x 1000", "/ 8": a conversion factor
      // Same value in a bigger unit: "2 Mbps" written as 2.000.000 bps.
      const scaled = (g: number) => [1e3, 1e6, 1e9].some((f) => Math.abs(value(tok) - g * f) < 1e-6);
      if (givenValues.some(scaled))
        return { cls: "given", sup: "soal", title: "Angka dari soal, satuannya sudah diubah (dikali 1.000 atau 1.000.000)" };
      const fromStep = [...results].find(([r]) => scaled(value(r)));
      if (fromStep)
        return { cls: "prev", sup: `⟵${fromStep[1]}`, title: `Hasil langkah ${fromStep[1]}, satuannya sudah diubah` };
      if (conv) return conv;
      // A bare digit the question writes without a unit is a formula constant there: "(1 - alpha)".
      if (formulaNums.has(tok) || given.get(tok)?.has("")) return { cls: "formula", sup: "rumus", title: "Angka tetap dari rumus (lihat KONSEP)" };
      if (first >= 0 && at > first && at < last) return { cls: "mid", sup: "hitung", title: `Dihitung di langkah ${stepNo} dari angka di kirinya` };
      return null;
    };
    const parts: ReactNode[] = [];
    let at = 0, restated = false;
    toks.forEach((t, k) => {
      const tok = t[0];
      parts.push(body.slice(at, t.index));
      at = t.index! + tok.length;
      const tag = tagOf(tok, k, t.index!);
      if (tag?.sup === "soal") seenGiven.add(tok);
      if (k === resIdx && tag?.cls === "given") restated = true;
      const style = { animationDelay: `${delay + (k === resIdx ? 0.7 : 0.25 + k * 0.1)}s` };
      parts.push(tag
        ? <span key={k} className={`num ${tag.cls}`} style={style} title={tag.title}>{tok}{tag.sup && <sup>{tag.sup}</sup>}</span>
        : tok);
    });
    parts.push(body.slice(at));
    if (m && resIdx >= 0 && !restated) results.set(toks[resIdx][0], stepNo);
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
        <span className="num formula">dari rumus</span>
        <span className="num conv">konversi satuan</span>
        <span className="num prev">hasil langkah sebelumnya</span>
        <span className="num mid">dihitung di langkah ini</span>
        <span className="num res">hasil langkah ini</span>
        <button className="btn ghost sm" onClick={() => setPlay((p) => p + 1)}>↻ Putar ulang</button>
      </div>
      <p className="calc-tip">Arahkan kursor ke angka berwarna untuk melihat asalnya.</p>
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

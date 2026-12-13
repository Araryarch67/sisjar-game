import { parseExplanation } from "@/lib/quiz";

// Explanation text split into titled sections (KONSEP, LANGKAH, ...).
export function Explanation({ text }: { text: string }) {
  return (
    <div className="explanation">
      {parseExplanation(text).map((s, i) => (
        <section key={i}>
          {s.title && <h4>{s.title}</h4>}
          {s.lines.map((l, j) => (
            <p key={j} className={/^\s/.test(l) ? "mono" : undefined}>{l}</p>
          ))}
        </section>
      ))}
    </div>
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

import glossaryJson from "./data/glossary.json";

export interface Term {
  term: string;
  match: string[];
  arti: string;
  guna?: string;
  rumus?: string;
  simbol?: [string, string][]; // letter in the formula -> what it is and where to find it in a question
  ibarat?: string;
}

export const GLOSSARY = glossaryJson as Term[];

const esc = (s: string) => s.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");

// All-caps aliases (IP, TCP, GET) match case-sensitively so "ip" or "get" inside normal words do not.
// Word edges are only enforced where the alias itself starts/ends with a letter or digit.
const MATCHERS = GLOSSARY.map((t) => ({
  t,
  res: t.match.map((m) => new RegExp(
    (/^\w/.test(m) ? "(?<![A-Za-z0-9_])" : "") + esc(m) + (/\w$/.test(m) ? "(?![A-Za-z0-9_])" : ""),
    /[a-z]/.test(m) ? "i" : "",
  )),
}));

// Terms used in a piece of text, in the order they first appear.
export function termsIn(text: string): Term[] {
  return MATCHERS
    .map(({ t, res }) => ({ t, at: Math.min(...res.map((r) => text.search(r)).filter((i) => i >= 0)) }))
    .filter((x) => Number.isFinite(x.at))
    .sort((a, b) => a.at - b.at)
    .map((x) => x.t);
}

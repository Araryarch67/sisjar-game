"use client";

import { useEffect, useRef } from "react";
import { drawDiagram } from "@/lib/diagram";
import type { Question } from "@/lib/quiz";

export default function Diagram({ q }: { q: Question }) {
  const ref = useRef<HTMLCanvasElement>(null);
  useEffect(() => {
    let raf = 0;
    const loop = (now: number) => {
      if (ref.current) drawDiagram(ref.current, q, now / 1000);
      raf = requestAnimationFrame(loop);
    };
    raf = requestAnimationFrame(loop);
    return () => cancelAnimationFrame(raf);
  }, [q]);
  return <canvas ref={ref} className="diagram" aria-label={`Diagram ${q.topic}`} role="img" />;
}

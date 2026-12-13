import type { Metadata } from "next";
import { Cinzel, Noto_Sans } from "next/font/google";
import "./globals.css";

const title = Cinzel({ variable: "--font-title", subsets: ["latin"], weight: ["600", "700"] });
const body = Noto_Sans({ variable: "--font-body", subsets: ["latin"], weight: ["400", "600", "700"] });

export const metadata: Metadata = {
  title: "Packet Quest: Pemburu Jalur Ley",
  description: "Game edukasi Jaringan Komputer (Bab 1-3): buru monster dengan menjawab soal delay, HTTP, DNS, TCP, dan lainnya.",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="id" className={`${title.variable} ${body.variable}`}>
      <body>{children}</body>
    </html>
  );
}

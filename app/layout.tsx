import type { Metadata } from "next";
import localFont from "next/font/local";
import "./globals.css";

// JetBrainsMono Nerd Font (Nerd Fonts v3.5.1, OFL), subset to Latin + symbols + Nerd icons.
const nerd = localFont({
  variable: "--font-nerd",
  display: "swap",
  src: [
    { path: "./fonts/JetBrainsMonoNerdFont-Regular.woff2", weight: "400" },
    { path: "./fonts/JetBrainsMonoNerdFont-SemiBold.woff2", weight: "600" },
    { path: "./fonts/JetBrainsMonoNerdFont-Bold.woff2", weight: "700" },
  ],
});

export const metadata: Metadata = {
  title: "Packet Quest: Pemburu Jalur Ley",
  description: "Game edukasi Jaringan Komputer (Bab 1-3): buru monster dengan menjawab soal delay, HTTP, DNS, TCP, dan lainnya.",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="id" className={nerd.variable}>
      <body>{children}</body>
    </html>
  );
}

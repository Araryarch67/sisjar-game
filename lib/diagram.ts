import type { Question } from "./quiz";

// Canvas 2D network diagrams, one per question topic. Packets travel along every arrow.

const C = {
  bg: "#0d0a1f", grid: "#1c163b", box: "#231c47", border: "#7b6fc2",
  cyan: "#5ce1e6", gold: "#ffd24c", green: "#52e081", red: "#ff5c77",
  purple: "#c28bff", orange: "#f97316", white: "#f4f1ff", muted: "#9e95c7",
};

type Ctx = CanvasRenderingContext2D;
let t = 0;

// next/font gives the Nerd Font a generated family name, so read it from the page.
let family = "";
function fontFamily(): string {
  family ||= getComputedStyle(document.body).fontFamily || "monospace";
  return family;
}

function text(g: Ctx, x: number, y: number, s: string, col: string, size = 11, maxW = 0) {
  g.font = `600 ${size}px ${fontFamily()}`;
  if (maxW) {
    // Monospace runs wide: shrink a label until its longest line fits the box.
    const widest = Math.max(...s.split("\n").map((ln) => g.measureText(ln).width));
    if (widest > maxW) g.font = `600 ${Math.max(7, (size * maxW) / widest)}px ${fontFamily()}`;
  }
  g.fillStyle = col;
  g.textAlign = "center";
  g.textBaseline = "middle";
  const lines = s.split("\n");
  lines.forEach((ln, i) => g.fillText(ln, x, y + (i - (lines.length - 1) / 2) * 13));
}

function line(g: Ctx, x1: number, y1: number, x2: number, y2: number, col: string, w = 2) {
  g.strokeStyle = col;
  g.lineWidth = w;
  g.beginPath();
  g.moveTo(x1, y1);
  g.lineTo(x2, y2);
  g.stroke();
}

function rect(g: Ctx, x: number, y: number, w: number, h: number, fill: string | null, stroke?: string, lw = 2) {
  if (fill) {
    g.fillStyle = fill;
    g.fillRect(x, y, w, h);
  }
  if (stroke) {
    g.strokeStyle = stroke;
    g.lineWidth = lw;
    g.strokeRect(x, y, w, h);
  }
}

function deviceKind(label: string): string {
  const l = label.toUpperCase();
  if (l.includes("ROUTER") || l === "RTR") return "router";
  if (l.includes("CACHE")) return "cache";
  if (l.includes("SERVER") || l.includes("SRV") || l.includes("DNS")) return "server";
  if (["HOST", "CLIENT", "CLI", "BROWSER", "SENDER", "RECEIVER"].some((k) => l.includes(k))) return "pc";
  return "";
}

function device(g: Ctx, cx: number, cy: number, kind: string, col: string) {
  g.strokeStyle = col;
  g.lineWidth = 2;
  if (kind === "router") {
    g.fillStyle = "#2c2254";
    g.beginPath();
    g.arc(cx, cy, 11, 0, Math.PI * 2);
    g.fill();
    g.stroke();
    for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
      line(g, cx + dx * 2, cy + dy * 2, cx + dx * 7, cy + dy * 7, col);
      g.fillStyle = col;
      g.beginPath();
      g.moveTo(cx + dx * 9, cy + dy * 9);
      g.lineTo(cx + dx * 5.5 - dy * 3, cy + dy * 5.5 + dx * 3);
      g.lineTo(cx + dx * 5.5 + dy * 3, cy + dy * 5.5 - dx * 3);
      g.fill();
    }
  } else if (kind === "pc") {
    rect(g, cx - 11, cy - 10, 22, 14, "#10182e", col);
    line(g, cx, cy + 4, cx, cy + 8, col);
    line(g, cx - 6, cy + 9, cx + 6, cy + 9, col);
  } else if (kind === "server") {
    for (let i = 0; i < 3; i++) {
      rect(g, cx - 10, cy - 11 + i * 7.5, 20, 6, "#10182e", col, 1.5);
      g.fillStyle = C.green;
      g.fillRect(cx + 4, cy - 9 + i * 7.5, 2, 2);
    }
  } else if (kind === "cache") {
    rect(g, cx - 10, cy - 7, 20, 14, "#10182e");
    line(g, cx - 10, cy - 7, cx - 10, cy + 7, col);
    line(g, cx + 10, cy - 7, cx + 10, cy + 7, col);
    g.beginPath();
    g.ellipse(cx, cy - 7, 10, 3.5, 0, 0, Math.PI * 2);
    g.stroke();
    g.beginPath();
    g.ellipse(cx, cy + 7, 10, 3.5, 0, 0, Math.PI);
    g.stroke();
  }
}

function boxLabel(g: Ctx, x: number, y: number, w: number, h: number, label: string,
  border = C.cyan, fill = C.box, textCol = C.white) {
  rect(g, x, y, w, h, fill, border);
  text(g, x + w / 2, y + h / 2, label, textCol, 11, w - 8);
  const kind = deviceKind(label);
  if (kind && y >= 30) device(g, x + w / 2, y - 14, kind, border);
}

function arrow(g: Ctx, x1: number, y1: number, x2: number, y2: number, col = C.gold, w = 2) {
  line(g, x1, y1, x2, y2, col, w);
  const len = Math.hypot(x2 - x1, y2 - y1);
  const dx = (x2 - x1) / len;
  const dy = (y2 - y1) / len;
  g.fillStyle = col;
  g.beginPath();
  g.moveTo(x2, y2);
  g.lineTo(x2 - dx * 8 - dy * 4.5, y2 - dy * 8 + dx * 4.5);
  g.lineTo(x2 - dx * 8 + dy * 4.5, y2 - dy * 8 - dx * 4.5);
  g.fill();
  if (len > 30) {
    const p = ((t * 70) / len + x1 * 0.01) % 1;
    const px = x1 + (x2 - x1) * p;
    const py = y1 + (y2 - y1) * p;
    rect(g, px - 4, py - 4, 8, 8, C.white, col, 1.5);
  }
}

type Draw = (g: Ctx, w: number, h: number, topic: string) => void;

const sharedCore: Draw = (g, w, h) => {
  const cx = w / 2, cy = h * 0.52;
  text(g, cx, 14, "TOPOLOGI SHARED CORE (N PASANG CLIENT-SERVER)", C.gold);
  const ys = [36, cy, h - 22];
  const r1 = cx - 105, r2 = cx + 105;
  ys.forEach((sy, i) => {
    boxLabel(g, 24, sy - 11, 78, 22, i < 2 ? `SRV ${i + 1}` : "SRV N", C.cyan);
    line(g, 102, sy, r1 - 18, cy, C.cyan);
    boxLabel(g, w - 102, sy - 11, 78, 22, i < 2 ? `CLI ${i + 1}` : "CLI N", C.green);
    line(g, r2 + 18, cy, w - 102, sy, C.green);
  });
  text(g, 150, 30, "Rs (khusus 1 srv)", C.cyan, 10);
  text(g, w - 150, 30, "Rc (khusus 1 cli)", C.green, 10);
  boxLabel(g, r1 - 20, cy - 16, 40, 32, "RTR", C.gold, "#2c2254", C.gold);
  boxLabel(g, r2 - 20, cy - 16, 40, 32, "RTR", C.gold, "#2c2254", C.gold);
  rect(g, r1 + 20, cy - 8, r2 - r1 - 40, 16, "#5c1f2c", C.red);
  text(g, cx, cy, "CORE LINK R (DIBAGI N!)", C.gold, 10);
  text(g, cx, h - 14, "Jatah tiap pasang = min(Rs, Rc, R / N)", C.white, 10);
};

const linkTopology: Draw = (g, w, h, topic) => {
  const cx = w / 2, cy = h * 0.55;
  let title = "JALUR TRANSMISI & PROPAGASI PAKET";
  if (topic.includes("throughput") || topic.includes("upgrade")) title = "THROUGHPUT SERI (DIBATASI BOTTLENECK LINK)";
  else if (topic.includes("store-and-forward")) title = "STORE-AND-FORWARD (TERIMA PENUH LALU KIRIM)";
  else if (topic.includes("pipelined")) title = "PIPELINED FILE TRANSFER (FILE F DIPECAH PAKET)";
  text(g, cx, 16, title, C.gold);
  const x1 = 48, x2 = cx - 40, x4 = w - 128;
  boxLabel(g, x1, cy - 18, 80, 36, "HOST A", C.cyan);
  boxLabel(g, x2 - 26, cy - 18, 64, 36, "ROUTER", C.gold);
  boxLabel(g, x4, cy - 18, 80, 36, "HOST B", C.green);
  arrow(g, x1 + 80, cy, x2 - 26, cy, C.cyan, 3);
  arrow(g, x2 + 38, cy, x4, cy, C.orange, 3);
  text(g, (x1 + 80 + x2 - 26) / 2, cy + 16, "Link 1 (R1, d1)", C.cyan, 10);
  text(g, (x2 + 38 + x4) / 2, cy + 16, "Link 2 (R2, d2)", C.orange, 10);
  text(g, cx, h - 14, "d_trans = L/R (bits/bps)  |  d_prop = d/s (m / m/s)", C.muted, 10);
};

const caravan: Draw = (g, w, h) => {
  const cx = w / 2, cy = h * 0.56;
  text(g, cx, 16, "ANALOGI KARAVAN MOBIL & GERBANG TOL", C.gold);
  line(g, 24, cy + 18, w - 24, cy + 18, C.muted);
  boxLabel(g, cx - 24, cy - 26, 48, 44, "TOL", C.red, "#471925", C.gold);
  boxLabel(g, cx + 46, cy - 6, 46, 20, "CAR 1", C.green, "#173d2c");
  text(g, cx + 69, cy - 18, "SUDAH KELUAR!", C.green, 9);
  for (let i = 0; i < 3; i++) boxLabel(g, cx - 86 - i * 56, cy - 6, 46, 20, `CAR ${i + 2}`, C.cyan);
  text(g, cx - 120, cy - 18, "SISA = N - 1 MOBIL", C.gold, 10);
  text(g, cx, h - 14, "Cek kapan stopwatch mulai! Jangan terjebak hitung N penuh!", C.muted, 10);
};

const queuing: Draw = (g, w, h) => {
  const cx = w / 2;
  text(g, cx, 15, "GRAFIK QUEUING DELAY vs TRAFFIC INTENSITY (I = La/R)", C.gold);
  const ox = cx - 150, oy = h - 26, top = 32;
  arrow(g, ox, oy, cx + 150, oy, C.white);
  arrow(g, ox, oy, ox, top, C.white);
  text(g, cx + 168, oy, "I", C.white);
  text(g, ox - 42, top + 12, "Delay", C.white, 10);
  const ax = ox + 200;
  g.setLineDash([6, 5]);
  line(g, ax, top, ax, oy, C.red);
  g.setLineDash([]);
  text(g, ax, oy + 12, "I = 1 (Asimtot)", C.red, 10);
  text(g, ox + 85, oy + 12, "I < 1 (Stabil)", C.green, 10);
  text(g, ax + 58, (top + oy) / 2, "I > 1\nOVERFLOW!", C.red, 10);
  g.strokeStyle = C.cyan;
  g.lineWidth = 3;
  g.beginPath();
  for (let i = 0; i < 28; i++) {
    const s = i / 28;
    const px = ox + s * 194;
    const py = Math.max(top + 2, oy - (1 / Math.max(0.08, 1 - s) - 1) * 6.5);
    if (i === 0) g.moveTo(px, py);
    else g.lineTo(px, py);
  }
  g.stroke();
};

const switching: Draw = (g, w) => {
  const cx = w / 2;
  text(g, cx, 15, "CIRCUIT SWITCHING (RESERVASI) vs PACKET SWITCHING (ON-DEMAND)", C.gold);
  const lx = 36, bw = cx - 56, rx = cx + 20;
  rect(g, lx, 36, bw, 110, C.box, C.orange);
  text(g, lx + bw / 2, 50, "CIRCUIT (FDM/TDM)", C.orange, 10);
  for (let i = 0; i < 3; i++) {
    const ry = 64 + i * 26;
    rect(g, lx + 10, ry, bw - 20, 20, i < 2 ? C.orange : "#2f2952");
    text(g, lx + bw / 2, ry + 10, i < 2 ? `User ${i + 1} (Tetap)` : "Sisa (Terbuang)", i < 2 ? C.bg : C.muted, 10);
  }
  rect(g, rx, 36, bw, 110, C.box, C.cyan);
  text(g, rx + bw / 2, 50, "PACKET (STAT. MUX)", C.cyan, 10);
  const cols = [C.cyan, C.green, C.gold, C.cyan, C.purple, C.green];
  const cw = (bw - 24) / 6;
  cols.forEach((c, i) => {
    const bob = Math.sin(t * 3 + i) * 6;
    rect(g, rx + 12 + i * cw, 78 + bob, cw - 4, 30, c);
  });
  text(g, rx + bw / 2, 132, "Berbagi link on-demand", C.white, 10);
};

const protocolStack: Draw = (g, w, h) => {
  const cx = w / 2;
  text(g, cx, 14, "INTERNET PROTOCOL STACK: HOST (5 LAYER) vs ROUTER (3 LAYER)", C.gold);
  const layers = ["5. Application", "4. Transport", "3. Network", "2. Link", "1. Physical"];
  const cols = [C.purple, C.cyan, C.gold, C.green, C.orange];
  layers.forEach((l, i) => {
    const y = 30 + i * 28;
    boxLabel(g, cx - 210, y, 165, 24, l, cols[i], C.box, cols[i]);
    if (i >= 2) boxLabel(g, cx + 45, y, 165, 24, l, cols[i], C.box, cols[i]);
  });
  text(g, cx - 127, h - 12, "END SYSTEM (HOST)", C.cyan, 10);
  text(g, cx + 127, h - 12, "ROUTER (3 TERBAWAH)", C.gold, 10);
};

const security: Draw = (g, w, h) => {
  const cx = w / 2, cy = h * 0.56;
  text(g, cx, 16, "NETWORK SECURITY: SNIFFING / SPOOFING / MITM / DDOS", C.red);
  boxLabel(g, 44, cy - 18, 86, 36, "CLIENT", C.cyan);
  boxLabel(g, cx - 56, cy - 22, 112, 44, "ATTACKER\n[?]", C.red, "#471925", C.gold);
  boxLabel(g, w - 130, cy - 18, 86, 36, "SERVER", C.green);
  arrow(g, 130, cy, cx - 56, cy, C.cyan);
  arrow(g, cx + 56, cy, w - 130, cy, C.red);
  text(g, cx, h - 14, "Pasif = Sniffing  |  Aktif = Spoofing, MITM, DDoS Botnet", C.muted, 10);
};

const httpTimeline: Draw = (g, w, h, topic) => {
  const cx = w / 2;
  let title = "HTTP FETCH TIME = 2 x RTT + d_trans";
  if (topic.includes("conditional")) title = "HTTP CONDITIONAL GET (If-Modified-Since)";
  else if (topic.includes("accept-language")) title = "NEGOSIASI HEADER: Accept-Language & q-value (default 1.0)";
  text(g, cx, 15, title, C.gold);
  const lx = cx - 145, rx = cx + 145;
  line(g, lx, 36, lx, h - 14, C.cyan, 3);
  line(g, rx, 36, rx, h - 14, C.green, 3);
  text(g, lx, 28, "CLIENT", C.cyan, 10);
  text(g, rx, 28, "SERVER", C.green, 10);
  arrow(g, lx + 4, 52, rx - 4, 68);
  arrow(g, rx - 4, 74, lx + 4, 90);
  text(g, cx, 56, "1 RTT: TCP Handshake", C.gold, 10);
  arrow(g, lx + 4, 104, rx - 4, 120, C.cyan);
  arrow(g, rx - 4, 126, lx + 4, 150, C.green, 3);
  text(g, cx, 116, "1 RTT: HTTP Request + d_trans", C.green, 10);
};

const webCache: Draw = (g, w, h) => {
  const cx = w / 2, cy = h * 0.56;
  text(g, cx, 16, "WEB CACHE: HANYA MISS RATE (1 - p) LEWAT ACCESS LINK!", C.gold);
  boxLabel(g, 30, cy - 18, 86, 36, "LAN\nCLIENTS", C.cyan);
  boxLabel(g, cx - 95, cy - 22, 100, 44, "WEB CACHE\nHit = p", C.purple);
  boxLabel(g, w - 118, cy - 18, 92, 36, "ORIGIN\nSERVER", C.green);
  arrow(g, 116, cy, cx - 95, cy, C.cyan);
  arrow(g, cx + 5, cy, w - 118, cy, C.red, 3);
  text(g, (cx + 5 + w - 118) / 2, cy - 14, "Access Link (1 - p)!", C.red, 10);
  text(g, cx, h - 14, "Utilisasi = ((1 - p) * a * L) / R_access", C.muted, 10);
};

const dnsCache: Draw = (g, w, h) => {
  const cx = w / 2, cy = h * 0.58;
  text(g, cx, 16, "DNS CACHING: ROOT & TLD DILEWATI (TOTAL = 4 PESAN)", C.gold);
  boxLabel(g, 36, cy - 16, 80, 32, "HOST", C.cyan);
  boxLabel(g, cx - 52, cy - 16, 104, 32, "LOCAL DNS", C.purple);
  boxLabel(g, w - 134, cy - 16, 102, 32, "AUTH DNS", C.green);
  boxLabel(g, cx + 76, 26, 94, 22, "ROOT/TLD (X)", C.red, "#33141c", C.red);
  arrow(g, 116, cy - 6, cx - 52, cy - 6);
  arrow(g, cx + 52, cy - 6, w - 134, cy - 6);
  arrow(g, w - 134, cy + 8, cx + 52, cy + 8, C.green);
  arrow(g, cx - 52, cy + 8, 116, cy + 8, C.green);
  text(g, cx, h - 14, "(1) Host->Local  (2) Local->Auth  (3) Auth->Local  (4) Local->Host", C.muted, 10);
};

const cookies: Draw = (g, w, h) => {
  const cx = w / 2, cy = h * 0.56;
  text(g, cx, 16, "4 KOMPONEN HTTP COOKIES (BUKAN SERTIFIKAT TLS!)", C.gold);
  boxLabel(g, 36, cy - 22, 110, 44, "BROWSER\n(Cookie File)", C.cyan);
  boxLabel(g, w - 156, cy - 22, 120, 44, "SERVER +\nBACK-END DB", C.green);
  arrow(g, w - 156, cy - 10, 146, cy - 10);
  text(g, cx, cy - 22, "1. Response: Set-Cookie", C.gold, 10);
  arrow(g, 146, cy + 12, w - 156, cy + 12, C.purple);
  text(g, cx, cy + 24, "2. Next Request: Cookie", C.purple, 10);
};

// SMTP pushes mail between servers; the reader pulls it with IMAP/HTTP.
const email: Draw = (g, w, h) => {
  const cy = h * 0.52, bw = 116, gap = (w - 56 - bw * 4) / 3;
  const xs = [0, 1, 2, 3].map((i) => 28 + i * (bw + gap));
  text(g, w / 2, 16, "EMAIL: SMTP = PUSH, IMAP/HTTP = PULL", C.gold);
  ["ALICE\nUSER AGENT", "MAIL SERVER\nPENGIRIM", "MAIL SERVER\nPENERIMA", "BOB\nUSER AGENT"].forEach((l, i) =>
    boxLabel(g, xs[i], cy - 20, bw, 40, l, i === 0 || i === 3 ? C.purple : C.green));
  [["SMTP", C.cyan], ["SMTP", C.cyan], ["IMAP / HTTP", C.gold]].forEach(([l, c], i) => {
    if (i < 2) arrow(g, xs[i] + bw, cy, xs[i + 1], cy, c);
    else arrow(g, xs[3], cy, xs[2] + bw, cy, c);
    text(g, xs[i] + bw + gap / 2, cy - 28, l, c, 10);
  });
  text(g, w / 2, h - 14, "Bob MENARIK email dari server-nya; SMTP hanya MENDORONG", C.muted, 10);
};

const mime: Draw = (g, w, h) => {
  const cx = w / 2, cy = h * 0.56;
  text(g, cx, 16, "MIME: ENCODE BINER -> TEKS 7-BIT ASCII (BASE64) LEWAT SMTP", C.gold);
  boxLabel(g, 28, cy - 18, 92, 36, "GAMBAR /\nBINER", C.purple);
  boxLabel(g, cx - 64, cy - 20, 128, 40, "MIME BASE64\n(7-bit ASCII)", C.gold, "#332914", C.gold);
  boxLabel(g, w - 122, cy - 18, 94, 36, "SMTP TCP\nPENERIMA", C.green);
  arrow(g, 120, cy, cx - 64, cy, C.cyan);
  arrow(g, cx + 64, cy, w - 122, cy, C.green);
  text(g, cx, h - 14, "Header: Content-Type & Content-Transfer-Encoding", C.muted, 10);
};

const socket: Draw = (g, w, h) => {
  const cx = w / 2, cy = h * 0.56;
  text(g, cx, 16, "TCP SERVER SOCKET vs CLIENT & UDP SOCKET", C.gold);
  boxLabel(g, 34, cy - 18, 90, 36, "bind()", C.cyan);
  boxLabel(g, 150, cy - 18, 120, 36, "listen(backlog)", C.purple);
  boxLabel(g, 296, cy - 18, 96, 36, "accept()", C.green);
  arrow(g, 124, cy, 150, cy);
  arrow(g, 270, cy, 296, cy);
  boxLabel(g, w - 170, cy - 22, 140, 44, "CLIENT: connect()\nUDP: sendto()", C.orange);
  text(g, cx, h - 14, "TCP butuh koneksi (handshake) | UDP langsung sendto()", C.muted, 10);
};

const demux: Draw = (g, w, h) => {
  const cx = w / 2, cy = h * 0.56;
  text(g, cx, 16, "DEMULTIPLEXING: UDP (2-TUPLE) vs TCP (4-TUPLE)", C.gold);
  boxLabel(g, 30, cy - 24, 155, 48, "SEGMEN MASUK\n(srcIP, srcP, dstIP, dstP)", C.cyan);
  boxLabel(g, w - 185, 40, 155, 30, "UDP: (dstIP, dstP)", C.orange);
  boxLabel(g, w - 185, 120, 155, 40, "TCP: 4-TUPLE PENUH\n(beda srcIP = beda!)", C.green);
  arrow(g, 185, cy - 8, w - 185, 55, C.orange);
  arrow(g, 185, cy + 8, w - 185, 140, C.green);
};

const checksum: Draw = (g, w, h) => {
  const cx = w / 2, cy = h * 0.56;
  text(g, cx, 16, "INTERNET CHECKSUM: JUMLAH -> CARRY (+1) -> INVERT (~)", C.gold);
  boxLabel(g, 36, cy - 18, 120, 36, "1. SUM WORDS\n(Biner)", C.cyan);
  boxLabel(g, cx - 72, cy - 18, 144, 36, "2. WRAPAROUND\nCarry MSB (+1)", C.orange);
  boxLabel(g, w - 156, cy - 18, 120, 36, "3. INVERT (~)\n1->0, 0->1", C.green);
  arrow(g, 156, cy, cx - 72, cy);
  arrow(g, cx + 72, cy, w - 156, cy);
  text(g, cx, h - 14, "Catatan: 2 error saling meniadakan (5->3 & 6->8) bisa lolos!", C.red, 10);
};

const slidingWindow: Draw = (g, w, h) => {
  const cx = w / 2, cy = h * 0.58;
  text(g, cx, 16, "SLIDING WINDOW (UKURAN N): SLOT USABLE HANYA DI DALAM WINDOW", C.gold);
  const labels = ["ACK", "ACK", "SENT", "SENT", "USE", "USE", "LOCK", "LOCK"];
  const cols = [C.green, C.green, C.gold, C.gold, C.cyan, C.cyan, C.muted, C.muted];
  const bw = 48;
  const sx = cx - (labels.length * (bw + 4)) / 2;
  labels.forEach((l, i) => boxLabel(g, sx + i * (bw + 4), cy - 16, bw, 32, l, cols[i], C.box, cols[i]));
  const wx1 = sx + 2 * (bw + 4) - 3, wx2 = sx + 6 * (bw + 4) - 1;
  rect(g, wx1, cy - 22, wx2 - wx1, 44, null, C.gold);
  text(g, (wx1 + wx2) / 2, cy - 32, "<--- WINDOW N --->", C.gold, 10);
  text(g, cx, h - 12, "Hijau=ACKed | Kuning=Sent unACKed | Biru=Usable | Abu=Luar Window", C.muted, 10);
};

const rfcAck: Draw = (g, w, h) => {
  const cx = w / 2, cy = h * 0.58;
  text(g, cx, 16, "TCP CUMULATIVE ACK & RFC 5681 (GAP & LOWER END)", C.gold);
  const segs = ["SEG 1", "SEG 2", "GAP?", "SEG 4", "SEG 5"];
  const cols = [C.green, C.green, C.red, C.gold, C.gold];
  const bw = 66;
  const sx = cx - (segs.length * (bw + 8)) / 2;
  segs.forEach((s, i) => boxLabel(g, sx + i * (bw + 8), cy - 18, bw, 34, s, cols[i], i === 2 ? "#3b1520" : C.box, cols[i]));
  text(g, cx, h - 14, "In-order: Delayed(<=500ms) | Gap: Dup ACK | Isi Gap: Immediate ACK", C.muted, 10);
};

const congestion: Draw = (g, w, h) => {
  const cx = w / 2;
  text(g, cx, 15, "TCP CONGESTION CONTROL: TAHOE (1 MSS) vs RENO (ssthresh+3)", C.gold);
  const ox = cx - 180, oy = h - 22, top = 30;
  arrow(g, ox, oy, cx + 185, oy, C.white);
  arrow(g, ox, oy, ox, top, C.white);
  text(g, ox - 24, 40, "cwnd", C.white, 10);
  const peak: [number, number] = [ox + 150, 40];
  const mid = (oy + 40) / 2;
  line(g, ox, oy - 6, ox + 65, mid, C.cyan, 2.5);
  line(g, ox + 65, mid, ...peak, C.cyan, 2.5);
  line(g, ...peak, ox + 165, mid - 6, C.green, 2.5);
  line(g, ox + 165, mid - 6, ox + 260, 48, C.green, 2.5);
  line(g, ...peak, ox + 165, oy - 6, C.red);
  line(g, ox + 165, oy - 6, ox + 235, mid, C.red);
  text(g, ox + 300, 54, "Reno (3 Dup)", C.green, 10);
  text(g, ox + 290, oy - 16, "Tahoe / Timeout (1 MSS)", C.red, 10);
};

const fairness: Draw = (g, w, h) => {
  const cx = w / 2, cy = h * 0.56;
  text(g, cx, 16, "TCP FAIRNESS: ADIL PER KONEKSI -> PORSI = m / (k + m) * R", C.gold);
  boxLabel(g, 34, cy - 22, 118, 44, "k KONEKSI\nEKSISTING", C.cyan);
  boxLabel(g, cx - 70, cy - 18, 140, 36, "BOTTLENECK R", C.red, "#471925", C.gold);
  boxLabel(g, w - 152, cy - 22, 118, 44, "m KONEKSI\nBARU (PARALEL)", C.gold);
  arrow(g, 152, cy, cx - 70, cy, C.cyan);
  arrow(g, w - 152, cy, cx + 70, cy);
  text(g, cx, h - 14, "Makin banyak koneksi paralel (m), makin besar porsi bandwidth!", C.muted, 10);
};

const rttTimeline: Draw = (g, w, h) => {
  const cx = w / 2, cy = h * 0.54;
  text(g, cx, 16, "TCP RTT & TIMEOUT (RFC 6298): EstRTT -> DevRTT -> Timeout", C.gold);
  boxLabel(g, 32, cy - 18, 128, 36, "SampleRTT\n(Terukur)", C.cyan);
  boxLabel(g, cx - 82, cy - 18, 164, 36, "EstRTT (a=0.125)\nDevRTT (b=0.25)", C.purple);
  boxLabel(g, w - 172, cy - 18, 140, 36, "TimeoutInterval\nEst + 4*Dev", C.gold);
  arrow(g, 160, cy, cx - 82, cy);
  arrow(g, cx + 82, cy, w - 172, cy);
  text(g, cx, h - 14, "Menjaga timer tidak terlalu cepat (premature) atau terlalu lambat", C.muted, 10);
};

const rdtTcp: Draw = (g, w, h, topic) => {
  const cx = w / 2, cy = h * 0.56;
  const title = topic.includes("rdt")
    ? "RELIABLE DATA TRANSFER (CHECKSUM, ACK, SEQ 0/1, TIMER)"
    : "RDT & TCP FLOW CONTROL (rwnd DI HEADER, cwnd LOKAL SENDER)";
  text(g, cx, 16, title, C.gold);
  boxLabel(g, 38, cy - 20, 128, 40, "SENDER\n(cwnd lokal)", C.cyan);
  boxLabel(g, cx - 66, cy - 16, 132, 32, "TCP HEADER\n[rwnd, Seq, ACK]", C.gold, "#332914", C.gold);
  boxLabel(g, w - 166, cy - 20, 128, 40, "RECEIVER\n(Buffer -> rwnd)", C.green);
  arrow(g, 166, cy - 6, cx - 66, cy - 6, C.cyan);
  arrow(g, cx + 66, cy - 6, w - 166, cy - 6, C.cyan);
  arrow(g, w - 166, cy + 10, 166, cy + 10, C.green);
  text(g, cx, h - 14, "cwnd TIDAK PERNAH dikirim di header TCP!", C.red, 10);
};

function pick(topic: string): Draw {
  const has = (...k: string[]) => k.some((x) => topic.includes(x));
  if (has("shared core")) return sharedCore;
  if (has("karavan")) return caravan;
  if (has("queuing", "traffic intensity")) return queuing;
  if (has("circuit")) return switching;
  if (has("protocol stack")) return protocolStack;
  if (has("security")) return security;
  if (has("transmission", "propagation", "store-and-forward", "throughput", "pipelined", "upgrade", "delay", "konversi")) return linkTopology;
  if (has("web cache")) return webCache;
  if (has("dns")) return dnsCache;
  if (has("cookie")) return cookies;
  if (has("mime")) return mime;
  if (has("email", "smtp")) return email;
  if (has("socket")) return socket;
  if (has("http", "accept-language")) return httpTimeline;
  if (has("demux", "demultiplexing")) return demux;
  if (has("checksum")) return checksum;
  if (has("sliding")) return slidingWindow;
  if (has("rfc 5681", "cumulative ack")) return rfcAck;
  if (has("tahoe", "reno", "congestion")) return congestion;
  if (has("fairness")) return fairness;
  if (has("rtt", "timeout")) return rttTimeline;
  if (has("rdt", "flow control", "header tcp")) return rdtTcp;
  return linkTopology;
}

// Draws at a fixed 740x200 design size, scaled to the canvas.
export function drawDiagram(canvas: HTMLCanvasElement, q: Question, time: number) {
  const g = canvas.getContext("2d");
  if (!g) return;
  t = time;
  const W = 740, H = 200;
  const dpr = window.devicePixelRatio || 1;
  const cw = canvas.clientWidth;
  canvas.width = cw * dpr;
  canvas.height = (cw * H / W) * dpr;
  g.setTransform((cw / W) * dpr, 0, 0, (cw / W) * dpr, 0, 0);
  rect(g, 0, 0, W, H, C.bg);
  g.strokeStyle = C.grid;
  g.lineWidth = 1;
  for (let x = 16; x < W; x += 16) line(g, x, 0, x, H, C.grid, 1);
  for (let y = 16; y < H; y += 16) line(g, 0, y, W, y, C.grid, 1);
  rect(g, 1, 1, W - 2, H - 2, null, C.border);
  pick(q.topic.toLowerCase())(g, W, H, q.topic.toLowerCase());
}

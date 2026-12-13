class_name CheatsheetData
extends RefCounted

# Full Master Cheatsheet Jarkom (Ch 1, 2 & 3) formatted in Godot BBCode for the in-game Grimoire

static func get_tabs() -> Array:
	return [
		{"id": "rumus", "label": "Rumus & Satuan"},
		{"id": "ch1", "label": "Ch 1: Core"},
		{"id": "ch2", "label": "Ch 2: App"},
		{"id": "ch3", "label": "Ch 3: Transport"},
		{"id": "jebakan", "label": "Anti-Jebakan"},
	]


static func get_content(tab_id: String) -> String:
	match tab_id:
		"rumus":
			return """[color=#ffd24c][b]1. KONVERSI SATUAN WAJIB[/b][/color]
- [color=#5ce1e6]1 byte = 8 bits[/color]  (Jangan lupa kali 8 kalau paket/file dalam byte!)
- [color=#5ce1e6]1 kbps = 10^3 bps[/color]  |  [color=#5ce1e6]1 Mbps = 10^6 bps[/color]  |  [color=#5ce1e6]1 Gbps = 10^9 bps[/color]
- [color=#5ce1e6]1 km = 10^3 m[/color]  |  [color=#5ce1e6]1 ms = 10^-3 s[/color]

[color=#ffd24c][b]2. TABEL RUMUS INTI (CH 1, 2 & 3)[/b][/color]
- [b]Transmission Delay (d_trans)[/b]: [color=#5ce1e6]L / R[/color]
  Hanya dipengaruhi ukuran paket (L, bits) & link rate (R, bps).
- [b]Propagation Delay (d_prop)[/b]: [color=#5ce1e6]d / s[/color]
  Hanya dipengaruhi jarak (d, m) & kecepatan rambat (s, m/s).
- [b]Store-and-Forward (N link)[/b]: [color=#5ce1e6]sum(L / R_i)[/color]
  Router terima 1 paket penuh dulu sebelum kirim ke link selanjutnya.
- [b]Traffic Intensity (I)[/b]: [color=#5ce1e6](L * a) / R[/color]  (a = arrival rate, packets/s)
- [b]Throughput (Seri)[/b]: [color=#5ce1e6]min(R_1, R_2, ..., R_n)[/color]  (dibatasi bottleneck link)
- [b]Throughput (Shared Core)[/b]: [color=#5ce1e6]min(R_s, R_c, R / N)[/color]
  N = jumlah pasang client-server yang berbagi core link R.
- [b]Pipelined File Transfer[/b]: [color=#5ce1e6]~ F / R_min[/color]  (F dalam bits, d_prop diabaikan)
- [b]Max User (Circuit Switching)[/b]: [color=#5ce1e6]floor(R / R_user)[/color]  (bulatkan ke bawah)
- [b]HTTP Fetch Time[/b]: [color=#5ce1e6]2 * RTT + d_trans[/color]
  1 RTT TCP handshake + 1 RTT HTTP request & bit pertama + transmisi file.
- [b]Web Cache Utilization[/b]: [color=#5ce1e6]((1 - p) * a * L) / R_access[/color]
  p = hit rate. Hanya miss rate (1 - p) yang lewat access link.
- [b]Internet Checksum[/b]: [color=#5ce1e6]~(sum(words) + carry)[/color]
  Jumlahkan biner -> wraparound carry keluar MSB (+1) -> invert semua bit.
- [b]EstimatedRTT[/b]: [color=#5ce1e6](1 - alpha) * Est_lama + alpha * SampleRTT[/color]  (alpha = 0,125)
- [b]DevRTT (RFC 6298)[/b]: [color=#5ce1e6](1 - beta) * Dev_lama + beta * |Sample - Est_lama|[/color]  (beta = 0,25)
- [b]TimeoutInterval[/b]: [color=#5ce1e6]EstimatedRTT + 4 * DevRTT[/color]
- [b]TCP Fairness (k eksisting)[/b]: [color=#5ce1e6](m / (k + m)) * R[/color]  (1 koneksi baru ~ R / (k + 1))"""

		"ch1":
			return """[color=#ffd24c][b]CHAPTER 1: NETWORK CORE & SECURITY[/b][/color]

[color=#5ce1e6][b]- Grafik Queuing Delay (I = La/R):[/b][/color]
  - I < 1: Antrean stabil (delay kecil saat I mendekati 0).
  - I -> 1: Average queuing delay melonjak tak terhingga (asimtot vertikal di 1).
  - I > 1: Paket datang lebih cepat dari kapasitas link -> antrean tumbuh tanpa batas (grows without limit).

[color=#5ce1e6][b]- Circuit Switching vs. Packet Switching:[/b][/color]
  - Circuit Switching (FDM/TDM): Reservasi bandwidth tetap per user meski idle.
  - Packet Switching (Statistical Multiplexing): Berbagi link on-demand; efisien untuk trafik bursty karena probabilitas semua user aktif bersamaan sangat kecil.

[color=#5ce1e6][b]- Internet Protocol Stack (Atas -> Bawah):[/b][/color]
  1. Application (HTTP, DNS, SMTP)
  2. Transport (TCP, UDP)
  3. Network (IP, Routing)
  4. Link (Ethernet, Wi-Fi)
  5. Physical (Bits on wire)
  [color=#52e081]Host (End System): 5 layer penuh  |  Router: 3 layer terbawah (Network, Link, Physical).[/color]

[color=#5ce1e6][b]- Network Security:[/b][/color]
  - [b]Packet Sniffing[/b]: Pasif (hanya menyalin/mengintip trafik).
  - [b]IP Spoofing[/b]: Memalsukan alamat IP pengirim.
  - [b]MITM[/b]: Aktif di tengah untuk menyadap/mengubah pesan.
  - [b]Bandwidth-Flooding DDoS[/b]: Membanjiri access link dari banyak host (botnet) agar layanan lumpuh."""

		"ch2":
			return """[color=#ffd24c][b]CHAPTER 2: APPLICATION LAYER[/b][/color]

[color=#5ce1e6][b]- HTTP Conditional GET & Negosiasi Header:[/b][/color]
  - [b]If-Modified-Since[/b] -> Conditional GET (client sudah punya cache; server kirim ulang hanya jika file berubah).
  - [b]Accept-Language & q-value[/b] -> tanpa q berarti prioritas tertinggi ([color=#ffd24c]default q = 1.0[/color]).
    Contoh: en-us (1.0) > en-gb (0.6) > en (0.1).

[color=#5ce1e6][b]- 4 Komponen HTTP Cookies:[/b][/color]
  1. Header [b]Set-Cookie[/b] di HTTP response.
  2. Header [b]Cookie[/b] di HTTP request berikutnya.
  3. [b]Cookie file[/b] di perangkat user (dikelola browser).
  4. [b]Back-end database[/b] di server (mapping Cookie ID <-> data user).

[color=#5ce1e6][b]- MIME (Email Non-ASCII / Biner):[/b][/color]
  - Masalah: SMTP standar pakai 7-bit ASCII (tidak bisa kirim gambar, biner, atau karakter non-Inggris).
  - Cara kerja: Encode data biner menjadi teks aman-ASCII (mis. Base64) untuk dikirim lewat SMTP biasa, lalu di-decode penerima.
  - Header kunci: [b]Content-Type[/b] dan [b]Content-Transfer-Encoding[/b].

[color=#5ce1e6][b]- DNS Caching:[/b][/color]
  - Jika Authoritative Server sudah di-cache di Local DNS, lookup subdomain baru langsung melewati Root & TLD.
  - Total = [color=#ffd24c]4 pesan[/color] (Host -> Local DNS -> Authoritative -> Local DNS -> Host).

[color=#5ce1e6][b]- TCP & UDP Socket:[/b][/color]
  - [b]bind()[/b]: Mengikat socket ke IP lokal & port.
  - [b]listen(backlog)[/b]: Mode pasif server; backlog = batas koneksi pending antre sebelum accept().
  - [b]accept()[/b]: Server menunggu koneksi masuk di welcoming socket & kembalikan connectionSocket baru.
  - [b]connect()[/b]: Dipakai client TCP untuk mulai koneksi.
  - [b]sendto()[/b]: Dipakai UDP untuk kirim datagram tanpa koneksi."""

		"ch3":
			return """[color=#ffd24c][b]CHAPTER 3: TRANSPORT LAYER[/b][/color]

[color=#5ce1e6][b]- Demultiplexing Socket:[/b][/color]
  - [b]UDP[/b]: 2-tuple (dest IP, dest port).
  - [b]TCP[/b]: 4-tuple (source IP, source port, dest IP, dest port).
    Jika src port, dst IP, dst port sama tapi src IP berbeda -> tetap masuk [color=#ffd24c]socket yang berbeda[/color].

[color=#5ce1e6][b]- Mekanisme RDT:[/b][/color]
  - [b]Checksum[/b]: Deteksi bit error (bisa gagal jika 2 error saling meniadakan, mis. 5->3 & 6->8, jumlah tetap 11).
  - [b]ACK / NAK[/b]: Konfirmasi paket utuh/rusak (di rdt2.2 cukup ACK + seq number tanpa NAK).
  - [b]Sequence Number[/b]: Deteksi duplikat (di rdt3.0 stop-and-wait cukup 0 & 1).
  - [b]Countdown Timer[/b]: Deteksi paket/ACK hilang (premature timeout -> duplikat disaring seq number).

[color=#5ce1e6][b]- Sliding Window & TCP Flow Control:[/b][/color]
  - Slot usable hanyalah slot di dalam window N yang belum dikirim.
  - [b]Cumulative ACK[/b]: Nomor ACK = next expected byte (ACK=500 -> byte 0-499 sudah diterima berurutan).
  - [b]Flow Control[/b]: Field [b]rwnd[/b] di header TCP. ([b]cwnd[/b] hanya lokal di sender, TIDAK ada di header TCP).

[color=#5ce1e6][b]- Aturan Pengiriman ACK (RFC 5681):[/b][/color]
  1. In-order, tidak ada ACK tertunda -> [color=#ffd24c]Delayed ACK[/color] (tunggu maks 500 ms).
  2. In-order, sudah ada 1 segmen menunggu ACK -> Segera kirim [color=#52e081]1 cumulative ACK[/color] untuk keduanya.
  3. Out-of-order (terbentuk gap) -> Segera kirim [color=#ff5c77]duplicate ACK[/color] (next expected byte).
  4. Mengisi ujung bawah gap (lower end) -> Segera kirim [color=#52e081]immediate ACK[/color].

[color=#5ce1e6][b]- TCP Congestion Control (Tahoe vs. Reno):[/b][/color]
  Setiap loss -> [b]ssthresh = cwnd / 2[/b].
  - [b]Timeout[/b]: Tahoe & Reno sama -> [color=#ff5c77]cwnd = 1 MSS (Slow Start)[/color].
  - [b]3 Duplicate ACKs[/b]:
    * [b]Tahoe[/b]: [color=#ff5c77]cwnd = 1 MSS (Slow Start)[/color].
    * [b]Reno[/b]: [color=#52e081]cwnd = ssthresh + 3 MSS (Fast Recovery -> linear)[/color].
  - [b]Transisi FSM Reno (3 Dup ACKs)[/b]: ssthresh = cwnd/2 -> cwnd = ssthresh + 3 MSS -> retransmit segmen hilang & masuk Fast Recovery."""

		"jebakan":
			return """[color=#ff5c77][b][!] CHECKLIST ANTI-JEBAKAN SOAL[/b][/color]

[color=#ffd24c][b]1. Analogi Karavan Mobil[/b][/color]
Cek kapan stopwatch mulai! Jika [i]"once the first car leaves the first tollbooth"[/i], sisa mobil yang dihitung = [color=#5ce1e6]N - 1[/color] (bukan N).

[color=#ffd24c][b]2. Upgrade Link[/b][/color]
Menggandakan kecepatan link hanya memotong [color=#5ce1e6]d_trans[/color], BUKAN d_prop. Prioritaskan upgrade [color=#5ce1e6]bottleneck link[/color]!

[color=#ffd24c][b]3. Hit vs. Miss Rate (Web Cache)[/b][/color]
Selalu pakai [color=#5ce1e6]1 - hit rate[/color] (miss rate) untuk menghitung trafik di access link.

[color=#ffd24c][b]4. MIME & Cookies[/b][/color]
MIME TIDAK mengganti SMTP ke UDP dan TIDAK membuka koneksi TCP terpisah (itu FTP). Autentikasi sertifikat adalah bagian TLS/HTTPS, bukan cookies.

[color=#ffd24c][b]5. Header TCP (rwnd vs cwnd)[/b][/color]
[color=#52e081]rwnd[/color] ada di header TCP; [color=#ff5c77]cwnd TIDAK PERNAH dikirim di header TCP[/color] (hanya lokal di sender).

[color=#ffd24c][b]6. TCP Fairness[/b][/color]
TCP adil [color=#5ce1e6]per koneksi[/color], bukan per aplikasi. Membuka banyak koneksi paralel memungkinkan satu aplikasi mengambil porsi bandwidth jauh lebih besar."""

		_:
			return ""

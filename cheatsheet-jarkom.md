# 📘 MASTER CHEATSHEET JARKOM (CHAPTER 1, 2 & 3)

## 1. Konversi Satuan Wajib

* $1\text{ byte} = 8\text{ bits}$ *(Jangan lupa kali 8 kalau paket/file dalam byte!)*
* $1\text{ kbps} = 10^3\text{ bps}$ | $1\text{ Mbps} = 10^6\text{ bps}$ | $1\text{ Gbps} = 10^9\text{ bps}$
* $1\text{ km} = 10^3\text{ m}$ | $1\text{ ms} = 10^{-3}\text{ s}$

---

## 2. Tabel Rumus Inti (Ch 1, 2 & 3)

| Topik | Rumus | Catatan Cepat |
| --- | --- | --- |
| **Transmission Delay ($d_{\text{trans}}$)** | $\dfrac{L}{R}$ | Hanya dipengaruhi ukuran paket ($L$, bits) & link rate ($R$, bps). |
| **Propagation Delay ($d_{\text{prop}}$)** | $\dfrac{d}{s}$ | Hanya dipengaruhi jarak ($d$, m) & kecepatan rambat ($s$, m/s). |
| **Store-and-Forward ($N$ link)** | $\sum \dfrac{L}{R_i}$ | Router terima 1 paket penuh dulu sebelum kirim ke link selanjutnya. |
| **Traffic Intensity ($I$)** | $\dfrac{L \cdot a}{R}$ | $a$ = arrival rate (packets/s). |
| **Throughput (Seri)** | $\min(R_1, R_2, \dots, R_n)$ | Dibatasi *bottleneck link* (link paling lambat). |
| **Throughput (Shared Core)** | $\min\left(R_s,\; R_c,\; \dfrac{R}{N}\right)$ | $N$ = jumlah pasang client–server yang berbagi core link $R$. |
| **Pipelined File Transfer** | $\approx \dfrac{F}{R_{\min}}$ | File besar ($F$ bits) dipecah jadi paket kecil; $d_{\text{prop}}$ diabaikan. |
| **Max User (Circuit Switching)** | $\left\lfloor \dfrac{R}{R_{\text{user}}} \right\rfloor$ | Bulatkan ke bawah (*floor*). Sisa bandwidth tidak bisa dipakai. |
| **HTTP Fetch Time** | $2 \times \text{RTT} + d_{\text{trans}}$ | 1 RTT TCP handshake + 1 RTT HTTP request & bit pertama + transmisi file. |
| **Web Cache Utilization** | $\dfrac{(1 - p) \times a \times L}{R_{\text{access}}}$ | $p$ = hit rate. Hanya *miss rate* ($1 - p$) yang lewat access link. |
| **Internet Checksum** | $\sim\left(\sum \text{words} + \text{carry}\right)$ | Jumlahkan biner $\to$ *wraparound* carry keluar MSB (+1) $\to$ *invert* semua bit. |
| **EstimatedRTT** | $(1 - \alpha)\,\text{Est}_{\text{lama}} + \alpha\,\text{SampleRTT}$ | $\alpha = 0.125$ |
| **DevRTT (RFC 6298)** | $(1 - \beta)\,\text{Dev}_{\text{lama}} + \beta\,\vert{}\text{Sample} - \text{Est}_{\text{lama}}\vert{}$ | $\beta = 0.25$ |
| **TimeoutInterval** | $\text{EstimatedRTT} + 4 \times \text{DevRTT}$ | Batas waktu retransmission timer TCP. |
| **TCP Fairness ($k$ eksisting)** | $\dfrac{m}{k + m} R$ | 1 koneksi baru $\approx \frac{R}{k+1}$; $m$ koneksi paralel ambil porsi lebih besar. |

---

## 3. Chapter 1: Network Core & Security

* **Grafik Queuing Delay ($I = La/R$):**
  * $I < 1$: Antrean stabil (delay kecil saat $I$ mendekati $0$).
  * $I \to 1$: Average queuing delay melonjak tak terhingga ($\to \infty$, asimtot vertikal di $1$).
  * $I > 1$: Paket datang lebih cepat dari kapasitas link $\to$ antrean tumbuh tanpa batas (*grows without limit*).

* **Circuit Switching vs. Packet Switching:**
  * **Circuit Switching (FDM/TDM):** Reservasi bandwidth tetap per user meski *idle*.
  * **Packet Switching (Statistical Multiplexing):** Berbagi link *on-demand*; efisien untuk trafik *bursty* karena probabilitas semua user aktif bersamaan sangat kecil.

* **Internet Protocol Stack (Atas $\to$ Bawah):**
  1. Application (HTTP, DNS, SMTP)
  2. Transport (TCP, UDP)
  3. Network (IP, Routing)
  4. Link (Ethernet, Wi-Fi)
  5. Physical (Bits on wire)

  * **Host (End System):** 5 layer penuh | **Router:** 3 layer terbawah (Network, Link, Physical).

* **Network Security:**
  * **Packet Sniffing:** Pasif (hanya menyalin/mengintip trafik).
  * **IP Spoofing:** Memalsukan alamat IP pengirim.
  * **MITM:** Aktif di tengah untuk menyadap/mengubah pesan.
  * **Bandwidth-Flooding DDoS:** Membanjiri access link dari banyak host (botnet) agar layanan lumpuh.

---

## 4. Chapter 2: Application Layer

* **HTTP Conditional GET & Negosiasi Header:**
  * `If-Modified-Since` $\to$ **Conditional GET** (client sudah punya cache; server kirim ulang hanya jika file berubah).
  * `Accept-Language` & `q`-value $\to$ tanpa `q` berarti prioritas tertinggi (**default `q=1.0`**). Contoh: `en-us` (`1.0`) > `en-gb` (`0.6`) > `en` (`0.1`).

* **4 Komponen HTTP Cookies:**
  1. Header `Set-Cookie` di HTTP response.
  2. Header `Cookie` di HTTP request berikutnya.
  3. Cookie file di perangkat user (dikelola browser).
  4. Back-end database di server (mapping Cookie ID $\leftrightarrow$ data user).

* **MIME (Email Non-ASCII / Biner):**
  * **Masalah:** SMTP standar pakai 7-bit ASCII (tidak bisa kirim gambar, biner, atau karakter non-Inggris).
  * **Cara kerja:** Encode data biner menjadi teks aman-ASCII (mis. Base64) untuk dikirim lewat SMTP biasa, lalu di-decode penerima.
  * **Header kunci:** `Content-Type` dan `Content-Transfer-Encoding`.

* **DNS Caching:**
  * Jika Authoritative Server sudah di-cache di Local DNS, lookup subdomain baru langsung melewati Root & TLD.
  * Total = **4 pesan** (Host $\to$ Local DNS $\to$ Authoritative $\to$ Local DNS $\to$ Host).

* **TCP & UDP Socket:**
  * `bind()`: Mengikat socket ke IP lokal & port.
  * `listen(backlog)`: Mode pasif server; `backlog` = batas jumlah koneksi pending yang boleh antre sebelum `accept()`.
  * `accept()`: Server menunggu koneksi masuk di *welcoming socket* dan mengembalikan `connectionSocket` baru.
  * `connect()`: Dipakai client TCP untuk mulai koneksi.
  * `sendto()`: Dipakai UDP untuk kirim datagram tanpa koneksi.

---

## 5. Chapter 3: Transport Layer

* **Demultiplexing Socket:**
  * **UDP:** 2-tuple `(dest IP, dest port)`.
  * **TCP:** **4-tuple** `(source IP, source port, dest IP, dest port)`. Jika `src port`, `dst IP`, dan `dst port` sama tetapi `src IP` berbeda, segmen tetap masuk ke **socket yang berbeda**.
  * **Arah Port:** `source port` = port pengirim, `dest port` = port tujuan.

* **Mekanisme RDT (Reliable Data Transfer):**

| Mekanisme | Fungsi Utama | Catatan Penting |
| --- | --- | --- |
| **Checksum** | Deteksi bit error | Bisa gagal jika 2 error saling meniadakan (mis. $5\to3$ dan $6\to8$, jumlah tetap $11$). |
| **ACK / NAK** | Konfirmasi paket utuh/rusak | Di `rdt2.2` cukup pakai ACK + seq number (tanpa NAK). |
| **Sequence Number** | Deteksi paket duplikat | Di `rdt3.0` (stop-and-wait) cukup `0` & `1` karena hanya 1 paket *unACKed* di udara. |
| **Countdown Timer** | Deteksi paket/ACK hilang | Jika *premature timeout*, pengirim kirim duplikat $\to$ disaring oleh seq number. |

* **Sliding Window (Pipelining):**
  * Untuk window ukuran $N$, slot **usable** hanyalah slot di dalam window saat ini yang belum dikirim. Slot di luar batas kanan window tidak bisa dikirim sebelum window bergeser akibat ACK.

* **TCP Cumulative ACK & Flow Control:**
  * **Cumulative ACK:** Nomor ACK = **byte berikutnya yang diharapkan** (*next expected byte*). Contoh: `ACK=500` artinya byte `0–499` sudah diterima berurutan. Duplikat dibuang lalu dibalas ACK terbaru.
  * **Flow Control:** Menggunakan field **`rwnd`** (*receive window*) di header TCP untuk mengiklankan sisa ruang buffer receiver. *(`cwnd` hanya disimpan lokal oleh sender, tidak ada di header TCP).*

* **Aturan Pengiriman ACK (RFC 5681):**

| Kejadian di Receiver | Aksi TCP Receiver |
| --- | --- |
| Segmen *in-order*, tidak ada ACK tertunda | **Delayed ACK** (tunggu maks 500 ms) |
| Segmen *in-order*, sudah ada 1 segmen menunggu ACK | Segera kirim **1 cumulative ACK** untuk keduanya |
| Segmen *out-of-order* (terbentuk gap) | Segera kirim **duplicate ACK** (*next expected byte*) |
| Segmen mengisi **ujung bawah gap** (*lower end*) | Segera kirim **immediate ACK** |

* **TCP Congestion Control (Tahoe vs. Reno):**
  * Setiap kali *loss*, `ssthresh` baru selalu diatur ke **setengah `cwnd`** ($\text{ssthresh} = \text{cwnd}/2$).

| Event Loss | TCP Tahoe | TCP Reno |
| --- | --- | --- |
| **Timeout** | `ssthresh = cwnd/2`, `cwnd = 1 MSS` (Slow Start) | `ssthresh = cwnd/2`, `cwnd = 1 MSS` (Slow Start) |
| **3 Duplicate ACKs** | `ssthresh = cwnd/2`, **`cwnd = 1 MSS`** (Slow Start) | `ssthresh = cwnd/2`, **`cwnd = ssthresh + 3`** (Fast Recovery $\to$ linear) |

* **Transisi FSM (3 Dup ACKs dari Congestion Avoidance — Reno):** `ssthresh = cwnd/2` $\to$ `cwnd = ssthresh + 3 MSS` $\to$ retransmit segmen yang hilang & masuk state **Fast Recovery**.

---

## 6. Checklist Anti-Jebakan Soal

* **Analogi Karavan Mobil:** Cek kapan stopwatch mulai. Jika *"once the first car leaves the first tollbooth"*, sisa mobil yang dihitung = $N - 1$ (bukan $N$).
* **Upgrade Link:** Menggandakan kecepatan link hanya memotong $d_{\text{trans}}$, bukan $d_{\text{prop}}$. Prioritaskan upgrade *bottleneck link*.
* **Hit vs. Miss Rate:** Di soal Web Cache, selalu pakai $1 - \text{hit rate}$ untuk menghitung trafik di access link.
* **MIME & Cookies:** MIME tidak mengganti SMTP ke UDP dan tidak membuka koneksi TCP terpisah (itu FTP). Autentikasi sertifikat adalah bagian dari TLS/HTTPS, bukan cookies.
* **Header TCP:** `rwnd` ada di header TCP; `cwnd` **tidak pernah** dikirim di header TCP.
* **TCP Fairness:** TCP adil **per koneksi**, bukan per aplikasi. Membuka banyak koneksi paralel memungkinkan satu aplikasi mengambil porsi bandwidth jauh lebih besar.

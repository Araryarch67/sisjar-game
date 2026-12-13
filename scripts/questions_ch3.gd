class_name QuestionsCh3
extends RefCounted

# Chapter 3: Transport Layer — Demux, Checksum, RDT, Sliding Window, TCP ACK/Flow/RTT/Congestion/Fairness (32 Soal)
# Tipe: mcq (10), multi (6), order (5), short (11)

static func get_questions() -> Array:
	return [
		# ==================== ISIAN SINGKAT (11) ====================
		{
			"id": "ch3_01",
			"chapter": "ch3",
			"type": "short",
			"level": 2,
			"topic": "EstimatedRTT",
			"trap": false,
			"crit_sec": 35.0,
			"prompt": "Diketahui Est_lama = 100 ms, SampleRTT = 180 ms, dan alpha = 0,125.\nHitung EstimatedRTT baru dalam ms!",
			"hint": "Rumus: (1 - alpha) * Est_lama + alpha * SampleRTT.",
			"unit": "ms",
			"answers": ["110", "110.0"],
			"numeric": true,
			"tolerance": 0.01,
			"explanation": "KONSEP: EstimatedRTT memakai rata-rata bergerak berbobot (EWMA). Nilai lama lebih berpengaruh (87,5%), sampel baru hanya 12,5%, supaya estimasi tidak 'kaget' oleh satu lonjakan.\n\nRUMUS: Est_baru = (1 - alpha) x Est_lama + alpha x SampleRTT.\n\nLANGKAH:\n1) (1 - 0,125) x 100 = 0,875 x 100 = 87,5 ms.\n2) 0,125 x 180 = 22,5 ms.\n3) Est_baru = 87,5 + 22,5 = 110 ms.\n\nPERHATIKAN: SampleRTT melonjak ke 180, tapi estimasi hanya naik dari 100 ke 110. Itulah efek 'penghalusan'."
		},
		{
			"id": "ch3_02",
			"chapter": "ch3",
			"type": "short",
			"level": 3,
			"topic": "DevRTT (RFC 6298)",
			"trap": false,
			"crit_sec": 35.0,
			"prompt": "Diketahui Dev_lama = 10 ms, Est_lama = 100 ms, SampleRTT = 140 ms, dan beta = 0,25.\nHitung DevRTT baru (RFC 6298) dalam ms!",
			"hint": "Rumus: (1 - beta) * Dev_lama + beta * |Sample - Est_lama|.",
			"unit": "ms",
			"answers": ["17.5", "17.50"],
			"numeric": true,
			"tolerance": 0.01,
			"explanation": "KONSEP: DevRTT mengukur seberapa jauh SampleRTT biasanya menyimpang dari EstimatedRTT (RFC 6298).\n\nRUMUS: DevRTT = (1 - beta) x Dev_lama + beta x |SampleRTT - Est_lama|.\n\nLANGKAH:\n1) Selisih = |140 - 100| = 40 ms.\n2) (1 - 0,25) x 10 = 0,75 x 10 = 7,5 ms.\n3) 0,25 x 40 = 10 ms.\n4) DevRTT = 7,5 + 10 = 17,5 ms.\n\nJEBAKAN:\n- Memakai alpha (0,125), padahal DevRTT memakai beta (0,25).\n- Memakai EstimatedRTT BARU untuk selisih; sesuai soal, gunakan Est_lama.\n\nLANJUTAN: DevRTT ini dipakai di TimeoutInterval = EstimatedRTT + 4 x DevRTT."
		},
		{
			"id": "ch3_03",
			"chapter": "ch3",
			"type": "short",
			"level": 1,
			"topic": "TimeoutInterval",
			"trap": false,
			"crit_sec": 25.0,
			"prompt": "Jika EstimatedRTT = 120 ms dan DevRTT = 15 ms, berapa nilai TimeoutInterval TCP dalam ms?",
			"hint": "Rumus: EstimatedRTT + 4 x DevRTT.",
			"unit": "ms",
			"answers": ["180", "180.0"],
			"numeric": true,
			"tolerance": 0.01,
			"explanation": "KONSEP: TimeoutInterval = EstimatedRTT + 4 x DevRTT (RFC 6298).\n\nLANGKAH:\n1) 4 x DevRTT = 4 x 15 = 60 ms.\n2) TimeoutInterval = 120 + 60 = 180 ms.\n\nARTINYA: Sender menunggu 180 ms sebelum menganggap segmen hilang.\n\nKENAPA DITAMBAH 4 x DevRTT: Sebagai 'bantalan'. RTT tidak selalu sama; kalau timeout tepat sama dengan rata-rata, separuh segmen akan dianggap hilang padahal hanya sedikit terlambat."
		},
		{
			"id": "ch3_04",
			"chapter": "ch3",
			"type": "short",
			"level": 2,
			"topic": "Internet Checksum",
			"trap": true,
			"crit_sec": 40.0,
			"prompt": "Hitung Internet Checksum (4-bit) dari dua word biner berikut:\nWord 1 = 1010\nWord 2 = 1001",
			"hint": "Jumlahkan -> wraparound carry keluar MSB (+1) -> invert semua bit!",
			"unit": "4-bit biner",
			"answers": ["1011"],
			"numeric": false,
			"explanation": "KONSEP: Internet checksum = jumlahkan, wraparound carry, lalu invert.\n\nLANGKAH:\n1) Jumlahkan:\n     1010\n   + 1001\n   ------\n    10011  (5 bit: ada carry 1 keluar dari kiri)\n2) Wraparound: buang carry dan tambahkan +1 ke kanan.\n   0011 + 0001 = 0100.\n3) Invert semua bit: 0100 menjadi 1011.\n\nCHECKSUM = 1011.\n\nCEK: 1010 + 1001 + 1011 (dengan wraparound) = 1111. Semua bit 1 berarti tidak ada error."
		},
		{
			"id": "ch3_05",
			"chapter": "ch3",
			"type": "short",
			"level": 2,
			"topic": "Internet Checksum",
			"trap": false,
			"crit_sec": 40.0,
			"prompt": "Hitung Internet Checksum (8-bit) dari dua word biner berikut:\nWord 1 = 01010101\nWord 2 = 00110011",
			"hint": "Jumlahkan biner, cek apakah ada carry keluar MSB, lalu invert semua bit.",
			"unit": "8-bit biner",
			"answers": ["01110111"],
			"numeric": false,
			"explanation": "KONSEP: Langkahnya sama: jumlahkan, wraparound jika ada carry, lalu invert.\n\nLANGKAH:\n1) Jumlahkan:\n     01010101\n   + 00110011\n   ----------\n     10001000\n2) Tidak ada carry keluar dari bit paling kiri (hasil tetap 8 bit), jadi TIDAK perlu wraparound.\n3) Invert semua bit: 10001000 menjadi 01110111.\n\nCHECKSUM = 01110111.\n\nJEBAKAN: Menambahkan +1 padahal tidak ada carry, atau lupa menulis angka 0 di depan (01110111 harus tetap 8 bit)."
		},
		{
			"id": "ch3_06",
			"chapter": "ch3",
			"type": "short",
			"level": 1,
			"topic": "TCP Cumulative ACK",
			"trap": false,
			"crit_sec": 20.0,
			"prompt": "Receiver TCP telah menerima byte 0 sampai 499 secara berurutan tanpa gap.\nNomor ACK berapa yang akan dikirimkan oleh receiver?",
			"hint": "Cumulative ACK = byte berikutnya yang diharapkan (next expected byte).",
			"unit": "ACK #",
			"answers": ["500"],
			"numeric": true,
			"tolerance": 0.001,
			"explanation": "KONSEP: ACK TCP bersifat kumulatif. Nomor ACK = nomor byte BERIKUTNYA yang diharapkan receiver.\n\nPENJELASAN:\nByte 0 sampai 499 sudah diterima lengkap tanpa celah. Byte berikutnya yang diharapkan adalah 500, jadi ACK = 500.\n\nARTI ACK 500: 'Semua byte SEBELUM 500 sudah kuterima. Kirim mulai byte 500.'\n\nJEBAKAN: Menjawab 499. ACK menunjuk byte yang DITUNGGU, bukan byte terakhir yang diterima."
		},
		{
			"id": "ch3_07",
			"chapter": "ch3",
			"type": "short",
			"level": 1,
			"topic": "TCP Flow Control",
			"trap": true,
			"crit_sec": 22.0,
			"prompt": "Sebutkan nama field 4-huruf di header TCP yang digunakan receiver untuk mengiklankan sisa ruang buffer (Flow Control)!",
			"hint": "Hati-hati: jangan tertukar dengan cwnd yang tidak ada di header TCP!",
			"unit": "field",
			"answers": ["rwnd", "receive window"],
			"numeric": false,
			"explanation": "KONSEP: Flow control mencegah sender membanjiri buffer RECEIVER.\n\nJAWABAN: rwnd (receive window). Receiver menulis sisa ruang buffer-nya di field ini pada setiap segmen yang dikirim balik ke sender.\n\nCARA KERJA: Sender menjaga data yang belum di-ACK ≤ rwnd. Kalau rwnd = 0, sender berhenti sementara.\n\nBEDAKAN: cwnd (congestion window) untuk congestion control, dan TIDAK dikirim di header; hanya disimpan sender."
		},
		{
			"id": "ch3_08",
			"chapter": "ch3",
			"type": "short",
			"level": 2,
			"topic": "TCP Congestion Control",
			"trap": false,
			"crit_sec": 25.0,
			"prompt": "Pada TCP Tahoe, terjadi event loss (3 Duplicate ACKs) ketika cwnd = 16 MSS.\nBerapa nilai ssthresh baru dalam MSS?",
			"hint": "Setiap kali loss, ssthresh baru = cwnd / 2.",
			"unit": "MSS",
			"answers": ["8", "8.0"],
			"numeric": true,
			"tolerance": 0.01,
			"explanation": "KONSEP: Setiap kali TCP mendeteksi loss (timeout maupun 3 duplicate ACK), ssthresh diset ke SETENGAH cwnd saat itu.\n\nLANGKAH:\nssthresh baru = cwnd / 2 = 16 / 2 = 8 MSS.\n\nLANJUTAN DI TAHOE: cwnd = 1 MSS, lalu Slow Start (1, 2, 4, 8). Begitu mencapai ssthresh 8, berganti ke Congestion Avoidance (naik +1 per RTT).\n\nJEBAKAN: Menjawab 1 MSS. Itu nilai cwnd, bukan ssthresh."
		},
		{
			"id": "ch3_09",
			"chapter": "ch3",
			"type": "short",
			"level": 3,
			"topic": "TCP Reno (Fast Recovery)",
			"trap": true,
			"crit_sec": 30.0,
			"prompt": "Pada TCP Reno (Congestion Avoidance), terjadi 3 Duplicate ACKs saat cwnd = 16 MSS.\nBerapa nilai cwnd segera setelah masuk state Fast Recovery (dalam MSS)?",
			"hint": "Ingat rumus Reno: ssthresh = cwnd/2, lalu cwnd = ssthresh + 3 MSS!",
			"unit": "MSS",
			"answers": ["11", "11.0"],
			"numeric": true,
			"tolerance": 0.01,
			"explanation": "KONSEP: TCP Reno, saat menerima 3 duplicate ACK, masuk Fast Recovery dan TIDAK jatuh ke 1 MSS.\n\nLANGKAH:\n1) ssthresh = cwnd / 2 = 16 / 2 = 8 MSS.\n2) cwnd = ssthresh + 3 = 8 + 3 = 11 MSS.\n\nKENAPA +3: Tiap duplicate ACK berarti 1 segmen sudah sampai di receiver (keluar dari jaringan). 3 dup ACK = 3 segmen keluar, jadi ada ruang untuk 3 segmen lagi.\n\nBANDINGKAN TAHOE: ssthresh = 8, cwnd = 1 MSS (Slow Start).\n\nJEBAKAN: Menjawab 8 (lupa +3) atau 1 (tertukar dengan Tahoe/timeout)."
		},
		{
			"id": "ch3_10",
			"chapter": "ch3",
			"type": "short",
			"level": 3,
			"topic": "TCP Fairness",
			"trap": true,
			"crit_sec": 35.0,
			"prompt": "Link bottleneck R = 100 Mbps sudah dipakai k = 3 koneksi TCP eksisting.\nSebuah aplikasi baru membuka m = 2 koneksi TCP paralel. Berapa total Mbps yang diperoleh aplikasi baru tersebut?",
			"hint": "Rumus TCP Fairness: (m / (k + m)) * R.",
			"unit": "Mbps",
			"answers": ["40", "40.0"],
			"numeric": true,
			"tolerance": 0.01,
			"explanation": "KONSEP: TCP adil per KONEKSI. Aplikasi yang membuka banyak koneksi mendapat porsi lebih besar.\n\nLANGKAH:\n1) Total koneksi = k + m = 3 + 2 = 5.\n2) Jatah per koneksi = 100 / 5 = 20 Mbps.\n3) Aplikasi baru punya m = 2 koneksi, jadi 2 x 20 = 40 Mbps.\n\nRUMUS CEPAT: R x m / (k + m) = 100 x 2 / 5 = 40.\n\nPELAJARAN: Inilah sebabnya browser & download manager membuka banyak koneksi paralel. Mereka 'mengambil' porsi lebih dari aplikasi lain.\n\nJEBAKAN: Menjawab 20 (hanya porsi satu koneksi) atau 50 (membagi rata per aplikasi)."
		},
		{
			"id": "ch3_11",
			"chapter": "ch3",
			"type": "short",
			"level": 2,
			"topic": "TCP Fairness",
			"trap": false,
			"crit_sec": 30.0,
			"prompt": "Link bottleneck R = 60 Mbps sedang dipakai oleh k = 4 koneksi TCP eksisting.\nJika 1 koneksi TCP baru (m = 1) bergabung, berapa Mbps jatah bandwidth koneksi baru tersebut?",
			"hint": "1 koneksi baru mendapat R / (k + 1).",
			"unit": "Mbps",
			"answers": ["12", "12.0"],
			"numeric": true,
			"tolerance": 0.01,
			"explanation": "KONSEP: TCP berbagi bandwidth bottleneck sama rata per koneksi.\n\nLANGKAH:\n1) Total koneksi = k + 1 = 4 + 1 = 5.\n2) Jatah per koneksi = 60 / 5 = 12 Mbps.\n\nARTINYA: Begitu koneksi baru masuk, keempat koneksi lama juga turun dari 15 menjadi 12 Mbps.\n\nCATATAN: Ini kondisi ideal (RTT sama, semua di congestion avoidance). Di dunia nyata pembagiannya kira-kira saja."
		},

		# ==================== PILIHAN GANDA (10) ====================
		{
			"id": "ch3_12",
			"chapter": "ch3",
			"type": "mcq",
			"level": 1,
			"topic": "Demultiplexing Socket",
			"trap": false,
			"crit_sec": 18.0,
			"prompt": "UDP melakukan demultiplexing segmen ke socket tujuan berdasarkan...",
			"hint": "Bandingkan tuple UDP (2-tuple) vs TCP (4-tuple).",
			"options": [
				"2-tuple: (dest IP, dest port)",
				"2-tuple: (source IP, source port)",
				"4-tuple: (source IP, source port, dest IP, dest port)",
				"Hanya nomor sequence number"
			],
			"answer": 0,
			"explanation": "KONSEP: Demultiplexing = memilih socket mana yang menerima segmen yang datang. UDP cukup melihat ALAMAT TUJUAN.\n\nJAWABAN: 2-tuple (dest IP, dest port).\n\nAKIBATNYA: Dua pengirim berbeda yang mengirim ke port tujuan yang sama masuk ke SATU socket UDP yang sama. Aplikasi bisa tahu pengirimnya lewat recvfrom().\n\nKENAPA OPSI LAIN SALAH:\n- (source IP, source port): sumber tidak dipakai untuk memilih socket UDP.\n- 4-tuple: itu cara TCP, karena TCP punya socket per koneksi.\n- Sequence number: UDP tidak punya sequence number.\n\nTIPS: UDP = 2 (tujuan saja). TCP = 4 (sumber + tujuan)."
		},
		{
			"id": "ch3_13",
			"chapter": "ch3",
			"type": "mcq",
			"level": 2,
			"topic": "Demultiplexing Socket",
			"trap": true,
			"crit_sec": 22.0,
			"prompt": "Dua segmen TCP masuk ke server dengan source port, dest IP, dan dest port yang SAMA PERSIS, tetapi source IP-nya BERBEDA.\nKe mana kedua segmen tersebut diarahkan?",
			"hint": "TCP menggunakan 4-tuple lengkap!",
			"options": [
				"Masuk ke socket TCP yang SAMA karena dest IP dan dest port keduanya sama",
				"Masuk ke socket TCP yang BERBEDA karena 4-tuple berbeda pada source IP",
				"Salah satu segmen otomatis dibuang oleh IP layer karena port tujuan bentrok",
				"Keduanya diarahkan ke satu socket UDP karena hanya dilihat dest port-nya"
			],
			"answer": 1,
			"explanation": "KONSEP: Socket TCP diidentifikasi oleh 4-tuple: (source IP, source port, dest IP, dest port). Setiap koneksi punya socket sendiri.\n\nPENJELASAN:\nDua segmen ini sama di 3 elemen, tapi source IP-nya berbeda, sehingga 4-tuple-nya berbeda. Artinya mereka berasal dari dua koneksi berbeda dan masuk ke dua socket TCP berbeda.\n\nCONTOH NYATA: Web server port 80 melayani ribuan browser sekaligus. Semua menuju dest port 80, tapi masing-masing mendapat socket sendiri karena IP/port sumbernya berbeda.\n\nKENAPA OPSI LAIN SALAH:\n- 'Socket SAMA karena dest sama': itu cara UDP (2-tuple).\n- 'Dibuang karena bentrok': tidak ada bentrok, 4-tuple-nya unik.\n- 'Ke socket UDP': ini segmen TCP."
		},
		{
			"id": "ch3_14",
			"chapter": "ch3",
			"type": "mcq",
			"level": 3,
			"topic": "RDT Checksum",
			"trap": true,
			"crit_sec": 22.0,
			"prompt": "Mengapa mekanisme Internet Checksum bisa GAGAL mendeteksi bit error pada suatu segmen?",
			"hint": "Ingat contoh angka 5->3 dan 6->8 di tabel RDT.",
			"options": [
				"Jika terjadi 2 error yang saling meniadakan sehingga jumlah total tetap sama (mis. 5->3 dan 6->8, jumlah tetap 11)",
				"Karena checksum hanya menghitung header alamat IP pengirim, sehingga perubahan pada isi data tidak pernah terlihat",
				"Karena checksum hanya bekerja pada segmen UDP, sedangkan segmen TCP tidak pernah dihitung checksum-nya sama sekali",
				"Karena checksum tidak bisa mendeteksi 1-bit error, hanya error yang mengubah lebih dari separuh bit dalam satu word"
			],
			"answer": 0,
			"explanation": "KONSEP: Internet checksum hanya MENJUMLAHKAN semua word. Kalau dua error saling meniadakan, jumlahnya tetap sama sehingga checksum terlihat benar.\n\nCONTOH (pakai angka desimal agar mudah):\n- Asli: 5 + 6 = 11.\n- Rusak: 5 berubah jadi 3 (-2) dan 6 berubah jadi 8 (+2). Jumlah 3 + 8 = 11.\nJumlah sama, jadi error lolos tanpa terdeteksi!\n\nKENAPA OPSI LAIN SALAH:\n- 'Hanya menghitung header IP': checksum TCP/UDP mencakup header DAN data.\n- 'Hanya untuk UDP': TCP juga punya checksum.\n- 'Tidak bisa mendeteksi 1-bit error': justru 1-bit error SELALU terdeteksi, karena mengubah jumlahnya.\n\nPELAJARAN: Checksum murah tapi lemah. Link layer memakai CRC yang jauh lebih kuat."
		},
		{
			"id": "ch3_15",
			"chapter": "ch3",
			"type": "mcq",
			"level": 2,
			"topic": "RDT Protocol",
			"trap": false,
			"crit_sec": 20.0,
			"prompt": "Pada protokol rdt2.2 (NAK-free), bagaimana receiver memberi tahu sender bahwa paket terakhir yang datang mengalami kerusakan bit?",
			"hint": "Di rdt2.2 tidak ada paket NAK, hanya ACK + sequence number.",
			"options": [
				"Receiver diam saja dan membiarkan timer sender habis sehingga sender mengirim ulang sendiri",
				"Receiver mengirim ACK dengan sequence number paket terakhir yang diterima dengan benar (duplicate ACK)",
				"Receiver mengirim paket NAK berisi sequence number paket yang rusak agar dikirim ulang",
				"Receiver mengirim ulang data mentah yang rusak ke sender sebagai tanda bahwa terjadi bit error"
			],
			"answer": 1,
			"explanation": "KONSEP: rdt2.2 menghapus NAK. Sebagai gantinya, receiver mengirim ACK untuk paket TERAKHIR yang diterima dengan BENAR.\n\nCONTOH:\n1) Paket seq 0 tiba dengan benar: receiver mengirim ACK 0.\n2) Paket seq 1 tiba RUSAK: receiver mengirim ACK 0 lagi (duplicate ACK).\n3) Sender melihat ACK 0, padahal mengharapkan ACK 1. Sender tahu paket 1 bermasalah dan mengirim ulang.\n\nKENAPA OPSI LAIN SALAH:\n- 'Diam saja sampai timeout': rdt2.2 belum memakai timer (timer baru ada di rdt3.0).\n- 'Kirim NAK': rdt2.2 justru NAK-free.\n- 'Kirim ulang data rusak': tidak ada gunanya bagi sender.\n\nPENTING: Ide duplicate ACK ini nanti dipakai TCP (fast retransmit)."
		},
		{
			"id": "ch3_16",
			"chapter": "ch3",
			"type": "mcq",
			"level": 1,
			"topic": "RDT 3.0",
			"trap": false,
			"crit_sec": 20.0,
			"prompt": "Mengapa pada rdt3.0 (Stop-and-Wait) cukup menggunakan dua sequence number saja (0 dan 1)?",
			"hint": "Berapa banyak paket unACKed yang boleh berada di udara pada Stop-and-Wait?",
			"options": [
				"Karena hanya ada maksimal 1 paket unACKed yang berada di udara pada satu waktu",
				"Karena format header rdt3.0 memang tidak mendukung angka sequence lebih dari 1",
				"Karena rdt3.0 tidak memiliki countdown timer sehingga urutan cukup ditandai 0/1",
				"Karena rdt3.0 menggunakan pipelining dengan window ukuran 16 paket sekaligus"
			],
			"answer": 0,
			"explanation": "KONSEP: Pada Stop-and-Wait, sender mengirim 1 paket lalu MENUNGGU ACK sebelum mengirim paket berikutnya.\n\nPENJELASAN:\nPada satu waktu hanya ada 1 paket yang belum di-ACK. Receiver hanya perlu membedakan 'ini paket BARU' atau 'ini ULANGAN paket sebelumnya'. Untuk dua kemungkinan itu, cukup 2 nomor: 0 dan 1 (bergantian).\n\nKENAPA OPSI LAIN SALAH:\n- 'Header tidak mendukung angka > 1': bukan alasan desainnya.\n- 'Tidak punya timer': rdt3.0 justru menambahkan countdown timer.\n- 'Pipelining window 16': rdt3.0 tidak pipelined; pipelining butuh lebih banyak nomor.\n\nTIPS: Jumlah nomor urut yang dibutuhkan sebanding dengan jumlah paket yang boleh 'di udara' sekaligus."
		},
		{
			"id": "ch3_17",
			"chapter": "ch3",
			"type": "mcq",
			"level": 1,
			"topic": "Sliding Window",
			"trap": false,
			"crit_sec": 20.0,
			"prompt": "Pada mekanisme Sliding Window berukuran N, slot mana saja yang berstatus 'usable' (boleh langsung dikirim)?",
			"hint": "Perhatikan batas kanan window!",
			"options": [
				"Semua slot di luar batas kanan window yang belum pernah dikirim",
				"Hanya slot yang berada di dalam window saat ini dan belum dikirim",
				"Hanya slot yang sudah dikirim dan sudah di-ACK oleh receiver",
				"Seluruh paket dalam file sekaligus tanpa memperhatikan window"
			],
			"answer": 1,
			"explanation": "KONSEP: Sliding window membatasi berapa banyak paket yang boleh dikirim tanpa menunggu ACK (ukuran N).\n\n4 JENIS SLOT:\n1) Sudah dikirim & sudah di-ACK (di kiri window).\n2) Sudah dikirim, belum di-ACK (dalam window).\n3) USABLE: dalam window, BELUM dikirim. Boleh langsung dikirim.\n4) Di luar batas kanan window: belum boleh dikirim.\n\nKENAPA OPSI LAIN SALAH:\n- 'Di luar batas kanan': harus menunggu window bergeser.\n- 'Sudah dikirim & di-ACK': sudah selesai, tidak perlu dikirim lagi.\n- 'Seluruh file sekaligus': melanggar batas window.\n\nTIPS: Window bergeser ke kanan setiap ACK paling kiri diterima."
		},
		{
			"id": "ch3_18",
			"chapter": "ch3",
			"type": "mcq",
			"level": 2,
			"topic": "RFC 5681 ACK Rules",
			"trap": false,
			"crit_sec": 20.0,
			"prompt": "Menurut RFC 5681, jika receiver TCP menerima 1 segmen in-order dan TIDAK ada ACK lain yang sedang tertunda, aksi receiver adalah...",
			"hint": "Cek baris pertama tabel Aturan Pengiriman ACK (RFC 5681).",
			"options": [
				"Segera mengirim duplicate ACK untuk segmen in-order terakhir",
				"Delayed ACK — menunggu maksimal 500 ms untuk segmen in-order berikutnya",
				"Membuang segmen tersebut dan meminta sender melakukan retransmit",
				"Menurunkan rwnd menjadi 0 sampai buffer receiver kosong lagi"
			],
			"answer": 1,
			"explanation": "KONSEP: RFC 5681 mengatur KAPAN receiver TCP mengirim ACK. Tujuannya mengurangi jumlah ACK tanpa memperlambat sender.\n\nKASUS INI: Segmen in-order tiba dan TIDAK ada ACK lain yang tertunda.\nAksi: Delayed ACK. Tunggu sampai 500 ms. Kalau segmen berikutnya datang dalam waktu itu, cukup kirim SATU ACK kumulatif untuk keduanya.\n\n4 ATURAN RFC 5681:\n1) In-order, tidak ada ACK tertunda: Delayed ACK (tunggu ≤ 500 ms).\n2) In-order, sudah ada 1 ACK tertunda: segera kirim 1 ACK kumulatif.\n3) Out-of-order (ada gap): segera kirim duplicate ACK.\n4) Mengisi ujung bawah gap: segera kirim ACK.\n\nKENAPA OPSI LAIN SALAH: Duplicate ACK hanya untuk gap. Membuang segmen dan rwnd = 0 tidak relevan di sini."
		},
		{
			"id": "ch3_19",
			"chapter": "ch3",
			"type": "mcq",
			"level": 2,
			"topic": "RFC 5681 ACK Rules",
			"trap": false,
			"crit_sec": 20.0,
			"prompt": "Menurut RFC 5681, apa aksi TCP receiver saat menerima segmen yang mengisi UJUNG BAWAH GAP (lower end of gap)?",
			"hint": "Jangan tertukar dengan Delayed ACK!",
			"options": [
				"Menunggu 500 ms (Delayed ACK)",
				"Segera mengirim immediate ACK",
				"Membuang segmen karena dianggap duplikat",
				"Mengirim NAK ke sender"
			],
			"answer": 1,
			"explanation": "KONSEP: Saat segmen mengisi UJUNG BAWAH gap (segmen yang hilang akhirnya tiba), receiver harus SEGERA mengirim ACK.\n\nKENAPA SEGERA: Sender sedang menunggu kabar bahwa segmen yang hilang sudah sampai. ACK cepat membuat sender bisa melanjutkan pengiriman tanpa membuang waktu.\n\nCONTOH: Receiver punya segmen 1, 2, 4 (3 hilang). Segmen 3 tiba. Receiver langsung mengirim ACK yang menunjuk byte setelah segmen 4 (karena 4 juga sudah ada di buffer).\n\nKENAPA OPSI LAIN SALAH:\n- 'Delayed ACK 500 ms': hanya untuk in-order tanpa ACK tertunda.\n- 'Dibuang karena duplikat': segmen ini justru yang ditunggu.\n- 'NAK': TCP tidak memakai NAK."
		},
		{
			"id": "ch3_20",
			"chapter": "ch3",
			"type": "mcq",
			"level": 3,
			"topic": "Tahoe vs Reno",
			"trap": true,
			"crit_sec": 22.0,
			"prompt": "Apa perbedaan utama antara TCP Tahoe dan TCP Reno ketika terjadi 3 Duplicate ACKs?",
			"hint": "Cek nilai cwnd baru pada Tahoe vs Reno!",
			"options": [
				"Tahoe menurunkan cwnd ke 1 MSS (Slow Start), sedangkan Reno menurunkan cwnd ke ssthresh + 3 (Fast Recovery)",
				"Tahoe masuk Fast Recovery (cwnd = ssthresh + 3), sedangkan Reno menurunkan cwnd ke 1 MSS (Slow Start)",
				"Tahoe tidak mengubah ssthresh sama sekali, sedangkan Reno menurunkan ssthresh menjadi setengah cwnd",
				"Tidak ada perbedaan; Tahoe dan Reno sama-sama menurunkan cwnd ke 1 MSS saat menerima 3 duplicate ACK"
			],
			"answer": 0,
			"explanation": "KONSEP: Tahoe dan Reno sama-sama memotong ssthresh = cwnd/2 saat loss. Bedanya ada pada nilai cwnd setelah 3 duplicate ACK.\n\nPERBANDINGAN SAAT 3 DUP ACK:\n- Tahoe: cwnd = 1 MSS, lalu Slow Start lagi (naik dari bawah).\n- Reno: cwnd = ssthresh + 3 MSS, lalu Fast Recovery (tidak jatuh ke bawah).\n\nKENAPA RENO LEBIH 'SANTAI': 3 duplicate ACK berarti 3 segmen sesudahnya masih sampai ke receiver. Jaringan masih jalan; hanya 1 segmen yang hilang. Jadi tidak perlu reset total.\n\nCONTOH (cwnd = 16): ssthresh = 8. Tahoe: cwnd = 1. Reno: cwnd = 8 + 3 = 11.\n\nKENAPA OPSI LAIN SALAH: Opsi yang membalik Tahoe/Reno, yang bilang Tahoe tidak mengubah ssthresh, atau yang bilang keduanya sama, semuanya keliru."
		},
		{
			"id": "ch3_21",
			"chapter": "ch3",
			"type": "mcq",
			"level": 1,
			"topic": "Tahoe vs Reno",
			"trap": false,
			"crit_sec": 20.0,
			"prompt": "Ketika terjadi TIMEOUT pada TCP Reno, berapa nilai cwnd baru dan ke state mana ia masuk?",
			"hint": "Timeout diperlakukan sama pada Tahoe maupun Reno!",
			"options": [
				"cwnd = ssthresh + 3 MSS (Fast Recovery)",
				"cwnd = 1 MSS (Slow Start)",
				"cwnd tetap tidak berubah",
				"cwnd = 2 x ssthresh (Congestion Avoidance)"
			],
			"answer": 1,
			"explanation": "KONSEP: Timeout adalah tanda jaringan sangat bermasalah (tidak ada ACK sama sekali). Reaksinya paling keras, baik di Tahoe maupun Reno.\n\nLANGKAH SAAT TIMEOUT:\n1) ssthresh = cwnd / 2.\n2) cwnd = 1 MSS.\n3) Masuk state Slow Start (naik eksponensial lagi dari 1).\n\nKENAPA OPSI LAIN SALAH:\n- 'ssthresh + 3 (Fast Recovery)': itu respons Reno untuk 3 duplicate ACK, bukan timeout.\n- 'cwnd tetap': TCP pasti mengurangi laju saat terjadi loss.\n- '2 x ssthresh': malah menaikkan laju, kebalikan dari yang seharusnya.\n\nTIPS: Timeout = parah, jadi mulai dari 1. 3 dup ACK = ringan, jadi Reno cukup memotong setengah."
		},

		# ==================== MULTIPLE SELECT (6) ====================
		{
			"id": "ch3_22",
			"chapter": "ch3",
			"type": "multi",
			"level": 1,
			"topic": "TCP Demultiplexing",
			"trap": false,
			"crit_sec": 22.0,
			"prompt": "Pilih SEMUA elemen yang menjadi bagian dari 4-tuple demultiplexing socket TCP!",
			"hint": "TCP memakai 4-tuple lengkap (source & dest).",
			"options": [
				"Source IP",
				"Source Port",
				"Destination IP",
				"Destination Port",
				"Sequence Number"
			],
			"answers": [0, 1, 2, 3],
			"explanation": "KONSEP: Socket TCP unik per koneksi, diidentifikasi dengan 4 elemen.\n\nYANG BENAR:\n- Source IP: alamat pengirim.\n- Source Port: port pengirim (biasanya acak, mis. 51234).\n- Destination IP: alamat server.\n- Destination Port: port layanan (mis. 80 untuk HTTP).\n\nYANG SALAH: Sequence Number. Nomor ini untuk mengurutkan byte di DALAM satu koneksi, bukan untuk memilih socket. Nilainya juga berubah di setiap segmen.\n\nTIPS: 4-tuple = 'siapa ke siapa': (IP, port) asal + (IP, port) tujuan."
		},
		{
			"id": "ch3_23",
			"chapter": "ch3",
			"type": "multi",
			"level": 2,
			"topic": "Header TCP Anti-Jebakan",
			"trap": true,
			"crit_sec": 24.0,
			"prompt": "Pilih SEMUA pernyataan yang BENAR mengenai field rwnd dan cwnd pada TCP!",
			"hint": "Cek Checklist Anti-Jebakan: mana yang ada di header TCP?",
			"options": [
				"rwnd (receive window) dikirim di dalam header TCP",
				"cwnd (congestion window) TIDAK PERNAH dikirim di dalam header TCP",
				"cwnd hanya disimpan secara lokal oleh sender",
				"cwnd dikirim oleh receiver untuk memberi tahu sisa buffer-nya"
			],
			"answers": [0, 1, 2],
			"explanation": "KONSEP: rwnd dan cwnd sama-sama membatasi pengiriman, tapi berbeda tujuan dan tempat.\n- rwnd (receive window): Flow Control. Receiver memberi tahu sisa buffer-nya LEWAT header TCP.\n- cwnd (congestion window): Congestion Control. Sender memperkirakan kapasitas jaringan dan menyimpannya SENDIRI.\n\nCEK SATU PER SATU:\n- 'rwnd dikirim di header TCP': BENAR (field Receive Window).\n- 'cwnd tidak pernah ada di header': BENAR.\n- 'cwnd hanya disimpan lokal di sender': BENAR.\n- 'cwnd dikirim receiver untuk memberi tahu sisa buffer': SALAH. Itu definisi rwnd.\n\nRUMUS: Data yang boleh 'di udara' ≤ min(cwnd, rwnd)."
		},
		{
			"id": "ch3_24",
			"chapter": "ch3",
			"type": "multi",
			"level": 2,
			"topic": "RFC 5681 ACK Rules",
			"trap": true,
			"crit_sec": 24.0,
			"prompt": "Menurut RFC 5681, pilih SEMUA kejadian yang membuat TCP receiver SEGERA mengirim ACK (tanpa menunggu timer Delayed ACK 500 ms)!",
			"hint": "Dari 4 aturan RFC 5681, hanya 1 yang delayed — 3 lainnya segera kirim ACK!",
			"options": [
				"Segmen in-order tiba saat TIDAK ada ACK tertunda",
				"Segmen in-order tiba saat SUDAH ada 1 segmen menunggu ACK",
				"Segmen out-of-order tiba (terbentuk gap)",
				"Segmen tiba dan mengisi ujung bawah gap (lower end)"
			],
			"answers": [1, 2, 3],
			"explanation": "KONSEP: Dari 4 aturan RFC 5681, hanya SATU yang boleh menunda ACK.\n\nCEK SATU PER SATU:\n- 'In-order, tidak ada ACK tertunda': Delayed ACK (tunggu ≤ 500 ms). TIDAK dipilih.\n- 'In-order, sudah ada 1 ACK tertunda': SEGERA kirim 1 ACK kumulatif untuk keduanya.\n- 'Out-of-order (ada gap)': SEGERA kirim duplicate ACK supaya sender cepat tahu ada yang hilang.\n- 'Mengisi ujung bawah gap': SEGERA kirim ACK.\n\nTIPS: Delayed ACK hanya untuk situasi 'aman & tenang'. Begitu ada yang aneh (gap) atau sudah ada yang menunggu, langsung balas."
		},
		{
			"id": "ch3_25",
			"chapter": "ch3",
			"type": "multi",
			"level": 1,
			"topic": "Mekanisme RDT",
			"trap": false,
			"crit_sec": 24.0,
			"prompt": "Pilih SEMUA pasangan mekanisme RDT dan fungsi utamanya yang TEPAT!",
			"hint": "Cocokkan dengan tabel Mekanisme RDT di cheatsheet Ch 3.",
			"options": [
				"Checksum -> deteksi bit error",
				"Sequence Number -> deteksi paket duplikat",
				"Countdown Timer -> deteksi paket atau ACK yang hilang",
				"ACK/NAK -> mempercepat propagation delay"
			],
			"answers": [0, 1, 2],
			"explanation": "KONSEP: Protokol RDT (reliable data transfer) memakai beberapa alat, masing-masing untuk masalah tertentu.\n\nYANG BENAR:\n- Checksum: mendeteksi bit error (data rusak di jalan).\n- Sequence number: mendeteksi paket DUPLIKAT (paket yang terkirim ulang).\n- Countdown timer: mendeteksi paket/ACK yang HILANG (tidak ada balasan dalam waktu tertentu).\n\nYANG SALAH: 'ACK/NAK mempercepat propagation delay'. ACK/NAK berfungsi MEMBERI TAHU apakah paket diterima utuh atau rusak. Propagation delay tergantung jarak & medium; tidak ada protokol yang bisa mempercepatnya.\n\nTIPS: Rusak = checksum. Dobel = seq number. Hilang = timer."
		},
		{
			"id": "ch3_26",
			"chapter": "ch3",
			"type": "multi",
			"level": 2,
			"topic": "TCP Fairness",
			"trap": true,
			"crit_sec": 24.0,
			"prompt": "Pilih SEMUA pernyataan yang BENAR mengenai TCP Fairness!",
			"hint": "Cek Checklist Anti-Jebakan: TCP adil per koneksi atau per aplikasi?",
			"options": [
				"TCP bersifat adil per KONEKSI, bukan per aplikasi",
				"Satu aplikasi yang membuka m koneksi paralel mengambil porsi m/(k+m) dari bandwidth R",
				"Membuka banyak koneksi paralel memungkinkan 1 aplikasi mengambil porsi bandwidth jauh lebih besar",
				"TCP secara otomatis membatasi tiap aplikasi agar selalu mendapat bandwidth sama meski jumlah koneksinya beda"
			],
			"answers": [0, 1, 2],
			"explanation": "KONSEP: TCP berusaha adil per KONEKSI, bukan per aplikasi atau per user.\n\nCEK SATU PER SATU:\n- 'Adil per koneksi': BENAR.\n- 'Aplikasi dengan m koneksi mendapat porsi m/(k+m) dari R': BENAR. Total ada k+m koneksi yang berbagi R.\n- 'Banyak koneksi paralel = porsi lebih besar': BENAR. Inilah trik download manager & browser.\n- 'TCP otomatis membatasi tiap aplikasi agar sama': SALAH. TCP tidak tahu koneksi mana milik aplikasi mana.\n\nCONTOH: R = 100, k = 9 koneksi lain. Aplikasi A buka 1 koneksi: 10 Mbps. Aplikasi A buka 11 koneksi: 11/20 x 100 = 55 Mbps."
		},
		{
			"id": "ch3_27",
			"chapter": "ch3",
			"type": "multi",
			"level": 3,
			"topic": "Tahoe vs Reno",
			"trap": false,
			"crit_sec": 24.0,
			"prompt": "Pilih SEMUA pernyataan yang BENAR mengenai perilaku TCP Tahoe dan TCP Reno saat terjadi packet loss!",
			"hint": "Periksa ssthresh dan cwnd pada Timeout vs 3 Dup ACKs.",
			"options": [
				"Setiap kali loss, baik Tahoe maupun Reno mengatur ssthresh baru = cwnd / 2",
				"Saat Timeout, baik Tahoe maupun Reno menurunkan cwnd = 1 MSS (Slow Start)",
				"Saat 3 Duplicate ACKs, TCP Reno mengatur cwnd = ssthresh + 3 MSS",
				"Saat 3 Duplicate ACKs, TCP Tahoe mengatur cwnd = ssthresh + 3 MSS"
			],
			"answers": [0, 1, 2],
			"explanation": "KONSEP: Bandingkan respons Tahoe dan Reno untuk dua jenis loss: timeout dan 3 duplicate ACK.\n\nCEK SATU PER SATU:\n- 'Setiap loss, keduanya set ssthresh = cwnd/2': BENAR.\n- 'Saat timeout, keduanya set cwnd = 1 MSS': BENAR. Timeout dianggap parah oleh keduanya.\n- 'Saat 3 dup ACK, Reno set cwnd = ssthresh + 3': BENAR (Fast Recovery).\n- 'Saat 3 dup ACK, Tahoe set cwnd = ssthresh + 3': SALAH. Tahoe tidak punya Fast Recovery; cwnd = 1 MSS.\n\nTABEL RINGKAS:\nTimeout: Tahoe 1 | Reno 1\n3 dup ACK: Tahoe 1 | Reno ssthresh + 3"
		},

		# ==================== URUTKAN JAWABAN (5) ====================
		{
			"id": "ch3_28",
			"chapter": "ch3",
			"type": "order",
			"level": 1,
			"topic": "Internet Checksum",
			"trap": false,
			"crit_sec": 25.0,
			"prompt": "Urutkan langkah-langkah menghitung Internet Checksum dari awal hingga akhir!",
			"hint": "Jumlahkan -> wraparound carry -> invert.",
			"items": [
				"Jumlahkan semua word biner yang akan dicek",
				"Jika ada carry keluar dari MSB, lakukan wraparound (+1 ke LSB)",
				"Invert (1's complement) seluruh bit hasil penjumlahan"
			],
			"explanation": "KONSEP: Internet checksum memakai penjumlahan 1's complement.\n\nURUTAN:\n1) Jumlahkan semua word biner.\n2) Jika ada carry yang keluar dari bit paling kiri (MSB), buang carry itu lalu tambahkan +1 ke bit paling kanan (wraparound).\n3) Balik semua bit (0 jadi 1, 1 jadi 0). Hasilnya adalah checksum.\n\nCEK DI RECEIVER: Jumlahkan semua word + checksum. Kalau hasilnya semua 1 (mis. 1111), tidak ada error yang terdeteksi.\n\nTIPS INGAT: 'Jumlah, Bungkus, Balik'."
		},
		{
			"id": "ch3_29",
			"chapter": "ch3",
			"type": "order",
			"level": 2,
			"topic": "FSM TCP Reno",
			"trap": false,
			"crit_sec": 26.0,
			"prompt": "Urutkan transisi FSM TCP Reno ketika menerima 3 Duplicate ACKs dari state Congestion Avoidance!",
			"hint": "Hitung ssthresh -> atur cwnd baru -> retransmit & masuk Fast Recovery.",
			"items": [
				"Set ssthresh = cwnd / 2",
				"Set cwnd = ssthresh + 3 MSS",
				"Retransmit segmen yang hilang & masuk state Fast Recovery"
			],
			"explanation": "KONSEP: Reaksi TCP Reno terhadap 3 duplicate ACK disebut fast retransmit + fast recovery.\n\nURUTAN:\n1) ssthresh = cwnd / 2: catat batas baru yang lebih aman.\n2) cwnd = ssthresh + 3 MSS: +3 karena 3 dup ACK membuktikan 3 segmen sudah keluar dari jaringan.\n3) Retransmit segmen yang hilang SEKARANG (tanpa menunggu timeout), lalu masuk Fast Recovery.\n\nCONTOH (cwnd = 20): ssthresh = 10, cwnd = 13, kirim ulang segmen hilang.\n\nSETELAHNYA: Saat ACK baru tiba, cwnd = ssthresh, lalu kembali ke Congestion Avoidance (naik linear)."
		},
		{
			"id": "ch3_30",
			"chapter": "ch3",
			"type": "order",
			"level": 2,
			"topic": "TCP Timeout Calculation",
			"trap": false,
			"crit_sec": 25.0,
			"prompt": "Urutkan langkah menghitung batas waktu retransmission timer TCP (RFC 6298) ketika SampleRTT baru diperoleh!",
			"hint": "Update rata-rata & deviasi dulu sebelum menghitung TimeoutInterval.",
			"items": [
				"Ukur SampleRTT dari segmen yang baru di-ACK",
				"Hitung EstimatedRTT baru dengan alpha = 0,125",
				"Hitung DevRTT baru dengan beta = 0,25",
				"Hitung TimeoutInterval = EstimatedRTT + 4 x DevRTT"
			],
			"explanation": "KONSEP: TCP menghitung timeout secara adaptif mengikuti RTT jaringan (RFC 6298).\n\nURUTAN:\n1) Ukur SampleRTT: waktu dari segmen dikirim sampai ACK-nya datang.\n2) EstimatedRTT = (1 - 0,125) x EstimatedRTT_lama + 0,125 x SampleRTT. Ini rata-rata yang halus.\n3) DevRTT = (1 - 0,25) x DevRTT_lama + 0,25 x |SampleRTT - EstimatedRTT_lama|. Ini ukuran seberapa 'goyang' RTT.\n4) TimeoutInterval = EstimatedRTT + 4 x DevRTT.\n\nKENAPA URUTANNYA BEGITU: Langkah 2 & 3 butuh SampleRTT, dan langkah 4 butuh hasil langkah 2 & 3.\n\nKENAPA +4 x DevRTT: Sebagai margin aman. Kalau RTT sering berubah, timeout dibuat lebih panjang agar tidak terjadi premature timeout."
		},
		{
			"id": "ch3_31",
			"chapter": "ch3",
			"type": "order",
			"level": 3,
			"topic": "Premature Timeout (RDT)",
			"trap": false,
			"crit_sec": 26.0,
			"prompt": "Urutkan kejadian saat terjadi PREMATURE TIMEOUT pada protokol RDT (rdt3.0)!",
			"hint": "Timer habis terlalu cepat -> kirim ulang -> receiver menyaring duplikat.",
			"items": [
				"Paket/ACK mengalami delay lebih lama dari durasi countdown timer",
				"Countdown timer habis (premature timeout) sehingga sender mengirim paket duplikat",
				"Receiver mendeteksi paket duplikat menggunakan Sequence Number",
				"Receiver membuang data duplikat dan tetap mengirim ACK untuk paket tersebut"
			],
			"explanation": "KONSEP: Premature timeout = timer sender habis padahal paket/ACK sebenarnya tidak hilang, hanya TERLAMBAT.\n\nURUTAN KEJADIAN:\n1) Paket atau ACK tertunda lebih lama dari durasi timer.\n2) Timer habis, sehingga sender mengira paket hilang dan mengirim DUPLIKAT.\n3) Duplikat tiba di receiver. Sequence number-nya sama dengan paket yang sudah diterima, jadi receiver tahu ini duplikat.\n4) Receiver MEMBUANG data duplikat (tidak diberikan dua kali ke aplikasi) tapi TETAP mengirim ACK, supaya sender berhenti mengirim ulang.\n\nKENAPA TETAP KIRIM ACK: Kalau receiver diam, sender akan timeout lagi dan terus mengirim ulang.\n\nPELAJARAN: Inilah alasan sequence number wajib ada di rdt3.0."
		},
		{
			"id": "ch3_32",
			"chapter": "ch3",
			"type": "order",
			"level": 3,
			"topic": "RFC 5681 Scenario",
			"trap": false,
			"crit_sec": 28.0,
			"prompt": "Urutkan kronologi respons receiver TCP (RFC 5681) saat menerima urutan segmen: Segmen 1 -> Segmen 2 -> Segmen 4 -> Segmen 3!",
			"hint": "Cocokkan masing-masing dengan 4 aturan RFC 5681.",
			"items": [
				"Segmen 1 (in-order, tidak ada ACK tertunda) -> Delayed ACK (tunggu maks 500 ms)",
				"Segmen 2 (in-order, ada 1 ACK tertunda) -> Segera kirim 1 cumulative ACK untuk 1 & 2",
				"Segmen 4 (out-of-order, gap di segmen 3) -> Segera kirim duplicate ACK untuk segmen 3",
				"Segmen 3 (mengisi ujung bawah gap) -> Segera kirim immediate ACK"
			],
			"explanation": "KONSEP: Skenario ini memakai keempat aturan ACK RFC 5681 secara berurutan.\n\nURUTAN:\n1) Segmen 1 tiba (in-order, tidak ada ACK tertunda): Delayed ACK. Tunggu ≤ 500 ms, siapa tahu segmen 2 segera datang.\n2) Segmen 2 tiba (in-order, sudah ada 1 ACK tertunda): SEGERA kirim 1 ACK kumulatif untuk segmen 1 & 2.\n3) Segmen 4 tiba (out-of-order, segmen 3 hilang): SEGERA kirim duplicate ACK yang masih meminta segmen 3.\n4) Segmen 3 tiba (mengisi ujung bawah gap): SEGERA kirim ACK, yang sekaligus mengakui segmen 4 (sudah di buffer).\n\nTIPS: Satu-satunya yang menunggu adalah kondisi pertama. Semua kejadian lain dibalas langsung."
		}
	]

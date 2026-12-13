class_name QuestionsCh1
extends RefCounted

# Chapter 1: Network Core, Delay, Throughput, Protocol Stack & Security (30 Soal)
# Tipe: mcq (10), multi (6), order (4), short (10)

static func get_questions() -> Array:
	return [
		# ==================== ISIAN SINGKAT (10) ====================
		{
			"id": "ch1_01",
			"chapter": "ch1",
			"type": "short",
			"level": 1,
			"topic": "Transmission Delay",
			"trap": true,
			"crit_sec": 35.0,
			"prompt": "Paket berukuran 1.500 byte dikirim melewati link berkecepatan 12 Mbps.\nHitung transmission delay (d_trans) dalam satuan ms!",
			"hint": "Ingat: 1 byte = 8 bits, 1 Mbps = 10^6 bps, 1 s = 1000 ms.",
			"unit": "ms",
			"answers": ["1", "1.0"],
			"numeric": true,
			"tolerance": 0.01,
			"explanation": "KONSEP: Transmission delay (d_trans) = waktu untuk 'mendorong' SELURUH bit paket ke kabel. Rumusnya d_trans = L / R (L = ukuran paket dalam bit, R = kecepatan link dalam bit/detik).\n\nLANGKAH:\n1) Ubah byte ke bit: L = 1.500 byte x 8 = 12.000 bit.\n2) Ubah Mbps ke bps: R = 12 Mbps = 12 x 10^6 = 12.000.000 bps.\n3) d_trans = 12.000 / 12.000.000 = 0,001 detik.\n4) Ubah ke ms: 0,001 s x 1000 = 1 ms.\n\nJEBAKAN: Kalau lupa dikali 8, hasilnya 0,125 ms. Kalau lupa ubah ke ms, hasilnya 0,001.\n\nTIPS INGAT: d_trans tergantung ukuran paket & lebar 'pintu' link, BUKAN jarak."
		},
		{
			"id": "ch1_02",
			"chapter": "ch1",
			"type": "short",
			"level": 1,
			"topic": "Propagation Delay",
			"trap": false,
			"crit_sec": 35.0,
			"prompt": "Dua router terpisah jarak 2.000 km dengan kecepatan rambat sinyal s = 2 x 10^8 m/s.\nBerapa propagation delay (d_prop) dalam ms?",
			"hint": "Konversi km ke meter terlebih dahulu (1 km = 10^3 m).",
			"unit": "ms",
			"answers": ["10", "10.0"],
			"numeric": true,
			"tolerance": 0.01,
			"explanation": "KONSEP: Propagation delay (d_prop) = waktu yang dibutuhkan SATU bit untuk merambat dari ujung ke ujung kabel. Rumusnya d_prop = d / s (d = jarak dalam meter, s = kecepatan rambat sinyal dalam m/s).\n\nLANGKAH:\n1) Ubah km ke meter: d = 2.000 km = 2.000 x 1.000 = 2 x 10^6 m.\n2) d_prop = (2 x 10^6) / (2 x 10^8) = 10^-2 = 0,01 detik.\n3) Ubah ke ms: 0,01 x 1000 = 10 ms.\n\nBEDAKAN: d_prop TIDAK tergantung ukuran paket atau bandwidth. Link 1 Gbps dan 1 Mbps sepanjang 2.000 km punya d_prop yang sama.\n\nTIPS INGAT: 'Prop' = perjalanan. Makin jauh, makin lama."
		},
		{
			"id": "ch1_03",
			"chapter": "ch1",
			"type": "short",
			"level": 2,
			"topic": "Store-and-Forward",
			"trap": false,
			"crit_sec": 35.0,
			"prompt": "Paket berukuran L = 10 kbit melewati 2 link seri (1 router di tengah) dengan R1 = 2 Mbps dan R2 = 5 Mbps.\nBerapa total transmission delay (store-and-forward) dalam ms?",
			"hint": "Rumus store-and-forward: sum(L / R_i).",
			"unit": "ms",
			"answers": ["7", "7.0"],
			"numeric": true,
			"tolerance": 0.01,
			"explanation": "KONSEP: Store-and-forward = router harus menerima SELURUH paket dulu sebelum mulai meneruskannya. Jadi paket 'ditransmisikan ulang' di setiap link, dan d_trans tiap link DIJUMLAHKAN.\n\nLANGKAH:\n1) L = 10 kbit = 10.000 bit.\n2) Link 1: 10.000 / 2.000.000 = 0,005 s = 5 ms.\n3) Router menunggu paket utuh, lalu mengirim ke Link 2.\n4) Link 2: 10.000 / 5.000.000 = 0,002 s = 2 ms.\n5) Total d_trans = 5 + 2 = 7 ms.\n\nRUMUS UMUM: Total = jumlah dari L / R_i untuk semua link.\n\nBEDAKAN dengan soal throughput/pipelining: kalau file dipecah jadi banyak paket yang mengalir bersamaan, yang menentukan adalah link paling lambat (min), bukan jumlah."
		},
		{
			"id": "ch1_04",
			"chapter": "ch1",
			"type": "short",
			"level": 2,
			"topic": "Traffic Intensity",
			"trap": false,
			"crit_sec": 35.0,
			"prompt": "Ukuran paket L = 8.000 bits, arrival rate a = 500 packets/s, dan link rate R = 5 Mbps.\nBerapa nilai Traffic Intensity (I)?",
			"hint": "Gunakan rumus I = (L * a) / R.",
			"unit": "(rasio)",
			"answers": ["0.8", "0.80"],
			"numeric": true,
			"tolerance": 0.01,
			"explanation": "KONSEP: Traffic Intensity I = (L x a) / R mengukur seberapa 'penuh' sebuah link.\n- L x a = jumlah bit yang DATANG per detik.\n- R = jumlah bit yang bisa DIKIRIM per detik.\n\nLANGKAH:\n1) Bit datang per detik = 8.000 bit x 500 paket/s = 4.000.000 bps.\n2) R = 5 Mbps = 5.000.000 bps.\n3) I = 4.000.000 / 5.000.000 = 0,8.\n\nARTINYA: Link sibuk 80% dari waktunya. Karena I < 1, antrean masih stabil, tapi queuing delay sudah mulai terasa (makin dekat ke 1, makin parah).\n\nTIPS INGAT: I < 1 aman, I mendekati 1 delay meledak, I > 1 antrean tumbuh tanpa batas."
		},
		{
			"id": "ch1_05",
			"chapter": "ch1",
			"type": "short",
			"level": 1,
			"topic": "Throughput Seri",
			"trap": false,
			"crit_sec": 25.0,
			"prompt": "Sebuah jalur seri terdiri dari 3 link: R1 = 100 Mbps, R2 = 25 Mbps, dan R3 = 50 Mbps.\nBerapa throughput end-to-end jalur tersebut dalam Mbps?",
			"hint": "Throughput seri selalu dibatasi oleh bottleneck link.",
			"unit": "Mbps",
			"answers": ["25", "25.0"],
			"numeric": true,
			"tolerance": 0.01,
			"explanation": "KONSEP: Pada jalur seri, throughput end-to-end dibatasi oleh link PALING LAMBAT (bottleneck). Data tidak bisa mengalir lebih cepat dari 'pipa' tersempitnya.\n\nLANGKAH:\nThroughput = min(R1, R2, R3) = min(100, 25, 50) = 25 Mbps.\n\nANALOGI: Air dari pipa besar (100) masuk ke pipa kecil (25), lalu ke pipa sedang (50). Yang keluar di ujung tetap hanya sebanyak yang lolos dari pipa kecil = 25.\n\nJEBAKAN: Throughput BUKAN rata-rata (58,3) dan BUKAN jumlah (175)."
		},
		{
			"id": "ch1_06",
			"chapter": "ch1",
			"type": "short",
			"level": 3,
			"topic": "Throughput Shared Core",
			"trap": false,
			"crit_sec": 35.0,
			"prompt": "Ada N = 10 pasang client-server berbagi core link R = 150 Mbps.\nLink server R_s = 40 Mbps dan link client R_c = 20 Mbps.\nBerapa throughput per pasang dalam Mbps?",
			"hint": "Rumus: min(R_s, R_c, R / N).",
			"unit": "Mbps",
			"answers": ["15", "15.0"],
			"numeric": true,
			"tolerance": 0.01,
			"explanation": "KONSEP: Throughput per pasang dibatasi link paling lambat yang DILEWATI pasangan itu. Tapi hati-hati: hanya link yang DIBAGI yang perlu dibagi jumlah pengguna.\n\nLANGKAH:\n1) Link server R_s = 40 Mbps: milik sendiri tiap server (tidak dibagi).\n2) Link client R_c = 20 Mbps: milik sendiri tiap client (tidak dibagi).\n3) Core link R = 150 Mbps: DIPAKAI BERSAMA oleh 10 pasang, jadi jatah tiap pasang = 150 / 10 = 15 Mbps.\n4) Throughput = min(R_s, R_c, R/N) = min(40, 20, 15) = 15 Mbps.\n\nJEBAKAN: Menjawab 20 Mbps (lupa membagi core link), atau membagi semua link dengan 10.\n\nTIPS: Tanya diri sendiri: 'Link ini dipakai sendiri atau rame-rame?' Hanya yang rame-rame yang dibagi N."
		},
		{
			"id": "ch1_07",
			"chapter": "ch1",
			"type": "short",
			"level": 3,
			"topic": "Pipelined File Transfer",
			"trap": true,
			"crit_sec": 35.0,
			"prompt": "File berukuran 5 MB (5 x 10^6 bytes) dipecah jadi paket kecil dan dikirim pipelined lewat link seri R1 = 20 Mbps & R2 = 10 Mbps (d_prop diabaikan).\nPerkiraan waktu transfer dalam detik adalah...",
			"hint": "Jangan lupa kali 8 dari byte ke bit! Rumus ~ F / R_min.",
			"unit": "detik",
			"answers": ["4", "4.0"],
			"numeric": true,
			"tolerance": 0.01,
			"explanation": "KONSEP: Kalau file besar dipecah jadi banyak paket kecil dan dikirim beruntun (pipelining), semua link bekerja BERSAMAAN. Waktu total ditentukan link paling lambat (bottleneck), bukan jumlah semua link.\n\nLANGKAH:\n1) Ubah ke bit: F = 5 x 10^6 byte x 8 = 40 x 10^6 bit.\n2) Bottleneck = min(20, 10) = 10 Mbps = 10 x 10^6 bps.\n3) Waktu = F / R_min = (40 x 10^6) / (10 x 10^6) = 4 detik.\n\nKENAPA TIDAK DIJUMLAHKAN? Saat paket ke-2 masih di Link 1, paket ke-1 sudah di Link 2. Kedua link sibuk bersamaan, jadi waktunya tidak bertumpuk. Penjumlahan hanya berlaku untuk SATU paket store-and-forward.\n\nJEBAKAN: Menjawab 6 detik (40/20 + 40/10) atau 0,5 detik (lupa dikali 8)."
		},
		{
			"id": "ch1_08",
			"chapter": "ch1",
			"type": "short",
			"level": 2,
			"topic": "Circuit Switching",
			"trap": true,
			"crit_sec": 30.0,
			"prompt": "Link circuit switching (FDM/TDM) berkapasitas R = 10 Mbps, tiap user butuh bandwidth tetap R_user = 1,5 Mbps.\nBerapa jumlah maksimal user yang bisa didukung?",
			"hint": "Sisa bandwidth tidak bisa dipakai setengah-setengah (gunakan floor).",
			"unit": "user",
			"answers": ["6"],
			"numeric": true,
			"tolerance": 0.001,
			"explanation": "KONSEP: Circuit switching (FDM/TDM) MEMESAN bandwidth tetap untuk tiap user sejak awal, dipakai atau tidak. Jadi tiap user butuh 'jatah utuh'.\n\nLANGKAH:\n1) 10 / 1,5 = 6,67.\n2) Bulatkan KE BAWAH (floor) = 6 user.\n3) Cek: 6 x 1,5 = 9 Mbps terpakai, sisa 1 Mbps. Sisa ini tidak cukup untuk user ke-7 yang butuh 1,5 Mbps utuh.\n\nJEBAKAN: Jangan dibulatkan ke atas jadi 7. Di circuit switching tidak ada 'jatah setengah'.\n\nBANDINGKAN: Packet switching bisa melayani lebih banyak user karena user yang sedang idle tidak memakai bandwidth (statistical multiplexing)."
		},
		{
			"id": "ch1_09",
			"chapter": "ch1",
			"type": "short",
			"level": 2,
			"topic": "Analogi Karavan Mobil",
			"trap": true,
			"crit_sec": 35.0,
			"prompt": "Karavan berisi 10 mobil melewati gerbang tol dengan waktu layanan 12 detik/mobil.\nJika stopwatch mulai saat 'once the first car leaves the first tollbooth', berapa detik total waktu layanan sisa mobil yang dihitung?",
			"hint": "Cek jebakan karavan: mobil pertama sudah keluar gerbang tol!",
			"unit": "detik",
			"answers": ["108"],
			"numeric": true,
			"tolerance": 0.01,
			"explanation": "KONSEP: Analogi karavan dari buku Kurose: mobil = bit, gerbang tol = router, waktu layanan per mobil = waktu transmisi per bit.\n\nLANGKAH:\n1) Stopwatch mulai SETELAH mobil pertama keluar dari gerbang.\n2) Mobil pertama sudah selesai dilayani, jadi tidak dihitung lagi.\n3) Sisa mobil = 10 - 1 = 9 mobil.\n4) Waktu layanan sisa = 9 x 12 = 108 detik.\n\nJEBAKAN: Menghitung 10 x 12 = 120 detik. Baca baik-baik kapan stopwatch mulai.\n\nTIPS: Di soal analogi, selalu tandai titik awal dan titik akhir waktu yang ditanya sebelum menghitung."
		},
		{
			"id": "ch1_10",
			"chapter": "ch1",
			"type": "short",
			"level": 1,
			"topic": "Konversi Satuan",
			"trap": true,
			"crit_sec": 20.0,
			"prompt": "Sebuah paket memiliki ukuran 250 byte.\nJika dikonversi ke dalam bit (L), berapa nilainya?",
			"hint": "1 byte = 8 bits.",
			"unit": "bits",
			"answers": ["2000"],
			"numeric": true,
			"tolerance": 0.01,
			"explanation": "KONSEP: Ukuran data di Jarkom hampir selalu dihitung dalam BIT, karena kecepatan link (bps) juga dalam bit per detik.\n\nLANGKAH:\n1) 1 byte = 8 bit.\n2) L = 250 byte x 8 = 2.000 bit.\n\nKENAPA PENTING: Hampir semua soal delay & throughput dimulai dari langkah ini. Lupa mengalikan 8 = jawaban meleset 8 kali lipat.\n\nTIPS INGAT: Huruf kecil 'b' = bit, huruf besar 'B' = Byte. 1 B = 8 b."
		},

		# ==================== PILIHAN GANDA (10) ====================
		{
			"id": "ch1_11",
			"chapter": "ch1",
			"type": "mcq",
			"level": 2,
			"topic": "Queuing Delay",
			"trap": false,
			"crit_sec": 18.0,
			"prompt": "Pada grafik Queuing Delay terhadap Traffic Intensity (I = La/R), apa yang terjadi ketika nilai I mendekati 1 (I -> 1)?",
			"hint": "Ingat bentuk asimtot vertikal grafik queuing delay.",
			"options": [
				"Average queuing delay turun mendekati 0 karena link penuh terus",
				"Average queuing delay melonjak tak terhingga (-> tak hingga)",
				"Antrean menjadi stabil, selalu berisi tepat 1 paket saja",
				"Link otomatis beralih ke circuit switching agar antrean hilang"
			],
			"answer": 1,
			"explanation": "KONSEP: Grafik queuing delay terhadap traffic intensity (I = La/R) melengkung tajam ke atas saat I mendekati 1.\n\nPENJELASAN:\n- I kecil (mis. 0,1): paket jarang datang, antrean hampir selalu kosong, delay hampir 0.\n- I mendekati 1: link hampir selalu sibuk. Sedikit saja lonjakan kedatangan langsung membuat antrean menumpuk, jadi rata-rata delay melonjak menuju tak hingga (asimtot di I = 1).\n\nKENAPA OPSI LAIN SALAH:\n- 'Delay turun ke 0': terbalik, link penuh berarti antrean panjang.\n- 'Antrean stabil 1 paket': tidak ada mekanisme yang menjaga antrean tepat 1.\n- 'Beralih ke circuit switching': router tidak berganti mode switching.\n\nTIPS INGAT: Seperti jalan tol yang hampir penuh: tambah sedikit mobil saja, macetnya langsung parah."
		},
		{
			"id": "ch1_12",
			"chapter": "ch1",
			"type": "mcq",
			"level": 2,
			"topic": "Queuing Delay",
			"trap": false,
			"crit_sec": 18.0,
			"prompt": "Apa yang terjadi pada antrean router ketika Traffic Intensity I > 1?",
			"hint": "Bandingkan laju kedatangan bit (L*a) dengan kapasitas link (R).",
			"options": [
				"Antrean tetap stabil dengan delay kecil karena link selalu sibuk mengirim paket",
				"Paket datang lebih cepat dari kapasitas link sehingga antrean tumbuh tanpa batas",
				"Transmission delay menjadi 0 karena paket dikirim bersamaan dalam satu burst",
				"Propagation delay meningkat dua kali lipat karena kabel menjadi lebih padat"
			],
			"answer": 1,
			"explanation": "KONSEP: I > 1 berarti bit yang DATANG per detik lebih banyak daripada bit yang bisa DIKIRIM per detik.\n\nPENJELASAN:\nSetiap detik ada kelebihan bit yang tidak sempat dikirim, sehingga menumpuk di antrean. Karena kelebihan ini terus terjadi, antrean tumbuh tanpa batas. Di dunia nyata buffer router terbatas, jadi akhirnya paket dibuang (packet loss).\n\nKENAPA OPSI LAIN SALAH:\n- 'Stabil dengan delay kecil': justru sebaliknya.\n- 'd_trans jadi 0': d_trans = L/R, tidak terpengaruh jumlah antrean.\n- 'd_prop berlipat': d_prop = d/s, hanya tergantung jarak & medium.\n\nTIPS: Desain sistem selalu usahakan I < 1."
		},
		{
			"id": "ch1_13",
			"chapter": "ch1",
			"type": "mcq",
			"level": 2,
			"topic": "Circuit vs Packet Switching",
			"trap": false,
			"crit_sec": 20.0,
			"prompt": "Mengapa Packet Switching jauh lebih efisien daripada Circuit Switching untuk trafik internet yang bersifat 'bursty'?",
			"hint": "Ingat konsep Statistical Multiplexing.",
			"options": [
				"Karena Packet Switching mereservasi bandwidth tetap untuk tiap user meski user tersebut sedang idle",
				"Karena Packet Switching berbagi link secara on-demand dan probabilitas semua user aktif bersamaan sangat kecil",
				"Karena Packet Switching tidak membutuhkan router maupun switch di tengah jaringan sama sekali",
				"Karena Packet Switching menghilangkan propagation delay sepenuhnya pada setiap link yang dilewati"
			],
			"answer": 1,
			"explanation": "KONSEP: Trafik internet bersifat 'bursty': user aktif sebentar (buka halaman), lalu diam lama (membaca).\n\nKENAPA PACKET SWITCHING LEBIH EFISIEN:\n- Bandwidth dipakai sesuai kebutuhan (on-demand). User yang diam tidak memakan jatah.\n- Peluang SEMUA user aktif bersamaan sangat kecil, sehingga link yang sama bisa melayani jauh lebih banyak user. Ini disebut statistical multiplexing.\n\nKENAPA OPSI LAIN SALAH:\n- 'Mereservasi bandwidth tetap': itu ciri CIRCUIT switching, dan justru itu sumber pemborosannya.\n- 'Tidak butuh router': packet switching tetap butuh router.\n- 'Menghilangkan d_prop': d_prop selalu ada karena sinyal butuh waktu merambat.\n\nCONTOH KLASIK: Link 1 Mbps, tiap user butuh 100 kbps saat aktif dan aktif 10% waktu. Circuit switching: 10 user. Packet switching: bisa ~35 user dengan peluang macet sangat kecil."
		},
		{
			"id": "ch1_14",
			"chapter": "ch1",
			"type": "mcq",
			"level": 1,
			"topic": "Protocol Stack",
			"trap": false,
			"crit_sec": 18.0,
			"prompt": "Berapa layer Internet Protocol Stack yang dijalankan oleh sebuah Router biasa (bukan end system)?",
			"hint": "Bandingkan Host (End System) vs Router.",
			"options": [
				"5 layer penuh (Application sampai Physical)",
				"4 layer terbawah (Transport sampai Physical)",
				"3 layer terbawah (Network, Link, Physical)",
				"2 layer teratas (Application dan Transport)"
			],
			"answer": 2,
			"explanation": "KONSEP: Host (laptop, server) menjalankan 5 layer penuh. Router hanya perlu tahu ke mana paket dikirim, jadi cukup sampai Network layer.\n\nJAWABAN: 3 layer terbawah: Network, Link, Physical.\n- Physical: menerima sinyal bit dari kabel/udara.\n- Link: membaca frame (Ethernet/Wi-Fi).\n- Network: membaca alamat IP tujuan, lalu memilih rute.\n\nKENAPA OPSI LAIN SALAH:\n- 5 layer: router tidak menjalankan aplikasi (HTTP, DNS) untuk paket yang lewat.\n- 4 layer: router tidak membuka segmen TCP/UDP; itu urusan host.\n- 2 layer teratas: justru itu yang TIDAK dimiliki router.\n\nTIPS INGAT: Router = 'tukang pos', cukup baca alamat di amplop (IP), tidak membuka isi surat."
		},
		{
			"id": "ch1_15",
			"chapter": "ch1",
			"type": "mcq",
			"level": 1,
			"topic": "Network Security",
			"trap": false,
			"crit_sec": 18.0,
			"prompt": "Seorang penyerang secara pasif hanya menyalin dan mengintip paket yang melintas di jaringan Wi-Fi tanpa mengubah isinya. Serangan ini disebut...",
			"hint": "Kata kuncinya: pasif, hanya menyalin/mengintip.",
			"options": [
				"IP Spoofing",
				"Packet Sniffing",
				"Man-in-the-Middle (MITM)",
				"Bandwidth-Flooding DDoS"
			],
			"answer": 1,
			"explanation": "KONSEP: Packet sniffing = penyerang PASIF yang hanya menyalin/merekam paket yang lewat, tanpa mengubah apa pun. Sering terjadi di jaringan broadcast seperti Wi-Fi publik.\n\nKENAPA OPSI LAIN SALAH:\n- IP Spoofing: memalsukan alamat pengirim (aktif mengirim paket).\n- MITM: aktif di tengah jalur dan bisa mengubah pesan.\n- DDoS: aktif membanjiri target dengan trafik.\n\nKATA KUNCI: 'pasif', 'hanya mengintip', 'tanpa mengubah' = sniffing.\n\nPERTAHANAN: enkripsi (HTTPS, VPN), supaya yang disadap hanya data acak."
		},
		{
			"id": "ch1_16",
			"chapter": "ch1",
			"type": "mcq",
			"level": 1,
			"topic": "Network Security",
			"trap": false,
			"crit_sec": 18.0,
			"prompt": "Teknik menyuntikkan paket ke jaringan dengan alamat IP pengirim palsu disebut...",
			"hint": "Memalsukan identitas alamat IP sumber.",
			"options": [
				"Packet Sniffing",
				"IP Spoofing",
				"Statistical Multiplexing",
				"Store-and-Forward"
			],
			"answer": 1,
			"explanation": "KONSEP: IP Spoofing = mengirim paket dengan alamat IP SUMBER palsu, sehingga penerima mengira paket datang dari pihak lain.\n\nKENAPA OPSI LAIN SALAH:\n- Packet Sniffing: hanya mengintip, tidak mengirim paket palsu.\n- Statistical Multiplexing: teknik berbagi link di packet switching, bukan serangan.\n- Store-and-Forward: cara kerja router, bukan serangan.\n\nKATA KUNCI: 'alamat pengirim palsu' / 'menyamar' = spoofing.\n\nKEGUNAAN BAGI PENYERANG: menyembunyikan identitas, atau menyamar sebagai host tepercaya."
		},
		{
			"id": "ch1_17",
			"chapter": "ch1",
			"type": "mcq",
			"level": 2,
			"topic": "Network Security",
			"trap": false,
			"crit_sec": 18.0,
			"prompt": "Penyerang berada secara aktif di tengah komunikasi antara client dan server untuk menyadap sekaligus memodifikasi pesan. Serangan ini disebut...",
			"hint": "Aktif berada di tengah jalur komunikasi.",
			"options": [
				"Packet Sniffing (penyadapan)",
				"IP Spoofing (pemalsuan alamat)",
				"Man-in-the-Middle (MITM)",
				"DNS Caching (cache resolver)"
			],
			"answer": 2,
			"explanation": "KONSEP: Man-in-the-Middle (MITM) = penyerang menempatkan diri DI TENGAH jalur komunikasi. Client dan server mengira mereka berbicara langsung, padahal semua lewat penyerang.\n\nKEMAMPUAN MITM: menyadap, menyisipkan, dan MENGUBAH pesan.\n\nKENAPA OPSI LAIN SALAH:\n- Packet Sniffing: hanya pasif mengintip, tidak memodifikasi.\n- IP Spoofing: memalsukan alamat sumber, tapi tidak harus berada di tengah jalur.\n- DNS Caching: mekanisme penyimpanan hasil DNS, bukan serangan.\n\nKATA KUNCI: 'di tengah' + 'mengubah pesan' = MITM.\n\nPERTAHANAN: enkripsi & autentikasi (TLS dengan sertifikat yang valid)."
		},
		{
			"id": "ch1_18",
			"chapter": "ch1",
			"type": "mcq",
			"level": 2,
			"topic": "Network Security",
			"trap": false,
			"crit_sec": 18.0,
			"prompt": "Serangan yang menggunakan banyak host terinfeksi (botnet) untuk membanjiri access link target agar layanan lumpuh disebut...",
			"hint": "Distributed Denial of Service.",
			"options": [
				"Bandwidth-Flooding DDoS",
				"Packet Sniffing (penyadapan)",
				"Circuit Switching (reservasi)",
				"Conditional GET (cek cache)"
			],
			"answer": 0,
			"explanation": "KONSEP: DDoS (Distributed Denial of Service) jenis bandwidth flooding = banyak komputer (botnet) mengirim trafik sampah serentak ke target sampai access link-nya penuh, sehingga user asli tidak bisa masuk.\n\nKENAPA 'DISTRIBUTED': serangan datang dari ribuan host berbeda, jadi sulit diblokir hanya dengan memblokir satu alamat IP.\n\nKENAPA OPSI LAIN SALAH:\n- Packet Sniffing: pasif, tidak membanjiri.\n- Circuit Switching: teknik switching, bukan serangan.\n- Conditional GET: fitur cache HTTP, bukan serangan.\n\nKATA KUNCI: 'botnet', 'membanjiri', 'layanan lumpuh' = DDoS."
		},
		{
			"id": "ch1_19",
			"chapter": "ch1",
			"type": "mcq",
			"level": 2,
			"topic": "Upgrade Link",
			"trap": true,
			"crit_sec": 20.0,
			"prompt": "Jika kecepatan (bandwidth R) sebuah link digandakan menjadi 2x lipat, dampak yang tepat terhadap delay adalah...",
			"hint": "Cek Checklist Anti-Jebakan: mana yang bergantung pada R?",
			"options": [
				"d_trans dan d_prop keduanya terpotong setengah",
				"Hanya d_trans yang terpotong setengah, sedangkan d_prop tetap",
				"Hanya d_prop yang terpotong setengah, sedangkan d_trans tetap",
				"d_trans menjadi dua kali lebih besar"
			],
			"answer": 1,
			"explanation": "KONSEP: Dua delay ini punya rumus berbeda:\n- d_trans = L / R (tergantung bandwidth R).\n- d_prop = d / s (tergantung jarak d dan kecepatan rambat s).\n\nPENJELASAN:\nMenggandakan R membuat d_trans = L / (2R), yaitu setengahnya. Tetapi d_prop tidak memuat R sama sekali, jadi tetap. Sinyal listrik/cahaya tidak merambat lebih cepat hanya karena link-nya lebih lebar.\n\nKENAPA OPSI LAIN SALAH:\n- 'Keduanya setengah': d_prop tidak bergantung R.\n- 'Hanya d_prop setengah': terbalik.\n- 'd_trans dua kali lebih besar': R di penyebut, jadi R naik maka d_trans turun.\n\nANALOGI: Menambah lajur tol (R) membuat lebih banyak mobil masuk sekaligus, tapi kecepatan mobil di jalan (s) dan panjang jalan (d) tetap sama."
		},
		{
			"id": "ch1_20",
			"chapter": "ch1",
			"type": "mcq",
			"level": 2,
			"topic": "Upgrade Link",
			"trap": true,
			"crit_sec": 20.0,
			"prompt": "Jalur seri memiliki 3 link: R1 = 100 Mbps, R2 = 10 Mbps, R3 = 50 Mbps.\nUntuk menaikkan throughput end-to-end secara nyata, link mana yang WAJIB di-upgrade terlebih dahulu?",
			"hint": "Cari bottleneck link-nya.",
			"options": [
				"Link R1 (100 Mbps)",
				"Link R2 (10 Mbps)",
				"Link R3 (50 Mbps)",
				"Semua sama saja efeknya"
			],
			"answer": 1,
			"explanation": "KONSEP: Throughput jalur seri = min(R1, R2, R3). Hanya menaikkan link bottleneck yang bisa menaikkan throughput.\n\nPENJELASAN:\nBottleneck = R2 = 10 Mbps, jadi throughput sekarang 10 Mbps.\n- Upgrade R1 ke 1 Gbps: min(1000, 10, 50) = 10. Tidak berubah.\n- Upgrade R3 ke 1 Gbps: min(100, 10, 1000) = 10. Tidak berubah.\n- Upgrade R2 ke 40 Mbps: min(100, 40, 50) = 40. Naik!\n\nCATATAN: Setelah R2 di-upgrade melewati 50, bottleneck baru pindah ke R3. Jadi upgrade selalu dimulai dari yang paling lambat.\n\nJEBAKAN: Memilih 'semua sama saja', padahal hanya bottleneck yang berpengaruh."
		},

		# ==================== MULTIPLE SELECT (6) ====================
		{
			"id": "ch1_21",
			"chapter": "ch1",
			"type": "multi",
			"level": 1,
			"topic": "Protocol Stack",
			"trap": false,
			"crit_sec": 22.0,
			"prompt": "Pilih SEMUA layer pada Internet Protocol Stack yang dimiliki oleh sebuah Router!",
			"hint": "Router hanya punya 3 layer terbawah.",
			"options": [
				"Application Layer",
				"Transport Layer",
				"Network Layer",
				"Link Layer",
				"Physical Layer"
			],
			"answers": [2, 3, 4],
			"explanation": "KONSEP: Router hanya bertugas meneruskan paket berdasarkan alamat IP, jadi cukup menjalankan 3 layer terbawah.\n\nYANG DIPILIH:\n- Network layer: membaca header IP & menentukan rute (inti tugas router).\n- Link layer: membaca/membuat frame Ethernet atau Wi-Fi.\n- Physical layer: mengirim & menerima bit lewat kabel/sinyal.\n\nYANG TIDAK DIPILIH:\n- Application layer (HTTP, DNS): dijalankan di host, bukan di router yang sekadar meneruskan paket.\n- Transport layer (TCP, UDP): koneksi TCP berjalan antar-HOST (end-to-end); router tidak membukanya.\n\nTIPS: Switch layer 2 malah hanya Link + Physical."
		},
		{
			"id": "ch1_22",
			"chapter": "ch1",
			"type": "multi",
			"level": 2,
			"topic": "Delay Factors",
			"trap": true,
			"crit_sec": 22.0,
			"prompt": "Pilih SEMUA pernyataan yang BENAR mengenai Transmission Delay (d_trans) dan Propagation Delay (d_prop)!",
			"hint": "Perhatikan variabel di masing-masing rumus: L/R vs d/s.",
			"options": [
				"d_trans hanya dipengaruhi ukuran paket (L) dan link rate (R)",
				"d_prop hanya dipengaruhi jarak (d) dan kecepatan rambat (s)",
				"Memperbesar ukuran paket (L) akan memperbesar d_prop",
				"Memperpanjang kabel (d) akan memperbesar d_prop"
			],
			"answers": [0, 1, 3],
			"explanation": "KONSEP: Hafalkan dua rumus: d_trans = L / R dan d_prop = d / s.\n\nCEK SATU PER SATU:\n- 'd_trans hanya dipengaruhi L dan R': BENAR, sesuai rumus L/R.\n- 'd_prop hanya dipengaruhi d dan s': BENAR, sesuai rumus d/s.\n- 'Memperbesar L memperbesar d_prop': SALAH. L hanya ada di rumus d_trans. Paket besar butuh waktu lebih lama untuk DIDORONG ke kabel, tapi setiap bitnya merambat dengan kecepatan yang sama.\n- 'Memperpanjang kabel memperbesar d_prop': BENAR, d naik maka d/s naik.\n\nTIPS: Tanyakan, 'Variabel ini ada di rumus yang mana?'"
		},
		{
			"id": "ch1_23",
			"chapter": "ch1",
			"type": "multi",
			"level": 2,
			"topic": "Circuit vs Packet",
			"trap": false,
			"crit_sec": 22.0,
			"prompt": "Pilih SEMUA karakteristik yang BENAR tentang Circuit Switching (FDM/TDM)!",
			"hint": "Ingat perbedaan reservasi vs on-demand.",
			"options": [
				"Mereservasi bandwidth tetap per user meski user sedang idle",
				"Jumlah maksimal user dihitung dengan floor(R / R_user)",
				"Sisa bandwidth hasil pembulatan ke bawah bisa dibagikan ke user tambahan",
				"Tidak memakai statistical multiplexing seperti Packet Switching"
			],
			"answers": [0, 1, 3],
			"explanation": "KONSEP: Circuit switching membagi kapasitas link menjadi 'jalur' tetap (lewat frekuensi pada FDM atau slot waktu pada TDM) dan memesankannya untuk tiap user.\n\nCEK SATU PER SATU:\n- 'Mereservasi bandwidth tetap meski user idle': BENAR, inilah sumber pemborosannya.\n- 'Jumlah user maksimal = floor(R / R_user)': BENAR, karena tiap user butuh jatah utuh.\n- 'Sisa bandwidth bisa dibagi ke user tambahan': SALAH. Sisa yang lebih kecil dari R_user tidak bisa dipakai siapa pun.\n- 'Tidak memakai statistical multiplexing': BENAR. Statistical multiplexing adalah ciri packet switching.\n\nBANDINGKAN: Packet switching berbagi on-demand, sehingga user idle tidak membuang kapasitas."
		},
		{
			"id": "ch1_24",
			"chapter": "ch1",
			"type": "multi",
			"level": 1,
			"topic": "Protocol Stack",
			"trap": false,
			"crit_sec": 22.0,
			"prompt": "Pilih SEMUA pasangan Layer dan contoh protokolnya yang TEPAT!",
			"hint": "Cek daftar Internet Protocol Stack di Cheatsheet Ch 1.",
			"options": [
				"Application: HTTP, DNS, SMTP",
				"Transport: TCP, UDP",
				"Network: IP, Routing",
				"Link: HTTP, TCP"
			],
			"answers": [0, 1, 2],
			"explanation": "KONSEP: Setiap layer punya protokol khasnya.\n\nCEK SATU PER SATU:\n- Application: HTTP, DNS, SMTP. BENAR (protokol yang dipakai langsung oleh aplikasi).\n- Transport: TCP, UDP. BENAR (pengiriman antar-proses).\n- Network: IP, protokol routing. BENAR (pengiriman antar-host lintas jaringan).\n- Link: HTTP, TCP. SALAH. Contoh Link yang benar adalah Ethernet dan Wi-Fi (802.11). HTTP adalah Application dan TCP adalah Transport.\n\nTIPS INGAT (atas ke bawah): 'Aku Tidak Nakal Lho Pak' = Application, Transport, Network, Link, Physical."
		},
		{
			"id": "ch1_25",
			"chapter": "ch1",
			"type": "multi",
			"level": 2,
			"topic": "Network Security",
			"trap": false,
			"crit_sec": 22.0,
			"prompt": "Pilih SEMUA jenis serangan jaringan yang bersifat AKTIF (mengirim/mengubah/membanjiri paket, bukan sekadar pasif mengintip)!",
			"hint": "Bedakan serangan pasif (Packet Sniffing) dengan serangan aktif.",
			"options": [
				"Packet Sniffing",
				"IP Spoofing",
				"Man-in-the-Middle (MITM)",
				"Bandwidth-Flooding DDoS"
			],
			"answers": [1, 2, 3],
			"explanation": "KONSEP: Serangan PASIF hanya mengamati. Serangan AKTIF mengirim, mengubah, atau membanjiri trafik.\n\nCEK SATU PER SATU:\n- Packet Sniffing: PASIF (hanya menyalin paket yang lewat). Tidak dipilih.\n- IP Spoofing: AKTIF (mengirim paket dengan alamat sumber palsu).\n- MITM: AKTIF (bisa menyisipkan dan mengubah pesan).\n- DDoS: AKTIF (membanjiri target dengan trafik).\n\nKENAPA PENTING: Serangan pasif sulit dideteksi karena tidak meninggalkan jejak di trafik; penangkalnya enkripsi. Serangan aktif bisa dideteksi, tapi butuh autentikasi, filtering, atau mitigasi DDoS."
		},
		{
			"id": "ch1_26",
			"chapter": "ch1",
			"type": "multi",
			"level": 1,
			"topic": "Konversi Satuan",
			"trap": true,
			"crit_sec": 22.0,
			"prompt": "Pilih SEMUA konversi satuan Jarkom yang BENAR!",
			"hint": "Cek pangkat 10 pada kbps/Mbps/Gbps dan bit/byte.",
			"options": [
				"1 byte = 8 bits",
				"1 Mbps = 10^6 bps",
				"1 Gbps = 10^9 bps",
				"1 ms = 10^-6 s"
			],
			"answers": [0, 1, 2],
			"explanation": "KONSEP: Konversi satuan standar di Jarkom (memakai pangkat 10, bukan 2^10, untuk kecepatan link).\n\nCEK SATU PER SATU:\n- 1 byte = 8 bit: BENAR.\n- 1 Mbps = 10^6 bps: BENAR (mega = juta).\n- 1 Gbps = 10^9 bps: BENAR (giga = miliar).\n- 1 ms = 10^-6 s: SALAH. 1 ms (milidetik) = 10^-3 s. Yang 10^-6 s adalah 1 µs (mikrodetik).\n\nTIPS INGAT: kilo 10^3, mega 10^6, giga 10^9. Mili 10^-3, mikro 10^-6, nano 10^-9."
		},

		# ==================== URUTKAN JAWABAN (4) ====================
		{
			"id": "ch1_27",
			"chapter": "ch1",
			"type": "order",
			"level": 1,
			"topic": "Protocol Stack",
			"trap": false,
			"crit_sec": 25.0,
			"prompt": "Urutkan 5 layer Internet Protocol Stack dari ATAS ke BAWAH!",
			"hint": "Mulai dari layer terdekat dengan user hingga kabel fisik.",
			"items": [
				"Application (HTTP, DNS, SMTP)",
				"Transport (TCP, UDP)",
				"Network (IP, Routing)",
				"Link (Ethernet, Wi-Fi)",
				"Physical (Bits on wire)"
			],
			"explanation": "KONSEP: Internet protocol stack terdiri dari 5 layer. Setiap layer memberi layanan ke layer di atasnya.\n\nURUTAN (atas ke bawah):\n1) Application: aplikasi jaringan (HTTP, DNS, SMTP).\n2) Transport: pengiriman data antar-PROSES (TCP, UDP).\n3) Network: pengiriman antar-HOST lintas jaringan (IP, routing).\n4) Link: pengiriman antar-tetangga langsung (Ethernet, Wi-Fi).\n5) Physical: bit mentah di kabel/udara.\n\nTIPS INGAT: 'Aku Tidak Nakal Lho Pak'.\n\nENKAPSULASI: Saat mengirim, data turun dari atas ke bawah, dan tiap layer menambahkan header-nya sendiri."
		},
		{
			"id": "ch1_28",
			"chapter": "ch1",
			"type": "order",
			"level": 2,
			"topic": "Protocol Stack (Router)",
			"trap": false,
			"crit_sec": 25.0,
			"prompt": "Urutkan proses paket saat DITERIMA router dari kabel fisik hingga diproses routing (BAWAH ke ATAS)!",
			"hint": "Router hanya punya 3 layer terbawah.",
			"items": [
				"Physical (terima bit dari kabel)",
				"Link (ekstrak frame Ethernet/Wi-Fi)",
				"Network (baca header IP & tentukan rute)"
			],
			"explanation": "KONSEP: Paket yang MASUK ke perangkat diproses dari bawah ke atas (dekapsulasi). Router berhenti di Network layer.\n\nURUTAN:\n1) Physical: menerima sinyal dan mengubahnya menjadi bit.\n2) Link: menyusun bit menjadi frame, mengecek error, lalu melepas header Ethernet/Wi-Fi.\n3) Network: membaca alamat IP tujuan dan mencari di tabel forwarding harus dikirim ke port mana.\n\nSETELAH ITU: Router turun lagi (Network ke Link ke Physical) untuk mengirim paket ke link berikutnya.\n\nTIPS: Masuk = naik (bawah ke atas). Keluar = turun (atas ke bawah)."
		},
		{
			"id": "ch1_29",
			"chapter": "ch1",
			"type": "order",
			"level": 1,
			"topic": "Konversi Satuan",
			"trap": false,
			"crit_sec": 22.0,
			"prompt": "Urutkan satuan bandwidth berikut dari yang TERKECIL hingga TERBESAR!",
			"hint": "10^0 -> 10^3 -> 10^6 -> 10^9.",
			"items": [
				"1 bps",
				"1 kbps (10^3 bps)",
				"1 Mbps (10^6 bps)",
				"1 Gbps (10^9 bps)"
			],
			"explanation": "KONSEP: Awalan satuan naik 1.000 kali di tiap tingkat.\n\nURUTAN (terkecil ke terbesar):\n1) 1 bps\n2) 1 kbps = 10^3 bps (seribu)\n3) 1 Mbps = 10^6 bps (sejuta)\n4) 1 Gbps = 10^9 bps (semiliar)\n\nCONTOH NYATA: Wi-Fi rumah ~100 Mbps, fiber kantor ~1 Gbps, modem dial-up lama ~56 kbps.\n\nTIPS INGAT: k-M-G = kilo, Mega, Giga, tiap langkah x1000."
		},
		{
			"id": "ch1_30",
			"chapter": "ch1",
			"type": "order",
			"level": 2,
			"topic": "Queuing Delay",
			"trap": false,
			"crit_sec": 25.0,
			"prompt": "Urutkan kondisi Traffic Intensity (I = La/R) dari kondisi antrean PALING STABIL hingga PALING PARAH (overflow)!",
			"hint": "Bandingkan I mendekati 0, I < 1 sedang, I -> 1, dan I > 1.",
			"items": [
				"I = 0,1 (antrean stabil, queuing delay sangat kecil)",
				"I = 0,7 (antrean masih stabil, delay mulai terasa)",
				"I -> 1 (average queuing delay melonjak tak terhingga)",
				"I > 1 (antrean tumbuh tanpa batas / grows without limit)"
			],
			"explanation": "KONSEP: Traffic intensity I = La/R. Makin besar I, makin penuh link dan makin panjang antrean.\n\nURUTAN (paling stabil ke paling parah):\n1) I = 0,1: link jarang sibuk, antrean hampir selalu kosong, delay sangat kecil.\n2) I = 0,7: masih stabil, tapi delay sudah terasa karena antrean kadang terbentuk.\n3) I mendekati 1: rata-rata delay melonjak menuju tak hingga (asimtot).\n4) I > 1: bit datang lebih cepat dari kapasitas link, sehingga antrean tumbuh tanpa batas dan paket dibuang.\n\nTIPS: Grafiknya landai di awal, lalu menanjak curam saat mendekati 1."
		}
	]

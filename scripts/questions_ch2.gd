class_name QuestionsCh2
extends RefCounted

# Chapter 2: Application Layer — HTTP, Cookies, Web Cache, MIME, DNS, Sockets (30 Soal)
# Tipe: mcq (10), multi (6), order (4), short (10)

static func get_questions() -> Array:
	return [
		# ==================== ISIAN SINGKAT (10) ====================
		{
			"id": "ch2_01",
			"chapter": "ch2",
			"type": "short",
			"level": 2,
			"topic": "HTTP Fetch Time",
			"trap": false,
			"crit_sec": 35.0,
			"prompt": "Diketahui RTT = 40 ms, ukuran objek HTTP = 100 kbit, dan link rate = 2 Mbps.\nHitung total HTTP Fetch Time dalam satuan ms!",
			"hint": "Rumus: 2 x RTT + d_trans.",
			"unit": "ms",
			"answers": ["130", "130.0"],
			"numeric": true,
			"tolerance": 0.01,
			"explanation": "KONSEP: HTTP Fetch Time = 2 x RTT + d_trans.\n- RTT ke-1: TCP handshake.\n- RTT ke-2: kirim HTTP GET dan terima bit pertama respons.\n- d_trans: waktu mengirim seluruh objek = L / R.\n\nLANGKAH:\n1) 2 x RTT = 2 x 40 = 80 ms.\n2) d_trans = 100 kbit / 2 Mbps = 100.000 / 2.000.000 = 0,05 s = 50 ms.\n3) Total = 80 + 50 = 130 ms.\n\nJEBAKAN: Lupa mengubah detik ke ms, atau hanya memakai 1 x RTT."
		},
		{
			"id": "ch2_02",
			"chapter": "ch2",
			"type": "short",
			"level": 2,
			"topic": "HTTP Fetch Time",
			"trap": true,
			"crit_sec": 35.0,
			"prompt": "Sebuah file HTTP berukuran 25.000 byte diambil melalui link 10 Mbps dengan RTT = 25 ms.\nBerapa total HTTP Fetch Time dalam ms?",
			"hint": "Jebakan byte -> bit! Jangan lupa kali 8 sebelum membagi dengan 10 Mbps.",
			"unit": "ms",
			"answers": ["70", "70.0"],
			"numeric": true,
			"tolerance": 0.01,
			"explanation": "KONSEP: Rumus sama: Fetch Time = 2 x RTT + L / R. Bedanya, ukuran file di soal ini dalam BYTE.\n\nLANGKAH:\n1) Ubah ke bit: L = 25.000 byte x 8 = 200.000 bit.\n2) R = 10 Mbps = 10.000.000 bps.\n3) d_trans = 200.000 / 10.000.000 = 0,02 s = 20 ms.\n4) 2 x RTT = 2 x 25 = 50 ms.\n5) Total = 50 + 20 = 70 ms.\n\nJEBAKAN: Tanpa dikali 8, d_trans jadi 2,5 ms dan total 52,5 ms. Selalu cek satuan byte vs bit!"
		},
		{
			"id": "ch2_03",
			"chapter": "ch2",
			"type": "short",
			"level": 3,
			"topic": "Web Cache Utilization",
			"trap": true,
			"crit_sec": 35.0,
			"prompt": "Web cache punya hit rate p = 0,4, arrival rate a = 15 req/s, ukuran objek L = 100 kbit, dan access link R_access = 1,5 Mbps.\nBerapa utilisasi access link (dalam desimal)?",
			"hint": "Ingat: pakai MISS rate (1 - p), bukan hit rate!",
			"unit": "(rasio)",
			"answers": ["0.6", "0.60"],
			"numeric": true,
			"tolerance": 0.01,
			"explanation": "KONSEP: Dengan web cache, hanya request yang MISS yang melewati access link.\nUtilisasi = (1 - p) x a x L / R_access.\n\nLANGKAH:\n1) Miss rate = 1 - 0,4 = 0,6.\n2) Bit yang lewat access link per detik = 0,6 x 15 x 100.000 = 900.000 bps.\n3) R_access = 1,5 Mbps = 1.500.000 bps.\n4) Utilisasi = 900.000 / 1.500.000 = 0,6.\n\nARTINYA: Access link terpakai 60%. Tanpa cache: 15 x 100.000 / 1.500.000 = 1,0 (100%), yang berarti delay meledak.\n\nJEBAKAN: Memakai p (0,4) langsung, padahal yang keluar adalah (1 - p)."
		},
		{
			"id": "ch2_04",
			"chapter": "ch2",
			"type": "short",
			"level": 3,
			"topic": "Web Cache Utilization",
			"trap": true,
			"crit_sec": 35.0,
			"prompt": "Sebuah kampus memasang web cache dengan hit rate 70% (p = 0,7).\nJika a = 20 req/s, L = 500 kbit, dan R_access = 10 Mbps, berapa utilisasi access link?",
			"hint": "Hanya trafik cache miss (1 - p) yang keluar melewati access link.",
			"unit": "(rasio)",
			"answers": ["0.3", "0.30"],
			"numeric": true,
			"tolerance": 0.01,
			"explanation": "KONSEP: Utilisasi access link = (1 - p) x a x L / R_access, karena hanya MISS yang keluar ke internet.\n\nLANGKAH:\n1) Miss rate = 1 - 0,7 = 0,3.\n2) Bit per detik yang keluar = 0,3 x 20 x 500.000 = 3.000.000 bps.\n3) R_access = 10 Mbps = 10.000.000 bps.\n4) Utilisasi = 3.000.000 / 10.000.000 = 0,3.\n\nPERBANDINGAN: Tanpa cache, utilisasi = 20 x 500.000 / 10.000.000 = 1,0 (penuh!). Cache dengan hit rate 70% menurunkannya menjadi 0,3.\n\nPELAJARAN: Memasang cache sering jauh lebih murah daripada meng-upgrade access link."
		},
		{
			"id": "ch2_05",
			"chapter": "ch2",
			"type": "short",
			"level": 2,
			"topic": "DNS Caching",
			"trap": false,
			"crit_sec": 22.0,
			"prompt": "Jika alamat Authoritative DNS Server sudah ter-cache di Local DNS, berapa TOTAL pesan DNS yang dikirim untuk melakukan lookup subdomain baru?",
			"hint": "Root dan TLD dilewati! Hitung pesan pulang-pergi Host <-> Local <-> Authoritative.",
			"unit": "pesan",
			"answers": ["4"],
			"numeric": true,
			"tolerance": 0.001,
			"explanation": "KONSEP: Karena Authoritative server sudah ada di cache Local DNS, Root & TLD tidak perlu ditanya.\n\nHITUNG PESAN:\n1) Host ke Local DNS (query).\n2) Local DNS ke Authoritative (query).\n3) Authoritative ke Local DNS (jawaban).\n4) Local DNS ke Host (jawaban).\nTotal = 4 pesan.\n\nBANDINGKAN tanpa cache: Host, Local, Root, Local, TLD, Local, Authoritative, Local, Host = 8 pesan.\n\nTIPS: Setiap server yang ditanya menambah 2 pesan (tanya + jawab)."
		},
		{
			"id": "ch2_06",
			"chapter": "ch2",
			"type": "short",
			"level": 2,
			"topic": "HTTP Conditional GET",
			"trap": false,
			"crit_sec": 22.0,
			"prompt": "Sebutkan nama header HTTP request yang digunakan pada mekanisme Conditional GET untuk mengecek apakah file di cache sudah berubah!",
			"hint": "Format header standar HTTP dengan tanda hubung (contoh: Accept-Language).",
			"unit": "header",
			"answers": ["If-Modified-Since", "if-modified-since"],
			"numeric": false,
			"explanation": "KONSEP: Conditional GET memakai header If-Modified-Since.\n\nCARA KERJA:\n1) Cache mengirim: GET /logo.png dengan If-Modified-Since: <tanggal salinan cache>.\n2) File belum berubah: server menjawab '304 Not Modified' (tanpa isi), cache memakai salinannya.\n3) File sudah berubah: server menjawab '200 OK' dengan file terbaru.\n\nMANFAAT: Hemat bandwidth dan mempercepat respons, karena file besar tidak dikirim ulang tanpa perlu.\n\nTIPS: Bacanya 'kirim jika telah dimodifikasi sejak tanggal ini'."
		},
		{
			"id": "ch2_07",
			"chapter": "ch2",
			"type": "short",
			"level": 1,
			"topic": "Accept-Language",
			"trap": true,
			"crit_sec": 22.0,
			"prompt": "Pada header 'Accept-Language: id, en-us;q=0.8, fr;q=0.4', berapa nilai default q untuk bahasa 'id' yang tidak menuliskan nilai q?",
			"hint": "Tanpa q berarti prioritas tertinggi.",
			"unit": "q-value",
			"answers": ["1", "1.0"],
			"numeric": true,
			"tolerance": 0.001,
			"explanation": "KONSEP: Pada Accept-Language, bahasa yang tidak menuliskan q otomatis bernilai q = 1 (prioritas tertinggi).\n\nPENJELASAN:\n'Accept-Language: id, en-us;q=0.8, fr;q=0.4'\n- id: tidak ada q, jadi q = 1.\n- en-us: 0.8.\n- fr: 0.4.\nServer akan mengutamakan bahasa Indonesia.\n\nRENTANG q: 0 sampai 1. Nilai q = 0 berarti 'tolak bahasa ini'."
		},
		{
			"id": "ch2_08",
			"chapter": "ch2",
			"type": "short",
			"level": 1,
			"topic": "TCP Socket",
			"trap": false,
			"crit_sec": 20.0,
			"prompt": "Fungsi socket apa yang dipanggil oleh CLIENT TCP untuk memulai koneksi ke server?",
			"hint": "Salah satu dari: bind, listen, accept, connect, sendto.",
			"unit": "fungsi",
			"answers": ["connect", "connect()"],
			"numeric": false,
			"explanation": "KONSEP: connect() dipanggil oleh CLIENT TCP untuk memulai koneksi ke server (alamat IP + port).\n\nAPA YANG TERJADI: connect() memicu 3-way handshake TCP (SYN, SYN-ACK, ACK). Setelah selesai, client bisa mengirim data dengan send().\n\nBEDAKAN:\n- Server memakai bind(), listen(), accept().\n- Client TCP memakai connect().\n- UDP tidak butuh connect(); langsung sendto().\n\nTIPS: Client = 'menelepon' (connect). Server = 'mengangkat telepon' (accept)."
		},
		{
			"id": "ch2_09",
			"chapter": "ch2",
			"type": "short",
			"level": 1,
			"topic": "UDP Socket",
			"trap": false,
			"crit_sec": 20.0,
			"prompt": "Fungsi socket apa yang digunakan oleh UDP untuk mengirim datagram tanpa membangun koneksi terlebih dahulu?",
			"hint": "Salah satu dari: bind, listen, accept, connect, sendto.",
			"unit": "fungsi",
			"answers": ["sendto", "sendto()"],
			"numeric": false,
			"explanation": "KONSEP: UDP itu connectionless: tidak ada handshake, tidak ada koneksi. Setiap datagram dikirim langsung dengan alamat tujuan.\n\nFUNGSI: sendto(data, (IP_tujuan, port_tujuan)). Alamat tujuan disertakan di SETIAP pemanggilan, karena tidak ada koneksi yang 'mengingat' tujuan.\n\nPASANGANNYA: recvfrom() untuk menerima datagram sekaligus mengetahui alamat pengirim.\n\nBANDINGKAN TCP: connect() sekali, lalu send() berkali-kali tanpa menyebut alamat lagi."
		},
		{
			"id": "ch2_10",
			"chapter": "ch2",
			"type": "short",
			"level": 1,
			"topic": "TCP Socket",
			"trap": false,
			"crit_sec": 20.0,
			"prompt": "Fungsi socket apa pada SERVER TCP yang menunggu koneksi masuk di welcoming socket lalu mengembalikan connectionSocket baru?",
			"hint": "Dipanggil setelah bind() dan listen().",
			"unit": "fungsi",
			"answers": ["accept", "accept()"],
			"numeric": false,
			"explanation": "KONSEP: accept() dipanggil server TCP untuk mengambil satu koneksi dari antrean welcoming socket.\n\nYANG DIKEMBALIKAN: connectionSocket BARU, khusus untuk berkomunikasi dengan client tersebut. Welcoming socket tetap terbuka untuk client lain.\n\nANALOGI: Resepsionis hotel (welcoming socket) menerima tamu, lalu memberi kamar sendiri (connectionSocket). Resepsionis tetap di meja untuk tamu berikutnya.\n\nURUTAN SERVER TCP: socket(), bind(), listen(), accept()."
		},

		# ==================== PILIHAN GANDA (10) ====================
		{
			"id": "ch2_11",
			"chapter": "ch2",
			"type": "mcq",
			"level": 2,
			"topic": "HTTP Fetch Time",
			"trap": false,
			"crit_sec": 20.0,
			"prompt": "Pada rumus HTTP Fetch Time = 2 x RTT + d_trans, mengapa terdapat '2 x RTT'?",
			"hint": "Pecah masing-masing 1 RTT untuk apa saja.",
			"options": [
				"2 RTT semuanya dipakai untuk DNS lookup: 1 ke root server + 1 ke authoritative server",
				"1 RTT untuk TCP handshake + 1 RTT untuk HTTP request & menerima bit pertama respons",
				"1 RTT untuk negosiasi enkripsi MIME + 1 RTT untuk mengirim cookie ke server",
				"1 RTT untuk transmisi seluruh file + 1 RTT untuk menutup socket TCP setelahnya"
			],
			"answer": 1,
			"explanation": "KONSEP: HTTP non-persistent untuk satu objek butuh dua putaran bolak-balik (RTT) sebelum data mulai mengalir.\n\nURUTAN:\n1) RTT ke-1: TCP handshake. Client mengirim SYN, server membalas SYN-ACK.\n2) RTT ke-2: Client mengirim HTTP GET (bersama ACK handshake), lalu menunggu bit pertama respons tiba.\n3) Lalu d_trans: waktu mengirim seluruh isi file = L / R.\n\nTOTAL: 2 x RTT + d_trans.\n\nKENAPA OPSI LAIN SALAH:\n- DNS lookup: tidak termasuk dalam rumus ini (diasumsikan IP sudah diketahui).\n- MIME/cookie: tidak butuh RTT terpisah.\n- 'Transmisi seluruh file = 1 RTT': transmisi file dihitung lewat d_trans, bukan RTT."
		},
		{
			"id": "ch2_12",
			"chapter": "ch2",
			"type": "mcq",
			"level": 2,
			"topic": "HTTP Conditional GET",
			"trap": false,
			"crit_sec": 18.0,
			"prompt": "Apa tujuan utama penggunaan Conditional GET (header If-Modified-Since) pada HTTP?",
			"hint": "Client sudah punya salinan file di cache.",
			"options": [
				"Memaksa server selalu mengirim ulang seluruh file meski isinya belum berubah sejak request terakhir",
				"Mengecek apakah objek di cache masih segar sehingga server hanya mengirim ulang jika file berubah",
				"Mengenkripsi isi body HTTP dengan sertifikat TLS agar cache proxy tidak bisa membacanya",
				"Mengubah bahasa tampilan halaman web sesuai header Accept-Language yang dikirim browser"
			],
			"answer": 1,
			"explanation": "KONSEP: Conditional GET mencegah server mengirim ulang file yang tidak berubah, sehingga hemat bandwidth.\n\nCARA KERJA:\n1) Cache punya salinan file beserta tanggalnya.\n2) Cache mengirim GET dengan header 'If-Modified-Since: <tanggal>'.\n3) Kalau file belum berubah: server membalas '304 Not Modified' TANPA isi file.\n4) Kalau file sudah berubah: server membalas '200 OK' dengan file baru.\n\nKENAPA OPSI LAIN SALAH:\n- 'Memaksa server selalu kirim ulang': justru kebalikannya.\n- 'Mengenkripsi body dengan TLS': itu urusan HTTPS.\n- 'Mengubah bahasa': itu header Accept-Language.\n\nTIPS: Conditional = 'kirim HANYA JIKA berubah'."
		},
		{
			"id": "ch2_13",
			"chapter": "ch2",
			"type": "mcq",
			"level": 3,
			"topic": "Accept-Language",
			"trap": true,
			"crit_sec": 20.0,
			"prompt": "Browser mengirim header: 'Accept-Language: en-gb;q=0.6, en;q=0.1, en-us'.\nBahasa mana yang menjadi PRIORITAS TERTINGGI?",
			"hint": "Ingat aturan default q-value!",
			"options": [
				"en-gb (karena ditulis paling depan dalam daftar)",
				"en (karena kode bahasa umum lebih diprioritaskan)",
				"en-us (karena tanpa q berarti default q = 1.0)",
				"Semua punya prioritas sama karena q-value diabaikan"
			],
			"answer": 2,
			"explanation": "KONSEP: Pada Accept-Language, q-value = bobot preferensi dari 0 sampai 1. Bahasa yang ditulis TANPA q otomatis bernilai q = 1.0 (tertinggi).\n\nLANGKAH:\n- en-gb;q=0.6 berarti 0.6\n- en;q=0.1 berarti 0.1\n- en-us (tanpa q) berarti 1.0\nUrutan: en-us (1.0) > en-gb (0.6) > en (0.1).\n\nJEBAKAN: Mengira urutan tulisan menentukan prioritas. Posisi di daftar TIDAK berpengaruh; hanya nilai q yang dihitung.\n\nKENAPA OPSI LAIN SALAH:\n- 'en-gb karena paling depan': posisi tidak penting.\n- 'en karena kode umum': tidak ada aturan seperti itu.\n- 'Semua sama': q-value justru dibuat untuk membedakan."
		},
		{
			"id": "ch2_14",
			"chapter": "ch2",
			"type": "mcq",
			"level": 1,
			"topic": "HTTP Cookies",
			"trap": true,
			"crit_sec": 20.0,
			"prompt": "Manakah yang BUKAN merupakan salah satu dari 4 komponen utama HTTP Cookies?",
			"hint": "Cek Checklist Anti-Jebakan soal Cookies vs TLS/HTTPS.",
			"options": [
				"Header Set-Cookie di HTTP response",
				"Header Cookie di HTTP request berikutnya",
				"Cookie file di perangkat user yang dikelola browser",
				"Autentikasi sertifikat digital TLS/HTTPS"
			],
			"answer": 3,
			"explanation": "KONSEP: HTTP itu stateless (tidak mengingat user). Cookies menambahkan 'ingatan' lewat 4 komponen:\n1) Header Set-Cookie di HTTP response (server memberi ID).\n2) Header Cookie di request berikutnya (browser mengembalikan ID).\n3) Cookie file di perangkat user (disimpan browser).\n4) Back-end database di server (memetakan ID ke data user).\n\nYANG BUKAN KOMPONEN: Autentikasi sertifikat TLS/HTTPS. Itu mekanisme keamanan koneksi (enkripsi & identitas server), terpisah dari cookies.\n\nTIPS INGAT: Cookie = 'kartu member'. Toko memberi kartu (Set-Cookie), kamu menyimpannya (file), menunjukkannya tiap datang (Cookie), dan toko mencatat datamu (database)."
		},
		{
			"id": "ch2_15",
			"chapter": "ch2",
			"type": "mcq",
			"level": 1,
			"topic": "MIME",
			"trap": false,
			"crit_sec": 20.0,
			"prompt": "Masalah mendasar apa pada SMTP standar yang diselesaikan oleh MIME?",
			"hint": "Ingat batasan karakter pada SMTP standar.",
			"options": [
				"SMTP hanya memakai 7-bit ASCII sehingga tidak bisa langsung mengirim gambar, biner, atau karakter non-Inggris",
				"SMTP berjalan di atas UDP sehingga lampiran besar seperti gambar sering hilang di perjalanan",
				"SMTP tidak memiliki nomor port standar sehingga server tidak tahu jenis isi email yang dikirim",
				"SMTP hanya bisa mengirim email ke satu penerima saja sehingga butuh MIME untuk banyak penerima"
			],
			"answer": 0,
			"explanation": "KONSEP: SMTP (protokol email) awalnya hanya mendukung teks 7-bit ASCII, yaitu huruf Inggris, angka, dan tanda baca dasar.\n\nMASALAHNYA: Gambar, PDF, dan huruf seperti 'é' atau aksara non-Latin bukan 7-bit ASCII, sehingga tidak bisa dikirim langsung.\n\nSOLUSI MIME: Data biner di-encode menjadi teks aman (mis. Base64), lalu header Content-Type memberi tahu jenis isinya.\n\nKENAPA OPSI LAIN SALAH:\n- 'SMTP berjalan di atas UDP': SMTP memakai TCP (port 25).\n- 'Tidak punya port standar': port SMTP standar adalah 25.\n- 'Hanya satu penerima': SMTP mendukung banyak penerima (RCPT TO berkali-kali)."
		},
		{
			"id": "ch2_16",
			"chapter": "ch2",
			"type": "mcq",
			"level": 3,
			"topic": "MIME",
			"trap": true,
			"crit_sec": 20.0,
			"prompt": "Bagaimana cara MIME mengirim lampiran gambar/biner lewat sistem email SMTP?",
			"hint": "Waspada jebakan UDP atau koneksi TCP terpisah (FTP)!",
			"options": [
				"Mengganti protokol transport SMTP dari TCP menjadi UDP agar data biner bisa dikirim tanpa batasan karakter",
				"Membuka koneksi TCP data terpisah seperti FTP khusus untuk lampiran biner, lalu menggabungkannya di penerima",
				"Meng-encode data biner menjadi teks aman-ASCII (mis. Base64) lalu dikirim lewat SMTP biasa dan di-decode penerima",
				"Menyimpan gambar di DNS server lalu hanya mengirim alamat IP-nya lewat SMTP sebagai teks biasa"
			],
			"answer": 2,
			"explanation": "KONSEP: MIME TIDAK mengganti SMTP. MIME 'membungkus' data biner menjadi teks agar lolos lewat SMTP yang hanya menerima 7-bit ASCII.\n\nALUR:\n1) Pengirim: gambar (biner) di-encode Base64 menjadi teks seperti 'iVBORw0KGgo...'.\n2) Header MIME ditambahkan: Content-Type: image/png, Content-Transfer-Encoding: base64.\n3) Email dikirim lewat SMTP biasa (TCP, port 25).\n4) Penerima: email client membaca header, men-decode Base64, dan gambar kembali utuh.\n\nKENAPA OPSI LAIN SALAH:\n- 'Ganti TCP ke UDP': SMTP tetap memakai TCP.\n- 'Koneksi data terpisah seperti FTP': MIME semua dalam satu pesan.\n- 'Simpan gambar di DNS': DNS hanya untuk resolusi nama, bukan penyimpanan file.\n\nEFEK SAMPING: Base64 membuat ukuran membesar sekitar 33%."
		},
		{
			"id": "ch2_17",
			"chapter": "ch2",
			"type": "mcq",
			"level": 2,
			"topic": "DNS Caching",
			"trap": false,
			"crit_sec": 20.0,
			"prompt": "Jika Local DNS sudah meng-cache alamat Authoritative Server untuk domain 'kampus.ac.id', lalu host mencari 'siakad.kampus.ac.id', server DNS mana yang DILEWATI?",
			"hint": "Local DNS bisa langsung bertanya ke Authoritative Server.",
			"options": [
				"Authoritative Server saja",
				"Root DNS Server dan TLD DNS Server",
				"Local DNS Server dan Authoritative Server",
				"Tidak ada yang dilewati, semua tetap dihubungi"
			],
			"answer": 1,
			"explanation": "KONSEP: Lookup DNS normal: Local DNS ke Root, lalu ke TLD (.id), lalu ke Authoritative (kampus.ac.id). Tapi Local DNS MENYIMPAN (cache) alamat server yang pernah dihubungi.\n\nPENJELASAN:\nKarena alamat Authoritative server kampus.ac.id sudah ada di cache, Local DNS bisa langsung bertanya ke sana. Tidak perlu bertanya lagi ke Root ('siapa yang mengurus .id?') atau ke TLD ('siapa yang mengurus kampus.ac.id?').\n\nYANG DILEWATI: Root DNS dan TLD DNS.\n\nKENAPA OPSI LAIN SALAH:\n- 'Authoritative saja': justru Authoritative tetap dihubungi untuk mencari siakad.kampus.ac.id.\n- 'Local DNS dan Authoritative': keduanya tetap dipakai.\n- 'Tidak ada yang dilewati': caching justru dibuat untuk melewati langkah."
		},
		{
			"id": "ch2_18",
			"chapter": "ch2",
			"type": "mcq",
			"level": 1,
			"topic": "Socket API",
			"trap": false,
			"crit_sec": 18.0,
			"prompt": "Apa fungsi utama dari pemanggilan socket bind() pada server?",
			"hint": "Mengaitkan socket ke alamat lokal.",
			"options": [
				"Mengikat socket ke alamat IP lokal dan nomor port tertentu",
				"Memulai koneksi TCP ke server dari sisi client (3-way handshake)",
				"Mengirim datagram UDP ke alamat tujuan tanpa membuat koneksi",
				"Memutus koneksi TCP yang sedang berjalan dan membebaskan port"
			],
			"answer": 0,
			"explanation": "KONSEP: bind() 'menempelkan' socket ke alamat IP lokal dan nomor port tertentu, supaya sistem operasi tahu bahwa paket ke port itu milik proses ini.\n\nCONTOH: Web server memanggil bind(('', 80)) agar semua request ke port 80 sampai ke prosesnya.\n\nKENAPA OPSI LAIN SALAH:\n- 'Memulai koneksi TCP dari client': itu connect().\n- 'Mengirim datagram UDP': itu sendto().\n- 'Memutus koneksi': itu close().\n\nTIPS INGAT: bind = 'ikat' alamat & port ke socket. Biasanya dipanggil SERVER, karena server harus punya port tetap yang diketahui client."
		},
		{
			"id": "ch2_19",
			"chapter": "ch2",
			"type": "mcq",
			"level": 2,
			"topic": "Socket API",
			"trap": false,
			"crit_sec": 20.0,
			"prompt": "Pada pemanggilan listen(backlog) di server TCP, apa arti parameter 'backlog'?",
			"hint": "Berkaitan dengan antrean koneksi sebelum accept().",
			"options": [
				"Ukuran maksimum segmen yang boleh diterima socket sebelum buffer penuh, dalam byte",
				"Batas jumlah koneksi pending yang boleh mengantre sebelum diproses oleh accept()",
				"Batas waktu tunggu (timeout) sebelum listen() menutup socket, dalam milidetik",
				"Jumlah byte yang sudah di-ACK oleh receiver dan boleh dihapus dari buffer kirim"
			],
			"answer": 1,
			"explanation": "KONSEP: listen(backlog) mengubah socket server menjadi 'welcoming socket' yang pasif menunggu koneksi.\n\nARTI BACKLOG: Jumlah maksimum koneksi yang sudah datang tapi BELUM diambil oleh accept(). Kalau antrean ini penuh, koneksi baru bisa ditolak.\n\nANALOGI: Ruang tunggu klinik berisi 5 kursi (backlog = 5). Dokter memanggil pasien satu per satu (accept). Kalau kursi penuh, pasien baru tidak bisa masuk.\n\nKENAPA OPSI LAIN SALAH:\n- 'Ukuran segmen maksimum': itu MSS, bukan backlog.\n- 'Timeout': listen tidak punya parameter waktu.\n- 'Byte yang sudah di-ACK': itu urusan buffer kirim TCP."
		},
		{
			"id": "ch2_20",
			"chapter": "ch2",
			"type": "mcq",
			"level": 1,
			"topic": "Web Cache",
			"trap": true,
			"crit_sec": 20.0,
			"prompt": "Sebuah organisasi memasang Web Cache dengan hit rate 60%. Bagian trafik sebesar berapa persen yang masih melewati access link ke internet?",
			"hint": "Cek Checklist Anti-Jebakan: Hit vs Miss Rate!",
			"options": [
				"60% (sama dengan hit rate)",
				"40% (miss rate = 1 - 0,6)",
				"100% (semua trafik tetap lewat access link)",
				"0% (access link tidak dipakai sama sekali)"
			],
			"answer": 1,
			"explanation": "KONSEP: Hit rate (p) = persentase request yang langsung dijawab oleh web cache lokal. Miss rate = 1 - p = request yang tetap harus mengambil dari server asli lewat access link.\n\nLANGKAH:\nMiss rate = 1 - 0,6 = 0,4 = 40%.\n\nKENAPA OPSI LAIN SALAH:\n- 60%: itu hit rate, justru yang TIDAK keluar ke internet.\n- 100%: kalau begitu, cache tidak berguna sama sekali.\n- 0%: cache tidak mungkin menyimpan semua objek (hit rate 100%).\n\nTIPS: Hit = dilayani di dalam. Miss = harus keluar. Yang membebani access link adalah MISS."
		},

		# ==================== MULTIPLE SELECT (6) ====================
		{
			"id": "ch2_21",
			"chapter": "ch2",
			"type": "multi",
			"level": 1,
			"topic": "HTTP Cookies",
			"trap": false,
			"crit_sec": 24.0,
			"prompt": "Pilih SEMUA yang termasuk 4 komponen utama mekanisme HTTP Cookies!",
			"hint": "Ada 4 komponen yang benar di daftar ini.",
			"options": [
				"Header Set-Cookie di HTTP response",
				"Header Cookie di HTTP request berikutnya",
				"Cookie file di perangkat user (dikelola browser)",
				"Back-end database di server (mapping Cookie ID <-> data user)",
				"Sertifikat CA milik HTTPS"
			],
			"answers": [0, 1, 2, 3],
			"explanation": "KONSEP: HTTP stateless, jadi cookies menambahkan 'ingatan' dengan 4 komponen yang bekerja bersama.\n\nYANG BENAR (keempatnya):\n1) Set-Cookie di response: server memberi ID unik.\n2) Cookie di request berikutnya: browser mengirim balik ID itu.\n3) Cookie file di perangkat user: tempat browser menyimpan ID.\n4) Back-end database di server: mencocokkan ID dengan data user (keranjang belanja, login, dll.).\n\nYANG SALAH: Sertifikat CA milik HTTPS. Itu untuk membuktikan identitas server di TLS, bukan bagian dari cookies.\n\nCONTOH: Kamu menambah barang ke keranjang, tutup tab, buka lagi, dan barangnya masih ada. Itu kerja 4 komponen ini."
		},
		{
			"id": "ch2_22",
			"chapter": "ch2",
			"type": "multi",
			"level": 1,
			"topic": "MIME Headers",
			"trap": false,
			"crit_sec": 22.0,
			"prompt": "Pilih SEMUA header kunci yang digunakan oleh MIME pada email!",
			"hint": "Ada 2 header kunci MIME di cheatsheet.",
			"options": [
				"Content-Type",
				"Content-Transfer-Encoding",
				"If-Modified-Since",
				"Set-Cookie"
			],
			"answers": [0, 1],
			"explanation": "KONSEP: MIME menambahkan header ke email untuk menjelaskan ISI pesan.\n\nYANG BENAR:\n- Content-Type: jenis data, mis. text/html, image/jpeg, application/pdf.\n- Content-Transfer-Encoding: cara data di-encode, mis. base64 atau quoted-printable.\n\nYANG SALAH:\n- If-Modified-Since: header HTTP untuk Conditional GET (web cache).\n- Set-Cookie: header HTTP untuk cookies.\n\nTIPS: Header MIME selalu berawalan 'Content-'."
		},
		{
			"id": "ch2_23",
			"chapter": "ch2",
			"type": "multi",
			"level": 2,
			"topic": "MIME Anti-Jebakan",
			"trap": true,
			"crit_sec": 24.0,
			"prompt": "Pilih SEMUA pernyataan yang BENAR mengenai MIME!",
			"hint": "Hati-hati jebakan UDP dan FTP!",
			"options": [
				"Memungkinkan pengiriman data biner/non-ASCII lewat SMTP 7-bit ASCII",
				"Menggunakan encoding teks aman-ASCII seperti Base64",
				"Mengganti protokol SMTP agar berjalan di atas UDP",
				"Tidak membuka koneksi TCP data terpisah seperti FTP"
			],
			"answers": [0, 1, 3],
			"explanation": "KONSEP: MIME = cara mengirim data non-ASCII lewat SMTP tanpa mengubah SMTP-nya.\n\nCEK SATU PER SATU:\n- 'Memungkinkan data biner lewat SMTP 7-bit': BENAR, itulah tujuan MIME.\n- 'Memakai encoding seperti Base64': BENAR. Base64 mengubah biner menjadi huruf/angka aman.\n- 'Mengganti SMTP agar jalan di atas UDP': SALAH. SMTP tetap di atas TCP; MIME hanya mengubah isi pesan.\n- 'Tidak membuka koneksi TCP terpisah seperti FTP': BENAR. Lampiran dikirim dalam pesan yang sama.\n\nJEBAKAN: Pernyataan negatif ('Tidak membuka...') bisa saja benar. Baca hati-hati."
		},
		{
			"id": "ch2_24",
			"chapter": "ch2",
			"type": "multi",
			"level": 1,
			"topic": "TCP Server Socket",
			"trap": false,
			"crit_sec": 22.0,
			"prompt": "Pilih SEMUA fungsi socket yang secara khas dipanggil oleh SERVER TCP untuk menerima koneksi masuk!",
			"hint": "Bedakan fungsi sisi server TCP vs client TCP vs UDP.",
			"options": [
				"bind()",
				"listen(backlog)",
				"accept()",
				"connect()",
				"sendto()"
			],
			"answers": [0, 1, 2],
			"explanation": "KONSEP: Server TCP punya urutan khas untuk menerima koneksi.\n\nYANG BENAR:\n- bind(): ikat socket ke IP & port server.\n- listen(backlog): jadikan socket pasif & siapkan antrean.\n- accept(): ambil 1 koneksi dari antrean & buat connectionSocket baru.\n\nYANG SALAH:\n- connect(): dipanggil oleh CLIENT TCP untuk memulai handshake.\n- sendto(): dipakai UDP untuk mengirim datagram tanpa koneksi.\n\nTIPS INGAT server: 'Bind-Listen-Accept' (BLA). Client cukup: connect."
		},
		{
			"id": "ch2_25",
			"chapter": "ch2",
			"type": "multi",
			"level": 2,
			"topic": "DNS Caching",
			"trap": false,
			"crit_sec": 22.0,
			"prompt": "Pilih SEMUA pernyataan yang BENAR ketika Authoritative DNS Server sudah di-cache di Local DNS!",
			"hint": "Ingat total pesan dan server mana yang dilewati.",
			"options": [
				"Lookup subdomain baru melewati Root DNS Server",
				"Lookup subdomain baru melewati TLD DNS Server",
				"Total pesan DNS yang terjadi adalah 4 pesan",
				"Host tetap menghubungi Local DNS terlebih dahulu"
			],
			"answers": [0, 1, 2, 3],
			"explanation": "KONSEP: Dengan Authoritative server sudah ter-cache di Local DNS, lookup menjadi pendek.\n\nCEK SATU PER SATU:\n- 'Melewati Root': BENAR, Root tidak perlu ditanya.\n- 'Melewati TLD': BENAR, TLD tidak perlu ditanya.\n- 'Total 4 pesan': BENAR. (1) Host ke Local DNS, (2) Local DNS ke Authoritative, (3) Authoritative ke Local DNS, (4) Local DNS ke Host.\n- 'Host tetap menghubungi Local DNS dulu': BENAR. Host selalu bertanya ke Local DNS-nya; cache ada di Local DNS, bukan di host.\n\nBANDINGKAN tanpa cache: 8 pesan (Host, Local, Root, Local, TLD, Local, Authoritative, Local, Host).\n\nJEBAKAN: Soal ini memang semua benar. Jangan ragu memilih semuanya kalau kamu sudah mengecek tiap pernyataan."
		},
		{
			"id": "ch2_26",
			"chapter": "ch2",
			"type": "multi",
			"level": 2,
			"topic": "HTTP & Web Cache",
			"trap": true,
			"crit_sec": 24.0,
			"prompt": "Pilih SEMUA pernyataan yang BENAR mengenai HTTP dan Web Cache!",
			"hint": "Cek rumus Web Cache Utilization dan Conditional GET.",
			"options": [
				"Utilisasi access link dengan cache memakai faktor (1 - p), di mana p adalah hit rate",
				"Semakin tinggi hit rate (p), semakin kecil beban trafik di access link",
				"Conditional GET memakai header If-Modified-Since",
				"Nilai default q pada Accept-Language jika tidak ditulis adalah 0.0"
			],
			"answers": [0, 1, 2],
			"explanation": "KONSEP: Gabungan materi web cache, Conditional GET, dan Accept-Language.\n\nCEK SATU PER SATU:\n- 'Utilisasi access link memakai (1 - p)': BENAR. Hanya request yang MISS yang keluar ke internet.\n- 'Hit rate naik, beban access link turun': BENAR. Makin banyak dilayani cache, makin sedikit yang keluar.\n- 'Conditional GET memakai If-Modified-Since': BENAR.\n- 'Default q pada Accept-Language = 0.0': SALAH. Default q = 1.0 (prioritas tertinggi). q = 0 justru berarti 'jangan pakai bahasa ini'.\n\nTIPS: Hafalkan 'tanpa q = 1.0'."
		},

		# ==================== URUTKAN JAWABAN (4) ====================
		{
			"id": "ch2_27",
			"chapter": "ch2",
			"type": "order",
			"level": 3,
			"topic": "DNS Caching",
			"trap": false,
			"crit_sec": 25.0,
			"prompt": "Urutkan alur 4 pesan DNS ketika Authoritative Server sudah ter-cache di Local DNS!",
			"hint": "Mulai dari Host bertanya sampai jawaban kembali ke Host.",
			"items": [
				"Host -> Local DNS (query subdomain)",
				"Local DNS -> Authoritative DNS (query langsung, skip Root & TLD)",
				"Authoritative DNS -> Local DNS (kirim IP address)",
				"Local DNS -> Host (kirim hasil resolusi IP)"
			],
			"explanation": "KONSEP: Karena Local DNS sudah tahu alamat Authoritative server, Root dan TLD dilewati sehingga hanya ada 4 pesan.\n\nURUTAN:\n1) Host ke Local DNS: 'Berapa IP siakad.kampus.ac.id?'\n2) Local DNS ke Authoritative DNS (langsung, tanpa Root & TLD): 'Berapa IP siakad?'\n3) Authoritative ke Local DNS: 'IP-nya 10.x.x.x.'\n4) Local DNS ke Host: meneruskan jawaban (dan menyimpannya di cache).\n\nPOLA: Pertanyaan berjalan keluar (Host, Local, Authoritative), jawaban kembali menelusuri jalur yang sama.\n\nBONUS: Local DNS juga meng-cache jawaban akhir, sehingga request berikutnya ke siakad bisa langsung dijawab (2 pesan saja)."
		},
		{
			"id": "ch2_28",
			"chapter": "ch2",
			"type": "order",
			"level": 2,
			"topic": "Accept-Language",
			"trap": true,
			"crit_sec": 24.0,
			"prompt": "Urutkan bahasa pada 'Accept-Language: en-gb;q=0.6, en;q=0.1, en-us, id;q=0.8' dari PRIORITAS TERTINGGI ke TERENDAH!",
			"hint": "Ingat bahasa tanpa q punya default q = 1.0!",
			"items": [
				"en-us (default q = 1.0)",
				"id (q = 0.8)",
				"en-gb (q = 0.6)",
				"en (q = 0.1)"
			],
			"explanation": "KONSEP: Prioritas bahasa ditentukan nilai q, bukan urutan tulisan. Tanpa q berarti q = 1.0.\n\nLANGKAH:\n- en-gb;q=0.6 berarti 0.6\n- en;q=0.1 berarti 0.1\n- en-us (tanpa q) berarti 1.0\n- id;q=0.8 berarti 0.8\n\nURUTAN TERTINGGI KE TERENDAH: en-us (1.0) > id (0.8) > en-gb (0.6) > en (0.1).\n\nJEBAKAN: en-us ditulis di urutan ketiga, tapi justru prioritas tertinggi."
		},
		{
			"id": "ch2_29",
			"chapter": "ch2",
			"type": "order",
			"level": 1,
			"topic": "TCP Server Socket",
			"trap": false,
			"crit_sec": 22.0,
			"prompt": "Urutkan tahapan pemanggilan fungsi socket pada SERVER TCP hingga mendapatkan connectionSocket baru!",
			"hint": "Ikat port -> mode pasif -> terima koneksi.",
			"items": [
				"bind() — ikat socket ke IP lokal & port",
				"listen(backlog) — masuk mode pasif & tentukan batas antrean",
				"accept() — tunggu koneksi masuk & kembalikan connectionSocket baru"
			],
			"explanation": "KONSEP: Server TCP menyiapkan socket dalam 3 langkah berurutan sebelum bisa berkomunikasi dengan client.\n\nURUTAN:\n1) bind(): beri socket alamat (IP & port) supaya client tahu harus menghubungi ke mana.\n2) listen(backlog): ubah menjadi socket pasif yang siap menerima, dengan antrean sebesar backlog.\n3) accept(): tunggu client datang, lalu kembalikan connectionSocket BARU khusus untuk client itu.\n\nKENAPA URUTANNYA HARUS BEGITU: Tidak bisa listen tanpa alamat (bind), dan tidak bisa accept kalau socket belum mendengarkan (listen).\n\nCATATAN: Welcoming socket tetap ada untuk client berikutnya; tiap client mendapat connectionSocket sendiri."
		},
		{
			"id": "ch2_30",
			"chapter": "ch2",
			"type": "order",
			"level": 2,
			"topic": "HTTP Cookies",
			"trap": false,
			"crit_sec": 25.0,
			"prompt": "Urutkan alur kerja 4 komponen HTTP Cookies dari kunjungan pertama user hingga request berikutnya!",
			"hint": "Server buat ID -> simpan di browser -> dikirim lagi -> dicocokkan di DB.",
			"items": [
				"Server mengirim header Set-Cookie pada HTTP response pertama",
				"Browser menyimpan Cookie ID di cookie file perangkat user",
				"Pada request berikutnya, browser menyertakan header Cookie",
				"Server mencocokkan Cookie ID dengan back-end database"
			],
			"explanation": "KONSEP: Alur cookies dari kunjungan pertama sampai kunjungan berikutnya.\n\nURUTAN:\n1) Kunjungan pertama: server membuat ID unik (mis. 1678) dan mengirimnya lewat header 'Set-Cookie: 1678'.\n2) Browser menyimpan ID itu di cookie file perangkat user.\n3) Request berikutnya ke situs yang sama: browser otomatis menambahkan header 'Cookie: 1678'.\n4) Server mencocokkan 1678 di back-end database untuk mengenali user dan menampilkan data miliknya.\n\nTIPS: Server memberi, browser menyimpan, browser mengirim balik, server mencocokkan."
		}
	]

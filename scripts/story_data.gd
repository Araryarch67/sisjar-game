class_name StoryData
extends RefCounted

# Lore "Packet Quest: Pemburu Jalur Ley".
# Di Benua Nusantara Lama, kehidupan bergantung pada JALUR LEY: urat cahaya yang membawa pesan
# antar-desa dalam butiran kecil bernama "paket mana". Aturannya sama persis dengan jaringan
# komputer, dan para Pemburu Sinyal harus memahaminya untuk melawan monster yang lahir dari
# jalur yang rusak. Tiap wilayah = satu bab materi Jarkom = satu monster.
# Format baris dialog: [speaker_id, teks]. speaker_id juga id model 3D-nya.

const SPEAKERS := {
	"arpa": {"name": "TETUA ARPA", "color": Color("#c9b27c")},
	"bit": {"name": "ARGA", "color": Color("#8fd3c7")},
	"ch1": {"name": "GOLEM PENYUMBAT", "color": Color("#d9a441")},
	"ch2": {"name": "ARWAH PENYESAT", "color": Color("#b48ad9")},
	"ch3": {"name": "NAGA KEMACETAN", "color": Color("#e0703a")},
	"final": {"name": "SANG LAG", "color": Color("#d94a4a")},
}


static func get_prologue() -> Array:
	return [
		["arpa", "Dahulu, seluruh desa di Benua Nusantara Lama saling bicara lewat Jalur Ley: urat cahaya di bawah tanah yang membawa pesan dalam butiran kecil bernama paket mana."],
		["arpa", "Setiap paket punya aturan. Ukurannya dihitung dalam bit, lajunya dibatasi jalur, dan ia harus singgah di batu penerus sebelum melanjutkan perjalanan."],
		["arpa", "Tapi sesuatu bernama SANG LAG merusak jalur-jalur itu. Dari jalur yang rusak lahirlah monster. Pesan hilang, desa-desa terputus."],
		["bit", "Lalu kenapa Tetua memanggilku? Aku hanya pemburu biasa."],
		["arpa", "Karena monster jalur tidak bisa dilukai pedang saja, Arga. Mereka hanya runtuh oleh pemburu yang MEMAHAMI hukum jalur."],
		["arpa", "Di tiap gerbang batu, pilih jawaban yang benar dan seranglah. Salah memilih, dan monster itu akan melukaimu."],
		["bit", "Kalau begitu ajari aku hukumnya sambil berburu. Aku berangkat sekarang."],
	]


static func get_intro(stage_id: String) -> Array:
	match stage_id:
		"ch1":
			return [
				["arpa", "Wilayah pertama: HUTAN KABUT, persimpangan jalur ley tertua. Di sini paket mana singgah dari batu penerus ke batu penerus."],
				["arpa", "Ingat hukum pertama: batu penerus menyimpan paket UTUH dulu, baru meneruskannya. Itu store-and-forward. Hitung waktunya dengan teliti."],
				["ch1", "GRRR... SEMUA PAKET HARUS LEWAT CELAH SEMPITKU. SECEPAT APA PUN JALUR KALIAN, AKULAH BATASNYA!"],
				["bit", "Golem Penyumbat. Throughput ditentukan jalur paling sempit, dan jalur itu kamu. Berarti kamu yang harus kujatuhkan."],
			]
		"ch2":
			return [
				["arpa", "Hutan Kabut kembali tenang. Sekarang LEMBAH GEMA, tempat para pengelana menanyakan nama tujuan dan dijawab dengan alamat."],
				["arpa", "Di lembah ini nama harus diterjemahkan menjadi alamat sebelum pesan dikirim. Ingatan para penjaga (cache) bisa menghemat banyak perjalanan."],
				["ch2", "Hihihi... tanyakan arah padaku. Akan kujawab dengan alamat palsu, dan pesanmu tak akan pernah tiba..."],
				["bit", "Arwah Penyesat. Aku tahu urutan pertanyaan resolver. Bisikanmu tidak akan menipuku."],
			]
		"ch3":
			return [
				["arpa", "PADANG BARA. Di sini para kurir jalur berjanji mengantar setiap pesan utuh dan berurutan, apa pun yang terjadi."],
				["arpa", "Tanda terima, batas waktu, jendela kiriman, pengendalian kemacetan. Satu salah langkah, seluruh jalur bisa tersumbat."],
				["ch3", "AKAN KUSEMBURKAN PAKET SAMPAI SEMUA PENAMPUNG MELUAP! JENDELAMU AKAN KUBAKAR SAMPAI TINGGAL SATU!"],
				["bit", "Naga Kemacetan. Tiga tanda terima ganda pun aku tahu cara memulihkannya. Ayo!"],
			]
		"final":
			return [
				["arpa", "Ini NGARAI SENJA, jantung semua jalur ley. Sang Lag bersarang di sini."],
				["final", "Pemburu kecil... kau kira beberapa hukum jalur cukup untuk melawanku? Aku hidup di SETIAP lapisan."],
				["bit", "Aku tidak sekadar menghafal hukumnya. Aku memahaminya. Semua lapisan akan kupakai melawanmu."],
				["arpa", "Semua soal dari tiga wilayah akan muncul. Tenang, baca jebakannya, dan buru dia!"],
			]
	return []


static func get_victory_text(stage_id: String) -> String:
	match stage_id:
		"ch1":
			return "Golem Penyumbat runtuh! Paket mana kembali mengalir di Hutan Kabut. Tetua ARPA: \"Kau sudah paham delay dan throughput. Lembah Gema menunggu.\""
		"ch2":
			return "Arwah Penyesat lenyap! Para pengelana kembali menemukan alamat yang benar. Tetua ARPA: \"Bagus. Padang Bara berikutnya.\""
		"ch3":
			return "Naga Kemacetan tumbang! Jalur kembali adil berbagi aliran. Tetua ARPA: \"Tinggal satu: Sang Lag di Ngarai Senja.\""
		"final":
			return "SANG LAG musnah! Jalur Ley menyala dari ujung barat sampai timur. Arga kini bergelar PEMBURU AGUNG JALUR LEY."
	return "Jalur ley berhasil dipulihkan!"


static func get_defeat_text(stage_id: String) -> String:
	var boss: String = SPEAKERS.get(stage_id, SPEAKERS["ch1"])["name"]
	return "%s masih berdiri... Tetua ARPA: \"Mundur dulu, Arga. Baca Grimoire, latih soal yang salah lewat Drill, lalu buru lagi!\"" % boss


static func get_theme(stage_id: String) -> Dictionary:
	# Per-region sky, fog and sunlight; "accent" colors the rune gates and UI highlights.
	match stage_id:
		"ch2":
			return {"region": "LEMBAH GEMA", "sky": Color("#7d8a9c"), "fog": Color("#b7b9bf"), "fog_density": 0.03, "sun": Color("#ffe6c7"), "sun_energy": 1.2, "accent": Color("#b48ad9")}
		"ch3":
			return {"region": "PADANG BARA", "sky": Color("#8a6a52"), "fog": Color("#a57856"), "fog_density": 0.025, "sun": Color("#ffb37a"), "sun_energy": 1.6, "accent": Color("#f0a040")}
		"final":
			return {"region": "NGARAI SENJA", "sky": Color("#3a2440"), "fog": Color("#6b3a3a"), "fog_density": 0.03, "sun": Color("#ff8a5c"), "sun_energy": 1.3, "accent": Color("#e05050")}
	return {"region": "HUTAN KABUT", "sky": Color("#6f8a86"), "fog": Color("#8a9690"), "fog_density": 0.035, "sun": Color("#e8efe6"), "sun_energy": 1.0, "accent": Color("#7fd1c0")}

class_name QuestionBank
extends RefCounted

# Aggregates all 92 questions (30 Ch1 + 30 Ch2 + 32 Ch3), defines Boss Stages, and evaluates all 4 question types.

static func get_stages() -> Array:
	return [
		{
			"id": "ch1",
			"chapter_label": "CHAPTER 1",
			"boss_name": "THE BOTTLENECK GOLEM",
			"subtitle": "Network Core, Delay, Throughput & Security",
			"desc": "Delay (d_trans, d_prop), Store-and-Forward, Traffic Intensity, Circuit vs Packet, Protocol Stack, dan Network Security.",
			"boss_hp": 220,
			"boss_atk": 16,
			"std_count": 12,
			"lv": "LV.1"
		},
		{
			"id": "ch2",
			"chapter_label": "CHAPTER 2",
			"boss_name": "THE RESOLVER WRAITH",
			"subtitle": "Application Layer: HTTP, DNS, MIME & Socket",
			"desc": "HTTP Fetch Time, Conditional GET, Accept-Language q-value, Cookies, Web Cache, MIME, DNS Caching, dan TCP/UDP Socket.",
			"boss_hp": 240,
			"boss_atk": 18,
			"std_count": 12,
			"lv": "LV.2"
		},
		{
			"id": "ch3",
			"chapter_label": "CHAPTER 3",
			"boss_name": "THE CONGESTION DRAGON",
			"subtitle": "Transport Layer: RDT, TCP ACK, RTT & Reno",
			"desc": "Demux 2-tuple vs 4-tuple, Checksum, RDT, Sliding Window, RFC 5681 ACK, EstimatedRTT/DevRTT, Tahoe vs Reno, dan TCP Fairness.",
			"boss_hp": 260,
			"boss_atk": 20,
			"std_count": 12,
			"lv": "LV.3"
		},
		{
			"id": "final",
			"chapter_label": "FINAL BOSS",
			"boss_name": "THE OVERLORD OF RFC",
			"subtitle": "Ujian Campuran Ch 1–3 + Anti-Jebakan",
			"desc": "Gabungan soal acak dari seluruh Chapter 1, 2 & 3 dengan fokus hitungan cepat dan soal jebakan ujian!",
			"boss_hp": 320,
			"boss_atk": 22,
			"std_count": 15,
			"lv": "BOSS"
		}
	]


static func get_stage_by_id(stage_id: String) -> Dictionary:
	for s in get_stages():
		if s["id"] == stage_id:
			return s
	return get_stages()[0]


static func get_all_questions() -> Array:
	var all: Array = []
	all.append_array(QuestionsCh1.get_questions())
	all.append_array(QuestionsCh2.get_questions())
	all.append_array(QuestionsCh3.get_questions())
	return all


static func get_questions_for_chapter(chapter_id: String) -> Array:
	match chapter_id:
		"ch1":
			return QuestionsCh1.get_questions()
		"ch2":
			return QuestionsCh2.get_questions()
		"ch3":
			return QuestionsCh3.get_questions()
		"final":
			return get_all_questions()
		_:
			return get_all_questions()


static func get_chapter_total_count(stage_id: String) -> int:
	return get_questions_for_chapter(stage_id).size()


static func build_session_questions(stage_id: String, marathon: bool) -> Array:
	var pool: Array = get_questions_for_chapter(stage_id).duplicate(true)
	pool.shuffle()
	if stage_id == "final":
		var target_count: int = 30 if marathon else 15
		# Ensure a balanced mix of all 4 types for Final Boss
		return _pick_balanced(pool, target_count)
	if marathon:
		return pool
	var stage := get_stage_by_id(stage_id)
	var count: int = int(stage.get("std_count", 12))
	return _pick_balanced(pool, count)


static func build_mistake_session(mistake_ids: Array) -> Array:
	var all := get_all_questions()
	var selected: Array = []
	for q in all:
		if mistake_ids.has(q["id"]):
			selected.append(q.duplicate(true))
	selected.shuffle()
	return selected


static func _pick_balanced(pool: Array, target_count: int) -> Array:
	# Guarantees all 4 question types (mcq, multi, order, short) appear in every battle!
	if pool.size() <= target_count:
		return pool
	var buckets := {"mcq": [], "multi": [], "order": [], "short": []}
	for q in pool:
		var t: String = q["type"]
		if buckets.has(t):
			buckets[t].append(q)
	var picked: Array = []
	var used_ids: Dictionary = {}
	var quotas := {
		"short": maxi(2, int(round(target_count * 0.30))),
		"mcq": maxi(2, int(round(target_count * 0.30))),
		"multi": maxi(2, int(round(target_count * 0.22))),
		"order": maxi(2, int(round(target_count * 0.18))),
	}
	for t in ["short", "mcq", "multi", "order"]:
		var taken := 0
		for q in buckets[t]:
			if taken >= quotas[t] or picked.size() >= target_count:
				break
			picked.append(q)
			used_ids[q["id"]] = true
			taken += 1
	for q in pool:
		if picked.size() >= target_count:
			break
		if not used_ids.has(q["id"]):
			picked.append(q)
			used_ids[q["id"]] = true
	picked.shuffle()
	return picked


const TYPE_ORDER := {"mcq": 0, "multi": 1, "order": 2, "short": 3}

# Session order: single choice, multi choice, ordering, then short answer; easy to hard within each type.
static func sort_for_session(qs: Array) -> Array:
	var out := qs.duplicate()
	out.sort_custom(func(a, b):
		var ta: int = TYPE_ORDER.get(a["type"], 9)
		var tb: int = TYPE_ORDER.get(b["type"], 9)
		if ta != tb:
			return ta < tb
		var la := int(a.get("level", 2))
		var lb := int(b.get("level", 2))
		if la != lb:
			return la < lb
		return str(a["id"]) < str(b["id"]))
	return out


static func shuffle_options(q: Dictionary) -> Dictionary:
	# The bank stores most correct answers at index 1; shuffling per run removes that position bias.
	if not (q["type"] in ["mcq", "multi"]):
		return q
	var order: Array = range(q["options"].size())
	order.shuffle()
	var out := q.duplicate(true)
	out["options"] = order.map(func(i): return q["options"][i])
	if q["type"] == "mcq":
		out["answer"] = order.find(int(q["answer"]))
	else:
		out["answers"] = q["answers"].map(func(a): return order.find(int(a)))
	return out


static func check_short_answer(q: Dictionary, raw_input: String) -> bool:
	var cleaned := raw_input.strip_edges().to_lower()
	if cleaned == "":
		return false
	var norm := cleaned.replace(",", ".").replace(" ", "")
	var norm_alnum := cleaned.replace("-", "").replace(" ", "").replace("(", "").replace(")", "")
	var accepted: Array = q.get("answers", [])
	for ans in accepted:
		var a_raw := str(ans).strip_edges().to_lower()
		var a_norm := a_raw.replace(",", ".").replace(" ", "")
		var a_alnum := a_raw.replace("-", "").replace(" ", "").replace("(", "").replace(")", "")
		if norm == a_norm or (not bool(q.get("numeric", false)) and norm_alnum == a_alnum):
			return true
	if bool(q.get("numeric", false)):
		var num_str := ""
		for i in range(norm.length()):
			var ch := norm.substr(i, 1)
			if ch in "0123456789.-":
				num_str += ch
			elif num_str != "":
				break
		var candidates: Array = []
		if num_str.is_valid_float():
			candidates.append(num_str.to_float())
		# Indonesian thousands separator ("2.000" -> 2000) only when the digits are grouped like one;
		# "0.001" must stay 0.001 so a seconds-instead-of-ms answer is not accepted.
		var thousands := RegEx.create_from_string("^-?[1-9]\\d{0,2}(\\.\\d{3})+$")
		if thousands.search(num_str) != null:
			candidates.append(num_str.replace(".", "").to_float())
		var tol := float(q.get("tolerance", 0.01))
		for user_val in candidates:
			for ans in accepted:
				var a_str := str(ans).replace(",", ".")
				if a_str.is_valid_float():
					if absf(float(user_val) - a_str.to_float()) <= tol:
						return true
	return false


static func get_type_label(q_type: String) -> String:
	match q_type:
		"mcq":
			return "PILIHAN GANDA"
		"multi":
			return "MULTIPLE SELECT"
		"order":
			return "URUTKAN JAWABAN"
		"short":
			return "ISIAN SINGKAT"
		_:
			return "SOAL"


static func format_correct_answer(q: Dictionary) -> String:
	match q["type"]:
		"mcq":
			var idx: int = int(q["answer"])
			var letter := String.chr(65 + idx)
			return "Jawaban Benar: [%s] %s" % [letter, q["options"][idx]]
		"multi":
			var parts: Array = []
			for idx in q["answers"]:
				var letter := String.chr(65 + int(idx))
				parts.append("[%s] %s" % [letter, q["options"][int(idx)]])
			return "Jawaban Benar:\n• " + "\n• ".join(parts)
		"order":
			var lines: Array = []
			for i in range(q["items"].size()):
				lines.append("%d. %s" % [i + 1, q["items"][i]])
			return "Urutan Benar:\n" + "\n".join(lines)
		"short":
			var unit: String = str(q.get("unit", ""))
			var first_ans: String = str(q["answers"][0])
			if unit != "" and not unit.begins_with("("):
				return "Jawaban Benar: %s %s" % [first_ans, unit]
			return "Jawaban Benar: %s" % first_ans
		_:
			return ""

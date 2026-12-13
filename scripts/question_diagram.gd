class_name QuestionDiagram
extends Control

# Retro 16-bit Pixel-Art Network Diagram Renderer
# Automatically draws a tailored visual diagram for every Jarkom Ch 1-3 question topic!

var current_q: Dictionary = {}

const C_BG := Color("#0d0a1f")
const C_GRID := Color("#1c163b")
const C_BOX := Color("#231c47")
const C_BORDER := Color("#7b6fc2")
const C_CYAN := Color("#5ce1e6")
const C_GOLD := Color("#ffd24c")
const C_GREEN := Color("#52e081")
const C_RED := Color("#ff5c77")
const C_PURPLE := Color("#c28bff")
const C_ORANGE := Color("#f97316")
const C_WHITE := Color("#f4f1ff")
const C_MUTED := Color("#9e95c7")


func _ready() -> void:
	custom_minimum_size = Vector2(0, 200)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _process(_delta: float) -> void:
	# Packets flow along every arrow, so the diagram needs a redraw each frame while shown
	if is_visible_in_tree():
		queue_redraw()


func set_question(q: Dictionary) -> void:
	current_q = q
	queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 40 or h < 40:
		return

	# Monitor background + pixel grid
	draw_rect(Rect2(0, 0, w, h), C_BG, true)
	var step := 16.0
	var gx := step
	while gx < w:
		draw_line(Vector2(gx, 0), Vector2(gx, h), C_GRID, 1.0)
		gx += step
	var gy := step
	while gy < h:
		draw_line(Vector2(0, gy), Vector2(w, gy), C_GRID, 1.0)
		gy += step
	draw_rect(Rect2(1, 1, w - 2, h - 2), C_BORDER, false, 2.0)

	var topic: String = str(current_q.get("topic", "")).to_lower()
	var qid: String = str(current_q.get("id", ""))

	# Route to the best visual diagram for this question
	if "shared core" in topic:
		_draw_shared_core(w, h)
	elif "karavan" in topic:
		_draw_caravan(w, h)
	elif "queuing" in topic or "traffic intensity" in topic:
		_draw_queuing_graph(w, h)
	elif "circuit" in topic:
		_draw_switching(w, h)
	elif "protocol stack" in topic:
		_draw_protocol_stack(w, h)
	elif "security" in topic:
		_draw_security(w, h)
	elif "transmission" in topic or "propagation" in topic or "store-and-forward" in topic or "throughput" in topic or "pipelined" in topic or "upgrade" in topic or "delay" in topic or "konversi" in topic:
		_draw_link_topology(w, h, topic)
	elif "web cache" in topic:
		_draw_web_cache(w, h)
	elif "dns" in topic:
		_draw_dns_cache(w, h)
	elif "cookie" in topic:
		_draw_cookies(w, h)
	elif "mime" in topic:
		_draw_mime(w, h)
	elif "socket" in topic:
		_draw_socket(w, h)
	elif "http" in topic or "accept-language" in topic:
		_draw_http_timeline(w, h, topic)
	elif "demux" in topic or "demultiplexing" in topic:
		_draw_demux(w, h)
	elif "checksum" in topic:
		_draw_checksum(w, h)
	elif "sliding" in topic:
		_draw_sliding_window(w, h)
	elif "rfc 5681" in topic or "cumulative ack" in topic:
		_draw_rfc_ack(w, h)
	elif "tahoe" in topic or "reno" in topic or "congestion" in topic:
		_draw_congestion_graph(w, h)
	elif "fairness" in topic:
		_draw_fairness(w, h)
	elif "rtt" in topic or "timeout" in topic:
		_draw_rtt_timeline(w, h)
	elif "rdt" in topic or "flow control" in topic or "header tcp" in topic:
		_draw_rdt_tcp(w, h, topic)
	else:
		_draw_link_topology(w, h, qid)


# ==============================================================================
# HELPER DRAWING PRIMITIVES
# ==============================================================================

func _font() -> Font:
	var f := RetroTheme.get_body_font()
	return f if f != null else ThemeDB.fallback_font


func _draw_box(rect: Rect2, label: String, border_col: Color = C_CYAN, fill_col: Color = C_BOX, text_col: Color = C_WHITE) -> void:
	draw_rect(rect, fill_col, true)
	draw_rect(rect, border_col, false, 2.0)
	var lines := label.split("\n")
	var lh := 13.0
	var y0 := rect.get_center().y - (lines.size() - 1) * lh * 0.5
	for i in lines.size():
		_draw_centered_text(Vector2(rect.get_center().x, y0 + i * lh), lines[i], text_col, 11)
	var kind := _device_kind(label)
	if kind != "" and rect.position.y >= 30.0:
		_draw_device(Vector2(rect.get_center().x, rect.position.y - 14.0), kind, border_col)


func _device_kind(label: String) -> String:
	var l := label.to_upper()
	if "ROUTER" in l or l == "RTR":
		return "router"
	if "CACHE" in l:
		return "cache"
	if "SERVER" in l or "SRV" in l or "DNS" in l:
		return "server"
	if "HOST" in l or "CLIENT" in l or "CLI" in l or "BROWSER" in l or "SENDER" in l or "RECEIVER" in l:
		return "pc"
	return ""


# Small device icons drawn above boxes so routers, hosts and servers read at a glance.
func _draw_device(c: Vector2, kind: String, col: Color) -> void:
	match kind:
		"router":
			draw_circle(c, 11.0, Color("#2c2254"))
			draw_arc(c, 11.0, 0.0, TAU, 24, col, 2.0)
			for d in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
				var tip: Vector2 = c + d * 7.0
				draw_line(c + d * 2.0, tip, col, 2.0)
				var perp := Vector2(-d.y, d.x)
				draw_colored_polygon(PackedVector2Array([tip + d * 2.0, tip - d * 1.5 + perp * 3.0, tip - d * 1.5 - perp * 3.0]), col)
		"pc":
			draw_rect(Rect2(c.x - 11, c.y - 10, 22, 14), Color("#10182e"), true)
			draw_rect(Rect2(c.x - 11, c.y - 10, 22, 14), col, false, 2.0)
			draw_line(Vector2(c.x, c.y + 4), Vector2(c.x, c.y + 8), col, 2.0)
			draw_line(Vector2(c.x - 6, c.y + 9), Vector2(c.x + 6, c.y + 9), col, 2.0)
		"server":
			for i in 3:
				var r := Rect2(c.x - 10, c.y - 11 + i * 7.5, 20, 6)
				draw_rect(r, Color("#10182e"), true)
				draw_rect(r, col, false, 1.5)
				draw_circle(Vector2(r.position.x + 15, r.position.y + 3), 1.3, C_GREEN)
		"cache":
			draw_rect(Rect2(c.x - 10, c.y - 7, 20, 14), Color("#10182e"), true)
			draw_line(Vector2(c.x - 10, c.y - 7), Vector2(c.x - 10, c.y + 7), col, 2.0)
			draw_line(Vector2(c.x + 10, c.y - 7), Vector2(c.x + 10, c.y + 7), col, 2.0)
			# Flattened arcs give the database-cylinder look
			draw_set_transform(Vector2(c.x, c.y - 7), 0.0, Vector2(1.0, 0.35))
			draw_arc(Vector2.ZERO, 10.0, 0.0, TAU, 20, col, 2.0)
			draw_set_transform(Vector2(c.x, c.y + 7), 0.0, Vector2(1.0, 0.35))
			draw_arc(Vector2.ZERO, 10.0, 0.0, PI, 12, col, 2.0)
			draw_set_transform(Vector2.ZERO)


func _draw_centered_text(pos: Vector2, text: String, col: Color, fsize: int = 11) -> void:
	var f := _font()
	var sz := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize)
	draw_string(f, Vector2(pos.x - sz.x * 0.5, pos.y + sz.y * 0.3), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, col)


func _draw_arrow(p1: Vector2, p2: Vector2, col: Color = C_GOLD, width: float = 2.0) -> void:
	draw_line(p1, p2, col, width)
	var dir := (p2 - p1).normalized()
	var perp := Vector2(-dir.y, dir.x)
	var tip := p2
	var a := tip - dir * 8.0 + perp * 4.5
	var b := tip - dir * 8.0 - perp * 4.5
	draw_colored_polygon(PackedVector2Array([tip, a, b]), col)
	# A packet travelling along the link shows the direction of the data flow
	var length := p1.distance_to(p2)
	if length > 30.0:
		var t := fmod(Time.get_ticks_msec() / 1000.0 * 70.0 / length + p1.x * 0.01, 1.0)
		var pos := p1.lerp(p2, t)
		draw_rect(Rect2(pos - Vector2(4, 4), Vector2(8, 8)), C_WHITE, true)
		draw_rect(Rect2(pos - Vector2(4, 4), Vector2(8, 8)), col, false, 1.5)


# ==============================================================================
# 18 TOPIC-SPECIFIC PIXEL DIAGRAMS
# ==============================================================================

func _draw_shared_core(w: float, h: float) -> void:
	# Visually proves WHY only Core Link R is divided by N, while Rs & Rc are dedicated!
	var cx := w * 0.5
	var cy := h * 0.52
	_draw_centered_text(Vector2(cx, 14), "TOPOLOGI SHARED CORE (N PASANG CLIENT-SERVER)", C_GOLD, 11)

	# 3 representative servers on left (dedicated Rs each)
	var ys := [36.0, cy, h - 22.0]
	var r1 := Vector2(cx - 105, cy)
	var r2 := Vector2(cx + 105, cy)
	for i in range(3):
		var sy: float = ys[i]
		_draw_box(Rect2(24, sy - 11, 78, 22), "SRV %d" % (i + 1) if i < 2 else "SRV N", C_CYAN)
		draw_line(Vector2(102, sy), Vector2(r1.x - 18, cy), C_CYAN, 2.0)
		_draw_box(Rect2(w - 102, sy - 11, 78, 22), "CLI %d" % (i + 1) if i < 2 else "CLI N", C_GREEN)
		draw_line(Vector2(r2.x + 18, cy), Vector2(w - 102, sy), C_GREEN, 2.0)

	_draw_centered_text(Vector2(150, 30), "Rs (khusus 1 srv)", C_CYAN, 10)
	_draw_centered_text(Vector2(w - 150, 30), "Rc (khusus 1 cli)", C_GREEN, 10)

	# Routers + Shared Core Pipe in center
	_draw_box(Rect2(r1.x - 20, cy - 16, 40, 32), "RTR", C_GOLD, Color("#2c2254"), C_GOLD)
	_draw_box(Rect2(r2.x - 20, cy - 16, 40, 32), "RTR", C_GOLD, Color("#2c2254"), C_GOLD)
	draw_rect(Rect2(r1.x + 20, cy - 8, (r2.x - r1.x) - 40, 16), Color("#5c1f2c"), true)
	draw_rect(Rect2(r1.x + 20, cy - 8, (r2.x - r1.x) - 40, 16), C_RED, false, 2.0)
	_draw_centered_text(Vector2(cx, cy), "CORE LINK R (DIBAGI N!)", C_GOLD, 10)
	_draw_centered_text(Vector2(cx, h - 14), "Jatah tiap pasang = min(Rs, Rc, R / N)", C_WHITE, 10)


func _draw_link_topology(w: float, h: float, topic: String) -> void:
	var cx := w * 0.5
	var cy := h * 0.55
	var title := "JALUR TRANSMISI & PROPAGASI PAKET"
	if "throughput" in topic or "upgrade" in topic:
		title = "THROUGHPUT SERI (DIBATASI BOTTLENECK LINK)"
	elif "store-and-forward" in topic:
		title = "STORE-AND-FORWARD (TERIMA PENUH LALU KIRIM)"
	elif "pipelined" in topic:
		title = "PIPELINED FILE TRANSFER (FILE F DIPECAH PAKET)"
	_draw_centered_text(Vector2(cx, 16), title, C_GOLD, 11)

	var x1 := 48.0
	var x2 := cx - 40.0
	var x3 := cx + 40.0
	var x4 := w - 128.0
	_draw_box(Rect2(x1, cy - 18, 80, 36), "HOST A", C_CYAN)
	_draw_box(Rect2(x2 - 26, cy - 18, 64, 36), "ROUTER", C_GOLD)
	_draw_box(Rect2(x4, cy - 18, 80, 36), "HOST B", C_GREEN)

	_draw_arrow(Vector2(x1 + 80, cy), Vector2(x2 - 26, cy), C_CYAN, 3.0)
	_draw_arrow(Vector2(x2 + 38, cy), Vector2(x4, cy), C_ORANGE, 3.0)

	_draw_centered_text(Vector2((x1 + 80 + x2 - 26) * 0.5, cy + 16), "Link 1 (R1, d1)", C_CYAN, 10)
	_draw_centered_text(Vector2((x2 + 38 + x4) * 0.5, cy + 16), "Link 2 (R2, d2)", C_ORANGE, 10)
	_draw_centered_text(Vector2(cx, h - 14), "d_trans = L/R (bits/bps)  |  d_prop = d/s (m / m/s)", C_MUTED, 10)


func _draw_caravan(w: float, h: float) -> void:
	var cx := w * 0.5
	var cy := h * 0.56
	_draw_centered_text(Vector2(cx, 16), "ANALOGI KARAVAN MOBIL & GERBANG TOL", C_GOLD, 11)
	draw_line(Vector2(24, cy + 18), Vector2(w - 24, cy + 18), C_MUTED, 2.0)

	# Tollbooth in middle
	_draw_box(Rect2(cx - 24, cy - 26, 48, 44), "TOL", C_RED, Color("#471925"), C_GOLD)
	# Car 1 already PAST tollbooth!
	_draw_box(Rect2(cx + 46, cy - 6, 46, 20), "CAR 1", C_GREEN, Color("#173d2c"), C_WHITE)
	_draw_centered_text(Vector2(cx + 69, cy - 18), "SUDAH KELUAR!", C_GREEN, 9)
	# Remaining N-1 cars queuing on left
	for i in range(3):
		var bx := cx - 86 - i * 56
		_draw_box(Rect2(bx, cy - 6, 46, 20), "CAR %d" % (i + 2), C_CYAN)
	_draw_centered_text(Vector2(cx - 120, cy - 18), "SISA = N - 1 MOBIL", C_GOLD, 10)
	_draw_centered_text(Vector2(cx, h - 14), "Cek kapan stopwatch mulai! Jangan terjebak hitung N penuh!", C_MUTED, 10)


func _draw_queuing_graph(w: float, h: float) -> void:
	var cx := w * 0.5
	_draw_centered_text(Vector2(cx, 15), "GRAFIK QUEUING DELAY vs TRAFFIC INTENSITY (I = La/R)", C_GOLD, 11)
	var ox := cx - 150.0
	var oy := h - 26.0
	var gx_end := cx + 150.0
	var gy_top := 32.0

	# Axes
	_draw_arrow(Vector2(ox, oy), Vector2(gx_end, oy), C_WHITE, 2.0)
	_draw_arrow(Vector2(ox, oy), Vector2(ox, gy_top), C_WHITE, 2.0)
	_draw_centered_text(Vector2(gx_end + 18, oy), "I", C_WHITE, 11)
	_draw_centered_text(Vector2(ox - 42, gy_top + 12), "Delay", C_WHITE, 10)

	# Asymptote at I = 1
	var asym_x := ox + 200.0
	var dy := gy_top
	while dy < oy:
		draw_line(Vector2(asym_x, dy), Vector2(asym_x, minf(dy + 6.0, oy)), C_RED, 2.0)
		dy += 11.0
	_draw_centered_text(Vector2(asym_x, oy + 12), "I = 1 (Asimtot)", C_RED, 10)
	_draw_centered_text(Vector2(ox + 85, oy + 12), "I < 1 (Stabil)", C_GREEN, 10)
	_draw_centered_text(Vector2(asym_x + 58, cy_mid(gy_top, oy)), "I > 1\nOVERFLOW!", C_RED, 10)

	# Exponential curve approaching asymptote
	var pts := PackedVector2Array()
	for i in range(28):
		var t: float = float(i) / 28.0
		var px: float = ox + t * 194.0
		var py: float = oy - (1.0 / maxf(0.08, 1.0 - t) - 1.0) * 6.5
		py = maxf(gy_top + 2.0, py)
		pts.append(Vector2(px, py))
	draw_polyline(pts, C_CYAN, 3.0)


func cy_mid(a: float, b: float) -> float:
	return (a + b) * 0.5


func _draw_switching(w: float, h: float) -> void:
	var cx := w * 0.5
	_draw_centered_text(Vector2(cx, 15), "CIRCUIT SWITCHING (RESERVASI) vs PACKET SWITCHING (ON-DEMAND)", C_GOLD, 11)
	# Left: Circuit Switching fixed lanes
	var lx := 36.0
	var bw := cx - 56.0
	draw_rect(Rect2(lx, 32, bw, 76), C_BOX, true)
	draw_rect(Rect2(lx, 32, bw, 76), C_ORANGE, false, 2.0)
	_draw_centered_text(Vector2(lx + bw * 0.5, 44), "CIRCUIT (FDM/TDM)", C_ORANGE, 10)
	for i in range(3):
		var ry := 56.0 + i * 16.0
		draw_rect(Rect2(lx + 10, ry, bw - 20, 12), C_ORANGE if i < 2 else Color("#2f2952"), true)
		_draw_centered_text(Vector2(lx + bw * 0.5, ry + 6), "User %d (Tetap)" % (i + 1) if i < 2 else "Sisa (Terbuang)", C_BG if i < 2 else C_MUTED, 9)

	# Right: Packet Switching shared pipe
	var rx := cx + 20.0
	draw_rect(Rect2(rx, 32, bw, 76), C_BOX, true)
	draw_rect(Rect2(rx, 32, bw, 76), C_CYAN, false, 2.0)
	_draw_centered_text(Vector2(rx + bw * 0.5, 44), "PACKET (STAT. MUX)", C_CYAN, 10)
	var cols := [C_CYAN, C_GREEN, C_GOLD, C_CYAN, C_PURPLE, C_GREEN]
	for i in range(cols.size()):
		var px := rx + 12 + i * ((bw - 24) / 6.0)
		draw_rect(Rect2(px, 64, ((bw - 24) / 6.0) - 4, 24), cols[i], true)
	_draw_centered_text(Vector2(rx + bw * 0.5, 98), "Berbagi link on-demand", C_WHITE, 9)


func _draw_protocol_stack(w: float, h: float) -> void:
	var cx := w * 0.5
	_draw_centered_text(Vector2(cx, 14), "INTERNET PROTOCOL STACK: HOST (5 LAYER) vs ROUTER (3 LAYER)", C_GOLD, 11)
	var layers := ["5. Application", "4. Transport", "3. Network", "2. Link", "1. Physical"]
	var lcols := [C_PURPLE, C_CYAN, C_GOLD, C_GREEN, C_ORANGE]
	for i in range(5):
		var y := 26.0 + i * 20.0
		_draw_box(Rect2(cx - 210, y, 165, 18), layers[i], lcols[i], C_BOX, lcols[i])
		if i >= 2:
			_draw_box(Rect2(cx + 45, y, 165, 18), layers[i], lcols[i], C_BOX, lcols[i])
	_draw_centered_text(Vector2(cx - 127, h - 8), "END SYSTEM (HOST)", C_CYAN, 9)
	_draw_centered_text(Vector2(cx + 127, h - 8), "ROUTER (3 TERBAWAH)", C_GOLD, 9)


func _draw_security(w: float, h: float) -> void:
	var cx := w * 0.5
	var cy := h * 0.56
	_draw_centered_text(Vector2(cx, 16), "NETWORK SECURITY: SNIFFING / SPOOFING / MITM / DDOS", C_RED, 11)
	_draw_box(Rect2(44, cy - 18, 86, 36), "CLIENT", C_CYAN)
	_draw_box(Rect2(cx - 56, cy - 22, 112, 44), "ATTACKER\n[?]", C_RED, Color("#471925"), C_GOLD)
	_draw_box(Rect2(w - 130, cy - 18, 86, 36), "SERVER", C_GREEN)
	_draw_arrow(Vector2(130, cy), Vector2(cx - 56, cy), C_CYAN, 2.0)
	_draw_arrow(Vector2(cx + 56, cy), Vector2(w - 130, cy), C_RED, 2.0)
	_draw_centered_text(Vector2(cx, h - 14), "Pasif = Sniffing  |  Aktif = Spoofing, MITM, DDoS Botnet", C_MUTED, 10)


func _draw_http_timeline(w: float, h: float, topic: String) -> void:
	var cx := w * 0.5
	var title := "HTTP FETCH TIME = 2 x RTT + d_trans"
	if "conditional" in topic:
		title = "HTTP CONDITIONAL GET (If-Modified-Since)"
	elif "accept-language" in topic:
		title = "NEGOSIASI HEADER: Accept-Language & q-value (default 1.0)"
	_draw_centered_text(Vector2(cx, 15), title, C_GOLD, 11)
	var lx := cx - 145.0
	var rx := cx + 145.0
	draw_line(Vector2(lx, 32), Vector2(lx, h - 14), C_CYAN, 3.0)
	draw_line(Vector2(rx, 32), Vector2(rx, h - 14), C_GREEN, 3.0)
	_draw_centered_text(Vector2(lx, 26), "CLIENT", C_CYAN, 10)
	_draw_centered_text(Vector2(rx, 26), "SERVER", C_GREEN, 10)
	_draw_arrow(Vector2(lx + 4, 46), Vector2(rx - 4, 58), C_GOLD, 2.0)
	_draw_arrow(Vector2(rx - 4, 62), Vector2(lx + 4, 74), C_GOLD, 2.0)
	_draw_centered_text(Vector2(cx, 48), "1 RTT: TCP Handshake", C_GOLD, 9)
	_draw_arrow(Vector2(lx + 4, 82), Vector2(rx - 4, 94), C_CYAN, 2.0)
	_draw_arrow(Vector2(rx - 4, 98), Vector2(lx + 4, 114), C_GREEN, 3.0)
	_draw_centered_text(Vector2(cx, 92), "1 RTT: HTTP Request + d_trans", C_GREEN, 9)


func _draw_web_cache(w: float, h: float) -> void:
	var cx := w * 0.5
	var cy := h * 0.56
	_draw_centered_text(Vector2(cx, 16), "WEB CACHE: HANYA MISS RATE (1 - p) LEWAT ACCESS LINK!", C_GOLD, 11)
	_draw_box(Rect2(30, cy - 18, 86, 36), "LAN\nCLIENTS", C_CYAN)
	_draw_box(Rect2(cx - 95, cy - 22, 100, 44), "WEB CACHE\nHit = p", C_PURPLE)
	_draw_box(Rect2(w - 118, cy - 18, 92, 36), "ORIGIN\nSERVER", C_GREEN)
	_draw_arrow(Vector2(116, cy), Vector2(cx - 95, cy), C_CYAN, 2.0)
	_draw_arrow(Vector2(cx + 5, cy), Vector2(w - 118, cy), C_RED, 3.0)
	_draw_centered_text(Vector2((cx + 5 + w - 118) * 0.5, cy - 14), "Access Link (1 - p)!", C_RED, 10)
	_draw_centered_text(Vector2(cx, h - 14), "Utilisasi = ((1 - p) * a * L) / R_access", C_MUTED, 10)


func _draw_dns_cache(w: float, h: float) -> void:
	var cx := w * 0.5
	var cy := h * 0.58
	_draw_centered_text(Vector2(cx, 16), "DNS CACHING: ROOT & TLD DILEWATI (TOTAL = 4 PESAN)", C_GOLD, 11)
	_draw_box(Rect2(36, cy - 16, 80, 32), "HOST", C_CYAN)
	_draw_box(Rect2(cx - 52, cy - 16, 104, 32), "LOCAL DNS", C_PURPLE)
	_draw_box(Rect2(w - 134, cy - 16, 102, 32), "AUTH DNS", C_GREEN)
	_draw_box(Rect2(cx + 76, 26, 94, 22), "ROOT/TLD (X)", C_RED, Color("#33141c"), C_RED)
	_draw_arrow(Vector2(116, cy - 6), Vector2(cx - 52, cy - 6), C_GOLD, 2.0)
	_draw_arrow(Vector2(cx + 52, cy - 6), Vector2(w - 134, cy - 6), C_GOLD, 2.0)
	_draw_arrow(Vector2(w - 134, cy + 8), Vector2(cx + 52, cy + 8), C_GREEN, 2.0)
	_draw_arrow(Vector2(cx - 52, cy + 8), Vector2(116, cy + 8), C_GREEN, 2.0)
	_draw_centered_text(Vector2(cx, h - 14), "(1) Host->Local  (2) Local->Auth  (3) Auth->Local  (4) Local->Host", C_MUTED, 10)


func _draw_cookies(w: float, h: float) -> void:
	var cx := w * 0.5
	var cy := h * 0.56
	_draw_centered_text(Vector2(cx, 16), "4 KOMPONEN HTTP COOKIES (BUKAN SERTIFIKAT TLS!)", C_GOLD, 11)
	_draw_box(Rect2(36, cy - 22, 110, 44), "BROWSER\n(Cookie File)", C_CYAN)
	_draw_box(Rect2(w - 156, cy - 22, 120, 44), "SERVER +\nBACK-END DB", C_GREEN)
	_draw_arrow(Vector2(w - 156, cy - 10), Vector2(146, cy - 10), C_GOLD, 2.0)
	_draw_centered_text(Vector2(cx, cy - 22), "1. Response: Set-Cookie", C_GOLD, 10)
	_draw_arrow(Vector2(146, cy + 12), Vector2(w - 156, cy + 12), C_PURPLE, 2.0)
	_draw_centered_text(Vector2(cx, cy + 24), "2. Next Request: Cookie", C_PURPLE, 10)


func _draw_mime(w: float, h: float) -> void:
	var cx := w * 0.5
	var cy := h * 0.56
	_draw_centered_text(Vector2(cx, 16), "MIME: ENCODE BINER -> TEKS 7-BIT ASCII (BASE64) LEWAT SMTP", C_GOLD, 11)
	_draw_box(Rect2(28, cy - 18, 92, 36), "GAMBAR /\nBINER", C_PURPLE)
	_draw_box(Rect2(cx - 64, cy - 20, 128, 40), "MIME BASE64\n(7-bit ASCII)", C_GOLD, Color("#332914"), C_GOLD)
	_draw_box(Rect2(w - 122, cy - 18, 94, 36), "SMTP TCP\nPENERIMA", C_GREEN)
	_draw_arrow(Vector2(120, cy), Vector2(cx - 64, cy), C_CYAN, 2.0)
	_draw_arrow(Vector2(cx + 64, cy), Vector2(w - 122, cy), C_GREEN, 2.0)
	_draw_centered_text(Vector2(cx, h - 14), "Header: Content-Type & Content-Transfer-Encoding", C_MUTED, 10)


func _draw_socket(w: float, h: float) -> void:
	var cx := w * 0.5
	var cy := h * 0.56
	_draw_centered_text(Vector2(cx, 16), "TCP SERVER SOCKET vs CLIENT & UDP SOCKET", C_GOLD, 11)
	_draw_box(Rect2(34, cy - 18, 90, 36), "bind()", C_CYAN)
	_draw_box(Rect2(150, cy - 18, 120, 36), "listen(backlog)", C_PURPLE)
	_draw_box(Rect2(296, cy - 18, 96, 36), "accept()", C_GREEN)
	_draw_arrow(Vector2(124, cy), Vector2(150, cy), C_GOLD, 2.0)
	_draw_arrow(Vector2(270, cy), Vector2(296, cy), C_GOLD, 2.0)
	_draw_box(Rect2(w - 170, cy - 22, 140, 44), "CLIENT: connect()\nUDP: sendto()", C_ORANGE)
	_draw_centered_text(Vector2(cx, h - 14), "TCP butuh koneksi (handshake) | UDP langsung sendto()", C_MUTED, 10)


func _draw_demux(w: float, h: float) -> void:
	var cx := w * 0.5
	var cy := h * 0.56
	_draw_centered_text(Vector2(cx, 16), "DEMULTIPLEXING: UDP (2-TUPLE) vs TCP (4-TUPLE)", C_GOLD, 11)
	_draw_box(Rect2(30, cy - 24, 155, 48), "SEGMEN MASUK\n(srcIP, srcP, dstIP, dstP)", C_CYAN)
	_draw_box(Rect2(w - 185, 34, 155, 30), "UDP: (dstIP, dstP)", C_ORANGE)
	_draw_box(Rect2(w - 185, 76, 155, 36), "TCP: 4-TUPLE PENUH\n(beda srcIP = beda!)", C_GREEN)
	_draw_arrow(Vector2(185, cy - 8), Vector2(w - 185, 49), C_ORANGE, 2.0)
	_draw_arrow(Vector2(185, cy + 8), Vector2(w - 185, 94), C_GREEN, 2.0)


func _draw_checksum(w: float, h: float) -> void:
	var cx := w * 0.5
	var cy := h * 0.56
	_draw_centered_text(Vector2(cx, 16), "INTERNET CHECKSUM: JUMLAH -> CARRY (+1) -> INVERT (~)", C_GOLD, 11)
	_draw_box(Rect2(36, cy - 18, 120, 36), "1. SUM WORDS\n(Biner)", C_CYAN)
	_draw_box(Rect2(cx - 72, cy - 18, 144, 36), "2. WRAPAROUND\nCarry MSB (+1)", C_ORANGE)
	_draw_box(Rect2(w - 156, cy - 18, 120, 36), "3. INVERT (~)\n1->0, 0->1", C_GREEN)
	_draw_arrow(Vector2(156, cy), Vector2(cx - 72, cy), C_GOLD, 2.0)
	_draw_arrow(Vector2(cx + 72, cy), Vector2(w - 156, cy), C_GOLD, 2.0)
	_draw_centered_text(Vector2(cx, h - 14), "Catatan: 2 error saling meniadakan (5->3 & 6->8) bisa lolos!", C_RED, 10)


func _draw_sliding_window(w: float, h: float) -> void:
	var cx := w * 0.5
	var cy := h * 0.58
	_draw_centered_text(Vector2(cx, 16), "SLIDING WINDOW (UKURAN N): SLOT USABLE HANYA DI DALAM WINDOW", C_GOLD, 11)
	var labels := ["ACK", "ACK", "SENT", "SENT", "USE", "USE", "LOCK", "LOCK"]
	var cols := [C_GREEN, C_GREEN, C_GOLD, C_GOLD, C_CYAN, C_CYAN, C_MUTED, C_MUTED]
	var bw := 48.0
	var start_x := cx - (labels.size() * (bw + 4.0)) * 0.5
	for i in range(labels.size()):
		var bx := start_x + i * (bw + 4.0)
		_draw_box(Rect2(bx, cy - 16, bw, 32), labels[i], cols[i], C_BOX, cols[i])
	# Highlight window bracket over indices 2..5
	var wx1 := start_x + 2 * (bw + 4.0) - 3
	var wx2 := start_x + 6 * (bw + 4.0) - 1
	draw_rect(Rect2(wx1, cy - 22, wx2 - wx1, 44), C_GOLD, false, 2.0)
	_draw_centered_text(Vector2((wx1 + wx2) * 0.5, cy - 30), "<--- WINDOW N --->", C_GOLD, 10)
	_draw_centered_text(Vector2(cx, h - 12), "Hijau=ACKed | Kuning=Sent unACKed | Biru=Usable | Abu=Luar Window", C_MUTED, 9)


func _draw_rfc_ack(w: float, h: float) -> void:
	var cx := w * 0.5
	var cy := h * 0.58
	_draw_centered_text(Vector2(cx, 16), "TCP CUMULATIVE ACK & RFC 5681 (GAP & LOWER END)", C_GOLD, 11)
	var segs := ["SEG 1", "SEG 2", "GAP?", "SEG 4", "SEG 5"]
	var cols := [C_GREEN, C_GREEN, C_RED, C_GOLD, C_GOLD]
	var bw := 66.0
	var start_x := cx - (segs.size() * (bw + 8.0)) * 0.5
	for i in range(segs.size()):
		var bx := start_x + i * (bw + 8.0)
		_draw_box(Rect2(bx, cy - 18, bw, 34), segs[i], cols[i], Color("#3b1520") if i == 2 else C_BOX, cols[i])
	_draw_centered_text(Vector2(cx, h - 14), "In-order: Delayed(<=500ms) | Gap: Dup ACK | Isi Gap: Immediate ACK", C_MUTED, 9)


func _draw_congestion_graph(w: float, h: float) -> void:
	var cx := w * 0.5
	_draw_centered_text(Vector2(cx, 15), "TCP CONGESTION CONTROL: TAHOE (1 MSS) vs RENO (ssthresh+3)", C_GOLD, 11)
	var ox := cx - 180.0
	var oy := h - 22.0
	_draw_arrow(Vector2(ox, oy), Vector2(cx + 185, oy), C_WHITE, 2.0)
	_draw_arrow(Vector2(ox, oy), Vector2(ox, 28), C_WHITE, 2.0)
	_draw_centered_text(Vector2(ox - 24, 38), "cwnd", C_WHITE, 10)

	# Sawtooth rise -> peak -> drop
	var peak := Vector2(ox + 150, 38)
	var mid_y := (oy + 38) * 0.5
	draw_line(Vector2(ox, oy - 6), Vector2(ox + 65, mid_y), C_CYAN, 2.5)
	draw_line(Vector2(ox + 65, mid_y), peak, C_CYAN, 2.5)
	# Reno drop (3 Dup ACKs -> ssthresh + 3)
	draw_line(peak, Vector2(ox + 165, mid_y - 6), C_GREEN, 2.5)
	draw_line(Vector2(ox + 165, mid_y - 6), Vector2(ox + 260, 46), C_GREEN, 2.5)
	# Tahoe / Timeout drop (1 MSS)
	draw_line(peak, Vector2(ox + 165, oy - 6), C_RED, 2.0)
	draw_line(Vector2(ox + 165, oy - 6), Vector2(ox + 235, mid_y), C_RED, 2.0)
	_draw_centered_text(Vector2(ox + 295, 52), "Reno (3 Dup)", C_GREEN, 9)
	_draw_centered_text(Vector2(ox + 285, oy - 16), "Tahoe / Timeout (1 MSS)", C_RED, 9)


func _draw_fairness(w: float, h: float) -> void:
	var cx := w * 0.5
	var cy := h * 0.56
	_draw_centered_text(Vector2(cx, 16), "TCP FAIRNESS: ADIL PER KONEKSI -> PORSI = m / (k + m) * R", C_GOLD, 11)
	_draw_box(Rect2(34, cy - 22, 118, 44), "k KONEKSI\nEKSISTING", C_CYAN)
	_draw_box(Rect2(cx - 70, cy - 18, 140, 36), "BOTTLENECK R", C_RED, Color("#471925"), C_GOLD)
	_draw_box(Rect2(w - 152, cy - 22, 118, 44), "m KONEKSI\nBARU (PARALEL)", C_GOLD)
	_draw_arrow(Vector2(152, cy), Vector2(cx - 70, cy), C_CYAN, 2.0)
	_draw_arrow(Vector2(w - 152, cy), Vector2(cx + 70, cy), C_GOLD, 2.0)
	_draw_centered_text(Vector2(cx, h - 14), "Makin banyak koneksi paralel (m), makin besar porsi bandwidth!", C_MUTED, 10)


func _draw_rtt_timeline(w: float, h: float) -> void:
	var cx := w * 0.5
	var cy := h * 0.54
	_draw_centered_text(Vector2(cx, 16), "TCP RTT & TIMEOUT (RFC 6298): EstRTT -> DevRTT -> Timeout", C_GOLD, 11)
	_draw_box(Rect2(32, cy - 18, 128, 36), "SampleRTT\n(Terukur)", C_CYAN)
	_draw_box(Rect2(cx - 82, cy - 18, 164, 36), "EstRTT (a=0.125)\nDevRTT (b=0.25)", C_PURPLE)
	_draw_box(Rect2(w - 172, cy - 18, 140, 36), "TimeoutInterval\nEst + 4*Dev", C_GOLD)
	_draw_arrow(Vector2(160, cy), Vector2(cx - 82, cy), C_GOLD, 2.0)
	_draw_arrow(Vector2(cx + 82, cy), Vector2(w - 172, cy), C_GOLD, 2.0)
	_draw_centered_text(Vector2(cx, h - 14), "Menjaga timer tidak terlalu cepat (premature) atau terlalu lambat", C_MUTED, 10)


func _draw_rdt_tcp(w: float, h: float, topic: String) -> void:
	var cx := w * 0.5
	var cy := h * 0.56
	var title := "RDT & TCP FLOW CONTROL (rwnd DI HEADER, cwnd LOKAL SENDER)"
	if "rdt" in topic:
		title = "RELIABLE DATA TRANSFER (CHECKSUM, ACK, SEQ 0/1, TIMER)"
	_draw_centered_text(Vector2(cx, 16), title, C_GOLD, 11)
	_draw_box(Rect2(38, cy - 20, 128, 40), "SENDER\n(cwnd lokal)", C_CYAN)
	_draw_box(Rect2(cx - 66, cy - 16, 132, 32), "TCP HEADER\n[rwnd, Seq, ACK]", C_GOLD, Color("#332914"), C_GOLD)
	_draw_box(Rect2(w - 166, cy - 20, 128, 40), "RECEIVER\n(Buffer -> rwnd)", C_GREEN)
	_draw_arrow(Vector2(166, cy - 6), Vector2(cx - 66, cy - 6), C_CYAN, 2.0)
	_draw_arrow(Vector2(cx + 66, cy - 6), Vector2(w - 166, cy - 6), C_CYAN, 2.0)
	_draw_arrow(Vector2(w - 166, cy + 10), Vector2(166, cy + 10), C_GREEN, 2.0)
	_draw_centered_text(Vector2(cx, h - 14), "cwnd TIDAK PERNAH dikirim di header TCP!", C_RED, 10)

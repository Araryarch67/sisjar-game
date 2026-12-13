extends Control

# ==============================================================================
# PACKET QUEST — Pemburu Jalur Ley. A realistic 3D quiz runner for learning computer networks.
# - Story dialogs (StoryData) frame each chapter as a monster hunt in a different region
# - MCQ: options become 4 rune-stone gates on the trail; pick a lane and charge through
# - Multi / Order / Short: an ancient seal stops the hunter and a popup asks the question
# - Each correct answer hits the monster; the run is won when its HP reaches zero
# ==============================================================================

var save_mgr := SaveManager.new()
var audio: RetroAudio
var runner: RunnerArena3D

# Floating HUD
var hud_heart_pills: Array = []
var hud_score_lbl: Label
var hud_streak_lbl: Label
var hud_counter_lbl: Label
var btn_pace: Button
var btn_sfx: Button
var floating_banner_lbl: Label
var hud_boss_lbl: Label
var hud_root: Control
var hud_region_lbl: Label
var hud_combo_box: HBoxContainer
var _last_streak: int = 0
var pause_overlay: ColorRect
var hud_boss_bar: ProgressBar
var hud_boss_trail: ProgressBar
var hurt_vignette: ColorRect
var letterbox_bars: Array = []
var _letterbox_tween: Tween = null
var region_card: VBoxContainer
var region_title_lbl: Label
var region_sub_lbl: Label
var boss_hp: int = 0

# Story dialog (visual-novel style box)
var dialog_overlay: ColorRect
var dialog_portrait_vp: SubViewport
var dialog_model: Node3D = null
var _ui_time: float = 0.0
var dialog_name_lbl: Label
var dialog_text_lbl: Label
var dialog_lines: Array = []
var dialog_idx: int = 0
var dialog_done_cb: Callable
var dialog_tween: Tween = null

# MCQ Floating Elements (compact top card + 4 bottom lane pills — middle stays 100% open 3D!)
var mcq_top_card: PanelContainer
var mcq_badge_row: HBoxContainer
var mcq_prompt_lbl: Label
var mcq_hint_lbl: Label
var mcq_diagram_box: QuestionDiagram
var mcq_diag_btn: Button
var mcq_bottom_bar: PanelContainer
var mcq_lanes_grid: GridContainer
var lane_cards: Array = []

# Center Animated Popup (used for Laser Checkpoint Hack Terminal AND Wrong/Explanation Popup!)
var center_popup_bg: ColorRect
var center_popup_win: PanelContainer
var pop_title_lbl: Label
var pop_type_lbl: Label
var pop_topic_lbl: Label
var pop_trap_lbl: Label
var pop_diag_btn: Button
var pop_diagram: QuestionDiagram
var pop_prompt_lbl: Label
var pop_hint_lbl: Label
var pop_answer_box: VBoxContainer
var pop_submit_row: HBoxContainer
var pop_submit_btn: Button
var pop_feedback_box: PanelContainer
var pop_fb_header: Label
var pop_fb_ans: Label
var pop_fb_exp: RichTextLabel
var pop_next_btn: Button

# Menu, Result & Grimoire Overlays
var menu_overlay: ColorRect
var result_overlay: ColorRect
var grimoire_overlay: ColorRect
var menu_xp_lbl: Label
var menu_mistake_btn: Button
var menu_stage_btns: Dictionary = {}
var res_title_lbl: Label
var res_sub_lbl: Label
var res_stats_lbl: Label
var res_review_lbl: Label
var res_review_scroll: ScrollContainer
var grimoire_tab_buttons: Dictionary = {}
var grimoire_body_rtl: RichTextLabel

# Run State
var current_stage_id: String = "ch1"
var is_mistake_mode: bool = false
var session_questions: Array = []
var current_q_idx: int = 0
var current_q: Dictionary = {}
var answered_current: bool = false

var hearts: int = 3
var max_hearts: int = 5
var score: int = 0
var streak: int = 0
var max_streak: int = 0
var correct_count: int = 0
var hint_used: bool = false
var _user_answer_text: String = ""
var run_mistakes: Array = []
var _auto_next_timer: float = -1.0
var _input_lock_timer: float = 0.0
var _popup_tween: Tween = null

# Widget state
var selected_multi: Array = []
var multi_buttons: Array = []
var order_current_items: Array = []
var order_swap_first: int = -1
var short_line_edit: LineEdit = null


func _ready() -> void:
	randomize()
	theme = RetroTheme.build_base_theme()
	save_mgr.load_data()

	audio = RetroAudio.new()
	add_child(audio)

	_build_ui()
	audio.play_bgm("overworld")
	_show_menu()
	if not save_mgr.seen_prologue:
		_play_prologue()


func _process(delta: float) -> void:
	_ui_time += delta
	if dialog_model != null and dialog_overlay.visible:
		HoloModels.animate(dialog_model, _ui_time, delta)
		dialog_model.rotation.y = sin(_ui_time * 0.7) * 0.5
	if _input_lock_timer > 0.0:
		_input_lock_timer = maxf(0.0, _input_lock_timer - delta)
	if _auto_next_timer > 0.0:
		_auto_next_timer -= delta
		if _auto_next_timer <= 0.0:
			_on_next_question()


func _input(event: InputEvent) -> void:
	if dialog_overlay.visible:
		if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			get_viewport().set_input_as_handled()
			_advance_dialog()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE and grimoire_overlay.visible:
			get_viewport().set_input_as_handled()
			_close_grimoire()
			return
		if event.keycode == KEY_ESCAPE and not menu_overlay.visible and not result_overlay.visible:
			get_viewport().set_input_as_handled()
			if pause_overlay.visible:
				_close_pause()
			else:
				_open_pause()
			return
		if menu_overlay.visible or result_overlay.visible or grimoire_overlay.visible or pause_overlay.visible:
			return
		if _input_lock_timer > 0.0:
			return
		if short_line_edit != null and short_line_edit.has_focus():
			return

		if answered_current:
			if event.keycode == KEY_SPACE or event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
				get_viewport().set_input_as_handled()
				_auto_next_timer = -1.0
				_on_next_question()
			return

		if current_q.get("type", "") == "mcq" and not center_popup_bg.visible:
			var opt_count: int = current_q["options"].size()
			if event.keycode == KEY_A or event.keycode == KEY_LEFT:
				get_viewport().set_input_as_handled()
				runner.set_lane(clampi(runner.current_lane - 1 if runner.current_lane >= 0 else 1, 0, opt_count - 1))
				_highlight_active_lane()
			elif event.keycode == KEY_D or event.keycode == KEY_RIGHT:
				get_viewport().set_input_as_handled()
				runner.set_lane(clampi(runner.current_lane + 1 if runner.current_lane >= 0 else 2, 0, opt_count - 1))
				_highlight_active_lane()
			elif event.keycode == KEY_1:
				get_viewport().set_input_as_handled()
				runner.set_lane(0)
				_highlight_active_lane()
			elif event.keycode == KEY_2 and opt_count > 1:
				get_viewport().set_input_as_handled()
				runner.set_lane(1)
				_highlight_active_lane()
			elif event.keycode == KEY_3 and opt_count > 2:
				get_viewport().set_input_as_handled()
				runner.set_lane(2)
				_highlight_active_lane()
			elif event.keycode == KEY_4 and opt_count > 3:
				get_viewport().set_input_as_handled()
				runner.set_lane(3)
				_highlight_active_lane()
			elif event.keycode == KEY_W or event.keycode == KEY_UP or event.keycode == KEY_SPACE or event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
				get_viewport().set_input_as_handled()
				runner.trigger_dash()


# ==============================================================================
# FULL-SCREEN 3D + FLOATING POPUP UI CONSTRUCTION
# ==============================================================================

func _build_ui() -> void:
	# 1. FULL-SCREEN 100% 3D CYBER HIGHWAY
	runner = RunnerArena3D.new()
	runner.set_anchors_preset(Control.PRESET_FULL_RECT)
	runner.setup_audio(audio)
	runner.gate_hit.connect(_on_runner_gate_hit)
	runner.barrier_reached.connect(_on_runner_barrier_reached)
	add_child(runner)

	# 2. FLOATING GLASS TOP HUD (pinned gently at top)
	_build_floating_hud()

	# 3. FLOATING MCQ POPUP CARDS (top question pill + bottom 4-lane dock, open 3D center!)
	_build_mcq_floating_ui()

	# 4. CENTER SPRING-ANIMATED HACK TERMINAL & FEEDBACK POPUP
	_build_center_popup()

	# 5. MENU, RESULT & GRIMOIRE OVERLAYS
	_build_menu_overlay()
	_build_result_overlay()
	_build_pause_overlay()
	_build_grimoire_modal()
	_build_dialog_overlay()
	_build_cinematic_layer()


func _hud_label(parent: Control, text: String, size: int, col: Color, title := true) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.add_theme_constant_override("shadow_outline_size", 4)
	if title:
		RetroTheme.apply_title_font(l, size)
	else:
		l.add_theme_font_size_override("font_size", size)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _bar_style(col: Color, border: Color = Color.TRANSPARENT) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.border_color = border
	sb.set_border_width_all(1 if border.a > 0.0 else 0)
	return sb


func _build_floating_hud() -> void:
	# No boxed strip: boss up top, hunter top-left, progress top-right, like an action game
	hud_root = Control.new()
	hud_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hud_root)

	# --- Boss (top center) ---
	var boss := VBoxContainer.new()
	boss.anchor_left = 0.5
	boss.anchor_right = 0.5
	boss.offset_left = -300
	boss.offset_right = 300
	boss.offset_top = 14
	boss.add_theme_constant_override("separation", 2)
	boss.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(boss)
	hud_region_lbl = _hud_label(boss, "", 8, RetroTheme.GOLD)
	hud_region_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_boss_lbl = _hud_label(boss, "", 16, Color.WHITE)
	hud_boss_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var bar_row := HBoxContainer.new()
	bar_row.add_theme_constant_override("separation", 6)
	bar_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss.add_child(bar_row)
	var boss_bars := Control.new()
	boss_bars.custom_minimum_size = Vector2(0, 10)
	boss_bars.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	boss_bars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for cap_idx in 2:
		var cap := Panel.new()
		cap.custom_minimum_size = Vector2(9, 9)
		cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		cap.pivot_offset = Vector2(4.5, 4.5)
		cap.rotation = PI / 4.0
		cap.add_theme_stylebox_override("panel", _bar_style(Color(0.1, 0.08, 0.06, 0.9), RetroTheme.GOLD))
		bar_row.add_child(cap)
		if cap_idx == 0:
			bar_row.add_child(boss_bars)
	hud_boss_trail = ProgressBar.new()
	hud_boss_trail.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud_boss_trail.show_percentage = false
	hud_boss_trail.add_theme_stylebox_override("background", _bar_style(Color(0.05, 0.04, 0.03, 0.75), Color(0.85, 0.7, 0.45, 0.45)))
	hud_boss_trail.add_theme_stylebox_override("fill", _bar_style(Color(1.0, 0.86, 0.62, 0.9)))
	boss_bars.add_child(hud_boss_trail)
	hud_boss_bar = ProgressBar.new()
	hud_boss_bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud_boss_bar.offset_left = 1
	hud_boss_bar.offset_top = 1
	hud_boss_bar.offset_right = -1
	hud_boss_bar.offset_bottom = -1
	hud_boss_bar.show_percentage = false
	hud_boss_bar.add_theme_stylebox_override("background", StyleBoxEmpty.new())
	var boss_fill := _bar_style(Color("#a3241c"))
	boss_fill.border_width_top = 3
	boss_fill.border_color = Color("#e0503c")
	hud_boss_bar.add_theme_stylebox_override("fill", boss_fill)
	boss_bars.add_child(hud_boss_bar)

	# --- Hunter (top left) ---
	var me := VBoxContainer.new()
	me.offset_left = 28
	me.offset_top = 20
	me.add_theme_constant_override("separation", 4)
	me.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(me)
	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 8)
	name_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	me.add_child(name_row)
	_hud_label(name_row, StoryData.SPEAKERS["bit"]["name"], 13, Color.WHITE)
	var rank := _hud_label(name_row, "PEMBURU SINYAL", 7, RetroTheme.TEXT_MUTED)
	rank.size_flags_vertical = Control.SIZE_SHRINK_END
	var hp_row := HBoxContainer.new()
	hp_row.add_theme_constant_override("separation", 3)
	hp_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	me.add_child(hp_row)
	hud_heart_pills = []
	for _i in range(max_hearts):
		var seg := Panel.new()
		seg.custom_minimum_size = Vector2(34, 8)
		seg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hp_row.add_child(seg)
		hud_heart_pills.append(seg)

	hud_combo_box = HBoxContainer.new()
	hud_combo_box.add_theme_constant_override("separation", 6)
	hud_combo_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	me.add_child(hud_combo_box)
	hud_streak_lbl = _hud_label(hud_combo_box, "", 26, RetroTheme.GOLD)
	var combo_word := _hud_label(hud_combo_box, "COMBO", 8, RetroTheme.GOLD)
	combo_word.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	# --- Progress (top right) ---
	var prog := VBoxContainer.new()
	prog.anchor_left = 1.0
	prog.anchor_right = 1.0
	prog.offset_left = -220
	prog.offset_right = -28
	prog.offset_top = 18
	prog.add_theme_constant_override("separation", 0)
	prog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(prog)
	var q_row := HBoxContainer.new()
	q_row.alignment = BoxContainer.ALIGNMENT_END
	q_row.add_theme_constant_override("separation", 8)
	q_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prog.add_child(q_row)
	var soal := _hud_label(q_row, "SOAL", 8, RetroTheme.TEXT_MUTED)
	soal.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hud_counter_lbl = _hud_label(q_row, "", 18, Color.WHITE)
	hud_score_lbl = _hud_label(prog, "", 10, RetroTheme.GOLD)
	hud_score_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var pause_btn := Button.new()
	pause_btn.text = "ESC  ·  JEDA"
	pause_btn.flat = true
	pause_btn.focus_mode = Control.FOCUS_NONE
	pause_btn.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	pause_btn.add_theme_color_override("font_color", RetroTheme.TEXT_MAIN)
	pause_btn.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	pause_btn.add_theme_constant_override("outline_size", 4)
	pause_btn.add_theme_color_override("font_hover_color", Color.WHITE)
	pause_btn.add_theme_font_size_override("font_size", 11)
	pause_btn.pressed.connect(_open_pause)
	prog.add_child(pause_btn)

	# Big Kinetic Center Banner (e.g. "BOOOOM! +200 PTS!" / "FEVER MODE x3!")
	floating_banner_lbl = Label.new()
	floating_banner_lbl.anchor_left = 0.5
	floating_banner_lbl.anchor_right = 0.5
	floating_banner_lbl.anchor_top = 0.44
	floating_banner_lbl.anchor_bottom = 0.44
	floating_banner_lbl.offset_left = -320
	floating_banner_lbl.offset_right = 320
	floating_banner_lbl.offset_top = -24
	floating_banner_lbl.offset_bottom = 24
	floating_banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	floating_banner_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	RetroTheme.apply_title_font(floating_banner_lbl, 22)
	floating_banner_lbl.modulate.a = 0.0
	add_child(floating_banner_lbl)


func _build_mcq_floating_ui() -> void:
	# Floating Glass Question Card at Upper-Center (compact, semi-transparent!)
	mcq_top_card = PanelContainer.new()
	mcq_top_card.anchor_left = 0.5
	mcq_top_card.anchor_right = 0.5
	mcq_top_card.anchor_top = 0.0
	mcq_top_card.offset_left = -380
	mcq_top_card.offset_right = 380
	mcq_top_card.offset_top = 100
	mcq_top_card.visible = false
	mcq_top_card.add_theme_stylebox_override("panel", RetroTheme.make_panel_style(RetroTheme.panel_bg(0.82), RetroTheme.BORDER_LIGHT, 1, 14, 16))
	add_child(mcq_top_card)

	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 6)
	mcq_top_card.add_child(tv)

	mcq_badge_row = HBoxContainer.new()
	mcq_badge_row.add_theme_constant_override("separation", 8)
	tv.add_child(mcq_badge_row)

	mcq_diag_btn = Button.new()
	mcq_diag_btn.text = "Diagram"
	RetroTheme.style_button(mcq_diag_btn, "ghost")
	mcq_diag_btn.pressed.connect(func():
		mcq_diagram_box.visible = not mcq_diagram_box.visible
	)

	mcq_diagram_box = QuestionDiagram.new()
	mcq_diagram_box.visible = false
	tv.add_child(mcq_diagram_box)

	mcq_prompt_lbl = Label.new()
	mcq_prompt_lbl.add_theme_font_size_override("font_size", 16)
	mcq_prompt_lbl.add_theme_color_override("font_color", Color.WHITE)
	mcq_prompt_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tv.add_child(mcq_prompt_lbl)

	mcq_hint_lbl = Label.new()
	mcq_hint_lbl.add_theme_font_size_override("font_size", 12)
	mcq_hint_lbl.add_theme_color_override("font_color", RetroTheme.TEXT_MUTED)
	mcq_hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mcq_hint_lbl.mouse_filter = Control.MOUSE_FILTER_STOP
	mcq_hint_lbl.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mcq_hint_lbl.gui_input.connect(_on_hint_input)
	tv.add_child(mcq_hint_lbl)

	# Floating 4-Lane Dock at Very Bottom (aligned under the 4 3D Highway Gates!)
	mcq_bottom_bar = PanelContainer.new()
	mcq_bottom_bar.anchor_left = 0.0
	mcq_bottom_bar.anchor_right = 1.0
	mcq_bottom_bar.anchor_top = 1.0
	mcq_bottom_bar.anchor_bottom = 1.0
	mcq_bottom_bar.offset_left = 24
	mcq_bottom_bar.offset_right = -24
	mcq_bottom_bar.offset_top = -148
	mcq_bottom_bar.offset_bottom = -14
	mcq_bottom_bar.visible = false
	mcq_bottom_bar.add_theme_stylebox_override("panel", RetroTheme.make_panel_style(RetroTheme.panel_bg(0.78), RetroTheme.BORDER_LIGHT, 1, 10, 16))
	add_child(mcq_bottom_bar)

	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 6)
	mcq_bottom_bar.add_child(bv)

	mcq_lanes_grid = GridContainer.new()
	mcq_lanes_grid.columns = 4
	mcq_lanes_grid.add_theme_constant_override("h_separation", 10)
	mcq_lanes_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bv.add_child(mcq_lanes_grid)

	var foot := Label.new()
	foot.text = "A / D atau Panah: pilih gerbang   ·   W / Space atau klik lagi gerbang yang sama: serbu"
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.add_theme_color_override("font_color", RetroTheme.TEXT_MUTED)
	foot.add_theme_font_size_override("font_size", 12)
	bv.add_child(foot)


func _build_center_popup() -> void:
	center_popup_bg = ColorRect.new()
	center_popup_bg.color = Color(0.03, 0.025, 0.02, 0.62)
	center_popup_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	center_popup_bg.visible = false
	add_child(center_popup_bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center_popup_bg.add_child(center)

	center_popup_win = PanelContainer.new()
	center_popup_win.custom_minimum_size = Vector2(820, 560)
	center_popup_win.add_theme_stylebox_override("panel", RetroTheme.make_panel_style(RetroTheme.panel_bg(0.96), RetroTheme.GOLD, 2, 20, 18))
	center.add_child(center_popup_win)

	var pop_scroll := ScrollContainer.new()
	pop_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pop_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pop_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	center_popup_win.add_child(pop_scroll)

	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 12)
	pop_scroll.add_child(v)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	v.add_child(head)

	pop_title_lbl = Label.new()
	pop_title_lbl.text = "HACK CHECKPOINT"
	pop_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pop_title_lbl.add_theme_color_override("font_color", RetroTheme.CYAN)
	RetroTheme.apply_title_font(pop_title_lbl, 13)
	head.add_child(pop_title_lbl)

	pop_diag_btn = Button.new()
	pop_diag_btn.text = "Lihat Diagram"
	RetroTheme.style_button(pop_diag_btn, "ghost")
	pop_diag_btn.pressed.connect(func():
		pop_diagram.visible = not pop_diagram.visible
		pop_diag_btn.text = "Tutup Diagram" if pop_diagram.visible else "Lihat Diagram"
	)
	head.add_child(pop_diag_btn)

	var b_row := HBoxContainer.new()
	b_row.add_theme_constant_override("separation", 8)
	v.add_child(b_row)
	pop_type_lbl = _make_badge("CHECKPOINT", Color("#2f4a44"), RetroTheme.CYAN)
	b_row.add_child(pop_type_lbl)
	pop_topic_lbl = _make_badge("TOPIK", Color("#3d3350"), RetroTheme.PURPLE)
	b_row.add_child(pop_topic_lbl)
	pop_trap_lbl = _make_badge("Anti-Jebakan", Color("#5a1e1a"), RetroTheme.RED)
	pop_trap_lbl.visible = false
	b_row.add_child(pop_trap_lbl)

	pop_diagram = QuestionDiagram.new()
	pop_diagram.visible = false
	v.add_child(pop_diagram)

	pop_prompt_lbl = Label.new()
	pop_prompt_lbl.add_theme_font_size_override("font_size", 16)
	pop_prompt_lbl.add_theme_color_override("font_color", Color.WHITE)
	pop_prompt_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(pop_prompt_lbl)

	pop_hint_lbl = Label.new()
	pop_hint_lbl.add_theme_font_size_override("font_size", 13)
	pop_hint_lbl.add_theme_color_override("font_color", RetroTheme.TEXT_MUTED)
	pop_hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pop_hint_lbl.mouse_filter = Control.MOUSE_FILTER_STOP
	pop_hint_lbl.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	pop_hint_lbl.gui_input.connect(_on_hint_input)
	v.add_child(pop_hint_lbl)

	pop_answer_box = VBoxContainer.new()
	pop_answer_box.add_theme_constant_override("separation", 8)
	v.add_child(pop_answer_box)

	pop_submit_row = HBoxContainer.new()
	pop_submit_row.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(pop_submit_row)
	pop_submit_btn = Button.new()
	pop_submit_btn.text = "Patahkan Segel"
	pop_submit_btn.focus_mode = Control.FOCUS_NONE
	RetroTheme.style_button(pop_submit_btn, "primary")
	pop_submit_btn.pressed.connect(_on_popup_submit)
	pop_submit_row.add_child(pop_submit_btn)

	pop_feedback_box = PanelContainer.new()
	pop_feedback_box.visible = false
	v.add_child(pop_feedback_box)
	var fv := VBoxContainer.new()
	fv.add_theme_constant_override("separation", 8)
	pop_feedback_box.add_child(fv)
	pop_fb_header = Label.new()
	RetroTheme.apply_title_font(pop_fb_header, 12)
	fv.add_child(pop_fb_header)
	pop_fb_ans = Label.new()
	pop_fb_ans.add_theme_color_override("font_color", RetroTheme.GOLD)
	pop_fb_ans.add_theme_font_size_override("font_size", 14)
	pop_fb_ans.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fv.add_child(pop_fb_ans)
	pop_fb_exp = RichTextLabel.new()
	pop_fb_exp.bbcode_enabled = true
	pop_fb_exp.fit_content = true
	pop_fb_exp.scroll_active = false
	pop_fb_exp.add_theme_color_override("default_color", Color.WHITE)
	pop_fb_exp.add_theme_font_size_override("normal_font_size", 14)
	pop_fb_exp.add_theme_font_size_override("bold_font_size", 13)
	fv.add_child(pop_fb_exp)

	var nr := HBoxContainer.new()
	nr.alignment = BoxContainer.ALIGNMENT_END
	fv.add_child(nr)
	pop_next_btn = Button.new()
	pop_next_btn.text = "Lanjut Berburu (Space)"
	RetroTheme.style_button(pop_next_btn, "primary")
	pop_next_btn.pressed.connect(_on_next_question)
	nr.add_child(pop_next_btn)


func _animate_popup_in(ctrl: Control) -> void:
	if _popup_tween != null and _popup_tween.is_valid():
		_popup_tween.kill()
	ctrl.scale = Vector2.ONE
	ctrl.modulate.a = 0.0
	_popup_tween = create_tween()
	_popup_tween.tween_property(ctrl, "modulate:a", 1.0, 0.18)


func _flash_banner(txt: String, col: Color) -> void:
	floating_banner_lbl.text = txt
	floating_banner_lbl.add_theme_color_override("font_color", col)
	floating_banner_lbl.modulate.a = 1.0
	floating_banner_lbl.scale = Vector2(1.18, 1.18)
	var tw := create_tween()
	tw.tween_property(floating_banner_lbl, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK)
	tw.tween_interval(0.95)
	tw.tween_property(floating_banner_lbl, "modulate:a", 0.0, 0.30)


func _build_menu_overlay() -> void:
	menu_overlay = ColorRect.new()
	menu_overlay.color = Color(0.0, 0.01, 0.03, 0.55)
	menu_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(menu_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_overlay.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(780, 0)
	card.add_theme_stylebox_override("panel", RetroTheme.make_panel_style(RetroTheme.panel_bg(0.96), RetroTheme.GOLD, 1, 28, 20))
	center.add_child(card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	card.add_child(v)

	var title := Label.new()
	title.text = "PACKET QUEST"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color.WHITE)
	RetroTheme.apply_title_font(title, 36)
	title.add_theme_constant_override("outline_size", 0)
	v.add_child(title)

	var tag := Label.new()
	tag.text = "PEMBURU JALUR LEY"
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.add_theme_color_override("font_color", RetroTheme.GOLD)
	RetroTheme.apply_title_font(tag, 9)
	v.add_child(tag)

	var sub := Label.new()
	sub.text = "Jalur Ley yang menghubungkan seluruh desa dirusak SANG LAG, dan monster lahir dari jalur yang rusak.\nKamu Arga, Pemburu Sinyal. Kuasai hukum jaringan, pilih gerbang yang benar, dan buru monsternya."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_color_override("font_color", RetroTheme.TEXT_MUTED)
	sub.add_theme_font_size_override("font_size", 14)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(sub)

	menu_xp_lbl = Label.new()
	menu_xp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_xp_lbl.add_theme_color_override("font_color", RetroTheme.CYAN)
	RetroTheme.apply_title_font(menu_xp_lbl, 11)
	v.add_child(menu_xp_lbl)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	v.add_child(grid)

	menu_stage_btns = {}
	for st in QuestionBank.get_stages():
		var b := Button.new()
		b.custom_minimum_size = Vector2(340, 92)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		RetroTheme.style_button(b, "option")
		var accent: Color = StoryData.SPEAKERS[st["id"]]["color"]
		for state in ["normal", "hover"]:
			var sb: StyleBoxFlat = b.get_theme_stylebox(state).duplicate()
			sb.border_width_left = 4
			sb.border_color = accent if state == "hover" else Color(accent.r, accent.g, accent.b, 0.6)
			b.add_theme_stylebox_override(state, sb)
		b.add_theme_font_size_override("font_size", 14)
		b.pressed.connect(_start_run.bind(st["id"], false))
		grid.add_child(b)
		menu_stage_btns[st["id"]] = b

	var bot := HBoxContainer.new()
	bot.alignment = BoxContainer.ALIGNMENT_CENTER
	bot.add_theme_constant_override("separation", 12)
	v.add_child(bot)

	menu_mistake_btn = Button.new()
	RetroTheme.style_button(menu_mistake_btn, "warn")
	menu_mistake_btn.pressed.connect(func(): _start_run("final", true))
	bot.add_child(menu_mistake_btn)

	var btn_gr := Button.new()
	btn_gr.text = "Baca Grimoire Cheatsheet"
	RetroTheme.style_button(btn_gr, "ghost")
	btn_gr.pressed.connect(_open_grimoire)
	bot.add_child(btn_gr)

	var btn_story := Button.new()
	btn_story.text = "Prolog Cerita"
	RetroTheme.style_button(btn_story, "ghost")
	btn_story.pressed.connect(_play_prologue)
	bot.add_child(btn_story)


func _build_result_overlay() -> void:
	result_overlay = ColorRect.new()
	result_overlay.color = Color(0.03, 0.025, 0.02, 0.82)
	result_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	result_overlay.visible = false
	add_child(result_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	result_overlay.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(580, 0)
	card.add_theme_stylebox_override("panel", RetroTheme.make_panel_style(RetroTheme.panel_bg(0.96), RetroTheme.GOLD, 2, 26, 20))
	center.add_child(card)

	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	card.add_child(v)

	res_title_lbl = Label.new()
	res_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	RetroTheme.apply_title_font(res_title_lbl, 22)
	v.add_child(res_title_lbl)

	res_sub_lbl = Label.new()
	res_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	res_sub_lbl.add_theme_color_override("font_color", RetroTheme.TEXT_MUTED)
	res_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(res_sub_lbl)

	res_stats_lbl = Label.new()
	res_stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	res_stats_lbl.add_theme_color_override("font_color", RetroTheme.CYAN)
	res_stats_lbl.add_theme_font_size_override("font_size", 16)
	v.add_child(res_stats_lbl)

	res_review_scroll = ScrollContainer.new()
	res_review_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(res_review_scroll)
	res_review_lbl = Label.new()
	res_review_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	res_review_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	res_review_lbl.add_theme_font_size_override("font_size", 13)
	res_review_lbl.add_theme_color_override("font_color", RetroTheme.TEXT_MAIN)
	res_review_scroll.add_child(res_review_lbl)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	v.add_child(row)

	var b_retry := Button.new()
	b_retry.text = "Buru Lagi"
	RetroTheme.style_button(b_retry, "primary")
	b_retry.pressed.connect(func(): _start_run(current_stage_id, is_mistake_mode))
	row.add_child(b_retry)

	var b_menu := Button.new()
	b_menu.text = "Pilih Chapter"
	RetroTheme.style_button(b_menu, "ghost")
	b_menu.pressed.connect(_show_menu)
	row.add_child(b_menu)


func _build_grimoire_modal() -> void:
	grimoire_overlay = ColorRect.new()
	grimoire_overlay.color = Color(0.03, 0.025, 0.02, 0.84)
	grimoire_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	grimoire_overlay.visible = false
	add_child(grimoire_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	grimoire_overlay.add_child(center)

	var win := PanelContainer.new()
	win.custom_minimum_size = Vector2(900, 600)
	win.add_theme_stylebox_override("panel", RetroTheme.make_panel_style(RetroTheme.panel_bg(0.98), RetroTheme.PURPLE, 2, 20, 18))
	center.add_child(win)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	win.add_child(vbox)

	var header := HBoxContainer.new()
	vbox.add_child(header)
	var title := Label.new()
	title.text = "Grimoire — Master Cheatsheet Jarkom (Ch 1–3)"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", Color.WHITE)
	RetroTheme.apply_title_font(title, 14)
	header.add_child(title)

	var btn_close := Button.new()
	btn_close.text = "Tutup (Esc)"
	RetroTheme.style_button(btn_close, "danger")
	btn_close.pressed.connect(_close_grimoire)
	header.add_child(btn_close)

	var tabs_row := HBoxContainer.new()
	tabs_row.add_theme_constant_override("separation", 8)
	vbox.add_child(tabs_row)
	for tab in CheatsheetData.get_tabs():
		var tid: String = tab["id"]
		var tb := Button.new()
		tb.text = tab["label"]
		RetroTheme.style_button(tb, "ghost")
		tb.pressed.connect(_select_grimoire_tab.bind(tid))
		tabs_row.add_child(tb)
		grimoire_tab_buttons[tid] = tb

	var body_p := PanelContainer.new()
	body_p.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_p.add_theme_stylebox_override("panel", RetroTheme.make_panel_style(Color("#14110d"), RetroTheme.BORDER_LIGHT, 1, 16, 12))
	vbox.add_child(body_p)

	grimoire_body_rtl = RichTextLabel.new()
	grimoire_body_rtl.bbcode_enabled = true
	grimoire_body_rtl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grimoire_body_rtl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grimoire_body_rtl.add_theme_font_size_override("normal_font_size", 14)
	grimoire_body_rtl.add_theme_font_size_override("bold_font_size", 14)
	body_p.add_child(grimoire_body_rtl)
	_select_grimoire_tab("rumus")


func _make_badge(text: String, bg: Color, fg: Color) -> Label:
	var lbl := Label.new()
	lbl.text = "  " + text.strip_edges() + "  "
	lbl.add_theme_color_override("font_color", fg)
	lbl.add_theme_font_size_override("font_size", 12)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(bg.r, bg.g, bg.b, 0.55)
	sb.border_color = Color(fg.r, fg.g, fg.b, 0.45)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(999)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	lbl.add_theme_stylebox_override("normal", sb)
	return lbl


# ==============================================================================
# FLOW & HUD
# ==============================================================================

func _show_menu() -> void:
	runner.paused = true
	_auto_next_timer = -1.0
	mcq_top_card.visible = false
	mcq_bottom_bar.visible = false
	center_popup_bg.visible = false
	result_overlay.visible = false
	pause_overlay.visible = false
	hud_root.visible = false
	menu_overlay.visible = true
	menu_xp_lbl.text = "Total XP: %d  ·  Monster Diburu: %d / 4" % [save_mgr.total_xp, save_mgr.cleared_stages.size()]
	for st in QuestionBank.get_stages():
		var rank: String = str(save_mgr.cleared_stages.get(st["id"], ""))
		var status := ("RANK %s" % rank) if rank != "" else "%d soal" % (30 if st["id"] == "final" else QuestionBank.get_chapter_total_count(st["id"]))
		menu_stage_btns[st["id"]].text = "%s  ·  %s  ·  %s\n%s\n%s" % [st["chapter_label"], StoryData.get_theme(st["id"])["region"], status, StoryData.SPEAKERS[st["id"]]["name"], st["subtitle"]]
	runner.set_stage_theme("ch1")
	var mc := save_mgr.mistake_ids.size()
	menu_mistake_btn.text = "Drill Soal Salah (%d)" % mc
	menu_mistake_btn.disabled = (mc == 0)
	audio.play_bgm("overworld")


func _start_run(stage_id: String, mistake_mode: bool) -> void:
	audio.play_sfx("select")
	current_stage_id = stage_id
	is_mistake_mode = mistake_mode

	if mistake_mode:
		session_questions = QuestionBank.build_mistake_session(save_mgr.mistake_ids)
		if session_questions.is_empty():
			return
	else:
		# Final boss draws a balanced 30-question mix instead of all 92
		session_questions = QuestionBank.build_session_questions(stage_id, true) if stage_id == "final" else QuestionBank.get_questions_for_chapter(stage_id).duplicate(true)
	session_questions = QuestionBank.sort_for_session(session_questions)

	session_questions = session_questions.map(QuestionBank.shuffle_options)
	current_q_idx = 0
	hearts = max_hearts
	score = 0
	streak = 0
	max_streak = 0
	correct_count = 0
	run_mistakes = []
	_auto_next_timer = -1.0

	# Every question is a hit on the boss; surviving to the last seal lands the finishing blow
	boss_hp = session_questions.size()
	hud_boss_bar.max_value = boss_hp
	hud_boss_trail.max_value = boss_hp
	hud_boss_trail.value = boss_hp
	var boss_stage := "final" if mistake_mode else stage_id
	hud_boss_lbl.text = StoryData.SPEAKERS[boss_stage]["name"]
	hud_region_lbl.text = StoryData.get_theme(boss_stage)["region"]
	hud_root.visible = true
	_last_streak = 0
	runner.set_stage_theme(boss_stage)

	menu_overlay.visible = false
	result_overlay.visible = false
	audio.play_bgm("battle")
	_refresh_hud()
	if mistake_mode:
		_load_current_question()
	else:
		_play_region_card(stage_id, func(): _play_dialog(StoryData.get_intro(stage_id), _load_current_question))


func _refresh_hud() -> void:
	for i in range(hud_heart_pills.size()):
		var seg: Panel = hud_heart_pills[i]
		var sb := _bar_style(Color("#8fc46a"), Color(0, 0, 0, 0.6)) if i < hearts else _bar_style(Color(0.05, 0.04, 0.03, 0.6), Color(0.85, 0.7, 0.45, 0.3))
		if i < hearts:
			sb.border_width_top = 0
			sb.border_width_left = 0
			sb.border_width_right = 0
			sb.border_width_bottom = 2
			sb.border_color = Color("#4f7a34")
		seg.add_theme_stylebox_override("panel", sb)
	if hearts <= 2:
		for i in range(hearts):
			(hud_heart_pills[i].get_theme_stylebox("panel") as StyleBoxFlat).bg_color = Color("#d9533c")

	hud_score_lbl.text = "SKOR  %d" % score
	hud_combo_box.visible = streak >= 2
	hud_streak_lbl.text = "x%d" % streak
	if streak > _last_streak and streak >= 2:
		hud_streak_lbl.pivot_offset = hud_streak_lbl.size / 2.0
		hud_streak_lbl.scale = Vector2(1.5, 1.5)
		create_tween().tween_property(hud_streak_lbl, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK)
	_last_streak = streak
	hud_boss_bar.value = boss_hp
	if hud_boss_trail.value > boss_hp:
		var tt := create_tween()
		tt.tween_interval(0.45)
		tt.tween_property(hud_boss_trail, "value", float(boss_hp), 0.5)
	hud_counter_lbl.text = "%d/%d" % [mini(current_q_idx + 1, session_questions.size()), session_questions.size()]
	runner.set_fever(streak >= 3)


func _on_toggle_pace() -> void:
	audio.play_sfx("select")
	runner.relax_mode = not runner.relax_mode
	btn_pace.text = "Mode: Santai" if runner.relax_mode else "Mode: Cepat (25 detik)"


func _on_toggle_sfx() -> void:
	audio.set_muted(not audio.muted)
	btn_sfx.text = "Suara: Mati" if audio.muted else "Suara: Nyala"


func _open_grimoire() -> void:
	audio.play_sfx("blip")
	runner.paused = true
	grimoire_overlay.visible = true


func _close_grimoire() -> void:
	audio.play_sfx("blip")
	grimoire_overlay.visible = false
	if not menu_overlay.visible and not result_overlay.visible and not pause_overlay.visible and not answered_current and not center_popup_bg.visible:
		runner.paused = false


func _select_grimoire_tab(tab_id: String) -> void:
	for tid in grimoire_tab_buttons.keys():
		var btn: Button = grimoire_tab_buttons[tid]
		RetroTheme.style_button(btn, "grimoire" if tid == tab_id else "ghost")
	grimoire_body_rtl.text = CheatsheetData.get_content(tab_id)
	grimoire_body_rtl.scroll_to_line(0)


# ==============================================================================
# QUESTION LOADING (FLOATING MCQ CARDS vs LASER CHECKPOINT POPUP)
# ==============================================================================

func _load_current_question() -> void:
	current_q = session_questions[current_q_idx]
	answered_current = false
	_auto_next_timer = -1.0
	_input_lock_timer = 0.22
	lane_cards = []
	selected_multi = []
	multi_buttons = []
	order_current_items = []
	order_swap_first = -1
	short_line_edit = null

	center_popup_bg.visible = false
	var q_type: String = current_q["type"]

	if q_type == "mcq":
		_show_mcq_floating()
		runner.start_question_gate("mcq", current_q["options"])
		_highlight_active_lane()
	else:
		# Hide MCQ floating cards -> runner sprints up to the 3D Laser Barrier -> Popup springs in!
		mcq_top_card.visible = false
		mcq_bottom_bar.visible = false
		_flash_banner("SEGEL KUNO MENGHADANG", RetroTheme.GOLD)
		runner.start_question_gate("barrier", [])

	_refresh_hud()


func _show_mcq_floating() -> void:
	# Rebuild badges in floating top card
	for c in mcq_badge_row.get_children():
		if c != mcq_diag_btn:
			c.queue_free()
	if mcq_diag_btn.get_parent() != null:
		mcq_diag_btn.get_parent().remove_child(mcq_diag_btn)

	mcq_badge_row.add_child(_make_badge("PILIHAN GANDA", Color("#2f4a44"), RetroTheme.CYAN))
	mcq_badge_row.add_child(_make_badge(str(current_q.get("topic", "JARKOM")), Color("#3d3350"), RetroTheme.PURPLE))
	if bool(current_q.get("trap", false)):
		mcq_badge_row.add_child(_make_badge("Anti-Jebakan", Color("#5a1e1a"), RetroTheme.RED))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mcq_badge_row.add_child(sp)
	mcq_badge_row.add_child(mcq_diag_btn)

	mcq_diagram_box.set_question(current_q)
	mcq_diagram_box.visible = false
	mcq_prompt_lbl.text = str(current_q["prompt"])
	hint_used = false
	mcq_hint_lbl.text = "Butuh petunjuk? Klik di sini (serangan berikutnya jadi lemah)"

	# Build 4 bottom lane cards
	for c in mcq_lanes_grid.get_children():
		c.queue_free()
	lane_cards = []
	var options: Array = current_q["options"]
	for i in range(options.size()):
		var btn := Button.new()
		btn.text = "[%s]  %s" % [String.chr(65 + i), options[i]]
		btn.custom_minimum_size = Vector2(0, 88)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.focus_mode = Control.FOCUS_NONE
		btn.add_theme_font_size_override("font_size", 13)
		RetroTheme.style_button(btn, "option")
		btn.pressed.connect(func():
			if answered_current:
				return
			if runner.current_lane == i:
				runner.trigger_dash()
			else:
				runner.set_lane(i)
				_highlight_active_lane()
		)
		mcq_lanes_grid.add_child(btn)
		lane_cards.append(btn)

	mcq_top_card.visible = true
	mcq_bottom_bar.visible = true
	_animate_popup_in(mcq_top_card)


func _highlight_active_lane() -> void:
	if answered_current:
		return
	for i in range(lane_cards.size()):
		RetroTheme.style_button(lane_cards[i], "option_selected" if i == runner.current_lane else "option")


func _on_runner_barrier_reached() -> void:
	# Spring open the sleek Center "HACK TERMINAL" Popup right over the 3D Laser Wall!
	audio.play_sfx("select")
	var q_type: String = current_q["type"]
	pop_title_lbl.text = "SEGEL KUNO"
	pop_type_lbl.text = "  " + QuestionBank.get_type_label(q_type) + "  "
	pop_topic_lbl.text = "  " + str(current_q.get("topic", "JARKOM")).to_upper() + "  "
	pop_trap_lbl.visible = bool(current_q.get("trap", false))

	pop_diagram.set_question(current_q)
	pop_diagram.visible = false
	pop_diag_btn.text = "Lihat Diagram"
	pop_prompt_lbl.text = str(current_q["prompt"])
	hint_used = false
	pop_hint_lbl.text = "Butuh petunjuk? Klik di sini (serangan berikutnya jadi lemah)"

	pop_feedback_box.visible = false
	pop_submit_row.visible = true
	pop_answer_box.visible = true
	for c in pop_answer_box.get_children():
		c.queue_free()

	match q_type:
		"multi": _build_multi_widget()
		"order": _build_order_widget()
		"short": _build_short_widget()

	center_popup_bg.visible = true
	_animate_popup_in(center_popup_win)


func _build_multi_widget() -> void:
	var info := Label.new()
	info.text = "Pilih SEMUA jawaban yang benar:"
	info.add_theme_color_override("font_color", RetroTheme.CYAN)
	pop_answer_box.add_child(info)
	var options: Array = current_q["options"]
	for i in range(options.size()):
		var btn := Button.new()
		btn.text = "[ ]  %s" % options[i]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.focus_mode = Control.FOCUS_NONE
		RetroTheme.style_button(btn, "option")
		btn.pressed.connect(_on_multi_pressed.bind(i))
		pop_answer_box.add_child(btn)
		multi_buttons.append(btn)


func _on_multi_pressed(idx: int) -> void:
	if answered_current:
		return
	audio.play_sfx("blip")
	if selected_multi.has(idx):
		selected_multi.erase(idx)
	else:
		selected_multi.append(idx)
	var options: Array = current_q["options"]
	for i in range(multi_buttons.size()):
		var is_sel: bool = selected_multi.has(i)
		multi_buttons[i].text = "%s  %s" % ["[X]" if is_sel else "[ ]", options[i]]
		RetroTheme.style_button(multi_buttons[i], "option_selected" if is_sel else "option")


func _build_order_widget() -> void:
	var correct_items: Array = current_q["items"]
	order_current_items = correct_items.duplicate()
	for _a in range(8):
		order_current_items.shuffle()
		if order_current_items != correct_items:
			break
	if order_current_items == correct_items and order_current_items.size() >= 2:
		var t = order_current_items[0]
		order_current_items[0] = order_current_items[1]
		order_current_items[1] = t
	_refresh_order_rows(false)


func _refresh_order_rows(show_result: bool) -> void:
	for c in pop_answer_box.get_children():
		c.queue_free()
	var instr := Label.new()
	instr.text = "Gunakan ^ / v atau klik 2 item untuk menukar urutan:"
	instr.add_theme_color_override("font_color", RetroTheme.CYAN)
	pop_answer_box.add_child(instr)
	var correct_items: Array = current_q["items"]
	for i in range(order_current_items.size()):
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		pop_answer_box.add_child(row)
		var item_btn := Button.new()
		item_btn.text = "#%d   %s" % [i + 1, order_current_items[i]]
		item_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		item_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		item_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		item_btn.focus_mode = Control.FOCUS_NONE
		item_btn.disabled = show_result
		if show_result:
			RetroTheme.style_button(item_btn, "option_correct" if order_current_items[i] == correct_items[i] else "option_wrong")
		else:
			RetroTheme.style_button(item_btn, "option_selected" if order_swap_first == i else "option")
			item_btn.pressed.connect(_on_order_item_clicked.bind(i))
		row.add_child(item_btn)
		if not show_result:
			var up_b := Button.new()
			up_b.text = "^"
			up_b.custom_minimum_size = Vector2(40, 0)
			up_b.disabled = (i == 0)
			RetroTheme.style_button(up_b, "ghost")
			up_b.pressed.connect(_on_order_move.bind(i, -1))
			row.add_child(up_b)
			var dn_b := Button.new()
			dn_b.text = "v"
			dn_b.custom_minimum_size = Vector2(40, 0)
			dn_b.disabled = (i == order_current_items.size() - 1)
			RetroTheme.style_button(dn_b, "ghost")
			dn_b.pressed.connect(_on_order_move.bind(i, 1))
			row.add_child(dn_b)


func _on_order_move(idx: int, dir: int) -> void:
	if answered_current:
		return
	var target := idx + dir
	if target < 0 or target >= order_current_items.size():
		return
	audio.play_sfx("blip")
	var t = order_current_items[idx]
	order_current_items[idx] = order_current_items[target]
	order_current_items[target] = t
	order_swap_first = -1
	_refresh_order_rows(false)


func _on_order_item_clicked(idx: int) -> void:
	if answered_current:
		return
	audio.play_sfx("blip")
	if order_swap_first == -1:
		order_swap_first = idx
	elif order_swap_first == idx:
		order_swap_first = -1
	else:
		var t = order_current_items[order_swap_first]
		order_current_items[order_swap_first] = order_current_items[idx]
		order_current_items[idx] = t
		order_swap_first = -1
	_refresh_order_rows(false)


func _build_short_widget() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	pop_answer_box.add_child(row)
	short_line_edit = LineEdit.new()
	short_line_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	short_line_edit.custom_minimum_size = Vector2(0, 48)
	short_line_edit.placeholder_text = "Ketik jawabanmu lalu tekan Enter..."
	short_line_edit.add_theme_font_size_override("font_size", 16)
	short_line_edit.text_submitted.connect(func(_t):
		if not answered_current:
			short_line_edit.release_focus()
			_on_popup_submit()
	)
	row.add_child(short_line_edit)
	var u: String = str(current_q.get("unit", ""))
	if u != "":
		row.add_child(_make_badge(u, Color("#2a2620"), RetroTheme.GOLD))
	short_line_edit.grab_focus()


# ==============================================================================
# EVALUATION & POPUP FEEDBACK
# ==============================================================================

func _on_runner_gate_hit(lane_idx: int) -> void:
	if answered_current or current_q.get("type", "") != "mcq":
		return
	var ans_idx: int = int(current_q["answer"])
	var is_correct := (lane_idx == ans_idx)
	_user_answer_text = "[%s] %s" % [String.chr(65 + lane_idx), current_q["options"][lane_idx]]
	for i in range(lane_cards.size()):
		lane_cards[i].disabled = true
		if i == ans_idx:
			RetroTheme.style_button(lane_cards[i], "option_correct")
		elif i == lane_idx:
			RetroTheme.style_button(lane_cards[i], "option_wrong")
	_resolve_answer(is_correct)


func _on_popup_submit() -> void:
	if answered_current:
		return
	var q_type: String = current_q["type"]
	var is_correct := false
	match q_type:
		"multi":
			if selected_multi.is_empty():
				audio.play_sfx("wrong")
				return
			var exp: Array = current_q["answers"].duplicate()
			var pck: Array = selected_multi.duplicate()
			exp.sort()
			pck.sort()
			is_correct = (exp == pck)
			var picked: Array = []
			for idx in pck:
				picked.append("[%s] %s" % [String.chr(65 + int(idx)), current_q["options"][int(idx)]])
			_user_answer_text = "\n• " + "\n• ".join(picked)
		"order":
			is_correct = (order_current_items == current_q["items"])
			var lines: Array = []
			for i in order_current_items.size():
				lines.append("%d. %s" % [i + 1, order_current_items[i]])
			_user_answer_text = "\n" + "\n".join(lines)
		"short":
			if short_line_edit == null or short_line_edit.text.strip_edges() == "":
				audio.play_sfx("wrong")
				return
			is_correct = QuestionBank.check_short_answer(current_q, short_line_edit.text)
			_user_answer_text = short_line_edit.text.strip_edges()
	_resolve_answer(is_correct)


func _resolve_answer(is_correct: bool) -> void:
	answered_current = true
	_input_lock_timer = 0.25
	if short_line_edit != null and short_line_edit.has_focus():
		short_line_edit.release_focus()
	runner.play_gate_explosion(is_correct)

	if is_correct:
		correct_count += 1
		streak += 1
		max_streak = maxi(max_streak, streak)
		var pts := 200 if streak >= 3 else 100
		if hint_used:
			pts /= 2
		score += pts
		boss_hp = maxi(0, boss_hp - 1)
		runner.attack_boss(streak >= 3)
		get_tree().create_timer(0.32).timeout.connect(_pop_damage.bind("KRITIS!" if streak >= 3 else "KENA!"))
		save_mgr.total_xp += 15
		if is_mistake_mode:
			save_mgr.clear_mistake(current_q["id"])
		else:
			save_mgr.save_data()
		audio.play_sfx("crit" if streak >= 3 else "attack")
		# Close popup so player sees the full-screen 3D explosion!
		center_popup_bg.visible = false
		mcq_top_card.visible = false
		mcq_bottom_bar.visible = false
		if _run_over() and hearts > 0:
			boss_hp = 0
			runner.boss_defeated()
			_flash_banner("%s BERHASIL DIBURU!" % hud_boss_lbl.text, RetroTheme.GOLD)
			_auto_next_timer = 3.4
		else:
			_flash_banner("SERANGAN TELAK  +%d   ·   COMBO x%d" % [pts, streak], RetroTheme.GOLD if streak >= 3 else RetroTheme.GREEN)
			_auto_next_timer = 1.3
	else:
		streak = 0
		hearts = maxi(0, hearts - 1)
		runner.boss_attack()
		_flash_hurt()
		save_mgr.record_mistake(current_q["id"])
		run_mistakes.append(current_q)
		audio.play_sfx("wrong")
		mcq_top_card.visible = false
		mcq_bottom_bar.visible = false

		# Show sleek Center Explanation Popup with Diagram & "Kenapa?" breakdown!
		pop_title_lbl.text = "KAMU TERLUKA  ·  -1 NYAWA"
		pop_type_lbl.text = "  " + QuestionBank.get_type_label(current_q["type"]) + "  "
		pop_topic_lbl.text = "  " + str(current_q.get("topic", "JARKOM")).to_upper() + "  "
		pop_trap_lbl.visible = bool(current_q.get("trap", false))
		pop_prompt_lbl.text = str(current_q["prompt"])
		pop_hint_lbl.text = ""
		pop_answer_box.visible = false
		pop_submit_row.visible = false
		pop_diagram.set_question(current_q)
		pop_diagram.visible = true
		pop_diag_btn.text = "Tutup Diagram"

		pop_feedback_box.visible = true
		pop_feedback_box.add_theme_stylebox_override("panel", RetroTheme.make_panel_style(Color(0.22, 0.07, 0.05, 0.92), RetroTheme.RED, 1, 14, 12))
		pop_fb_header.text = "Jawaban yang Benar & Penjelasan:"
		pop_fb_header.add_theme_color_override("font_color", RetroTheme.RED)
		pop_fb_ans.text = "Jawabanmu: %s\n%s" % [_user_answer_text, QuestionBank.format_correct_answer(current_q)]
		pop_fb_exp.text = _format_explanation(str(current_q.get("explanation", "")))

		var over := _run_over()
		pop_next_btn.text = "Lihat Hasil" if over else "Lanjut Berburu (Space)"
		pop_next_btn.focus_mode = Control.FOCUS_NONE
		center_popup_bg.visible = true
		_animate_popup_in(center_popup_win)

	_refresh_hud()


# Turns "KONSEP: ..." style section headers into colored, spaced-out blocks.
func _format_explanation(raw: String) -> String:
	var header := RegEx.create_from_string("^([A-Z][A-Z /&()'-]{2,40}):\\s*(.*)$")
	var out := PackedStringArray()
	for line in raw.split("\n"):
		var safe := line.replace("[", "[lb]")
		var m := header.search(line)
		if m != null:
			if not out.is_empty() and out[out.size() - 1] != "":
				out.append("")
			out.append("[color=#d9b45a][b]%s[/b][/color]" % m.get_string(1))
			if m.get_string(2) != "":
				out.append(m.get_string(2).replace("[", "[lb]"))
		else:
			out.append(safe)
	return "\n".join(out)


func _on_hint_input(ev: InputEvent) -> void:
	if not (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT):
		return
	if answered_current or hint_used:
		return
	hint_used = true
	audio.play_sfx("blip")
	var txt := "Hint: " + str(current_q.get("hint", ""))
	mcq_hint_lbl.text = txt
	pop_hint_lbl.text = txt


func _run_over() -> bool:
	return hearts <= 0 or current_q_idx >= session_questions.size() - 1


func _on_next_question() -> void:
	_auto_next_timer = -1.0
	audio.play_sfx("blip")
	if _run_over():
		_finish_run()
		return
	current_q_idx += 1
	_load_current_question()


func _finish_run() -> void:
	runner.paused = true
	mcq_top_card.visible = false
	mcq_bottom_bar.visible = false
	center_popup_bg.visible = false

	var answered_total := current_q_idx + 1
	var acc := (float(correct_count) / maxf(1.0, float(answered_total))) * 100.0
	var victory := hearts > 0
	if victory:
		if boss_hp > 0:
			boss_hp = 0
			runner.boss_defeated()
		audio.play_sfx("victory")
		var rank := "S" if acc >= 90.0 else ("A" if acc >= 75.0 else "B")
		if not is_mistake_mode:
			save_mgr.record_stage_clear(current_stage_id, rank)
		res_title_lbl.text = "PERBURUAN SUKSES · RANK %s" % rank
		res_title_lbl.add_theme_color_override("font_color", RetroTheme.GOLD)
		res_sub_lbl.text = StoryData.get_victory_text("final" if is_mistake_mode else current_stage_id)
	else:
		audio.play_sfx("defeat")
		res_title_lbl.text = "PERBURUAN GAGAL"
		res_title_lbl.add_theme_color_override("font_color", RetroTheme.RED)
		res_sub_lbl.text = StoryData.get_defeat_text("final" if is_mistake_mode else current_stage_id)

	var review: Array = []
	for q in run_mistakes:
		review.append("• %s\n   %s" % [q["prompt"], QuestionBank.format_correct_answer(q).replace("\n", "\n   ")])
	res_review_lbl.text = ("Materi yang perlu diulang:\n\n" + "\n\n".join(review)) if not review.is_empty() else "Tanpa satu pun jawaban salah. Sempurna!"
	res_review_scroll.custom_minimum_size.y = 0 if review.is_empty() else 220
	res_stats_lbl.text = "Skor: %d  •  Max Streak: x%d\nBenar: %d / %d (%.0f%%)" % [
		score, max_streak, correct_count, answered_total, acc
	]
	result_overlay.visible = true


# ==============================================================================
# STORY DIALOG
# ==============================================================================

func _build_dialog_overlay() -> void:
	dialog_overlay = ColorRect.new()
	dialog_overlay.color = Color(0.03, 0.025, 0.02, 0.25)
	dialog_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	dialog_overlay.visible = false
	dialog_overlay.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_advance_dialog()
	)
	add_child(dialog_overlay)

	var box := PanelContainer.new()
	box.anchor_left = 0.5
	box.anchor_right = 0.5
	box.anchor_top = 1.0
	box.anchor_bottom = 1.0
	box.offset_left = -520
	box.offset_right = 520
	box.offset_top = -230
	box.offset_bottom = -30
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	box.add_theme_stylebox_override("panel", RetroTheme.make_panel_style(RetroTheme.panel_bg(0.95), RetroTheme.GOLD, 2, 18, 16))
	dialog_overlay.add_child(box)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 18)
	box.add_child(h)

	var pc := SubViewportContainer.new()
	pc.custom_minimum_size = Vector2(150, 150)
	pc.stretch = true
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(pc)
	dialog_portrait_vp = SubViewport.new()
	dialog_portrait_vp.own_world_3d = true
	dialog_portrait_vp.transparent_bg = true
	dialog_portrait_vp.msaa_3d = Viewport.MSAA_4X
	pc.add_child(dialog_portrait_vp)
	var p_env := WorldEnvironment.new()
	p_env.environment = Environment.new()
	p_env.environment.background_mode = Environment.BG_CLEAR_COLOR
	p_env.environment.glow_enabled = true
	p_env.environment.tonemap_mode = Environment.TONE_MAPPER_AGX
	p_env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	p_env.environment.ambient_light_color = Color("#3a332a")
	dialog_portrait_vp.add_child(p_env)
	var p_cam := Camera3D.new()
	p_cam.position = Vector3(0, 1.8, 5.2)
	p_cam.fov = 40
	dialog_portrait_vp.add_child(p_cam)
	p_cam.look_at(Vector3(0, 1.5, 0))
	var p_key := DirectionalLight3D.new()
	p_key.rotation_degrees = Vector3(-25, 35, 0)
	p_key.light_color = Color("#ffe2b8")
	dialog_portrait_vp.add_child(p_key)
	var p_rim := DirectionalLight3D.new()
	p_rim.rotation_degrees = Vector3(-10, 200, 0)
	p_rim.light_energy = 2.0
	p_rim.light_color = Color("#8fb8ff")
	dialog_portrait_vp.add_child(p_rim)

	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 8)
	h.add_child(v)

	var head := HBoxContainer.new()
	v.add_child(head)
	dialog_name_lbl = Label.new()
	dialog_name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	RetroTheme.apply_title_font(dialog_name_lbl, 14)
	head.add_child(dialog_name_lbl)
	var skip := Button.new()
	skip.text = "Lewati >>"
	skip.focus_mode = Control.FOCUS_NONE
	RetroTheme.style_button(skip, "ghost")
	skip.pressed.connect(_end_dialog)
	head.add_child(skip)

	dialog_text_lbl = Label.new()
	dialog_text_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dialog_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog_text_lbl.add_theme_font_size_override("font_size", 18)
	v.add_child(dialog_text_lbl)

	var hint := Label.new()
	hint.text = "Klik / Space untuk lanjut"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint.add_theme_color_override("font_color", RetroTheme.TEXT_MUTED)
	hint.add_theme_font_size_override("font_size", 12)
	v.add_child(hint)


func _play_prologue() -> void:
	save_mgr.seen_prologue = true
	save_mgr.save_data()
	menu_overlay.visible = false
	_play_dialog(StoryData.get_prologue(), _show_menu)


func _play_dialog(lines: Array, on_done: Callable) -> void:
	dialog_lines = lines
	dialog_idx = 0
	dialog_done_cb = on_done
	runner.paused = true
	dialog_overlay.visible = true
	_set_letterbox(true)
	_show_dialog_line()


func _show_dialog_line() -> void:
	var line: Array = dialog_lines[dialog_idx]
	var spk: Dictionary = StoryData.SPEAKERS[line[0]]
	dialog_name_lbl.text = spk["name"]
	dialog_name_lbl.add_theme_color_override("font_color", spk["color"])
	if dialog_model != null:
		dialog_model.queue_free()
	dialog_model = HoloModels.build_creature(line[0], 3.0)
	dialog_portrait_vp.add_child(dialog_model)
	dialog_text_lbl.text = line[1]
	dialog_text_lbl.visible_ratio = 0.0
	if dialog_tween != null and dialog_tween.is_valid():
		dialog_tween.kill()
	dialog_tween = create_tween()
	dialog_tween.tween_property(dialog_text_lbl, "visible_ratio", 1.0, line[1].length() * 0.022)
	audio.play_sfx("blip")


func _advance_dialog() -> void:
	if dialog_text_lbl.visible_ratio < 1.0:
		dialog_tween.kill()
		dialog_text_lbl.visible_ratio = 1.0
		return
	dialog_idx += 1
	if dialog_idx >= dialog_lines.size():
		_end_dialog()
	else:
		_show_dialog_line()


func _end_dialog() -> void:
	if dialog_tween != null and dialog_tween.is_valid():
		dialog_tween.kill()
	dialog_overlay.visible = false
	_set_letterbox(false)
	if dialog_done_cb.is_valid():
		dialog_done_cb.call()


# ==============================================================================
# CINEMATIC & HIT FEEDBACK
# ==============================================================================

func _build_cinematic_layer() -> void:
	hurt_vignette = ColorRect.new()
	hurt_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	hurt_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hurt_vignette.color = Color(0.6, 0.0, 0.0, 0.0)
	add_child(hurt_vignette)
	move_child(hurt_vignette, runner.get_index() + 1)  # above the 3D view, below every panel

	for top in [true, false]:
		var bar := ColorRect.new()
		bar.color = Color.BLACK
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.anchor_right = 1.0
		bar.anchor_top = 0.0 if top else 1.0
		bar.anchor_bottom = 0.0 if top else 1.0
		bar.offset_top = -90.0 if top else 0.0
		bar.offset_bottom = 0.0 if top else 90.0
		add_child(bar)
		move_child(bar, runner.get_index() + 1)
		letterbox_bars.append(bar)

	region_card = VBoxContainer.new()
	region_card.set_anchors_preset(Control.PRESET_CENTER)
	region_card.grow_horizontal = Control.GROW_DIRECTION_BOTH
	region_card.grow_vertical = Control.GROW_DIRECTION_BOTH
	region_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	region_card.modulate.a = 0.0
	add_child(region_card)
	region_sub_lbl = Label.new()
	region_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	region_sub_lbl.add_theme_color_override("font_color", RetroTheme.GOLD)
	RetroTheme.apply_title_font(region_sub_lbl, 11)
	region_card.add_child(region_sub_lbl)
	region_title_lbl = Label.new()
	region_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	region_title_lbl.add_theme_color_override("font_color", Color.WHITE)
	region_title_lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	region_title_lbl.add_theme_constant_override("shadow_outline_size", 12)
	RetroTheme.apply_title_font(region_title_lbl, 46)
	region_card.add_child(region_title_lbl)


func _set_letterbox(on: bool) -> void:
	if _letterbox_tween != null and _letterbox_tween.is_valid():
		_letterbox_tween.kill()
	var tw := create_tween().set_parallel()
	_letterbox_tween = tw
	tw.tween_property(hud_root, "modulate:a", 0.0 if on else 1.0, 0.4)
	tw.tween_property(letterbox_bars[0], "offset_bottom", 80.0 if on else 0.0, 0.5)
	tw.tween_property(letterbox_bars[0], "offset_top", -10.0 if on else -90.0, 0.5)
	tw.tween_property(letterbox_bars[1], "offset_top", -80.0 if on else 0.0, 0.5)
	tw.tween_property(letterbox_bars[1], "offset_bottom", 10.0 if on else 90.0, 0.5)


func _play_region_card(stage_id: String, on_done: Callable) -> void:
	runner.paused = true
	_set_letterbox(true)
	region_sub_lbl.text = "%s  ·  BURUAN: %s" % [QuestionBank.get_stage_by_id(stage_id)["chapter_label"], StoryData.SPEAKERS[stage_id]["name"]]
	region_title_lbl.text = StoryData.get_theme(stage_id)["region"]
	region_card.scale = Vector2(1.08, 1.08)
	region_card.pivot_offset = region_card.size / 2.0
	audio.play_sfx("roar")
	var tw := create_tween()
	tw.set_parallel()
	tw.tween_property(region_card, "modulate:a", 1.0, 0.6)
	tw.tween_property(region_card, "scale", Vector2.ONE, 2.4).set_trans(Tween.TRANS_SINE)
	tw.set_parallel(false)
	tw.tween_property(region_card, "modulate:a", 0.0, 0.5)
	# Skip the follow-up if the player left to the menu while the card was showing
	tw.tween_callback(func():
		if not menu_overlay.visible:
			on_done.call()
	)


func _flash_hurt() -> void:
	var tw := create_tween()
	tw.tween_property(hurt_vignette, "color:a", 0.35, 0.06)
	tw.tween_property(hurt_vignette, "color:a", 0.0, 0.5)


func _pop_damage(txt: String) -> void:
	# Floating hit text over the monster, rising and fading out
	var lbl := Label.new()
	lbl.text = txt
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_color_override("font_color", RetroTheme.GOLD if txt == "KRITIS!" else Color.WHITE)
	lbl.add_theme_color_override("font_outline_color", Color(0.15, 0.05, 0.0))
	lbl.add_theme_constant_override("outline_size", 10)
	RetroTheme.apply_title_font(lbl, 30 if txt == "KRITIS!" else 22)
	add_child(lbl)
	var p := runner.get_boss_screen_pos() + Vector2(randf_range(-60, 60), -40)
	lbl.position = p - Vector2(80, 0)
	var tw := create_tween().set_parallel()
	tw.tween_property(lbl, "position:y", p.y - 90.0, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.9).set_delay(0.3)
	tw.chain().tween_callback(lbl.queue_free)


# ==============================================================================
# PAUSE MENU
# ==============================================================================

func _build_pause_overlay() -> void:
	pause_overlay = ColorRect.new()
	pause_overlay.color = Color(0.03, 0.025, 0.02, 0.7)
	pause_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_overlay.visible = false
	add_child(pause_overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_overlay.add_child(center)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(340, 0)
	v.add_theme_constant_override("separation", 10)
	center.add_child(v)
	var title := Label.new()
	title.text = "JEDA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	RetroTheme.apply_title_font(title, 28)
	v.add_child(title)
	var sep := ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 1)
	sep.color = RetroTheme.BORDER_LIGHT
	v.add_child(sep)

	btn_pace = Button.new()
	btn_sfx = Button.new()
	var items := [
		["Lanjutkan", _close_pause, "primary"],
		["Grimoire (Cheatsheet)", _open_grimoire, "ghost"],
		["Mode: Santai", _on_toggle_pace, "ghost"],
		["Suara: Nyala", _on_toggle_sfx, "ghost"],
		["Keluar ke Menu Utama", _show_menu, "danger"],
	]
	for it in items:
		var b: Button = btn_pace if it[0].begins_with("Mode") else (btn_sfx if it[0].begins_with("Suara") else Button.new())
		b.text = it[0]
		b.custom_minimum_size = Vector2(0, 44)
		b.focus_mode = Control.FOCUS_NONE
		RetroTheme.style_button(b, it[2])
		b.pressed.connect(it[1])
		v.add_child(b)


func _open_pause() -> void:
	if menu_overlay.visible or result_overlay.visible or dialog_overlay.visible or region_card.modulate.a > 0.0:
		return
	audio.play_sfx("blip")
	runner.paused = true
	pause_overlay.visible = true


func _close_pause() -> void:
	audio.play_sfx("blip")
	pause_overlay.visible = false
	if not answered_current and not center_popup_bg.visible:
		runner.paused = false

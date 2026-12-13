class_name RetroTheme
extends RefCounted

# Grounded fantasy UI: charcoal panels, thin bronze borders, sharp corners, spaced caps titles.

const BG_DEEP := Color("#0d0b09")
const BG_PANEL := Color(0.075, 0.068, 0.058, 0.92)
const BORDER_LIGHT := Color(0.78, 0.66, 0.45, 0.28)
const BORDER_DARK := Color("#050710")
const GOLD := Color("#d9b45a")
const CYAN := Color("#8fd3c7")
const GREEN := Color("#9ccc65")
const RED := Color("#e0604c")
const PURPLE := Color("#b49ad9")
const TEXT_MAIN := Color("#ece6d8")
const TEXT_MUTED := Color("#a39b8a")

static var _title_font: FontVariation = null


static func panel_bg(alpha: float) -> Color:
	return Color(BG_PANEL.r, BG_PANEL.g, BG_PANEL.b, alpha)


static func get_title_font() -> Font:
	if _title_font == null:
		_title_font = FontVariation.new()
		_title_font.base_font = ThemeDB.fallback_font
		_title_font.variation_embolden = 0.6
		_title_font.spacing_glyph = 2
	return _title_font


static func get_body_font() -> Font:
	return ThemeDB.fallback_font


static func apply_title_font(ctrl: Control, size: int = 14) -> void:
	ctrl.add_theme_font_size_override("font_size", size + 3)
	ctrl.add_theme_font_override("font", get_title_font())
	if ctrl is Label:
		ctrl.uppercase = true


static func make_panel_style(bg: Color = BG_PANEL, border: Color = BORDER_LIGHT, border_w: int = 1, pad: int = 16, radius: int = 14) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(maxi(1, mini(border_w, 2)))
	sb.set_corner_radius_all(mini(radius, 3))  # callers pass legacy rounded radii; the look is sharp now
	sb.content_margin_left = pad
	sb.content_margin_right = pad
	sb.content_margin_top = pad
	sb.content_margin_bottom = pad
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.5)
	sb.shadow_size = 18
	return sb


static func make_button_style(bg: Color, border: Color, pad_x: int = 16, pad_y: int = 10, radius: int = 10) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(mini(radius, 2))
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


static func style_button(btn: Button, variant: String = "default") -> void:
	var bg := Color(0.09, 0.08, 0.07, 0.9)
	var border := BORDER_LIGHT
	var txt_col := TEXT_MAIN
	match variant:
		"primary":
			bg = Color(0.24, 0.18, 0.09, 0.94)
			border = GOLD
			txt_col = Color("#f6ecd2")
		"grimoire":
			bg = Color(0.15, 0.11, 0.2, 0.92)
			border = PURPLE
		"warn":
			bg = Color(0.3, 0.16, 0.05, 0.92)
			border = GOLD
		"danger":
			bg = Color(0.3, 0.07, 0.05, 0.92)
			border = RED
		"ghost":
			bg = Color(0.08, 0.07, 0.06, 0.75)
			border = Color(0.78, 0.66, 0.45, 0.2)
		"option":
			bg = Color(0.08, 0.07, 0.06, 0.88)
			border = BORDER_LIGHT
		"option_selected":
			bg = Color(0.2, 0.16, 0.08, 0.95)
			border = GOLD
		"option_correct":
			bg = Color(0.12, 0.2, 0.08, 0.95)
			border = GREEN
		"option_wrong":
			bg = Color(0.25, 0.06, 0.04, 0.95)
			border = RED
		"option_missed":
			bg = Color(0.22, 0.16, 0.03, 0.95)
			border = GOLD

	var normal := make_button_style(bg, border)
	var hover := make_button_style(bg.lightened(0.10), border.lightened(0.20))
	var pressed := make_button_style(bg.darkened(0.08), GOLD)
	var disabled := make_button_style(bg.darkened(0.30), Color(0.3, 0.35, 0.5, 0.18))

	if variant == "option_selected":
		normal.set_border_width_all(2)
		hover.set_border_width_all(2)

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", hover)
	btn.add_theme_stylebox_override("disabled", disabled)
	btn.add_theme_color_override("font_color", txt_col)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", Color.WHITE)
	btn.add_theme_color_override("font_disabled_color", Color(0.6, 0.65, 0.78, 0.55))


static func build_base_theme() -> Theme:
	var theme := Theme.new()
	theme.default_font_size = 15

	theme.set_stylebox("panel", "PanelContainer", make_panel_style())

	theme.set_stylebox("normal", "Button", make_button_style(Color("#1a1612"), BORDER_LIGHT))
	theme.set_stylebox("hover", "Button", make_button_style(Color("#2a231b"), GOLD))
	theme.set_stylebox("pressed", "Button", make_button_style(Color("#14110d"), GOLD))
	theme.set_stylebox("focus", "Button", make_button_style(Color("#2a231b"), GOLD))
	theme.set_stylebox("disabled", "Button", make_button_style(Color("#100e0b"), Color(0.5, 0.45, 0.35, 0.15)))
	theme.set_color("font_color", "Button", TEXT_MAIN)
	theme.set_color("font_hover_color", "Button", Color.WHITE)

	var le_normal := make_panel_style(Color("#14110d"), BORDER_LIGHT, 1, 12, 10)
	le_normal.shadow_size = 0
	var le_focus := make_panel_style(Color("#1a1510"), GOLD, 2, 12, 10)
	le_focus.shadow_size = 0
	theme.set_stylebox("normal", "LineEdit", le_normal)
	theme.set_stylebox("focus", "LineEdit", le_focus)
	theme.set_color("font_color", "LineEdit", Color.WHITE)
	theme.set_color("font_placeholder_color", "LineEdit", Color(0.58, 0.65, 0.78, 0.65))

	var pb_bg := StyleBoxFlat.new()
	pb_bg.bg_color = Color("#14110d")
	pb_bg.set_corner_radius_all(6)
	var pb_fill := StyleBoxFlat.new()
	pb_fill.bg_color = GOLD
	pb_fill.set_corner_radius_all(6)
	theme.set_stylebox("background", "ProgressBar", pb_bg)
	theme.set_stylebox("fill", "ProgressBar", pb_fill)

	theme.set_color("font_color", "Label", TEXT_MAIN)
	theme.set_color("default_color", "RichTextLabel", TEXT_MAIN)

	return theme

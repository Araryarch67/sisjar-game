class_name RunnerArena3D
extends Control

# PACKET QUEST — 3D gate-choice quiz runner through realistic wild regions (Forward+).
# - The hunter runs down a forest trail lined with Poly Haven CC0 rocks, trees and cliffs
# - MCQ: 4 rune-stone gates approach; A/D steers, W/Space charges through the chosen gate
# - Other question types: an ancient seal blocks the trail until answered
# - The region's monster looms in the fog at the end of the trail and reacts to every answer

signal gate_hit(lane_index: int)
signal barrier_reached

const LANE_XS := [-4.8, -1.6, 1.6, 4.8]
const GATE_START_Z := -34.0
const PLAYER_Z := 0.0
const BOSS_POS := Vector3(0, 0, -46.0)
const BOSS_HEIGHT := 14.0
const GROUND_TILE := 3.5   # metres per checker repeat on the trail

# Roadside props: [model id, scale min, scale max]
const PROPS := [
	["boulder_01", 1.6, 2.6],
	["quiver_tree_01", 2.6, 3.4],
	["dead_quiver_trunk", 3.0, 4.2],
	["tree_stump_01", 1.6, 2.2],
	["rock_moss_set_01", 0.8, 1.1],
	["fern_02", 1.4, 2.0],
	["dead_tree_trunk", 1.3, 1.8],
	["rock_face_01", 1.2, 1.6],
]

var audio: RetroAudio = null
var running: bool = false
var paused: bool = true
var waiting_barrier: bool = false
var fever_mode: bool = false

var current_lane: int = -1      # -1 = between lanes, nothing chosen yet
var relax_mode: bool = true
var _gate_mode: String = "mcq"
var _gate_z: float = GATE_START_Z
var _base_speed: float = 1.35
var _dashing: bool = false
var _cam_shake: float = 0.0
var _time: float = 0.0
var _scroll: float = 0.0

var _world: Node3D
var _camera: Camera3D
var _env: Environment
var _sky_mat: ProceduralSkyMaterial
var _sun: DirectionalLight3D
var _ground_mats: Array = []
var _player_root: Node3D
var _hero: Node3D
var _fever_ring: MeshInstance3D

var _gates_root: Node3D
var _lane_gates: Array = []      # dicts {root, label3d, light}
var _barrier_wall: Node3D
var _veil_mat: StandardMaterial3D
var _scenery_strips: Array = []
var _sparks: Array = []

var _boss_root: Node3D
var _boss: Node3D = null
var _boss_flash: float = 0.0
var _boss_lunge: float = 0.0
var _boss_sink: float = 0.0      # tweened when the monster is defeated
var _dying_t: float = -1.0


func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_build_world()
	set_stage_theme("ch1")


func setup_audio(a: RetroAudio) -> void:
	audio = a


func start_question_gate(q_type: String, option_texts: Array = []) -> void:
	_gate_mode = "mcq" if q_type == "mcq" else "barrier"
	_gate_z = GATE_START_Z if _gate_mode == "mcq" else -16.0
	_dashing = false
	waiting_barrier = false
	paused = false
	running = true
	current_lane = -1
	_gates_root.visible = true
	_gates_root.position.z = _gate_z
	_barrier_wall.visible = (_gate_mode == "barrier")
	for i in range(4):
		_lane_gates[i]["root"].visible = _gate_mode == "mcq" and i < option_texts.size()


func trigger_dash() -> void:
	if not running or paused or waiting_barrier or _gate_mode != "mcq" or current_lane < 0:
		return
	_dashing = true
	if audio != null:
		audio.play_sfx("whoosh")


func set_lane(idx: int) -> void:
	if paused or waiting_barrier or _dashing:
		return
	var clamped := clampi(idx, 0, 3)
	if clamped != current_lane:
		current_lane = clamped
		if audio != null:
			audio.play_sfx("blip")


func play_gate_explosion(is_correct: bool) -> void:
	var origin := Vector3(_lane_x(), 1.4, -1.0)
	_spawn_sparks(origin, Color("#ffb347") if is_correct else Color("#8a1010"), 28 if is_correct else 18)
	_cam_shake = 0.22 if is_correct else 0.38
	_gates_root.visible = false
	# Hold until the next question loads; otherwise the checkpoint is reached again and re-emits barrier_reached
	paused = true


func _lane_x() -> float:
	return 0.0 if current_lane < 0 else LANE_XS[current_lane]


func set_fever(is_fever: bool) -> void:
	fever_mode = is_fever
	_fever_ring.visible = is_fever


func set_stage_theme(stage_id: String) -> void:
	var th: Dictionary = StoryData.get_theme(stage_id)
	_sky_mat.sky_top_color = th["sky"]
	_sky_mat.sky_horizon_color = th["fog"]
	_sky_mat.ground_horizon_color = th["fog"]
	_sky_mat.ground_bottom_color = th["fog"].darkened(0.5)
	_env.volumetric_fog_albedo = th["fog"]
	_env.volumetric_fog_density = th["fog_density"]
	_env.fog_light_color = th["fog"]
	_sun.light_color = th["sun"]
	_sun.light_energy = th["sun_energy"]
	var accent: Color = th["accent"]
	for g in _lane_gates:
		(g["label3d"] as Label3D).modulate = accent.lightened(0.3)
		(g["light"] as OmniLight3D).light_color = accent
	_veil_mat.albedo_color = Color(accent.r, accent.g, accent.b, 0.18)
	_veil_mat.emission = accent
	if _boss != null:
		_boss.queue_free()
	_boss_sink = 0.0
	_dying_t = -1.0
	_boss_root.rotation = Vector3.ZERO
	_boss = HoloModels.build_creature(stage_id, BOSS_HEIGHT)
	_boss_root.add_child(_boss)


func attack_boss(crit: bool) -> void:
	# A glowing bolt flies from the hunter into the monster, then the hit lands
	var col := Color("#ffd27a") if crit else Color("#ff9a3c")
	var bolt := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.22
	sm.height = 0.44
	bolt.mesh = sm
	bolt.material_override = HoloModels.glow_mat(col, 8.0)
	var bl := OmniLight3D.new()
	bl.light_color = col
	bl.light_energy = 3.0
	bl.omni_range = 6.0
	bolt.add_child(bl)
	var start := _player_root.position + Vector3(0, 1.5, -0.6)
	var target := get_boss_center()
	bolt.position = start
	_world.add_child(bolt)
	if audio != null:
		audio.play_sfx("whoosh")
	var tw := create_tween()
	tw.tween_property(bolt, "position", target, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		bolt.queue_free()
		_boss_flash = 0.35
		_spawn_sparks(target, col, 46 if crit else 30, 7.0)
		_cam_shake = 0.32 if crit else 0.2
		if audio != null:
			audio.play_sfx("impact")
	)


func boss_attack() -> void:
	_boss_lunge = 0.6
	_cam_shake = 0.45
	if audio != null:
		audio.play_sfx("roar")


func boss_defeated() -> void:
	_dying_t = 0.0
	var tw := create_tween()
	tw.tween_interval(0.5)
	tw.tween_property(self, "_boss_sink", BOSS_HEIGHT * 1.3, 2.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	if audio != null:
		audio.play_sfx("roar")


func get_boss_center() -> Vector3:
	return _boss_root.position + Vector3(0, BOSS_HEIGHT * 0.55, 0)


func get_boss_screen_pos() -> Vector2:
	return _camera.unproject_position(get_boss_center())


# ==============================================================================
# WORLD CONSTRUCTION
# ==============================================================================

# Asset-free materials: a tiny two-tone checker texture keeps the ground scroll readable.
const SURFACES := {
	"trail": [Color("#6b5a45"), Color("#5e4f3d")],
	"side": [Color("#4a5a3c"), Color("#415034")],
	"stone": [Color("#7a7468"), Color("#6c675c")],
}


func _pbr(kind: String, uv_scale: Vector3, triplanar: bool = false) -> StandardMaterial3D:
	var cols: Array = SURFACES[kind]
	var img := Image.create(2, 2, false, Image.FORMAT_RGB8)
	img.set_pixel(0, 0, cols[0])
	img.set_pixel(1, 1, cols[0])
	img.set_pixel(1, 0, cols[1])
	img.set_pixel(0, 1, cols[1])
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.roughness = 0.95
	m.uv1_scale = uv_scale
	m.uv1_triplanar = triplanar
	return m


func _flat(col: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.9
	return m


# Simple block stand-ins for roadside props: rocks, trees, stumps, cliffs.
func _model(id: String) -> Node3D:
	var root := Node3D.new()
	var rock := _flat(Color("#6f6a60"))
	var bark := _flat(Color("#5a4632"))
	var leaf := _flat(Color("#4f6b3a"))
	if "tree" in id or "trunk" in id or "fern" in id:
		var h := 2.2 if "fern" not in id else 0.6
		_box(root, Vector3(0.35, h, 0.35), bark, Vector3(0, h * 0.5, 0))
		if "dead" not in id:
			_box(root, Vector3(1.6, 1.2, 1.6), leaf, Vector3(0, h + 0.5, 0))
	elif "stump" in id:
		_box(root, Vector3(0.8, 0.6, 0.8), bark, Vector3(0, 0.3, 0))
	elif "cliff" in id:
		_box(root, Vector3(4.0, 5.0, 6.0), rock, Vector3(0, 2.5, 0))
	elif "root" in id:
		for i in 3:
			var b := _box(root, Vector3(0.4, 0.4, 3.0), bark, Vector3(0, 0.3, 0))
			b.rotation.y = i * PI / 3.0
	else:
		var b := _box(root, Vector3(1.0, 0.7, 0.9), rock, Vector3(0, 0.35, 0))
		b.rotation = Vector3(0.2, randf() * TAU, 0.1)
	return root


func _box(parent: Node3D, size: Vector3, mat: Material, pos: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


func _build_world() -> void:
	var svc := SubViewportContainer.new()
	svc.set_anchors_preset(Control.PRESET_FULL_RECT)
	svc.stretch = true
	svc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(svc)

	var vp := SubViewport.new()
	vp.size = Vector2i(1280, 720)
	vp.handle_input_locally = false
	vp.msaa_3d = Viewport.MSAA_2X
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	svc.add_child(vp)

	_world = Node3D.new()
	vp.add_child(_world)

	_sky_mat = ProceduralSkyMaterial.new()
	var sky := Sky.new()
	sky.sky_material = _sky_mat
	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY
	_env.sky = sky
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	_env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	_env.tonemap_mode = Environment.TONE_MAPPER_AGX
	_env.tonemap_exposure = 1.0
	_env.ssao_enabled = true
	_env.ssao_intensity = 1.6
	_env.glow_enabled = true
	_env.glow_intensity = 0.4
	_env.glow_bloom = 0.05
	_env.fog_enabled = true
	_env.fog_density = 0.004
	_env.fog_sky_affect = 0.35
	_env.volumetric_fog_enabled = true
	_env.volumetric_fog_length = 90.0
	_env.volumetric_fog_anisotropy = 0.6
	_env.adjustment_enabled = true
	_env.adjustment_contrast = 1.08
	_env.adjustment_saturation = 0.92
	var we := WorldEnvironment.new()
	we.environment = _env
	_world.add_child(we)

	_sun = DirectionalLight3D.new()
	_sun.rotation_degrees = Vector3(-28, 160, 0)
	_sun.shadow_enabled = true
	_sun.directional_shadow_max_distance = 70.0
	_sun.light_volumetric_fog_energy = 1.5
	_world.add_child(_sun)

	# Ground: a dirt trail flanked by rocky terrain; UV offset scrolls to simulate running
	var trail_mat := _pbr("trail", Vector3(14.0 / GROUND_TILE, 140.0 / GROUND_TILE, 1))
	var side_mat := _pbr("side", Vector3(40.0 / 5.0, 140.0 / 5.0, 1))
	_ground_mats = [trail_mat, side_mat]
	_plane(Vector2(14.0, 140.0), trail_mat, Vector3(0, 0, -55))
	for side in [-1.0, 1.0]:
		_plane(Vector2(40.0, 140.0), side_mat, Vector3(side * 27.0, -0.05, -55))

	_build_canyon()

	# Scrolling strips of roadside props
	for i in range(10):
		var strip := Node3D.new()
		strip.position = Vector3(0, 0, -float(i) * 9.0)
		_world.add_child(strip)
		for side in [-1.0, 1.0]:
			var p: Array = PROPS[randi() % PROPS.size()]
			var prop := _model(p[0])
			prop.scale = Vector3.ONE * randf_range(p[1], p[2])
			prop.rotation.y = randf() * TAU
			prop.position = Vector3(side * randf_range(9.5, 13.0), 0, randf_range(-2.0, 2.0))
			strip.add_child(prop)
		_scenery_strips.append(strip)

	_build_dust()

	_boss_root = Node3D.new()
	_boss_root.position = BOSS_POS
	_world.add_child(_boss_root)

	# Player
	_player_root = Node3D.new()
	_player_root.position = Vector3(_lane_x(), 0.0, PLAYER_Z)
	_world.add_child(_player_root)
	_hero = HoloModels.build_creature("bit", 1.8)
	_hero.rotation.y = PI  # face down the trail (-Z)
	_player_root.add_child(_hero)
	var lantern := OmniLight3D.new()
	lantern.light_color = Color("#ffc27a")
	lantern.light_energy = 1.4
	lantern.omni_range = 5.0
	lantern.shadow_enabled = true
	lantern.position = Vector3(0.6, 1.4, -0.4)
	_player_root.add_child(lantern)

	_fever_ring = MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.95
	tm.outer_radius = 1.05
	_fever_ring.mesh = tm
	_fever_ring.material_override = HoloModels.glow_mat(Color("#ffb347"), 3.0)
	_fever_ring.position = Vector3(0, 0.05, 0)
	_fever_ring.visible = false
	_player_root.add_child(_fever_ring)

	# Rune-stone gates
	var stone := _pbr("stone", Vector3(0.6, 0.6, 0.6), true)
	_gates_root = Node3D.new()
	_gates_root.visible = false
	_world.add_child(_gates_root)
	for i in range(4):
		var g_node := Node3D.new()
		g_node.position = Vector3(LANE_XS[i], 0.0, 0.0)
		_gates_root.add_child(g_node)
		for px in [-1.3, 1.3]:
			_box(g_node, Vector3(0.45, 3.4, 0.45), stone, Vector3(px, 1.7, 0))
		_box(g_node, Vector3(3.2, 0.45, 0.55), stone, Vector3(0, 3.55, 0))
		var l3 := Label3D.new()
		l3.text = String.chr(65 + i)
		l3.position = Vector3(0, 1.9, 0.0)
		l3.font_size = 128
		l3.pixel_size = 0.01
		l3.outline_size = 12
		l3.outline_modulate = Color(0, 0, 0, 0.6)
		l3.shaded = false
		g_node.add_child(l3)
		var glow := OmniLight3D.new()
		glow.light_energy = 1.2
		glow.omni_range = 3.5
		glow.position = Vector3(0, 3.0, 0.8)
		g_node.add_child(glow)
		_lane_gates.append({"root": g_node, "label3d": l3, "light": glow})

	# Ancient seal: stone pillars with a glowing magic veil across the trail
	_barrier_wall = Node3D.new()
	_barrier_wall.visible = false
	_gates_root.add_child(_barrier_wall)
	for px in [-6.8, 6.8]:
		_box(_barrier_wall, Vector3(0.9, 5.0, 0.9), stone, Vector3(px, 2.5, 0))
	_veil_mat = StandardMaterial3D.new()
	_veil_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_veil_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_veil_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_veil_mat.emission_enabled = true
	_veil_mat.emission_energy_multiplier = 1.5
	_box(_barrier_wall, Vector3(12.8, 4.4, 0.02), _veil_mat, Vector3(0, 2.2, 0))
	var bl3 := Label3D.new()
	bl3.text = "SEGEL KUNO"
	bl3.position = Vector3(0, 4.8, 0)
	bl3.font_size = 64
	bl3.outline_size = 8
	bl3.shaded = false
	_barrier_wall.add_child(bl3)

	_camera = Camera3D.new()
	_camera.fov = 60.0
	_camera.position = Vector3(0, 3.2, 6.0)
	_world.add_child(_camera)


func _plane(size: Vector2, mat: Material, pos: Vector3) -> void:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = size
	mi.mesh = pm
	mi.material_override = mat
	mi.position = pos
	_world.add_child(mi)


func _build_canyon() -> void:
	# Static cliffs and giant roots far from the trail: they frame the monster's lair
	for i in range(6):
		for side in [-1.0, 1.0]:
			var cliff := _model("namaqualand_cliff_01")
			cliff.scale = Vector3.ONE * randf_range(3.5, 5.0)
			cliff.rotation.y = (PI / 2.0 if side > 0 else -PI / 2.0) + randf_range(-0.4, 0.4)
			cliff.position = Vector3(side * randf_range(30.0, 38.0), -1.0, -10.0 - i * 22.0)
			_world.add_child(cliff)
	for x in [-14.0, 15.0]:
		var roots := _model("root_cluster_01")
		roots.scale = Vector3.ONE * 3.0
		roots.rotation.y = randf() * TAU
		roots.position = Vector3(x, 0, -42.0)
		_world.add_child(roots)


func _build_dust() -> void:
	# Pollen and dust motes catching the light around the camera
	var p := CPUParticles3D.new()
	p.amount = 160
	p.lifetime = 6.0
	p.preprocess = 6.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(14, 5, 18)
	p.direction = Vector3(0, 0, 1)
	p.spread = 40.0
	p.gravity = Vector3(0, -0.05, 0)
	p.initial_velocity_min = 0.3
	p.initial_velocity_max = 1.2
	var qm := QuadMesh.new()
	qm.size = Vector2(0.03, 0.03)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.albedo_color = Color(1.0, 0.95, 0.85, 0.6)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qm.material = m
	p.mesh = qm
	p.position = Vector3(0, 4, -12)
	_world.add_child(p)


# ==============================================================================
# REAL-TIME LOOP
# ==============================================================================

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_time += delta

	# Strafe into the active lane with a slight lean; a light running bob while moving
	var target_x: float = _lane_x()
	_player_root.position.x = lerpf(_player_root.position.x, target_x, 12.0 * delta)
	var tilt := clampf((target_x - _player_root.position.x) * -0.1, -0.25, 0.25)
	_player_root.rotation.z = lerpf(_player_root.rotation.z, tilt, 10.0 * delta)
	var moving := running and not paused and not waiting_barrier
	_hero.position.y = absf(sin(_time * (14.0 if _dashing else 9.0))) * (0.12 if moving else 0.0)
	HoloModels.animate(_hero, _time, delta)

	# Monster: slow breathing sway, hit flash, lunge on attack
	if _boss != null:
		_boss_flash = maxf(0.0, _boss_flash - delta)
		_boss_lunge = maxf(0.0, _boss_lunge - delta)
		var lunge := sin(_boss_lunge / 0.6 * PI) * 14.0
		_boss_root.position = BOSS_POS + Vector3(sin(_time * 0.4) * 1.0, -_boss_sink, lunge)
		_boss_root.rotation.y = sin(_time * 0.3) * 0.15
		if _dying_t >= 0.0:
			# Death throes: the monster topples sideways while bursts of embers erupt from it
			_dying_t += delta
			_boss_root.rotation.z = minf(_dying_t * 0.25, 0.6)
			_cam_shake = maxf(_cam_shake, 0.12)
			_boss_flash = 0.2 if fmod(_dying_t, 0.3) < 0.15 else 0.0
			if fmod(_dying_t, 0.18) < delta and _dying_t < 2.6:
				var off := Vector3(randf_range(-4, 4), randf_range(-3, 5), 0)
				_spawn_sparks(get_boss_center() + off, Color("#ffb347"), 20, 6.0)
		_boss_root.scale = Vector3.ONE * (1.0 + sin(_time * 1.2) * 0.015)
		HoloModels.set_flash(_boss, _boss_flash * 1.5)
		HoloModels.animate(_boss, _time, delta)

	var shake := Vector3.ZERO
	if _cam_shake > 0.0:
		_cam_shake = maxf(0.0, _cam_shake - delta * 1.4)
		shake = Vector3(randf_range(-_cam_shake, _cam_shake), randf_range(-_cam_shake, _cam_shake), 0)
	_camera.position = Vector3(_player_root.position.x * 0.25, 2.4, 4.6) + shake
	_camera.look_at(Vector3(_player_root.position.x * 0.15, 1.2, -16.0), Vector3.UP)
	_camera.fov = lerpf(_camera.fov, 70.0 if _dashing else 60.0, 6.0 * delta)

	var alive_sp: Array = []
	for sp in _sparks:
		var life: float = float(sp["life"]) - delta
		var sn: Node3D = sp["node"]
		if life <= 0.0:
			sn.queue_free()
		else:
			var v: Vector3 = sp["vel"]
			v.y -= 6.0 * delta
			sn.position += v * delta
			sn.scale = Vector3.ONE * clampf(life / 0.7, 0.1, 1.0)
			sp["vel"] = v
			sp["life"] = life
			alive_sp.append(sp)
	_sparks = alive_sp

	if not moving:
		return

	var speed := 22.0 if _dashing else (13.0 if fever_mode else 8.0)
	for strip in _scenery_strips:
		var s_node: Node3D = strip
		s_node.position.z += speed * delta
		if s_node.position.z > 10.0:
			s_node.position.z -= 90.0
	_scroll += speed * delta
	(_ground_mats[0] as StandardMaterial3D).uv1_offset.y = -_scroll / GROUND_TILE
	(_ground_mats[1] as StandardMaterial3D).uv1_offset.y = -_scroll / 5.0

	if _gate_mode == "mcq":
		if _dashing:
			_gate_z += 30.0 * delta
		elif relax_mode:
			if _gate_z < -8.5:
				_gate_z = minf(-8.5, _gate_z + 20.0 * delta)
		else:
			_gate_z += _base_speed * delta
		_gates_root.position.z = _gate_z
		if _gate_z >= PLAYER_Z - 0.6:
			paused = true
			_dashing = false
			gate_hit.emit(current_lane)
	else:
		_gate_z += 13.0 * delta
		_gates_root.position.z = _gate_z
		if _gate_z >= PLAYER_Z - 3.6:
			waiting_barrier = true
			barrier_reached.emit()


func _spawn_sparks(origin: Vector3, col: Color, count: int, size: float = 1.0) -> void:
	var mat := HoloModels.glow_mat(col, 6.0)
	var sm := SphereMesh.new()
	sm.radius = 0.05 * size
	sm.height = 0.1 * size
	sm.radial_segments = 6
	sm.rings = 3
	for _i in range(count):
		var mi := MeshInstance3D.new()
		mi.mesh = sm
		mi.material_override = mat
		mi.position = origin
		_world.add_child(mi)
		var vel := Vector3(randf_range(-5.0, 5.0), randf_range(2.0, 7.0), randf_range(-5.0, 3.0)) * sqrt(size)
		_sparks.append({"node": mi, "vel": vel, "life": 0.7})

class_name HoloModels
extends RefCounted

# Procedural sci-fi hologram models (no external assets): BIT, Prof. ARPA and the four bosses.
# Each model is built from primitive meshes with a fresnel "hologram" shader.
# Nodes that move carry meta "spin" (rad/s per axis) or "wave" (phase); call animate() every frame.

const COLORS := {
	"bit": Color("#4cc9f0"),
	"arpa": Color("#b388ff"),
	"ch1": Color("#ffb703"),
	"ch2": Color("#e056fd"),
	"ch3": Color("#ff6b35"),
	"final": Color("#ef233c"),
}

const HOLO_SHADER := """
shader_type spatial;
uniform vec4 base_color : source_color = vec4(0.02, 0.025, 0.05, 1.0);
uniform vec4 glow_color : source_color = vec4(0.3, 0.8, 1.0, 1.0);
uniform float glow_strength = 3.0;
uniform float flash = 0.0;
varying vec3 world_pos;
void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
	float scan = smoothstep(0.85, 1.0, sin(world_pos.y * 18.0 - TIME * 5.0));
	ALBEDO = base_color.rgb;
	METALLIC = 0.85;
	ROUGHNESS = 0.22;
	EMISSION = glow_color.rgb * glow_strength * (rim + scan * 0.25 + 0.04) + vec3(flash * 4.0);
}
"""

static var _shader: Shader = null


static func holo_mat(col: Color, strength: float = 3.0) -> ShaderMaterial:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = HOLO_SHADER
	var m := ShaderMaterial.new()
	m.shader = _shader
	m.set_shader_parameter("glow_color", col)
	m.set_shader_parameter("glow_strength", strength)
	return m


static func glow_mat(col: Color, energy: float = 3.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = energy
	return m


static func build(id: String) -> Node3D:
	var root := Node3D.new()
	root.set_meta("anim", [])
	root.set_meta("holo", [])
	var col: Color = COLORS.get(id, COLORS["bit"])
	match id:
		"bit": _build_bit(root, col)
		"arpa": _build_arpa(root, col)
		"ch1": _build_golem(root, col)
		"ch2": _build_wraith(root, col)
		"ch3": _build_dragon(root, col)
		_: _build_overlord(root, col)
	return root


static func animate(root: Node3D, t: float, delta: float) -> void:
	for n in root.get_meta("anim", []):
		var node: Node3D = n
		if node.has_meta("spin"):
			node.rotation += node.get_meta("spin") * delta
		if node.has_meta("wave"):
			var ph: float = node.get_meta("wave")
			node.position.y = sin(t * 2.2 + ph) * 0.9
			node.rotation.z = cos(t * 2.2 + ph) * 0.35


static func set_flash(root: Node3D, amount: float) -> void:
	for m in root.get_meta("holo", []):
		(m as ShaderMaterial).set_shader_parameter("flash", amount)
	if root.has_meta("overlay"):
		(root.get_meta("overlay") as StandardMaterial3D).albedo_color.a = amount


static func build_creature(id: String, height: float) -> Node3D:
	# Uses a generated model from res://assets/monsters/<id>.glb when present (scaled to `height`,
	# feet on the origin); otherwise falls back to the procedural hologram.
	var path := "res://assets/monsters/%s.glb" % id
	if not ResourceLoader.exists(path):
		var holo := build(id)
		var nominal := 1.2 if id in ["bit", "arpa"] else 5.0
		holo.scale = Vector3.ONE * height / nominal
		holo.position.y = height * 0.5
		return holo
	var root := Node3D.new()
	root.set_meta("anim", [])
	var model: Node3D = load(path).instantiate()
	root.add_child(model)
	var box := mesh_aabb(model, Transform3D.IDENTITY)
	var k := height / maxf(box.size.y, 0.001)
	model.scale = Vector3.ONE * k
	model.position = -Vector3(box.get_center().x, box.position.y, box.get_center().z) * k
	# Hit flash: a white overlay on every mesh whose alpha set_flash() drives
	var overlay := StandardMaterial3D.new()
	overlay.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	overlay.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	overlay.albedo_color = Color(1, 0.9, 0.8, 0.0)
	root.set_meta("overlay", overlay)
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).material_overlay = overlay
	return root


static func mesh_aabb(n: Node, xf: Transform3D) -> AABB:
	var t := xf * (n as Node3D).transform if n is Node3D else xf
	var box := AABB()
	var has := false
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		box = t * (n as MeshInstance3D).mesh.get_aabb()
		has = true
	for c in n.get_children():
		var cb := mesh_aabb(c, t)
		if cb.size != Vector3.ZERO:
			box = cb if not has else box.merge(cb)
			has = true
	return box


# ------------------------------------------------------------------------------

static func _add(root: Node3D, parent: Node3D, mesh: Mesh, mat: Material, pos := Vector3.ZERO, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	if mat is ShaderMaterial and not root.get_meta("holo").has(mat):
		root.get_meta("holo").append(mat)
	return mi


static func _pivot(root: Node3D, parent: Node3D, spin: Vector3, pos := Vector3.ZERO) -> Node3D:
	var p := Node3D.new()
	p.position = pos
	p.set_meta("spin", spin)
	parent.add_child(p)
	root.get_meta("anim").append(p)
	return p


static func _sphere(r: float, seg: int = 24, rings: int = 12) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = seg
	s.rings = rings
	return s


static func _torus(r: float, thick: float) -> TorusMesh:
	var t := TorusMesh.new()
	t.inner_radius = r - thick
	t.outer_radius = r
	t.rings = 48
	t.ring_segments = 8
	return t


static func _cone(top: float, bottom: float, h: float, seg: int) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = h
	c.radial_segments = seg
	c.rings = 1
	return c


static func _box(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b


static func _build_bit(root: Node3D, col: Color) -> void:
	# A glowing data core inside a three-axis gyroscope
	_add(root, root, _sphere(0.26), glow_mat(col.lightened(0.4), 4.0))
	var holo := holo_mat(col, 3.5)
	var spins := [Vector3(2.4, 0, 0), Vector3(0, 1.8, 0), Vector3(0, 0, 3.0)]
	for i in 3:
		var p := _pivot(root, root, spins[i])
		_add(root, p, _torus(0.55 - i * 0.07, 0.04), holo, Vector3.ZERO, Vector3(PI / 2 * i, 0, PI / 4 * i))


static func _build_arpa(root: Node3D, col: Color) -> void:
	# The mentor AI: a faceted core with an orbiting ring of nodes
	_add(root, root, _sphere(0.18), glow_mat(Color.WHITE, 5.0))
	var shell := _pivot(root, root, Vector3(0, 0.6, 0))
	_add(root, shell, _sphere(0.5, 6, 3), holo_mat(col, 2.5))
	var orbit := _pivot(root, root, Vector3(0, -1.2, 0))
	var node_mat := glow_mat(col, 3.0)
	for i in 6:
		var a := TAU * i / 6.0
		_add(root, orbit, _box(Vector3.ONE * 0.1), node_mat, Vector3(cos(a), 0, sin(a)) * 0.9)
	_add(root, orbit, _torus(0.92, 0.01), node_mat)


static func _build_golem(root: Node3D, col: Color) -> void:
	# Bottleneck = an hourglass: wide on both ends, choked to a single point in the middle
	var body := _pivot(root, root, Vector3(0, 0.35, 0))
	var holo := holo_mat(col)
	_add(root, body, _cone(2.4, 0.18, 2.8, 6), holo, Vector3(0, 1.45, 0))
	_add(root, body, _cone(0.18, 2.4, 2.8, 6), holo, Vector3(0, -1.45, 0))
	_add(root, body, _torus(0.45, 0.08), glow_mat(col, 5.0))
	var orbit := _pivot(root, root, Vector3(0, -0.8, 0))
	for i in 8:
		var a := TAU * i / 8.0
		_add(root, orbit, _box(Vector3(0.5, 0.5, 0.5)), holo, Vector3(cos(a) * 3.4, sin(a * 2.0) * 0.6, sin(a) * 3.4), Vector3(a, a, 0))


static func _build_wraith(root: Node3D, col: Color) -> void:
	# A hooded resolver with a ring of DNS nodes that whisper the wrong address
	var holo := holo_mat(col)
	var body := _pivot(root, root, Vector3(0, 0.25, 0))
	_add(root, body, _cone(0.35, 2.0, 4.4, 6), holo, Vector3(0, -0.6, 0))
	_add(root, body, _sphere(0.75, 8, 4), holo, Vector3(0, 2.0, 0))
	_add(root, body, _box(Vector3(0.9, 0.12, 0.2)), glow_mat(col, 6.0), Vector3(0, 2.05, 0.62))
	_add(root, root, _torus(1.1, 0.05), glow_mat(col, 3.0), Vector3(0, 3.1, 0), Vector3(0.3, 0, 0))
	var orbit := _pivot(root, root, Vector3(0, 0.9, 0), Vector3(0, 0.6, 0))
	for i in 7:
		var a := TAU * i / 7.0
		_add(root, orbit, _sphere(0.22, 8, 4), holo, Vector3(cos(a) * 3.0, 0, sin(a) * 3.0))


static func _build_dragon(root: Node3D, col: Color) -> void:
	# A serpent of stacked packets, writhing like a congested queue
	var holo := holo_mat(col)
	var core := glow_mat(col, 4.0)
	var n := 11
	for i in n:
		var seg := Node3D.new()
		seg.position = Vector3((i - n / 2.0) * 0.95, 0, -absf(i - n / 2.0) * 0.25)
		seg.set_meta("wave", i * 0.55)
		root.add_child(seg)
		root.get_meta("anim").append(seg)
		var s := maxf(1.3 - i * 0.09, 0.35)
		_add(root, seg, _box(Vector3(0.8, 0.8, 0.8) * s), holo, Vector3.ZERO, Vector3(0, 0, PI / 4))
		_add(root, seg, _box(Vector3(0.9, 0.08, 0.08) * s), core)
	# Head = first (largest) segment
	var head := root.get_child(0) as Node3D
	_add(root, head, _cone(0.0, 0.9, 1.6, 3), holo, Vector3(0, 0.9, 0.3), Vector3(-0.5, 0, 0))
	_add(root, head, _sphere(0.14, 8, 4), glow_mat(Color.WHITE, 6.0), Vector3(0.3, 0.35, 0.55))
	_add(root, head, _sphere(0.14, 8, 4), glow_mat(Color.WHITE, 6.0), Vector3(-0.3, 0.35, 0.55))


static func _build_overlord(root: Node3D, col: Color) -> void:
	# The Overlord: a faceted sphere with an eye, wrapped in three counter-rotating protocol rings
	var holo := holo_mat(col)
	var body := _pivot(root, root, Vector3(0, 0.2, 0))
	_add(root, body, _sphere(2.2, 8, 5), holo)
	_add(root, root, _sphere(0.55), glow_mat(Color("#ffe5e5"), 6.0), Vector3(0, 0, 2.0))
	_add(root, root, _torus(0.95, 0.12), glow_mat(col, 5.0), Vector3(0, 0, 1.95), Vector3(PI / 2, 0, 0))
	for i in 3:
		var p := _pivot(root, root, Vector3(0.3 * (i + 1), -0.5 * (i + 1), 0.2))
		_add(root, p, _torus(3.0 + i * 0.5, 0.05), glow_mat(col, 2.5), Vector3.ZERO, Vector3(i * 0.9, 0, i * 0.5))

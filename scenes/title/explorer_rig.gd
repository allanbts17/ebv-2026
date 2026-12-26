class_name ExplorerRig
extends Control
## Rig 2D real en Godot (`Skeleton2D` + `Bone2D` + `Polygon2D` + `AnimationPlayer`) sobre un único
## cuerpo maestro y un parche diminuto de parpadeo anclado directamente al hueso `Head`.
## Permite respiración, inclinación expresiva de cabeza y gestos coordinados (sombrero o lupa)
## a 60 FPS con consistencia 100% exacta y pies completamente bloqueados al suelo.

enum RigKind { BOY, GIRL }

const GRID_COLS := 16
const GRID_ROWS := 32
const EXPRESSION_SHEET_FRAMES := 8
const MOUTH_SHEET_FRAMES := 9
const BLINK_MID_FRAME := 0
const BLINK_CLOSED_FRAME := 1
const BLINK_INTERVAL_BOY := 3.4
const BLINK_INTERVAL_GIRL := 3.9

## Mapa de nombre de expresión -> frame en `ojos_expresiones.svg` (-1 = ojos de `base_texture`).
const EXPRESSION_FRAMES: Dictionary = {
	&"default": -1,
	&"alegre": 2,
	&"asombro": 3,
	&"carino": 4,
	&"celebrando": 5,
	&"risa": 6,
	&"curiosidad": 7,
	&"cansancio": 7,
}

## Boca en reposo por expresión (-1 = boca de `base_texture`, 0..8 = frame en `bocas.svg`).
const RESTING_MOUTH_FRAMES: Dictionary = {
	&"default": 0,
	&"alegre": 0,
	&"asombro": 4,
	&"carino": 0,
	&"celebrando": 3,
	&"risa": 3,
	&"curiosidad": 8,
	&"cansancio": 8,
}

@export var rig_kind: RigKind = RigKind.BOY
@export var base_texture: Texture2D
@export var blink_sheet: Texture2D
## Rectángulo (en píxeles de `base_texture`) donde se coloca el parche 3×1 de parpadeo.
@export var blink_patch_rect: Rect2 = Rect2(114.0, 106.0, 110.0, 56.0)
## Hoja horizontal 8×1 de ojos/cejas vectoriales (parpadeo + expresiones) anclada a `Head`.
@export var expression_sheet: Texture2D
@export var expression_patch_rect: Rect2 = Rect2(114.0, 94.0, 108.0, 68.0)
## Hoja horizontal 7×1 de bocas vectoriales (lipsync + reposo) anclada a `Head`.
@export var mouth_sheet: Texture2D
@export var mouth_patch_rect: Rect2 = Rect2(142.0, 166.0, 68.0, 34.0)
@export var phase_offset: float = 0.0
@export var speed_scale: float = 1.0
@export var playing: bool = true

var _rig_root: Node2D
var _mesh: Polygon2D
var _skeleton: Skeleton2D
var _anim_player: AnimationPlayer
var _blink_sprite: Sprite2D
var _expression_sprite: Sprite2D
var _mouth_sprite: Sprite2D
var _lens_glint: Polygon2D
var _bones: Dictionary = {}
var _tex_size: Vector2 = Vector2(356.0, 720.0)
var _current_blink_frame: int = 0
var _preview_blink_locked: bool = false
var _expression: StringName = &"default"
var _mouth_override_frame: int = -1
var _modular_blink_elapsed: float = 0.0
var _modular_blink_phase: int = 0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if base_texture == null:
		return
	_tex_size = base_texture.get_size()
	_build_rig()
	resized.connect(_layout_rig)
	_layout_rig()
	if playing:
		_anim_player.play(&"idle")
		if phase_offset > 0.0:
			_anim_player.advance(phase_offset)
	set_process(expression_sheet != null and playing)
	_apply_expression_visuals()
	_apply_mouth_visuals()


func _process(delta: float) -> void:
	if _expression_sprite == null or _preview_blink_locked:
		return
	if _expression == &"celebrando" or _expression == &"risa":
		_modular_blink_elapsed = 0.0
		if _modular_blink_phase != 0:
			_modular_blink_phase = 0
			_apply_expression_visuals()
		return
	var interval := BLINK_INTERVAL_BOY if rig_kind == RigKind.BOY else BLINK_INTERVAL_GIRL
	_modular_blink_elapsed = fmod(_modular_blink_elapsed + delta, interval)
	var blink_start := interval - 0.22
	var phase := 0
	if _modular_blink_elapsed >= blink_start:
		var t := _modular_blink_elapsed - blink_start
		if t < 0.06:
			phase = 1
		elif t < 0.16:
			phase = 2
		else:
			phase = 1
	if phase != _modular_blink_phase:
		_modular_blink_phase = phase
		_apply_expression_visuals()


func _layout_rig() -> void:
	if _rig_root == null or _tex_size.x <= 0.0 or _tex_size.y <= 0.0:
		return
	_rig_root.scale = size / _tex_size


func _build_rig() -> void:
	_rig_root = Node2D.new()
	_rig_root.name = "RigRoot"
	add_child(_rig_root)

	_mesh = Polygon2D.new()
	_mesh.name = "Mesh"
	_mesh.texture = base_texture
	_mesh.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_rig_root.add_child(_mesh)

	_skeleton = Skeleton2D.new()
	_skeleton.name = "Skeleton"
	_rig_root.add_child(_skeleton)

	_build_bones()
	_build_mesh_and_weights()
	_build_blink_overlay()
	_build_face_overlays()
	if rig_kind == RigKind.GIRL:
		_build_lens_glint()
	_build_animation()


func _add_bone(parent: Node, bone_name: String, global_pos: Vector2, parent_global_pos: Vector2, length: float) -> Bone2D:
	var bone := Bone2D.new()
	bone.name = bone_name
	bone.position = global_pos - parent_global_pos
	bone.set_autocalculate_length_and_angle(false)
	bone.set_length(length)
	bone.set_bone_angle(0.0)
	parent.add_child(bone)
	bone.rest = bone.transform
	_bones[bone_name] = bone
	return bone


func _build_bones() -> void:
	if rig_kind == RigKind.BOY:
		var root := _add_bone(_skeleton, "Root", Vector2(178, 706), Vector2.ZERO, 40.0)
		var hip := _add_bone(root, "Hip", Vector2(178, 425), Vector2(178, 706), 40.0)
		var chest := _add_bone(hip, "Chest", Vector2(178, 300), Vector2(178, 425), 40.0)
		_add_bone(chest, "LeftArm", Vector2(286, 330), Vector2(178, 300), 32.0)
		_add_bone(chest, "Head", Vector2(178, 200), Vector2(178, 300), 48.0)
		_add_bone(chest, "HatHand", Vector2(74, 155), Vector2(178, 300), 32.0)
	else:
		var root := _add_bone(_skeleton, "Root", Vector2(158, 706), Vector2.ZERO, 40.0)
		var hip := _add_bone(root, "Hip", Vector2(158, 410), Vector2(158, 706), 40.0)
		var chest := _add_bone(hip, "Chest", Vector2(158, 285), Vector2(158, 410), 40.0)
		var head := _add_bone(chest, "Head", Vector2(158, 175), Vector2(158, 285), 48.0)
		_add_bone(head, "HairBack", Vector2(100, 215), Vector2(158, 175), 32.0)
		_add_bone(chest, "Magnifier", Vector2(222, 248), Vector2(158, 285), 36.0)


func _build_mesh_and_weights() -> void:
	var verts := PackedVector2Array()
	var uvs := PackedVector2Array()
	var polys: Array[PackedInt32Array] = []
	var stride := GRID_COLS + 1

	for r in range(GRID_ROWS + 1):
		var vy := (float(r) / float(GRID_ROWS)) * _tex_size.y
		for c in range(GRID_COLS + 1):
			var vx := (float(c) / float(GRID_COLS)) * _tex_size.x
			var pt := Vector2(vx, vy)
			verts.append(pt)
			uvs.append(pt)

	for r in range(GRID_ROWS):
		for c in range(GRID_COLS):
			var tl := r * stride + c
			var tr := tl + 1
			var bl := tl + stride
			var br := bl + 1
			polys.append(PackedInt32Array([tl, tr, br]))
			polys.append(PackedInt32Array([tl, br, bl]))

	_mesh.polygon = verts
	_mesh.uv = uvs
	_mesh.polygons = polys
	_mesh.skeleton = NodePath("../Skeleton")
	_mesh.clear_bones()

	var bone_names: Array[String]
	var bone_paths: Dictionary
	if rig_kind == RigKind.BOY:
		bone_names = ["Root", "Hip", "Chest", "LeftArm", "Head", "HatHand"]
		bone_paths = {
			"Root": NodePath("Root"),
			"Hip": NodePath("Root/Hip"),
			"Chest": NodePath("Root/Hip/Chest"),
			"LeftArm": NodePath("Root/Hip/Chest/LeftArm"),
			"Head": NodePath("Root/Hip/Chest/Head"),
			"HatHand": NodePath("Root/Hip/Chest/HatHand"),
		}
	else:
		bone_names = ["Root", "Hip", "Chest", "Head", "HairBack", "Magnifier"]
		bone_paths = {
			"Root": NodePath("Root"),
			"Hip": NodePath("Root/Hip"),
			"Chest": NodePath("Root/Hip/Chest"),
			"Head": NodePath("Root/Hip/Chest/Head"),
			"HairBack": NodePath("Root/Hip/Chest/Head/HairBack"),
			"Magnifier": NodePath("Root/Hip/Chest/Magnifier"),
		}

	var weights_by_bone := {}
	for bname in bone_names:
		var arr := PackedFloat32Array()
		arr.resize(verts.size())
		weights_by_bone[bname] = arr

	for i in verts.size():
		var w := _compute_weights(verts[i])
		var total := 0.0
		for bname in bone_names:
			total += float(w.get(bname, 0.0))
		if total <= 0.0001:
			w = { "Root": 1.0 }
			total = 1.0
		for bname in bone_names:
			var arr: PackedFloat32Array = weights_by_bone[bname]
			arr[i] = float(w.get(bname, 0.0)) / total

	for bname in bone_names:
		_mesh.add_bone(bone_paths[bname], weights_by_bone[bname])


func _compute_weights(p: Vector2) -> Dictionary:
	if rig_kind == RigKind.BOY:
		# Pies y tobillos 100% bloqueados al suelo.
		if p.y >= 610.0:
			return { "Root": 1.0 }
		# Piernas: transición suave Root -> Hip.
		if p.y >= 425.0:
			var t := _smoothstep(610.0, 425.0, p.y)
			return { "Root": 1.0 - t, "Hip": t }
		# Mano y antebrazo en el borde del sombrero (suave para no rasgar).
		if p.x < 105.0 and p.y < 235.0:
			var hand_w := _smoothstep(105.0, 68.0, p.x) * _smoothstep(235.0, 175.0, p.y)
			var head_w := (1.0 - hand_w) * _smoothstep(255.0, 200.0, p.y)
			var chest_w := maxf(0.0, 1.0 - hand_w - head_w)
			return { "HatHand": hand_w, "Head": head_w, "Chest": chest_w }
		# Rostro y copa del sombrero: peso 1.0 a Head para que BlinkOverlay quede clavado 1:1.
		if p.y <= 200.0:
			return { "Head": 1.0 }
		# Cuello / hombros: transición Head -> Chest.
		if p.y <= 255.0:
			var th := _smoothstep(255.0, 200.0, p.y)
			return { "Head": th, "Chest": 1.0 - th }
		# Brazo izquierdo en la cintura.
		if p.x > 250.0 and p.y >= 260.0 and p.y <= 410.0:
			var arm_w := _smoothstep(250.0, 290.0, p.x) * _smoothstep(260.0, 295.0, p.y) * _smoothstep(410.0, 365.0, p.y)
			return { "LeftArm": arm_w, "Chest": 1.0 - arm_w }
		# Cintura -> pecho.
		var tc := _smoothstep(425.0, 315.0, p.y)
		return { "Hip": 1.0 - tc, "Chest": tc }
	else:
		# Botas y calcetines 100% bloqueados al suelo.
		if p.y >= 610.0:
			return { "Root": 1.0 }
		# Piernas: transición suave Root -> Hip.
		if p.y >= 410.0:
			var t := _smoothstep(610.0, 410.0, p.y)
			return { "Root": 1.0 - t, "Hip": t }
		# Lupa (lado derecho superior): movimiento de inspección suave sin rasgar manga ni cabello.
		if p.x >= 202.0 and p.y >= 135.0 and p.y <= 278.0:
			var mag_w := _smoothstep(202.0, 224.0, p.x) * _smoothstep(135.0, 165.0, p.y) * _smoothstep(278.0, 248.0, p.y)
			var rest_head := (1.0 - mag_w) * _smoothstep(225.0, 175.0, p.y)
			var rest_chest := maxf(0.0, 1.0 - mag_w - rest_head)
			return { "Magnifier": mag_w, "Head": rest_head, "Chest": rest_chest }
		# Rostro completo: peso 1.0 a Head para fijar BlinkOverlay 1:1 sin desfase.
		if p.y <= 170.0:
			return { "Head": 1.0 }
		# Cabello inferior trasero (lado izquierdo detrás del hombro).
		if p.x < 126.0 and p.y <= 275.0:
			var hair_w := _smoothstep(126.0, 96.0, p.x) * _smoothstep(170.0, 195.0, p.y) * _smoothstep(275.0, 235.0, p.y)
			var hw := (1.0 - hair_w) * _smoothstep(225.0, 170.0, p.y)
			var cw := maxf(0.0, 1.0 - hair_w - hw)
			return { "HairBack": hair_w, "Head": hw, "Chest": cw }
		# Cuello / hombros: transición Head -> Chest.
		if p.y <= 225.0:
			var th := _smoothstep(225.0, 170.0, p.y)
			return { "Head": th, "Chest": 1.0 - th }
		# Cintura -> pecho.
		var tc := _smoothstep(410.0, 300.0, p.y)
		return { "Hip": 1.0 - tc, "Chest": tc }


func _build_blink_overlay() -> void:
	# Los retratos adaptados pueden omitir el parche hasta que se alinee con el arte.
	if blink_sheet == null:
		return
	var head_bone := _bones["Head"] as Bone2D
	_blink_sprite = Sprite2D.new()
	_blink_sprite.name = "BlinkOverlay"
	_blink_sprite.texture = blink_sheet
	_blink_sprite.hframes = 3
	_blink_sprite.vframes = 1
	_blink_sprite.frame = 0
	_blink_sprite.visible = false
	_blink_sprite.centered = true
	var head_rest_global := Vector2(178, 200) if rig_kind == RigKind.BOY else Vector2(158, 175)
	_blink_sprite.position = blink_patch_rect.get_center() - head_rest_global
	head_bone.add_child(_blink_sprite)


func _build_face_overlays() -> void:
	var head_bone := _bones["Head"] as Bone2D
	var head_rest_global := Vector2(178, 200) if rig_kind == RigKind.BOY else Vector2(158, 175)
	if expression_sheet != null:
		_expression_sprite = Sprite2D.new()
		_expression_sprite.name = "ExpressionOverlay"
		_expression_sprite.texture = expression_sheet
		_expression_sprite.hframes = EXPRESSION_SHEET_FRAMES
		_expression_sprite.vframes = 1
		_expression_sprite.frame = 0
		_expression_sprite.visible = false
		_expression_sprite.centered = true
		_expression_sprite.position = expression_patch_rect.get_center() - head_rest_global
		var tex_frame_size := Vector2(
				expression_sheet.get_size().x / float(EXPRESSION_SHEET_FRAMES),
				expression_sheet.get_size().y)
		if tex_frame_size.x > 0.0 and tex_frame_size.y > 0.0:
			_expression_sprite.scale = expression_patch_rect.size / tex_frame_size
		head_bone.add_child(_expression_sprite)
	if mouth_sheet != null:
		_mouth_sprite = Sprite2D.new()
		_mouth_sprite.name = "MouthOverlay"
		_mouth_sprite.texture = mouth_sheet
		_mouth_sprite.hframes = MOUTH_SHEET_FRAMES
		_mouth_sprite.vframes = 1
		_mouth_sprite.frame = 0
		_mouth_sprite.visible = false
		_mouth_sprite.centered = true
		_mouth_sprite.position = mouth_patch_rect.get_center() - head_rest_global
		var mouth_frame_size := Vector2(
				mouth_sheet.get_size().x / float(MOUTH_SHEET_FRAMES),
				mouth_sheet.get_size().y)
		if mouth_frame_size.x > 0.0 and mouth_frame_size.y > 0.0:
			_mouth_sprite.scale = mouth_patch_rect.size / mouth_frame_size
		head_bone.add_child(_mouth_sprite)


func _build_lens_glint() -> void:
	var mag_bone := _bones["Magnifier"] as Bone2D
	_lens_glint = Polygon2D.new()
	_lens_glint.name = "LensGlint"
	# Franja suave diagonal dentro del cristal de la lupa, relativa al hueso Magnifier (222, 248).
	_lens_glint.position = Vector2(262 - 222, 202 - 248)
	_lens_glint.color = Color(1.0, 0.99, 0.92, 0.0)
	_lens_glint.polygon = PackedVector2Array([
		Vector2(-10, -24), Vector2(0, -24), Vector2(-18, 24), Vector2(-28, 24)
	])
	mag_bone.add_child(_lens_glint)


func _build_animation() -> void:
	_anim_player = AnimationPlayer.new()
	_anim_player.name = "RigAnimator"
	_anim_player.speed_scale = speed_scale
	_rig_root.add_child(_anim_player)

	var anim := Animation.new()
	anim.length = 3.4 if rig_kind == RigKind.BOY else 3.9
	anim.loop_mode = Animation.LOOP_LINEAR

	if rig_kind == RigKind.BOY:
		# Respiración suave del pecho (relativa a rest = (0, -125)).
		_add_vec_track(anim, "Skeleton/Root/Hip/Chest:position", [
			[0.0, Vector2(0, -125)],
			[1.7, Vector2(0, -129.5)],
			[3.4, Vector2(0, -125)],
		])
		_add_vec_track(anim, "Skeleton/Root/Hip/Chest:scale", [
			[0.0, Vector2(1.0, 1.0)],
			[1.7, Vector2(1.012, 1.008)],
			[3.4, Vector2(1.0, 1.0)],
		])
		# Cadera: micro-vaivén de peso (relativa a rest = (0, -281)).
		_add_vec_track(anim, "Skeleton/Root/Hip:position", [
			[0.0, Vector2(0, -281)],
			[1.7, Vector2(1.6, -281.8)],
			[3.4, Vector2(0, -281)],
		])
		# Cabeza: saludo amigable / inclinación coordinada.
		_add_float_track(anim, "Skeleton/Root/Hip/Chest/Head:rotation", [
			[0.0, 0.0],
			[0.9, -0.022],
			[2.5, 0.020],
			[3.4, 0.0],
		])
		# Mano en el borde del sombrero: leve gesto coordinado sin deformar el ala.
		_add_float_track(anim, "Skeleton/Root/Hip/Chest/HatHand:rotation", [
			[0.0, 0.0],
			[1.2, -0.032],
			[2.4, 0.014],
			[3.4, 0.0],
		])
		_add_float_track(anim, "Skeleton/Root/Hip/Chest/LeftArm:rotation", [
			[0.0, 0.0],
			[1.7, 0.022],
			[3.4, 0.0],
		])
		if _blink_sprite != null:
			_add_blink_track(anim, "Skeleton/Root/Hip/Chest/Head/BlinkOverlay", 2.75)
	else:
		# Respiración suave del pecho (relativa a rest = (0, -125)).
		_add_vec_track(anim, "Skeleton/Root/Hip/Chest:position", [
			[0.0, Vector2(0, -125)],
			[1.95, Vector2(0, -129.0)],
			[3.9, Vector2(0, -125)],
		])
		_add_vec_track(anim, "Skeleton/Root/Hip/Chest:scale", [
			[0.0, Vector2(1.0, 1.0)],
			[1.95, Vector2(1.011, 1.007)],
			[3.9, Vector2(1.0, 1.0)],
		])
		# Cadera: micro-vaivén de peso (relativa a rest = (0, -296)).
		_add_vec_track(anim, "Skeleton/Root/Hip:position", [
			[0.0, Vector2(0, -296)],
			[1.95, Vector2(-1.6, -296.8)],
			[3.9, Vector2(0, -296)],
		])
		# Cabeza curiosa: ligera inclinación.
		_add_float_track(anim, "Skeleton/Root/Hip/Chest/Head:rotation", [
			[0.0, 0.0],
			[1.1, 0.026],
			[2.8, -0.018],
			[3.9, 0.0],
		])
		# Cabello inferior trasero: balanceo secundario con retardo.
		_add_float_track(anim, "Skeleton/Root/Hip/Chest/Head/HairBack:rotation", [
			[0.0, 0.0],
			[1.4, -0.030],
			[3.1, 0.022],
			[3.9, 0.0],
		])
		# Lupa: gesto expresivo suave inspeccionando al frente.
		_add_float_track(anim, "Skeleton/Root/Hip/Chest/Magnifier:rotation", [
			[0.0, 0.0],
			[1.2, 0.055],
			[2.6, -0.035],
			[3.9, 0.0],
		])
		# Brillo periódico en el cristal de la lupa.
		_add_color_track(anim, "Skeleton/Root/Hip/Chest/Magnifier/LensGlint:color", [
			[0.0, Color(1.0, 0.99, 0.92, 0.0)],
			[1.0, Color(1.0, 0.99, 0.92, 0.0)],
			[1.35, Color(1.0, 0.99, 0.92, 0.36)],
			[1.75, Color(1.0, 0.99, 0.92, 0.0)],
			[3.9, Color(1.0, 0.99, 0.92, 0.0)],
		])
		if _blink_sprite != null:
			_add_blink_track(anim, "Skeleton/Root/Hip/Chest/Head/BlinkOverlay", 3.10)

	var lib := AnimationLibrary.new()
	lib.add_animation(&"idle", anim)
	_anim_player.add_animation_library(&"", lib)


func _add_vec_track(anim: Animation, path: String, keys: Array) -> void:
	var track := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(track, NodePath(path))
	anim.track_set_interpolation_type(track, Animation.INTERPOLATION_CUBIC)
	for pair in keys:
		anim.track_insert_key(track, float(pair[0]), pair[1])


func _add_float_track(anim: Animation, path: String, keys: Array) -> void:
	var track := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(track, NodePath(path))
	anim.track_set_interpolation_type(track, Animation.INTERPOLATION_CUBIC)
	for pair in keys:
		anim.track_insert_key(track, float(pair[0]), float(pair[1]))


func _add_color_track(anim: Animation, path: String, keys: Array) -> void:
	var track := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(track, NodePath(path))
	anim.track_set_interpolation_type(track, Animation.INTERPOLATION_LINEAR)
	for pair in keys:
		anim.track_insert_key(track, float(pair[0]), pair[1])


func _add_blink_track(anim: Animation, overlay_path: String, blink_start: float) -> void:
	# Tracks de valor discretos: funcionan tanto en reproducción normal como al hacer `seek()` o `advance()`.
	var vis_track := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(vis_track, NodePath(overlay_path + ":visible"))
	anim.value_track_set_update_mode(vis_track, Animation.UPDATE_DISCRETE)
	anim.track_insert_key(vis_track, 0.0, false)
	anim.track_insert_key(vis_track, blink_start, true)
	anim.track_insert_key(vis_track, blink_start + 0.22, false)

	var frame_track := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(frame_track, NodePath(overlay_path + ":frame"))
	anim.value_track_set_update_mode(frame_track, Animation.UPDATE_DISCRETE)
	anim.track_insert_key(frame_track, 0.0, 0)
	anim.track_insert_key(frame_track, blink_start, 0)
	anim.track_insert_key(frame_track, blink_start + 0.06, 1)
	anim.track_insert_key(frame_track, blink_start + 0.16, 2)
	anim.track_insert_key(frame_track, blink_start + 0.22, 0)


func set_blink_for_preview(frame: int) -> void:
	_preview_blink_locked = true
	_current_blink_frame = clampi(frame, 0, 3)
	if _expression_sprite != null:
		_modular_blink_phase = mini(_current_blink_frame, 2)
		_apply_expression_visuals()
		return
	if _blink_sprite == null:
		return
	if _current_blink_frame == 0:
		_blink_sprite.visible = false
	else:
		_blink_sprite.visible = true
		_blink_sprite.frame = _current_blink_frame - 1


func clear_blink_preview() -> void:
	_preview_blink_locked = false


func set_expression(expression: StringName) -> void:
	_expression = expression if EXPRESSION_FRAMES.has(expression) else &"default"
	_modular_blink_phase = 0
	if _anim_player != null:
		match _expression:
			&"cansancio":
				_anim_player.speed_scale = speed_scale * 0.72
			&"celebrando", &"risa":
				_anim_player.speed_scale = speed_scale * 1.18
			_:
				_anim_player.speed_scale = speed_scale
	_apply_expression_visuals()
	_apply_mouth_visuals()


func get_expression() -> StringName:
	return _expression


## Frame de boca para lipsync (`0..8`), o `-1` para volver a la boca en reposo de la expresión.
func set_mouth_frame(frame: int) -> void:
	var clamped := -1 if frame < 0 else clampi(frame, 0, MOUTH_SHEET_FRAMES - 1)
	if clamped == _mouth_override_frame:
		return
	_mouth_override_frame = clamped
	_apply_mouth_visuals()


func get_mouth_frame() -> int:
	if _mouth_sprite == null or not _mouth_sprite.visible:
		return -1
	return _mouth_sprite.frame


func has_modular_face() -> bool:
	return _expression_sprite != null or _mouth_sprite != null


func _apply_expression_visuals() -> void:
	if _expression_sprite == null:
		return
	if _modular_blink_phase == 1:
		_expression_sprite.visible = true
		_expression_sprite.frame = BLINK_MID_FRAME
		return
	if _modular_blink_phase == 2:
		_expression_sprite.visible = true
		_expression_sprite.frame = BLINK_CLOSED_FRAME
		return
	var frame: int = int(EXPRESSION_FRAMES.get(_expression, -1))
	if frame < 0:
		_expression_sprite.visible = false
	else:
		_expression_sprite.visible = true
		_expression_sprite.frame = frame


func _apply_mouth_visuals() -> void:
	if _mouth_sprite == null:
		return
	var target_frame := _mouth_override_frame
	if target_frame < 0:
		target_frame = int(RESTING_MOUTH_FRAMES.get(_expression, -1))
	if target_frame < 0:
		_mouth_sprite.visible = false
	else:
		_mouth_sprite.visible = true
		_mouth_sprite.frame = target_frame


func advance(delta: float) -> void:
	if _anim_player != null:
		_anim_player.advance(delta)
	if _expression_sprite != null:
		_process(delta)


func get_skeleton() -> Skeleton2D:
	return _skeleton


func get_animation_player() -> AnimationPlayer:
	return _anim_player


func get_bone_count() -> int:
	return _bones.size()


func get_bone(bone_name: String) -> Bone2D:
	return _bones.get(bone_name) as Bone2D


func get_current_blink_frame() -> int:
	if _expression_sprite != null:
		return _modular_blink_phase
	if _blink_sprite == null or not _blink_sprite.visible:
		return 0
	return _blink_sprite.frame + 1


func is_animating() -> bool:
	return _anim_player != null and _anim_player.is_playing() and _skeleton != null and _bones.size() >= 6


static func _smoothstep(edge0: float, edge1: float, x: float) -> float:
	if is_equal_approx(edge0, edge1):
		return 0.0
	var t := clampf((x - edge0) / (edge1 - edge0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

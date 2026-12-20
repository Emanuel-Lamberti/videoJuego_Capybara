extends RefCounted
## Compositor de sprites rígidos. La raíz está en el suelo y el arte mira a la derecha.

enum Motion { IDLE, RUN, JUMP, LAND, HIT, FALL }

const LAND_TIME := 0.18
const HIT_TIME := 0.52
const COATS := ["f3ae80", "907058", "edddc2", "655b59", "cf8c80", "a0b4c4", "ac97bd"]
const EYES := ["17100f", "557466", "567da0"]
const HATS := ["544b3d", "dab473", "76a3be"]
const SHOE_STYLES := [
	[&"", &""],
	[&"black_loafer_front", &"black_loafer_rear"],
	[&"brown_loafer_front", &"brown_loafer_rear"],
	[&"white_sneaker_front", &"white_sneaker_rear"],
	[&"black_sneaker_front", &"black_sneaker_rear"],
]
const SHADED_ACCESSORY := Color(0.82, 0.82, 0.82)
const ROOT := Vector2(79, 116)
const HEAD := Vector2(70, 51)
const REAR := Vector2(28, 83)
const FRONT := Vector2(80, 87)
const TAIL := Vector2(17, 60)
const AIR_TUCK := Vector4(-0.08, -0.08, -0.07, -0.11)
const FEET_FORWARD := Vector4(0.18, -0.32, 0.25, -0.42)
const HAIR_STYLES := [&"hair", &"fringe", &"ponytail", &"spikes", &"long_hair"]
const HAT_STYLES := [
	&"classic_fedora", &"classic_hat", &"classic_cap",
	&"tango_hat", &"beret", &"cap", &"flower_hat", &"hood",
]
const HEADWEAR_RECT := Rect2(0, -20, 160, 140)
const FLOWER_PIN := Vector2(67, 31)
const PONYTAIL_PIN := Vector2(68, 23)
const SHIRT_STYLES := [
	{"far_sleeve": &"legacy_sleeve", "collar": &"legacy_collar", "color": Color("#393835"), "trim": Color("#5a5751"), "tint": Color("#393835")},
	{"far_sleeve": &"legacy_sleeve", "collar": &"legacy_collar", "color": Color("#fff2cb"), "trim": Color("#e0d1aa"), "tint": Color("#fff2cb")},
	{"far_sleeve": &"legacy_sleeve", "collar": &"legacy_collar", "color": Color("#91bfd1"), "trim": Color("#b1d8e4"), "tint": Color("#91bfd1")},
	{"far_sleeve": &"tee_sleeve", "collar": &"tee_collar", "color": Color("#318c84"), "trim": Color("#286e67")},
	{"far_sleeve": &"", "collar": &"tank_collar", "color": Color("#808554"), "trim": Color("#a5a976")},
	{"far_sleeve": &"jersey_sleeve", "collar": &"jersey_collar", "color": Color("#fff8e8"), "trim": Color("#fff8e8"), "stripes": true},
	{"far_sleeve": &"tunic_sleeve", "collar": &"tunic_collar", "color": Color("#943848"), "trim": Color("#f4dbb7"), "draped": true},
]
const BOW_STYLES := [&"bow_blue", &"bow_pink", &"bow_gold"]
const GLOVE_STYLES := [&"cloth_glove", &"leather_glove"]
const TEXTURES := {
	&"legacy_sleeve": preload("res://player/pieces/wardrobe/legacy_sleeve.svg"),
	&"legacy_collar": preload("res://player/pieces/wardrobe/legacy_collar.svg"),
	&"tee_sleeve": preload("res://player/pieces/wardrobe/tee_sleeve.svg"),
	&"tee_collar": preload("res://player/pieces/wardrobe/tee_collar.svg"),
	&"tank_collar": preload("res://player/pieces/wardrobe/tank_collar.svg"),
	&"jersey_sleeve": preload("res://player/pieces/wardrobe/jersey_sleeve.svg"),
	&"jersey_collar": preload("res://player/pieces/wardrobe/jersey_collar.svg"),
	&"tunic_sleeve": preload("res://player/pieces/wardrobe/tunic_sleeve.svg"),
	&"tunic_collar": preload("res://player/pieces/wardrobe/tunic_collar.svg"),
	&"fringe": preload("res://player/pieces/wardrobe/fringe.svg"),
	&"ponytail": preload("res://player/pieces/wardrobe/ponytail.svg"),
	&"ponytail_tie": preload("res://player/pieces/wardrobe/ponytail_tie.svg"),
	&"spikes": preload("res://player/pieces/wardrobe/spikes.svg"),
	&"long_hair": preload("res://player/pieces/wardrobe/long_hair.svg"),
	&"bow_blue": preload("res://player/pieces/wardrobe/bow_blue.svg"),
	&"bow_pink": preload("res://player/pieces/wardrobe/bow_pink.svg"),
	&"bow_gold": preload("res://player/pieces/wardrobe/bow_gold.svg"),
	&"tango_hat": preload("res://player/pieces/wardrobe/tango_hat.svg"),
	&"tango_brim": preload("res://player/pieces/wardrobe/tango_brim.svg"),
	&"beret": preload("res://player/pieces/wardrobe/beret.svg"),
	&"cap": preload("res://player/pieces/wardrobe/cap.svg"),
	&"flower_hat": preload("res://player/pieces/wardrobe/flower_hat.svg"),
	&"flower_charm": preload("res://player/pieces/wardrobe/flower_charm.svg"),
	&"classic_fedora": preload("res://player/pieces/wardrobe/classic_fedora.svg"),
	&"classic_hat": preload("res://player/pieces/wardrobe/classic_hat.svg"),
	&"classic_cap": preload("res://player/pieces/wardrobe/classic_cap.svg"),
	&"hat_ear": preload("res://player/pieces/wardrobe/hat_ear.svg"),
	&"cloth_glove": preload("res://player/pieces/wardrobe/cloth_glove.svg"),
	&"leather_glove": preload("res://player/pieces/wardrobe/leather_glove.svg"),
	&"hood": preload("res://player/pieces/wardrobe/hood.svg"),
	&"torso": preload("res://player/pieces/torso.svg"),
	&"tail": preload("res://player/pieces/tail.svg"),
	&"head": preload("res://player/pieces/head.svg"),
	&"rear": preload("res://player/pieces/rear.svg"),
	&"front": preload("res://player/pieces/front.svg"),
	&"happy": preload("res://player/pieces/happy.svg"),
	&"glint": preload("res://player/pieces/glint.svg"),
	&"eye": preload("res://player/pieces/eye.svg"),
	&"blink": preload("res://player/pieces/blink.svg"),
	&"smile": preload("res://player/pieces/smile.svg"),
	&"gasp": preload("res://player/pieces/gasp.svg"),
	&"hair": preload("res://player/pieces/hair.svg"),
	&"detail": preload("res://player/pieces/detail.svg"),
	&"black_loafer_front": preload("res://player/pieces/wardrobe/black_loafer_front.svg"),
	&"black_loafer_rear": preload("res://player/pieces/wardrobe/black_loafer_rear.svg"),
	&"brown_loafer_front": preload("res://player/pieces/wardrobe/brown_loafer_front.svg"),
	&"brown_loafer_rear": preload("res://player/pieces/wardrobe/brown_loafer_rear.svg"),
	&"white_sneaker_front": preload("res://player/pieces/wardrobe/white_sneaker_front.svg"),
	&"white_sneaker_rear": preload("res://player/pieces/wardrobe/white_sneaker_rear.svg"),
	&"black_sneaker_front": preload("res://player/pieces/wardrobe/black_sneaker_front.svg"),
	&"black_sneaker_rear": preload("res://player/pieces/wardrobe/black_sneaker_rear.svg"),
}

func render(canvas: CanvasItem, feet: Vector2, size: float, outfit: Dictionary,
		motion: Motion, time: float, rise: float = 0.0, gait_time: float = 0.0) -> void:
	var coat := Color(COATS[int(outfit.get("coat", 0)) % COATS.size()])
	var shoes: Array = SHOE_STYLES[int(outfit.get("shoes", 0))]
	var shirt := int(outfit.get("shirt", 0))
	var skirt := int(outfit.get("bottom", 0)) > 0
	var shirt_style: Dictionary = SHIRT_STYLES[shirt - 1] if shirt > 0 else {}
	var far_sleeve: StringName = shirt_style.get("far_sleeve", &"")
	var fabric_tint: Color = shirt_style.get("tint", Color.WHITE)
	var gloves := int(outfit.get("gloves", 0))
	# Los guantes reemplazan el calzado de ambas patas delanteras.
	var front_accessory: StringName = GLOVE_STYLES[gloves - 1] if gloves > 0 else shoes[0]
	var rear_accessory: StringName = shoes[1]
	var limbs := Vector4.ZERO # Trasera lejana, delantera lejana, trasera cercana, delantera cercana.
	var head := 0.0
	var pitch := 0.0
	var offset := Vector2.ZERO
	var stretch := Vector2.ONE
	var stride := (gait_time if motion == Motion.LAND else time) * TAU * 3.0
	var gait := Vector4(sin(stride + PI), sin(stride + 0.72), sin(stride), sin(stride + PI + 0.72)) * 0.30
	var bob := -absf(sin(stride)) * 3.5
	var nod := sin(stride * 2.0 - 0.4) * 0.048
	match motion:
		Motion.IDLE:
			head = sin(time * 3.0) * 0.025
		Motion.RUN:
			limbs = gait
			offset.y = bob
			head = nod
		Motion.JUMP:
			var push := clampf(-rise / 835.0, 0.0, 1.0)
			limbs = AIR_TUCK.lerp(Vector4(0.22, 0.38, 0.42, 0.53), push)
			pitch = -0.19 * push
			head = pitch * 0.32
		Motion.FALL:
			var reach := smoothstep(0.0, 400.0, rise)
			limbs = AIR_TUCK.lerp(FEET_FORWARD, reach)
			pitch = 0.075 * reach
			head = 0.055 * reach
			stretch = Vector2(1.0 - reach * 0.025, 1.0 + reach * 0.045)
		Motion.LAND:
			var recovery := clampf(time / LAND_TIME, 0.0, 1.0)
			var squash := 1.0 - recovery
			stretch = Vector2(1.0 + squash * 0.12, 1.0 - squash * 0.16)
			limbs = FEET_FORWARD.lerp(gait, recovery)
			pitch = 0.075 * squash
			offset.y = bob * recovery
			head = lerpf(squash * 0.11, nod, recovery)
		Motion.HIT:
			var progress := clampf(time / HIT_TIME, 0.0, 1.0)
			var arc := sin(progress * PI)
			offset.y = -arc * 44.0
			pitch = -arc * 0.36
			head = -0.15 * arc
			limbs = Vector4(0.40, -0.48, 0.60, -0.64) * arc

	var root := Transform2D(pitch, stretch * size, 0.0, feet + offset * size)
	var trunk := root.translated_local(-ROOT)
	var neck := trunk.translated_local(HEAD).rotated_local(head).translated_local(-HEAD)
	_piece(canvas, &"tail", trunk.translated_local(TAIL).rotated_local(-head * 2.0).translated_local(-TAIL), coat)
	var back_leg := _joint_transform(trunk, REAR, Vector2.ZERO, limbs.z)
	var front_leg := _joint_transform(trunk, FRONT, Vector2.ZERO, limbs.w)
	var far_front := _joint_transform(trunk, FRONT, Vector2(19, -4), limbs.y)
	var dark_coat := coat.darkened(0.25)
	_leg(canvas, _joint_transform(trunk, REAR, Vector2(20, -4), limbs.x), &"rear", dark_coat, rear_accessory, SHADED_ACCESSORY)
	_leg(canvas, far_front, &"front", dark_coat, front_accessory, SHADED_ACCESSORY)
	if far_sleeve != &"":
		_piece(canvas, far_sleeve, far_front, fabric_tint.darkened(0.19))

	_piece(canvas, &"torso", trunk, coat)
	if int(outfit.get("detail", 0)) > 0:
		_piece(canvas, &"detail", trunk)
	_leg(canvas, back_leg, &"rear", coat, rear_accessory)
	if skirt:
		_draw_skirt(canvas, trunk, limbs.z, limbs.x)
	_leg(canvas, front_leg, &"front", coat, front_accessory)
	if shirt > 0:
		_draw_shirt(canvas, trunk, trunk.affine_inverse() * front_leg, shirt_style, limbs.z)
		_piece(canvas, shirt_style.collar, neck, fabric_tint)
	_draw_head(canvas, neck, outfit, coat, motion == Motion.HIT, head, limbs)

func render_portrait(canvas: CanvasItem, center: Vector2, diameter: float, outfit: Dictionary) -> void:
	var wide_hair := int(outfit.get("hair", 0)) in [3, 5]
	var focus := Vector2(96, 36) if wide_hair else Vector2(105, 34)
	var zoom := diameter / (172.0 if wide_hair else 145.0)
	var neck := Transform2D(0.0, Vector2.ONE * zoom, 0.0, center - focus * zoom)
	var coat := Color(COATS[int(outfit.get("coat", 0))])
	_draw_head(canvas, neck, outfit, coat, false, 0.0, Vector4.ZERO)

func _draw_head(canvas: CanvasItem, neck: Transform2D, outfit: Dictionary, coat: Color,
		shocked: bool, head: float, limbs: Vector4) -> void:
	var hat := int(outfit.get("hat", 0))
	var hat_style: StringName = HAT_STYLES[hat - 1] if hat > 0 else &""
	var hair := int(outfit.get("hair", 0))
	var hair_style: StringName = HAIR_STYLES[hair - 1] if hair > 0 and hat_style != &"hood" else &""
	var bow := int(outfit.get("bow", 0))
	var face := int(outfit.get("face", 0))
	var eye := Color(EYES[int(outfit.get("eyes", 0)) % EYES.size()])
	if hair_style == &"ponytail":
		var swing := (limbs.y - limbs.w) * 0.24 - head * 1.6
		_piece(canvas, &"ponytail", _joint_transform(neck, PONYTAIL_PIN, Vector2.ZERO, swing))
		_piece(canvas, &"ponytail_tie", neck)
	_piece(canvas, &"head", neck, coat)
	_piece(canvas, &"blink" if shocked or face == 2 else &"eye", neck, Color.WHITE if shocked or face == 2 else eye)
	if not shocked and face != 2:
		_piece(canvas, &"glint", neck)
	var mouth := &"smile"
	if shocked:
		mouth = &"gasp"
	elif face == 1:
		mouth = &"happy"
	_piece(canvas, mouth, neck)
	if hair_style != &"" and hair_style != &"ponytail":
		_piece(canvas, hair_style, neck, coat if hair_style == &"hair" else Color.WHITE)
		if hat_style == &"" and hair_style != &"hair":
			_piece(canvas, &"hat_ear", neck, coat)
	var bow_offset := Vector2.ZERO
	if hat_style != &"":
		var tint := Color(HATS[hat - 1]) if hat <= HATS.size() else Color.WHITE
		_piece(canvas, hat_style, neck, tint, HEADWEAR_RECT)
		# La oreja cercana atraviesa el calce. El ala del tango pasa por delante.
		_piece(canvas, &"hat_ear", neck, coat)
		if hat_style == &"tango_hat":
			_piece(canvas, &"tango_brim", neck, Color.WHITE, HEADWEAR_RECT)
		elif hat_style == &"flower_hat":
			var swing := (limbs.w - limbs.y) * 0.36 - head * 2.0
			var charm := _joint_transform(neck, FLOWER_PIN, Vector2.ZERO, swing)
			_piece(canvas, &"flower_charm", charm, Color.WHITE, HEADWEAR_RECT)
		bow_offset = Vector2(-8, 23) if hat_style == &"hood" else Vector2(23, -2)
	if bow > 0:
		_piece(canvas, BOW_STYLES[bow - 1], neck.translated_local(bow_offset))
	if canvas != null:
		canvas.draw_set_transform(Vector2.ZERO)

func render_option(canvas: CanvasItem, center: Vector2, size: Vector2, field: String, option: int) -> void:
	var focus := Vector2(80, 61)
	var frame := Vector2(154, 116)
	match field:
		"hat", "bow":
			focus = Vector2(105, 25) if field == "hat" else Vector2(81, 18)
			frame = Vector2(105, 97) if field == "hat" else Vector2(46, 32)
		"shirt":
			focus = Vector2(69, 70)
			frame = Vector2(116, 88)
		"bottom":
			focus = Vector2(38, 69)
			frame = Vector2(76, 85)
		"shoes", "gloves":
			focus = Vector2(82, 109)
			frame = Vector2(40, 24)
	var zoom := minf(size.x / frame.x, size.y / frame.y)
	var transform := Transform2D(0.0, Vector2.ONE * zoom, 0.0, center - focus * zoom)
	match field:
		"shirt":
			var shirt: Dictionary = SHIRT_STYLES[option - 1]
			_draw_shirt(canvas, transform, Transform2D.IDENTITY, shirt, 0.0)
		"bottom":
			_draw_skirt(canvas, transform, 0.0, 0.0)
		"shoes":
			_piece(canvas, SHOE_STYLES[option][0], transform)
		"gloves":
			_piece(canvas, GLOVE_STYLES[option - 1], transform)
		"bow":
			_piece(canvas, BOW_STYLES[option - 1], transform)
		"hat":
			var style: StringName = HAT_STYLES[option - 1]
			var tint := Color(HATS[option - 1]) if option <= HATS.size() else Color.WHITE
			_piece(canvas, style, transform, tint, HEADWEAR_RECT)
			if style == &"tango_hat":
				_piece(canvas, &"tango_brim", transform, Color.WHITE, HEADWEAR_RECT)
			elif style == &"flower_hat":
				_piece(canvas, &"flower_charm", transform, Color.WHITE, HEADWEAR_RECT)
		_:
			render(canvas, transform * ROOT, zoom, {field: option}, Motion.IDLE, 0.0)
	canvas.draw_set_transform(Vector2.ZERO)

func _draw_shirt(canvas: CanvasItem, trunk: Transform2D, leg: Transform2D,
		style: Dictionary, rear_angle: float) -> void:
	var ink := Color("#241714")
	canvas.draw_set_transform_matrix(trunk)
	if style.far_sleeve == &"":
		_draw_tank(canvas, leg, style.color, style.trim, ink)
		return

	# La silueta incluye torso y manga cercana. El puño se ancla a la pata.
	var draped: bool = style.get("draped", false)
	var back := Vector2(34, 36) if draped else Vector2(39, 35)
	var cuff_left := leg * Vector2(68, 101)
	var cuff_right := leg * Vector2(93, 100)
	var hem := Vector2(17 + rear_angle * 9.0, 95 - absf(rear_angle) * 5.0) if draped else Vector2(30, 99)
	var fabric := PackedVector2Array([back])
	_append_curve(fabric, Vector2(49, 32), Vector2(66, 30), Vector2(76, 35))
	_append_curve(fabric, Vector2(97, 38), Vector2(114, 50), Vector2(120, 75))
	_append_curve(fabric, Vector2(119, 87), cuff_right + Vector2(7, -5), cuff_right)
	_append_curve(fabric, leg * Vector2(85, 97), leg * Vector2(75, 98), cuff_left)
	var lower_edge := PackedVector2Array([cuff_left])
	if draped:
		var middle_hem := Vector2(43, 107) + (hem - Vector2(17, 95)) * 0.45
		_append_curve(lower_edge, Vector2(57, 110), Vector2(48, 110), middle_hem)
		_append_curve(lower_edge, middle_hem + Vector2(-8, -5), hem + Vector2(8, 8), hem)
	else:
		_append_curve(lower_edge, Vector2(58, 104), Vector2(42, 105), hem)
	fabric.append_array(lower_edge.slice(1))
	_append_curve(fabric, Vector2(21, 85), Vector2(22, 52), back)

	canvas.draw_colored_polygon(fabric, style.color)
	if style.get("stripes", false):
		_draw_jersey_stripes(canvas, fabric, (leg * Vector2(80, 99)).x - 80.0)
	if draped:
		var braid := PackedVector2Array()
		for point in lower_edge:
			braid.append(point + Vector2(1.4, -2.8))
		canvas.draw_polyline(braid, style.trim, 2.3, true)
		var fold := PackedVector2Array([Vector2(54, 35)])
		_append_curve(fold, Vector2(45, 56), hem + Vector2(33, -8), hem + Vector2(34, 8))
		canvas.draw_polyline(fold, style.color.darkened(0.22), 1.5, true)
		fold = PackedVector2Array([Vector2(46, 37)])
		_append_curve(fold, Vector2(34, 51), hem + Vector2(16, -22), hem + Vector2(13, 4))
		canvas.draw_polyline(fold, style.color.darkened(0.18), 1.3, true)

	var wrist := PackedVector2Array([cuff_left])
	_append_curve(wrist, leg * Vector2(75, 98), leg * Vector2(85, 97), cuff_right)
	var cuff := wrist.duplicate()
	var cuff_depth := leg.basis_xform(Vector2(0, -3.5))
	for index in range(wrist.size() - 1, -1, -1):
		cuff.append(wrist[index] + cuff_depth)
	canvas.draw_colored_polygon(cuff, style.trim)
	cuff.reverse()
	cuff.resize(wrist.size())
	canvas.draw_polyline(cuff, ink, 0.9, true)
	canvas.draw_polyline(fabric, ink, 1.85, true)

	var seam := PackedVector2Array([leg * Vector2(72, 77)])
	_append_curve(seam, leg * Vector2(68, 83), leg * Vector2(67, 91), cuff_left + cuff_depth)
	canvas.draw_polyline(seam, ink, 1.25, true)

func _draw_skirt(canvas: CanvasItem, trunk: Transform2D, near_angle: float, far_angle: float) -> void:
	var waist := Vector2(54, 32)
	var swing := near_angle * 9.0 + far_angle * 4.0
	var flare := Vector2(swing, -absf(near_angle) * 5.0)
	var rear_hem := Vector2(9, 86) + flare
	var middle_hem := Vector2(30, 100) + flare * 0.7
	var front_hem := Vector2(58, 105) + flare * 0.3
	var fabric := PackedVector2Array([waist])
	_append_curve(fabric, Vector2(31, 33), Vector2(23, 46), Vector2(18, 60))
	_append_curve(fabric, Vector2(15, 71), rear_hem + Vector2(-3, -5), rear_hem)
	_append_curve(fabric, rear_hem + Vector2(1, 5), middle_hem + Vector2(-8, 0), middle_hem)
	_append_curve(fabric, middle_hem + Vector2(7, 5), front_hem + Vector2(-7, 2), front_hem)
	_append_curve(fabric, front_hem + Vector2(4, 1), front_hem + Vector2(8, 0), front_hem + Vector2(11, -1))
	_append_curve(fabric, Vector2(58, 82) + flare * 0.22, Vector2(49, 51), waist)

	var ink := Color("#241714")
	canvas.draw_set_transform_matrix(trunk)
	canvas.draw_colored_polygon(fabric, Color("#c8a9d6"))
	var fold := PackedVector2Array([Vector2(46, 39)])
	_append_curve(fold, Vector2(34, 49), rear_hem + Vector2(18, -18), rear_hem + Vector2(8, 7))
	canvas.draw_polyline(fold, Color("#9a78ac"), 1.4, true)
	fold = PackedVector2Array([Vector2(50, 47)])
	_append_curve(fold, Vector2(44, 59), middle_hem + Vector2(12, -21), middle_hem)
	canvas.draw_polyline(fold, Color("#9a78ac"), 1.4, true)

	var waistband := PackedVector2Array([waist])
	_append_curve(waistband, Vector2(49, 51), Vector2(58, 82) + flare * 0.22, front_hem + Vector2(11, -1))
	_append_curve(waistband, front_hem + Vector2(7, 0), front_hem + Vector2(4, 0), front_hem + Vector2(2, 0))
	_append_curve(waistband, Vector2(49, 85) + flare * 0.2, Vector2(43, 48), waist + Vector2(-7, 1))
	canvas.draw_colored_polygon(waistband, Color("#dfc5e9"))
	canvas.draw_polyline(fabric, ink, 1.85, true)

func _draw_tank(canvas: CanvasItem, leg: Transform2D, color: Color, trim: Color, ink: Color) -> void:
	var back := Vector2(39, 35)
	var fabric := PackedVector2Array([back])
	_append_curve(fabric, Vector2(49, 32), Vector2(65, 30), Vector2(74, 35))
	_append_curve(fabric, Vector2(97, 43), Vector2(113, 55), Vector2(116, 73))
	var opening := PackedVector2Array([leg * Vector2(91, 88)])
	_append_curve(opening, leg * Vector2(85, 80), leg * Vector2(72, 83), leg * Vector2(67, 93))
	_append_curve(fabric, Vector2(114, 82), leg * Vector2(100, 91), opening[0])
	fabric.append_array(opening.slice(1))
	_append_curve(fabric, Vector2(58, 102), Vector2(43, 104), Vector2(30, 99))
	_append_curve(fabric, Vector2(21, 85), Vector2(22, 52), back)
	canvas.draw_colored_polygon(fabric, color)
	for index in opening.size():
		opening[index].y -= 1.7
	canvas.draw_polyline(opening, trim, 2.4, true)
	canvas.draw_polyline(fabric, ink, 1.85, true)

func _draw_jersey_stripes(canvas: CanvasItem, fabric: PackedVector2Array, bend: float) -> void:
	# Se recortan las rayas contra una sola silueta, incluido el hombro.
	for stripe in 4:
		var x := 33.0 + stripe * 23.0
		var shift := bend * float(stripe) / 3.0
		var band := PackedVector2Array([
			Vector2(x + 12, 27), Vector2(x + 24, 27),
			Vector2(x + 15 + shift * 0.45, 68), Vector2(x + 13 + shift, 116),
			Vector2(x + shift, 116), Vector2(x + 2 + shift * 0.45, 68),
		])
		for panel in Geometry2D.intersect_polygons(fabric, band):
			canvas.draw_colored_polygon(panel, Color("#78bee4"))

func _append_curve(points: PackedVector2Array, control_a: Vector2, control_b: Vector2, end: Vector2) -> void:
	var start := points[-1]
	for step in range(1, 7):
		points.append(start.bezier_interpolate(control_a, control_b, end, step / 6.0))

func _joint_transform(trunk: Transform2D, joint: Vector2, shift: Vector2, angle: float) -> Transform2D:
	return trunk.translated_local(joint + shift).rotated_local(angle).translated_local(-joint)

func _leg(canvas: CanvasItem, limb: Transform2D, slot: StringName, coat: Color,
		accessory: StringName, accessory_tint: Color = Color.WHITE) -> void:
	_piece(canvas, slot, limb, coat)
	if accessory != &"":
		_piece(canvas, accessory, limb, accessory_tint)

func _piece(canvas: CanvasItem, slot: StringName, transform: Transform2D,
		tint: Color = Color.WHITE, bounds: Rect2 = Rect2(0, 0, 160, 120)) -> void:
	canvas.draw_set_transform_matrix(transform)
	canvas.draw_texture_rect(TEXTURES[slot], bounds, false, tint)


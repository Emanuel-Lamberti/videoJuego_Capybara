extends RefCounted
## Compositor de sprites rígidos. La raíz está en el suelo y el arte mira a la derecha.

enum Motion { IDLE, RUN, JUMP, LAND, HIT, FALL }

const LAND_TIME := 0.18
const HIT_TIME := 0.52
const COATS := ["f3ae80", "907058", "edddc2", "655b59", "cf8c80", "a0b4c4", "ac97bd"]
const EYES := ["17100f", "557466", "567da0"]
const CLOTHES := ["393835", "fff2cb", "91bfd1"]
const HATS := ["544b3d", "dab473", "76a3be"]
const SHOES := ["383431", "995d40", "fff2cb", "647481"]
const ROOT := Vector2(79, 116)
const HEAD := Vector2(70, 51)
const REAR := Vector2(28, 83)
const FRONT := Vector2(80, 87)
const TAIL := Vector2(17, 60)
const AIR_TUCK := Vector4(-0.08, -0.08, -0.07, -0.11)
const FEET_FORWARD := Vector4(0.18, -0.32, 0.25, -0.42)
const HAIR_STYLES := [&"hair", &"fringe", &"ponytail", &"spikes", &"long_hair"]
const HAT_STYLES := [&"tango_hat", &"beret", &"cap", &"flower_hat", &"hood"]
const SHIRT_STYLES := [
	[&"shirt", &"legacy_sleeve", &"legacy_collar"],
	[&"shirt", &"legacy_sleeve", &"legacy_collar"],
	[&"shirt", &"legacy_sleeve", &"legacy_collar"],
	[&"tee", &"tee_sleeve", &"tee_collar"],
	[&"tank", &"", &"tank_collar"],
	[&"jersey", &"jersey_sleeve", &"jersey_collar"],
	[&"tunic", &"tunic_sleeve", &"tunic_collar"],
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
	&"spikes": preload("res://player/pieces/wardrobe/spikes.svg"),
	&"long_hair": preload("res://player/pieces/wardrobe/long_hair.svg"),
	&"bow_blue": preload("res://player/pieces/wardrobe/bow_blue.svg"),
	&"bow_pink": preload("res://player/pieces/wardrobe/bow_pink.svg"),
	&"bow_gold": preload("res://player/pieces/wardrobe/bow_gold.svg"),
	&"tango_hat": preload("res://player/pieces/wardrobe/tango_hat.svg"),
	&"beret": preload("res://player/pieces/wardrobe/beret.svg"),
	&"cap": preload("res://player/pieces/wardrobe/cap.svg"),
	&"flower_hat": preload("res://player/pieces/wardrobe/flower_hat.svg"),
	&"tee": preload("res://player/pieces/wardrobe/tee.svg"),
	&"tank": preload("res://player/pieces/wardrobe/tank.svg"),
	&"jersey": preload("res://player/pieces/wardrobe/jersey.svg"),
	&"cloth_glove": preload("res://player/pieces/wardrobe/cloth_glove.svg"),
	&"leather_glove": preload("res://player/pieces/wardrobe/leather_glove.svg"),
	&"hood": preload("res://player/pieces/wardrobe/hood.svg"),
	&"skirt": preload("res://player/pieces/wardrobe/skirt.svg"),
	&"tunic": preload("res://player/pieces/wardrobe/tunic.svg"),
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
	&"shirt": preload("res://player/pieces/shirt.svg"),
	&"hat": preload("res://player/pieces/hat.svg"),
	&"shoe_rear": preload("res://player/pieces/shoe_rear.svg"),
	&"shoe_front": preload("res://player/pieces/shoe_front.svg"),
}

func render(canvas: CanvasItem, feet: Vector2, size: float, outfit: Dictionary,
		motion: Motion, time: float, rise: float = 0.0, gait_time: float = 0.0) -> void:
	var coat := Color(COATS[int(outfit.get("coat", 0)) % COATS.size()])
	var shoes := int(outfit.get("shoes", 0))
	var shirt := int(outfit.get("shirt", 0))
	var skirt := int(outfit.get("bottom", 0)) > 0
	var shirt_style: Array = SHIRT_STYLES[shirt - 1] if shirt > 0 else []
	var sleeve: StringName = shirt_style[1] if shirt > 0 else &""
	var fabric := Color(CLOTHES[shirt - 1]) if shirt > 0 and shirt <= CLOTHES.size() else Color.WHITE
	var hat := int(outfit.get("hat", 0))
	var hair := int(outfit.get("hair", 0))
	var bow := int(outfit.get("bow", 0))
	var gloves := int(outfit.get("gloves", 0))
	var face := int(outfit.get("face", 0))
	var eye := Color(EYES[int(outfit.get("eyes", 0)) % EYES.size()])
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
	_leg(canvas, _joint_transform(trunk, REAR, Vector2(20, -4), limbs.x), true, dark_coat, shoes)
	_leg(canvas, far_front, false, dark_coat, shoes, gloves, true)
	if sleeve != &"":
		_piece(canvas, sleeve, far_front, fabric.darkened(0.19))

	_piece(canvas, &"torso", trunk, coat)
	if int(outfit.get("detail", 0)) > 0:
		_piece(canvas, &"detail", trunk)
	_leg(canvas, back_leg, true, coat, shoes)
	if skirt:
		var skirt_swing := (limbs.x + limbs.z * 2.0) * 0.24
		_piece(canvas, &"skirt", _joint_transform(trunk, Vector2(34, 71), Vector2.ZERO, skirt_swing))
	if sleeve == &"":
		_leg(canvas, front_leg, false, coat, shoes, gloves)
	if shirt > 0:
		_piece(canvas, shirt_style[0], trunk, fabric)
	if sleeve != &"":
		_leg(canvas, front_leg, false, coat, shoes, gloves)
		# La manga cubre la parte alta de la pata y gira con ella.
		_piece(canvas, sleeve, front_leg, fabric)
	if shirt > 0:
		_piece(canvas, shirt_style[2], neck, fabric)
	_piece(canvas, &"head", neck, coat)
	var shocked := motion == Motion.HIT
	_piece(canvas, &"blink" if shocked or face == 2 else &"eye", neck, Color.WHITE if shocked or face == 2 else eye)
	if not shocked and face != 2:
		_piece(canvas, &"glint", neck)
	var mouth := &"smile"
	if shocked:
		mouth = &"gasp"
	elif face == 1:
		mouth = &"happy"
	_piece(canvas, mouth, neck)
	if hair > 0:
		_piece(canvas, HAIR_STYLES[hair - 1], neck, coat if hair == 1 else Color.WHITE)
	if hat > HATS.size():
		_piece(canvas, HAT_STYLES[hat - HATS.size() - 1], neck)
	elif hat > 0:
		_piece(canvas, &"hat", neck, Color(HATS[hat - 1]))
	if bow > 0:
		_piece(canvas, BOW_STYLES[bow - 1], neck)
	if canvas != null:
		canvas.draw_set_transform(Vector2.ZERO)

func _joint_transform(trunk: Transform2D, joint: Vector2, shift: Vector2, angle: float) -> Transform2D:
	return trunk.translated_local(joint + shift).rotated_local(angle).translated_local(-joint)

func _leg(canvas: CanvasItem, limb: Transform2D, rear: bool, coat: Color,
		shoes: int, gloves: int = 0, far_leg: bool = false) -> void:
	_piece(canvas, &"rear" if rear else &"front", limb, coat)
	if gloves > 0:
		_piece(canvas, GLOVE_STYLES[gloves - 1], limb, Color(0.78, 0.78, 0.78) if far_leg else Color.WHITE)
	elif shoes > 0:
		_piece(canvas, &"shoe_rear" if rear else &"shoe_front", limb, Color(SHOES[(shoes - 1) % SHOES.size()]))

func _piece(canvas: CanvasItem, slot: StringName, transform: Transform2D, tint: Color = Color.WHITE) -> void:
	canvas.draw_set_transform_matrix(transform)
	canvas.draw_texture_rect(TEXTURES[slot], Rect2(0, 0, 160, 120), false, tint)


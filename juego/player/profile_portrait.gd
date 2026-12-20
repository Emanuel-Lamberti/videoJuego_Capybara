extends Control

const Rig := preload("res://player/capybara_rig.gd")
const HEAD_FIELDS := ["coat", "eyes", "hair", "face", "hat", "bow"]
const BACKGROUNDS := {
	"Verde oliva": Color("#586346"),
	"Celeste": Color("#83b9d6"),
	"Bordó": Color("#782f39"),
	"Crema": Color("#f1ddb4"),
	"Lavanda": Color("#ad99cc"),
	"Terracota": Color("#d18466"),
	"Azul noche": Color("#31475f"),
}
const FRAME_COLORS := {
	"Dorado": Color("#e9ad50"),
	"Crema": Color("#f6e4c4"),
	"Verde": Color("#83a16e"),
	"Celeste": Color("#85c6e7"),
	"Bordó": Color("#9d4853"),
	"Negro": Color("#24211e"),
}
const FRAME_STYLES := ["Liso", "Doble", "Punteado", "Sin marco"]

var appearance: Dictionary = {}
var rig := Rig.new()

static func choices(wardrobe: Dictionary) -> Dictionary:
	var fields := {}
	for key in HEAD_FIELDS:
		fields[key] = wardrobe[key]
	fields["background"] = ["Fondo"] + BACKGROUNDS.keys()
	fields["frame_color"] = ["Color del marco"] + FRAME_COLORS.keys()
	fields["frame_style"] = ["Estilo del marco"] + FRAME_STYLES
	return fields

static func restore(saved: Variant, wardrobe: Dictionary) -> Dictionary:
	var fields := choices(wardrobe)
	var valid := {}
	for key in fields:
		var value: Variant = saved.get(key, 0) if saved is Dictionary else 0
		var is_number := value is int or value is float
		valid[key] = int(clampf(float(value), 0, fields[key].size() - 2)) if is_number and is_finite(float(value)) else 0
	return valid

func _draw() -> void:
	var diameter := minf(size.x, size.y)
	var center := size * 0.5
	var radius := diameter * 0.5 - 1.0
	var border := maxf(1.0, diameter * 0.032)
	var background: Color = BACKGROUNDS.values()[int(appearance.get("background", 0))]
	var ring: Color = FRAME_COLORS.values()[int(appearance.get("frame_color", 0))]
	draw_circle(center, radius, background, true, -1.0, true)
	rig.render_portrait(self, center, diameter - 2.0 * border, appearance)
	match int(appearance.get("frame_style", 0)):
		0:
			draw_arc(center, radius - border * 0.5, 0, TAU, 80, ring, border, true)
		1:
			draw_arc(center, radius - border * 0.42, 0, TAU, 80, ring, border * 0.7, true)
			draw_arc(center, radius - border * 1.55, 0, TAU, 80, ring, border * 0.4, true)
		2:
			for index in 28:
				draw_arc(center, radius - border * 0.55, index * TAU / 28.0,
					(index + 0.52) * TAU / 28.0, 4, ring, border, true)

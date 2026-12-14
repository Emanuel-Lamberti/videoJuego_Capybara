extends SceneTree
## Ejecutar desde la raíz del proyecto con --headless --script res://player/export_sprites.gd.

const Rig = preload("res://player/capybara_rig.gd")
const CELL := Vector2i(224, 190)
const FEET := Vector2(114, 171)

class SpriteSheet extends Rig:
	var svg := ""
	var source: Dictionary = {}
	var hex := RegEx.create_from_string("#[0-9a-fA-F]{6}")

	func _piece(_canvas: CanvasItem, slot: StringName, transform: Transform2D, tint: Color = Color.WHITE) -> void:
		if not source.has(slot):
			var file := FileAccess.get_file_as_string("res://player/pieces/%s.svg" % slot).strip_edges()
			source[slot] = file.substr(file.find(">") + 1).trim_suffix("</svg>")
		var fragment: String = source[slot]
		var recolored := ""
		var cursor := 0
		for match_color in hex.search_all(fragment):
			recolored += fragment.substr(cursor, match_color.get_start() - cursor)
			recolored += "#" + (Color(match_color.get_string()) * tint).to_html(false)
			cursor = match_color.get_end()
		recolored += fragment.substr(cursor)
		svg += '<g transform="matrix(%f %f %f %f %f %f)">%s</g>' % [
			transform.x.x, transform.x.y, transform.y.x, transform.y.y,
			transform.origin.x, transform.origin.y, recolored]

func _initialize() -> void:
	var target := ProjectSettings.globalize_path("res://player/sprites")
	var result := DirAccess.make_dir_recursive_absolute(target)
	if result != OK:
		push_error("No se pudo crear %s" % target)
		quit(1)
		return
	var motions := {
		"carrera": [Rig.Motion.RUN, 8, 1.0 / 3.0],
		"salto": [Rig.Motion.JUMP, 6, 0.52],
		"descenso": [Rig.Motion.FALL, 6, 0.57],
		"aterrizaje": [Rig.Motion.LAND, 4, Rig.LAND_TIME],
		"golpe": [Rig.Motion.HIT, 8, Rig.HIT_TIME],
	}
	var rig := SpriteSheet.new()
	for name in motions:
		var motion: Rig.Motion = motions[name][0]
		var count: int = motions[name][1]
		var duration: float = motions[name][2]
		rig.svg = '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d">' % [CELL.x * count, CELL.y]
		for frame in count:
			var progress := float(frame) / float(count if motion == Rig.Motion.RUN else count - 1)
			var feet := FEET + Vector2(frame * CELL.x, 0)
			var vertical := 0.0
			if motion == Rig.Motion.JUMP:
				vertical = lerpf(-835.0, 0.0, progress)
			elif motion == Rig.Motion.FALL:
				vertical = lerpf(0.0, 580.0, progress)
			if motion == Rig.Motion.HIT:
				feet.x -= minf(progress * 2.0, 1.0) * 14.0
			rig.render(null, feet, 1.0, {}, motion, progress * duration, vertical, progress * duration)
		rig.svg += "</svg>"
		var image := Image.new()
		if image.load_svg_from_string(rig.svg) != OK or image.save_png(target.path_join(name + ".png")) != OK:
			push_error("No se pudo exportar %s" % name)
			quit(1)
			return
	quit()

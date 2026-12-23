extends RefCounted
## Fotogramas de marcha que deforman los sprites regionales sin cambiar su silueta base.

const Fauna := preload("res://obstacles/regional_fauna.gd")
const GRID := Vector2i(16, 12)
const FRAME_COUNT := 8
const OUTLINE_COLOR := Color(0.99, 0.93, 0.77, 0.9)
const OUTLINE_OFFSETS := [Vector2(-1.35, 0), Vector2(1.35, 0), Vector2(0, -1.35), Vector2(0, 1.35)]

enum Gait { QUADRUPED, BIPED, CRAWL, GLIDE }

var frames: Dictionary = {}
var silhouettes: Dictionary[Texture2D, ImageTexture] = {}

func silhouette(texture: Texture2D) -> ImageTexture:
	if not silhouettes.has(texture):
		var image := texture.get_image()
		image.convert(Image.FORMAT_LA8)
		var pixels := image.get_data()
		for index in range(0, pixels.size(), 2):
			pixels[index] = 255
		var mask := Image.create_from_data(image.get_width(), image.get_height(), false, Image.FORMAT_LA8, pixels)
		silhouettes[texture] = ImageTexture.create_from_image(mask)
	return silhouettes[texture]

func render_condor(canvas: CanvasItem, bounds: Rect2, flight_time: float) -> void:
	var frame := Fauna.condor_frame(flight_time)
	var mask := silhouette(Fauna.CONDOR_SPRITE)
	for offset in OUTLINE_OFFSETS:
		canvas.draw_texture_rect_region(mask, Rect2(bounds.position + offset, bounds.size), frame, OUTLINE_COLOR)
	canvas.draw_texture_rect_region(Fauna.CONDOR_SPRITE, bounds, frame)

func render(canvas: CanvasItem, animal: Dictionary, feet: Vector2) -> void:
	var species: StringName = animal.animal
	var texture: Texture2D = Fauna.SPECIES[species][0]
	var gait := Gait.QUADRUPED
	if species in Fauna.BIPED:
		gait = Gait.BIPED
	elif species in Fauna.CRAWL:
		gait = Gait.CRAWL
	elif species in Fauna.GLIDE:
		gait = Gait.GLIDE
	if not frames.has(gait):
		var poses: Array[ArrayMesh] = []
		for index in FRAME_COUNT:
			poses.append(make_pose(gait, TAU * index / FRAME_COUNT))
		frames[gait] = poses

	var scale := Vector2(float(animal.width), float(animal.height))
	var frame := floori(float(animal.get("gait", 0.0)) * FRAME_COUNT) % FRAME_COUNT
	var tilt := 0.0
	if Fauna.is_winding_up(animal):
		scale *= Vector2(1.06, 0.79)
		frame = 0
	var leap := Fauna.leap_progress(animal)
	if leap >= 0.0:
		scale *= Vector2(1.05, 0.94)
		tilt = 0.26 * cos(leap * PI)
		frame = mini(6, 2 + floori(leap * 5.0))
	if species != &"yacare":
		scale.x *= -1.0
	var pose := Transform2D(tilt, scale, 0.0, feet - Vector2(0, Fauna.animal_lift(animal)))
	var mesh: ArrayMesh = frames[gait][frame]
	var mask := silhouette(texture)
	for offset in OUTLINE_OFFSETS:
		canvas.draw_mesh(mesh, mask, pose.translated(offset), OUTLINE_COLOR)
	canvas.draw_mesh(mesh, texture, pose)

func make_pose(gait: Gait, phase: float) -> ArrayMesh:
	var vertices := PackedVector2Array()
	var uv := PackedVector2Array()
	var indices := PackedInt32Array()
	for y in GRID.y + 1:
		for x in GRID.x + 1:
			var point := Vector2(float(x) / GRID.x, float(y) / GRID.y)
			uv.append(point)
			vertices.append(Vector2(point.x - 0.5, point.y - 1.0) + displacement(point, gait, phase))
			if x < GRID.x and y < GRID.y:
				var top := y * (GRID.x + 1) + x
				var bottom := top + GRID.x + 1
				indices.append_array(PackedInt32Array([top, top + 1, bottom, top + 1, bottom + 1, bottom]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh

func displacement(point: Vector2, gait: Gait, phase: float) -> Vector2:
	var torso := 1.0 - smoothstep(0.58, 0.98, point.y)
	if gait == Gait.GLIDE:
		return Vector2(0.014 * sin(phase + point.x * TAU) * torso, -absf(sin(phase)) * (0.018 + torso * 0.045))
	var feet := smoothstep(0.57, 0.99, point.y)
	var wave := phase + point.x * TAU * (1.3 if gait == Gait.BIPED else 2.0)
	var reach := 0.10 if gait == Gait.BIPED else 0.075
	if gait == Gait.CRAWL:
		reach = 0.045
	var stride := sin(wave) * reach * feet
	var lift := maxf(0.0, cos(wave)) * reach * 0.9 * feet
	var bob := absf(sin(phase)) * torso * (0.032 if gait == Gait.CRAWL else 0.065)
	return Vector2(stride, -lift - bob)

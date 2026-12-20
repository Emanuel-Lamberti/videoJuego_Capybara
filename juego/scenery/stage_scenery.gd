extends Node2D

const TEXTURE_SIZE := Vector2(1024, 864)
const ART_SCALE := 0.5
const TILE_SIZE := TEXTURE_SIZE * ART_SCALE
const TILE_COUNT := 8
const PANORAMA_WIDTH := TILE_SIZE.x * TILE_COUNT
const GROUND_LINE := 765.0 * ART_SCALE
const TRANSITION_TIME := 3.2
const TAIL_TIME := 15.0
const SKY := preload("res://scenery/sky.svg")
const GroundArt = preload("res://scenery/regional_ground.gd")
const TRANSITION := preload("res://scenery/panorama_transition.gdshader")
const ROAD_WIDTH := 1040.0

class PanoramaStrip extends Node2D:
	var size := Vector2.ZERO:
		set(value):
			if size != value:
				size = value
				queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color.WHITE)

# Matches the jurisdiction order used by the route.
const KEYS := [
	"buenos_aires",
	"catamarca",
	"chaco",
	"chubut",
	"cordoba",
	"corrientes",
	"entre_rios",
	"formosa",
	"jujuy",
	"la_pampa",
	"la_rioja",
	"mendoza",
	"misiones",
	"neuquen",
	"rio_negro",
	"salta",
	"san_juan",
	"san_luis",
	"santa_cruz",
	"santa_fe",
	"santiago_del_estero",
	"tierra_del_fuego",
	"tucuman",
	"caba",
]

var current_region := -1
var previous_region := -1
var tiles: Dictionary = {}
var strips: Array[PanoramaStrip] = []
var view := Vector2.ZERO
var floor_y := 0.0
var sky_distance := 0.0
var offset := 0.0
var blend := 1.0

func _ready() -> void:
	z_index = -1
	for i in TILE_COUNT * 2 + 5:
		var strip := PanoramaStrip.new()
		strip.hide()
		var shader_material := ShaderMaterial.new()
		shader_material.shader = TRANSITION
		strip.material = shader_material
		add_child(strip)
		strips.append(strip)

static func offset_for(view_width: float, progress: float) -> float:
	return maxf(0.0, PANORAMA_WIDTH - view_width) * clampf(progress, 0.0, 1.0)

static func tile_path(region: int, index: int) -> String:
	return "res://scenery/panoramas/%s/%02d.png" % [KEYS[region], index + 1]

static func camera_progress(time: float, duration: float) -> float:
	var tail_start := duration - TAIL_TIME
	var ratio := time / duration
	if time > tail_start:
		ratio = lerpf(tail_start / duration, 1.0, (time - tail_start) / (TAIL_TIME + TRANSITION_TIME))
	# Give the start and end room to breathe, and keep the middle scenery moving.
	return ratio - 0.72 * sin(ratio * TAU) / TAU

func show_region(region: int, outgoing_region: int, bounds: Vector2, ground_y: float,
		time: float, duration: float, distance: float) -> void:
	if region != current_region:
		var keep := {}
		for key in tiles:
			if key.x == region or key.x == outgoing_region:
				keep[key] = tiles[key]
		tiles = keep
		current_region = region
	previous_region = outgoing_region
	view = bounds
	floor_y = ground_y
	sky_distance = distance
	offset = offset_for(view.x, camera_progress(time, duration))
	blend = smoothstep(0.0, TRANSITION_TIME, time) if previous_region >= 0 else 1.0
	var used := 0
	if blend < 1.0:
		var old_offset := offset_for(view.x, camera_progress(duration + time, duration))
		used = show_transition(old_offset)
		used = show_road_transition(used)
	else:
		used = show_panorama()
	for i in range(used, strips.size()):
		strips[i].hide()
	queue_redraw()

func prefetch(region: int, view_width: float) -> void:
	for i in mini(TILE_COUNT, ceili((view_width + TILE_SIZE.x) / TILE_SIZE.x)):
		get_tile(region, i)

func get_tile(region: int, index: int) -> Texture2D:
	var key := Vector2i(region, index)
	if not tiles.has(key):
		tiles[key] = load(tile_path(region, index))
	return tiles[key]

static func detail_profile(tile: int) -> int:
	match tile:
		3: return 2
		4: return 3
		_: return 1

func show_panorama() -> int:
	var first := floori(offset / TILE_SIZE.x)
	var last := mini(TILE_COUNT, ceili((offset + view.x) / TILE_SIZE.x))
	var used := 0
	for i in range(first, last):
		var x := i * TILE_SIZE.x - offset
		var start := maxf(0.0, x)
		var width := minf(view.x, x + TILE_SIZE.x) - start
		var texture := get_tile(current_region, i)
		setup_strip(used, Rect2(start, floor_y - GROUND_LINE, width, TILE_SIZE.y),
			texture, texture, Vector2.ONE * (start - x), TILE_SIZE.x,
			Color.WHITE, Color.WHITE, Vector2i.ONE * detail_profile(i))
		used += 1
	return used

func show_transition(old_offset: float) -> int:
	var x := 0.0
	var used := 0
	while x < view.x - 0.01 and used < strips.size():
		var from_index := mini(TILE_COUNT - 1, floori((old_offset + x + 0.001) / TILE_SIZE.x))
		var to_index := mini(TILE_COUNT - 1, floori((offset + x + 0.001) / TILE_SIZE.x))
		var from_x := old_offset + x - from_index * TILE_SIZE.x
		var to_x := offset + x - to_index * TILE_SIZE.x
		var width := minf(view.x - x, TILE_SIZE.x - maxf(from_x, to_x))
		if width <= 0.0:
			break
		setup_strip(used, Rect2(x, floor_y - GROUND_LINE, width, TILE_SIZE.y),
			get_tile(previous_region, from_index), get_tile(current_region, to_index),
			Vector2(from_x, to_x), TILE_SIZE.x, Color.WHITE, Color.WHITE,
			Vector2i(detail_profile(from_index), detail_profile(to_index)))
		used += 1
		x += width
	return used

func show_road_transition(used: int) -> int:
	var x := 0.0
	var scroll := fposmod(sky_distance, ROAD_WIDTH)
	var outgoing := GroundArt.texture_for(previous_region)
	var incoming := GroundArt.texture_for(current_region)
	var outgoing_tint := GroundArt.tint_for(previous_region)
	var incoming_tint := GroundArt.tint_for(current_region)
	while x < view.x - 0.01 and used < strips.size():
		var source := fposmod(scroll + x, ROAD_WIDTH)
		if is_equal_approx(source, ROAD_WIDTH):
			source = 0.0
		var width := minf(view.x - x, ROAD_WIDTH - source)
		setup_strip(used, Rect2(x, floor_y, width, view.y - floor_y),
			outgoing, incoming, Vector2(source, source), ROAD_WIDTH, outgoing_tint, incoming_tint)
		used += 1
		x += width
	return used

func setup_strip(index: int, rect: Rect2, outgoing: Texture2D, incoming: Texture2D,
		source_x: Vector2, source_width: float, outgoing_tint: Color = Color.WHITE,
		incoming_tint: Color = Color.WHITE, detail: Vector2i = Vector2i.ZERO) -> void:
	var strip := strips[index]
	strip.position = rect.position
	strip.size = rect.size
	var shader_material := strip.material as ShaderMaterial
	shader_material.set_shader_parameter("outgoing", outgoing)
	shader_material.set_shader_parameter("incoming", incoming)
	shader_material.set_shader_parameter("outgoing_x", source_x.x / source_width)
	shader_material.set_shader_parameter("incoming_x", source_x.y / source_width)
	shader_material.set_shader_parameter("span", rect.size.x / source_width)
	shader_material.set_shader_parameter("progress", blend)
	shader_material.set_shader_parameter("screen_x", rect.position.x / view.x)
	shader_material.set_shader_parameter("screen_span", rect.size.x / view.x)
	shader_material.set_shader_parameter("outgoing_tint", outgoing_tint)
	shader_material.set_shader_parameter("incoming_tint", incoming_tint)
	shader_material.set_shader_parameter("outgoing_detail", detail.x)
	shader_material.set_shader_parameter("incoming_detail", detail.y)
	strip.show()

func _draw() -> void:
	if current_region < 0:
		return
	var sky_scale := view.y / float(SKY.get_height())
	var sky_width := SKY.get_width() * sky_scale
	var cloud_offset := fposmod(sky_distance * 0.025, sky_width)
	for i in range(ceili((view.x + cloud_offset) / sky_width)):
		draw_texture_rect(SKY, Rect2(i * sky_width - cloud_offset, 0, sky_width, view.y), false)
	if blend < 1.0:
		return
	var road := GroundArt.texture_for(current_region)
	var tint := GroundArt.tint_for(current_region)
	var scroll := fposmod(sky_distance, ROAD_WIDTH)
	for i in range(ceili((view.x + scroll) / ROAD_WIDTH)):
		draw_texture_rect(road, Rect2(i * ROAD_WIDTH - scroll, floor_y, ROAD_WIDTH, view.y - floor_y), false, tint)

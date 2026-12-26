extends RefCounted

const CONDOR_PROVINCES := [
	"Jujuy", "Salta", "Tucumán", "Catamarca", "La Rioja", "San Juan", "Mendoza",
	"Neuquén", "Río Negro", "Chubut", "Santa Cruz", "Tierra del Fuego",
]
const CONDOR_KIND := 4
const CONDOR_SPRITE := preload("res://obstacles/fauna/condor-flight.png")
const CONDOR_FRAME := Vector2(256, 192)
const CONDOR_SIZE := Vector2(144, 108)
const CONDOR_WINGBEATS := [0, 1, 2, 1]
const CONDOR_ALTITUDE := 125.0
const POUNCE_WINDUP := 0.34
const POUNCE_DURATION := 0.92
const POUNCE_BOOST := 62.0

const BY_PROVINCE := {
	"Misiones": [&"yaguarete", &"tapir", &"caraya"],
	"Corrientes": [&"yacare", &"venado_pampas"],
	"Entre Ríos": [&"vizcacha", &"nandu"],
	"Chaco": [&"tatu_carreta"],
	"Formosa": [&"aguara", &"hormiguero"],
	"Santa Fe": [&"mulita", &"zorro_gris", &"peludo"],
	"Buenos Aires": [&"ciervo_pantanos"],
	"Córdoba": [&"puma", &"guanaco"],
	"La Pampa": [&"mara"],
	"Santiago del Estero": [&"pecari", &"charata"],
	"Jujuy": [&"vicuna", &"llama", &"taruca"],
	"Salta": [&"vicuna", &"tapir"],
	"Tucumán": [&"puma", &"taruca"],
	"Catamarca": [&"vicuna", &"zorro_colorado"],
	"La Rioja": [&"guanaco", &"puma"],
	"Mendoza": [&"zorro_gris", &"guanaco"],
	"San Juan": [&"vicuna", &"guanaco"],
	"San Luis": [&"cuis", &"tuco_tuco"],
	"Neuquén": [&"huemul"],
	"Río Negro": [&"mara", &"cisne"],
	"Chubut": [&"pinguino_magallanes", &"elefante_marino"],
	"Santa Cruz": [&"choique"],
	"Tierra del Fuego": [&"lobo_marino", &"pinguino", &"castor"],
}

# Textures and heights in game pixels. Taller obstacles call for a held jump.
const SPECIES := {
	&"yaguarete": [preload("res://obstacles/fauna/yaguarete.png"), 78.0],
	&"tapir": [preload("res://obstacles/fauna/tapir.png"), 76.0],
	&"caraya": [preload("res://obstacles/fauna/caraya.png"), 56.0],
	&"yacare": [preload("res://obstacles/fauna/yacare.png"), 66.0],
	&"venado_pampas": [preload("res://obstacles/fauna/venado_pampas.png"), 72.0],
	&"vizcacha": [preload("res://obstacles/fauna/vizcacha.png"), 38.0],
	&"nandu": [preload("res://obstacles/fauna/nandu.png"), 105.0],
	&"tatu_carreta": [preload("res://obstacles/fauna/tatu_carreta.svg"), 42.0],
	&"aguara": [preload("res://obstacles/fauna/aguara.png"), 68.0],
	&"hormiguero": [preload("res://obstacles/fauna/hormiguero.png"), 55.0],
	&"mulita": [preload("res://obstacles/fauna/mulita.png"), 29.0],
	&"zorro_gris": [preload("res://obstacles/fauna/zorro_gris.png"), 46.0],
	&"peludo": [preload("res://obstacles/fauna/peludo.png"), 33.0],
	&"ciervo_pantanos": [preload("res://obstacles/fauna/ciervo_pantanos.png"), 78.0],
	&"puma": [preload("res://obstacles/fauna/puma.png"), 72.0],
	&"guanaco": [preload("res://obstacles/fauna/guanaco.png"), 83.0],
	&"mara": [preload("res://obstacles/fauna/mara.png"), 41.0],
	&"pecari": [preload("res://obstacles/fauna/pecari.png"), 45.0],
	&"charata": [preload("res://obstacles/fauna/charata.png"), 45.0],
	&"vicuna": [preload("res://obstacles/fauna/vicuna.png"), 74.0],
	&"llama": [preload("res://obstacles/fauna/llama.png"), 86.0],
	&"taruca": [preload("res://obstacles/fauna/taruca.png"), 63.0],
	&"zorro_colorado": [preload("res://obstacles/fauna/zorro_colorado.png"), 51.0],
	&"cuis": [preload("res://obstacles/fauna/cuis.svg"), 25.0],
	&"tuco_tuco": [preload("res://obstacles/fauna/tuco_tuco.svg"), 25.0],
	&"huemul": [preload("res://obstacles/fauna/huemul.png"), 70.0],
	&"cisne": [preload("res://obstacles/fauna/cisne.svg"), 53.0],
	&"pinguino_magallanes": [preload("res://obstacles/fauna/pinguino_magallanes.png"), 48.0],
	&"elefante_marino": [preload("res://obstacles/fauna/elefante_marino.png"), 58.0],
	&"choique": [preload("res://obstacles/fauna/choique.png"), 86.0],
	&"lobo_marino": [preload("res://obstacles/fauna/lobo_marino.png"), 53.0],
	&"pinguino": [preload("res://obstacles/fauna/pinguino.png"), 41.0],
	&"castor": [preload("res://obstacles/fauna/castor.png"), 35.0],
}

const PROPORTIONAL_WIDTH_LIMITS := {&"yacare": 136.0, &"puma": 155.0, &"tapir": 125.0}
const BIPED := [&"nandu", &"choique", &"charata", &"pinguino", &"pinguino_magallanes"]
const CRAWL := [&"yacare", &"mulita", &"peludo", &"tatu_carreta", &"tuco_tuco"]
const GLIDE := [&"lobo_marino", &"elefante_marino", &"cisne"]
const PREDATORS := [&"puma", &"yaguarete"]

static func make_hazard(species: StringName, x: float) -> Dictionary:
	var entry: Array = SPECIES[species]
	var texture: Texture2D = entry[0]
	var height: float = entry[1]
	var aspect := texture.get_width() / float(texture.get_height())
	var width_limit: float = PROPORTIONAL_WIDTH_LIMITS.get(species, 126.0 if species == &"yaguarete" else 110.0)
	var width := minf(height * aspect, width_limit)
	if PROPORTIONAL_WIDTH_LIMITS.has(species):
		height = width / aspect
	return {
		"type": 1, "x": x, "width": width * 1.12, "height": height * 1.12, "animal": species,
		"gait": 0.0, "attack": -1.0, "attack_used": false,
	}

static func walk_speed(species: StringName) -> float:
	if species in PREDATORS:
		return 92.0
	if species in GLIDE or species in CRAWL:
		return 36.0
	return 59.0

static func advance_animal(animal: Dictionary, dt: float, gap: float,
		closing_speed: float, clearance: Vector2) -> float:
	var speed := walk_speed(animal.animal)
	if animal.animal in PREDATORS:
		var attack := float(animal.get("attack", -1.0))
		if attack >= 0.0:
			attack += dt
			if attack >= POUNCE_WINDUP + POUNCE_DURATION:
				attack = -1.0
			animal["attack"] = attack
		elif not animal.get("attack_used", false) and clearance.x >= speed * dt:
			var reaction_distance := float(animal.width) * 0.42 + maxf(120.0, closing_speed) * 0.66
			if gap > float(animal.width) * 0.48 and gap <= reaction_distance:
				animal["attack"] = 0.0
				animal["attack_used"] = true
		if is_winding_up(animal):
			speed *= 0.5
		elif leap_progress(animal) >= 0.0:
			speed += POUNCE_BOOST
	var stride := speed * dt
	var slow_stride := stride * 0.4
	var advance := minf(clampf(clearance.x, slow_stride, stride), clearance.y)
	animal["gait"] = fposmod(float(animal.get("gait", 0.0)) + maxf(advance, slow_stride) / 23.0, 1.0)
	return advance

static func is_winding_up(animal: Dictionary) -> bool:
	var attack := float(animal.get("attack", -1.0))
	return attack >= 0.0 and attack < POUNCE_WINDUP

static func leap_progress(animal: Dictionary) -> float:
	var attack := float(animal.get("attack", -1.0))
	return (attack - POUNCE_WINDUP) / POUNCE_DURATION if attack >= POUNCE_WINDUP else -1.0

static func animal_lift(animal: Dictionary) -> float:
	var progress := leap_progress(animal)
	return 144.0 * sin(progress * PI) if progress >= 0.0 else 0.0

static func make_condor(x: float, time: float) -> Dictionary:
	return {"type": CONDOR_KIND, "x": x, "width": CONDOR_SIZE.x, "spawn_time": time}

static func condor_y(floor_y: float, time: float) -> float:
	return floor_y - CONDOR_ALTITUDE + sin(time * TAU * 0.8) * 7.0

static func condor_frame(time: float) -> Rect2:
	var frame: int = CONDOR_WINGBEATS[floori(time * 8.0) % CONDOR_WINGBEATS.size()]
	return Rect2(Vector2(frame * CONDOR_FRAME.x, 0), CONDOR_FRAME)

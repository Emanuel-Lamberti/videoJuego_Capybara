extends Control

const AvatarCustomizer := preload("res://player/avatar_customizer.gd")
const ProfilePortrait := preload("res://player/profile_portrait.gd")

const AVATAR_CHOICES := {
	"coat": ["Pelaje", "Marrón", "Chocolate", "Claro", "Negro", "Rojo", "Azul", "Violeta"],
	"detail": ["Detalle", "Liso", "Rayas"],
	"hair": ["Peinado", "Natural", "Mechón", "Flequillo", "Colita de pelo", "Pelo parado", "Pelo largo"],
	"face": ["Expresión", "Neutral", "Feliz", "Somnolienta"],
	"eyes": ["Ojos", "Oscuros", "Verdes", "Azules"],
	"hat": ["Cabeza", "Libre", "Fedora", "Sombrero", "Gorra clásica", "Sombrero de tango", "Boina", "Gorra", "Sombrero con flor", "Capucha"],
	"bow": ["Moño", "Sin moño", "Celeste y crema", "Rosa y lavanda", "Dorado y terracota"],
	"shirt": ["Torso", "Libre", "Remera negra", "Remera blanca", "Argentina clásica", "Remera manga corta", "Remera sin mangas", "Camiseta Selección", "Túnica"],
	"gloves": ["Guantes", "Sin guantes", "Guantes de tela", "Guantes de cuero"],
	"shoes": ["Calzado", "Libre", "Mocasín negro", "Mocasín marrón", "Zapatillas blancas", "Zapatillas negras"],
	"bottom": ["Prenda inferior", "Libre", "Pollera"],
}

const REGIONS := ["Buenos Aires", "Catamarca", "Chaco", "Chubut", "Córdoba", "Corrientes", "Entre Ríos", "Formosa", "Jujuy", "La Pampa", "La Rioja", "Mendoza", "Misiones", "Neuquén", "Río Negro", "Salta", "San Juan", "San Luis", "Santa Cruz", "Santa Fe", "Santiago del Estero", "Tierra del Fuego", "Tucumán", "CABA"]
const MOUNTAINS := [1,3,4,8,10,11,13,14,15,16,17,18,21,22]
const RIVER_REGIONS := [2, 5, 6, 7, 12, 19] # Chaco, Corrientes, Entre Ríos, Formosa, Misiones, Santa Fe.
const URBAN_REGION := 23 # CABA.
const RUN_MUSIC := preload("res://audio/xtremefreddy-game-music-loop-6-144641.mp3")
const MENU_MUSIC := preload("res://audio/xtremefreddy-game-music-loop-7-145285.mp3")
const SOUND_EFFECTS := {
	&"button": preload("res://audio/boton.mp3"),
	&"hit": preload("res://audio/golpe.mp3"),
	&"pickup": preload("res://audio/rescate.mp3"),
	&"jump": preload("res://audio/salto.mp3"),
	&"defeat": preload("res://audio/derrota.mp3"),
}
const INTRO_TITLES := ["Completá el recorrido", "Saltá los peligros", "Rescatá capibaras"]
const INTRO_TEXT := [
	"Recorré las 23 provincias y CABA en una partida\npara obtener el logro «Coronado de Gloria».",
	"Esquivá obstáculos y animales de la zona.\nMantené pulsado para saltar más alto.",
	"Rescatá capibaras para sumar puntos.\nUna manada más grande aumenta la velocidad.",
]
const GENERAL_HAZARDS := [&"crate", &"log", &"rock", &"mound"]
const RIVER_HAZARDS := [&"stream", &"tree"]
const URBAN_HAZARDS := [&"cardboard", &"cans", &"trash"]
const HAZARD_TEXTURES := {
	&"crate": preload("res://obstacles/crate.svg"),
	&"log": preload("res://obstacles/log.svg"),
	&"rock": preload("res://obstacles/rock.svg"),
	&"mound": preload("res://obstacles/mound.svg"),
	&"stream": preload("res://obstacles/stream.svg"),
	&"tree": preload("res://obstacles/tree.svg"),
	&"cardboard": preload("res://obstacles/cardboard.svg"),
	&"cans": preload("res://obstacles/cans.svg"),
	&"trash": preload("res://obstacles/trash.svg"),
}
const RegionalFauna = preload("res://obstacles/regional_fauna.gd")
const FaunaMotion = preload("res://obstacles/fauna_motion.gd")
const StageScenery = preload("res://scenery/stage_scenery.gd")
const FAUNA_CHANCE := 0.35
const CapybaraRig = preload("res://player/capybara_rig.gd")
const INK := Color("282922")
const PAPER := Color("fff2cb")
const BASE_SPEED := 200.0
const MOVE_SPEED := 240.0
const PUP_ROWS := 3
const PUPS_PER_ROW := 5
const PUP_GAP := 26.0
const PUP_TAIL_OFFSET := 55.0
const PUP_ROW_OFFSET := 10.0
const PUP_TRAIL_DISTANCE := PUP_TAIL_OFFSET + (PUPS_PER_ROW - 1) * PUP_GAP + (PUP_ROWS - 1) * PUP_ROW_OFFSET
const SECTION := 75.0
const PROVINCE_DISTANCE := 15000.0
const JUMP_POINTS := 100
const CLOSE_JUMP_POINTS := 200
const CLOSE_JUMP_HEIGHT := 55.0
const JUMP_SPEED_STEP := 0.01
const MAX_JUMP_SPEED_BONUS := 0.25
const MAX_SPEED_STEPS := 24
const MAX_HERD_SPEED_TIER := 26
const DUST_LIFETIME := 0.32
const DUST_INTERVAL := 0.095
const LAYOUT_SIZE := Vector2(800, 540)
const GROUND_MARGIN := 92.0
const JUMP_GRAVITY := 1300.0
const FALL_GRAVITY := 1100.0
const JUMP_RELEASE_SPEED := 165.0
const PICKUP_CLEARANCE := 90.0
const CONDOR_INTERVAL := Vector2(11.0, 17.0)
const CONDOR_APPROACH_CLEARANCE := 0.76
const FAUNA_APPROACH_CLEARANCE := 0.67
const SPAWN_RETRY := 0.15
const SAVE := "user://profiles.json"
const PROFILE_NAME_LIMIT := 25
const PROFILE_NAME_PATTERN := "^[\\p{L}\\p{M}\\p{N}\\p{P}\\p{S} ]{1,25}\\z"

var stage := "menu"
var route: Array = []
var province := 0
var outgoing_province := -1
var active := 0.0
var intro := 0.0
var elapsed := 0.0
var region_step := 0
var region_distance := 0.0
var travel := 0.0
var score := 0.0
var jump_speed_bonus := 0.0
var jump_bonus_available := false
var pack := 0
var pup_coats: Array[int] = []
var pup_trail: Array[Vector3] = []
var largest_pack := 0
var play_area := LAYOUT_SIZE
var safe_area := Rect2(Vector2.ZERO, LAYOUT_SIZE)
var ground := LAYOUT_SIZE.y - GROUND_MARGIN
var jump_apex := LAYOUT_SIZE.y * 0.5
var hero := Vector2(LAYOUT_SIZE.x / 3.0, LAYOUT_SIZE.y - GROUND_MARGIN)
var height_above := 0.0
var vertical := 0.0
var airborne := false
var invulnerable := 0.0
var recoil := 0.0
var hit_time := 0.0
var landing_time := CapybaraRig.LAND_TIME
var step_recoil := false
var sign_time := 0.0
var province_sign: Texture2D
var spawn_at := 0.0
var next_condor := 0.0
var next_pickup := 0.0
var objects: Array[Dictionary] = []
var profiles: Array = []
var score_history: Array[Dictionary] = []
var profile_name_rule := RegEx.create_from_string(PROFILE_NAME_PATTERN)
var selected := 0
var music_level := 1.0
var effects_level := 1.0
var music_muted := false
var effects_muted := false
var panel: Control
var avatar_customizer: AvatarCustomizer
var hud: Label
var pup_hud: Label
var pup_counter_plate: NinePatchRect
const HUD_FONT := preload("res://ui/hud/NotoSerif-Bold.ttf")
const SCORE_PLAQUE := preload("res://ui/hud/score-plaque.png")
const PUP_COUNTER := preload("res://ui/hud/pup-counter.png")
const PUP_COUNTER_WIDTH := 98.0
const PUP_NUMBER_WIDTH := 29.0
const PUP_NUMBER_SIZE := 26
var pause_button: Button
var intro_skip: Button
var intro_step := 0
var intro_card := StyleBoxFlat.new()
var joystick := -1
var jump_touch := -1
var jump_pressed := false
var knob := Vector2.ZERO
var was_jump := false
var pause_from := "run"
var escape_down := false
var music: AudioStreamPlayer
var menu_music: AudioStreamPlayer
var sound_players: Dictionary = {}
var test_mode := false
var capybara := CapybaraRig.new()
var fauna_motion := FaunaMotion.new()
var scenery := StageScenery.new()
var dust_puffs: Array[Vector3] = []
var dust_cooldown := 0.0

func _ready() -> void:
	randomize()
	load_profile()
	add_child(scenery)
	panel = Control.new()
	panel.size = LAYOUT_SIZE
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	intro_card.bg_color = Color("f7e9cd")
	intro_card.set_corner_radius_all(15)
	music = AudioStreamPlayer.new()
	var track := RUN_MUSIC.duplicate() as AudioStreamMP3
	track.loop = true
	music.stream = track
	add_child(music)
	menu_music = AudioStreamPlayer.new()
	var menu_track := MENU_MUSIC.duplicate() as AudioStreamMP3
	menu_track.loop = true
	menu_music.stream = menu_track
	add_child(menu_music)
	for effect in SOUND_EFFECTS:
		var player := AudioStreamPlayer.new()
		player.stream = SOUND_EFFECTS[effect]
		add_child(player)
		sound_players[effect] = player
	update_audio_levels()
	if OS.has_feature("android"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	get_viewport().size_changed.connect(update_layout)
	update_layout()
	show_menu()
	if "--smoke" in OS.get_cmdline_user_args():
		test_mode = true
		call_deferred("smoke")

func update_layout() -> void:
	play_area = get_viewport_rect().size
	safe_area = Rect2(Vector2.ZERO, play_area)
	if OS.has_feature("android"):
		var device_safe_area := Rect2(DisplayServer.get_display_safe_area())
		var screen_to_view := get_viewport().get_screen_transform().affine_inverse()
		var visible_safe_area := safe_area.intersection(screen_to_view * device_safe_area)
		if visible_safe_area.has_area():
			safe_area = visible_safe_area
	panel.position = safe_area.get_center() - LAYOUT_SIZE * 0.5
	layout_avatar_customizer()
	# Keep the running surface fixed relative to the bottom during a resize.
	var new_ground := play_area.y - GROUND_MARGIN
	var shift := new_ground - ground
	if not is_zero_approx(shift):
		dust_puffs.clear()
	ground = new_ground
	jump_apex = play_area.y * 0.5
	hero.y += shift
	for object in objects:
		if object.type == 2:
			object.top += shift
	if is_instance_valid(hud) and is_instance_valid(pause_button):
		position_hud()
	if stage == "intro":
		position_intro_skip()
	queue_redraw()

const TOUCH_CONTROL_INSET := Vector2(105.0, 98.0)

func joystick_center() -> Vector2:
	return Vector2(safe_area.position.x + TOUCH_CONTROL_INSET.x, safe_area.end.y - TOUCH_CONTROL_INSET.y)

func fresh() -> Dictionary:
	var profile := {"glory": false, "tutorial_seen": false, "name": "", "portrait": {}}
	for key in AVATAR_CHOICES:
		profile[key] = 0
	return profile

func load_profile() -> void:
	profiles = [fresh()]
	score_history.clear()
	if not FileAccess.file_exists(SAVE):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	if not data is Dictionary:
		return
	var entries = data.get("profiles", [])
	if entries is Array and not entries.is_empty():
		profiles.clear()
		for entry in entries:
			var profile := fresh()
			if entry is Dictionary:
				for key in profile:
					if key in ["glory", "tutorial_seen"]:
						profile[key] = entry.get(key, false) == true
					elif key == "name":
						var saved_name = entry.get(key, "")
						if saved_name is String and valid_profile_name(saved_name):
							profile[key] = saved_name
					elif key == "portrait":
						profile[key] = ProfilePortrait.restore(entry.get(key), AVATAR_CHOICES)
					else:
						var option = entry.get(key, 0)
						if option is float or option is int:
							profile[key] = clampi(int(option), 0, AVATAR_CHOICES[key].size() - 2)
			profiles.append(profile)
	var scores = data.get("scores", [])
	if scores is Array:
		for row in scores:
			if row is Dictionary and row.get("name") is String:
				var points = row.get("points", 0)
				if (points is int or points is float) and points >= 0 and not is_inf(float(points)):
					score_history.append({"name": row.name.substr(0, PROFILE_NAME_LIMIT), "points": int(points)})
	selected = clampi(int(data.get("selected", 0)), 0, profiles.size() - 1)
	music_level = clampf(float(data.get("music", 1.0)), 0.0, 1.0)
	effects_level = clampf(float(data.get("effects", 1.0)), 0.0, 1.0)
	music_muted = data.get("music_muted", false) == true
	effects_muted = data.get("effects_muted", false) == true

func save_profile() -> bool:
	if test_mode:
		return true
	var temporary := SAVE + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if not file:
		return false
	file.store_string(JSON.stringify({"profiles": profiles, "scores": score_history, "selected": selected, "music": music_level, "effects": effects_level, "music_muted": music_muted, "effects_muted": effects_muted}))
	file.flush()
	var result := file.get_error()
	file.close()
	return result == OK and DirAccess.rename_absolute(temporary, SAVE) == OK

func valid_profile_name(value: String) -> bool:
	return value.length() <= PROFILE_NAME_LIMIT and profile_name_rule.search(value) != null

func clear_panel() -> void:
	for item in panel.get_children():
		panel.remove_child(item)
		item.queue_free()

func label(value: String, rect: Rect2, font_size: int = 22, color: Color = PAPER) -> Label:
	var node := Label.new()
	node.text = value
	node.position = rect.position
	node.size = rect.size
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.add_theme_font_size_override("font_size", font_size)
	node.add_theme_color_override("font_color", color)
	panel.add_child(node)
	return node

func button(value: String, rect: Rect2, action: Callable, primary: bool = false) -> Button:
	var node := Button.new()
	node.text = value
	node.position = rect.position
	node.size = rect.size
	node.focus_mode = Control.FOCUS_NONE
	node.add_theme_font_size_override("font_size", 20)
	for mode in ["normal", "hover", "pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("e9ab52") if primary else Color("333d32")
		if mode == "hover":
			style.bg_color = style.bg_color.lightened(0.14)
		if mode == "pressed":
			style.bg_color = style.bg_color.darkened(0.16)
		style.set_corner_radius_all(13)
		node.add_theme_stylebox_override(mode, style)
		node.add_theme_color_override("font_color" if mode == "normal" else "font_" + mode + "_color", INK if primary else PAPER)
	panel.add_child(node)
	node.pressed.connect(func():
		play_sound(&"button")
		action.call()
	)
	return node

func show_menu() -> void:
	stage = "menu"
	music.stop()
	menu_music.stream_paused = false
	if not menu_music.playing:
		menu_music.play()
	clear_panel()
	label("CapybaRUN", Rect2(12, 70, 425, 90), 64)
	label("Argentina de punta a punta", Rect2(12, 156, 425, 40), 21)
	button("Jugar", Rect2(77, 225, 295, 58), play_from_menu, true)
	button("Perfil", Rect2(77, 295, 295, 53), show_profiles)
	button("Configuración", Rect2(77, 360, 295, 53), show_settings)
	label("←  →  /  A  D     ·     ESPACIO para saltar" if not OS.has_feature("android") else "Joystick para moverte  ·  Saltar a la derecha", Rect2(0, 469, 800, 42), 17)

func play_from_menu() -> void:
	if profiles[selected].tutorial_seen:
		start_run()
	else:
		show_intro()

func show_intro() -> void:
	stage = "intro"
	intro_step = 0
	menu_music.stream_paused = true
	music.stop()
	build_intro()

func build_intro() -> void:
	clear_panel()
	intro_skip = button("Saltar introducción", Rect2(0, 0, 202, 44), finish_intro)
	position_intro_skip()
	label("Argentina de punta a punta", Rect2(24, 66, 752, 61), 40)
	label(INTRO_TITLES[intro_step], Rect2(158, 294, 484, 48), 28, INK)
	label(INTRO_TEXT[intro_step], Rect2(166, 346, 468, 63), 19, INK)
	button("Atrás", Rect2(142, 452, 175, 54), back_intro)
	label("%d / %d" % [intro_step + 1, INTRO_TITLES.size()], Rect2(340, 452, 120, 54), 19)
	var action := "Jugar" if intro_step == INTRO_TITLES.size() - 1 else "Siguiente"
	button(action, Rect2(483, 452, 175, 54), advance_intro, true)

func back_intro() -> void:
	if intro_step == 0:
		show_menu()
		return
	intro_step -= 1
	build_intro()

func advance_intro() -> void:
	if intro_step == INTRO_TITLES.size() - 1:
		finish_intro()
		return
	intro_step += 1
	build_intro()

func finish_intro() -> void:
	profiles[selected].tutorial_seen = true
	save_profile()
	start_run()

func position_intro_skip() -> void:
	intro_skip.position = Vector2(safe_area.end.x - intro_skip.size.x - 18.0,
		safe_area.position.y + 18.0) - panel.position

func show_profiles() -> void:
	stage = "profile"
	menu_music.stream_paused = true
	clear_panel()
	avatar_customizer = AvatarCustomizer.new()
	panel.add_child(avatar_customizer)
	avatar_customizer.open(profiles, selected, AVATAR_CHOICES)
	avatar_customizer.back_requested.connect(show_menu)
	avatar_customizer.interacted.connect(play_sound.bind(&"button"))
	avatar_customizer.profile_selected.connect(func(index: int):
		selected = index
		save_profile()
	)
	avatar_customizer.profile_created.connect(func():
		profiles.append(fresh())
		selected = profiles.size() - 1
		save_profile()
		avatar_customizer.switch_profile(selected)
	)
	avatar_customizer.avatar_saved.connect(func(index: int, costume: Dictionary):
		for key in AVATAR_CHOICES:
			profiles[index][key] = costume[key]
		save_profile()
	)
	layout_avatar_customizer()

func layout_avatar_customizer() -> void:
	if stage != "profile" or not is_instance_valid(avatar_customizer):
		return
	var area := Rect2(safe_area.position - panel.position, safe_area.size)
	var touch_layout := OS.has_feature("android")
	avatar_customizer.arrange(area, touch_layout)


func show_settings() -> void:
	stage = "settings"
	menu_music.stream_paused = true
	clear_panel()
	button("←", Rect2(18, 24, 56, 46), show_menu)
	label("Configuración", Rect2(240, 22, 320, 60), 30)
	audio_settings("Música", 66, true)
	audio_settings("Efectos de sonido", 414, false)
	button("Cuenta", Rect2(232, 367, 336, 52), show_account)

func audio_settings(title: String, x: int, musical: bool) -> void:
	label(title, Rect2(x, 147, 232, 42), 23)
	var level := music_level if musical else effects_level
	var percentage := label("%d %%" % roundi(level * 100.0), Rect2(x + 239, 147, 81, 42), 21)
	var slider := HSlider.new()
	slider.position = Vector2(x, 196)
	slider.size = Vector2(320, 43)
	slider.max_value = 1.0
	slider.step = 0.01
	slider.value = level
	for state in ["slider", "grabber_area", "grabber_area_highlight"]:
		var track := StyleBoxFlat.new()
		track.bg_color = Color("73776a") if state == "slider" else Color("e9ab52")
		track.content_margin_top = 4.0
		track.content_margin_bottom = 4.0
		track.set_corner_radius_all(4)
		slider.add_theme_stylebox_override(state, track)
	panel.add_child(slider)
	slider.value_changed.connect(func(value: float):
		if musical:
			music_level = value
		else:
			effects_level = value
		percentage.text = "%d %%" % roundi(value * 100.0)
		update_audio_levels()
		save_profile()
	)
	var mute := button("Activar" if (music_muted if musical else effects_muted) else "Silenciar",
		Rect2(x, 262, 153, 46), func(): pass)
	mute.pressed.connect(func():
		if musical:
			music_muted = not music_muted
		else:
			effects_muted = not effects_muted
		mute.text = "Activar" if (music_muted if musical else effects_muted) else "Silenciar"
		update_audio_levels()
		save_profile()
	)
	var preview := button("Probar" if not musical or not music.playing else "Detener",
		Rect2(x + 167, 262, 153, 46), func(): pass)
	preview.pressed.connect(func():
		if not musical:
			play_sound(&"jump")
		elif music.playing:
			music.stop()
			preview.text = "Probar"
		else:
			music.play()
			preview.text = "Detener"
	)

func show_account() -> void:
	stage = "settings"
	music.stop()
	clear_panel()
	button("←", Rect2(18, 24, 56, 46), show_settings)
	label("Cuenta local", Rect2(240, 22, 320, 60), 30)
	add_profile_portrait(Rect2(109, 118, 172, 172), profiles[selected].portrait)
	button("Editar ícono de perfil", Rect2(70, 315, 250, 50), show_portrait_editor)
	label("Nombre del perfil", Rect2(348, 120, 380, 38), 22)
	var name_input := LineEdit.new()
	name_input.name = "ProfileName"
	name_input.position = Vector2(348, 166)
	name_input.size = Vector2(380, 52)
	name_input.max_length = PROFILE_NAME_LIMIT
	name_input.text = AvatarCustomizer.profile_label(profiles[selected], selected)
	name_input.add_theme_font_size_override("font_size", 22)
	panel.add_child(name_input)
	var message := label("Hasta 25 caracteres. Podés usar @, - y _.", Rect2(328, 222, 420, 37), 16)
	var apply_name := func():
		var value := name_input.text.strip_edges()
		if not valid_profile_name(value):
			message.text = "Ingresá un nombre válido de 1 a 25 caracteres."
			return
		profiles[selected].name = value
		name_input.text = value
		name_input.release_focus()
		save_profile()
		message.text = "Nombre guardado."
	button("Guardar nombre", Rect2(348, 274, 380, 52), apply_name, true)
	name_input.text_submitted.connect(func(_value: String): apply_name.call())
	button("Restablecer perfil", Rect2(348, 370, 380, 54), func():
		clear_panel()
		label("¿Borrar logros y cosméticos de este perfil?", Rect2(0, 180, 800, 60), 19)
		button("Cancelar", Rect2(233, 272, 155, 50), show_account)
		button("Restablecer", Rect2(400, 272, 167, 50), func():
			var name_before: String = profiles[selected].name
			var portrait_before: Dictionary = profiles[selected].portrait
			var tutorial_seen: bool = profiles[selected].tutorial_seen
			profiles[selected] = fresh()
			profiles[selected].name = name_before
			profiles[selected].portrait = portrait_before
			profiles[selected].tutorial_seen = tutorial_seen
			save_profile()
			show_account()
		, true)
	)

func add_profile_portrait(rect: Rect2, appearance: Dictionary) -> ProfilePortrait:
	var portrait := ProfilePortrait.new()
	portrait.position = rect.position
	portrait.size = rect.size
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait.appearance = appearance
	panel.add_child(portrait)
	return portrait

func show_portrait_editor() -> void:
	stage = "settings"
	clear_panel()
	button("←", Rect2(18, 24, 56, 46), show_account)
	label("Ícono de perfil", Rect2(240, 22, 320, 60), 30)
	var fields := ProfilePortrait.choices(AVATAR_CHOICES)
	var appearance := ProfilePortrait.restore(profiles[selected].portrait, AVATAR_CHOICES)
	profiles[selected].portrait = appearance
	var portrait := add_profile_portrait(Rect2(57, 140, 234, 234), appearance)
	var status := label("Los cambios se guardan al elegir.", Rect2(28, 388, 292, 44), 16)
	var index := 0
	for key in fields:
		var options: Array = fields[key]
		var origin := Vector2(332 + (index % 2) * 218, 108 + floori(index / 2.0) * 76)
		var caption := label(options[0], Rect2(origin, Vector2(196, 25)), 16)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var picker := OptionButton.new()
		picker.name = "Portrait_" + key
		picker.fit_to_longest_item = false
		picker.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		picker.position = origin + Vector2(0, 27)
		picker.size = Vector2(196, 43)
		picker.add_theme_font_size_override("font_size", 17)
		picker.get_popup().add_theme_font_size_override("font_size", 17)
		picker.get_popup().add_theme_constant_override("v_separation", 9 if OS.has_feature("android") else 5)
		for option in options.slice(1):
			picker.add_item(option)
		picker.select(int(appearance[key]))
		picker.item_selected.connect(func(choice: int):
			appearance[key] = choice
			var saved := save_profile()
			play_sound(&"button")
			portrait.queue_redraw()
			status.text = "Cambio guardado." if saved else "No se pudo guardar el cambio."
		)
		panel.add_child(picker)
		index += 1

func new_route() -> void:
	route = range(REGIONS.size())
	route.shuffle()

func start_run() -> void:
	stage = "entry"
	menu_music.stream_paused = true
	active = 0.0
	intro = 0.0
	travel = 0.0
	score = 0.0
	jump_speed_bonus = 0.0
	jump_bonus_available = false
	pack = 0
	pup_coats.clear()
	pup_trail.clear()
	largest_pack = 0
	region_step = 0
	region_distance = 0.0
	outgoing_province = -1
	height_above = 0.0
	vertical = 0.0
	recoil = 0.0
	hit_time = 0.0
	landing_time = CapybaraRig.LAND_TIME
	step_recoil = false
	invulnerable = 0.0
	airborne = false
	jump_pressed = false
	hero = Vector2(30, ground)
	objects.clear()
	dust_puffs.clear()
	dust_cooldown = 0.0
	new_route()
	province = route[0]
	show_province_sign()
	spawn_at = 0.3
	next_condor = 7.0
	next_pickup = 4.0
	was_jump = jump_held()
	build_hud()
	sound_players[&"defeat"].stop()
	music.stream_paused = false
	music.play()

func build_hud() -> void:
	clear_panel()
	var background := TextureRect.new()
	background.texture = SCORE_PLAQUE
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.size = Vector2(202, 65)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(background)
	hud = add_hud_number(background, Rect2(35, 0, 132, 62), 35)
	var pup_counter := Control.new()
	pup_counter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(pup_counter)
	pup_counter_plate = NinePatchRect.new()
	pup_counter_plate.texture = PUP_COUNTER
	# Stretch the burgundy center while keeping the icon and fileteado border intact.
	pup_counter_plate.patch_margin_left = 140
	pup_counter_plate.patch_margin_right = 36
	pup_counter_plate.scale = Vector2(PUP_COUNTER_WIDTH, 55) / PUP_COUNTER.get_size()
	pup_counter_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pup_counter.add_child(pup_counter_plate)
	pup_hud = add_hud_number(pup_counter, Rect2(55, 0, PUP_NUMBER_WIDTH, 54), PUP_NUMBER_SIZE)
	pause_button = button("Ⅱ", Rect2(0, 0, 52, 46), pause_run)
	position_hud()
	update_hud_numbers()

func add_hud_number(background: Control, area: Rect2, font_size: int) -> Label:
	var number := Label.new()
	number.mouse_filter = Control.MOUSE_FILTER_IGNORE
	number.position = area.position
	number.size = area.size
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	number.text_overrun_behavior = TextServer.OVERRUN_TRIM_CHAR
	number.add_theme_font_override("font", HUD_FONT)
	number.add_theme_font_size_override("font_size", font_size)
	number.add_theme_color_override("font_color", Color.WHITE)
	number.add_theme_color_override("font_shadow_color", Color("350a0a"))
	number.add_theme_constant_override("shadow_offset_x", 0)
	number.add_theme_constant_override("shadow_offset_y", 2)
	background.add_child(number)
	return number

func position_hud() -> void:
	var score_plaque := hud.get_parent() as TextureRect
	var pup_counter := pup_hud.get_parent() as Control
	score_plaque.position = Vector2(safe_area.get_center().x - score_plaque.size.x * 0.5,
		safe_area.position.y + 14.0) - panel.position
	pup_counter.position = safe_area.position + Vector2(20, 17) - panel.position
	pause_button.position = Vector2(safe_area.end.x - pause_button.size.x - 18.0, safe_area.position.y + 18.0) - panel.position

func update_hud_numbers() -> void:
	var points := str(int(score))
	for split in range(points.length() - 3, 0, -3):
		points = points.insert(split, ".")
	set_hud_number(hud, points, 35)
	var pups := str(pack)
	if pup_hud.text != pups:
		var digit_width := ceilf(HUD_FONT.get_string_size("0", HORIZONTAL_ALIGNMENT_LEFT, -1.0, PUP_NUMBER_SIZE).x)
		var extra_width := (pups.length() - 1) * digit_width
		pup_hud.size.x = PUP_NUMBER_WIDTH + extra_width
		pup_counter_plate.size = Vector2((PUP_COUNTER_WIDTH + extra_width) / pup_counter_plate.scale.x,
			PUP_COUNTER.get_height())
		pup_hud.text = pups

func set_hud_number(number: Label, value: String, max_size: int) -> void:
	if number.text == value:
		return
	var width := HUD_FONT.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1.0, max_size).x
	var font_size := floori(max_size * minf(1.0, number.size.x / maxf(1.0, width)))
	number.add_theme_font_size_override("font_size", maxi(1, font_size))
	number.text = value

func pause_run() -> void:
	if stage != "run" and stage != "entry":
		return
	pause_from = stage
	stage = "pause"
	music.stream_paused = true
	joystick = -1
	jump_touch = -1
	jump_pressed = false
	clear_panel()
	label("Pausa", Rect2(0, 113, 800, 65), 43)
	button("Continuar", Rect2(246, 214, 308, 55), func():
		stage = pause_from
		music.stream_paused = false
		was_jump = jump_held()
		build_hud()
	, true)
	button("Salir de la partida", Rect2(246, 286, 308, 55), func():
		clear_panel()
		label("¿Salir de la partida?", Rect2(0, 123, 800, 65), 35)
		button("Seguir jugando", Rect2(243, 214, 314, 55), func():
			stage = pause_from
			pause_run()
		)
		button("Volver al menú", Rect2(243, 285, 314, 55), show_menu, true)
	)

func finish() -> void:
	show_results(false)

func complete_run() -> void:
	show_results(true)

func show_results(won: bool) -> void:
	if stage in ["end", "victory"]:
		return
	stage = "victory" if won else "end"
	music.stop()
	if won:
		profiles[selected].glory = true
	else:
		play_sound(&"defeat")
	var player_name := AvatarCustomizer.profile_label(profiles[selected], selected)
	score_history.append({"name": player_name, "points": int(score)})
	save_profile()
	clear_panel()
	var title := "¡Completaste el juego!" if won else "Partida finalizada"
	label(title, Rect2(117, 75, 566, 58), 38, INK)
	var summary := label("%s  ·  %d puntos" % [player_name, int(score)], Rect2(145, 134, 510, 40), 23, INK)
	summary.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	if won:
		label("Coronado de Gloria · 23 provincias y CABA recorridas", Rect2(140, 173, 520, 28), 17, INK)
	show_score_history()
	if won:
		button("Volver al menú", Rect2(254, 420, 292, 52), show_menu, true)
	else:
		button("Reintentar", Rect2(145, 420, 247, 52), start_run, true)
		button("Volver al menú", Rect2(408, 420, 247, 52), show_menu)

func show_score_history() -> void:
	label("Perfil", Rect2(157, 205, 312, 35), 18, INK).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label("Puntos", Rect2(500, 205, 139, 35), 18, INK).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(145, 244)
	scroll.size = Vector2(510, 159)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE
	scroll.scroll_deadzone = 10
	panel.add_child(scroll)
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 4)
	scroll.add_child(rows)
	var indices := range(score_history.size())
	indices.sort_custom(func(a: int, b: int):
		var lhs: int = score_history[a].points
		var rhs: int = score_history[b].points
		return lhs > rhs or (lhs == rhs and a > b)
	)
	for index in indices:
		var entry := score_history[index]
		var row := HBoxContainer.new()
		row.custom_minimum_size.y = 34
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rows.add_child(row)
		for column in [str(entry.name), str(entry.points)]:
			var cell := Label.new()
			cell.text = column
			cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			cell.size_flags_stretch_ratio = 3.0 if row.get_child_count() == 0 else 1.0
			cell.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if row.get_child_count() == 0 else HORIZONTAL_ALIGNMENT_RIGHT
			cell.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			cell.add_theme_color_override("font_color", INK)
			cell.add_theme_font_size_override("font_size", 20 if index == score_history.size() - 1 else 18)
			row.add_child(cell)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		pause_run()

func _unhandled_input(event: InputEvent) -> void:
	if stage != "run" and stage != "entry":
		return
	if event is InputEventScreenTouch:
		handle_run_pointer(event.index, event.position, event.pressed)
	elif event is InputEventScreenDrag and event.index == joystick:
		knob = event.position - joystick_center()
	elif OS.has_feature("android") and event.device != InputEvent.DEVICE_ID_EMULATION and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		handle_run_pointer(1000, event.position, event.pressed)
	elif OS.has_feature("android") and event is InputEventMouseMotion and joystick == 1000:
		knob = event.position - joystick_center()
	elif event is InputEventKey and stage == "run" and event.pressed and not event.echo:
		if event.physical_keycode in [KEY_W, KEY_UP, KEY_SPACE] or event.keycode in [KEY_W, KEY_UP, KEY_SPACE]:
			jump_pressed = true

func handle_run_pointer(index: int, point: Vector2, pressed: bool) -> void:
	if pressed:
		if point.distance_to(joystick_center()) < 72.0:
			if joystick < 0:
				joystick = index
				knob = point - joystick_center()
		elif jump_touch < 0:
			jump_touch = index
			jump_pressed = stage == "run"
	else:
		if index == joystick:
			joystick = -1
			knob = Vector2.ZERO
		if index == jump_touch:
			jump_touch = -1

func run_key_held(key: Key) -> bool:
	return Input.is_physical_key_pressed(key) or Input.is_key_pressed(key)

func jump_held() -> bool:
	return jump_touch >= 0 or run_key_held(KEY_W) or run_key_held(KEY_UP) or run_key_held(KEY_SPACE)

func direction() -> float:
	if joystick >= 0:
		return clampf(knob.x / 40.0, -1.0, 1.0)
	var left := run_key_held(KEY_A) or run_key_held(KEY_LEFT)
	var right := run_key_held(KEY_D) or run_key_held(KEY_RIGHT)
	return float(int(right) - int(left))

func _physics_process(dt: float) -> void:
	elapsed += dt
	var escape := Input.is_physical_key_pressed(KEY_ESCAPE)
	if escape and not escape_down:
		pause_run()
	escape_down = escape
	if stage == "entry":
		intro += dt
		hero.x = lerpf(30.0, play_area.x / 3.0, minf(intro / 2.0, 1.0))
		if intro >= 2.0:
			stage = "run"
			was_jump = jump_held()
	elif stage == "run":
		tick_run(dt)
	elif stage == "impact":
		tick_hit(dt)
		if hit_time >= CapybaraRig.HIT_TIME:
			finish()
	if stage in ["entry", "run"]:
		tick_dust(dt)
	queue_redraw()

func speed_for(seconds: float, companions: int = 0) -> float:
	var herd_bonus := 0.0
	if companions >= MAX_HERD_SPEED_TIER:
		herd_bonus = 0.24
	elif companions >= 16:
		herd_bonus = 0.16
	elif companions >= 6:
		herd_bonus = 0.08
	return BASE_SPEED * pow(1.025, mini(int(seconds / SECTION), MAX_SPEED_STEPS)) * (1.0 + herd_bonus)

func hazard_interval(seconds: float) -> Vector2:
	var progress := clampf(floorf(seconds / SECTION) / (MAX_SPEED_STEPS - 1), 0.0, 1.0)
	return Vector2(2.0, 2.7).lerp(Vector2(1.3, 1.85), progress)

func tick_dust(dt: float) -> void:
	# Puff coordinates are independent of the player after emission. Z stores age.
	var scroll := run_speed(largest_pack) * 0.34 * dt
	for i in range(dust_puffs.size() - 1, -1, -1):
		var puff := dust_puffs[i]
		puff.z += dt
		if puff.z >= DUST_LIFETIME:
			dust_puffs.remove_at(i)
		else:
			dust_puffs[i] = puff - Vector3(scroll, 20.0 * dt, 0.0)
	if airborne or recoil > 0.0:
		dust_cooldown = 0.0
		return
	dust_cooldown -= dt
	if dust_cooldown <= 0.0:
		dust_puffs.append(Vector3(hero.x - 36.0, hero.y - 5.0, 0.0))
		dust_cooldown += DUST_INTERVAL

func show_province_sign() -> void:
	province_sign = load("res://scenery/signs/%s.png" % StageScenery.KEYS[province])
	sign_time = 3.5

func tick_run(dt: float) -> void:
	active += dt
	var step := minf(run_speed(largest_pack) * dt, PROVINCE_DISTANCE - region_distance)
	score += step * 1000.0 / BASE_SPEED * (1.0 + pack * 0.1)
	travel += step
	invulnerable = maxf(0.0, invulnerable - dt)
	sign_time = maxf(0.0, sign_time - dt)
	var previous_x := hero.x
	var previous_y := hero.y
	tick_hit(dt)
	landing_time = minf(CapybaraRig.LAND_TIME, landing_time + dt)
	var held := jump_held()
	var jumped := false
	if recoil <= 0.0:
		var lateral := direction()
		var movement_step := step if lateral < 0.0 else MOVE_SPEED * dt
		hero.x = clampf(hero.x + lateral * movement_step, 25.0, play_area.x * 2.0 / 3.0)
		if (held or jump_pressed) and not was_jump and not airborne:
			airborne = true
			vertical = -sqrt(2.0 * JUMP_GRAVITY * maxf(0.0, hero.y - jump_apex))
			jumped = true
			jump_bonus_available = true
			play_sound(&"jump")
	was_jump = held
	jump_pressed = false
	if airborne:
		if not held:
			vertical = maxf(vertical, -JUMP_RELEASE_SPEED)
		var gravity := JUMP_GRAVITY if vertical < 0.0 else FALL_GRAVITY
		hero.y += (vertical + 0.5 * gravity * dt) * dt
		vertical += gravity * dt
		if hero.y < jump_apex:
			hero.y = jump_apex
			vertical = maxf(0.0, vertical)
	if active >= spawn_at:
		var spawned := spawn_hazard()
		var interval := hazard_interval(region_step * SECTION)
		spawn_at = active + (randf_range(interval.x, interval.y) if spawned else SPAWN_RETRY)
	if active >= next_pickup:
		var spawned := try_spawn({"x": play_area.x + 75.0, "type": 0, "region": province, "coat": randi_range(0, 2)})
		next_pickup = active + (randf_range(5.0, 8.0) if spawned else SPAWN_RETRY)
	var impact := false
	var step_impact := false
	var floor_y := ground
	var close_clearance: Dictionary = {}
	for kind in [0, 1]:
		for i in range(objects.size() - 1, -1, -1):
			var object := objects[i]
			var type := int(object.type)
			if (type == 0) != (kind == 0):
				continue
			var old_x := float(object.x)
			var object_step := step
			if object.has("animal"):
				var closing_speed := run_speed(largest_pack) + RegionalFauna.walk_speed(object.animal)
				closing_speed += (hero.x - previous_x) / dt
				object_step += RegionalFauna.advance_animal(object, dt, old_x - hero.x,
					closing_speed, fauna_clearance(object, step))
			object.x = old_x - object_step
			if object.x < -440.0:
				objects.remove_at(i)
				continue
			if jump_bonus_available and airborne and type in [1, 2, 3] and not object.get("jump_rewarded", false):
				if is_close_jump(object, object_step, previous_x):
					close_clearance = object
			if type == 2:
				var top := float(object.top)
				var width := float(object.width)
				var before := previous_x - old_x
				var after := hero.x - float(object.x)
				if after >= 0.0 and after <= width and previous_y <= top and hero.y >= top:
					# Test the top at the instant the feet reach it, while the mound scrolls.
					var at_top := after
					if hero.y > previous_y:
						at_top = lerpf(before, after, (top - previous_y) / (hero.y - previous_y))
					if at_top >= 0.0 and at_top <= width:
						floor_y = minf(floor_y, top)
				var entering_left := before < 0.0 and after >= 0.0
				var entering_right := before > width and after <= width
				if entering_left or entering_right:
					var edge := 0.0 if entering_left else width
					var at_edge := (edge - before) / (after - before)
					if lerpf(previous_y, hero.y, at_edge) <= top + 4.0:
						continue
					impact = true
					step_impact = true
			elif type == 3:
				var span := spawn_span(object)
				if not object.get("crossed", false) and hero.x >= span.x and hero.x <= span.y and hero.y >= ground - 2.0:
					object.crossed = true
					impact = true
			elif type == 0 and absf(object.x - hero.x) < 25.0 and absf(ground_at(object.x) - hero.y) < 43.0:
				objects.remove_at(i)
				pack += 1
				if pack <= PUP_ROWS * PUPS_PER_ROW:
					pup_coats.resize(pack)
					pup_coats[pack - 1] = int(object.get("coat", 0))
				largest_pack = maxi(largest_pack, pack)
				play_sound(&"pickup")
			elif type == 1 and ground_hazard_hits_player(object, old_x, previous_x):
				objects.remove_at(i)
				impact = true
			elif type == RegionalFauna.CONDOR_KIND and condor_hits_player(object, old_x, previous_x):
				objects.remove_at(i)
				impact = true
	if jumped:
		score += JUMP_POINTS
		jump_speed_bonus = minf(MAX_JUMP_SPEED_BONUS, jump_speed_bonus + JUMP_SPEED_STEP)
	if impact:
		jump_bonus_available = false
	elif not close_clearance.is_empty():
		score += CLOSE_JUMP_POINTS
		close_clearance["jump_rewarded"] = true
		jump_bonus_available = false
	if impact and invulnerable <= 0.0:
		play_sound(&"hit")
		dust_puffs.clear()
		dust_cooldown = 0.0
		hit_time = 0.0
		recoil = CapybaraRig.HIT_TIME
		step_recoil = step_impact and pack > 0
		landing_time = CapybaraRig.LAND_TIME
		if pack == 0:
			stage = "impact"
			return
		pack = 0
		pup_coats.clear()
		invulnerable = 2.0 + recoil
	if not airborne and hero.y < floor_y:
		# Keep the current height when the platform scrolls out from under the player.
		airborne = true
		vertical = 0.0
	elif not airborne or hero.y >= floor_y:
		if airborne and vertical >= 0.0:
			landing_time = 0.0
		hero.y = floor_y
		airborne = false
		vertical = 0.0
		jump_bonus_available = false
	if step > 0.0:
		pup_trail.append(Vector3(travel, hero.y - ground, vertical))
		while pup_trail.size() > 1 and pup_trail[1].x < travel - PUP_TRAIL_DISTANCE:
			pup_trail.pop_front()
	update_route_progress(step)
	if stage == "run":
		update_hud_numbers()

func run_speed(companions: int, provinces_ahead: int = 0) -> float:
	return speed_for((region_step + provinces_ahead) * SECTION, companions) * (1.0 + jump_speed_bonus)

func update_route_progress(distance: float) -> void:
	var previous := region_distance
	region_distance += distance
	var next := region_step + 1
	if region_distance >= PROVINCE_DISTANCE:
		if next == route.size():
			complete_run()
			return
		region_distance = 0.0
		outgoing_province = province
		region_step = next
		province = route[region_step]
		next_condor = active + 7.0
		show_province_sign()
	elif next < route.size() and previous < PROVINCE_DISTANCE - 800.0 and region_distance >= PROVINCE_DISTANCE - 800.0:
		scenery.prefetch(route[next], play_area.x)

func is_close_jump(object: Dictionary, scroll_step: float, previous_x: float) -> bool:
	var span := spawn_span(object)
	var platform: bool = object.type == 2
	var edge := span.x if platform else span.y
	if previous_x > edge + scroll_step or hero.x < edge:
		return false
	var obstacle_top := float(object.top) if platform else ground_at(object.x) - RegionalFauna.animal_lift(object) - float(object.get("height", 52.0))
	if object.type == 3:
		obstacle_top = ground - 2.0
	var clearance := obstacle_top - hero.y
	return clearance >= 0.0 and clearance <= CLOSE_JUMP_HEIGHT

func ground_hazard_hits_player(object: Dictionary, old_x: float, previous_x: float) -> bool:
	var width := float(object.get("width", 56.0)) * 0.5
	var foot_y := ground_at(object.x)
	var animal := object.has("animal")
	if animal:
		foot_y -= RegionalFauna.animal_lift(object)
		if RegionalFauna.leap_progress(object) >= 0.0:
			width *= 0.86
	var relative := float(object.x) - hero.x
	var previous := old_x - previous_x
	return minf(relative, previous) < width and maxf(relative, previous) > -width \
		and hero.y > foot_y - float(object.get("height", 52.0)) \
		and (not animal or hero.y - 46.0 < foot_y)

func fauna_clearance(animal: Dictionary, scroll_step: float) -> Vector2:
	var clearance := Vector2(INF, INF)
	var animal_edge := spawn_span(animal).x
	var margin := (run_speed(largest_pack) + MOVE_SPEED) * FAUNA_APPROACH_CLEARANCE
	for object in objects:
		if float(object.x) >= float(animal.x):
			continue
		var gap := animal_edge - spawn_span(object).y
		var separation := PICKUP_CLEARANCE if object.type == 0 else margin
		clearance.x = minf(clearance.x, maxf(0.0, gap - separation))
		# An object processed earlier may already have moved by the shared scroll.
		clearance.y = minf(clearance.y, maxf(0.0, gap - scroll_step))
	return clearance

func condor_hits_player(object: Dictionary, old_x: float, previous_x: float) -> bool:
	var altitude := RegionalFauna.condor_y(ground, active - float(object.spawn_time))
	var relative := float(object.x) - hero.x
	var previous := old_x - previous_x
	# Sweep the horizontal overlap while using the torso, leaving the wing tips forgiving.
	return minf(relative, previous) < 66.0 and maxf(relative, previous) > -66.0 \
		and hero.y > altitude - 19.0 and hero.y - 47.0 < altitude + 22.0

func tick_hit(dt: float) -> void:
	if recoil <= 0.0:
		return
	recoil = maxf(0.0, recoil - dt)
	hit_time = CapybaraRig.HIT_TIME - recoil
	if step_recoil:
		hero.x = move_toward(hero.x, 28.0 if recoil > 0.24 else play_area.x / 3.0, 825.0 * dt)
	elif hit_time < 0.28:
		hero.x = maxf(25.0, hero.x - 145.0 * dt)

func ground_at(x: float) -> float:
	var floor_y := ground
	for object in objects:
		if int(object.type) == 2:
			if x >= float(object.x) and x <= float(object.x) + float(object.width):
				floor_y = minf(floor_y, float(object.top))
	return floor_y

func pup_pose_at(distance: float) -> Vector3:
	if pup_trail.is_empty() or distance < pup_trail[0].x:
		return Vector3.ZERO
	for index in range(pup_trail.size() - 2, -1, -1):
		var earlier := pup_trail[index]
		if earlier.x <= distance:
			var later := pup_trail[index + 1]
			return earlier.lerp(later, inverse_lerp(earlier.x, later.x, distance))
	return pup_trail.back()

func spawn_hazard() -> bool:
	# Allow for a herd tier or province change while the hazard approaches.
	var approach_speed := run_speed(MAX_HERD_SPEED_TIER, 1) + MOVE_SPEED
	var x := maxf(play_area.x + 66.0, play_area.x * 2.0 / 3.0 + 65.0 + approach_speed * 1.35)
	if active >= next_condor and REGIONS[province] in RegionalFauna.CONDOR_PROVINCES:
		if not try_spawn(RegionalFauna.make_condor(x, active)):
			return false
		next_condor = active + randf_range(CONDOR_INTERVAL.x, CONDOR_INTERVAL.y)
		return true
	var fauna: Array = RegionalFauna.BY_PROVINCE.get(REGIONS[province], [])
	if not fauna.is_empty() and randf() < FAUNA_CHANCE:
		var species: StringName = fauna.pick_random()
		var extra_approach := RegionalFauna.walk_speed(species) * 1.35
		return try_spawn(RegionalFauna.make_hazard(species, x + extra_approach))
	var choices := GENERAL_HAZARDS.duplicate()
	if province in RIVER_REGIONS:
		choices.append_array(RIVER_HAZARDS)
	elif province == URBAN_REGION:
		choices.append_array(URBAN_HAZARDS)
	var sprite: StringName = choices.pick_random()
	if province in MOUNTAINS and randf() < 0.55:
		sprite = &"mound"
	return try_spawn(make_terrain_hazard(sprite, x))

func make_terrain_hazard(sprite: StringName, x: float) -> Dictionary:
	if sprite == &"mound":
		var height := randf_range(45.0, 105.0) if province in MOUNTAINS else randf_range(33.0, 50.0)
		return {"x": x, "type": 2, "sprite": sprite, "top": ground - height * 1.15,
			"width": randf_range(105.0, 170.0) * 1.12}
	var texture: Texture2D = HAZARD_TEXTURES[sprite]
	var size := texture.get_size() * (0.30 if sprite == &"stream" else 0.312)
	var type := 3 if sprite == &"stream" else 1
	return {"x": x, "type": type, "sprite": sprite, "width": size.x, "height": size.y}

func try_spawn(candidate: Dictionary) -> bool:
	var span := spawn_span(candidate)
	for object in objects:
		var pickup_pair: bool = (candidate.type == 0) != (object.type == 0)
		var condor_pair: bool = candidate.type == RegionalFauna.CONDOR_KIND or object.type == RegionalFauna.CONDOR_KIND
		var moving_pair := condor_pair or candidate.has("animal") or object.has("animal")
		if not pickup_pair and not moving_pair:
			continue
		var other := spawn_span(object)
		var clearance := PICKUP_CLEARANCE
		if not pickup_pair:
			var max_speed := speed_for((region_step + 1) * SECTION, MAX_HERD_SPEED_TIER) * (1.0 + MAX_JUMP_SPEED_BONUS)
			clearance = (max_speed + MOVE_SPEED) * (CONDOR_APPROACH_CLEARANCE if condor_pair else FAUNA_APPROACH_CLEARANCE)
		if span.x < other.y + clearance and span.y > other.x - clearance:
			return false
	objects.append(candidate)
	return true

func spawn_span(object: Dictionary) -> Vector2:
	var x := float(object.x)
	if object.type == 2:
		return Vector2(x, x + float(object.width))
	var half_width := 25.0 if object.type == 0 else float(object.get("width", 60.0)) * 0.5
	return Vector2(x - half_width, x + half_width)

func update_audio_levels() -> void:
	music.volume_db = -80.0 if music_muted or music_level <= 0.0 else linear_to_db(music_level * 0.27)
	menu_music.volume_db = music.volume_db
	var effect_volume := -80.0 if effects_muted or effects_level <= 0.0 else linear_to_db(effects_level * 0.55)
	for player in sound_players.values():
		player.volume_db = effect_volume

func play_sound(effect: StringName) -> void:
	if effects_muted or effects_level <= 0.0:
		return
	var player: AudioStreamPlayer = sound_players[effect]
	player.play()

func _draw() -> void:
	var running := stage in ["entry", "run", "pause", "impact", "end", "victory"]
	var screen := Rect2(Vector2.ZERO, play_area)
	var distance := travel if running else elapsed * 9.0
	if stage == "profile":
		distance = 0.0
	var scenery_region := province if running else 4
	if stage == "profile":
		scenery_region = REGIONS.find("Santa Fe")
	var section_time := region_distance / PROVINCE_DISTANCE * SECTION if running else 0.0
	if stage == "victory":
		section_time += StageScenery.TRANSITION_TIME
	var previous := outgoing_province if running else -1
	scenery.show_region(scenery_region, previous, play_area, ground, section_time, SECTION, distance)
	if not running:
		draw_rect(screen, Color(0.06, 0.09, 0.08, 0.12 if stage == "profile" else (0.43 if stage == "menu" else 0.72)))
		if stage == "intro":
			draw_intro()
			return
		if stage != "settings" and stage != "profile":
			draw_capy(panel.position + Vector2(602, 382), 4.0, profiles[selected], elapsed)
		return
	for object in objects:
		var x := float(object.x)
		var span := spawn_span(object)
		if span.x > play_area.x and object.type != 0 and stage == "run":
			var notice := Vector2(safe_area.end.x - 28.0, float(object.get("top", ground)) - 27.0)
			if object.type == RegionalFauna.CONDOR_KIND:
				notice.y = RegionalFauna.condor_y(ground, active - float(object.spawn_time))
			draw_circle(notice, 18, Color("f4b657"))
			draw_string(ThemeDB.fallback_font, notice + Vector2(-11, 7), "!", HORIZONTAL_ALIGNMENT_CENTER, 22, 21, INK)
			continue
		if span.y < 0.0 or span.x > play_area.x:
			continue
		var y := ground_at(x)
		match int(object.type):
			0:
				draw_circle(Vector2(x, y - 22), 25, Color(1.0, 0.84, 0.39, 0.33))
				draw_capy(Vector2(x, y), 0.61, {"coat": int(object.get("coat", 0))}, active)
			1:
				var height := float(object.get("height", 42.0))
				var bounds := Rect2(span.x, y - height, span.y - span.x, height)
				if object.has("animal"):
					fauna_motion.render(self, object, Vector2(x, y))
					if RegionalFauna.is_winding_up(object):
						var alert := Vector2(x, y - height - 13.0)
						draw_circle(alert, 11.0, Color("f4b657"), true, -1.0, true)
						draw_string(ThemeDB.fallback_font, alert + Vector2(-4, 6), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, INK)
				else:
					draw_texture_rect(HAZARD_TEXTURES[object.get("sprite", &"crate")], bounds, false)
			2:
				var top := float(object.top)
				draw_texture_rect(HAZARD_TEXTURES[&"mound"], Rect2(x, top, float(object.width), ground - top), false)
			3:
				var height := float(object.height)
				draw_texture_rect(HAZARD_TEXTURES[&"stream"], Rect2(span.x, ground - height * 0.3, span.y - span.x, height), false)
			RegionalFauna.CONDOR_KIND:
				var flight_time := active - float(object.spawn_time)
				var center := Vector2(x, RegionalFauna.condor_y(ground, flight_time))
				var bounds := Rect2(center - RegionalFauna.CONDOR_SIZE * 0.5, RegionalFauna.CONDOR_SIZE)
				fauna_motion.render_condor(self, bounds, flight_time)
	draw_dust()
	for row in range(PUP_ROWS - 1, -1, -1):
		var count := clampi(pack - row * PUPS_PER_ROW, 0, PUPS_PER_ROW)
		for i in count:
			var offset := PUP_TAIL_OFFSET + i * PUP_GAP + row * PUP_ROW_OFFSET
			var x := hero.x - offset
			var floor_y := ground_at(x)
			var sample := pup_pose_at(travel - offset)
			var feet := Vector2(x, minf(floor_y, ground + sample.y))
			var motion := CapybaraRig.Motion.RUN
			if feet.y < floor_y - 0.5:
				motion = CapybaraRig.Motion.JUMP if sample.z < 0.0 else CapybaraRig.Motion.FALL
			var index := row * PUPS_PER_ROW + i
			var coat := pup_coats[index] if index < pup_coats.size() else 0
			capybara.render(self, feet, 0.33 + row * 0.055, {"coat": coat},
				motion, active - i * 0.045 - row * 0.02, sample.z)
	if recoil > 0.0 or invulnerable <= 0.0 or int(active * 12.0) % 2 == 0:
		var motion := CapybaraRig.Motion.RUN
		var gait_time := (travel + intro * BASE_SPEED) / BASE_SPEED
		var pose_time := gait_time
		if recoil > 0.0:
			motion = CapybaraRig.Motion.HIT
			pose_time = hit_time
		elif airborne:
			motion = CapybaraRig.Motion.JUMP if vertical < 0.0 else CapybaraRig.Motion.FALL
		elif landing_time < CapybaraRig.LAND_TIME:
			motion = CapybaraRig.Motion.LAND
			pose_time = landing_time
		capybara.render(self, hero, 0.53, profiles[selected], motion, pose_time, vertical, gait_time)
	if sign_time > 0.0 and stage in ["entry", "run"]:
		var sign_opacity := smoothstep(0.0, 0.45, minf(sign_time, 3.5 - sign_time))
		var sign_width := minf(360.0, safe_area.size.x * 0.44)
		var sign_height := sign_width * province_sign.get_height() / float(province_sign.get_width())
		var sign_origin := Vector2(safe_area.get_center().x - sign_width * 0.5, safe_area.position.y + 76.0)
		draw_texture_rect(province_sign, Rect2(sign_origin, Vector2(sign_width, sign_height)),
			false, Color(Color.WHITE, sign_opacity))
	if OS.has_feature("android") and stage in ["entry", "run"]:
		var center := joystick_center()
		draw_circle(center, 55, Color(0.17, 0.22, 0.17, 0.72), true, -1.0, true)
		draw_circle(center + Vector2(clampf(knob.x, -35, 35), 0), 20, Color(PAPER, 0.7))
		draw_string(ThemeDB.fallback_font, center + Vector2(-46, 7), "‹", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, PAPER)
		draw_string(ThemeDB.fallback_font, center + Vector2(32, 7), "›", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, PAPER)
		var jump_center := safe_area.end - TOUCH_CONTROL_INSET
		draw_circle(jump_center, 51, Color(0.39, 0.20, 0.12, 0.85), true, -1.0, true)
		draw_string(ThemeDB.fallback_font, jump_center + Vector2(-45, 7), "Saltar", HORIZONTAL_ALIGNMENT_CENTER, 90, 22, PAPER)
	if stage in ["pause", "end", "victory"]:
		draw_rect(screen, Color(0.06, 0.09, 0.08, 0.76))
	if stage in ["end", "victory"]:
		draw_style_box(intro_card, Rect2(panel.position + Vector2(117, 62), Vector2(566, 430)))

func draw_intro() -> void:
	var top := panel.position + Vector2(142, 140)
	draw_style_box(intro_card, Rect2(top, Vector2(516, 287)))
	draw_line(top + Vector2(30, 145), top + Vector2(486, 145), Color("d4bc94"), 2, true)
	match intro_step:
		0:
			var points := PackedVector2Array([top + Vector2(118, 112), top + Vector2(208, 58),
				top + Vector2(296, 91), top + Vector2(392, 43)])
			draw_polyline(points, Color("9b6948"), 4.0, true)
			for point in points:
				draw_circle(point, 7.0, Color("cc8d4c"), true, -1.0, true)
			draw_capy(top + Vector2(216, 119), 1.02, fresh(), 0.0)
		1:
			draw_texture_rect(HAZARD_TEXTURES[&"rock"], Rect2(top + Vector2(300, 82), Vector2(79, 59)), false)
			draw_texture_rect(RegionalFauna.SPECIES[&"vizcacha"][0],
				Rect2(top + Vector2(131, 92), Vector2(70, 49)), false)
			capybara.render(self, top + Vector2(246, 106), 0.77, fresh(), CapybaraRig.Motion.JUMP, 0.0, -380.0)
		2:
			draw_circle(top + Vector2(323, 92), 39, Color("edc16d"), true, -1.0, true)
			draw_capy(top + Vector2(323, 112), 0.78, fresh(), 0.0)
			draw_capy(top + Vector2(201, 135), 1.58, fresh(), 0.0)

func draw_dust() -> void:
	var top_speed := speed_for(SECTION * MAX_SPEED_STEPS, MAX_HERD_SPEED_TIER) * (1.0 + MAX_JUMP_SPEED_BONUS)
	var intensity := inverse_lerp(BASE_SPEED, top_speed, run_speed(largest_pack))
	for puff in dust_puffs:
		var progress := puff.z / DUST_LIFETIME
		var radius := lerpf(3.2, 6.8, intensity) * lerpf(0.7, 1.45, progress)
		var opacity := lerpf(0.38, 0.76, intensity) * (1.0 - progress)
		var tint := Color("efd1a2")
		tint.a = opacity
		var center := Vector2(puff.x, puff.y)
		draw_circle(center, radius, tint, true, -1.0, true)
		draw_circle(center + Vector2(radius * 0.7, radius * 0.38), radius * 0.62, tint, true, -1.0, true)
		draw_circle(center + Vector2(-radius * 0.68, radius * 0.2), radius * 0.5, tint, true, -1.0, true)

func draw_capy(p: Vector2, scale_factor: float, costume: Dictionary, phase: float) -> void:
	var motion := CapybaraRig.Motion.IDLE if scale_factor > 1.0 else CapybaraRig.Motion.RUN
	capybara.render(self, p, scale_factor * 0.53, costume, motion, phase)


func smoke() -> void:
	assert(stage == "menu")
	assert(menu_music.playing and (menu_music.stream as AudioStreamMP3).loop)
	var saved_profiles := profiles
	var saved_selected := selected
	profiles = [fresh(), fresh()]
	selected = 0
	var menu_playback := menu_music.get_stream_playback()
	play_from_menu()
	assert(menu_music.stream_paused)
	assert(stage == "intro" and intro_skip.get_global_rect().end.x <= safe_area.end.x)
	back_intro()
	assert(stage == "menu")
	assert(not profiles[0].tutorial_seen)
	assert(not menu_music.stream_paused and is_same(menu_music.get_stream_playback(), menu_playback))
	play_from_menu()
	advance_intro()
	assert(stage == "intro" and intro_step == 1)
	back_intro()
	assert(stage == "intro" and intro_step == 0)
	advance_intro()
	advance_intro()
	assert(stage == "intro" and intro_step == 2)
	advance_intro()
	assert(stage == "entry")
	assert(profiles[0].tutorial_seen and not profiles[1].tutorial_seen)
	show_menu()
	play_from_menu()
	assert(stage == "entry")
	show_menu()
	selected = 1
	play_from_menu()
	assert(stage == "intro")
	intro_skip.pressed.emit()
	assert(stage == "entry")
	assert(profiles[1].tutorial_seen)
	profiles = saved_profiles
	selected = saved_selected
	assert(StageScenery.KEYS.size() == REGIONS.size())
	for key in StageScenery.KEYS:
		assert(ResourceLoader.exists("res://scenery/signs/%s.png" % key))
	assert(StageScenery.GroundArt.BY_PROVINCE.size() == REGIONS.size())
	assert(is_zero_approx(StageScenery.offset_for(960.0, 0.0)))
	assert(is_equal_approx(StageScenery.offset_for(960.0, 1.0), StageScenery.PANORAMA_WIDTH - 960.0))
	assert(is_equal_approx(StageScenery.offset_for(960.0, 0.5) + 480.0, StageScenery.PANORAMA_WIDTH * 0.5))
	assert(StageScenery.camera_progress(SECTION, SECTION) < 1.0)
	assert(is_equal_approx(StageScenery.camera_progress(SECTION + StageScenery.TRANSITION_TIME, SECTION), 1.0))
	for region in REGIONS.size():
		for tile in StageScenery.TILE_COUNT:
			assert(ResourceLoader.exists(StageScenery.tile_path(region, tile)))
	for width in [800.0, 960.0, 1170.0]:
		scenery.show_region(19, 0, Vector2(width, 540), ground, 1.6, SECTION, 200.0)
		assert(is_equal_approx(scenery.blend, 0.5))
		var covered := 0.0
		var road_covered := 0.0
		for strip in scenery.strips:
			if strip.visible:
				if is_equal_approx(strip.position.y, ground):
					road_covered += strip.size.x
				else:
					covered += strip.size.x
		assert(is_equal_approx(covered, width))
		assert(is_equal_approx(road_covered, width))
		scenery.show_region(19, -1, Vector2(width, 540), ground, SECTION * 0.45, SECTION, 200.0)
		var edge := 0.0
		for strip in scenery.strips:
			if strip.visible:
				assert(is_equal_approx(strip.position.x, edge))
				edge += strip.size.x
		assert(is_equal_approx(edge, width))
	assert(scenery.get_tile(19, 3).get_size() == StageScenery.TEXTURE_SIZE)
	assert(RegionalFauna.BY_PROVINCE.size() == REGIONS.size() - 1)
	for region in REGIONS:
		if region == "CABA":
			assert(not RegionalFauna.BY_PROVINCE.has(region))
			continue
		for species in RegionalFauna.BY_PROVINCE[region]:
			var hazard := RegionalFauna.make_hazard(species, 500.0)
			assert(hazard.width > 0.0 and hazard.height < ground - jump_apex)
	assert(RegionalFauna.make_hazard(&"nandu", 0).height > RegionalFauna.make_hazard(&"choique", 0).height)
	assert(RegionalFauna.make_hazard(&"yaguarete", 0).width > RegionalFauna.make_hazard(&"tapir", 0).width)
	start_run()
	intro = 1.99
	_physics_process(0.02)
	assert(stage == "run")
	spawn_at = INF
	next_pickup = INF
	for held_frames in [1, 12, 90]:
		var highest_y := hero.y
		for frame in 90:
			jump_touch = 0 if frame < held_frames else -1
			tick_run(1.0 / 60.0)
			highest_y = minf(highest_y, hero.y)
		assert(not airborne and is_equal_approx(hero.y, ground))
		assert(highest_y >= jump_apex)
		match held_frames:
			1: assert(ground - highest_y >= 10.0 and ground - highest_y <= 30.0)
			12: assert(ground - highest_y > 100.0 and highest_y > jump_apex + 25.0)
			90: assert(highest_y <= jump_apex + 1.0)
	jump_touch = -1
	was_jump = false
	var step_top := ground - 104.0
	objects.append({"x": -50.0, "type": 2, "width": 600.0, "top": step_top, "region": province})
	hero.y = step_top
	var highest_from_step := step_top
	jump_touch = 0
	for frame in 75:
		tick_run(1.0 / 60.0)
		highest_from_step = minf(highest_from_step, hero.y)
	assert(highest_from_step >= jump_apex and highest_from_step <= jump_apex + 1.0)
	assert(not airborne and is_equal_approx(hero.y, step_top))
	jump_touch = -1
	was_jump = false
	objects.clear()
	objects.append({"x": hero.x - 89.0, "type": 2, "width": 90.0, "top": step_top})
	tick_run(1.0 / 60.0)
	assert(airborne and is_equal_approx(hero.y, step_top))
	var fall_frames := 0
	while airborne and fall_frames < 60:
		var previous_y := hero.y
		tick_run(1.0 / 60.0)
		assert(hero.y >= previous_y)
		fall_frames += 1
	assert(fall_frames >= 20 and fall_frames <= 32)
	assert(not airborne and is_equal_approx(hero.y, ground) and is_zero_approx(landing_time))
	objects.clear()
	# The leading edge can pass under the feet in the same frame as landing.
	objects.append({"x": hero.x + 0.5, "type": 2, "width": 90.0, "top": step_top})
	hero.y = step_top - 2.0
	airborne = true
	vertical = 540.0
	tick_run(1.0 / 60.0)
	assert(stage == "run" and not airborne and is_zero_approx(recoil))
	assert(is_equal_approx(hero.y, step_top))
	tick_run(1.0 / 60.0)
	assert(not airborne and is_equal_approx(hero.y, step_top))
	objects.clear()
	# Hitting the face from below must not snap the player onto the top.
	objects.append({"x": hero.x + 0.5, "type": 2, "width": 90.0, "top": step_top})
	hero.y = ground
	pack = 1
	tick_run(1.0 / 60.0)
	assert(stage == "run" and recoil > 0.0 and is_equal_approx(hero.y, ground))
	objects.clear()
	recoil = 0.0
	step_recoil = false
	invulnerable = 0.0
	assert(try_spawn({"x": 450.0, "type": 2, "width": 150.0, "top": 550.0}))
	assert(not try_spawn({"x": 690.0, "type": 0}))
	assert(try_spawn({"x": 740.0, "type": 0}))
	assert(not try_spawn({"x": 825.0, "type": 1}))
	assert(try_spawn({"x": 890.0, "type": 1}))
	objects.clear()
	assert(route.size() == 24)
	var distinct := {}
	for item in route:
		distinct[item] = true
	assert(distinct.size() == 24)
	assert(is_equal_approx(speed_for(75.0), 205.0))
	for entry in [[5, 200.0], [6, 216.0], [15, 216.0], [16, 232.0],
			[25, 232.0], [26, 248.0], [50, 248.0]]:
		assert(is_equal_approx(speed_for(0.0, entry[0]), entry[1]))
	assert(is_equal_approx(speed_for(75.0, 26), 205.0 * 1.24))
	assert(hazard_interval(0.0) == Vector2(2.0, 2.7))
	assert(hazard_interval(12.0 * SECTION).x < hazard_interval(SECTION).x)
	assert(hazard_interval(23.0 * SECTION).is_equal_approx(Vector2(1.3, 1.85)))
	active = 74.99
	tick_run(0.02)
	assert(region_step == 0)
	region_distance = PROVINCE_DISTANCE - 1.0
	tick_run(0.02)
	assert(region_step == 1)
	objects.clear()
	pack = 5
	objects.append({"x": hero.x, "type": 0, "region": province})
	tick_run(0.01)
	assert(pack == 6 and largest_pack == 6)
	var before_boost := travel
	tick_run(0.01)
	assert(is_equal_approx(travel - before_boost, run_speed(6) * 0.01))
	pack = 0
	tick_dust(DUST_INTERVAL)
	assert(not dust_puffs.is_empty())
	objects.append({"x": hero.x, "type": 0, "region": province})
	objects.append({"x": hero.x, "type": 1, "sprite": &"rock", "width": 55.0, "height": 43.0})
	tick_run(0.01)
	assert(stage == "run" and pack == 0 and invulnerable > 0.0)
	assert(largest_pack == 6)
	assert(recoil == CapybaraRig.HIT_TIME)
	tick_dust(DUST_INTERVAL)
	assert(dust_puffs.is_empty())
	var impact_x := hero.x
	var travel_before_recoil := travel
	tick_run(0.05)
	assert(hero.x < impact_x and hit_time > 0.0)
	assert(is_equal_approx(travel - travel_before_recoil, run_speed(6) * 0.05))
	recoil = 0.0
	airborne = true
	hero.y = ground_at(hero.x) - 1.0
	vertical = 180.0
	tick_run(0.02)
	assert(not airborne and is_zero_approx(landing_time))
	tick_dust(DUST_INTERVAL)
	assert(not dust_puffs.is_empty())
	tick_run(CapybaraRig.LAND_TIME)
	assert(is_equal_approx(landing_time, CapybaraRig.LAND_TIME))
	pause_run()
	var frozen := active
	_physics_process(0.05)
	assert(active == frozen)
	stage = "run"
	assert(is_equal_approx(speed_for(1800.0), speed_for(3600.0)))
	invulnerable = 0.0
	objects.clear()
	var stream := {"x": hero.x, "type": 3, "width": 78.0, "height": 18.0}
	objects.append(stream)
	airborne = true
	hero.y = ground - 35.0
	vertical = -100.0
	tick_run(0.01)
	assert(stage == "run" and not stream.has("crossed"))
	airborne = false
	hero.y = ground
	tick_run(0.01)
	assert(stage == "impact")
	_physics_process(CapybaraRig.HIT_TIME)
	assert(stage == "end")
	start_run()
	stage = "run"
	spawn_at = INF
	next_pickup = INF
	jump_touch = 0
	was_jump = false
	tick_run(0.01)
	assert(is_equal_approx(score, JUMP_POINTS + 10.0))
	assert(is_equal_approx(active, 0.01))
	assert(is_equal_approx(run_speed(0), BASE_SPEED * (1.0 + JUMP_SPEED_STEP)))
	var close_rock := {"x": hero.x - 27.0, "type": 1, "width": 56.0, "height": 43.0}
	objects.append(close_rock)
	hero.y = ground - 62.0
	vertical = 0.0
	var before_clearance := score
	tick_run(0.01)
	assert(is_equal_approx(score - before_clearance, CLOSE_JUMP_POINTS + 10.1))
	assert(close_rock.get("jump_rewarded", false) and not jump_bonus_available)
	jump_touch = -1
	airborne = false
	was_jump = false
	hero.y = ground
	objects.clear()
	var completed_route := route.duplicate()
	for index in completed_route.size():
		assert(stage == "run" and province == completed_route[index])
		region_distance = PROVINCE_DISTANCE - 1.0
		tick_run(0.01)
	assert(stage == "victory" and profiles[selected].glory and route == completed_route)
	show_profiles()
	show_settings()
	show_menu()
	menu_music.stop()
	for player in sound_players.values():
		player.stop()
	await get_tree().process_frame
	print("CapybaRUN smoke OK")
	get_tree().quit()

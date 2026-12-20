extends Control

signal back_requested
signal interacted
signal profile_selected(index: int)
signal profile_created
signal avatar_saved(index: int, costume: Dictionary)

const Rig := preload("res://player/capybara_rig.gd")
const ProfilePortrait := preload("res://player/profile_portrait.gd")
const CATEGORIES := {
	"Aspecto": ["coat", "detail", "hair", "face", "eyes"],
	"Cabeza": ["hat", "bow"],
	"Ropa": ["shirt", "bottom"],
	"Patas": ["shoes", "gloves"],
}
# Abre con las prendas del vestuario nuevo. Los perfiles conservan sus índices.
const TORSO_CARD_ORDER := [0, 4, 5, 6, 7, 2, 1, 3]
const PAPER := Color("#f8ebcb")
const INK := Color("#292318")
const GOLD := Color("#efb855")
const OLIVE := Color("#3b4330")
const DARK := Color("#252e20")
const HEADER_HEIGHT := 60.0
const FOOTER_HEIGHT := 66.0
const ANIMATION_TIME := 2.9

var profiles: Array
var choices: Dictionary
var selected := 0
var category := "Ropa"
var field := "shirt"
var drafts: Dictionary = {}
var history: Dictionary = {}
var draft: Dictionary
var touch_layout := false
var layout_size := Vector2.ZERO

var preview: Control
var animation_button: Button
var save_button: Button
var undo_button: Button
var scroll: ScrollContainer
var cards: Array[Button] = []
var rig := Rig.new()
var animation_time := -1.0
var idle_time := 0.0

static func profile_label(profile: Dictionary, index: int) -> String:
	var saved_name: String = profile.get("name", "")
	return saved_name if not saved_name.is_empty() else "Perfil %d" % (index + 1)

func open(saved_profiles: Array, index: int, avatar_choices: Dictionary) -> void:
	profiles = saved_profiles
	choices = avatar_choices
	mouse_filter = Control.MOUSE_FILTER_STOP
	switch_profile(index)

func arrange(area: Rect2, use_touch_layout: bool) -> void:
	position = area.position
	size = area.size
	if layout_size == area.size and touch_layout == use_touch_layout:
		return
	layout_size = area.size
	touch_layout = use_touch_layout
	_rebuild()

func switch_profile(index: int) -> void:
	selected = index
	if not drafts.has(selected):
		drafts[selected] = profiles[selected].duplicate()
		history[selected] = []
	draft = drafts[selected]
	if layout_size != Vector2.ZERO:
		_rebuild()

func _rebuild() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	queue_redraw()

	var margin := 14.0
	var footer_top := layout_size.y - FOOTER_HEIGHT
	var left_width := floorf(layout_size.x * (0.36 if touch_layout else 0.40))
	var right_x := left_width + margin
	var right_width := layout_size.x - right_x - margin

	_button(self, "‹", Rect2(margin, 8, 48, 44), func(): back_requested.emit(), false, 29)
	_label(self, "Personalizar", Rect2(margin + 61, 0, left_width - 65, HEADER_HEIGHT), 27)
	var profile_picker := MenuButton.new()
	profile_picker.text = profile_label(profiles[selected], selected) + "  ▾"
	profile_picker.tooltip_text = profile_label(profiles[selected], selected)
	profile_picker.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	profile_picker.flat = false
	profile_picker.position = Vector2(layout_size.x - margin - 164, 8)
	profile_picker.size = Vector2(164, 44)
	_style_button(profile_picker, false, 18)
	add_child(profile_picker)
	var badge := ProfilePortrait.new()
	badge.position = profile_picker.position - Vector2(52, 0)
	badge.size = Vector2(44, 44)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.appearance = profiles[selected].get("portrait", {})
	add_child(badge)
	var popup := profile_picker.get_popup()
	popup.add_theme_font_size_override("font_size", 19)
	popup.add_theme_constant_override("v_separation", 18 if touch_layout else 10)
	for index in profiles.size():
		popup.add_radio_check_item(profile_label(profiles[index], index), index)
		popup.set_item_checked(index, index == selected)
	popup.add_separator()
	popup.add_item("Nuevo perfil", profiles.size())
	popup.id_pressed.connect(func(index: int):
		interacted.emit()
		if index == profiles.size():
			profile_created.emit()
		else:
			switch_profile(index)
			profile_selected.emit(index)
	)

	preview = Control.new()
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.position = Vector2(margin, HEADER_HEIGHT)
	preview.size = Vector2(left_width - margin, footer_top - HEADER_HEIGHT - 53)
	preview.clip_contents = true
	add_child(preview)
	preview.draw.connect(_draw_preview)
	if draft.get("glory", false):
		var achievement := _label(self, "Coronado de Gloria", Rect2(
			margin, HEADER_HEIGHT + 8, left_width - margin * 2, 25
		), 15)
		achievement.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var animation_width := minf(left_width - margin * 2, 220)
	animation_button = _button(self, _animation_label(), Rect2(
		(left_width - animation_width) * 0.5, footer_top - 49, animation_width, 42
	), _toggle_animation, false, 16)

	var category_top := HEADER_HEIGHT + 13
	var tab_width := (right_width - 18) / CATEGORIES.size()
	var tab_index := 0
	for name in CATEGORIES:
		_button(self, name, Rect2(right_x + tab_index * (tab_width + 6), category_top, tab_width, 44),
			_select_category.bind(name), name == category, 17)
		tab_index += 1

	var fields: Array = CATEGORIES[category]
	var field_width := (right_width - (fields.size() - 1) * 5) / fields.size()
	var fields_top := category_top + 51
	for index in fields.size():
		var key: String = fields[index]
		var title: String = "Pollera" if key == "bottom" else choices[key][0]
		_button(self, title, Rect2(right_x + index * (field_width + 5), fields_top, field_width, 42),
			_select_field.bind(key), key == field, 14)

	_build_cards(Rect2(right_x, fields_top + 50, right_width, footer_top - fields_top - 59))
	undo_button = _button(self, "Deshacer", Rect2(margin, footer_top + 9, 145, 48), _undo)
	var save_width := minf(right_width, 285.0)
	save_button = _button(self, "Guardar avatar", Rect2(
		layout_size.x - margin - save_width, footer_top + 9, save_width, 48
	), _save, true)
	_update_selection()
	if touch_layout:
		var option_index := int(draft[field])
		var card_index := TORSO_CARD_ORDER.find(option_index) if field == "shirt" else option_index
		scroll.set_deferred("scroll_horizontal", maxi(0, card_index - 1) * int(cards[0].custom_minimum_size.x + 8))

func _build_cards(area: Rect2) -> void:
	cards.clear()
	var gutter := 37.0 if touch_layout else 0.0
	scroll = ScrollContainer.new()
	scroll.position = area.position + Vector2(gutter, 0)
	scroll.size = area.size - Vector2(gutter * 2, 0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER if touch_layout else ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED if touch_layout else ScrollContainer.SCROLL_MODE_AUTO
	scroll.scroll_deadzone = 10
	scroll.follow_focus = true
	add_child(scroll)
	var items: Container
	var card_size: Vector2
	if touch_layout:
		items = HBoxContainer.new()
		items.add_theme_constant_override("separation", 8)
		card_size = Vector2(floorf(scroll.size.x / 2.48), area.size.y)
	else:
		var grid := GridContainer.new()
		grid.columns = 3
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		items = grid
		card_size = Vector2(floorf((area.size.x - 32) / 3.0), maxf(100, floorf((area.size.y - 8) / 2.0)))
	scroll.add_child(items)

	var values: Array = choices[field]
	var key := field
	cards.resize(values.size() - 1)
	var order := TORSO_CARD_ORDER if key == "shirt" else range(cards.size())
	for index in order:
		var card := _button(items, "", Rect2(), _equip.bind(key, index))
		card.custom_minimum_size = card_size
		card.toggle_mode = true
		card.mouse_filter = Control.MOUSE_FILTER_PASS
		card.tooltip_text = values[index + 1]
		cards[index] = card

		var thumb := Control.new()
		thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		thumb.position = Vector2(9, 7)
		thumb.size = card_size - Vector2(18, 53)
		card.add_child(thumb)
		thumb.draw.connect(_draw_thumbnail.bind(thumb, key, index))

		var caption := _label(card, values[index + 1], Rect2(5, card_size.y - 44, card_size.x - 10, 42), 15)
		caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if touch_layout:
			caption.add_theme_font_size_override("font_size", 17)

	if touch_layout:
		var arrow_y := area.get_center().y - 23.0
		_button(self, "‹", Rect2(area.position.x, arrow_y, 33, 46), _scroll_cards.bind(-1), false, 25)
		_button(self, "›", Rect2(area.end.x - 33, arrow_y, 33, 46), _scroll_cards.bind(1), false, 25)

func _scroll_cards(direction: int) -> void:
	scroll.scroll_horizontal += direction * int(cards[0].custom_minimum_size.x + 8)

func _select_category(name: String) -> void:
	if category != name:
		category = name
		field = CATEGORIES[name][0]
		_rebuild()

func _select_field(key: String) -> void:
	if field != key:
		field = key
		_rebuild()

func _equip(key: String, index: int) -> void:
	if draft[key] != index:
		history[selected].append([key, draft[key]])
		draft[key] = index
	_update_selection()

func _undo() -> void:
	if not history[selected].is_empty():
		var change: Array = history[selected].pop_back()
		draft[change[0]] = change[1]
		_update_selection()

func _save() -> void:
	avatar_saved.emit(selected, draft.duplicate())
	history[selected].clear()
	_update_selection()

func _update_selection() -> void:
	for index in cards.size():
		cards[index].set_pressed_no_signal(index == int(draft[field]))
		(cards[index].get_child(0) as Control).queue_redraw()
	undo_button.disabled = history[selected].is_empty()
	save_button.disabled = draft == profiles[selected]
	preview.queue_redraw()

func _draw_thumbnail(thumb: Control, key: String, index: int) -> void:
	var center := thumb.size * 0.5
	if index == 0 and key in ["shirt", "bottom", "hat", "bow", "gloves", "shoes"]:
		thumb.draw_arc(center, minf(thumb.size.y * 0.27, 20), 0.0, TAU, 32, PAPER.darkened(0.22), 2, true)
		var half := Vector2.ONE * minf(thumb.size.y * 0.19, 14)
		thumb.draw_line(center - half, center + half, PAPER.darkened(0.22), 2, true)
	else:
		rig.render_option(thumb, center, thumb.size - Vector2(8, 3), key, index)
	if int(draft[key]) == index:
		var check := Vector2(thumb.size.x - 3, 8)
		thumb.draw_circle(check, 9, GOLD, true, -1, true)
		thumb.draw_polyline(PackedVector2Array([check + Vector2(-4, 0), check + Vector2(-1, 3), check + Vector2(4, -3)]), INK, 2, true)

func _process(delta: float) -> void:
	idle_time += delta
	if animation_time >= 0.0:
		animation_time += delta
		if animation_time >= ANIMATION_TIME:
			animation_time = -1.0
			animation_button.text = _animation_label()
	if is_instance_valid(preview):
		preview.queue_redraw()

func _toggle_animation() -> void:
	animation_time = 0.0 if animation_time < 0.0 else -1.0
	animation_button.text = _animation_label()

func _animation_label() -> String:
	return "Detener animación" if animation_time >= 0.0 else "▶  Probar animación"

func _draw_preview() -> void:
	var zoom := minf(preview.size.x / 165.0, preview.size.y / 155.0)
	var feet := Vector2(preview.size.x * 0.50, preview.size.y - 15)
	var motion := Rig.Motion.IDLE
	var time := idle_time
	var rise := 0.0
	var lift := 0.0
	if animation_time >= 0.0:
		time = animation_time
		motion = Rig.Motion.RUN
		if time >= 1.0 and time < 2.0:
			var progress := time - 1.0
			lift = sin(progress * PI) * zoom * 38.0
			rise = -720.0 * cos(progress * PI)
			motion = Rig.Motion.JUMP if rise <= 0.0 else Rig.Motion.FALL
		elif time >= 2.0 and time < 2.0 + Rig.LAND_TIME:
			time -= 2.0
			motion = Rig.Motion.LAND
	preview.draw_set_transform(feet, 0.0, Vector2(1.0, 0.16))
	preview.draw_circle(Vector2.ZERO, 49 * zoom, Color(0.12, 0.08, 0.04, 0.31), true, -1, true)
	rig.render(preview, feet - Vector2(0, lift), zoom, draft, motion, time, rise, animation_time)
	preview.draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	var header := Rect2(0, 0, layout_size.x, HEADER_HEIGHT)
	var footer := Rect2(0, layout_size.y - FOOTER_HEIGHT, layout_size.x, FOOTER_HEIGHT)
	var split := floorf(layout_size.x * (0.36 if touch_layout else 0.40))
	draw_rect(header, DARK)
	draw_rect(footer, DARK)
	draw_style_box(_box(Color("#293224ed"), Color("#707e56")), Rect2(
		split + 4, HEADER_HEIGHT + 4, layout_size.x - split - 8,
		maxf(0.0, layout_size.y - HEADER_HEIGHT - FOOTER_HEIGHT - 8)
	))

func _button(parent: Control, title: String, rect: Rect2, action: Callable,
		primary: bool = false, font_size: int = 18) -> Button:
	var button := Button.new()
	button.text = title
	button.position = rect.position
	button.size = rect.size
	_style_button(button, primary, font_size)
	parent.add_child(button)
	button.pressed.connect(func():
		interacted.emit()
		action.call()
	)
	return button

func _style_button(button: Button, primary: bool, font_size: int) -> void:
	var base := GOLD if primary else OLIVE
	var foreground := INK if primary else PAPER
	button.add_theme_font_size_override("font_size", font_size)
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var color := base
		var border := Color("#666e50")
		if state == "pressed" or state == "hover_pressed":
			border = GOLD
		elif state == "hover":
			color = base.lightened(0.10)
		elif state == "disabled":
			color = OLIVE.darkened(0.12)
		button.add_theme_stylebox_override(state, _box(color, border))
	var focus := _box(Color.TRANSPARENT, GOLD)
	focus.set_border_width_all(2)
	button.add_theme_stylebox_override("focus", focus)
	for name in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(name, foreground)
	button.add_theme_color_override("font_disabled_color", PAPER.darkened(0.28))

func _box(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_corner_radius_all(11)
	style.set_border_width_all(1)
	return style

func _label(parent: Control, title: String, rect: Rect2, font_size: int) -> Label:
	var label := Label.new()
	label.text = title
	label.position = rect.position
	label.size = rect.size
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", PAPER)
	parent.add_child(label)
	return label

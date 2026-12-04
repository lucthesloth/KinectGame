## Sorts energy sources onto clean and polluting sites by hand hold, over three phases.
extends Control

const MINIGAME_ID := &"salvar_e_descartar"
const GAME_BACKGROUND_COLOR := Color("e6edf2")
const TRASH_ICON := preload("res://assets/salvar_e_descartar/renewable_trash.png")
const WIND_ICON := preload("res://assets/salvar_e_descartar/renewable_wind.png")
const WIND_ENERGY_ICON := preload("res://assets/salvar_e_descartar/wind_energy.png")
const COAL_ICON := preload("res://assets/salvar_e_descartar/coal.png")
const PHASE_TWO_SUN_ICON := preload("res://assets/salvar_e_descartar/phase2_sun.png")
const PHASE_TWO_SOLAR_PANELS_ICON := preload("res://assets/salvar_e_descartar/phase2_solar_panels.png")
const PHASE_TWO_OIL_BARREL_ICON := preload("res://assets/salvar_e_descartar/phase2_oil_barrel.png")
const PHASE_TWO_OIL_PLATFORM_ICON := preload("res://assets/salvar_e_descartar/phase2_oil_platform.png")
const PHASE_THREE_WATER_ICON := preload("res://assets/salvar_e_descartar/phase3_water.png")
const PHASE_THREE_HYDRO_PLANT_ICON := preload("res://assets/salvar_e_descartar/phase3_hydro_plant.png")
const PHASE_THREE_NUCLEAR_ENERGY_ICON := preload("res://assets/salvar_e_descartar/phase3_nuclear_energy.png")
const PHASE_THREE_NUCLEAR_PLANT_ICON := preload("res://assets/salvar_e_descartar/phase3_nuclear_plant.png")
const ENERGY_ICON := preload("res://assets/salvar_e_descartar/energy_progress.png")
const WRONG_MARK_ICON := preload("res://assets/ui/theme/icons/gi_cross.png")
const RIGHT_MARK_ICON := preload("res://addons/utfpr_kinect/ui/theme/icons/gi_checkmark.png")
const PHASE_ONE := 1
const PHASE_COUNT := 3
const DESTINATION_PROP_COUNT := 3
const ICONS := "res://assets/ui/theme/icons/"
const UiIcons = preload("res://data/ui_icons.gd")
const HAND_ART := preload("res://addons/utfpr_kinect/assets/kenney/hand_open.svg")
const TEXT_KEYS := {
	"title": "ui.salvar_e_descartar.title",
	"tagline": "ui.salvar_e_descartar.tagline",
	"play": "ui.salvar_e_descartar.play",
	"settings": "ui.minigame.settings",
	"games": "ui.minigame.games",
	"pause": "ui.minigame.pause",
	"paused": "ui.minigame.paused",
	"continue": "ui.minigame.continue",
	"back": "ui.salvar_e_descartar.back",
	"restart": "ui.salvar_e_descartar.restart",
	"bad_energy": "ui.salvar_e_descartar.bad_energy",
	"good_energy": "ui.salvar_e_descartar.good_energy",
	"phase_of": "ui.salvar_e_descartar.phase_of",
	"overall_result": "ui.salvar_e_descartar.overall_result",
	"result": "ui.salvar_e_descartar.result",
	"perfect": "ui.salvar_e_descartar.result_perfect",
	"finished": "ui.salvar_e_descartar.result_finished",
	"phase_1_description": "ui.salvar_e_descartar.phase_1_description",
	"phase_2_description": "ui.salvar_e_descartar.phase_2_description",
	"phase_3_description": "ui.salvar_e_descartar.phase_3_description",
	"phase_1_hint": "ui.salvar_e_descartar.phase_1_hint",
	"phase_2_hint": "ui.salvar_e_descartar.phase_2_hint",
	"phase_3_hint": "ui.salvar_e_descartar.phase_3_hint",
	"phase_1_emphasis": "ui.salvar_e_descartar.phase_1_emphasis",
	"phase_2_emphasis": "ui.salvar_e_descartar.phase_2_emphasis",
	"phase_3_emphasis": "ui.salvar_e_descartar.phase_3_emphasis",
	"good_item_phase_1": "ui.salvar_e_descartar.good_item_phase_1",
	"bad_item_phase_1": "ui.salvar_e_descartar.bad_item_phase_1",
	"good_item_phase_2": "ui.salvar_e_descartar.good_item_phase_2",
	"bad_item_phase_2": "ui.salvar_e_descartar.bad_item_phase_2",
	"good_item_phase_3": "ui.salvar_e_descartar.good_item_phase_3",
	"bad_item_phase_3": "ui.salvar_e_descartar.bad_item_phase_3",
	"captured_instruction": "ui.salvar_e_descartar.captured_instruction",
	"retry_instruction": "ui.salvar_e_descartar.retry_instruction",
	"direction_up": "ui.salvar_e_descartar.direction_up",
	"direction_down": "ui.salvar_e_descartar.direction_down",
	"correct_feedback": "ui.salvar_e_descartar.correct_feedback",
	"error_feedback": "ui.salvar_e_descartar.error_feedback",
}
const TEXT_ON_DARK := Color("dce6f2")
const GRAB_HOLD_SECONDS := 1.25
const ENERGY_ITEM_COUNT := 6
const ENERGY_ITEM_SCALE := 1.5
const DESTINATION_ITEM_SIZE_RATIO := 1.15
const GOOD_ZONE_COLOR := Color("36b86a")
const ORB_BAD_GLOW := Color("ff8a2a")
const PAUSE_SIZE := 168.0

var _playing := false
var _energy_items: Array[Dictionary] = []
var _grabbed_item: Dictionary = {}
var _grab_candidate: Dictionary = {}
var _grab_hold := 0.0
var _correct_count := 0
var _error_count := 0
var _total_correct := 0
var _total_error := 0
var _current_phase := 1
var _phase_result_recorded := false
var _rng := RandomNumberGenerator.new()
var _hand := Vector2.ZERO
var _hand_available := false
var _dwell_button: Button
var _dwell_time := 0.0
var _dwell_blocked: Button
var _dwell_capture := true
var _dwell_age := 0.0
var _overlay: Control
var _overlay_orb: DwellMarker
var _discard_zone: PanelContainer
var _use_zone: PanelContainer
var _discard_zone_label: Label
var _use_zone_label: Label
var _stage_container: SubViewportContainer
var _stage_view: SubViewport
var _stage_camera: Camera3D
var _stage_props: Node3D
var _discard_props: Array[Node3D] = []
var _windmill_props: Array[Node3D] = []
var _classification_feedback: Array[Node3D] = []
var _discard_pair_slots: Array[Dictionary] = []
var _use_pair_slots: Array[Dictionary] = []
var _discard_result_count := 0
var _use_result_count := 0
var _discard_points: Array[Vector2] = []
var _windmill_points: Array[Vector2] = []
var _actors: Node3D
var _play_button: Button
var _settings_button: Button
var _pause_button: Button
var _paused := false
var _hint_label: RichTextLabel
var _hint_backing: Panel
var _feedback_tween: Tween
var _progress_row: VBoxContainer
var _progress_bar: ProgressBar
var _game_cursor: DwellMarker
var _result_overlay: Control


func _ready() -> void:
	SceneManager.use_readable_canvas(true)
	mouse_filter = Control.MOUSE_FILTER_PASS
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_rng.randomize()
	_build_stage()
	_build_destination_ui()
	_show_menu()
	LocalizationManager.locale_changed.connect(_on_locale_changed)
	resized.connect(_on_resized)
	_on_resized()


func _exit_tree() -> void:
	SceneManager.use_readable_canvas(false)
	UTFKctInputManager.set_game_in_progress(false)
	AudioManager.stop_instruction()


func _process(delta: float) -> void:
	_read_cursor()
	_update_item_rects()
	_update_dwell(delta)
	if _playing and not _paused and _hand_available:
		if not _grabbed_item.is_empty():
			var carried := _grabbed_item["visual"] as Node3D
			carried.position = _screen_to_world(_hand)
			_grabbed_item["normalized"] = Vector2(_hand.x / maxf(size.x, 1.0), _hand.y / maxf(size.y, 1.0))
			_update_item_rect(_grabbed_item)
			if _discard_zone.get_global_rect().has_point(_hand):
				_place_carried_item(not bool(_grabbed_item["good"]), false)
				return
			if _use_zone.get_global_rect().has_point(_hand):
				_place_carried_item(bool(_grabbed_item["good"]), true)
				return
		else:
			var hovered := _find_item_at(_hand)
			if hovered != _grab_candidate:
				_grab_candidate = hovered
				_grab_hold = 0.0
			if not _grab_candidate.is_empty():
				_grab_hold += delta
				if _grab_hold >= GRAB_HOLD_SECONDS:
					_grabbed_item = _grab_candidate
					_grab_candidate = {}
					_grab_hold = 0.0
					_on_item_grabbed(_grabbed_item)
	else:
		_grab_candidate = {}
		_grab_hold = 0.0
	if _game_cursor != null:
		_game_cursor.visible = _playing and not _paused and _hand_available
		_game_cursor.position = _hand - _game_cursor.size * 0.5
		_game_cursor.progress = 1.0 if not _grabbed_item.is_empty() else clampf(_grab_hold / GRAB_HOLD_SECONDS, 0.0, 1.0)
		_game_cursor.ink = Color("ffd447") if not _grabbed_item.is_empty() or not _grab_candidate.is_empty() else Color("57dfd2")
	queue_redraw()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE and _playing:
			_toggle_pause()


func _read_cursor() -> void:
	_hand_available = false
	if UTFKctInputManager.get_active_source() == &"mouse_keyboard":
		_hand = UTFKctHandCursor.to_screen(UTFKctInputManager.get_hand_cursor(&"right"), size)
		_hand_available = true
		return
	var hands: Array[StringName] = [&"right", &"left"]
	if UTFKctInputManager.is_together_active():
		hands = UTFKctInputManager.get_pointer_ids()
	# A hand resting at the side or in a no-touch area is skipped, so it never grabs or presses.
	for hand in hands:
		if UTFKctInputManager.is_hand_pointing(hand):
			_hand = UTFKctHandCursor.to_screen(UTFKctInputManager.get_hand_cursor(hand), size)
			_hand_available = true
			return


func _build_stage() -> void:
	_stage_container = SubViewportContainer.new()
	_stage_container.name = "FarmPhaseViewport"
	_stage_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	_stage_container.stretch = true
	_stage_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage_container)
	_stage_view = SubViewport.new()
	_stage_view.transparent_bg = true
	_stage_view.own_world_3d = true
	_stage_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_stage_container.add_child(_stage_view)
	var world := Node3D.new()
	_stage_view.add_child(world)
	_stage_props = Node3D.new()
	_stage_props.name = "Phase_%02d_Scenery" % PHASE_ONE
	world.add_child(_stage_props)
	_actors = Node3D.new()
	_actors.name = "DraggableEnergy"
	world.add_child(_actors)
	_stage_camera = Camera3D.new()
	_stage_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_stage_camera.keep_aspect = Camera3D.KEEP_WIDTH
	_stage_camera.size = 16.0
	_stage_camera.position = Vector3(0.0, 0.0, 20.0)
	world.add_child(_stage_camera)
	_stage_camera.make_current()
	var environment := WorldEnvironment.new()
	var environment_data := Environment.new()
	environment_data.background_mode = Environment.BG_COLOR
	environment_data.background_color = Color.TRANSPARENT
	environment_data.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment_data.ambient_light_color = Color("a7c9d0")
	environment_data.ambient_light_energy = 0.75
	environment.environment = environment_data
	world.add_child(environment)
	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-28.0, -24.0, 0.0)
	key_light.light_energy = 1.5
	world.add_child(key_light)
	var fill_light := DirectionalLight3D.new()
	fill_light.rotation_degrees = Vector3(20.0, 155.0, 0.0)
	fill_light.light_color = Color("64dacc")
	fill_light.light_energy = 0.45
	world.add_child(fill_light)
	_build_phase_one_destinations()


func _build_phase_one_destinations() -> void:
	for index in range(DESTINATION_PROP_COUNT):
		var trash := _make_icon_sprite(TRASH_ICON)
		trash.name = "DiscardHopper_%d" % index
		trash.position.z = -1.5
		_stage_props.add_child(trash)
		_discard_props.append(trash)
		var windmill := _make_icon_sprite(WIND_ICON)
		windmill.name = "WindmillDestination_%d" % index
		windmill.position.z = -1.5
		_stage_props.add_child(windmill)
		_windmill_props.append(windmill)
	_layout_phase_one_destinations()


func _make_icon_sprite(texture: Texture2D) -> Sprite3D:
	var sprite := Sprite3D.new()
	sprite.texture = texture
	sprite.pixel_size = 1.0 / 512.0
	sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	return sprite


func _good_object_icon(phase_number: int) -> Texture2D:
	if phase_number == 2:
		return PHASE_TWO_SUN_ICON
	if phase_number == 3:
		return PHASE_THREE_WATER_ICON
	return WIND_ENERGY_ICON


func _bad_object_icon(phase_number: int) -> Texture2D:
	if phase_number == 2:
		return PHASE_TWO_OIL_BARREL_ICON
	if phase_number == 3:
		return PHASE_THREE_NUCLEAR_ENERGY_ICON
	return COAL_ICON


func _good_area_icon(phase_number: int) -> Texture2D:
	if phase_number == 2:
		return PHASE_TWO_SOLAR_PANELS_ICON
	if phase_number == 3:
		return PHASE_THREE_HYDRO_PLANT_ICON
	return WIND_ICON


func _bad_area_icon(phase_number: int) -> Texture2D:
	if phase_number == 2:
		return PHASE_TWO_OIL_PLATFORM_ICON
	if phase_number == 3:
		return PHASE_THREE_NUCLEAR_PLANT_ICON
	return TRASH_ICON


func _apply_phase_destination_images(phase_number: int) -> void:
	for prop in _discard_props:
		var bad_sprite := prop as Sprite3D
		bad_sprite.texture = _bad_area_icon(phase_number)
	for prop in _windmill_props:
		var good_sprite := prop as Sprite3D
		good_sprite.texture = _good_area_icon(phase_number)
	_layout_phase_one_destinations()


func _clear_classification_feedback() -> void:
	for feedback_node in _classification_feedback:
		if is_instance_valid(feedback_node):
			feedback_node.queue_free()
	_classification_feedback.clear()
	_discard_result_count = 0
	_use_result_count = 0
	_discard_pair_slots.clear()
	_use_pair_slots.clear()
	for index in range(DESTINATION_PROP_COUNT):
		_discard_pair_slots.append({})
		_use_pair_slots.append({})
	_layout_phase_one_destinations()


func _show_classification_pair(item_visual: Node3D, to_use_area: bool, was_correct: bool) -> void:
	var props: Array[Node3D] = _windmill_props if to_use_area else _discard_props
	var points: Array[Vector2] = _windmill_points if to_use_area else _discard_points
	var pair_slots: Array[Dictionary] = _use_pair_slots if to_use_area else _discard_pair_slots
	var area_count := _use_result_count if to_use_area else _discard_result_count
	if to_use_area:
		_use_result_count += 1
	else:
		_discard_result_count += 1
	var slot_index := area_count % DESTINATION_PROP_COUNT
	var centre := _screen_to_world(points[slot_index] * size)
	if area_count >= DESTINATION_PROP_COUNT:
		var previous: Dictionary = pair_slots[slot_index]
		for key: String in ["item", "marker"]:
			var old_node := previous.get(key) as Node3D
			if old_node != null and is_instance_valid(old_node):
				_classification_feedback.erase(old_node)
				old_node.queue_free()
	var marker := _make_classification_marker(was_correct)
	_stage_props.add_child(marker)
	var pair := {
		"target": props[slot_index] as Sprite3D,
		"item": item_visual,
		"marker": marker,
	}
	_position_classification_pair(pair, centre)
	pair_slots[slot_index] = pair
	_classification_feedback.append(item_visual)
	_classification_feedback.append(marker)


func _make_classification_marker(was_correct: bool) -> Sprite3D:
	var marker := _make_icon_sprite(RIGHT_MARK_ICON if was_correct else WRONG_MARK_ICON)
	marker.modulate = Color("40d878") if was_correct else Color("ff4545")
	return marker


func _position_classification_pair(pair: Dictionary, centre: Vector3) -> void:
	var target_sprite := pair["target"] as Sprite3D
	var item_sprite := pair["item"] as Sprite3D
	var marker := pair["marker"] as Sprite3D
	var gap := 0.08
	var item_half_width := item_sprite.texture.get_size().x * item_sprite.pixel_size * item_sprite.scale.x * 0.5
	var target_half_width := target_sprite.texture.get_size().x * target_sprite.pixel_size * target_sprite.scale.x * 0.5
	var half_separation := (item_half_width + target_half_width + gap) * 0.5
	target_sprite.position = centre + Vector3(half_separation, 0.0, 1.0)
	item_sprite.position = centre + Vector3(-half_separation, 0.0, 1.1)
	marker.scale = Vector3.ONE * 0.8
	marker.position = centre + Vector3(0.0, 0.28, 1.3)


func _layout_phase_one_destinations() -> void:
	var band_height := _destination_band_height()
	var target_x_fractions := [0.34, 0.50, 0.64] if size.x < 900.0 else [0.32, 0.51, 0.70]
	var icon_half_height := _destination_icon_half_height(_current_phase)
	var good_y := minf(maxf(band_height * 0.72, 72.0 + icon_half_height + 8.0),
		band_height - icon_half_height - 8.0)
	_discard_points.clear()
	_windmill_points.clear()
	for x_fraction: float in target_x_fractions:
		_discard_points.append(Vector2(x_fraction, 1.0 - band_height * 0.5 / maxf(size.y, 1.0)))
		_windmill_points.append(Vector2(x_fraction, good_y / maxf(size.y, 1.0)))
	for index in range(_discard_props.size()):
		var trash := _discard_props[index]
		trash.position = _screen_to_world(_discard_points[index] * size)
		trash.position.z = -1.5
		trash.scale = Vector3.ONE * _destination_icon_scale(_current_phase, false)
	for index in range(_windmill_props.size()):
		var windmill := _windmill_props[index]
		windmill.position = _screen_to_world(_windmill_points[index] * size)
		windmill.position.z = -1.5
		windmill.scale = Vector3.ONE * _destination_icon_scale(_current_phase, true)
	for index in range(DESTINATION_PROP_COUNT):
		if index < _use_pair_slots.size() and not _use_pair_slots[index].is_empty():
			_position_classification_pair(_use_pair_slots[index],
				_screen_to_world(_windmill_points[index] * size))
		if index < _discard_pair_slots.size() and not _discard_pair_slots[index].is_empty():
			_position_classification_pair(_discard_pair_slots[index],
				_screen_to_world(_discard_points[index] * size))


func _build_destination_ui() -> void:
	_discard_zone = _make_zone(ORB_BAD_GLOW)
	_discard_zone.name = "DiscardZone"
	_set_zone_anchors(_discard_zone, false)
	_discard_zone.visible = false
	add_child(_discard_zone)
	_discard_zone_label = _make_zone_label(_t("bad_energy").to_upper(), 0.02, 0.25, Color("152331"))
	_use_zone = _make_zone(GOOD_ZONE_COLOR)
	_use_zone.name = "UseZone"
	_set_zone_anchors(_use_zone, true)
	_use_zone.visible = false
	add_child(_use_zone)
	_use_zone_label = _make_zone_label(_t("good_energy").to_upper(), 0.02, 0.25, Color("152331"))
	_build_progress_ui()
	_hint_backing = Panel.new()
	_hint_backing.name = "HintBacking"
	var hint_style := StyleBoxFlat.new()
	hint_style.bg_color = Color(0.22, 0.24, 0.26, 0.82)
	hint_style.border_color = Color("34434a")
	hint_style.set_border_width_all(3)
	hint_style.set_corner_radius_all(16)
	_hint_backing.add_theme_stylebox_override("panel", hint_style)
	_hint_backing.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_hint_backing.anchor_left = 0.15
	_hint_backing.anchor_right = 0.85
	_hint_backing.offset_left = 24.0
	_hint_backing.offset_top = 118.0
	_hint_backing.offset_right = -24.0
	_hint_backing.offset_bottom = 214.0
	_hint_backing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_backing.visible = false
	add_child(_hint_backing)
	_pause_button = Button.new()
	_pause_button.name = "Pause"
	_pause_button.theme_type_variation = &"NavButton"
	_pause_button.icon = load(ICONS + "gi_pause.png")
	_pause_button.expand_icon = true
	_pause_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pause_button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	_pause_button.add_theme_font_size_override("font_size", 28)
	_pause_button.focus_mode = Control.FOCUS_ALL
	_pause_button.mouse_filter = Control.MOUSE_FILTER_STOP
	_pause_button.text = _t("pause").to_upper()
	_pause_button.tooltip_text = _t("pause")
	_pause_button.pressed.connect(_toggle_pause)
	ExtendedTime.tag(_pause_button)
	var pause_bar := _dwell_bar()
	_pause_button.add_child(pause_bar)
	_pause_button.visible = false
	add_child(_pause_button)
	_hint_label = RichTextLabel.new()
	_hint_label.theme_type_variation = &"BodyLabel"
	_hint_label.bbcode_enabled = true
	_hint_label.fit_content = false
	_hint_label.clip_contents = true
	_hint_label.add_theme_font_size_override("normal_font_size", 22)
	_hint_label.add_theme_color_override("default_color", TEXT_ON_DARK)
	_hint_label.text = ""
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_hint_label.anchor_left = 0.15
	_hint_label.anchor_right = 0.85
	_hint_label.offset_left = 40.0
	_hint_label.offset_top = 126.0
	_hint_label.offset_right = -40.0
	_hint_label.offset_bottom = 206.0
	_hint_label.custom_minimum_size.y = 56.0
	_hint_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_label.visible = false
	add_child(_hint_label)
	_hint_label.visible = false
	_game_cursor = DwellMarker.new()
	_game_cursor.size = Vector2.ONE * GlobalSettings.hand_marker_side()
	_game_cursor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_game_cursor.visible = false
	add_child(_game_cursor)


func _build_progress_ui() -> void:
	_progress_row = VBoxContainer.new()
	_progress_row.name = "GameProgress"
	_progress_row.anchor_left = 1.0
	_progress_row.anchor_right = 1.0
	_progress_row.anchor_top = 0.5
	_progress_row.anchor_bottom = 0.5
	_progress_row.offset_left = -76.0
	_progress_row.offset_top = -130.0
	_progress_row.offset_right = -20.0
	_progress_row.offset_bottom = 130.0
	_progress_row.add_theme_constant_override("separation", 8)
	_progress_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_progress_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_progress_row.visible = false
	add_child(_progress_row)
	var energy_symbol := TextureRect.new()
	energy_symbol.texture = ENERGY_ICON
	energy_symbol.custom_minimum_size = Vector2(42.0, 42.0)
	energy_symbol.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	energy_symbol.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	energy_symbol.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_progress_row.add_child(energy_symbol)
	_progress_bar = ProgressBar.new()
	_progress_bar.name = "ProgressBar"
	_progress_bar.min_value = 0.0
	_progress_bar.max_value = ENERGY_ITEM_COUNT
	_progress_bar.step = 1.0
	_progress_bar.value = 0.0
	_progress_bar.show_percentage = false
	_progress_bar.fill_mode = ProgressBar.FILL_BOTTOM_TO_TOP
	_progress_bar.custom_minimum_size = Vector2(34.0, 180.0)
	_progress_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_progress_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.10, 0.14, 0.19, 0.78)
	track.set_corner_radius_all(14)
	_progress_bar.add_theme_stylebox_override("background", track)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("ffd447")
	fill.set_corner_radius_all(14)
	_progress_bar.add_theme_stylebox_override("fill", fill)
	_progress_row.add_child(_progress_bar)


func _make_zone(accent: Color) -> PanelContainer:
	var zone := PanelContainer.new()
	zone.theme_type_variation = &"Card"
	zone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(accent.r, accent.g, accent.b, 0.24)
	style.border_color = Color(accent.r, accent.g, accent.b, 0.92)
	style.set_border_width_all(8)
	style.set_corner_radius_all(26)
	style.set_content_margin_all(24)
	zone.add_theme_stylebox_override("panel", style)
	return zone


func _make_zone_label(text: String, left: float, right: float, color: Color) -> Label:
	var label := Label.new()
	label.text = _format_zone_label_text(text)
	label.theme_type_variation = &"ScoreLabel"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.clip_text = false
	label.add_theme_color_override("font_color", color)
	label.anchor_left = left
	label.anchor_right = right
	label.anchor_top = 0.0
	label.anchor_bottom = 0.0
	label.offset_left = 0.0
	label.offset_top = 24.0
	label.offset_right = 0.0
	label.offset_bottom = 76.0
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.visible = false
	add_child(label)
	return label


func _format_zone_label_text(text: String) -> String:
	var separator := text.find(" ")
	if separator < 0:
		return text
	return text.substr(0, separator) + "\n" + text.substr(separator + 1)


func _make_text_backing() -> PanelContainer:
	var backing := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.28, 0.30, 0.32, 0.70)
	style.set_corner_radius_all(14)
	style.set_content_margin_all(18)
	backing.add_theme_stylebox_override("panel", style)
	return backing


func _destination_band_height() -> float:
	return clampf(size.y * 0.24, 136.0, 220.0)


func _destination_icon_scale(phase_number: int, is_good: bool) -> float:
	var area_icon := _good_area_icon(phase_number) if is_good else _bad_area_icon(phase_number)
	var item_icon := _good_object_icon(phase_number) if is_good else _bad_object_icon(phase_number)
	return item_icon.get_size().x * ENERGY_ITEM_SCALE * DESTINATION_ITEM_SIZE_RATIO / maxf(area_icon.get_size().x, 1.0)


func _destination_icon_half_height(phase_number: int) -> float:
	var good_half := (_good_area_icon(phase_number).get_size().y
		* _destination_icon_scale(phase_number, true) * size.x / 16384.0)
	var bad_half := (_bad_area_icon(phase_number).get_size().y
		* _destination_icon_scale(phase_number, false) * size.x / 16384.0)
	return maxf(good_half, bad_half)


func _set_zone_anchors(zone: Control, is_top: bool) -> void:
	var band_height := _destination_band_height()
	zone.anchor_left = 0.0
	zone.anchor_right = 1.0
	zone.offset_left = 0.0
	zone.offset_right = 0.0
	if is_top:
		zone.anchor_top = 0.0
		zone.anchor_bottom = 0.0
		zone.offset_top = 0.0
		zone.offset_bottom = band_height
	else:
		zone.anchor_top = 1.0
		zone.anchor_bottom = 1.0
		zone.offset_top = -band_height
		zone.offset_bottom = 0.0


func _layout_destination_ui() -> void:
	if _discard_zone == null or _use_zone == null:
		return
	var band_height := _destination_band_height()
	_set_zone_anchors(_use_zone, true)
	_set_zone_anchors(_discard_zone, false)
	_layout_zone_label(_use_zone_label, true, band_height)
	_layout_zone_label(_discard_zone_label, false, band_height)


func _layout_zone_label(label: Label, is_top: bool, band_height: float) -> void:
	if label == null:
		return
	label.anchor_left = 0.0
	label.anchor_right = 0.30
	label.offset_left = 16.0
	label.offset_right = -12.0
	label.anchor_top = 0.0 if is_top else 1.0
	label.anchor_bottom = label.anchor_top
	if is_top:
		label.offset_top = band_height * 0.14
		label.offset_bottom = band_height * 0.86
	else:
		label.offset_top = -band_height * 0.86
		label.offset_bottom = -band_height * 0.14


func _show_menu() -> void:
	AudioManager.stop_instruction()
	UTFKctInputManager.set_game_in_progress(false)
	_playing = false
	_paused = false
	_pause_button.visible = false
	_clear_energy_items()
	_progress_row.visible = false
	_discard_zone.visible = false
	_use_zone.visible = false
	_discard_zone_label.visible = false
	_use_zone_label.visible = false
	_hint_backing.visible = false
	_hint_label.visible = false
	_drop_overlay()
	_overlay = Control.new()
	_overlay.name = "GameMenu"
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_overlay)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.06, 0.11, 0.84)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(shade)
	var centre := CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(centre)

	var wide := size.x >= 760.0 and size.y >= 540.0
	var large := size.x >= 1200.0 and size.y >= 800.0
	var compact := size.y < 600.0
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"Card"
	panel.custom_minimum_size = Vector2(minf(760.0 if large else (620.0 if wide else 520.0), size.x - 32.0), 0.0)
	centre.add_child(panel)
	if not large:
		var box := panel.get_theme_stylebox(&"panel").duplicate() as StyleBox
		var padding := 16.0 if compact else 26.0
		box.content_margin_left = padding
		box.content_margin_right = padding
		box.content_margin_top = padding
		box.content_margin_bottom = padding + 8.0
		panel.add_theme_stylebox_override("panel", box)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 28 if large else (12 if compact else 18))
	panel.add_child(column)
	var heading := Label.new()
	heading.text = _t("title").to_upper()
	heading.theme_type_variation = &"HeadingLabel"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not large:
		heading.add_theme_font_size_override("font_size", 28 if compact else 40)
	column.add_child(heading)
	var actions := VBoxContainer.new()
	actions.add_theme_constant_override("separation", 16 if compact else 22)
	actions.custom_minimum_size.x = minf(480.0, size.x - 96.0)
	actions.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(actions)
	_play_button = _button(_t("play").to_upper(), &"PrimaryButton", "gi_right.png", large, compact)
	_play_button.name = "PlayButton"
	_play_button.pressed.connect(_new_game)
	actions.add_child(_play_button)
	_settings_button = _button(_t("settings").to_upper(), &"NavButton", "gi_gear.png", large, compact)
	_settings_button.name = "SettingsButton"
	_settings_button.pressed.connect(func() -> void: SceneManager.open_settings())
	actions.add_child(_settings_button)
	var games_button := _button(_t("games").to_upper(), &"NavButton", "tiles.svg", large, compact)
	games_button.name = "GamesButton"
	games_button.pressed.connect(func() -> void: SceneManager.open_hub())
	actions.add_child(games_button)
	_overlay_orb = DwellMarker.new()
	_overlay_orb.name = "OverlayOrb"
	_overlay_orb.size = Vector2.ONE * GlobalSettings.hand_marker_side()
	_overlay_orb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay_orb.visible = false
	_overlay.add_child(_overlay_orb)
	_dwell_capture = true
	_dwell_age = 0.0
	_dwell_blocked = null
	_dwell_button = null
	_dwell_time = 0.0


func _new_game() -> void:
	_total_correct = 0
	_total_error = 0
	_show_phase_intro(PHASE_ONE)


func _start_game() -> void:
	AudioManager.stop_instruction()
	_clear_classification_feedback()
	_apply_phase_destination_images(_current_phase)
	_clear_energy_items()
	_correct_count = 0
	_error_count = 0
	_phase_result_recorded = false
	_progress_bar.value = 0.0
	_grabbed_item = {}
	_grab_candidate = {}
	_grab_hold = 0.0
	_spawn_energy_items()
	_playing = true
	UTFKctInputManager.set_game_in_progress(true)
	_paused = false
	_pause_button.visible = true
	_dwell_capture = true
	_discard_zone.visible = true
	_use_zone.visible = true
	_discard_zone_label.visible = true
	_use_zone_label.visible = true
	_progress_row.visible = true
	_hint_backing.visible = false
	_hint_label.visible = false
	_drop_overlay()
	_dwell_button = null
	_dwell_blocked = null
	_dwell_time = 0.0
	queue_redraw()


func _show_phase_intro(phase_number: int, narrate: bool = true) -> void:
	if narrate:
		AudioManager.stop_instruction()
	_current_phase = phase_number
	if narrate:
		_narrate_phase_description(phase_number)
	_pause_button.visible = false
	_clear_classification_feedback()
	_apply_phase_destination_images(phase_number)
	_playing = false
	_clear_energy_items()
	_progress_row.visible = false
	_discard_zone.visible = false
	_use_zone.visible = false
	_discard_zone_label.visible = false
	_use_zone_label.visible = false
	_hint_backing.visible = false
	_hint_label.visible = false
	_drop_overlay()
	_overlay = Control.new()
	_overlay.name = "PhaseIntro"
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_overlay)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.06, 0.11, 0.84)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(shade)
	var centre := CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(centre)
	var compact := size.y < 820.0
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"Card"
	panel.custom_minimum_size = Vector2(minf(1000.0, size.x - 32.0), 0.0)
	centre.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 20 if compact else 28)
	panel.add_child(column)
	var heading := Label.new()
	heading.text = _phase_label().to_upper()
	heading.theme_type_variation = &"HeadingLabel"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heading.add_theme_font_size_override("font_size", 28 if compact else 40)
	column.add_child(heading)
	var description := RichTextLabel.new()
	description.bbcode_enabled = true
	description.fit_content = true
	description.text = _highlight_phase_text(_t("phase_%d_description" % phase_number), phase_number)
	description.theme_type_variation = &"BodyLabel"
	description.add_theme_font_size_override("normal_font_size", 19 if compact else 24)
	description.add_theme_color_override("default_color", TEXT_ON_DARK)
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var description_backing := _make_text_backing()
	description_backing.add_child(description)
	column.add_child(description_backing)
	var examples := HBoxContainer.new()
	examples.add_theme_constant_override("separation", 32 if compact else 48)
	examples.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(examples)
	examples.add_child(_make_phase_example(_bad_object_icon(phase_number), WRONG_MARK_ICON,
		Color("ff4545"), _t("bad_energy").to_upper(), compact, true))
	examples.add_child(_make_phase_example(_good_object_icon(phase_number), RIGHT_MARK_ICON,
		Color("40d878"), _t("good_energy").to_upper(), compact, true))
	var phase_actions := HBoxContainer.new()
	phase_actions.alignment = BoxContainer.ALIGNMENT_CENTER
	phase_actions.add_theme_constant_override("separation", 24 if compact else 52)
	column.add_child(phase_actions)
	var continue_action := _make_phase_action("gi_right.png", _t("continue").to_upper(), true, compact)
	continue_action.name = "ContinueButton"
	continue_action.pressed.connect(_start_game)
	phase_actions.add_child(continue_action)
	var settings_action := _make_phase_action("gi_gear.png", _t("settings").to_upper(), false, compact)
	settings_action.name = "SettingsButton"
	settings_action.pressed.connect(func() -> void: SceneManager.open_settings())
	phase_actions.add_child(settings_action)
	var back_action := _make_phase_action("gi_arrowLeft.png", _t("back").to_upper(), false, compact)
	back_action.name = "BackButton"
	back_action.pressed.connect(_show_menu)
	phase_actions.add_child(back_action)
	_overlay_orb = DwellMarker.new()
	_overlay_orb.size = Vector2.ONE * GlobalSettings.hand_marker_side()
	_overlay_orb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay_orb.visible = false
	_overlay.add_child(_overlay_orb)
	_dwell_capture = true
	_dwell_age = 0.0
	_dwell_blocked = null
	_dwell_button = null
	_dwell_time = 0.0


func _make_phase_example(icon: Texture2D, mark_icon: Texture2D, mark_color: Color,
		caption: String, compact: bool, emphasized: bool = false) -> Control:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	var side := (144.0 if compact else 220.0) if emphasized else (104.0 if compact else 144.0)
	column.custom_minimum_size.x = side + 8.0
	var frame := Control.new()
	frame.custom_minimum_size = Vector2(side, side)
	var icon_view := TextureRect.new()
	icon_view.texture = icon
	icon_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	icon_view.offset_left = 4.0
	icon_view.offset_top = 4.0
	icon_view.offset_right = -4.0
	icon_view.offset_bottom = -4.0
	icon_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(icon_view)
	var mark := TextureRect.new()
	mark.texture = mark_icon
	mark.modulate = mark_color
	mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mark.anchor_left = 1.0
	mark.anchor_right = 1.0
	mark.anchor_top = 0.0
	mark.anchor_bottom = 0.0
	var mark_side := 38.0 if compact else 48.0
	mark.offset_left = -mark_side
	mark.offset_top = 0.0
	mark.offset_right = 0.0
	mark.offset_bottom = mark_side
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(mark)
	column.add_child(frame)
	var label := Label.new()
	label.text = caption
	label.theme_type_variation = &"BodyLabel"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 18 if emphasized and compact else (20 if emphasized else (16 if compact else 18)))
	column.add_child(label)
	return column


func _make_phase_action(icon_file: String, caption: String, primary: bool,
		compact: bool) -> Button:
	var button := Button.new()
	button.theme_type_variation = &"PrimaryButton" if primary else &"NavButton"
	button.text = caption
	button.icon = load(UiIcons.path(icon_file))
	button.expand_icon = true
	button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	button.add_theme_constant_override("icon_max_width", 30 if compact else 42)
	button.add_theme_font_size_override("font_size", 16 if compact else 20)
	var action_width := minf(260.0, maxf(150.0, (size.x - 160.0) / 3.0))
	button.custom_minimum_size = Vector2(action_width, 78.0 if compact else 96.0)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.tooltip_text = caption
	button.add_child(_dwell_bar())
	ExtendedTime.tag(button)
	return button


func _spawn_energy_items() -> void:
	var spawn_points: Array[Vector2] = []
	var safe_rect := _energy_item_spawn_rect()
	var half_size := _energy_item_half_screen_size(_current_phase)
	var minimum_spacing := maxf(minf(size.x * 0.12, size.y * 0.20),
		maxf(half_size.x, half_size.y) * 1.6)
	while spawn_points.size() < ENERGY_ITEM_COUNT:
		var found_spot := false
		for _attempt in range(180):
			var candidate := Vector2(
				_rng.randf_range(safe_rect.position.x, safe_rect.end.x),
				_rng.randf_range(safe_rect.position.y, safe_rect.end.y))
			var clear := true
			for existing: Vector2 in spawn_points:
				if candidate.distance_to(existing) < minimum_spacing:
					clear = false
					break
			if clear:
				spawn_points.append(candidate)
				found_spot = true
				break
		if not found_spot:
			minimum_spacing *= 0.8
	spawn_points.shuffle()
	var types: Array[bool] = [false, false, false, true, true, true]
	types.shuffle()
	for index in range(ENERGY_ITEM_COUNT):
		var is_good := types[index]
		var visual := _make_icon_sprite(
			_good_object_icon(_current_phase) if is_good else _bad_object_icon(_current_phase))
		visual.scale = Vector3.ONE * ENERGY_ITEM_SCALE
		visual.name = ("GoodEnergy_%d" if is_good else "BadEnergy_%d") % index
		visual.position = _screen_to_world(spawn_points[index])
		visual.visible = true
		_actors.add_child(visual)
		var item := {
			"visual": visual,
			"good": is_good,
			"screen_rect": Rect2(),
			"normalized": Vector2(spawn_points[index].x / size.x, spawn_points[index].y / size.y),
			"origin": Vector2(spawn_points[index].x / size.x, spawn_points[index].y / size.y),
		}
		_energy_items.append(item)
		_update_item_rect(item)


func _energy_item_spawn_rect() -> Rect2:
	var half_size := _energy_item_half_screen_size(_current_phase)
	var left := maxf(size.x * 0.20, half_size.x + 12.0)
	var right := minf(size.x * 0.80, size.x - 76.0 - half_size.x - 12.0)
	var top := maxf(_destination_band_height() + half_size.y + 16.0, size.y * 0.42)
	var bottom := size.y - _destination_band_height() - half_size.y - 12.0
	if right < left:
		left = size.x * 0.5
		right = left
	if bottom < top:
		top = size.y * 0.5
		bottom = top
	return Rect2(Vector2(left, top), Vector2(right - left, bottom - top))


func _energy_item_half_screen_size(phase_number: int) -> Vector2:
	var half_size := Vector2.ZERO
	for texture: Texture2D in [_good_object_icon(phase_number), _bad_object_icon(phase_number)]:
		var world_size := texture.get_size() * (ENERGY_ITEM_SCALE / 512.0)
		half_size.x = maxf(half_size.x, world_size.x * size.x / 32.0)
		half_size.y = maxf(half_size.y, world_size.y * size.x / 32.0)
	return half_size + Vector2(10.0, 10.0)


func _clear_energy_items() -> void:
	for item: Dictionary in _energy_items:
		var visual := item.get("visual") as Node3D
		if visual != null and is_instance_valid(visual):
			visual.queue_free()
	_energy_items.clear()
	_grabbed_item = {}
	_grab_candidate = {}
	_grab_hold = 0.0


func _update_dwell(delta: float) -> void:
	if _overlay == null and not (_playing and not _paused):
		return
	var tracked := _hand_available
	if _overlay_orb != null:
		_overlay_orb.visible = tracked
	if tracked and _overlay_orb != null:
		_overlay_orb.position = _hand - _overlay_orb.size * 0.5
	var buttons: Array[Button] = []
	if _overlay != null:
		_collect_buttons(_overlay, buttons)
	if _playing and not _paused and _pause_button != null and _pause_button.visible:
		buttons.append(_pause_button)
	_update_button_dwell(buttons, delta)


## The mouse clicks the buttons instead (see UTFKctInputManager.is_click_control).
func _update_button_dwell(buttons: Array[Button], delta: float) -> void:
	if not _hand_available or UTFKctInputManager.is_click_control():
		_set_dwell_progress(_dwell_button, 0.0)
		_dwell_button = null
		_dwell_time = 0.0
		return
	_dwell_age += delta
	var hovered: Button
	for button in buttons:
		if button.is_visible_in_tree() and button.get_global_rect().has_point(_hand):
			hovered = button
			break
	if _dwell_capture:
		_dwell_capture = false
		_dwell_blocked = hovered
	if _dwell_blocked != null and hovered != _dwell_blocked:
		_dwell_blocked = null
	if hovered != null and (hovered == _dwell_blocked or _dwell_age < 0.35):
		hovered = null
	if hovered != _dwell_button:
		_set_dwell_progress(_dwell_button, 0.0)
		_dwell_button = hovered
		_dwell_time = 0.0
	elif hovered != null:
		_dwell_time += delta
		var duration := maxf(0.2, ExtendedTime.seconds_for(hovered))
		_set_dwell_progress(hovered, minf(_dwell_time / duration, 1.0))
		if _dwell_time >= duration:
			_dwell_time = 0.0
			_set_dwell_progress(hovered, 0.0)
			_dwell_blocked = hovered
			_dwell_button = null
			AudioManager.play_sfx(&"confirm")
			hovered.pressed.emit()


func _set_dwell_progress(button: Button, value: float) -> void:
	if _overlay_orb != null and (button == _dwell_button or button == null):
		_overlay_orb.progress = value
		_overlay_orb.queue_redraw()
	if button == null or not is_instance_valid(button):
		return
	var bar := button.get_node_or_null("DwellProgress") as ProgressBar
	if bar != null:
		bar.value = value * 100.0
		if button == _pause_button:
			bar.visible = value > 0.0


func _button(value: String, variation: StringName, icon_file: String, large: bool, compact: bool) -> Button:
	var button := Button.new()
	button.text = value
	button.theme_type_variation = variation
	button.icon = load(UiIcons.path(icon_file))
	button.expand_icon = true
	button.focus_mode = Control.FOCUS_ALL
	button.custom_minimum_size = Vector2(0, 150 if large else (68 if compact else 88))
	if not large:
		button.add_theme_font_size_override("font_size", 22 if compact else 26)
		button.add_theme_constant_override("icon_max_width", 30 if compact else 40)
	button.add_child(_dwell_bar())
	ExtendedTime.tag(button)
	return button


func _dwell_bar() -> ProgressBar:
	var progress := ProgressBar.new()
	progress.name = "DwellProgress"
	progress.theme_type_variation = &"DwellBar"
	progress.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	progress.offset_left = 22.0
	progress.offset_right = -22.0
	progress.offset_top = -30.0
	progress.offset_bottom = -20.0
	progress.show_percentage = false
	progress.max_value = 100.0
	progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return progress


func _collect_buttons(parent: Node, buttons: Array[Button]) -> void:
	for child in parent.get_children():
		if child is Button:
			buttons.append(child)
		_collect_buttons(child, buttons)


func _show_result() -> void:
	AudioManager.stop_instruction()
	_playing = false
	_paused = false
	_pause_button.visible = false
	if _current_phase == PHASE_COUNT:
		UTFKctInputManager.set_game_in_progress(false)
	if not _phase_result_recorded:
		_total_correct += _correct_count
		_total_error += _error_count
		_phase_result_recorded = true
		if _current_phase == PHASE_COUNT:
			GameManager.finish_round(_total_correct, MINIGAME_ID)
	_progress_row.visible = false
	_grabbed_item = {}
	_grab_candidate = {}
	_discard_zone.visible = false
	_use_zone.visible = false
	_discard_zone_label.visible = false
	_use_zone_label.visible = false
	_hint_label.visible = false
	_hint_backing.visible = false
	_drop_overlay()
	_result_overlay = Control.new()
	_result_overlay.name = "ResultOverlay"
	_result_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_result_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_result_overlay)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.06, 0.11, 0.84)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_result_overlay.add_child(shade)
	var centre := CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_result_overlay.add_child(centre)
	var compact := size.y < 1000.0
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"Card"
	panel.custom_minimum_size = Vector2(minf(1000.0, size.x - 32.0), 0.0)
	centre.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12 if compact else 24)
	panel.add_child(column)
	var heading := Label.new()
	var phase_feedback := _t("perfect") if _error_count == 0 else _t("finished")
	heading.text = ("%s\n%s" % [_phase_label(), phase_feedback]).to_upper()
	heading.theme_type_variation = &"HeadingLabel"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heading.add_theme_font_size_override("font_size", 26 if compact else 36)
	column.add_child(heading)
	var summary := Label.new()
	summary.text = (_t("result") % [_correct_count, _error_count]).to_upper()
	summary.theme_type_variation = &"BodyLabel"
	summary.add_theme_color_override("font_color", TEXT_ON_DARK)
	summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if compact:
		summary.add_theme_font_size_override("font_size", 18)
	var summary_backing := _make_text_backing()
	summary_backing.add_child(summary)
	column.add_child(summary_backing)
	if _current_phase == PHASE_COUNT:
		var overall_heading := Label.new()
		overall_heading.text = (_t("overall_result") % PHASE_COUNT).to_upper()
		overall_heading.theme_type_variation = &"HeadingLabel"
		overall_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		overall_heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		overall_heading.add_theme_font_size_override("font_size", 22 if compact else 36)
		column.add_child(overall_heading)
		var overall_summary := Label.new()
		overall_summary.text = (_t("result") % [_total_correct, _total_error]).to_upper()
		overall_summary.theme_type_variation = &"BodyLabel"
		overall_summary.add_theme_color_override("font_color", TEXT_ON_DARK)
		overall_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		overall_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if compact:
			overall_summary.add_theme_font_size_override("font_size", 18)
		var overall_backing := _make_text_backing()
		overall_backing.add_child(overall_summary)
		column.add_child(overall_backing)
	if _current_phase < PHASE_COUNT:
		var continue_button := _button(_t("continue").to_upper(), &"PrimaryButton", "gi_right.png", false, compact)
		continue_button.name = "ContinueButton"
		continue_button.pressed.connect(func() -> void: _show_phase_intro(_current_phase + 1))
		column.add_child(continue_button)
	var restart := _button(_t("restart").to_upper(), &"PrimaryButton", "gi_return.png", false, compact)
	restart.name = "RestartButton"
	restart.pressed.connect(_new_game)
	column.add_child(restart)
	var games := _button(_t("games").to_upper(), &"NavButton", "tiles.svg", false, compact)
	games.name = "GamesButton"
	games.pressed.connect(func() -> void: SceneManager.open_hub())
	column.add_child(games)
	_overlay = _result_overlay
	_overlay_orb = DwellMarker.new()
	_overlay_orb.size = Vector2.ONE * GlobalSettings.hand_marker_side()
	_overlay_orb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay_orb.visible = false
	_overlay.add_child(_overlay_orb)
	_dwell_capture = true
	_dwell_age = 0.0
	_dwell_blocked = null
	_dwell_button = null
	_dwell_time = 0.0


func _toggle_pause() -> void:
	if not _playing:
		return
	_paused = not _paused
	_grabbed_item = {}
	_grab_candidate = {}
	_grab_hold = 0.0
	if _paused:
		AudioManager.stop_instruction()
		_pause_button.visible = false
		_overlay = Control.new()
		_overlay.name = "PauseOverlay"
		_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
		_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
		add_child(_overlay)
		var shade := ColorRect.new()
		shade.color = Color(0.03, 0.06, 0.11, 0.78)
		shade.set_anchors_preset(Control.PRESET_FULL_RECT)
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_overlay.add_child(shade)
		var centre := CenterContainer.new()
		centre.set_anchors_preset(Control.PRESET_FULL_RECT)
		_overlay.add_child(centre)
		var panel := PanelContainer.new()
		panel.theme_type_variation = &"Card"
		panel.custom_minimum_size.x = minf(600.0, size.x - 32.0)
		centre.add_child(panel)
		var column := VBoxContainer.new()
		column.add_theme_constant_override("separation", 18)
		panel.add_child(column)
		var title := Label.new()
		title.text = _t("paused").to_upper()
		title.theme_type_variation = &"HeadingLabel"
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(title)
		var compact := size.y < 600.0
		var pause_action_size := Vector2(0.0, 92.0 if compact else 104.0)
		var pause_action_font := 22 if compact else 26
		var pause_action_icon := 30 if compact else 40
		var resume := _button(_t("continue").to_upper(), &"PrimaryButton", "gi_right.png", false, compact)
		resume.name = "ResumeButton"
		resume.custom_minimum_size = pause_action_size
		resume.add_theme_font_size_override("font_size", pause_action_font)
		resume.add_theme_constant_override("icon_max_width", pause_action_icon)
		resume.pressed.connect(_toggle_pause)
		column.add_child(resume)
		var settings := _button(_t("settings").to_upper(), &"NavButton", "gi_gear.png", false, compact)
		settings.custom_minimum_size = pause_action_size
		settings.add_theme_font_size_override("font_size", pause_action_font)
		settings.add_theme_constant_override("icon_max_width", pause_action_icon)
		settings.name = "SettingsButton"
		settings.pressed.connect(func() -> void: SceneManager.open_settings())
		column.add_child(settings)
		var games := _button(_t("games").to_upper(), &"NavButton", "tiles.svg", false, compact)
		games.name = "GamesButton"
		games.custom_minimum_size = pause_action_size
		games.add_theme_font_size_override("font_size", pause_action_font)
		games.add_theme_constant_override("icon_max_width", pause_action_icon)
		games.pressed.connect(func() -> void: SceneManager.open_hub())
		column.add_child(games)
		_overlay_orb = DwellMarker.new()
		_overlay_orb.size = Vector2.ONE * GlobalSettings.hand_marker_side()
		_overlay_orb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_overlay.add_child(_overlay_orb)
		_dwell_capture = true
		_dwell_age = 0.0
		_dwell_blocked = null
		_dwell_button = null
		_dwell_time = 0.0
	else:
		AudioManager.stop_instruction()
		_drop_overlay()
		_pause_button.visible = true
	_dwell_capture = true
	_dwell_age = 0.0
	_dwell_blocked = null
	_dwell_button = null
	_dwell_time = 0.0
	queue_redraw()


## Detaches at once: a rebuilt overlay under the same name would otherwise be renamed, and the name picks the background.
func _drop_overlay() -> void:
	if _overlay != null:
		remove_child(_overlay)
		_overlay.queue_free()
	_overlay = null
	_overlay_orb = null
	_result_overlay = null


func _phase_label() -> String:
	return _t("phase_of") % [_current_phase, PHASE_COUNT]


func _update_item_rects() -> void:
	for item: Dictionary in _energy_items:
		_update_item_rect(item)


func _update_item_rect(item: Dictionary) -> void:
	var visual := item.get("visual") as Node3D
	if visual == null or not is_instance_valid(visual):
		return
	var centre := Vector2(
		(visual.position.x / 16.0 + 0.5) * size.x,
		(0.5 - visual.position.y / (16.0 * size.y / maxf(size.x, 1.0))) * size.y
	)
	var half_size := _energy_item_half_screen_size(_current_phase)
	item["screen_rect"] = Rect2(centre - half_size, half_size * 2.0)


func _find_item_at(point: Vector2) -> Dictionary:
	for index in range(_energy_items.size() - 1, -1, -1):
		var item: Dictionary = _energy_items[index]
		if (item["screen_rect"] as Rect2).has_point(point):
			return item
	return {}


func _place_carried_item(was_correct: bool, to_use_area: bool) -> void:
	var placed := _grabbed_item
	if not was_correct and not bool(placed.get("retry_used", false)):
		placed["retry_used"] = true
		var origin: Vector2 = placed.get("origin", placed.get("normalized", Vector2(0.5, 0.5)))
		placed["normalized"] = origin
		var retry_visual := placed.get("visual") as Node3D
		if retry_visual != null and is_instance_valid(retry_visual):
			retry_visual.position = _screen_to_world(origin * size)
			_update_item_rect(placed)
		_grabbed_item = {}
		_grab_candidate = {}
		_grab_hold = 0.0
		var destination := _destination_word(bool(placed["good"]))
		_show_feedback(_t("retry_instruction") % destination, Color("ffd447"))
		_speak_game_text(_t("retry_instruction") % destination)
		return
	var visual := placed.get("visual") as Node3D
	if visual != null and is_instance_valid(visual):
		_show_classification_pair(visual, to_use_area, was_correct)
	_energy_items.erase(placed)
	_grabbed_item = {}
	_grab_candidate = {}
	_grab_hold = 0.0
	if was_correct:
		_correct_count += 1
		AudioManager.play_sfx(&"confirm")
		_show_feedback(_t("correct_feedback"), Color("36b86a"))
		_speak_game_text(_t("correct_feedback"))
	else:
		_error_count += 1
		AudioManager.play_sfx(&"mistake")
		_show_feedback(_t("error_feedback"), Color("ff7043"))
		_speak_game_text(_t("error_feedback"))
	_progress_bar.value = _correct_count + _error_count
	if _energy_items.is_empty():
		_show_result()


func _on_item_grabbed(item: Dictionary) -> void:
	var name_key := "good_item_phase_%d" % _current_phase if bool(item["good"]) else "bad_item_phase_%d" % _current_phase
	var item_name := _t(name_key)
	var destination := _destination_word(bool(item["good"]))
	var instruction := _t("captured_instruction") % [item_name, destination]
	_show_feedback(instruction, Color("253746"))
	_speak_game_text(instruction)


func _destination_word(good: bool) -> String:
	return _t("direction_up") if good else _t("direction_down")


func _speak_game_text(line: String) -> void:
	AudioManager.speak_text(line, LocalizationManager.get_locale())


func _show_feedback(line: String, color: Color) -> void:
	_hint_backing.visible = false
	_hint_label.clear()
	_hint_label.add_theme_color_override("default_color", color)
	_hint_label.add_theme_font_size_override("normal_font_size", 28 if size.y >= 820.0 else 20)
	_hint_label.text = "[center]%s[/center]" % line
	_hint_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_hint_label.anchor_left = 0.15
	_hint_label.anchor_right = 0.85
	_hint_label.offset_left = 20.0
	_hint_label.offset_right = -20.0
	_hint_label.offset_top = _destination_band_height() + 4.0
	_hint_label.offset_bottom = _destination_band_height() + (76.0 if size.y >= 820.0 else 58.0)
	_hint_label.modulate.a = 1.0
	_hint_label.visible = true
	if _feedback_tween != null and _feedback_tween.is_running():
		_feedback_tween.kill()
	_feedback_tween = create_tween()
	_feedback_tween.tween_interval(2.2)
	_feedback_tween.tween_property(_hint_label, "modulate:a", 0.0, 0.35)
	_feedback_tween.tween_callback(func() -> void: _hint_label.visible = false)


func _screen_to_world(point: Vector2) -> Vector3:
	var width := maxf(1.0, size.x)
	return Vector3((point.x / width - 0.5) * 16.0,
		(0.5 - point.y / maxf(1.0, size.y)) * 16.0 * size.y / width, 0.0)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), GAME_BACKGROUND_COLOR)


func _rebuild_overlay(narrate_intro: bool = false) -> void:
	if _overlay == null:
		return
	match String(_overlay.name):
		"GameMenu":
			_show_menu()
		"PhaseIntro":
			_show_phase_intro(_current_phase, narrate_intro)
		"PauseOverlay":
			_drop_overlay()
			_paused = false
			_toggle_pause()
		"ResultOverlay":
			_show_result()


func _on_resized() -> void:
	_rebuild_overlay()
	_layout_destination_ui()
	_layout_phase_one_destinations()
	for item: Dictionary in _energy_items:
		var normalized: Vector2 = item.get("normalized", Vector2(0.5, 0.5))
		var safe_rect := _energy_item_spawn_rect()
		var point := normalized * size
		point.x = clampf(point.x, safe_rect.position.x, safe_rect.end.x)
		point.y = clampf(point.y, safe_rect.position.y, safe_rect.end.y)
		item["normalized"] = Vector2(point.x / maxf(size.x, 1.0), point.y / maxf(size.y, 1.0))
		var origin: Vector2 = item.get("origin", item["normalized"])
		var origin_point := origin * size
		origin_point.x = clampf(origin_point.x, safe_rect.position.x, safe_rect.end.x)
		origin_point.y = clampf(origin_point.y, safe_rect.position.y, safe_rect.end.y)
		item["origin"] = Vector2(origin_point.x / maxf(size.x, 1.0), origin_point.y / maxf(size.y, 1.0))
		if item == _grabbed_item:
			continue
		(item["visual"] as Node3D).position = _screen_to_world(item["normalized"] * size)
		_update_item_rect(item)
	if _pause_button != null:
		var compact := size.x < 900.0
		var margin := 14.0 if compact else 28.0
		var pause_size := Vector2(112.0, 104.0) if compact else Vector2(210.0, PAUSE_SIZE)
		var pause_x := maxf(0.0, size.x - pause_size.x - margin)
		_pause_button.position = Vector2(pause_x, margin)
		_pause_button.size = pause_size
		_pause_button.custom_minimum_size = pause_size
		_pause_button.text = "" if compact else _t("pause").to_upper()
		_pause_button.add_theme_constant_override("icon_max_width", 48 if compact else 72)
		_pause_button.add_theme_font_size_override("font_size", 28)
		var progress_height := clampf(size.y * 0.28, 120.0, 240.0)
		var progress_group_height := 42.0 + 8.0 + progress_height
		_progress_row.offset_left = -76.0
		_progress_row.offset_right = -20.0
		_progress_row.offset_top = -progress_group_height * 0.5
		_progress_row.offset_bottom = progress_group_height * 0.5
		_progress_bar.custom_minimum_size = Vector2(34.0, progress_height)

	if _discard_zone_label != null:
		var zone_title_size := 24 if size.x < 900.0 else 40
		_discard_zone_label.add_theme_font_size_override("font_size", zone_title_size)
		_use_zone_label.add_theme_font_size_override("font_size", zone_title_size)


func _on_locale_changed(_code: String) -> void:
	_discard_zone_label.text = _format_zone_label_text(_t("bad_energy").to_upper())
	_use_zone_label.text = _format_zone_label_text(_t("good_energy").to_upper())
	_pause_button.text = "" if size.x < 900.0 else _t("pause").to_upper()
	_pause_button.tooltip_text = _t("pause")
	if _playing:
		AudioManager.stop_instruction()
	_rebuild_overlay(true)


func _narrate_phase_description(phase_number: int) -> void:
	match phase_number:
		1:
			AudioManager.play_instruction(&"salvar_descartar_phase_1_description")
		2:
			AudioManager.play_instruction(&"salvar_descartar_phase_2_description")
		3:
			AudioManager.play_instruction(&"salvar_descartar_phase_3_description")


func _highlight_phase_text(raw_text: String, phase_number: int) -> String:
	var phrases := _t("phase_%d_emphasis" % phase_number).to_upper().split("|")
	# Plain \b sees an accented capital as a non-word character, so ÁGUA would never match and WIND would match inside WINDRÄDER.
	var phrase_regex := RegEx.create_from_string("(?<![\\p{L}\\p{N}])(%s)(?![\\p{L}\\p{N}])" % "|".join(phrases))
	return phrase_regex.sub(raw_text.to_upper(), "[color=#ffd447]$1[/color]", true)


func _t(key: String) -> String:
	return LocalizationManager.text(TEXT_KEYS[key])


class DwellMarker extends Control:
	var progress := 0.0:
		set(value):
			if not is_equal_approx(value, progress):
				progress = value
				queue_redraw()
	var ink := Color("ffd447"):
		set(value):
			if value != ink:
				ink = value
				queue_redraw()

	func _draw() -> void:
		var centre := size * 0.5
		var radius := size.x * 0.5 - 6.0
		draw_circle(centre, radius, Color(0.05, 0.09, 0.15, 0.55))
		draw_texture_rect(HAND_ART, Rect2(centre - size * GlobalSettings.MARKER_ART_SHARE * 0.5, size * GlobalSettings.MARKER_ART_SHARE), false)
		draw_arc(centre, radius, 0.0, TAU, 48, Color(1, 1, 1, 0.35), 4.0, true)
		if progress > 0.0:
			draw_arc(centre, radius, -PI * 0.5, -PI * 0.5 + TAU * clampf(progress, 0.0, 1.0), 48, ink, 8.0, true)

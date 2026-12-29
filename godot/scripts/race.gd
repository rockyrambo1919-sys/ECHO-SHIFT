extends Node3D

const ROAD_LENGTH := 900.0
const SEGMENT_LENGTH := 30.0
const ROAD_WIDTH := 18.0
const FINISH_Z := -820.0
const BEST_TIME_FILE := "user://echo_shift_best_time.txt"
const TRACK_RECORDS_FILE := "user://echo_shift_track_records.cfg"
const SELECTED_CAR_FILE := "user://echo_shift_selected_car.txt"
const SELECTED_TRACK_FILE := "user://echo_shift_selected_track.txt"
const CAREER_FILE := "user://echo_shift_career.txt"
const STORY_FILE := "user://echo_shift_story.cfg"
const CAR_RECORDS_FILE := "user://echo_shift_car_records.cfg"
const GARAGE_FILE := "user://echo_shift_garage.cfg"

var player: CharacterBody3D
var car_style_root: Node3D
var imported_car_model: Node3D
var selected_model_loaded := false
var imported_wheels: Array[Node3D] = []
var imported_front_wheels: Array[Node3D] = []
var imported_wheel_base_y: Array[float] = []
var imported_wheel_spin_sign: Array[float] = []
var imported_wheel_roll := 0.0
var camera_rig: Node3D
var race_camera: Camera3D
var world_environment: WorldEnvironment
var track_scenery_root: Node3D
var speed := 0.0
var race_distance := 0.0
var nitro := 100.0
var nitro_active := false
var hud: CanvasLayer
var speed_label: Label
var distance_label: Label
var timer_label: Label
var best_time_label: Label
var best_time := 0.0
var total_wins := 0
var story_mission := 0
const STORY_MISSIONS := [
	"MISSION 1: QUALIFIZIERE DICH IN NEON CITY",
	"MISSION 2: SCHLAGE DIE RIVALEN IM DESERT RUN",
	"MISSION 3: HOL DIR DEN SIEG IM FROST CIRCUIT",
	"MISSION 4: BEWEISE DICH AUF DER COASTAL RUN",
	"MISSION 5: BESIEGE DEN ECHO-CHAMPION"
]
var car_best_times := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var nitro_bar: ProgressBar
var tilt_center := 0.0
var mobile_controls := false
var rivals: Array[Node3D] = []
var rival_base_x: Array[float] = []
var race_time := 0.0
var race_finished := false
var collision_cooldown := 0.0
var finish_label: Label
var checkpoint_label: Label
var position_label: Label
var checkpoint_positions := [-205.0, -410.0, -615.0]
var next_checkpoint := 0
var countdown_label: Label
var countdown_remaining := 0.0
var countdown_go_shown := false
var update_status: Label
var update_request: HTTPRequest
var apk_installer: ApkInstaller
var restart_button: Button
var start_button: Button
var race_started := false
var selected_car := 0
var selected_track := 0
var track_select_button: Button
var car_select_button: Button
var car_info_label: Label
var garage_panel: PanelContainer
var garage_showcase_root: Node3D
var garage_saved_camera_position := Vector3.ZERO
var garage_saved_camera_rotation := Vector3.ZERO
var garage_saved_camera_fov := 84.0
var garage_camera_closeup := false
var garage_balance_label: Label
var garage_vehicle_label: Label
var garage_car_picker: OptionButton
var garage_stats_label: Label
var garage_feedback_label: Label
var garage_engine_button: Button
var garage_handling_button: Button
var garage_nitro_button: Button
var garage_engine_levels: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 0]
var garage_handling_levels: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 0]
var garage_nitro_levels: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 0]
var garage_saved_hud_visibility: Dictionary = {}
var garage_credits := 1200
const TRACK_NAMES := ["NEON CITY", "DESERT RUN", "FROST CIRCUIT", "COASTAL RUN", "VOLCANO NIGHT"]
const TRACK_SKY_COLORS := [Color(0.018, 0.025, 0.075), Color(0.12, 0.045, 0.018), Color(0.025, 0.075, 0.13), Color(0.025, 0.16, 0.22), Color(0.075, 0.012, 0.018)]
const TRACK_ROAD_COLORS := [Color(0.035, 0.043, 0.065), Color(0.105, 0.075, 0.045), Color(0.58, 0.68, 0.76), Color(0.075, 0.12, 0.14), Color(0.045, 0.025, 0.028)]
const TRACK_GLOW_COLORS := [Color(0.1, 0.85, 1.0), Color(1.0, 0.48, 0.08), Color(0.55, 0.9, 1.0), Color(0.12, 1.0, 0.82), Color(1.0, 0.16, 0.035)]
const TRACK_GROUND_COLORS := [Color(0.018, 0.025, 0.05), Color(0.18, 0.095, 0.035), Color(0.72, 0.82, 0.9), Color(0.018, 0.12, 0.16), Color(0.055, 0.018, 0.02)]
const TRACK_SHOULDER_COLORS := [Color(0.08, 0.1, 0.15), Color(0.22, 0.13, 0.07), Color(0.24, 0.34, 0.42), Color(0.035, 0.19, 0.2), Color(0.16, 0.045, 0.035)]
const TRACK_AMBIENT_COLORS := [Color(0.28, 0.32, 0.55), Color(0.55, 0.32, 0.16), Color(0.45, 0.65, 0.82), Color(0.2, 0.48, 0.52), Color(0.42, 0.12, 0.08)]
const TRACK_ACCELERATION_MULTIPLIERS := [1.0, 0.96, 0.92, 0.94, 0.98]
const TRACK_STEERING_MULTIPLIERS := [1.0, 0.97, 0.78, 0.9, 0.95]
const TRACK_SPEED_MULTIPLIERS := [1.0, 0.98, 0.94, 0.97, 0.99]
const CAR_NAMES := ["GT RACE", "RUBY SUV", "ELECTRIC HYPER", "V12 TOURER", "E-SPORT GT", "AMERICAN V8", "TRACK VIPER", "WEDGE X", "SUPER SALOON"]
const CAR_COLORS := [Color(0.88, 0.9, 0.94), Color(0.72, 0.035, 0.08), Color(0.035, 0.16, 0.82), Color(0.72, 0.68, 0.52), Color(0.12, 0.72, 0.82), Color(0.82, 0.22, 0.08), Color(0.82, 0.82, 0.88), Color(0.95, 0.48, 0.06), Color(0.22, 0.28, 0.38)]
const CAR_TOP_SPEEDS := [225.0, 245.0, 215.0, 238.0, 232.0, 242.0, 250.0, 255.0, 228.0]
const CAR_ACCELERATION := [95.0, 88.0, 112.0, 91.0, 108.0, 96.0, 102.0, 116.0, 90.0]
const CAR_NITRO_LIMITS := [285.0, 300.0, 275.0, 298.0, 292.0, 305.0, 312.0, 318.0, 290.0]
const CAR_STEERING := [1.0, 0.88, 1.15, 0.94, 1.12, 0.91, 1.05, 1.08, 0.96]
const APP_VERSION := "1.2.0"
const CONTENT_VERSION := "1.2.0"
const INSTALLED_CONTENT_VERSION_FILE := "user://echo_shift_content_version.txt"
const UPDATE_MANIFEST_URL := "https://raw.githubusercontent.com/rockyrambo1919-sys/ECHO-SHIFT/godot-3d-engine/updates/latest.json"

func _ready() -> void:
	mobile_controls = OS.has_feature("mobile")
	if mobile_controls:
		tilt_center = Input.get_accelerometer().x
	_load_career_stats()
	_load_story_progress()
	_load_car_records()
	_load_garage_data()
	_load_selected_car()
	_load_selected_track()
	_load_best_time()
	_build_world()
	_build_player()
	_build_garage_showcase()
	_build_rivals()
	_build_finish_gate()
	_build_checkpoint_gates()
	_build_camera()
	_build_hud()
	_setup_updater()
	apk_installer = ApkInstaller.new()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

func _load_selected_car() -> void:
	if FileAccess.file_exists(SELECTED_CAR_FILE):
		var file := FileAccess.open(SELECTED_CAR_FILE, FileAccess.READ)
		if file != null:
			selected_car = clampi(file.get_as_text().strip_edges().to_int(), 0, CAR_NAMES.size() - 1)
	if not _is_car_unlocked(selected_car):
		selected_car = 0
		_save_selected_car()

func _save_selected_car() -> void:
	var file := FileAccess.open(SELECTED_CAR_FILE, FileAccess.WRITE)
	if file != null:
		file.store_string(str(selected_car))
		file.close()

func _load_selected_track() -> void:
	if not FileAccess.file_exists(SELECTED_TRACK_FILE):
		return
	var file := FileAccess.open(SELECTED_TRACK_FILE, FileAccess.READ)
	if file != null:
		selected_track = clampi(file.get_as_text().strip_edges().to_int(), 0, TRACK_NAMES.size() - 1)

func _save_selected_track() -> void:
	var file := FileAccess.open(SELECTED_TRACK_FILE, FileAccess.WRITE)
	if file != null:
		file.store_string(str(selected_track))
		file.close()

func _is_track_unlocked(index: int) -> bool:
	var required_wins := [0, 2, 4, 6, 8]
	return index >= 0 and index < required_wins.size() and total_wins >= required_wins[index]

func _next_unlocked_track() -> int:
	for step in range(1, TRACK_NAMES.size() + 1):
		var candidate := (selected_track + step) % TRACK_NAMES.size()
		if _is_track_unlocked(candidate):
			return candidate
	return selected_track

func _track_button_text() -> String:
	var required_wins := [0, 2, 4, 6, 8]
	var track_number := selected_track + 1
	if _is_track_unlocked(selected_track):
		return "STRECKE %d/%d: %s  ›" % [track_number, TRACK_NAMES.size(), TRACK_NAMES[selected_track]]
	var wins_needed: int = required_wins[selected_track] - total_wins
	return "GESPERRT: %s  •  NOCH %d SIEGE" % [TRACK_NAMES[selected_track], wins_needed]

func _cycle_track() -> void:
	if race_started or race_finished:
		return
	selected_track = _next_unlocked_track()
	_save_selected_track()
	_load_best_time()
	best_time_label.text = "BESTZEIT  /  " + (_format_race_time(best_time) if best_time > 0.0 else "--:--.--")
	track_select_button.text = _track_button_text()
	_apply_track_theme()
	_rebuild_track_scenery()

func _career_unlock_summary(previous_wins: int, current_wins: int) -> String:
	var newly_unlocked: Array[String] = []
	var car_thresholds := [0, 1, 2, 3, 4, 5, 7, 9, 12]
	var track_thresholds := [0, 2, 4, 6, 8]
	for i in range(1, car_thresholds.size()):
		if previous_wins < car_thresholds[i] and current_wins >= car_thresholds[i]:
			newly_unlocked.append("AUTO: " + CAR_NAMES[i])
	for i in range(1, track_thresholds.size()):
		if previous_wins < track_thresholds[i] and current_wins >= track_thresholds[i]:
			newly_unlocked.append("STRECKE: " + TRACK_NAMES[i])
	if newly_unlocked.is_empty():
		return ""
	return "FREIGESCHALTET: " + "  •  ".join(newly_unlocked)

func _load_best_time() -> void:
	var records := ConfigFile.new()
	if records.load(TRACK_RECORDS_FILE) == OK:
		best_time = maxf(0.0, float(records.get_value("tracks", str(selected_track), 0.0)))
		return
	# Keep an existing legacy record as the first track's starting record.
	best_time = 0.0
	if selected_track == 0 and FileAccess.file_exists(BEST_TIME_FILE):
		var legacy_file := FileAccess.open(BEST_TIME_FILE, FileAccess.READ)
		if legacy_file != null:
			best_time = maxf(0.0, legacy_file.get_as_text().strip_edges().to_float())

func _save_best_time() -> void:
	var records := ConfigFile.new()
	if records.load(TRACK_RECORDS_FILE) != OK:
		records = ConfigFile.new()
	records.set_value("tracks", str(selected_track), best_time)
	records.save(TRACK_RECORDS_FILE)

func _load_career_stats() -> void:
	if not FileAccess.file_exists(CAREER_FILE):
		return
	var file := FileAccess.open(CAREER_FILE, FileAccess.READ)
	if file != null:
		total_wins = maxi(0, file.get_as_text().strip_edges().to_int())

func _load_story_progress() -> void:
	var story := ConfigFile.new()
	if story.load(STORY_FILE) == OK:
		story_mission = clampi(int(story.get_value("campaign", "mission", 0)), 0, STORY_MISSIONS.size())

func _save_story_progress() -> void:
	var story := ConfigFile.new()
	story.set_value("campaign", "mission", story_mission)
	story.save(STORY_FILE)

func _complete_story_mission(finish_position: int, finished_track: int) -> String:
	if story_mission >= STORY_MISSIONS.size():
		return "KAMPAGNE ABGESCHLOSSEN • FREIES RENNEN"
	# Each campaign chapter must be completed on its named track.
	if finished_track != story_mission:
		return "KAMPAGNEN-MISSION OFFEN • BENÖTIGT: " + TRACK_NAMES[story_mission]
	if finish_position > 3:
		return "MISSION NICHT GESCHAFFT • PLATZ 1–3 ERFORDERLICH"
	var completed: String = STORY_MISSIONS[story_mission]
	story_mission += 1
	_save_story_progress()
	if story_mission >= STORY_MISSIONS.size():
		return completed + "\nKAMPAGNE ABGESCHLOSSEN!"
	return completed + "\nNÄCHSTE: " + STORY_MISSIONS[story_mission]

func _save_career_stats() -> void:
	var file := FileAccess.open(CAREER_FILE, FileAccess.WRITE)
	if file != null:
		file.store_string(str(total_wins))
		file.close()

func _load_car_records() -> void:
	var records := ConfigFile.new()
	if records.load(CAR_RECORDS_FILE) != OK:
		return
	for i in range(CAR_NAMES.size()):
		car_best_times[i] = maxf(0.0, float(records.get_value("records", str(i), 0.0)))

func _save_car_records() -> void:
	var records := ConfigFile.new()
	for i in range(CAR_NAMES.size()):
		records.set_value("records", str(i), car_best_times[i])
	records.save(CAR_RECORDS_FILE)

func _load_garage_data() -> void:
	var data := ConfigFile.new()
	if data.load(GARAGE_FILE) != OK:
		return
	garage_credits = maxi(0, int(data.get_value("wallet", "credits", garage_credits)))
	for i in range(CAR_NAMES.size()):
		garage_engine_levels[i] = clampi(int(data.get_value("car_%d" % i, "engine", 0)), 0, 5)
		garage_handling_levels[i] = clampi(int(data.get_value("car_%d" % i, "handling", 0)), 0, 5)
		garage_nitro_levels[i] = clampi(int(data.get_value("car_%d" % i, "nitro", 0)), 0, 5)

func _save_garage_data() -> void:
	var data := ConfigFile.new()
	data.set_value("wallet", "credits", garage_credits)
	for i in range(CAR_NAMES.size()):
		data.set_value("car_%d" % i, "engine", garage_engine_levels[i])
		data.set_value("car_%d" % i, "handling", garage_handling_levels[i])
		data.set_value("car_%d" % i, "nitro", garage_nitro_levels[i])
	data.save(GARAGE_FILE)

func _format_race_time(time_value: float) -> String:
	var minutes := int(time_value) / 60
	var seconds := fmod(time_value, 60.0)
	return "%02d:%05.2f" % [minutes, seconds]

func _build_world() -> void:
	var env := WorldEnvironment.new()
	world_environment = env
	var environment := Environment.new()
	# Use a solid background on mobile for maximum renderer compatibility.
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = TRACK_SKY_COLORS[selected_track]
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = TRACK_AMBIENT_COLORS[selected_track]
	environment.ambient_light_energy = 0.7
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = environment
	add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -28, 0)
	sun.light_energy = 1.4
	sun.shadow_enabled = false
	add_child(sun)

	var road_mat := _material(TRACK_ROAD_COLORS[selected_track], 0.15)
	var shoulder_color: Color = TRACK_SHOULDER_COLORS[selected_track]
	var ground_color: Color = TRACK_GROUND_COLORS[selected_track]
	var shoulder_mat := _material(shoulder_color, 0.25)
	var line_mat := _emission_material(TRACK_GLOW_COLORS[selected_track], 2.2)
	var ground_mat := _material(ground_color, 0.0)
	_box("Ground", Vector3(500, 1, ROAD_LENGTH + 300), Vector3(0, -1.2, -ROAD_LENGTH/2), ground_mat)
	_box("Road", Vector3(ROAD_WIDTH, 0.35, ROAD_LENGTH), Vector3(0, -0.45, -ROAD_LENGTH/2), road_mat)
	_box("Left shoulder", Vector3(2.4, 0.4, ROAD_LENGTH), Vector3(-10.2, -0.35, -ROAD_LENGTH/2), shoulder_mat)
	_box("Right shoulder", Vector3(2.4, 0.4, ROAD_LENGTH), Vector3(10.2, -0.35, -ROAD_LENGTH/2), shoulder_mat)
	# Layered road markings: dashed lane dividers plus illuminated edge lines.
	var lane_mat := _material(Color(0.82, 0.88, 0.94), 0.18)
	for z in range(18, int(ROAD_LENGTH) - 18, 28):
		_box("Lane dash L %d" % z, Vector3(0.13, 0.035, 7.0), Vector3(-2.95, -0.245, -float(z)), lane_mat)
		_box("Lane dash R %d" % z, Vector3(0.13, 0.035, 7.0), Vector3(2.95, -0.245, -float(z)), lane_mat)
	_box("Center lane markers", Vector3(0.10, 0.035, ROAD_LENGTH - 24.0), Vector3(0, -0.25, -ROAD_LENGTH / 2.0), line_mat)
	_box("Edge glow L", Vector3(0.12, 0.08, ROAD_LENGTH), Vector3(-8.8, -0.22, -ROAD_LENGTH / 2.0), line_mat)
	_box("Edge glow R", Vector3(0.12, 0.08, ROAD_LENGTH), Vector3(8.8, -0.22, -ROAD_LENGTH / 2.0), line_mat)
	var grid_mat := _material(Color(0.92, 0.94, 1.0), 0.12)
	for grid_row in range(4):
		for grid_col in range(6):
			var grid_x := -7.0 + float(grid_col) * 2.8
			var grid_z := 10.0 + float(grid_row) * 5.0
			_box("Starting grid %d %d" % [grid_row, grid_col], Vector3(1.25, 0.045, 2.1), Vector3(grid_x, -0.235, grid_z), grid_mat)
	track_scenery_root = Node3D.new()
	track_scenery_root.name = "TrackScenery"
	add_child(track_scenery_root)
	for z in range(0, int(ROAD_LENGTH), 240):
		if selected_track == 0:
			_build_city_block(float(z))
			if z % 480 == 0:
				_build_streetlights(float(z))
		else:
			_build_track_scenery(float(z))

func _apply_track_theme() -> void:
	if world_environment == null:
		return
	world_environment.environment.background_color = TRACK_SKY_COLORS[selected_track]
	world_environment.environment.ambient_light_color = TRACK_AMBIENT_COLORS[selected_track]
	var road := get_node_or_null("Road") as MeshInstance3D
	var ground := get_node_or_null("Ground") as MeshInstance3D
	var left_shoulder := get_node_or_null("Left shoulder") as MeshInstance3D
	var right_shoulder := get_node_or_null("Right shoulder") as MeshInstance3D
	var glow_color: Color = TRACK_GLOW_COLORS[selected_track]
	if road != null:
		road.material_override = _material(TRACK_ROAD_COLORS[selected_track], 0.15)
	if ground != null:
		ground.material_override = _material(TRACK_GROUND_COLORS[selected_track], 0.0)
	var shoulder_material := _material(TRACK_SHOULDER_COLORS[selected_track], 0.25)
	if left_shoulder != null:
		left_shoulder.material_override = shoulder_material
	if right_shoulder != null:
		right_shoulder.material_override = shoulder_material
	var glow_material := _emission_material(glow_color, 2.2)
	for node_name in ["Center lane markers", "Edge glow L", "Edge glow R"]:
		var marker := get_node_or_null(node_name) as MeshInstance3D
		if marker != null:
			marker.material_override = glow_material

func _rebuild_track_scenery() -> void:
	if track_scenery_root != null:
		track_scenery_root.queue_free()
	track_scenery_root = Node3D.new()
	track_scenery_root.name = "TrackScenery"
	add_child(track_scenery_root)
	for z in range(0, int(ROAD_LENGTH), 240):
		if selected_track == 0:
			_build_city_block(float(z))
			if z % 480 == 0:
				_build_streetlights(float(z))
		else:
			_build_track_scenery(float(z))

func _build_track_scenery(z: float) -> void:
	for side in [-1.0, 1.0]:
		var x := float(side) * randf_range(19.0, 31.0)
		var rail_color: Color = TRACK_SHOULDER_COLORS[selected_track].lightened(0.18)
		var rail_mat := _material(rail_color, 0.62)
		var rail_glow := _emission_material(TRACK_GLOW_COLORS[selected_track], 1.15)
		_box_at(track_scenery_root, "Track safety barrier", Vector3(0.42, 0.9, 28.0), Vector3(float(side) * 11.6, 0.15, -z - 12.0), rail_mat)
		for marker_z in [-3.0, -15.0, -27.0]:
			_box_at(track_scenery_root, "Barrier reflector", Vector3(0.12, 0.18, 0.55), Vector3(float(side) * 11.34, 0.32, -z + marker_z), rail_glow)
		if selected_track == 1:
			var rock_mat := _material(Color(randf_range(0.28, 0.48), randf_range(0.13, 0.23), randf_range(0.055, 0.11)), 0.0)
			var rock := _box_at(track_scenery_root, "Desert rock", Vector3(randf_range(7.0, 13.0), randf_range(8.0, 22.0), randf_range(9.0, 17.0)), Vector3(x, 3.5, -z), rock_mat)
			rock.rotation.y = randf_range(-0.4, 0.4)
			var dune_mat := _material(Color(0.52, 0.32, 0.14), 0.0)
			_box_at(track_scenery_root, "Sand dune", Vector3(18.0, 2.0, 24.0), Vector3(x + side * 8.0, -0.15, -z - 18.0), dune_mat)
			if z > 0.0 and int(z) % 480 == 0:
				var cactus_mat := _material(Color(0.16, 0.31, 0.13), 0.0)
				_box_at(track_scenery_root, "Desert cactus", Vector3(0.75, 5.2, 0.75), Vector3(x + side * 5.0, 2.6, -z - 5.0), cactus_mat)
				_box_at(track_scenery_root, "Cactus arm", Vector3(2.2, 0.55, 0.65), Vector3(x + side * 5.9, 3.0, -z - 5.0), cactus_mat)
		elif selected_track == 2:
			var trunk_mat := _material(Color(0.18, 0.24, 0.29), 0.0)
			var ice_mat := _material(Color(0.58, 0.82, 0.94), 0.12)
			_box_at(track_scenery_root, "Frost tree trunk", Vector3(0.8, 5.0, 0.8), Vector3(x, 2.2, -z), trunk_mat)
			var crown := MeshInstance3D.new()
			crown.name = "Frost tree crown"
			var cone := CylinderMesh.new()
			cone.top_radius = 0.0
			cone.bottom_radius = 4.2
			cone.height = 10.0
			crown.mesh = cone
			crown.position = Vector3(x, 8.0, -z)
			crown.material_override = ice_mat
			track_scenery_root.add_child(crown)
			if z > 0.0 and int(z) % 480 == 0:
				var crystal := MeshInstance3D.new()
				crystal.name = "Ice crystal landmark"
				var crystal_mesh := PrismMesh.new()
				crystal_mesh.size = Vector3(3.0, 8.0, 2.0)
				crystal.mesh = crystal_mesh
				crystal.position = Vector3(x + side * 6.0, 3.8, -z - 8.0)
				crystal.rotation_degrees = Vector3(0, 24.0, 8.0)
				crystal.material_override = _emission_material(Color(0.35, 0.78, 1.0), 1.3)
				track_scenery_root.add_child(crystal)
		elif selected_track == 3:
			var sea_mat := _material(Color(0.015, 0.28, 0.34), 0.28)
			_box_at(track_scenery_root, "Coastal ocean", Vector3(34.0, 0.5, 30.0), Vector3(float(side) * 34.0, -0.65, -z - 12.0), sea_mat)
			var cliff_mat := _material(Color(0.34, 0.27, 0.18), 0.08)
			var cliff := _box_at(track_scenery_root, "Coastal cliff", Vector3(randf_range(9.0, 15.0), randf_range(9.0, 19.0), 25.0), Vector3(x, 4.0, -z - 10.0), cliff_mat)
			cliff.rotation.z = randf_range(-0.12, 0.12)
			var palm_mat := _material(Color(0.28, 0.18, 0.09), 0.0)
			_box_at(track_scenery_root, "Palm trunk", Vector3(0.48, 8.0, 0.48), Vector3(x + side * 5.0, 3.4, -z), palm_mat)
			var leaf_mat := _material(Color(0.08, 0.38, 0.19), 0.0)
			for leaf in range(5):
				var frond := _box_at(track_scenery_root, "Palm frond", Vector3(0.22, 0.16, 5.8), Vector3(x + side * 5.0, 7.3, -z), leaf_mat)
				frond.rotation.y = float(leaf) * TAU / 5.0
				frond.rotation.x = -0.18
			if z > 0.0 and int(z) % 480 == 0:
				var beacon_mat := _emission_material(Color(0.1, 0.95, 0.82), 2.4)
				_box_at(track_scenery_root, "Coastal route beacon", Vector3(0.35, 7.0, 0.35), Vector3(x + side * 8.0, 3.5, -z - 7.0), beacon_mat)
		else:
			var basalt_mat := _material(Color(0.075, 0.045, 0.05), 0.18)
			var basalt := _box_at(track_scenery_root, "Volcanic basalt", Vector3(randf_range(8.0, 15.0), randf_range(10.0, 24.0), randf_range(10.0, 20.0)), Vector3(x, 4.5, -z), basalt_mat)
			basalt.rotation.y = randf_range(-0.55, 0.55)
			var lava_mat := _emission_material(Color(1.0, 0.12, 0.015), 2.8)
			_box_at(track_scenery_root, "Lava fissure", Vector3(randf_range(4.0, 8.0), 0.12, 18.0), Vector3(x + side * 7.0, -0.48, -z - 9.0), lava_mat)
			var smoke_mat := _material(Color(0.12, 0.075, 0.075), 0.0)
			var plume := _box_at(track_scenery_root, "Volcanic smoke plume", Vector3(3.5, randf_range(12.0, 22.0), 3.5), Vector3(x - side * 4.0, 10.0, -z - 6.0), smoke_mat)
			plume.rotation.z = randf_range(-0.16, 0.16)
			if z > 0.0 and int(z) % 480 == 0:
				var vent_mat := _emission_material(Color(1.0, 0.22, 0.025), 3.5)
				_box_at(track_scenery_root, "Lava vent", Vector3(2.8, 0.35, 2.8), Vector3(x + side * 6.0, 0.0, -z - 8.0), vent_mat)

func _build_streetlights(z: float) -> void:
	var pole_mat := _material(Color(0.035, 0.055, 0.09), 0.72)
	var lamp_mat := _emission_material(Color(0.12, 0.78, 1.0), 3.2)
	for side in [-1.0, 1.0]:
		var x: float = float(side) * 11.8
		_box_at(track_scenery_root, "Streetlight pole", Vector3(0.22, 8.5, 0.22), Vector3(x, 3.0, -z), pole_mat)
		_box_at(track_scenery_root, "Streetlight arm", Vector3(2.2, 0.18, 0.18), Vector3(x - side * 0.9, 7.1, -z), pole_mat)
		_box_at(track_scenery_root, "Neon streetlight", Vector3(1.25, 0.16, 0.48), Vector3(x - side * 1.65, 7.0, -z), lamp_mat)

func _build_city_block(z: float) -> void:
	for side in [-1.0, 1.0]:
		var h := randf_range(14.0, 55.0)
		var w := randf_range(8.0, 19.0)
		var d := randf_range(12.0, 25.0)
		var x: float = float(side) * randf_range(18.0, 36.0)
		var building_mat := _material(Color(randf_range(0.025,0.07), randf_range(0.035,0.08), randf_range(0.09,0.19)), 0.3)
		_box_at(track_scenery_root, "Tower", Vector3(w,h,d), Vector3(x,h/2-0.8,-z), building_mat)
		var glow := _emission_material([Color(0.0,0.65,1.0),Color(1.0,0.08,0.55),Color(0.55,0.2,1.0)].pick_random(), 1.5)
		# A bold sign and a small set of lit window bands give each tower a readable silhouette.
		_box_at(track_scenery_root, "Neon facade", Vector3(w * 0.62, h * 0.68, 0.08), Vector3(x, h * 0.52, -z - d / 2.0 - 0.06), glow)
		var window_mat := _emission_material(Color(0.12, 0.55, 0.82) if randf() > 0.35 else Color(0.92, 0.18, 0.58), 0.85)
		for floor_index in range(1, 4):
			var window_y := h * float(floor_index) * 0.2
			_box_at(track_scenery_root, "Tower window band", Vector3(w * 0.72, 0.16, 0.1), Vector3(x, window_y, -z - d / 2.0 - 0.13), window_mat)
		var roof_mat := _material(Color(0.025, 0.035, 0.07), 0.65)
		_box_at(track_scenery_root, "Tower rooftop", Vector3(w * 0.72, 0.35, d * 0.72), Vector3(x, h + 0.18, -z), roof_mat)
		if h > 32.0:
			_box_at(track_scenery_root, "Tower antenna", Vector3(0.16, 4.5, 0.16), Vector3(x, h + 2.5, -z), glow)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "PlayerCar"
	player.position = Vector3(0, 0.65, 4)
	add_child(player)
	car_style_root = Node3D.new()
	car_style_root.name = "ImportedVehicleModel"
	player.add_child(car_style_root)
	if _load_supercar_model(selected_car):
		return
	var paint := _material(CAR_COLORS[selected_car], 0.82)
	var dark := _material(Color(0.008, 0.014, 0.026), 0.9)
	var glass := _material(Color(0.012, 0.055, 0.085), 0.92)
	var carbon := _material(Color(0.035, 0.045, 0.06), 0.72)
	var chrome := _material(Color(0.42, 0.52, 0.62), 0.92)
	var headlight := _emission_material(Color(0.55, 0.9, 1.0), 3.2)
	var rear_light := _emission_material(Color(1.0, 0.018, 0.045), 3.0)
	_box_at(player, "Cabin", Vector3(1.48, 0.62, 1.88), Vector3(0, 0.49, -0.22), glass)
	_box_at(player, "Roof panel", Vector3(1.25, 0.09, 0.9), Vector3(0, 0.84, -0.18), paint)
	_box_at(player, "Front bumper", Vector3(2.08, 0.25, 0.3), Vector3(0, -0.12, -2.12), dark)
	_box_at(player, "Front splitter", Vector3(2.32, 0.09, 0.48), Vector3(0, -0.28, -2.13), carbon)
	_box_at(player, "Rear diffuser", Vector3(1.9, 0.18, 0.42), Vector3(0, -0.22, 2.08), carbon)
	_box_at(player, "Rear bumper", Vector3(2.05, 0.22, 0.26), Vector3(0, -0.08, 2.12), paint)
	for side in [-1.0, 1.0]:
		_box_at(player, "Front fender", Vector3(0.3, 0.24, 1.22), Vector3(side * 0.91, 0.23, -1.25), paint)
		_box_at(player, "Rear haunch", Vector3(0.32, 0.25, 1.18), Vector3(side * 0.91, 0.22, 1.24), paint)
		_box_at(player, "Side skirt", Vector3(0.13, 0.19, 2.35), Vector3(side * 1.04, -0.19, 0.0), carbon)
		_box_at(player, "Side intake", Vector3(0.035, 0.22, 0.62), Vector3(side * 1.075, 0.02, 0.48), dark)
		_box_at(player, "Mirror stem", Vector3(0.12, 0.12, 0.18), Vector3(side * 0.82, 0.52, -0.88), carbon)
		_box_at(player, "Mirror", Vector3(0.2, 0.12, 0.28), Vector3(side * 0.92, 0.58, -0.88), paint)
		for wz in [-1.38, 1.38]:
			_build_detailed_wheel(player, side * 1.06, wz, dark, chrome, rear_light)
	_box_at(player, "Windshield brow", Vector3(1.42, 0.08, 0.16), Vector3(0, 0.78, -1.12), dark)
	_box_at(player, "Rear glass", Vector3(1.25, 0.06, 0.62), Vector3(0, 0.76, 0.62), glass)
	_build_headlamp(player, "Headlight L", -0.65, -2.13, headlight)
	_build_headlamp(player, "Headlight R", 0.65, -2.13, headlight)
	_build_rear_lightbar(player, rear_light, 1.55, 2.19)
	_build_exhaust_tip(player, -0.62, 2.22, chrome, dark)
	_build_exhaust_tip(player, 0.62, 2.22, chrome, dark)
	_box_at(player, "Rear spoiler", Vector3(2.08, 0.12, 0.42), Vector3(0, 0.91, 1.72), carbon)
	_box_at(player, "Spoiler support L", Vector3(0.1, 0.42, 0.12), Vector3(-0.72, 0.68, 1.72), carbon)
	_box_at(player, "Spoiler support R", Vector3(0.1, 0.42, 0.12), Vector3(0.72, 0.68, 1.72), carbon)
	_box_at(player, "Hood center crease", Vector3(0.045, 0.035, 1.15), Vector3(0, 0.39, -1.22), headlight)
	car_style_root.name = "VehicleSpecificDesign"
	_apply_car_appearance()

func _build_sculpted_body(parent: Node3D, paint: StandardMaterial3D) -> void:
	var shell := MeshInstance3D.new()
	shell.name = "Sculpted tapered GT body"
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Each station is (longitudinal position, half-width, upper body height).
	# The three garage cars now use different body proportions, not only different paint.
	var stations: Array[Vector3] = []
	match selected_car:
		0: # NEON GT: balanced, tapered street racer
			stations = [
				Vector3(-2.16, 0.72, 0.16), Vector3(-1.82, 0.91, 0.30),
				Vector3(-1.18, 1.02, 0.37), Vector3(-0.35, 1.055, 0.40),
				Vector3(0.72, 1.04, 0.39), Vector3(1.48, 0.98, 0.34),
				Vector3(1.92, 0.88, 0.27), Vector3(2.16, 0.70, 0.18)
			]
		1: # VORTEX: longer and wider low-slung supercar
			stations = [
				Vector3(-2.42, 0.76, 0.13), Vector3(-2.02, 0.98, 0.25),
				Vector3(-1.32, 1.12, 0.31), Vector3(-0.42, 1.15, 0.33),
				Vector3(0.82, 1.14, 0.32), Vector3(1.72, 1.08, 0.29),
				Vector3(2.16, 0.96, 0.23), Vector3(2.42, 0.78, 0.15)
			]
		2: # PHANTOM: shorter, narrower coupe with raised shoulders
			stations = [
				Vector3(-1.98, 0.68, 0.18), Vector3(-1.68, 0.84, 0.32),
				Vector3(-1.08, 0.94, 0.43), Vector3(-0.28, 0.98, 0.46),
				Vector3(0.62, 0.96, 0.44), Vector3(1.28, 0.91, 0.39),
				Vector3(1.72, 0.80, 0.30), Vector3(1.98, 0.66, 0.19)
			]
		_:
			stations = [
				Vector3(-2.16, 0.72, 0.16), Vector3(-1.82, 0.91, 0.30),
				Vector3(-1.18, 1.02, 0.37), Vector3(-0.35, 1.055, 0.40),
				Vector3(0.72, 1.04, 0.39), Vector3(1.48, 0.98, 0.34),
				Vector3(1.92, 0.88, 0.27), Vector3(2.16, 0.70, 0.18)
			]
	var rings: Array = []
	for station in stations:
		var z: float = station.x
		var half_width: float = station.y
		var top: float = station.z
		var bevel: float = minf(0.16, minf(half_width * 0.22, (top + 0.16) * 0.22))
		var ring: Array[Vector3] = [
			Vector3(-half_width + bevel, -0.16, z),
			Vector3(-half_width, -0.16 + bevel, z),
			Vector3(-half_width, top - bevel, z),
			Vector3(-half_width + bevel, top, z),
			Vector3(half_width - bevel, top, z),
			Vector3(half_width, top - bevel, z),
			Vector3(half_width, -0.16 + bevel, z),
			Vector3(half_width - bevel, -0.16, z)
		]
		rings.append(ring)
	for station_index in range(rings.size() - 1):
		var front: Array = rings[station_index]
		var rear: Array = rings[station_index + 1]
		for edge_index in range(8):
			var next_index := (edge_index + 1) % 8
			surface.add_vertex(front[edge_index])
			surface.add_vertex(front[next_index])
			surface.add_vertex(rear[next_index])
			surface.add_vertex(front[edge_index])
			surface.add_vertex(rear[next_index])
			surface.add_vertex(rear[edge_index])
	# Close the nose and tail so the shell has no open ends.
	var front_center := Vector3(0.0, 0.02, stations[0].x)
	var rear_center := Vector3(0.0, 0.02, stations[stations.size() - 1].x)
	var first_ring: Array = rings[0]
	var last_ring: Array = rings[rings.size() - 1]
	for edge_index in range(8):
		var next_index := (edge_index + 1) % 8
		surface.add_vertex(front_center)
		surface.add_vertex(first_ring[next_index])
		surface.add_vertex(first_ring[edge_index])
		surface.add_vertex(rear_center)
		surface.add_vertex(last_ring[edge_index])
		surface.add_vertex(last_ring[next_index])
	surface.generate_normals()
	shell.mesh = surface.commit()
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	shell.material_override = paint
	parent.add_child(shell)

func _build_detailed_wheel(parent: Node3D, x: float, z: float, tire_mat: Material, rim_mat: Material, brake_mat: Material) -> void:
	var tire := MeshInstance3D.new()
	tire.name = "Wheel"
	var tire_mesh := CylinderMesh.new()
	tire_mesh.top_radius = 0.43
	tire_mesh.bottom_radius = 0.43
	tire_mesh.height = 0.3
	tire_mesh.radial_segments = 20
	tire.mesh = tire_mesh
	tire.rotation.z = PI / 2.0
	tire.position = Vector3(x, -0.02, z)
	tire.material_override = tire_mat
	parent.add_child(tire)
	var rim := MeshInstance3D.new()
	rim.name = "Alloy rim"
	var rim_mesh := CylinderMesh.new()
	rim_mesh.top_radius = 0.285
	rim_mesh.bottom_radius = 0.285
	rim_mesh.height = 0.315
	rim_mesh.radial_segments = 16
	rim.mesh = rim_mesh
	rim.rotation.z = PI / 2.0
	rim.position = Vector3(x + signf(x) * 0.012, -0.02, z)
	rim.material_override = rim_mat
	parent.add_child(rim)
	var hub := MeshInstance3D.new()
	hub.name = "Wheel hub"
	var hub_mesh := CylinderMesh.new()
	hub_mesh.top_radius = 0.09
	hub_mesh.bottom_radius = 0.09
	hub_mesh.height = 0.33
	hub_mesh.radial_segments = 12
	hub.mesh = hub_mesh
	hub.rotation.z = PI / 2.0
	hub.position = Vector3(x + signf(x) * 0.025, -0.02, z)
	hub.material_override = brake_mat
	parent.add_child(hub)
	# Visible brake rotor, five alloy spokes and a contrasting brake caliper.
	var rotor := MeshInstance3D.new()
	rotor.name = "Ventilated brake rotor"
	var rotor_mesh := CylinderMesh.new()
	rotor_mesh.top_radius = 0.32
	rotor_mesh.bottom_radius = 0.32
	rotor_mesh.height = 0.045
	rotor_mesh.radial_segments = 24
	rotor.mesh = rotor_mesh
	rotor.rotation.z = PI / 2.0
	rotor.position = Vector3(x + signf(x) * 0.105, -0.02, z)
	rotor.material_override = _material(Color(0.16, 0.19, 0.24), 0.78)
	parent.add_child(rotor)
	for spoke_index in range(5):
		var angle := TAU * float(spoke_index) / 5.0
		var spoke := MeshInstance3D.new()
		spoke.name = "Alloy spoke %d" % (spoke_index + 1)
		var spoke_mesh := BoxMesh.new()
		spoke_mesh.size = Vector3(0.06, 0.25, 0.075)
		spoke.mesh = spoke_mesh
		spoke.rotation.x = angle
		spoke.position = Vector3(x + signf(x) * 0.18, -0.02 + sin(angle) * 0.105, z + cos(angle) * 0.105)
		spoke.material_override = rim_mat
		parent.add_child(spoke)
	var caliper := MeshInstance3D.new()
	caliper.name = "Brake caliper"
	var caliper_mesh := BoxMesh.new()
	caliper_mesh.size = Vector3(0.09, 0.24, 0.13)
	caliper.mesh = caliper_mesh
	caliper.position = Vector3(x + signf(x) * 0.205, 0.13, z - 0.18)
	caliper.material_override = brake_mat
	parent.add_child(caliper)


func _build_exhaust_tip(parent: Node3D, x: float, z: float, metal: Material, inner: Material) -> void:
	var rim := MeshInstance3D.new()
	rim.name = "Machined exhaust outlet"
	var tube := CylinderMesh.new()
	tube.top_radius = 0.115
	tube.bottom_radius = 0.14
	tube.height = 0.2
	tube.radial_segments = 20
	rim.mesh = tube
	rim.position = Vector3(x, -0.12, z)
	rim.rotation.x = PI / 2.0
	rim.material_override = metal
	parent.add_child(rim)
	var core := MeshInstance3D.new()
	core.name = "Dark exhaust bore"
	var bore := CylinderMesh.new()
	bore.top_radius = 0.082
	bore.bottom_radius = 0.082
	bore.height = 0.012
	bore.radial_segments = 20
	core.mesh = bore
	core.position = Vector3(x, -0.12, z - 0.105)
	core.rotation.x = PI / 2.0
	core.material_override = inner
	parent.add_child(core)

func _build_rear_lightbar(parent: Node3D, glow: Material, width: float, z: float) -> void:
	var lamp := MeshInstance3D.new()
	lamp.name = "Sculpted rear LED lightbar"
	var lens := CapsuleMesh.new()
	lens.radius = 0.055
	lens.height = width
	lens.radial_segments = 12
	lens.rings = 4
	lamp.mesh = lens
	lamp.position = Vector3(0, 0.2, z)
	lamp.rotation.z = PI / 2.0
	lamp.material_override = glow
	parent.add_child(lamp)

func _build_headlamp(parent: Node3D, part_name: String, x: float, z: float, glow: Material) -> void:
	var lamp := MeshInstance3D.new()
	lamp.name = part_name
	var lens := CapsuleMesh.new()
	lens.radius = 0.065
	lens.height = 0.42
	lens.radial_segments = 12
	lens.rings = 4
	lamp.mesh = lens
	lamp.position = Vector3(x, 0.2, z)
	lamp.rotation.z = PI / 2.0
	lamp.scale = Vector3(1.0, 1.0, 0.72)
	lamp.material_override = glow
	parent.add_child(lamp)

func _build_rivals() -> void:
	var player_car_selection := selected_car
	# Five different licensed supercars populate each race instead of repeating
	# the same three opponents. Keep the pack light enough for Android GPUs.
	var rival_model_indices := [1, 2, 3, 4, 5]
	var colors := [Color(0.95, 0.12, 0.22), Color(1.0, 0.58, 0.04), Color(0.45, 0.18, 0.95), Color(0.12, 0.78, 0.88), Color(0.78, 0.82, 0.9)]
	var lanes := [-4.2, 0.0, 4.2, -4.2, 4.2]
	for i in range(rival_model_indices.size()):
		var model_index: int = rival_model_indices[i]
		var rival := Node3D.new()
		rival.name = "Rival_%d" % (i + 1)
		rival.position = Vector3(lanes[i], 0.65, -32.0 - i * 24.0)
		rival_base_x.append(lanes[i])
		add_child(rival)
		var paint := _material(colors[i], 0.78)
		var glass := _material(Color(0.018, 0.065, 0.1), 0.9)
		var aero := _material(Color(0.01, 0.018, 0.03), 0.86)
		var trim := _material(Color(0.5, 0.58, 0.66), 0.9)
		var glow := _emission_material(colors[i].lightened(0.3), 2.5)
		# Use a different imported high-detail GLB for every AI opponent.
		# Retain the procedural fallback only when an imported asset is unavailable.
		if _add_supercar_model(rival, model_index):
			rivals.append(rival)
			continue
		selected_car = model_index
		_build_sculpted_body(rival, paint)
		var rival_body := rival.get_node("Sculpted tapered GT body") as MeshInstance3D
		rival_body.name = "Sculpted rival body"
		_build_rival_canopy(rival, glass, model_index)
		_box_at(rival, "Hood", Vector3(1.72, 0.14, 1.3), Vector3(0, 0.28, -1.25), paint)
		_box_at(rival, "Front splitter", Vector3(2.18, 0.1, 0.42), Vector3(0, -0.24, -2.02), aero)
		_box_at(rival, "Rear wing", Vector3(2.08, 0.13, 0.42), Vector3(0, 0.82, 1.7), aero)
		for side in [-1.0, 1.0]:
			_box_at(rival, "Side skirt", Vector3(0.12, 0.16, 2.35), Vector3(side * 1.0, -0.18, 0), aero)
			for wz in [-1.3, 1.3]:
				_build_detailed_wheel(rival, side * 1.0, wz, aero, trim, glow)
		_build_headlamp(rival, "Headlight L", -0.62, -2.1, glow)
		_build_headlamp(rival, "Headlight R", 0.62, -2.1, glow)
		_build_rear_lightbar(rival, _emission_material(Color(1, 0.02, 0.04), 2.8), 1.35, 2.1)
		_build_exhaust_tip(rival, -0.55, 2.13, trim, aero)
		_build_exhaust_tip(rival, 0.55, 2.13, trim, aero)
		if model_index == 1:
			_box_at(rival, "Rally roof intake", Vector3(0.62, 0.22, 0.68), Vector3(0, 0.83, -0.18), aero)
		elif model_index == 2:
			_box_at(rival, "Prototype spine", Vector3(0.18, 0.28, 2.35), Vector3(0, 0.82, 0.05), aero)
		rivals.append(rival)
	selected_car = player_car_selection


func _build_rival_canopy(parent: Node3D, glass: StandardMaterial3D, design: int) -> void:
	# A sloped, tapered glass canopy gives the AI cars a more recognisable roofline.
	var stations: Array[Vector3]
	match design:
		0:
			stations = [Vector3(-1.22, 0.62, 0.88), Vector3(-0.72, 0.76, 1.05), Vector3(0.55, 0.73, 1.02), Vector3(1.02, 0.58, 0.82)]
		1:
			stations = [Vector3(-1.34, 0.66, 0.78), Vector3(-0.86, 0.80, 0.94), Vector3(0.62, 0.78, 0.92), Vector3(1.16, 0.62, 0.76)]
		_:
			stations = [Vector3(-1.10, 0.60, 0.94), Vector3(-0.62, 0.74, 1.14), Vector3(0.48, 0.72, 1.12), Vector3(0.96, 0.56, 0.90)]
	var rings: Array = []
	for station in stations:
		var z: float = station.x
		var half_width: float = station.y
		var roof_y: float = station.z
		rings.append([
			Vector3(-half_width, 0.38, z),
			Vector3(-half_width * 0.72, roof_y, z + 0.08),
			Vector3(half_width * 0.72, roof_y, z + 0.08),
			Vector3(half_width, 0.38, z)
		])
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for station_index in range(rings.size() - 1):
		var front: Array = rings[station_index]
		var rear: Array = rings[station_index + 1]
		for edge_index in range(4):
			var next_index := (edge_index + 1) % 4
			surface.add_vertex(front[edge_index])
			surface.add_vertex(front[next_index])
			surface.add_vertex(rear[next_index])
			surface.add_vertex(front[edge_index])
			surface.add_vertex(rear[next_index])
			surface.add_vertex(rear[edge_index])
	surface.generate_normals()
	var canopy := MeshInstance3D.new()
	canopy.name = "Sculpted rival canopy"
	canopy.mesh = surface.commit()
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	canopy.material_override = glass
	parent.add_child(canopy)

func _build_finish_gate() -> void:
	var gate_mat := _emission_material(Color(0.0, 0.9, 1.0), 3.0)
	_box("Finish arch top", Vector3(ROAD_WIDTH, 0.65, 0.8), Vector3(0, 8.0, FINISH_Z), gate_mat)
	_box("Finish post L", Vector3(0.7, 8.0, 0.8), Vector3(-8.2, 4.0, FINISH_Z), gate_mat)
	_box("Finish post R", Vector3(0.7, 8.0, 0.8), Vector3(8.2, 4.0, FINISH_Z), gate_mat)

func _build_checkpoint_gates() -> void:
	var gate_mat := _emission_material(Color(1.0, 0.18, 0.72), 2.4)
	for i in range(checkpoint_positions.size()):
		var z: float = checkpoint_positions[i]
		_box("Checkpoint %d top" % (i + 1), Vector3(ROAD_WIDTH, 0.32, 0.45), Vector3(0, 6.2, z), gate_mat)
		_box("Checkpoint %d left" % (i + 1), Vector3(0.38, 6.2, 0.45), Vector3(-8.1, 3.1, z), gate_mat)
		_box("Checkpoint %d right" % (i + 1), Vector3(0.38, 6.2, 0.45), Vector3(8.1, 3.1, z), gate_mat)

func _build_camera() -> void:
	camera_rig = Node3D.new()
	add_child(camera_rig)
	race_camera = Camera3D.new()
	race_camera.position = Vector3(0, 6.0, 14.0)
	race_camera.fov = 84
	camera_rig.add_child(race_camera)
	race_camera.make_current()
	race_camera.look_at(Vector3(0, 0.5, -30), Vector3.UP)

func _build_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	var panel := PanelContainer.new()
	panel.position = Vector2(24,20)
	panel.custom_minimum_size = Vector2(250,125)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.012, 0.025, 0.055, 0.88)
	panel_style.border_color = Color(0.0, 0.78, 1.0, 0.9)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(10)
	panel_style.content_margin_left = 14
	panel_style.content_margin_right = 14
	panel_style.content_margin_top = 10
	panel_style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", panel_style)
	hud.add_child(panel)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	var track_name_label := Label.new()
	track_name_label.text = TRACK_NAMES[selected_track] + "  /  CIRCUIT " + "%02d" % (selected_track + 1)
	track_name_label.add_theme_font_size_override("font_size", 13)
	track_name_label.add_theme_color_override("font_color", TRACK_GLOW_COLORS[selected_track])
	stack.add_child(track_name_label)
	speed_label = Label.new()
	speed_label.add_theme_font_size_override("font_size",34)
	speed_label.add_theme_color_override("font_color", Color(0.2, 0.92, 1.0))
	speed_label.text = "000 KM/H"
	stack.add_child(speed_label)
	distance_label = Label.new()
	distance_label.text = "DISTANZ  /  0.0 KM"
	distance_label.add_theme_color_override("font_color", Color(0.78, 0.88, 0.96))
	stack.add_child(distance_label)
	timer_label = Label.new()
	timer_label.text = "ZEIT  /  00:00.00"
	timer_label.add_theme_color_override("font_color", Color(0.78, 0.88, 0.96))
	stack.add_child(timer_label)
	best_time_label = Label.new()
	best_time_label.text = "BESTZEIT  /  " + (_format_race_time(best_time) if best_time > 0.0 else "--:--.--")
	best_time_label.add_theme_color_override("font_color", Color(1.0, 0.78, 0.24))
	stack.add_child(best_time_label)
	nitro_bar = ProgressBar.new()
	nitro_bar.max_value = 100
	nitro_bar.value = 100
	nitro_bar.custom_minimum_size = Vector2(210,18)
	var nitro_fill := StyleBoxFlat.new()
	nitro_fill.bg_color = Color(0.0, 0.82, 1.0)
	nitro_bar.add_theme_stylebox_override("fill", nitro_fill)
	var nitro_background := StyleBoxFlat.new()
	nitro_background.bg_color = Color(0.035, 0.07, 0.12)
	nitro_bar.add_theme_stylebox_override("background", nitro_background)
	stack.add_child(nitro_bar)
	# Native touch controls: press and hold to drive on phones/tablets.
	if mobile_controls:
		# Keep steering available even on phones without a reliable accelerometer.
		_add_touch_button("◀", "steer_left", Vector2(24, -116), Vector2(84, 76), Vector2(0, 1))
		_add_touch_button("▶", "steer_right", Vector2(118, -116), Vector2(84, 76), Vector2(0, 1))
		_add_touch_button("BRAKE", "brake", Vector2(-196, -116), Vector2(84, 76), Vector2(1, 1))
		_add_touch_button("NITRO", "nitro", Vector2(-100, -116), Vector2(84, 76), Vector2(1, 1))
	else:
		_add_touch_button("◀", "steer_left", Vector2(24, -116), Vector2(84, 76), Vector2(0, 1))
		_add_touch_button("▶", "steer_right", Vector2(118, -116), Vector2(84, 76), Vector2(0, 1))
		_add_touch_button("BRAKE", "brake", Vector2(-292, -116), Vector2(84, 76), Vector2(1, 1))
		_add_touch_button("GAS", "accelerate", Vector2(-196, -116), Vector2(84, 76), Vector2(1, 1))
		_add_touch_button("NITRO", "nitro", Vector2(-100, -116), Vector2(84, 76), Vector2(1, 1))
	var help := Label.new()
	help.anchor_left = 0.5
	help.anchor_top = 1.0
	help.anchor_right = 0.5
	help.anchor_bottom = 1.0
	help.offset_left = -220
	help.offset_top = -48
	help.offset_right = 220
	help.offset_bottom = -12
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.text = "LENKEN MIT TASTEN ODER NEIGEN   •   GAS AUTOMATISCH"
	hud.add_child(help)
	position_label = Label.new()
	position_label.anchor_left = 1.0
	position_label.anchor_right = 1.0
	position_label.offset_left = -220
	position_label.offset_right = -24
	position_label.offset_top = 24
	position_label.offset_bottom = 64
	position_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	position_label.add_theme_font_size_override("font_size", 26)
	position_label.add_theme_color_override("font_color", Color(1.0, 0.78, 0.24))
	position_label.text = "POSITION  /  1ST"
	hud.add_child(position_label)
	checkpoint_label = Label.new()
	checkpoint_label.position = Vector2(24, 154)
	checkpoint_label.text = "CHECKPOINT  0 / 3"
	checkpoint_label.add_theme_font_size_override("font_size", 16)
	hud.add_child(checkpoint_label)
	countdown_label = Label.new()
	countdown_label.anchor_left = 0.5
	countdown_label.anchor_right = 0.5
	countdown_label.anchor_top = 0.28
	countdown_label.anchor_bottom = 0.52
	countdown_label.offset_left = -180
	countdown_label.offset_right = 180
	countdown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	countdown_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	countdown_label.add_theme_font_size_override("font_size", 76)
	countdown_label.add_theme_color_override("font_color", Color(0.1, 0.9, 1.0))
	countdown_label.text = ""
	countdown_label.visible = false
	hud.add_child(countdown_label)
	finish_label = Label.new()
	finish_label.anchor_left = 0.5
	finish_label.anchor_right = 0.5
	finish_label.anchor_top = 0.22
	finish_label.anchor_bottom = 0.72
	finish_label.offset_left = -360
	finish_label.offset_right = 360
	finish_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	finish_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	finish_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	finish_label.add_theme_font_size_override("font_size", 17)
	finish_label.text = ""
	hud.add_child(finish_label)
	restart_button = Button.new()
	restart_button.text = "NOCHMAL FAHREN"
	restart_button.anchor_left = 0.5
	restart_button.anchor_right = 0.5
	restart_button.anchor_top = 0.70
	restart_button.anchor_bottom = 0.70
	restart_button.offset_left = -125
	restart_button.offset_right = 125
	restart_button.offset_top = 10
	restart_button.offset_bottom = 66
	restart_button.add_theme_font_size_override("font_size", 22)
	restart_button.visible = false
	restart_button.pressed.connect(_restart_race)
	hud.add_child(restart_button)
	car_select_button = Button.new()
	car_select_button.text = "AUTO: " + CAR_NAMES[selected_car] + "  ›"
	car_select_button.position = Vector2(24, 174)
	car_select_button.custom_minimum_size = Vector2(220, 54)
	car_select_button.add_theme_font_size_override("font_size", 20)
	car_select_button.pressed.connect(_cycle_car)
	hud.add_child(car_select_button)
	start_button = Button.new()
	start_button.text = "START RENNEN"
	start_button.position = Vector2(24, 238)
	start_button.custom_minimum_size = Vector2(220, 54)
	start_button.add_theme_font_size_override("font_size", 22)
	start_button.pressed.connect(_start_race)
	hud.add_child(start_button)
	car_info_label = Label.new()
	car_info_label.anchor_left = 1.0
	car_info_label.anchor_right = 1.0
	car_info_label.offset_left = -340
	car_info_label.offset_top = 118
	car_info_label.offset_right = -24
	car_info_label.offset_bottom = 330
	car_info_label.custom_minimum_size = Vector2(300, 0)
	car_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	car_info_label.add_theme_font_size_override("font_size", 13 if mobile_controls else 15)
	car_info_label.add_theme_color_override("font_color", Color(0.72, 0.9, 1.0))
	hud.add_child(car_info_label)
	_refresh_car_info()
	track_select_button = Button.new()
	track_select_button.text = _track_button_text()
	track_select_button.position = Vector2(24, 366)
	track_select_button.custom_minimum_size = Vector2(220, 50)
	track_select_button.add_theme_font_size_override("font_size", 18)
	track_select_button.pressed.connect(_cycle_track)
	hud.add_child(track_select_button)
	var garage_button := Button.new()
	garage_button.text = "GARAGE  /  TUNING"
	garage_button.position = Vector2(24, 302)
	garage_button.custom_minimum_size = Vector2(220, 54)
	garage_button.add_theme_font_size_override("font_size", 19)
	garage_button.pressed.connect(_open_garage)
	hud.add_child(garage_button)
	_build_garage_panel()
	var update_button := Button.new()
	update_button.text = "UPDATE PRÜFEN"
	update_button.position = Vector2(-190, 22)
	update_button.anchor_left = 1.0
	update_button.anchor_right = 1.0
	update_button.offset_left = -190
	update_button.offset_right = -24
	update_button.offset_top = 22
	update_button.offset_bottom = 68
	update_button.pressed.connect(_check_for_update)
	hud.add_child(update_button)
	update_status = Label.new()
	update_status.position = Vector2(-260, 74)
	update_status.anchor_left = 1.0
	update_status.anchor_right = 1.0
	update_status.offset_left = -260
	update_status.offset_right = -24
	update_status.offset_top = 74
	update_status.offset_bottom = 108
	update_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	update_status.text = "Version " + _get_installed_version()
	hud.add_child(update_status)

func _add_touch_button(caption: String, action: String, offset: Vector2, dimensions: Vector2, anchor: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
	button.anchor_left = anchor.x
	button.anchor_right = anchor.x
	button.anchor_top = anchor.y
	button.anchor_bottom = anchor.y
	button.offset_left = offset.x
	button.offset_top = offset.y
	button.offset_right = offset.x + dimensions.x
	button.offset_bottom = offset.y + dimensions.y
	button.add_theme_font_size_override("font_size", 19)
	button.modulate = Color(0.65, 0.9, 1.0, 0.88)
	hud.add_child(button)
	button.button_down.connect(func() -> void: Input.action_press(action))
	button.button_up.connect(func() -> void: Input.action_release(action))
	button.tree_exiting.connect(func() -> void: Input.action_release(action))


func _build_garage_showcase() -> void:
	# A compact illuminated plinth makes the selected imported car feel displayed,
	# without adding another copy of the high-poly vehicle model.
	garage_showcase_root = Node3D.new()
	garage_showcase_root.name = "GarageShowroomPlatform"
	garage_showcase_root.position = Vector3(0, 0, 4)
	garage_showcase_root.visible = false
	add_child(garage_showcase_root)

	var base := MeshInstance3D.new()
	base.name = "ShowroomPlatform"
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 4.15
	cylinder.bottom_radius = 4.35
	cylinder.height = 0.22
	base.mesh = cylinder
	base.position.y = -0.56
	base.material_override = _material(Color(0.018, 0.03, 0.055), 0.28)
	garage_showcase_root.add_child(base)

	var ring := MeshInstance3D.new()
	ring.name = "CyanShowroomRing"
	var torus := TorusMesh.new()
	torus.inner_radius = 4.18
	torus.outer_radius = 4.28
	ring.mesh = torus
	ring.position.y = -0.43
	ring.material_override = _emission_material(TRACK_GLOW_COLORS[selected_track], 2.8)
	garage_showcase_root.add_child(ring)

	var accent := MeshInstance3D.new()
	accent.name = "InnerShowroomRing"
	var inner_torus := TorusMesh.new()
	inner_torus.inner_radius = 3.55
	inner_torus.outer_radius = 3.60
	accent.mesh = inner_torus
	accent.position.y = -0.435
	accent.material_override = _emission_material(Color(0.18, 0.48, 0.72), 1.4)
	garage_showcase_root.add_child(accent)

	# Soft colored showroom lighting keeps the imported body readable behind the UI.
	var key_light := OmniLight3D.new()
	key_light.name = "CyanShowroomKeyLight"
	key_light.position = Vector3(-3.2, 3.4, -1.8)
	key_light.light_color = Color(0.18, 0.78, 1.0)
	key_light.light_energy = 2.2
	key_light.omni_range = 12.0
	key_light.shadow_enabled = false
	garage_showcase_root.add_child(key_light)

	var rim_light := OmniLight3D.new()
	rim_light.name = "VioletShowroomRimLight"
	rim_light.position = Vector3(3.0, 2.8, 1.6)
	rim_light.light_color = Color(0.48, 0.28, 1.0)
	rim_light.light_energy = 1.7
	rim_light.omni_range = 10.0
	rim_light.shadow_enabled = false
	garage_showcase_root.add_child(rim_light)

func _build_garage_panel() -> void:
	garage_panel = PanelContainer.new()
	# Use viewport-relative bounds so the garage fits both phone orientations.
	garage_panel.anchor_left = 0.035
	garage_panel.anchor_top = 0.54
	garage_panel.anchor_right = 0.965
	garage_panel.anchor_bottom = 0.975
	garage_panel.offset_left = 0
	garage_panel.offset_top = 0
	garage_panel.offset_right = 0
	garage_panel.offset_bottom = 0
	garage_panel.visible = false
	garage_panel.z_index = 20
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.008, 0.018, 0.038, 0.76)
	panel_style.border_color = Color(0.08, 0.72, 0.95, 0.9)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(16)
	panel_style.shadow_color = Color(0.0, 0.55, 0.9, 0.22)
	panel_style.shadow_size = 12
	garage_panel.add_theme_stylebox_override("panel", panel_style)
	hud.add_child(garage_panel)
	var compact: bool = mobile_controls or get_viewport().get_visible_rect().size.x < 900.0
	var margins := MarginContainer.new()
	margins.add_theme_constant_override("margin_left", 12 if compact else 24)
	margins.add_theme_constant_override("margin_right", 12 if compact else 24)
	margins.add_theme_constant_override("margin_top", 4 if compact else 10)
	margins.add_theme_constant_override("margin_bottom", 4 if compact else 10)
	garage_panel.add_child(margins)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 2 if compact else 6)
	margins.add_child(layout)
	var heading := Label.new()
	heading.text = "ECHO SHIFT  /  SUPERCAR SHOWROOM"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 15 if compact else 21)
	heading.add_theme_color_override("font_color", Color(0.25, 0.88, 1.0))
	layout.add_child(heading)
	var showroom_caption := Label.new()
	showroom_caption.text = "FAHRZEUG WÄHLEN  •  UPGRADES"
	showroom_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	showroom_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	showroom_caption.add_theme_font_size_override("font_size", 10 if compact else 12)
	showroom_caption.add_theme_color_override("font_color", Color(0.55, 0.72, 0.84))
	layout.add_child(showroom_caption)
	garage_balance_label = Label.new()
	garage_balance_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	garage_balance_label.add_theme_font_size_override("font_size", 12 if compact else 16)
	layout.add_child(garage_balance_label)
	garage_vehicle_label = Label.new()
	garage_vehicle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	garage_vehicle_label.add_theme_font_size_override("font_size", 14 if compact else 19)
	layout.add_child(garage_vehicle_label)
	garage_car_picker = OptionButton.new()
	garage_car_picker.custom_minimum_size = Vector2(0, 34 if compact else 42)
	garage_car_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	garage_car_picker.add_theme_font_size_override("font_size", 15 if compact else 17)
	for car_index in range(CAR_NAMES.size()):
		var status := "FREI" if _is_car_unlocked(car_index) else "GESPERRT"
		garage_car_picker.add_item("%02d  %s  —  %s" % [car_index + 1, CAR_NAMES[car_index], status], car_index)
	garage_car_picker.item_selected.connect(_garage_choose_car)
	layout.add_child(garage_car_picker)
	garage_stats_label = Label.new()
	garage_stats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	garage_stats_label.add_theme_font_size_override("font_size", 11 if compact else 14)
	garage_stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(garage_stats_label)
	garage_feedback_label = Label.new()
	garage_feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	garage_feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	garage_feedback_label.add_theme_font_size_override("font_size", 10 if compact else 12)
	garage_feedback_label.add_theme_color_override("font_color", Color(0.35, 0.95, 0.78))
	garage_feedback_label.text = "UPGRADES VERBESSERN DEIN AKTUELLES FAHRZEUG."
	layout.add_child(garage_feedback_label)
	var engine_row := VBoxContainer.new()
	engine_row.add_theme_constant_override("separation", 6)
	layout.add_child(engine_row)
	garage_engine_button = Button.new()
	garage_engine_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	garage_engine_button.custom_minimum_size.y = 48 if compact else 54
	garage_engine_button.add_theme_font_size_override("font_size", 12 if compact else 15)
	garage_engine_button.pressed.connect(func() -> void: _buy_garage_upgrade("engine"))
	engine_row.add_child(garage_engine_button)
	garage_handling_button = Button.new()
	garage_handling_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	garage_handling_button.custom_minimum_size.y = 48 if compact else 54
	garage_handling_button.add_theme_font_size_override("font_size", 12 if compact else 15)
	garage_handling_button.pressed.connect(func() -> void: _buy_garage_upgrade("handling"))
	engine_row.add_child(garage_handling_button)
	garage_nitro_button = Button.new()
	garage_nitro_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	garage_nitro_button.custom_minimum_size.y = 48 if compact else 54
	garage_nitro_button.add_theme_font_size_override("font_size", 12 if compact else 15)
	garage_nitro_button.pressed.connect(func() -> void: _buy_garage_upgrade("nitro"))
	layout.add_child(garage_nitro_button)
	var actions := HBoxContainer.new()
	layout.add_child(actions)
	var previous_car := Button.new()
	previous_car.text = "‹ ZURÜCK"
	previous_car.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	previous_car.custom_minimum_size.y = 34 if compact else 44
	previous_car.pressed.connect(_garage_previous_car)
	actions.add_child(previous_car)
	var next_car := Button.new()
	next_car.text = "NÄCHSTES AUTO  ›"
	next_car.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	next_car.custom_minimum_size.y = 34 if compact else 44
	next_car.pressed.connect(_garage_next_car)
	actions.add_child(next_car)
	var close := Button.new()
	close.text = "ZURÜCK"
	close.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	close.custom_minimum_size.y = 34 if compact else 44
	close.pressed.connect(_close_garage)
	actions.add_child(close)
	_refresh_garage()

func _open_garage() -> void:
	if race_started or race_finished:
		return
	if race_camera != null and not garage_camera_closeup:
		garage_saved_camera_position = race_camera.global_position
		garage_saved_camera_rotation = race_camera.global_rotation
		garage_saved_camera_fov = race_camera.fov
		race_camera.global_position = Vector3(0.0, 3.15, 9.4)
		race_camera.fov = 42.0
		race_camera.look_at(Vector3(0.0, 0.58, 4.0), Vector3.UP)
		garage_camera_closeup = true
	garage_saved_hud_visibility.clear()
	for hud_child in hud.get_children():
		if hud_child != garage_panel:
			garage_saved_hud_visibility[hud_child.get_instance_id()] = hud_child.visible
			hud_child.visible = false
	garage_panel.visible = true
	if garage_showcase_root != null:
		garage_showcase_root.visible = true
	car_select_button.visible = false
	track_select_button.visible = false
	start_button.visible = false
	car_info_label.visible = false
	_refresh_garage()

func _close_garage() -> void:
	if race_camera != null and garage_camera_closeup:
		race_camera.global_position = garage_saved_camera_position
		race_camera.global_rotation = garage_saved_camera_rotation
		race_camera.fov = garage_saved_camera_fov
		garage_camera_closeup = false
	garage_panel.visible = false
	for hud_child in hud.get_children():
		if hud_child != garage_panel:
			hud_child.visible = garage_saved_hud_visibility.get(hud_child.get_instance_id(), true)
	garage_saved_hud_visibility.clear()
	if garage_showcase_root != null:
		garage_showcase_root.visible = false
	car_select_button.visible = true
	track_select_button.visible = true
	start_button.visible = true
	car_info_label.visible = true

func _garage_choose_car(index: int) -> void:
	if index < 0 or index >= CAR_NAMES.size():
		return
	if not _is_car_unlocked(index):
		var required_wins := [0, 1, 2, 3, 4, 5, 7, 9, 12]
		garage_feedback_label.text = "GESPERRT: %s • NOCH %d SIEGE" % [CAR_NAMES[index], required_wins[index] - total_wins]
		_refresh_garage()
		return
	selected_car = index
	_refresh_garage_car_selection()

func _garage_next_car() -> void:
	selected_car = _next_unlocked_car()
	_refresh_garage_car_selection()

func _garage_previous_car() -> void:
	selected_car = _previous_unlocked_car()
	_refresh_garage_car_selection()

func _refresh_garage_car_selection() -> void:
	_save_selected_car()
	car_select_button.text = "AUTO: " + CAR_NAMES[selected_car] + "  ›"
	_apply_car_appearance()
	_refresh_car_info()
	_refresh_garage()
	garage_feedback_label.text = "AUSGEWÄHLT: " + CAR_NAMES[selected_car]

func _buy_garage_upgrade(kind: String) -> void:
	if not _is_car_unlocked(selected_car):
		garage_feedback_label.text = "FAHRZEUG GESPERRT: ZUERST DIE NÖTIGEN KARRIERESIEGE HOLEN."
		return
	var levels: Array[int]
	match kind:
		"engine": levels = garage_engine_levels
		"handling": levels = garage_handling_levels
		"nitro": levels = garage_nitro_levels
		_: return
	var level := levels[selected_car]
	if level >= 5:
		return
	var cost := 250 + level * 200
	if garage_credits < cost:
		garage_feedback_label.text = "ZU WENIG CREDITS: %d FEHLEN NOCH. GEWINNE EIN RENNEN!" % (cost - garage_credits)
		return
	garage_credits -= cost
	levels[selected_car] = level + 1
	_save_garage_data()
	_refresh_garage()
	var upgrade_names := {"engine": "MOTOR", "handling": "FAHRWERK", "nitro": "NITRO-SYSTEM"}
	garage_feedback_label.text = "%s VERBESSERT: STUFE %d/5  •  -%d CREDITS" % [upgrade_names[kind], level + 1, cost]
	_refresh_car_info()

func _refresh_garage() -> void:
	if garage_balance_label == null:
		return
	var engine := garage_engine_levels[selected_car]
	var handling := garage_handling_levels[selected_car]
	var nitro_level := garage_nitro_levels[selected_car]
	var engine_cost := 250 + engine * 200
	var handling_cost := 250 + handling * 200
	var nitro_cost := 250 + nitro_level * 200
	garage_balance_label.text = "KONTO  /  %d CREDITS" % garage_credits
	var required_wins := [0, 1, 2, 3, 4, 5, 7, 9, 12]
	var unlock_text := "FREIGESCHALTET"
	if not _is_car_unlocked(selected_car):
		unlock_text = "GESPERRT • BENÖTIGT %d SIEGE" % required_wins[selected_car]
	var model_status := "3D-MODELL GELADEN" if selected_model_loaded else "3D-MODELL FEHLT • FALLBACK AKTIV"
	garage_vehicle_label.text = "%s   •   %d / %d\n%s\n%s" % [CAR_NAMES[selected_car], selected_car + 1, CAR_NAMES.size(), unlock_text, model_status]
	if garage_car_picker != null:
		for car_index in range(CAR_NAMES.size()):
			var picker_status := "FREI" if _is_car_unlocked(car_index) else "GESPERRT • %d SIEGE" % required_wins[car_index]
			garage_car_picker.set_item_text(car_index, "%02d  %s  —  %s" % [car_index + 1, CAR_NAMES[car_index], picker_status])
		garage_car_picker.select(selected_car)
	garage_vehicle_label.add_theme_color_override("font_color", CAR_COLORS[selected_car])
	var car_record_text := _format_race_time(car_best_times[selected_car]) if car_best_times[selected_car] > 0.0 else "--:--.--"
	var track_record_text := _format_race_time(best_time) if best_time > 0.0 else "--:--.--"
	garage_stats_label.text = "V-MAX  %d KM/H   •   NITRO-V-MAX  %d KM/H\nBESCHL.  %.0f   •   LENKUNG  %.2f\nMOTOR %d/5   •   FAHRWERK %d/5   •   NITRO %d/5\nAUTO-REKORD: %s   •   STRECKENREKORD: %s" % [int(_car_top_speed(selected_car)), int(_car_nitro_limit(selected_car)), _car_acceleration(selected_car), _car_steering(selected_car), engine, handling, nitro_level, car_record_text, track_record_text]
	garage_engine_button.text = "MOTOR  %d/5\n%s" % [engine, "MAXIMAL" if engine >= 5 else "+7 KM/H • +7%% BESCHL. • %d CREDITS" % engine_cost]
	garage_handling_button.text = "FAHRWERK  %d/5\n%s" % [handling, "MAXIMAL" if handling >= 5 else "+6%% LENKUNG • %d CREDITS" % handling_cost]
	garage_nitro_button.text = "NITRO  %d/5\n%s" % [nitro_level, "MAXIMAL" if nitro_level >= 5 else "+12 KM/H • %d CREDITS" % nitro_cost]
	var car_locked := not _is_car_unlocked(selected_car)
	if car_locked:
		garage_engine_button.text = "MOTOR  /  GESPERRT"
		garage_handling_button.text = "FAHRWERK  /  GESPERRT"
		garage_nitro_button.text = "NITRO  /  GESPERRT"
	garage_engine_button.disabled = car_locked or engine >= 5 or garage_credits < engine_cost
	garage_handling_button.disabled = car_locked or handling >= 5 or garage_credits < handling_cost
	garage_nitro_button.disabled = car_locked or nitro_level >= 5 or garage_credits < nitro_cost

func _car_top_speed(index: int) -> float:
	return float(CAR_TOP_SPEEDS[index]) + float(garage_engine_levels[index]) * 7.0

func _car_acceleration(index: int) -> float:
	return float(CAR_ACCELERATION[index]) * (1.0 + float(garage_engine_levels[index]) * 0.07)

func _car_steering(index: int) -> float:
	return float(CAR_STEERING[index]) * (1.0 + float(garage_handling_levels[index]) * 0.06)

func _car_nitro_limit(index: int) -> float:
	return float(CAR_NITRO_LIMITS[index]) + float(garage_nitro_levels[index]) * 12.0

func _get_installed_version() -> String:
	return APP_VERSION

func _setup_updater() -> void:
	update_request = HTTPRequest.new()
	update_request.timeout = 25.0
	add_child(update_request)
	update_request.request_completed.connect(_on_update_request_completed)

func _check_for_update() -> void:
	if update_request == null:
		return
	update_status.text = "Suche nach Updates ..."
	var error := update_request.request(UPDATE_MANIFEST_URL, ["Cache-Control: no-cache"])
	if error != OK:
		update_status.text = "Update-Prüfung nicht möglich"

func _on_update_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		update_status.text = "Update-Server nicht erreichbar"
		return
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if typeof(parsed) != TYPE_DICTIONARY:
		update_status.text = "Update-Information ungültig"
		return

	var remote_app_version := str(parsed.get("app_version", parsed.get("version", ""))).strip_edges()
	var apk_url := str(parsed.get("apk_url", "")).strip_edges()
	var apk_sha256 := str(parsed.get("apk_sha256", "")).strip_edges()
	if OS.has_feature("android") and not remote_app_version.is_empty() and _is_newer_version(remote_app_version, APP_VERSION):
		if apk_url.is_empty() or apk_sha256.length() != 64 or not apk_sha256.is_valid_hex_number(false):
			update_status.text = "Android-Update unvollständig oder nicht abgesichert"
			return
		if apk_installer == null or not apk_installer.is_available():
			update_status.text = "Android-Installer ist nicht verfügbar"
			return
		update_status.text = "Lade und prüfe Android-Update " + remote_app_version + " ..."
		if apk_installer.download_and_install(apk_url, apk_sha256):
			return
		update_status.text = "APK-Update konnte nicht gestartet werden"
		return

	var remote_content_version := str(parsed.get("content_version", parsed.get("version", ""))).strip_edges()
	var pack_url := str(parsed.get("pack_url", "")).strip_edges()
	if remote_content_version.is_empty() or pack_url.is_empty():
		update_status.text = "Update-Information ungültig"
		return
	var installed_content_version := CONTENT_VERSION
	if FileAccess.file_exists(INSTALLED_CONTENT_VERSION_FILE):
		var version_file := FileAccess.open(INSTALLED_CONTENT_VERSION_FILE, FileAccess.READ)
		if version_file != null:
			var saved_version := version_file.get_as_text().strip_edges()
			if not saved_version.is_empty() and _is_newer_version(saved_version, installed_content_version):
				installed_content_version = saved_version
	if not _is_newer_version(remote_content_version, installed_content_version):
		update_status.text = "Du hast die aktuelle Version"
		return

	update_status.text = "Lade Spielinhalte " + remote_content_version + " ..."
	var download := HTTPRequest.new()
	download.timeout = 120.0
	download.download_file = "user://echo_shift_update.pck"
	add_child(download)
	download.request_completed.connect(func(download_result: int, code: int, _h: PackedStringArray, _data: PackedByteArray) -> void:
		if download_result != HTTPRequest.RESULT_SUCCESS or code != 200:
			update_status.text = "Download fehlgeschlagen"
			download.queue_free()
			return
		var pack_path := ProjectSettings.globalize_path("user://echo_shift_update.pck")
		if ProjectSettings.load_resource_pack(pack_path, true):
			var version_file := FileAccess.open(INSTALLED_CONTENT_VERSION_FILE, FileAccess.WRITE)
			if version_file == null:
				update_status.text = "Update geladen, Versionsspeicherung fehlgeschlagen"
				download.queue_free()
				return
			version_file.store_string(remote_content_version)
			version_file.close()
			update_status.text = "Spielinhalte aktualisiert – starte neu ..."
			download.queue_free()
			# Reload the active scene so replaced scenes/resources are used immediately.
			# The autoload bootstrap will also load the cached pack on the next app launch.
			get_tree().call_deferred("reload_current_scene")
			return
		else:
			update_status.text = "Update-Datei konnte nicht geladen werden"
		download.queue_free()
	)
	var download_error := download.request(pack_url)
	if download_error != OK:
		update_status.text = "Download konnte nicht gestartet werden"
		download.queue_free()

func _is_newer_version(remote: String, local: String) -> bool:
	var remote_parts := remote.split(".")
	var local_parts := local.split(".")
	for i in range(maxi(remote_parts.size(), local_parts.size())):
		var remote_part := int(remote_parts[i]) if i < remote_parts.size() else 0
		var local_part := int(local_parts[i]) if i < local_parts.size() else 0
		if remote_part > local_part:
			return true
		if remote_part < local_part:
			return false
	return false

func _process(delta: float) -> void:
	# In the garage, present the selected imported car like a showroom vehicle.
	# Keep the movement subtle so it remains comfortable on a phone display.
	if garage_panel != null and garage_panel.visible and not race_started and not race_finished:
		player.rotation.y += delta * 0.22
	elif player != null and not race_started and not race_finished:
		player.rotation.y = move_toward(player.rotation.y, 0.0, delta * 1.8)

func _physics_process(delta: float) -> void:
	if race_finished or not race_started:
		return
	if countdown_remaining > 0.0:
		countdown_remaining -= delta
		var count_value := ceili(countdown_remaining)
		countdown_label.text = str(count_value) if count_value > 0 else "LOS!"
		return
	if not countdown_go_shown:
		countdown_go_shown = true
		countdown_label.text = ""
	race_time += delta
	collision_cooldown = maxf(0.0, collision_cooldown - delta)
	var steering := Input.get_axis("steer_left","steer_right")
	var throttle := Input.get_action_strength("accelerate")
	var braking := Input.get_action_strength("brake")
	if mobile_controls:
		# Android: touch buttons take priority; tilt remains available as fallback.
		var touch_steering := Input.get_axis("steer_left", "steer_right")
		if absf(touch_steering) > 0.05:
			steering = touch_steering
		else:
			var tilt := Input.get_accelerometer().x - tilt_center
			steering = clampf(tilt * 1.8, -1.0, 1.0)
		throttle = 1.0
	nitro_active = Input.is_action_pressed("nitro") and nitro > 0.5 and speed > 30
	if nitro_active:
		nitro = maxf(0.0,nitro-27.0*delta)
	else:
		nitro = minf(100.0,nitro+7.0*delta)
	var target_speed := 0.0
	if braking > 0:
		target_speed = 45.0
	elif throttle > 0:
		target_speed = _car_top_speed(selected_car) * TRACK_SPEED_MULTIPLIERS[selected_track]
	var acceleration_rate: float = 160.0 if braking > 0 else _car_acceleration(selected_car) * TRACK_ACCELERATION_MULTIPLIERS[selected_track]
	speed = move_toward(speed,target_speed, acceleration_rate*delta)
	if nitro_active:
		speed = minf(_car_nitro_limit(selected_car),speed+105.0*delta)
	var surface_steering: float = TRACK_STEERING_MULTIPLIERS[selected_track]
	var next_x: float = player.position.x + steering * (4.8 + speed / 65.0) * _car_steering(selected_car) * surface_steering * delta
	# Road-edge contact now has a real driving consequence instead of silently
	# clamping the car: lose speed and get pushed back toward the racing line.
	if absf(next_x) > 6.55:
		next_x = clampf(next_x, -6.55, 6.55)
		if collision_cooldown <= 0.0 and speed > 35.0:
			speed *= 0.72
			collision_cooldown = 0.65
	player.position.x = next_x
	player.position.z -= speed / 3.6 * delta
	player.rotation.z = lerpf(player.rotation.z, -steering * 0.12, delta * 5.0)
	_animate_imported_wheels(delta, steering)
	race_distance += speed / 3.6 * delta
	if next_checkpoint < checkpoint_positions.size() and player.position.z <= checkpoint_positions[next_checkpoint]:
		next_checkpoint += 1
		checkpoint_label.text = "CHECKPOINT  %d / 3" % next_checkpoint
		checkpoint_label.add_theme_color_override("font_color", Color(0.2, 1.0, 0.8))
	for i in range(rivals.size()):
		var rival := rivals[i]
		# Opponents weave gently and use different pace profiles.
		var pace: float = [178.0, 205.0, 190.0, 198.0, 184.0][i]
		var weave := sin(race_time * (0.72 + float(i) * 0.13) + float(i) * 2.1) * 1.15
		var desired_lane_x: float = rival_base_x[i] + weave
		# Rivals try to avoid the player when approaching in the same lane.
		var longitudinal_gap: float = rival.position.z - player.position.z
		if absf(longitudinal_gap) < 22.0 and absf(desired_lane_x - player.position.x) < 3.1:
			var escape_direction: float = -1.0 if player.position.x >= 0.0 else 1.0
			desired_lane_x = escape_direction * 5.2
		# Smooth lane changes make opponent movement readable on touch screens.
		rival.position.x = move_toward(rival.position.x, clampf(desired_lane_x, -6.0, 6.0), 3.4 * delta)
		rival.position.z -= (pace / 3.6) * delta
		# Recycle opponents after they have fallen well behind the player.
		if rival.position.z > player.position.z + 48.0:
			rival.position.z = player.position.z - 210.0 - float(i) * 28.0
		# Nudge an opponent away when the player draws alongside it.
		if absf(rival.position.z - player.position.z) < 4.0 and absf(rival.position.x - player.position.x) < 2.5:
			if collision_cooldown <= 0.0:
				speed *= 0.62
				collision_cooldown = 0.9
				player.position.x = clampf(player.position.x + (-1.0 if player.position.x < rival.position.x else 1.0) * 0.9, -6.55, 6.55)
				rival.position.z -= 7.0
			rival.position.x = clampf(rival.position.x + (1.0 if rival.position.x >= player.position.x else -1.0) * 2.8 * delta, -6.2, 6.2)
	if player.position.z <= FINISH_Z:
		race_finished = true
		speed = 0.0
		var new_record := best_time <= 0.0 or race_time < best_time
		if new_record:
			best_time = race_time
			_save_best_time()
			best_time_label.text = "BESTZEIT  /  " + _format_race_time(best_time)
		var finish_position := _race_position()
		var previous_wins := total_wins
		if finish_position == 1:
			total_wins += 1
			_save_career_stats()
			if track_select_button != null:
				track_select_button.text = _track_button_text()
		var unlock_result := _career_unlock_summary(previous_wins, total_wins)
		var story_result := _complete_story_mission(finish_position, selected_track)
		var race_reward: int = [900, 650, 500, 400, 350, 300][finish_position - 1]
		garage_credits += race_reward
		_save_garage_data()
		var car_record: bool = car_best_times[selected_car] <= 0.0 or race_time < car_best_times[selected_car]
		if car_record:
			car_best_times[selected_car] = race_time
			_save_car_records()
		_refresh_car_info()
		var result_text := "NEUER REKORD!" if new_record else "BESTZEIT: " + _format_race_time(best_time)
		var car_result_text: String = "NEUE " + CAR_NAMES[selected_car] + "-BESTZEIT!" if car_record else CAR_NAMES[selected_car] + "-BESTZEIT: " + _format_race_time(car_best_times[selected_car])
		finish_label.text = TRACK_NAMES[selected_track] + "  /  " + CAR_NAMES[selected_car] + "\nZIEL ERREICHT!  •  PLATZ %d\nZEIT: %s  •  BELOHNUNG: +%d CREDITS\n%s  •  %s\nKARRIERE-SIEGE: %d\n%s\n%s" % [finish_position, _format_race_time(race_time), race_reward, result_text, car_result_text, total_wins, story_result, unlock_result]
		finish_label.add_theme_color_override("font_color", Color(0.1, 1.0, 0.85))
		restart_button.visible = true
		start_button.visible = false
	camera_rig.global_position = camera_rig.global_position.lerp(Vector3(player.global_position.x * 0.3, 0.0, player.global_position.z), delta * 3.0)
	race_camera.look_at(player.global_position + Vector3(0, 0.5, -30), Vector3.UP)
	speed_label.text = "%03d KM/H" % int(speed)
	distance_label.text = "ZIEL  /  %.0f%%" % clampf(race_distance / absf(FINISH_Z) * 100.0, 0.0, 100.0)
	timer_label.text = "ZEIT  /  " + _format_race_time(race_time)
	nitro_bar.value = nitro
	position_label.text = "POSITION  /  %d%s" % [_race_position(), _ordinal_suffix(_race_position())]

func _race_position() -> int:
	var position := 1
	for rival in rivals:
		if rival.position.z < player.position.z:
			position += 1
	return clampi(position, 1, rivals.size() + 1)

func _ordinal_suffix(position: int) -> String:
	match position:
		1: return "ST"
		2: return "ND"
		3: return "RD"
		_: return "TH"

func _material(color: Color, metallic: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = 0.28
	return m

func _emission_material(color: Color, energy: float) -> StandardMaterial3D:
	var m := _material(color,0.25)
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energy
	return m

func _box(label: String, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	return _box_at(self,label,size,pos,mat)

func _box_at(parent: Node3D,label: String,size: Vector3,pos: Vector3,mat: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.position = pos
	node.material_override = mat
	parent.add_child(node)
	return node

func _is_car_unlocked(index: int) -> bool:
	var required_wins := [0, 1, 2, 3, 4, 5, 7, 9, 12]
	return index >= 0 and index < required_wins.size() and total_wins >= required_wins[index]

func _next_unlocked_car() -> int:
	for step in range(1, CAR_NAMES.size() + 1):
		var candidate := (selected_car + step) % CAR_NAMES.size()
		if _is_car_unlocked(candidate):
			return candidate
	return selected_car

func _previous_unlocked_car() -> int:
	for step in range(1, CAR_NAMES.size() + 1):
		var candidate := posmod(selected_car - step, CAR_NAMES.size())
		if _is_car_unlocked(candidate):
			return candidate
	return selected_car

func _cycle_car() -> void:
	if race_started or race_finished:
		return
	selected_car = _next_unlocked_car()
	_save_selected_car()
	car_select_button.text = "AUTO: " + CAR_NAMES[selected_car] + "  ›"
	_apply_car_appearance()
	_refresh_car_info()

func _supercar_model_path(index: int) -> String:
	var model_files := [
		"res://assets/supercars/gt-race-supercar.glb",
		"res://assets/supercars/super-suv.glb",
		"res://assets/supercars/electric-hypercar.glb",
		"res://assets/supercars/v12-grand-tourer.glb",
		"res://assets/supercars/electric-super-gt.glb",
		"res://assets/supercars/american-v8-supercar.glb",
		"res://assets/supercars/front-engine-track-supercar.glb",
		"res://assets/supercars/wedge-supercar.glb",
		"res://assets/supercars/four-door-super-saloon.glb"
	]
	return model_files[clampi(index, 0, model_files.size() - 1)]

func _add_supercar_model(parent: Node3D, index: int) -> bool:
	var model_path := _supercar_model_path(index)
	if not ResourceLoader.exists(model_path):
		push_warning("Rival supercar asset missing: " + model_path)
		return false
	var packed_model := load(model_path) as PackedScene
	if packed_model == null:
		push_warning("Rival supercar asset could not be loaded: " + model_path)
		return false
	var model := packed_model.instantiate() as Node3D
	if model == null:
		push_warning("Rival supercar root is not Node3D: " + model_path)
		return false
	model.name = "ImportedRivalSupercar"
	model.rotation.y = PI
	parent.add_child(model)
	if not _fit_supercar_model(model):
		model.queue_free()
		push_warning("Rival supercar has invalid mesh bounds: " + model_path)
		return false
	return true

func _set_procedural_car_meshes_visible(visible: bool) -> void:
	if player == null:
		return
	for mesh_node in player.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := mesh_node as MeshInstance3D
		if mesh_instance == null:
			continue
		# Keep imported GLB meshes untouched; only toggle the old block-built shell.
		if car_style_root != null and car_style_root.is_ancestor_of(mesh_instance):
			continue
		mesh_instance.visible = visible

func _load_supercar_model(index: int) -> bool:
	var model_path := _supercar_model_path(index)
	selected_model_loaded = false
	if not ResourceLoader.exists(model_path):
		push_warning("Garage 3D model missing; using fallback: " + model_path)
		return false
	var packed_model := load(model_path) as PackedScene
	if packed_model == null:
		push_warning("Supercar model could not be loaded: " + model_path)
		return false
	for old_model in car_style_root.get_children():
		old_model.queue_free()
	imported_car_model = packed_model.instantiate() as Node3D
	if imported_car_model == null:
		push_warning("Supercar scene root is not Node3D: " + model_path)
		return false
	imported_car_model.name = "ImportedSupercar"
	# The supplied GLBs face +Z; ECHO SHIFT drives toward -Z.
	imported_car_model.rotation.y = PI
	car_style_root.add_child(imported_car_model)
	if not _fit_supercar_model(imported_car_model):
		push_warning("Supercar model has invalid mesh bounds; using fallback: " + model_path)
		imported_car_model.queue_free()
		imported_car_model = null
		return false
	_set_procedural_car_meshes_visible(false)
	imported_wheels.clear()
	imported_front_wheels.clear()
	imported_wheel_base_y.clear()
	imported_wheel_spin_sign.clear()
	imported_wheel_roll = 0.0
	for wheel_index in range(4):
		var wheel_name: String = ["Wheel_FL", "Wheel_FR", "Wheel_RL", "Wheel_RR"][wheel_index]
		var wheel := _find_model_node(imported_car_model, wheel_name)
		if wheel != null:
			wheel.rotation_order = EULER_ORDER_YXZ
			imported_wheels.append(wheel)
			imported_wheel_base_y.append(wheel.rotation.y)
			imported_wheel_spin_sign.append(1.0 if wheel_index % 2 == 0 else -1.0)
			if wheel_index < 2:
				imported_front_wheels.append(wheel)
	if imported_wheels.size() != 4:
		push_warning("Supercar model has %d/4 named wheel nodes: %s" % [imported_wheels.size(), model_path])
	selected_model_loaded = true
	return true

func _fit_supercar_model(model: Node3D) -> bool:
	# Normalize imported GLBs to a consistent real-world footprint. Creator
	# assets can have very different unit scales, which previously made some
	# cars look tiny beside the fallback vehicle and showroom platform.
	var combined_bounds := AABB()
	var has_bounds := false
	for mesh_node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := mesh_node as MeshInstance3D
		if mesh_instance == null or mesh_instance.mesh == null:
			continue
		var relative_transform := model.global_transform.affine_inverse() * mesh_instance.global_transform
		var mesh_bounds: AABB = mesh_instance.get_aabb() * relative_transform
		if not has_bounds:
			combined_bounds = mesh_bounds
			has_bounds = true
		else:
			combined_bounds = combined_bounds.merge(mesh_bounds)
	if not has_bounds:
		push_warning("Imported supercar has no mesh bounds: " + model.name)
		return false
	var footprint := maxf(combined_bounds.size.x, combined_bounds.size.z)
	var model_height := combined_bounds.size.y
	if not is_finite(footprint) or not is_finite(model_height) or footprint <= 0.001 or model_height <= 0.001:
		push_warning("Imported supercar has invalid dimensions: " + model.name)
		return false
	var fit_scale := 5.4 / footprint
	model.scale = model.scale * fit_scale
	model.position = Vector3(
		-combined_bounds.get_center().x * fit_scale,
		-0.65 - combined_bounds.position.y * fit_scale,
		-combined_bounds.get_center().z * fit_scale
	)
	return true

func _find_model_node(root: Node, target_name: String) -> Node3D:
	if root.name == target_name and root is Node3D:
		return root as Node3D
	for child in root.get_children():
		var found := _find_model_node(child, target_name)
		if found != null:
			return found
	return null

func _animate_imported_wheels(delta: float, steering: float) -> void:
	if imported_car_model == null or imported_wheels.is_empty():
		return
	imported_wheel_roll += (speed / 3.6 / 0.34) * delta
	for i in range(imported_wheels.size()):
		var wheel := imported_wheels[i]
		var steer_angle := steering * 0.32 if i < 2 else 0.0
		wheel.rotation = Vector3(imported_wheel_roll * imported_wheel_spin_sign[i], imported_wheel_base_y[i] + steer_angle, 0.0)

func _apply_car_appearance() -> void:
	if car_style_root != null and _load_supercar_model(selected_car):
		return
	_set_procedural_car_meshes_visible(true)
	imported_car_model = null
	selected_model_loaded = false
	imported_wheels.clear()
	imported_front_wheels.clear()
	imported_wheel_base_y.clear()
	imported_wheel_spin_sign.clear()
	imported_wheel_roll = 0.0
	for old_part in car_style_root.get_children():
		old_part.queue_free()
	# Rebuild the shell whenever the selected garage car changes.
	var previous_body := player.get_node_or_null("Sculpted tapered GT body")
	if previous_body != null:
		player.remove_child(previous_body)
		previous_body.queue_free()
	_build_sculpted_body(player, _material(CAR_COLORS[selected_car], 0.82))
	var body := player.get_node("Sculpted tapered GT body") as MeshInstance3D
	var cabin := player.get_node("Cabin") as MeshInstance3D
	var cabin_mesh := cabin.mesh as BoxMesh
	cabin.visible = false
	var windshield_brow := player.get_node("Windshield brow") as MeshInstance3D
	windshield_brow.visible = false
	var rear_glass := player.get_node("Rear glass") as MeshInstance3D
	rear_glass.visible = false
	_build_rival_canopy(car_style_root, _material(Color(0.012, 0.055, 0.085), 0.92), selected_car)
	var spoiler := player.get_node("Rear spoiler") as MeshInstance3D
	var spoiler_mesh := spoiler.mesh as BoxMesh
	var splitter := player.get_node("Front splitter") as MeshInstance3D
	var splitter_mesh := splitter.mesh as BoxMesh
	var diffuser := player.get_node("Rear diffuser") as MeshInstance3D
	var diffuser_mesh := diffuser.mesh as BoxMesh
	var wheels := player.find_children("Wheel", "MeshInstance3D", false, false)
	var body_material := body.material_override as StandardMaterial3D
	var dark_mat := _material(Color(0.012, 0.02, 0.035), 0.85)
	body_material.albedo_color = CAR_COLORS[selected_car]
	match selected_car:
		0: # NEON GT: balanced street racer
			cabin_mesh.size = Vector3(1.55, 0.65, 2.0)
			cabin.position = Vector3(0, 0.52, -0.25)
			spoiler_mesh.size = Vector3(2.05, 0.12, 0.48)
			spoiler.position = Vector3(0, 0.82, 1.72)
			splitter_mesh.size = Vector3(2.25, 0.12, 0.42)
			diffuser_mesh.size = Vector3(2.0, 0.18, 0.35)
			for wheel in wheels:
				wheel.scale = Vector3.ONE
			var accent := _emission_material(Color(0.0, 0.82, 1.0), 2.4)
			_box_at(car_style_root, "GT hood vents", Vector3(0.16, 0.055, 0.72), Vector3(-0.58, 0.31, -1.05), accent)
			_box_at(car_style_root, "GT hood vent R", Vector3(0.16, 0.055, 0.72), Vector3(0.58, 0.31, -1.05), accent)
			_box_at(car_style_root, "GT rear fins", Vector3(0.12, 0.3, 0.82), Vector3(-0.82, 0.12, 1.45), dark_mat)
			_box_at(car_style_root, "GT rear fin R", Vector3(0.12, 0.3, 0.82), Vector3(0.82, 0.12, 1.45), dark_mat)
		1: # VORTEX: wider, lower, long-bodied speed machine
			cabin_mesh.size = Vector3(1.62, 0.48, 1.72)
			cabin.position = Vector3(0, 0.43, -0.42)
			spoiler_mesh.size = Vector3(2.3, 0.16, 0.62)
			spoiler.position = Vector3(0, 0.72, 1.9)
			splitter_mesh.size = Vector3(2.48, 0.1, 0.68)
			diffuser_mesh.size = Vector3(2.2, 0.2, 0.52)
			for wheel in wheels:
				wheel.scale = Vector3(1.12, 1.0, 1.08)
			var vortex_glow := _emission_material(Color(1.0, 0.16, 0.035), 2.8)
			_box_at(car_style_root, "Vortex side blade L", Vector3(0.16, 0.42, 2.8), Vector3(-1.18, 0.0, 0.05), dark_mat)
			_box_at(car_style_root, "Vortex side blade R", Vector3(0.16, 0.42, 2.8), Vector3(1.18, 0.0, 0.05), dark_mat)
			_box_at(car_style_root, "Vortex roof spine", Vector3(0.12, 0.06, 1.35), Vector3(0, 0.69, -0.38), vortex_glow)
			_box_at(car_style_root, "Vortex rear exhaust L", Vector3(0.28, 0.16, 0.22), Vector3(-0.62, -0.12, 2.22), vortex_glow)
			_box_at(car_style_root, "Vortex rear exhaust R", Vector3(0.28, 0.16, 0.22), Vector3(0.62, -0.12, 2.22), vortex_glow)
		2: # PHANTOM: compact coupe with a taller canopy
			cabin_mesh.size = Vector3(1.48, 0.82, 1.88)
			cabin.position = Vector3(0, 0.65, -0.18)
			spoiler_mesh.size = Vector3(1.72, 0.1, 0.38)
			spoiler.position = Vector3(0, 0.96, 1.58)
			splitter_mesh.size = Vector3(2.05, 0.14, 0.34)
			diffuser_mesh.size = Vector3(1.82, 0.22, 0.42)
			for wheel in wheels:
				wheel.scale = Vector3(0.9, 1.12, 0.94)
			var phantom_glow := _emission_material(Color(0.62, 0.22, 1.0), 2.6)
			_box_at(car_style_root, "Phantom roof spine", Vector3(0.1, 0.055, 1.45), Vector3(0, 1.08, -0.22), phantom_glow)
			_box_at(car_style_root, "Phantom front fender L", Vector3(0.18, 0.34, 1.15), Vector3(-1.02, 0.22, -1.18), dark_mat)
			_box_at(car_style_root, "Phantom front fender R", Vector3(0.18, 0.34, 1.15), Vector3(1.02, 0.22, -1.18), dark_mat)
			_box_at(car_style_root, "Phantom engine cover", Vector3(1.05, 0.12, 0.82), Vector3(0, 0.39, 1.1), dark_mat)

func _refresh_car_info() -> void:
	if car_info_label == null:
		return
	var descriptions := [
		"GT RACE • BALANCIERTER STRASSENRENNER",
		"RUBY SUV • KRAFTVOLLER ALLROUNDER",
		"ELECTRIC HYPER • AGILITÄT & BESCHLEUNIGUNG",
		"V12 TOURER • LANGSTRECKEN-GRAN TURISMO",
		"E-SPORT GT • ELEKTRISCHER PERFORMANCE-GT",
		"AMERICAN V8 • FRONTMOTOR-POWER",
		"TRACK VIPER • RENNSTRECKEN-SPEZIALIST",
		"WEDGE X • KEILFÖRMIGER HYPERSPORTLER",
		"SUPER SALOON • VIERTÜRIGE PERFORMANCE"
	]
	var record_text := _format_race_time(car_best_times[selected_car]) if car_best_times[selected_car] > 0.0 else "--:--.--"
	var campaign_text: String = STORY_MISSIONS[story_mission] if story_mission < STORY_MISSIONS.size() else "KAMPAGNE ABGESCHLOSSEN • FREIES RENNEN"
	car_info_label.text = "KARRIERE  /  " + campaign_text + "\nGARAGE  /  " + CAR_NAMES[selected_car] + "\n" + descriptions[selected_car] + "\nV-MAX: %d KM/H  •  NITRO: %d KM/H\nBESCHL.: %.0f  •  LENKUNG: %.2f\nMOTOR %d/5  •  FAHRWERK %d/5  •  NITRO %d/5\nCREDITS: %d  •  BESTZEIT: %s\nKARRIERE-SIEGE: %d" % [int(_car_top_speed(selected_car)), int(_car_nitro_limit(selected_car)), _car_acceleration(selected_car), _car_steering(selected_car), garage_engine_levels[selected_car], garage_handling_levels[selected_car], garage_nitro_levels[selected_car], garage_credits, record_text, total_wins]

func _start_race() -> void:
	if race_started or race_finished:
		return
	if not _is_car_unlocked(selected_car):
		update_status.text = "GESPERRT: " + CAR_NAMES[selected_car] + " • KARRIERE-SIEGE ERFORDERLICH"
		return
	race_started = true
	countdown_remaining = 3.0
	countdown_go_shown = false
	countdown_label.text = "3"
	countdown_label.visible = true
	start_button.visible = false

func _restart_race() -> void:
	race_finished = false
	race_started = false
	countdown_remaining = 0.0
	countdown_go_shown = false
	countdown_label.text = ""
	countdown_label.visible = false
	start_button.visible = true
	restart_button.visible = false
	finish_label.text = ""
	race_time = 0.0
	timer_label.text = "ZEIT  /  00:00.00"
	speed = 0.0
	race_distance = 0.0
	next_checkpoint = 0
	checkpoint_label.text = "CHECKPOINT  0 / 3"
	checkpoint_label.remove_theme_color_override("font_color")
	nitro = 100.0
	nitro_active = false
	collision_cooldown = 0.0
	player.position = Vector3(0, 0.65, 4)
	player.rotation = Vector3.ZERO
	for i in range(rivals.size()):
		rivals[i].position = Vector3(rival_base_x[i], 0.65, -32.0 - i * 24.0)
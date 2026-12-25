extends CharacterBody3D

## Emitted when the active weapon requests its shot audio and muzzle feedback.
signal weapon_fire_feedback_requested(weapon_index: int)

const WALK_SPEED := 2.4
const CROUCH_SPEED := 1.15
const RUN_SPEED := 4.2
const GROUND_ACCELERATION := 9.5
const GROUND_DECELERATION := 6.5
const JUMP_VELOCITY := 4.7
const MOUSE_SENSITIVITY := 0.002
const JOYPAD_LOOK_SPEED := 2.2
const ANIMATION_TRANSITION_TIME := 0.22
const HIP_FOV := 78.0
const AIM_FOV := 45.0
const AIM_TRANSITION_SPEED := 8.0
const AIM_MOVE_SPEED_MULTIPLIER := 0.62
const FIRE_INTERVAL := 0.10
const BURST_SHOT_INTERVAL := 0.10
const WEAPON_MAGAZINE_CAPACITY := 30
const WEAPON_STARTING_RESERVE_AMMO := 120
const WEAPON_RELOAD_DURATION := [2.2, 2.35]
const WEAPON_BASE_DAMAGE := [34.0, 32.0]
const WEAPON_HITSCAN_DISTANCE := 250.0
const WEAPON_MUZZLE_FLASH_DURATION := 0.055
const WEAPON_MUZZLE_FLASH_LIGHT_ENERGY := 3.2
const WEAPON_FIRE_AUDIO_PATH := "res://assets/audio/ak_rifle_shot.wav"
const BURST_SHOT_COUNT := 3
const HIPFIRE_BASE_SPREAD := deg_to_rad(0.55)
const ADS_BASE_SPREAD := deg_to_rad(0.08)
const BURST_SPREAD_INCREMENT := deg_to_rad(0.18)
const AUTOMATIC_SPREAD_INCREMENT := deg_to_rad(0.28)
const AUTOMATIC_SPREAD_LIMIT := deg_to_rad(4.5)
const SPREAD_SEQUENCE_RESET_TIME := 0.32
const SPREAD_RECOVERY_SPEED := deg_to_rad(5.0)
const RECOIL_PITCH_SINGLE := deg_to_rad(0.08)
const RECOIL_PITCH_BURST := deg_to_rad(0.11)
const RECOIL_PITCH_AUTOMATIC := deg_to_rad(0.13)
const RECOIL_PITCH_LIMIT := deg_to_rad(2.0)
const RECOIL_RECOVERY_SPEED := deg_to_rad(3.2)
const CROSSHAIR_BLOOM_SINGLE := 2.5
const CROSSHAIR_BLOOM_BURST := 3.8
const CROSSHAIR_BLOOM_AUTOMATIC := 5.0
const CROSSHAIR_BLOOM_LIMIT := 22.0
const CROSSHAIR_BLOOM_RECOVERY := 14.0
const HIP_WEAPON_TORSO_PITCH_LIMIT := deg_to_rad(28.0)
const WEAPON_HIP_POSITION := Vector3(0.16, -0.40, -0.18)
const AIM_WEAPON_POSITION := Vector3(-0.02, -0.36, -0.36)
const PITCH_LIMIT := deg_to_rad(85.0)
const WEAPON_AK74M := 0
const WEAPON_AK12 := 1
const AK12_SOURCE_CENTER := Vector3(-0.9679, 19.8356, -2.65265)
const AK74M_MUZZLE_POSITION := Vector3(0.0, 0.0, -0.471)
const AK12_MUZZLE_FORWARD_AXIS := Vector3.UP
const AK12_GRIP_RIGHT_SOURCE := Vector3(-1.0, 0.0, 5.0)
const AK12_GRIP_LEFT_SOURCE := Vector3(-1.0, 28.0, -5.0)
const PLAYER_BODY_SCENE_PATH := "res://assets/characters/soldier_bamen.glb"
const PLAYER_BODY_SCALE := 0.90
const HEAD_FACE_SURFACE_POINT := Vector3(0.0, 11.555, 13.837)
const HEAD_FACE_CAMERA_CLEARANCE := 0.025

const ADS_HANDS_SURFACE_NAME := "Soldier_Skin"
const HEAD_LOOK_BONE_NAMES := [
	"mixamorig_Spine",
	"mixamorig_Spine1",
	"mixamorig_Spine2",
	"mixamorig_Neck",
	"mixamorig_Head"
]
const HEAD_LOOK_BONE_WEIGHTS := [0.16, 0.20, 0.24, 0.18, 0.22]
const FINGER_CCD_ITERATIONS := 30
const THUMB_CCD_ITERATIONS := 36
const FINGER_CONTACT_CLEARANCE := 0.003
const WEAPON_HAND_CONTACT_CLEARANCE := 0.004
const AK74M_GRIP_RIGHT := Vector3(0.0, -0.085, 0.19)
const AK74M_GRIP_LEFT := Vector3(0.0, -0.03, -0.13)
const RIGHT_ARM_CHAIN := [
	"mixamorig_RightShoulder",
	"mixamorig_RightArm",
	"mixamorig_RightForeArm",
	"mixamorig_RightHand"
]
const LEFT_ARM_CHAIN := [
	"mixamorig_LeftShoulder",
	"mixamorig_LeftArm",
	"mixamorig_LeftForeArm",
	"mixamorig_LeftHand"
]
const RIGHT_FINGER_CHAINS := [
	["mixamorig_RightHandThumb1", "mixamorig_RightHandThumb2", "mixamorig_RightHandThumb3", "mixamorig_RightHandThumb4", "mixamorig_RightHandThumb4_end"],
	["mixamorig_RightHandIndex1", "mixamorig_RightHandIndex2", "mixamorig_RightHandIndex3", "mixamorig_RightHandIndex4", "mixamorig_RightHandIndex4_end"],
	["mixamorig_RightHandMiddle1", "mixamorig_RightHandMiddle2", "mixamorig_RightHandMiddle3", "mixamorig_RightHandMiddle4", "mixamorig_RightHandMiddle4_end"],
	["mixamorig_RightHandRing1", "mixamorig_RightHandRing2", "mixamorig_RightHandRing3", "mixamorig_RightHandRing4", "mixamorig_RightHandRing4_end"],
	["mixamorig_RightHandPinky1", "mixamorig_RightHandPinky2", "mixamorig_RightHandPinky3", "mixamorig_RightHandPinky4", "mixamorig_RightHandPinky4_end"]
]
const LEFT_FINGER_CHAINS := [
	["mixamorig_LeftHandThumb1", "mixamorig_LeftHandThumb2", "mixamorig_LeftHandThumb3", "mixamorig_LeftHandThumb4", "mixamorig_LeftHandThumb4_end"],
	["mixamorig_LeftHandIndex1", "mixamorig_LeftHandIndex2", "mixamorig_LeftHandIndex3", "mixamorig_LeftHandIndex4", "mixamorig_LeftHandIndex4_end"],
	["mixamorig_LeftHandMiddle1", "mixamorig_LeftHandMiddle2", "mixamorig_LeftHandMiddle3", "mixamorig_LeftHandMiddle4", "mixamorig_LeftHandMiddle4_end"],
	["mixamorig_LeftHandRing1", "mixamorig_LeftHandRing2", "mixamorig_LeftHandRing3", "mixamorig_LeftHandRing4", "mixamorig_LeftHandRing4_end"],
	["mixamorig_LeftHandPinky1", "mixamorig_LeftHandPinky2", "mixamorig_LeftHandPinky3", "mixamorig_LeftHandPinky4", "mixamorig_LeftHandPinky4_end"]
]
const RIGHT_GRIP_MESHES := ["Handle_lowT__0", "Object_4"]
const LEFT_GRIP_MESHES := ["Forend_lowT__0", "Object_4"]

enum CharacterCondition {
	NORMAL,
	FEVER,
	HYPOTHERMIA,
	POISONED,
	DEAD
}

var _camera: Camera3D
var _head_camera_attachment: BoneAttachment3D
var _city_panorama_preview := false
var _weapon_attachment: Node3D
var _ads_hands_mesh: MeshInstance3D
var _player_shadow_proxy: MeshInstance3D
var _neutral_arm_poses: Dictionary = {}
var _weapon_hud: CanvasLayer
var _weapon_crosshair: Control
var _fire_mode_label: Label
var _ammo_hud_label: Label
var _hit_feedback_label: Label
var _camera_pitch := 0.0
var _head_rest_global_bases: Dictionary = {}
var _crouch_blend := 0.0
var _is_crouching := false
var _is_sprinting := false
var _collision_shape: CollisionShape3D
var _collision_capsule: CapsuleShape3D
var _discard_next_mouse_motion := true
var _body_skeleton: Skeleton3D
var _body_animation_player: AnimationPlayer
var _body_mesh: MeshInstance3D
var _player_body: Node3D
var _head_bone_index := -1
var _head_reference_ready := false
var _weapon_models: Array[Node3D] = []
var _weapon_muzzle_flashes: Array[Node3D] = []
var _weapon_muzzle_lights: Array[OmniLight3D] = []
var _weapon_muzzle_flash_remaining: Array[float] = []
var _weapon_fire_audio: AudioStreamPlayer
var _weapon_base_scales: Array[float] = []
var _weapon_base_rotations: Array[Quaternion] = []
var _weapon_grip_right_local: Array[Vector3] = []
var _weapon_grip_left_local: Array[Vector3] = []
var _weapon_grip_right: Array[Vector3] = []
var _weapon_grip_left: Array[Vector3] = []
var _weapon_finger_targets: Array[Dictionary] = []
var _finger_contact_targets: Dictionary = {}
var _active_weapon_index := -1
var _aim_requested := false
var _aim_blend := 0.0
enum FireMode {
	SINGLE,
	BURST,
	AUTOMATIC
}
var _fire_mode := FireMode.AUTOMATIC
var _fire_held := false
var _fire_cooldown := 0.0
var _burst_shots_remaining := 0
var _burst_shot_timer := 0.0
var _burst_shot_index := 0
var _shots_in_sequence := 0
var _shot_sequence_reset_timer := 0.0
var _recoil_pitch := 0.0
var _crosshair_bloom := 0.0
var _fire_mode_label_timer := 0.0
var _shot_rng := RandomNumberGenerator.new()
var _last_shot_spread := 0.0
var _last_shot_direction := Vector3.ZERO
var _shot_directions: Array[Vector3] = []
var _weapon_magazine_ammo: Array[int] = [WEAPON_MAGAZINE_CAPACITY, WEAPON_MAGAZINE_CAPACITY]
var _weapon_reserve_ammo: Array[int] = [WEAPON_STARTING_RESERVE_AMMO, WEAPON_STARTING_RESERVE_AMMO]
var _is_reloading := false
var _reload_timer := 0.0
var _reloading_weapon_index := -1
var _hit_feedback_timer := 0.0
var _jump_requested := false
var _is_jumping := false
var _has_left_ground := false
var _is_landing := false
var _pause_dialog_open := false
var _pause_tree_requested := false
var _pause_dialog_root: Control
var _pause_dialog_title: Label
var _pause_dialog_message: Label
var _pause_dialog_confirm_button: Button
var _pause_dialog_cancel_button: Button
var _status_hud: CanvasLayer
var _status_emblem: Control
var _status_bars: Dictionary = {}
var _status_values: Dictionary = {}
var _health := 100.0
var _fatigue := 100.0
var _hunger := 100.0
var _character_condition := CharacterCondition.NORMAL


## Initializes the player collision, skeletal models, first-person equipment, status HUD, pause dialog, and mouse capture.
func _ready() -> void:
	process_priority = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	_build_collision()
	_build_player_model()
	_build_first_person_body()
	_build_status_hud()
	_build_weapon_hud()
	_shot_rng.randomize()
	_build_pause_dialog()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Creates the survival meters and the live side-view 3D player preview in the screen corners.
func _build_status_hud() -> void:
	_status_hud = CanvasLayer.new()
	_status_hud.name = "StatusHUD"
	_status_hud.layer = 20
	add_child(_status_hud)

	var locale := GameSettings.get_locale()
	var status_panel := PanelContainer.new()
	status_panel.name = "SurvivalMeters"
	status_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	status_panel.offset_left = 22.0
	status_panel.offset_top = -158.0
	status_panel.offset_right = 330.0
	status_panel.offset_bottom = -22.0
	status_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.018, 0.025, 0.023, 0.76)
	panel_style.border_color = Color(0.30, 0.34, 0.29, 0.75)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(3)
	panel_style.content_margin_left = 12.0
	panel_style.content_margin_top = 9.0
	panel_style.content_margin_right = 12.0
	panel_style.content_margin_bottom = 9.0
	status_panel.add_theme_stylebox_override("panel", panel_style)
	_status_hud.add_child(status_panel)

	var status_rows := VBoxContainer.new()
	status_rows.add_theme_constant_override("separation", 5)
	status_panel.add_child(status_rows)

	_create_status_bar(
		status_rows,
		"health",
		"ЗДОРОВЬЕ" if locale != "en" else "HEALTH",
		Color(0.72, 0.20, 0.16, 1.0)
	)
	_create_status_bar(
		status_rows,
		"fatigue",
		"УСТАЛОСТЬ" if locale != "en" else "FATIGUE",
		Color(0.75, 0.58, 0.28, 1.0)
	)
	_create_status_bar(
		status_rows,
		"hunger",
		"ГОЛОД" if locale != "en" else "HUNGER",
		Color(0.60, 0.66, 0.39, 1.0)
	)

	var emblem_script := load("res://scripts/status_emblem.gd") as Script
	if emblem_script == null:
		push_error("Unable to load the character condition emblem.")
		return

	_status_emblem = emblem_script.new() as Control
	_status_emblem.name = "CharacterConditionEmblem"
	_status_emblem.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_status_emblem.offset_left = -170.0
	_status_emblem.offset_top = 18.0
	_status_emblem.offset_right = -22.0
	_status_emblem.offset_bottom = 166.0
	_status_emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_hud.add_child(_status_emblem)
	_status_emblem.call("set_source_skeleton", _body_skeleton)
	_status_emblem.call("set_weapon_sources", _player_body, _weapon_models)
	_status_emblem.call("set_condition", _character_condition)
	_refresh_survival_status()


## Creates the ADS crosshair and the temporary fire-mode indicator.
func _build_weapon_hud() -> void:
	_weapon_hud = CanvasLayer.new()
	_weapon_hud.name = "WeaponHUD"
	_weapon_hud.layer = 30
	add_child(_weapon_hud)

	var crosshair_script := load("res://scripts/weapon_crosshair.gd") as Script
	if crosshair_script == null:
		push_error("Unable to load the weapon crosshair controller.")
		return

	_weapon_crosshair = crosshair_script.new() as Control
	_weapon_crosshair.name = "WeaponCrosshair"
	_weapon_crosshair.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_weapon_crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_weapon_crosshair.visible = false
	_weapon_hud.add_child(_weapon_crosshair)
	if _active_weapon_index >= 0:
		_weapon_crosshair.call("set_weapon_profile", _active_weapon_index)

	_fire_mode_label = Label.new()
	_fire_mode_label.name = "FireModeIndicator"
	_fire_mode_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_fire_mode_label.offset_left = -140.0
	_fire_mode_label.offset_top = -116.0
	_fire_mode_label.offset_right = 140.0
	_fire_mode_label.offset_bottom = -88.0
	_fire_mode_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_fire_mode_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_fire_mode_label.add_theme_font_size_override("font_size", 15)
	_fire_mode_label.add_theme_color_override("font_color", Color(0.91, 0.93, 0.85, 1.0))
	_fire_mode_label.add_theme_color_override("font_outline_color", Color(0.025, 0.03, 0.025, 0.95))
	_fire_mode_label.add_theme_constant_override("outline_size", 3)
	_fire_mode_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fire_mode_label.visible = false
	_weapon_hud.add_child(_fire_mode_label)

	_ammo_hud_label = Label.new()
	_ammo_hud_label.name = "AmmunitionIndicator"
	_ammo_hud_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_ammo_hud_label.offset_left = -300.0
	_ammo_hud_label.offset_top = -78.0
	_ammo_hud_label.offset_right = -24.0
	_ammo_hud_label.offset_bottom = -38.0
	_ammo_hud_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_ammo_hud_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_ammo_hud_label.add_theme_font_size_override("font_size", 22)
	_ammo_hud_label.add_theme_color_override("font_color", Color(0.91, 0.92, 0.84, 1.0))
	_ammo_hud_label.add_theme_color_override("font_outline_color", Color(0.025, 0.03, 0.025, 0.98))
	_ammo_hud_label.add_theme_constant_override("outline_size", 4)
	_ammo_hud_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_weapon_hud.add_child(_ammo_hud_label)

	_hit_feedback_label = Label.new()
	_hit_feedback_label.name = "HitFeedback"
	_hit_feedback_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_hit_feedback_label.offset_left = -120.0
	_hit_feedback_label.offset_top = 34.0
	_hit_feedback_label.offset_right = 120.0
	_hit_feedback_label.offset_bottom = 70.0
	_hit_feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hit_feedback_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hit_feedback_label.add_theme_font_size_override("font_size", 17)
	_hit_feedback_label.add_theme_color_override("font_color", Color(0.94, 0.78, 0.55, 1.0))
	_hit_feedback_label.add_theme_color_override("font_outline_color", Color(0.025, 0.03, 0.025, 0.98))
	_hit_feedback_label.add_theme_constant_override("outline_size", 4)
	_hit_feedback_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hit_feedback_label.visible = false
	_weapon_hud.add_child(_hit_feedback_label)
	_refresh_ammunition_hud()


## Creates one localized survival meter with its current numeric value.
func _create_status_bar(parent: VBoxContainer, key: String, label_text: String, fill_color: Color) -> void:
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 8)
	parent.add_child(heading)

	var title := Label.new()
	title.text = label_text
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 12)
	title.add_theme_color_override("font_color", Color(0.72, 0.75, 0.68, 1.0))
	heading.add_child(title)

	var value_label := Label.new()
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.add_theme_font_size_override("font_size", 12)
	value_label.add_theme_color_override("font_color", Color(0.86, 0.87, 0.80, 1.0))
	heading.add_child(value_label)

	var meter := ProgressBar.new()
	meter.custom_minimum_size = Vector2(278.0, 13.0)
	meter.min_value = 0.0
	meter.max_value = 100.0
	meter.show_percentage = false
	meter.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var background_style := StyleBoxFlat.new()
	background_style.bg_color = Color(0.09, 0.11, 0.10, 0.94)
	background_style.set_corner_radius_all(2)
	meter.add_theme_stylebox_override("background", background_style)

	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = fill_color
	fill_style.set_corner_radius_all(2)
	meter.add_theme_stylebox_override("fill", fill_style)
	parent.add_child(meter)

	_status_bars[key] = meter
	_status_values[key] = value_label


## Refreshes survival meter fills and displayed point values.
func _refresh_survival_status() -> void:
	var values := {
		"health": _health,
		"fatigue": _fatigue,
		"hunger": _hunger
	}
	for key in values:
		if _status_bars.has(key):
			(_status_bars[key] as ProgressBar).value = values[key]
			(_status_values[key] as Label).text = "%d / 100" % roundi(values[key])


## Sets health, fatigue, and hunger values and refreshes the visible survival meters.
func set_survival_status(health: float, fatigue: float, hunger: float) -> void:
	_health = clampf(health, 0.0, 100.0)
	_fatigue = clampf(fatigue, 0.0, 100.0)
	_hunger = clampf(hunger, 0.0, 100.0)
	if _health <= 0.0:
		set_character_condition(CharacterCondition.DEAD)
	_refresh_survival_status()


## Selects normal, fever, hypothermia, poison, or dead character status.
func set_character_condition(condition: int) -> void:
	if condition < CharacterCondition.NORMAL or condition > CharacterCondition.DEAD:
		push_error("Unknown character condition: %d" % condition)
		return

	_character_condition = condition
	if _status_emblem != null:
		_status_emblem.call("set_condition", _character_condition)


## Applies health damage and starts the localized radial hit flash at the supplied emblem position.
func apply_damage(amount: float, hit_position: Vector2 = Vector2(0.5, 0.5)) -> void:
	if amount <= 0.0 or _character_condition == CharacterCondition.DEAD:
		return

	_health = maxf(_health - amount, 0.0)
	if _status_emblem != null:
		_status_emblem.call("trigger_hit", hit_position)
	if _health <= 0.0:
		set_character_condition(CharacterCondition.DEAD)
	_refresh_survival_status()


## Creates the player collision capsule and stores its standing dimensions for crouch interpolation.
func _build_collision() -> void:
	_collision_shape = CollisionShape3D.new()
	_collision_capsule = CapsuleShape3D.new()
	_collision_capsule.radius = 0.32
	_collision_capsule.height = 1.8
	_collision_shape.shape = _collision_capsule
	_collision_shape.position = Vector3(0.0, 0.9, 0.0)
	add_child(_collision_shape)


## Loads the rigged soldier body, validates its animation rig, and stores neutral global orientations for head stabilization.
func _build_player_model() -> void:
	var body_scene := load(PLAYER_BODY_SCENE_PATH) as PackedScene
	if body_scene == null:
		push_error("Unable to load the player body model.")
		return

	var player_body := body_scene.instantiate() as Node3D
	if player_body == null:
		push_error("The player body scene does not have a Node3D root.")
		return

	player_body.name = "PlayerBody"
	_player_body = player_body
	player_body.process_mode = Node.PROCESS_MODE_PAUSABLE
	player_body.rotation.y = PI
	player_body.scale = Vector3.ONE * PLAYER_BODY_SCALE
	add_child(player_body)

	_body_skeleton = player_body.get_node_or_null("BamenMilitarySoldier/BamenMilitarySoldierRig/Skeleton3D") as Skeleton3D
	_body_animation_player = player_body.get_node_or_null("AnimationPlayer") as AnimationPlayer
	_body_mesh = player_body.get_node_or_null("BamenMilitarySoldier/BamenMilitarySoldierRig/Skeleton3D/BamenMilitarySoldierMesh") as MeshInstance3D

	if _body_skeleton == null:
		push_error("The player body model does not contain its expected Skeleton3D node.")
		return

	if _body_animation_player == null:
		push_error("The player body model does not contain its AnimationPlayer.")
		return

	if _body_mesh == null:
		push_error("The player body model does not contain its skinned soldier mesh.")
		return

	_body_mesh.layers = 2
	_build_aim_hands_mesh()
	_head_bone_index = _body_skeleton.find_bone("mixamorig_Head")
	if _head_bone_index < 0:
		push_error("The player body skeleton is missing its head bone.")
		return

	for finger_chain in RIGHT_FINGER_CHAINS + LEFT_FINGER_CHAINS:
		for bone_name in finger_chain:
			if _body_skeleton.find_bone(bone_name) < 0:
				push_error("The soldier body skeleton is missing finger bone: %s" % bone_name)
				return

	_prepare_player_animations()
	_body_animation_player.animation_finished.connect(_on_body_animation_finished)
	_body_animation_player.play("idle")
	_body_animation_player.seek(0.2, true)
	_body_skeleton.force_update_all_bone_transforms()

	_head_rest_global_bases.clear()
	for bone_name in HEAD_LOOK_BONE_NAMES:
		var bone_index := _body_skeleton.find_bone(bone_name)
		if bone_index >= 0:
			_head_rest_global_bases[bone_name] = _body_skeleton.get_bone_global_rest(bone_index).basis.orthonormalized()
	_head_reference_ready = true


## Builds a separate skinned hand mesh from the imported Soldier_Skin surface for first-person aiming.
func _build_aim_hands_mesh() -> void:
	if _body_mesh == null or _body_mesh.mesh == null:
		push_error("The player body mesh is unavailable for the first-person hands.")
		return

	var hands_surface_index := -1
	for surface_index in range(_body_mesh.mesh.get_surface_count()):
		if _body_mesh.mesh.surface_get_name(surface_index) == ADS_HANDS_SURFACE_NAME:
			hands_surface_index = surface_index
			break

	if hands_surface_index < 0:
		push_error("The player body mesh does not contain its required hands surface: %s" % ADS_HANDS_SURFACE_NAME)
		return

	var hands_mesh := ArrayMesh.new()
	hands_mesh.add_surface_from_arrays(
		_body_mesh.mesh.surface_get_primitive_type(hands_surface_index),
		_body_mesh.mesh.surface_get_arrays(hands_surface_index)
	)
	hands_mesh.surface_set_name(0, ADS_HANDS_SURFACE_NAME)
	hands_mesh.surface_set_material(0, _body_mesh.mesh.surface_get_material(hands_surface_index))

	_ads_hands_mesh = MeshInstance3D.new()
	_ads_hands_mesh.name = "FirstPersonHands"
	_ads_hands_mesh.mesh = hands_mesh
	_ads_hands_mesh.skin = _body_mesh.skin
	_ads_hands_mesh.skeleton = _body_mesh.skeleton
	_ads_hands_mesh.transform = _body_mesh.transform
	_ads_hands_mesh.layers = 1
	_ads_hands_mesh.visible = false
	_body_skeleton.add_child(_ads_hands_mesh)
	_build_player_shadow_proxy()


## Selects the player render layers used by the camera and the first-person hands mesh.
func _update_aim_visibility() -> void:
	if _camera == null:
		return

	_camera.cull_mask = 1 if _aim_requested or _city_panorama_preview else 3
	if _ads_hands_mesh != null:
		_ads_hands_mesh.visible = _aim_requested
	if _weapon_crosshair != null:
		_weapon_crosshair.visible = _aim_requested


## Adds a shadow-only copy of the complete skinned body to the first-person camera layer.
func _build_player_shadow_proxy() -> void:
	if _body_mesh == null or _body_mesh.mesh == null or _body_skeleton == null:
		push_error("The player body mesh is unavailable for the ADS shadow proxy.")
		return

	_player_shadow_proxy = MeshInstance3D.new()
	_player_shadow_proxy.name = "PlayerShadowProxy"
	_player_shadow_proxy.mesh = _body_mesh.mesh
	_player_shadow_proxy.skin = _body_mesh.skin
	_player_shadow_proxy.skeleton = _body_mesh.skeleton
	_player_shadow_proxy.transform = _body_mesh.transform
	_player_shadow_proxy.layers = 1
	_player_shadow_proxy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	_player_shadow_proxy.material_override = _body_mesh.material_override
	_body_skeleton.add_child(_player_shadow_proxy)


## Creates a player-local animation library, removes idle root, lower-body, and head motion, and preserves the neutral weapon-hand pose across locomotion clips.
func _prepare_player_animations() -> void:
	var source_library := _body_animation_player.get_animation_library("")
	if source_library == null:
		push_error("The player body animation library is unavailable.")
		return

	var player_library := source_library.duplicate(true) as AnimationLibrary
	if player_library == null:
		push_error("Unable to create a player-local animation library.")
		return

	_body_animation_player.remove_animation_library("")
	var library_error := _body_animation_player.add_animation_library("", player_library)
	if library_error != OK:
		push_error("Unable to assign the player-local animation library: %s" % error_string(library_error))
		return

	for animation_name in ["idle", "walk", "run", "crouch_idle", "crouch_walk", "sprint", "jump"]:
		if not _body_animation_player.has_animation(animation_name):
			push_error("The player body animation is missing: %s" % animation_name)
			return
		_body_animation_player.get_animation(animation_name).loop_mode = Animation.LOOP_LINEAR

	for animation_name in ["jump_start", "jump_land"]:
		if not _body_animation_player.has_animation(animation_name):
			push_error("The player body animation is missing: %s" % animation_name)
			return
		_body_animation_player.get_animation(animation_name).loop_mode = Animation.LOOP_NONE

	var idle_animation := _body_animation_player.get_animation("idle")
	var idle_stabilized_bones: Array[String] = [
		"mixamorig_Hips",
		"mixamorig_LeftUpLeg",
		"mixamorig_LeftLeg",
		"mixamorig_LeftFoot",
		"mixamorig_LeftToeBase",
		"mixamorig_RightUpLeg",
		"mixamorig_RightLeg",
		"mixamorig_RightFoot",
		"mixamorig_RightToeBase"
	]
	idle_stabilized_bones.append_array(HEAD_LOOK_BONE_NAMES)
	for track_index in range(idle_animation.get_track_count()):
		var track_type := idle_animation.track_get_type(track_index)
		if track_type != Animation.TYPE_POSITION_3D and track_type != Animation.TYPE_ROTATION_3D:
			continue
		var track_path := str(idle_animation.track_get_path(track_index))
		for bone_name in idle_stabilized_bones:
			if track_path.ends_with(":" + bone_name):
				idle_animation.track_set_enabled(track_index, false)
				break

	var arm_bone_names: Array[String] = []
	arm_bone_names.append_array(RIGHT_ARM_CHAIN)
	arm_bone_names.append_array(LEFT_ARM_CHAIN)
	for finger_chain in RIGHT_FINGER_CHAINS + LEFT_FINGER_CHAINS:
		arm_bone_names.append_array(finger_chain)

	_neutral_arm_poses.clear()
	_body_animation_player.play("idle")
	_body_animation_player.seek(0.2, true)
	_body_skeleton.force_update_all_bone_transforms()

	for bone_name in arm_bone_names:
		var bone_index := _body_skeleton.find_bone(bone_name)
		if bone_index >= 0:
			_neutral_arm_poses[bone_name] = _body_skeleton.get_bone_pose(bone_index)

	for animation_name in ["idle", "walk", "run", "sprint", "crouch_idle", "crouch_walk", "jump", "jump_start", "jump_land"]:
		var animation := _body_animation_player.get_animation(animation_name)
		for track_index in range(animation.get_track_count()):
			var track_path := str(animation.track_get_path(track_index))
			for bone_name in arm_bone_names:
				if track_path.ends_with(":" + bone_name):
					animation.track_set_enabled(track_index, false)
					break

	for bone_name in _neutral_arm_poses:
		var bone_index := _body_skeleton.find_bone(bone_name)
		_body_skeleton.set_bone_pose(bone_index, _neutral_arm_poses[bone_name])
	_body_skeleton.force_update_all_bone_transforms()


## Restores the current animation pose and distributes camera pitch once across the spine, neck, and head.
func _update_look_skeleton() -> void:
	if _body_skeleton == null or not _head_reference_ready:
		return

	for bone_name in HEAD_LOOK_BONE_NAMES:
		var skeleton_bone_index := _body_skeleton.find_bone(bone_name)
		if skeleton_bone_index < 0:
			push_error("The player body skeleton is missing look bone: %s" % bone_name)
			return
		_body_skeleton.set_bone_pose(skeleton_bone_index, _body_skeleton.get_bone_rest(skeleton_bone_index))
	_body_skeleton.force_update_all_bone_transforms()

	if _body_animation_player != null and _body_animation_player.is_playing():
		_body_animation_player.advance(0.0)
	_body_skeleton.force_update_all_bone_transforms()

	var player_basis := global_transform.basis.orthonormalized()
	var skeleton_basis := _body_skeleton.global_transform.basis.orthonormalized()
	var pitch_axis_skeleton := (skeleton_basis.inverse() * player_basis.x).normalized()
	var animated_torso_bases: Dictionary = {}
	for bone_index in range(3):
		var bone_name: String = HEAD_LOOK_BONE_NAMES[bone_index]
		var skeleton_bone_index := _body_skeleton.find_bone(bone_name)
		animated_torso_bases[bone_name] = _body_skeleton.get_bone_global_pose(skeleton_bone_index).basis.orthonormalized()

	var cumulative_pitch_weight := 0.0
	for bone_index in range(HEAD_LOOK_BONE_NAMES.size()):
		var bone_name: String = HEAD_LOOK_BONE_NAMES[bone_index]
		var skeleton_bone_index := _body_skeleton.find_bone(bone_name)
		if not _head_rest_global_bases.has(bone_name):
			push_error("The player head stabilization pose is missing bone: %s" % bone_name)
			return

		var base_global_basis: Basis = animated_torso_bases[bone_name] if bone_index < 3 else _head_rest_global_bases[bone_name]
		cumulative_pitch_weight += HEAD_LOOK_BONE_WEIGHTS[bone_index]
		var look_rotation := Basis(pitch_axis_skeleton, (_camera_pitch + _recoil_pitch) * cumulative_pitch_weight)
		var bone_pose := _body_skeleton.get_bone_global_pose(skeleton_bone_index)
		bone_pose.basis = (look_rotation * base_global_basis).orthonormalized()
		_body_skeleton.set_bone_global_pose(skeleton_bone_index, bone_pose)
		_body_skeleton.force_update_all_bone_transforms()

	_body_skeleton.force_update_all_bone_transforms()


## Anchors the camera to the animated facial surface and blends the weapon between torso carry and camera-aligned ADS poses.
func _update_first_person_camera_pose() -> void:
	if _camera == null or _head_camera_attachment == null or _weapon_attachment == null or not _head_reference_ready:
		return

	var player_basis := global_transform.basis.orthonormalized()
	var head_pose := _body_skeleton.get_bone_global_pose(_head_bone_index)
	var head_transform := _body_skeleton.global_transform * head_pose
	var head_basis := head_transform.basis.orthonormalized()
	var face_surface_position := head_transform * HEAD_FACE_SURFACE_POINT
	var camera_position := face_surface_position + head_basis.z * HEAD_FACE_CAMERA_CLEARANCE
	var camera_basis := player_basis * Basis(Vector3.RIGHT, _camera_pitch + _recoil_pitch)
	_camera.global_transform = Transform3D(camera_basis.orthonormalized(), camera_position)

	var neutral_head_basis: Basis = _head_rest_global_bases["mixamorig_Head"]
	var neutral_head_transform := Transform3D(
		neutral_head_basis.scaled(head_pose.basis.get_scale()),
		head_pose.origin
	)
	var weapon_face_surface_position := _body_skeleton.global_transform * (neutral_head_transform * HEAD_FACE_SURFACE_POINT)
	var weapon_face_forward := (_body_skeleton.global_transform.basis * neutral_head_basis.z).normalized()
	var hip_weapon_position := weapon_face_surface_position + weapon_face_forward * HEAD_FACE_CAMERA_CLEARANCE

	var spine_index := _body_skeleton.find_bone("mixamorig_Spine2")
	var spine_pose := _body_skeleton.get_bone_global_pose(spine_index)
	var neutral_spine_basis: Basis = _head_rest_global_bases["mixamorig_Spine2"]
	var torso_rotation := spine_pose.basis.orthonormalized() * neutral_spine_basis.inverse()
	var camera_torso_pitch := (_camera_pitch + _recoil_pitch) * (
		HEAD_LOOK_BONE_WEIGHTS[0] + HEAD_LOOK_BONE_WEIGHTS[1] + HEAD_LOOK_BONE_WEIGHTS[2]
	)
	var animated_torso_pitch := torso_rotation.get_euler().x - camera_torso_pitch
	var torso_pitch := clampf(
		animated_torso_pitch,
		-HIP_WEAPON_TORSO_PITCH_LIMIT,
		HIP_WEAPON_TORSO_PITCH_LIMIT
	) + camera_torso_pitch
	var hip_weapon_basis := (player_basis * Basis(Vector3.RIGHT, torso_pitch)).orthonormalized()
	var weapon_position := hip_weapon_position
	var weapon_basis := hip_weapon_basis.slerp(_camera.global_transform.basis.orthonormalized(), _aim_blend).orthonormalized()
	_weapon_attachment.global_transform = Transform3D(weapon_basis, weapon_position)



## Configures a clean city panorama view without first-person body, weapon, shadow, or HUD overlays.
func configure_city_panorama_preview() -> void:
	_city_panorama_preview = true
	if _camera == null or _weapon_attachment == null:
		push_error("The city panorama preview requires an initialized first-person camera and weapon attachment.")
		return

	_camera.cull_mask = 1
	_weapon_attachment.visible = false

	if _ads_hands_mesh != null:
		_ads_hands_mesh.visible = false
	if _player_shadow_proxy != null:
		_player_shadow_proxy.visible = false
	if _status_hud != null:
		_status_hud.visible = false
	if _weapon_hud != null:
		_weapon_hud.visible = false


## Creates the face-anchored camera, the independently oriented weapon attachment, and the rifle view models.
func _build_first_person_body() -> void:
	_head_camera_attachment = BoneAttachment3D.new()
	_head_camera_attachment.name = "FirstPersonHeadAttachment"
	_head_camera_attachment.bone_name = "mixamorig_Head"
	_body_skeleton.add_child(_head_camera_attachment)

	_camera = Camera3D.new()
	_camera.name = "FirstPersonCamera"
	_camera.current = true
	_camera.fov = HIP_FOV
	_camera.near = 0.015
	_camera.cull_mask = 3
	_camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	_head_camera_attachment.add_child(_camera)
	_build_weapon_audio()

	_weapon_attachment = Node3D.new()
	_weapon_attachment.name = "WeaponPoseAttachment"
	add_child(_weapon_attachment)

	_update_look_skeleton()
	_update_first_person_camera_pose()
	_update_aim_visibility()
	_build_arms_and_rifle()


## Loads the rifles and prepares their grip anchors for the soldier's skinned hands.
func _build_arms_and_rifle() -> void:
	var ak74_scene := load("res://assets/weapons/ak74m_fjh_geometry.glb") as PackedScene
	var ak74_material := load("res://assets/weapons/ak74m_material.tres") as StandardMaterial3D
	var ak12_scene := load("res://assets/weapons/ak12_momsboxtv_baked.glb") as PackedScene

	if ak74_scene == null:
		push_error("Unable to load the AK-74M view model.")
		return

	if ak74_material == null:
		push_error("Unable to load the AK-74M PBR material.")
		return

	var ak74_root := ak74_scene.instantiate() as Node3D
	ak74_root.name = "AK74M"
	ak74_root.position = WEAPON_HIP_POSITION
	ak74_root.rotation = Vector3(0.02, 0.05, 0.0)
	ak74_root.scale = Vector3.ONE
	_weapon_attachment.add_child(ak74_root)
	_apply_weapon_material(ak74_root, ak74_material)
	_weapon_models.append(ak74_root)
	var ak74_muzzle_flash := _create_weapon_muzzle_flash(ak74_root, AK74M_MUZZLE_POSITION, Vector3.FORWARD)
	_weapon_muzzle_flashes.append(ak74_muzzle_flash)
	_weapon_muzzle_lights.append(ak74_muzzle_flash.get_node("FlashLight") as OmniLight3D)
	_weapon_muzzle_flash_remaining.append(0.0)
	_weapon_base_scales.append(ak74_root.scale.x)
	_weapon_base_rotations.append(Quaternion(ak74_root.transform.basis.orthonormalized()))
	_weapon_grip_right_local.append(AK74M_GRIP_RIGHT)
	_weapon_grip_left_local.append(AK74M_GRIP_LEFT)
	_weapon_grip_right.append(Vector3.ZERO)
	_weapon_grip_left.append(Vector3.ZERO)

	if ak12_scene == null:
		push_error("Unable to load the AK-12 view model.")
	else:
		var ak12_root := Node3D.new()
		ak12_root.name = "AK12"
		ak12_root.position = WEAPON_HIP_POSITION
		ak12_root.quaternion = Quaternion(Vector3.FORWARD, PI) * Quaternion(Vector3.UP, 0.05) * Quaternion(Vector3.RIGHT, -PI * 0.5)
		ak12_root.scale = Vector3.ONE * 0.011

		var ak12_geometry := ak12_scene.instantiate() as Node3D
		ak12_geometry.name = "Geometry"
		ak12_geometry.position = -AK12_SOURCE_CENTER
		ak12_root.add_child(ak12_geometry)

		var ak12_body_material := _make_vertex_color_material(0.58, 0.68)
		var ak12_detail_material := _make_vertex_color_material(0.68, 0.52)
		var ak12_body_mesh := ak12_geometry.get_node_or_null("Object_4") as MeshInstance3D
		var ak12_detail_mesh := ak12_geometry.get_node_or_null("Object_6") as MeshInstance3D

		if ak12_body_mesh == null or ak12_detail_mesh == null:
			push_error("The AK-12 model does not contain its expected mesh nodes.")
			ak12_root.queue_free()
		else:
			ak12_body_mesh.material_override = ak12_body_material
			ak12_detail_mesh.material_override = ak12_detail_material
			_weapon_attachment.add_child(ak12_root)
			_weapon_models.append(ak12_root)
			var ak12_body_bounds := ak12_body_mesh.mesh.get_aabb()
			var ak12_muzzle_position := ak12_geometry.position + Vector3(ak12_body_bounds.get_center().x, ak12_body_bounds.end.y, ak12_body_bounds.get_center().z)
			var ak12_muzzle_flash := _create_weapon_muzzle_flash(ak12_root, ak12_muzzle_position, AK12_MUZZLE_FORWARD_AXIS)
			_weapon_muzzle_flashes.append(ak12_muzzle_flash)
			_weapon_muzzle_lights.append(ak12_muzzle_flash.get_node("FlashLight") as OmniLight3D)
			_weapon_muzzle_flash_remaining.append(0.0)
			_weapon_base_scales.append(ak12_root.scale.x)
			_weapon_base_rotations.append(Quaternion(ak12_root.transform.basis.orthonormalized()))

			var ak12_right_local: Vector3 = ak12_geometry.transform * AK12_GRIP_RIGHT_SOURCE
			var ak12_left_local: Vector3 = ak12_geometry.transform * AK12_GRIP_LEFT_SOURCE
			_weapon_grip_right_local.append(ak12_right_local)
			_weapon_grip_left_local.append(ak12_left_local)
			_weapon_grip_right.append(Vector3.ZERO)
			_weapon_grip_left.append(Vector3.ZERO)

	if _weapon_models.size() > 0:
		_resolve_weapon_grip_points()
		_build_weapon_finger_contacts()
		_switch_weapon(WEAPON_AK74M)



## Loads the shared first-person rifle shot stream and creates its polyphonic playback node.
func _build_weapon_audio() -> void:
	var fire_stream := load(WEAPON_FIRE_AUDIO_PATH) as AudioStreamWAV
	if fire_stream == null:
		push_error("Unable to load the first-person weapon fire sound: %s" % WEAPON_FIRE_AUDIO_PATH)
		return

	_weapon_fire_audio = AudioStreamPlayer.new()
	_weapon_fire_audio.name = "WeaponFireAudio"
	_weapon_fire_audio.stream = fire_stream
	_weapon_fire_audio.volume_db = -7.0
	_weapon_fire_audio.max_polyphony = 4
	add_child(_weapon_fire_audio)


## Creates an emissive muzzle cone and a short-range light in the weapon model local coordinate system.
func _create_weapon_muzzle_flash(parent: Node3D, muzzle_position: Vector3, barrel_forward: Vector3) -> Node3D:
	var flash_root := Node3D.new()
	flash_root.name = "MuzzleFlash"
	flash_root.position = muzzle_position
	flash_root.quaternion = Quaternion(Vector3.UP, barrel_forward.normalized())
	flash_root.scale = Vector3.ONE / parent.scale

	var outer_flash := MeshInstance3D.new()
	outer_flash.name = "OuterFlash"
	var outer_mesh := CylinderMesh.new()
	outer_mesh.top_radius = 0.0
	outer_mesh.bottom_radius = 0.022
	outer_mesh.height = 0.11
	outer_mesh.radial_segments = 8
	outer_flash.mesh = outer_mesh
	outer_flash.position = Vector3.UP * 0.055
	outer_flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var outer_material := StandardMaterial3D.new()
	outer_material.albedo_color = Color(1.0, 0.24, 0.045, 0.94)
	outer_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	outer_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	outer_material.emission_enabled = true
	outer_material.emission = Color(1.0, 0.20, 0.025)
	outer_material.emission_energy_multiplier = 2.8
	outer_flash.material_override = outer_material
	flash_root.add_child(outer_flash)

	var inner_flash := MeshInstance3D.new()
	inner_flash.name = "InnerFlash"
	var inner_mesh := CylinderMesh.new()
	inner_mesh.top_radius = 0.0
	inner_mesh.bottom_radius = 0.010
	inner_mesh.height = 0.064
	inner_mesh.radial_segments = 8
	inner_flash.mesh = inner_mesh
	inner_flash.position = Vector3.UP * 0.032
	inner_flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var inner_material := StandardMaterial3D.new()
	inner_material.albedo_color = Color(1.0, 0.78, 0.36, 0.98)
	inner_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	inner_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	inner_material.emission_enabled = true
	inner_material.emission = Color(1.0, 0.58, 0.16)
	inner_material.emission_energy_multiplier = 4.2
	inner_flash.material_override = inner_material
	flash_root.add_child(inner_flash)

	var flash_light := OmniLight3D.new()
	flash_light.name = "FlashLight"
	flash_light.light_color = Color(1.0, 0.48, 0.20)
	flash_light.light_energy = WEAPON_MUZZLE_FLASH_LIGHT_ENERGY
	flash_light.omni_range = 2.2
	flash_light.shadow_enabled = false
	flash_root.add_child(flash_light)
	parent.add_child(flash_root)
	flash_root.visible = false
	return flash_root


## Plays the active weapon report and starts its muzzle flash and illumination timer.
func _play_weapon_fire_feedback() -> void:
	if _active_weapon_index < 0 or _active_weapon_index >= _weapon_muzzle_flashes.size():
		push_error("The active weapon has no muzzle flash attachment: %d" % _active_weapon_index)
		return
	if _weapon_fire_audio == null:
		push_error("The first-person weapon fire audio player is not initialized.")
		return

	weapon_fire_feedback_requested.emit(_active_weapon_index)
	_weapon_fire_audio.pitch_scale = 1.0 if _active_weapon_index == WEAPON_AK74M else 1.035
	_weapon_fire_audio.play()
	_weapon_muzzle_flashes[_active_weapon_index].visible = true
	_weapon_muzzle_lights[_active_weapon_index].visible = true
	_weapon_muzzle_lights[_active_weapon_index].light_energy = WEAPON_MUZZLE_FLASH_LIGHT_ENERGY
	_weapon_muzzle_flash_remaining[_active_weapon_index] = WEAPON_MUZZLE_FLASH_DURATION


## Advances each active muzzle flash and disables its light when the flash duration expires.
func _update_muzzle_flash(delta: float) -> void:
	for weapon_index in range(_weapon_muzzle_flashes.size()):
		var remaining := maxf(_weapon_muzzle_flash_remaining[weapon_index] - delta, 0.0)
		_weapon_muzzle_flash_remaining[weapon_index] = remaining
		if remaining <= 0.0:
			_weapon_muzzle_flashes[weapon_index].visible = false
			_weapon_muzzle_lights[weapon_index].visible = false
		else:
			_weapon_muzzle_lights[weapon_index].light_energy = WEAPON_MUZZLE_FLASH_LIGHT_ENERGY * remaining / WEAPON_MUZZLE_FLASH_DURATION


## Updates gamepad look, aiming, rifle transforms, and animated hand contacts while gameplay is active.
func _process(delta: float) -> void:
	if get_tree().paused or _pause_dialog_open:
		return

	var joypad_look := Vector2(
		Input.get_axis("player_look_left", "player_look_right"),
		Input.get_axis("player_look_up", "player_look_down")
	)
	if joypad_look.length_squared() > 0.0001:
		rotate_y(-joypad_look.x * JOYPAD_LOOK_SPEED * delta)
		_camera_pitch = clampf(_camera_pitch - joypad_look.y * JOYPAD_LOOK_SPEED * delta, -PITCH_LIMIT, PITCH_LIMIT)

	_fire_cooldown = maxf(_fire_cooldown - delta, 0.0)
	_update_weapon_reload(delta)
	_update_weapon_firing(delta)
	_update_muzzle_flash(delta)
	_update_hit_feedback(delta)
	_recoil_pitch = move_toward(_recoil_pitch, 0.0, RECOIL_RECOVERY_SPEED * delta)
	_crosshair_bloom = move_toward(_crosshair_bloom, 0.0, CROSSHAIR_BLOOM_RECOVERY * delta)
	if _shot_sequence_reset_timer > 0.0:
		_shot_sequence_reset_timer = maxf(_shot_sequence_reset_timer - delta, 0.0)
		if _shot_sequence_reset_timer <= 0.0:
			_shots_in_sequence = 0

	if _fire_mode_label_timer > 0.0:
		_fire_mode_label_timer = maxf(_fire_mode_label_timer - delta, 0.0)
		_fire_mode_label.modulate.a = clampf(_fire_mode_label_timer / 0.35, 0.0, 1.0)
		if _fire_mode_label_timer <= 0.0:
			_fire_mode_label.visible = false

	var aim_target := 1.0 if _aim_requested else 0.0
	_aim_blend = move_toward(_aim_blend, aim_target, delta * AIM_TRANSITION_SPEED)
	_update_aim_visibility()
	_update_look_skeleton()
	_update_first_person_camera_pose()
	_camera.fov = lerpf(HIP_FOV, AIM_FOV, _aim_blend)
	if _weapon_crosshair != null:
		_weapon_crosshair.modulate.a = _aim_blend
		_weapon_crosshair.call("set_spread", _crosshair_bloom)
	_update_weapon_pose()
	if _status_emblem != null:
		_status_emblem.call("sync_pose")

## Advances the selected fire mode and emits every scheduled automatic or burst shot.
func _update_weapon_firing(delta: float) -> void:
	if _burst_shots_remaining > 0:
		_burst_shot_timer -= delta
		if _burst_shot_timer <= 0.0:
			_burst_shot_index += 1
			if _fire_weapon_round(_burst_shot_index):
				_burst_shots_remaining -= 1
				_burst_shot_timer = BURST_SHOT_INTERVAL
			else:
				_burst_shots_remaining = 0
	elif _fire_mode == FireMode.AUTOMATIC and _fire_held and _fire_cooldown <= 0.0:
		if not _fire_weapon_round():
			_fire_held = false


## Starts one trigger action according to the selected single, three-round burst, or automatic mode.
func _start_weapon_fire() -> void:
	if _active_weapon_index < 0 or _is_reloading:
		return

	match _fire_mode:
		FireMode.SINGLE:
			if _fire_cooldown <= 0.0:
				_fire_weapon_round()
		FireMode.BURST:
			if _burst_shots_remaining <= 0 and _fire_cooldown <= 0.0:
				var available_rounds := _weapon_magazine_ammo[_active_weapon_index]
				if available_rounds <= 0:
					_refresh_ammunition_hud()
					return
				_burst_shot_index = 0
				if _fire_weapon_round(0):
					_schedule_burst_shots(available_rounds)
		FireMode.AUTOMATIC:
			_fire_held = true
			if _fire_cooldown <= 0.0 and not _fire_weapon_round():
				_fire_held = false


## Computes a mode-dependent spread cone, resolves a hitscan hit, and consumes one magazine round.
func _fire_weapon_round(burst_index: int = 0) -> bool:
	if _camera == null or _active_weapon_index < 0 or _is_reloading:
		return false
	if _weapon_magazine_ammo[_active_weapon_index] <= 0:
		_fire_held = false
		_burst_shots_remaining = 0
		_refresh_ammunition_hud()
		return false

	_weapon_magazine_ammo[_active_weapon_index] -= 1
	_refresh_ammunition_hud()
	_play_weapon_fire_feedback()

	_last_shot_spread = _calculate_shot_spread(burst_index)
	_last_shot_direction = _create_shot_direction(_last_shot_spread)
	_shot_directions.append(_last_shot_direction)
	if _shot_directions.size() > 48:
		_shot_directions.pop_front()

	var ray_start := _camera.global_position
	var ray_end := ray_start + _last_shot_direction * WEAPON_HITSCAN_DISTANCE
	var query := PhysicsRayQueryParameters3D.create(ray_start, ray_end)
	query.exclude = [get_rid()]
	query.collide_with_areas = true
	var hit_result := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit_result.is_empty():
		var hit_collider := hit_result.get("collider") as Node
		if hit_collider != null and hit_collider.has_meta("hit_zone"):
			var damage_target := hit_collider.get_parent()
			if damage_target != null and damage_target.has_method("apply_damage"):
				var hit_zone := StringName(hit_collider.get_meta("hit_zone"))
				var applied_damage := float(damage_target.call(
					"apply_damage",
					WEAPON_BASE_DAMAGE[_active_weapon_index],
					hit_result["position"],
					hit_zone
				))
				if applied_damage > 0.0:
					_show_hit_feedback(applied_damage, bool(damage_target.call("is_neutralized")))

	var recoil_amount := RECOIL_PITCH_SINGLE
	var bloom_amount := CROSSHAIR_BLOOM_SINGLE
	if _fire_mode == FireMode.BURST:
		recoil_amount = RECOIL_PITCH_BURST
		bloom_amount = CROSSHAIR_BLOOM_BURST
	elif _fire_mode == FireMode.AUTOMATIC:
		recoil_amount = RECOIL_PITCH_AUTOMATIC
		bloom_amount = CROSSHAIR_BLOOM_AUTOMATIC
	_recoil_pitch = minf(_recoil_pitch + recoil_amount, RECOIL_PITCH_LIMIT)
	_crosshair_bloom = minf(_crosshair_bloom + bloom_amount, CROSSHAIR_BLOOM_LIMIT)
	_fire_cooldown = FIRE_INTERVAL
	_shot_sequence_reset_timer = SPREAD_SEQUENCE_RESET_TIME
	return true


## Calculates the active fire mode spread and advances the current shot sequence.
func _calculate_shot_spread(burst_index: int = 0) -> float:
	var shot_spread := lerpf(HIPFIRE_BASE_SPREAD, ADS_BASE_SPREAD, _aim_blend)
	match _fire_mode:
		FireMode.SINGLE:
			_shots_in_sequence = 1
		FireMode.BURST:
			_shots_in_sequence = burst_index + 1
			shot_spread += float(burst_index) * BURST_SPREAD_INCREMENT
		FireMode.AUTOMATIC:
			if _shot_sequence_reset_timer <= 0.0:
				_shots_in_sequence = 0
			_shots_in_sequence += 1
			shot_spread += float(_shots_in_sequence - 1) * AUTOMATIC_SPREAD_INCREMENT
			shot_spread = minf(shot_spread, AUTOMATIC_SPREAD_LIMIT)
	return shot_spread


## Samples a normalized camera-relative hitscan direction inside the supplied spread cone.
func _create_shot_direction(shot_spread: float) -> Vector3:
	assert(_camera != null, "A hitscan direction requires the active first-person camera.")
	var camera_basis := _camera.global_transform.basis.orthonormalized()
	var forward := -camera_basis.z
	var right := camera_basis.x
	var up := camera_basis.y
	var radial_distance := sqrt(_shot_rng.randf()) * tan(shot_spread)
	var radial_angle := _shot_rng.randf_range(0.0, TAU)
	return (
		forward +
		right * radial_distance * cos(radial_angle) +
		up * radial_distance * sin(radial_angle)
	).normalized()


## Initializes the index, remaining round count, and interval for the shots after a burst trigger round.
func _schedule_burst_shots(available_rounds: int) -> void:
	assert(available_rounds > 0 and available_rounds <= WEAPON_MAGAZINE_CAPACITY)
	_burst_shot_index = 0
	_burst_shots_remaining = mini(BURST_SHOT_COUNT, available_rounds) - 1
	_burst_shot_timer = BURST_SHOT_INTERVAL if _burst_shots_remaining > 0 else 0.0


## Cycles single fire, three-round burst, and automatic fire and displays the selected mode.
func _cycle_fire_mode() -> void:
	_fire_mode = wrapi(_fire_mode + 1, FireMode.SINGLE, FireMode.AUTOMATIC + 1)
	_fire_held = false
	_burst_shots_remaining = 0
	_burst_shot_timer = 0.0
	_shots_in_sequence = 0
	_show_fire_mode()


## Displays the currently selected fire mode in the active interface language.
func _show_fire_mode() -> void:
	if _fire_mode_label == null:
		return

	var locale := GameSettings.get_locale()
	var mode_text := ""
	match _fire_mode:
		FireMode.SINGLE:
			mode_text = "ОДИНОЧНЫЙ" if locale != "en" else "SINGLE"
		FireMode.BURST:
			mode_text = "ОЧЕРЕДЬ ×3" if locale != "en" else "BURST ×3"
		FireMode.AUTOMATIC:
			mode_text = "АВТОМАТ" if locale != "en" else "AUTOMATIC"
	_fire_mode_label.text = ("РЕЖИМ: " if locale != "en" else "FIRE MODE: ") + mode_text
	_fire_mode_label.visible = true
	_fire_mode_label.modulate.a = 1.0
	_fire_mode_label_timer = 1.7


## Refreshes the active weapon's magazine and reserve ammunition display.
func _refresh_ammunition_hud() -> void:
	if _ammo_hud_label == null:
		return
	if _active_weapon_index < 0:
		_ammo_hud_label.text = ""
		return

	var locale := GameSettings.get_locale()
	var magazine_ammo := _weapon_magazine_ammo[_active_weapon_index]
	var reserve_ammo := _weapon_reserve_ammo[_active_weapon_index]
	if _is_reloading and _reloading_weapon_index == _active_weapon_index:
		var reload_text := "ПЕРЕЗАРЯДКА" if locale != "en" else "RELOADING"
		_ammo_hud_label.text = "%s  %.1f" % [reload_text, _reload_timer]
	elif magazine_ammo <= 0:
		var empty_text := "ПУСТО — R" if locale != "en" else "EMPTY — R"
		_ammo_hud_label.text = "%s    %03d" % [empty_text, reserve_ammo]
	else:
		var weapon_name := "АК-74М" if _active_weapon_index == WEAPON_AK74M else "АК-12"
		_ammo_hud_label.text = "%s    %02d / %03d" % [weapon_name, magazine_ammo, reserve_ammo]


## Starts a timed reload for the active weapon when its magazine and reserve permit ammunition transfer.
func _start_weapon_reload() -> void:
	if _active_weapon_index < 0 or _is_reloading:
		return

	var magazine_ammo := _weapon_magazine_ammo[_active_weapon_index]
	if magazine_ammo >= WEAPON_MAGAZINE_CAPACITY or _weapon_reserve_ammo[_active_weapon_index] <= 0:
		_refresh_ammunition_hud()
		return

	_is_reloading = true
	_reloading_weapon_index = _active_weapon_index
	_reload_timer = WEAPON_RELOAD_DURATION[_active_weapon_index]
	_fire_held = false
	_burst_shots_remaining = 0
	_burst_shot_timer = 0.0
	_refresh_ammunition_hud()


## Advances the reload timer and transfers reserve rounds into the magazine when the action completes.
func _update_weapon_reload(delta: float) -> void:
	if not _is_reloading:
		return

	_reload_timer = maxf(_reload_timer - delta, 0.0)
	if _reload_timer <= 0.0:
		_finish_weapon_reload()
	else:
		_refresh_ammunition_hud()


## Transfers the maximum available number of reserve rounds into the reloading weapon's magazine.
func _finish_weapon_reload() -> void:
	if _reloading_weapon_index < 0 or _reloading_weapon_index >= _weapon_magazine_ammo.size():
		push_error("The active reload references an unavailable weapon slot.")
		_is_reloading = false
		_reloading_weapon_index = -1
		return

	var weapon_index := _reloading_weapon_index
	var missing_rounds := WEAPON_MAGAZINE_CAPACITY - _weapon_magazine_ammo[weapon_index]
	var transferred_rounds := mini(missing_rounds, _weapon_reserve_ammo[weapon_index])
	_weapon_magazine_ammo[weapon_index] += transferred_rounds
	_weapon_reserve_ammo[weapon_index] -= transferred_rounds
	_is_reloading = false
	_reload_timer = 0.0
	_reloading_weapon_index = -1
	_refresh_ammunition_hud()


## Displays a brief localized hit confirmation after a damageable soldier receives a shot.
func _show_hit_feedback(applied_damage: float, target_neutralized: bool) -> void:
	if _hit_feedback_label == null:
		return

	var locale := GameSettings.get_locale()
	if target_neutralized:
		_hit_feedback_label.text = "ЦЕЛЬ УСТРАНЕНА" if locale != "en" else "TARGET NEUTRALIZED"
	else:
		_hit_feedback_label.text = "ПОПАДАНИЕ  -%d" % roundi(applied_damage) if locale != "en" else "HIT  -%d" % roundi(applied_damage)
	_hit_feedback_label.visible = true
	_hit_feedback_label.modulate.a = 1.0
	_hit_feedback_timer = 0.85


## Fades the hit confirmation label after its display interval.
func _update_hit_feedback(delta: float) -> void:
	if _hit_feedback_timer <= 0.0 or _hit_feedback_label == null:
		return

	_hit_feedback_timer = maxf(_hit_feedback_timer - delta, 0.0)
	_hit_feedback_label.modulate.a = clampf(_hit_feedback_timer / 0.2, 0.0, 1.0)
	if _hit_feedback_timer <= 0.0:
		_hit_feedback_label.visible = false


## Positions the active rifle at the torso carry anchor and solves both arm and fingertip contacts against its grips.
func _update_weapon_pose() -> void:
	if _active_weapon_index < 0:
		return

	_body_skeleton.force_update_all_bone_transforms()
	_fit_weapon_to_character_hands(_active_weapon_index)
	_update_finger_contact_pose()


## Places each rifle in front of the torso and solves both anatomical arm chains toward its grip points.
func _fit_weapon_to_character_hands(weapon_index: int) -> void:
	if _body_skeleton == null or _camera == null or _weapon_attachment == null:
		return

	var skeleton_to_weapon := _weapon_attachment.global_transform.affine_inverse() * _body_skeleton.global_transform
	var base_scale := _weapon_base_scales[weapon_index]
	var weapon_basis := Basis(_weapon_base_rotations[weapon_index]).scaled(Vector3.ONE * base_scale)
	var weapon_position := WEAPON_HIP_POSITION.lerp(AIM_WEAPON_POSITION, _aim_blend)
	var weapon := _weapon_models[weapon_index]
	weapon.transform = Transform3D(weapon_basis, weapon_position)

	_weapon_grip_right[weapon_index] = weapon.transform * _weapon_grip_right_local[weapon_index]
	_weapon_grip_left[weapon_index] = weapon.transform * _weapon_grip_left_local[weapon_index]
	_solve_character_arm_ik(weapon_index, skeleton_to_weapon)


## Returns the average position of the five proximal finger bones in the soldier skeleton space.
func _get_hand_palm_center(side: String) -> Vector3:
	var finger_chains: Array = RIGHT_FINGER_CHAINS if side == "Right" else LEFT_FINGER_CHAINS
	var palm_center := Vector3.ZERO

	for finger_chain in finger_chains:
		var bone_index := _body_skeleton.find_bone(finger_chain[0])
		if bone_index < 0:
			push_error("The %s hand is missing a proximal finger bone: %s" % [side, finger_chain[0]])
			continue
		palm_center += _body_skeleton.get_bone_global_pose(bone_index).origin

	return palm_center / float(finger_chains.size())


## Rotates the soldier shoulder, upper arm, and forearm chains until both palms reach the weapon grips.
func _solve_character_arm_ik(weapon_index: int, skeleton_to_weapon: Transform3D) -> void:
	var weapon_to_skeleton := skeleton_to_weapon.affine_inverse()
	var right_target: Vector3 = weapon_to_skeleton * _weapon_grip_right[weapon_index]
	var left_target: Vector3 = weapon_to_skeleton * _weapon_grip_left[weapon_index]

	_solve_arm_to_palm("Right", right_target, RIGHT_ARM_CHAIN)
	_solve_arm_to_palm("Left", left_target, LEFT_ARM_CHAIN)


## Rotates each upper arm around its shoulder-to-wrist axis so the elbow bends outward without moving the wrist position.
func _orient_arm_elbow(side: String) -> void:
	var upper_arm_index := _body_skeleton.find_bone("mixamorig_%sArm" % side)
	var elbow_index := _body_skeleton.find_bone("mixamorig_%sForeArm" % side)
	var hand_index := _body_skeleton.find_bone("mixamorig_%sHand" % side)
	if upper_arm_index < 0 or elbow_index < 0 or hand_index < 0:
		push_error("The %s arm is missing a joint required for elbow orientation." % side)
		return

	var upper_pose := _body_skeleton.get_bone_global_pose(upper_arm_index)
	var elbow_pose := _body_skeleton.get_bone_global_pose(elbow_index)
	var hand_pose := _body_skeleton.get_bone_global_pose(hand_index)
	var arm_axis := (hand_pose.origin - upper_pose.origin).normalized()
	if arm_axis.length_squared() <= 0.0001:
		push_error("The %s arm has no shoulder-to-wrist direction for elbow orientation." % side)
		return

	var current_elbow := elbow_pose.origin - upper_pose.origin
	var current_pole := current_elbow - arm_axis * current_elbow.dot(arm_axis)
	var side_sign := -1.0 if side == "Left" else 1.0
	var desired_outward := _body_skeleton.global_transform.basis.orthonormalized().inverse() * (global_transform.basis.x * side_sign)
	var target_pole := desired_outward - arm_axis * desired_outward.dot(arm_axis)
	if current_pole.length_squared() <= 0.0001 or target_pole.length_squared() <= 0.0001:
		push_error("The %s arm does not have a stable anatomical elbow pole direction." % side)
		return

	current_pole = current_pole.normalized()
	target_pole = target_pole.normalized()
	var pole_angle := atan2(arm_axis.dot(current_pole.cross(target_pole)), current_pole.dot(target_pole))
	if absf(pole_angle) <= 0.0001:
		return

	upper_pose.basis = (Basis(Quaternion(arm_axis, pole_angle)) * upper_pose.basis).orthonormalized()
	_body_skeleton.set_bone_global_pose(upper_arm_index, upper_pose)
	_body_skeleton.force_update_all_bone_transforms()


## Solves one anatomical arm chain while accounting for the wrist-to-palm offset in its current animation.
func _solve_arm_to_palm(side: String, target_palm: Vector3, arm_chain: Array) -> void:
	var hand_bone_name := "mixamorig_%sHand" % side
	var hand_index := _body_skeleton.find_bone(hand_bone_name)
	if hand_index < 0:
		push_error("The soldier arm chain is missing its hand bone: %s" % hand_bone_name)
		return

	for iteration in range(3):
		_body_skeleton.force_update_all_bone_transforms()
		var hand_pose := _body_skeleton.get_bone_global_pose(hand_index)
		var palm_offset := _get_hand_palm_center(side) - hand_pose.origin
		var wrist_target := target_palm - palm_offset
		_solve_skeleton_chain(_body_skeleton, arm_chain, wrist_target, 30)
		_orient_arm_elbow(side)


## Resolves the weapon's right and left grip anchors against the actual imported rifle surfaces.
func _resolve_weapon_grip_points() -> void:
	for index in range(_weapon_models.size()):
		var weapon := _weapon_models[index]
		var right_surface := _find_closest_mesh_surface_point(
			weapon,
			weapon,
			RIGHT_GRIP_MESHES[index],
			_weapon_grip_right_local[index]
		)
		var left_surface := _find_closest_mesh_surface_point(
			weapon,
			weapon,
			LEFT_GRIP_MESHES[index],
			_weapon_grip_left_local[index]
		)

		if right_surface.is_empty() or left_surface.is_empty():
			push_error("Unable to resolve both palm contacts for weapon: %s" % weapon.name)
			continue

		var local_clearance := WEAPON_HAND_CONTACT_CLEARANCE / _weapon_base_scales[index]
		_weapon_grip_right_local[index] = right_surface.point + right_surface.normal * local_clearance
		_weapon_grip_left_local[index] = left_surface.point + left_surface.normal * local_clearance


## Calibrates rifle fingertip targets from the weapon-ready rig and restores the relaxed idle pose.
func _build_weapon_finger_contacts() -> void:
	_weapon_finger_targets.clear()

	for weapon_index in range(_weapon_models.size()):
		_body_animation_player.play("aim_idle")
		_body_animation_player.advance(0.0)
		_update_look_skeleton()
		_body_skeleton.force_update_all_bone_transforms()
		_fit_weapon_to_character_hands(weapon_index)

		var weapon := _weapon_models[weapon_index]
		var finger_targets: Dictionary = {}
		for side_index in range(2):
			var finger_chains: Array = RIGHT_FINGER_CHAINS if side_index == 0 else LEFT_FINGER_CHAINS
			var mesh_name: String = RIGHT_GRIP_MESHES[weapon_index] if side_index == 0 else LEFT_GRIP_MESHES[weapon_index]

			for finger_chain in finger_chains:
				var tip_bone_name: String = finger_chain[-1]
				var tip_bone_index := _body_skeleton.find_bone(tip_bone_name)
				if tip_bone_index < 0:
					push_error("The soldier hand is missing a fingertip bone: %s" % tip_bone_name)
					continue

				var tip_pose := _body_skeleton.get_bone_global_pose(tip_bone_index)
				var query_weapon: Vector3 = weapon.global_transform.affine_inverse() * _body_skeleton.global_transform * tip_pose.origin
				var surface := _find_closest_mesh_surface_point(weapon, weapon, mesh_name, query_weapon)
				if surface.is_empty():
					push_error("Unable to resolve %s contact on %s." % [tip_bone_name, weapon.name])
					continue

				var local_clearance := FINGER_CONTACT_CLEARANCE / _weapon_base_scales[weapon_index]
				finger_targets[tip_bone_name] = surface.point + surface.normal * local_clearance

		_weapon_finger_targets.append(finger_targets)

	_body_animation_player.play("idle")
	_body_animation_player.seek(0.2, true)
	for bone_name in _neutral_arm_poses:
		var bone_index := _body_skeleton.find_bone(bone_name)
		_body_skeleton.set_bone_pose(bone_index, _neutral_arm_poses[bone_name])
	_update_look_skeleton()
	_body_skeleton.force_update_all_bone_transforms()


## Rotates each soldier finger chain so its fingertip reaches the selected rifle surface contact.
func _update_finger_contact_pose() -> void:
	if _body_skeleton == null or _active_weapon_index < 0:
		return
	if _active_weapon_index >= _weapon_finger_targets.size():
		return

	var weapon := _weapon_models[_active_weapon_index]
	var finger_targets: Dictionary = _weapon_finger_targets[_active_weapon_index]
	var skeleton_inverse := _body_skeleton.global_transform.affine_inverse()
	_finger_contact_targets.clear()

	for finger_chain in RIGHT_FINGER_CHAINS + LEFT_FINGER_CHAINS:
		var tip_bone_name: String = finger_chain[-1]
		if not finger_targets.has(tip_bone_name):
			continue

		var target_world: Vector3 = weapon.global_transform * finger_targets[tip_bone_name]
		var target_skeleton: Vector3 = skeleton_inverse * target_world
		var iterations := THUMB_CCD_ITERATIONS if "Thumb" in tip_bone_name else FINGER_CCD_ITERATIONS
		_solve_skeleton_chain(_body_skeleton, finger_chain, target_skeleton, iterations)
		_finger_contact_targets[tip_bone_name] = target_skeleton

	_body_skeleton.force_update_all_bone_transforms()


## Uses shortest-arc cyclic coordinate descent to align a skeletal chain while preserving orthonormal bone transforms.
func _solve_skeleton_chain(skeleton: Skeleton3D, bone_chain: Array, target: Vector3, iterations: int) -> void:
	var tip_index := skeleton.find_bone(bone_chain[-1])
	if tip_index < 0:
		push_error("Skeletal chain tip bone is missing: %s" % bone_chain[-1])
		return

	for iteration in range(iterations):
		for joint_offset in range(bone_chain.size() - 2, -1, -1):
			var joint_index := skeleton.find_bone(bone_chain[joint_offset])
			if joint_index < 0:
				push_error("Skeletal chain joint is missing: %s" % bone_chain[joint_offset])
				return

			var joint_pose := skeleton.get_bone_global_pose(joint_index)
			var tip_pose := skeleton.get_bone_global_pose(tip_index)
			var to_tip := tip_pose.origin - joint_pose.origin
			var to_target := target - joint_pose.origin
			if not to_tip.is_finite() or not to_target.is_finite():
				return
			if to_tip.length_squared() <= 0.000001 or to_target.length_squared() <= 0.000001:
				continue

			var rotation_delta := Quaternion(to_tip.normalized(), to_target.normalized())
			var joint_basis := joint_pose.basis.orthonormalized()
			joint_pose.basis = (Basis(rotation_delta) * joint_basis).orthonormalized()
			skeleton.set_bone_global_pose(joint_index, joint_pose)
			skeleton.force_update_all_bone_transforms()



## Finds the closest triangle point and its outward normal in a reference node's coordinate space.
func _find_closest_mesh_surface_point(root_node: Node3D, reference: Node3D, mesh_name: String, target: Vector3) -> Dictionary:
	var best_distance := INF
	var best_point := Vector3.ZERO
	var best_normal := Vector3.UP
	var reference_inverse := reference.global_transform.affine_inverse()

	for mesh_instance in _collect_mesh_instances(root_node):
		if mesh_name != "" and mesh_instance.name != mesh_name:
			continue
		if mesh_instance.mesh == null:
			continue

		var mesh_transform := reference_inverse * mesh_instance.global_transform
		for surface_index in range(mesh_instance.mesh.get_surface_count()):
			var arrays := mesh_instance.mesh.surface_get_arrays(surface_index)
			var vertices := arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
			var indices := arrays[Mesh.ARRAY_INDEX] as PackedInt32Array
			var triangle_count := indices.size() / 3 if not indices.is_empty() else vertices.size() / 3

			for triangle_index in range(triangle_count):
				var vertex_index_a := indices[triangle_index * 3] if not indices.is_empty() else triangle_index * 3
				var vertex_index_b := indices[triangle_index * 3 + 1] if not indices.is_empty() else triangle_index * 3 + 1
				var vertex_index_c := indices[triangle_index * 3 + 2] if not indices.is_empty() else triangle_index * 3 + 2
				var point_a: Vector3 = mesh_transform * vertices[vertex_index_a]
				var point_b: Vector3 = mesh_transform * vertices[vertex_index_b]
				var point_c: Vector3 = mesh_transform * vertices[vertex_index_c]
				var closest_point := _closest_point_on_triangle(target, point_a, point_b, point_c)
				var distance := closest_point.distance_to(target)

				if distance < best_distance:
					var normal := (point_b - point_a).cross(point_c - point_a).normalized()
					if normal.dot(target - closest_point) < 0.0:
						normal = -normal
					best_distance = distance
					best_point = closest_point
					best_normal = normal

	if is_inf(best_distance):
		return {}

	return {
		"point": best_point,
		"normal": best_normal,
		"distance": best_distance
	}


## Merges the bounds of a named mesh after transforming it into the reference coordinate space.
func _get_mesh_bounds_in_space(root_node: Node3D, reference: Node3D, mesh_name: String) -> AABB:
	var result := AABB()
	var initialized := false
	var reference_inverse := reference.global_transform.affine_inverse()

	for mesh_instance in _collect_mesh_instances(root_node):
		if mesh_instance.name != mesh_name:
			continue

		var mesh_transform := reference_inverse * mesh_instance.global_transform
		var bounds: AABB = mesh_transform * mesh_instance.get_aabb()
		if initialized:
			result = result.merge(bounds)
		else:
			result = bounds
			initialized = true

	if not initialized:
		push_error("Unable to find grip mesh bounds for: %s" % mesh_name)
	return result


## Returns the closest point on a triangle to an arbitrary point.
func _closest_point_on_triangle(point: Vector3, a: Vector3, b: Vector3, c: Vector3) -> Vector3:
	var ab := b - a
	var ac := c - a
	var ap := point - a
	var d1 := ab.dot(ap)
	var d2 := ac.dot(ap)
	if d1 <= 0.0 and d2 <= 0.0:
		return a

	var bp := point - b
	var d3 := ab.dot(bp)
	var d4 := ac.dot(bp)
	if d3 >= 0.0 and d4 <= d3:
		return b

	var vc := d1 * d4 - d3 * d2
	if vc <= 0.0 and d1 >= 0.0 and d3 <= 0.0:
		return a + ab * (d1 / (d1 - d3))

	var cp := point - c
	var d5 := ab.dot(cp)
	var d6 := ac.dot(cp)
	if d6 >= 0.0 and d5 <= d6:
		return c

	var vb := d5 * d2 - d1 * d6
	if vb <= 0.0 and d2 >= 0.0 and d6 <= 0.0:
		return a + ac * (d2 / (d2 - d6))

	var va := d3 * d6 - d5 * d4
	if va <= 0.0 and (d4 - d3) >= 0.0 and (d5 - d6) >= 0.0:
		var w := (d4 - d3) / ((d4 - d3) + (d5 - d6))
		return b + (c - b) * w

	var inverse := 1.0 / (va + vb + vc)
	return a + ab * (vb * inverse) + ac * (vc * inverse)


## Collects all mesh instances below a model root.
func _collect_mesh_instances(node: Node) -> Array[MeshInstance3D]:
	var result: Array[MeshInstance3D] = []
	if node is MeshInstance3D:
		result.append(node as MeshInstance3D)
	for child in node.get_children():
		result.append_array(_collect_mesh_instances(child))
	return result


## Builds an orthonormal grip frame from the hand-to-hand axis and a reference up direction.
func _make_grip_frame(direction: Vector3, reference_up: Vector3) -> Basis:
	var forward := direction.normalized()
	var up := reference_up - forward * reference_up.dot(forward)

	if up.length_squared() <= 0.000001:
		push_error("The first-person grip up direction is parallel to the hand alignment axis.")
		return Basis()

	up = up.normalized()
	var right := forward.cross(up).normalized()
	up = right.cross(forward).normalized()
	return Basis(right, up, -forward)


## Applies the AK-74M PBR material to every mesh in the imported weapon hierarchy.
func _apply_weapon_material(node: Node, material: StandardMaterial3D) -> void:
	if node is MeshInstance3D:
		(node as MeshInstance3D).material_override = material

	for child in node.get_children():
		_apply_weapon_material(child, material)


## Creates a PBR material that uses the imported AK-12 vertex colors as its albedo.
func _make_vertex_color_material(metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color.WHITE
	material.vertex_color_use_as_albedo = true
	material.metallic = metallic
	material.roughness = roughness
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return material


## Shows the requested rifle and aligns the soldier's animated hands to its grip surfaces.
func _switch_weapon(weapon_index: int) -> void:
	if weapon_index < 0 or weapon_index >= _weapon_models.size():
		push_error("Requested weapon slot is not available: %d" % weapon_index)
		return

	_fire_held = false
	_burst_shots_remaining = 0
	_burst_shot_timer = 0.0
	for index in range(_weapon_models.size()):
		_weapon_models[index].visible = index == weapon_index

	_active_weapon_index = weapon_index
	if _weapon_crosshair != null:
		_weapon_crosshair.call("set_weapon_profile", weapon_index)
	_shots_in_sequence = 0
	_refresh_ammunition_hud()
	_update_weapon_pose()


## Applies mouse delta to the player yaw and the skeletal head pitch.
func _apply_mouse_look(relative: Vector2) -> void:
	rotate_y(-relative.x * MOUSE_SENSITIVITY)
	_camera_pitch = clampf(_camera_pitch - relative.y * MOUSE_SENSITIVITY, -PITCH_LIMIT, PITCH_LIMIT)


## Reads mouse, keyboard, and gamepad actions for camera movement, toggled aiming, weapons, jumping, pause, and cursor capture.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key_event := event as InputEventKey
		if key_event.keycode == KEY_ESCAPE or key_event.physical_keycode == KEY_ESCAPE:
			_toggle_pause_dialog()
			get_viewport().set_input_as_handled()
			return
		if key_event.keycode == KEY_V or key_event.physical_keycode == KEY_V:
			_cycle_fire_mode()
			get_viewport().set_input_as_handled()
			return
		if key_event.keycode == KEY_R or key_event.physical_keycode == KEY_R:
			_start_weapon_reload()
			get_viewport().set_input_as_handled()
			return

	if _pause_dialog_open:
		if event is InputEventKey and event.pressed and not event.echo:
			var key_event := event as InputEventKey
			if key_event.keycode == KEY_ENTER or key_event.keycode == KEY_KP_ENTER:
				var focused_control := get_viewport().gui_get_focus_owner()
				if focused_control is Button:
					(focused_control as Button).pressed.emit()
				get_viewport().set_input_as_handled()
		return

	if event is InputEventMouseMotion:
		if _discard_next_mouse_motion:
			_discard_next_mouse_motion = false
		elif Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			_apply_mouse_look((event as InputEventMouseMotion).relative)

	if event is InputEventMouseButton:
		var mouse_button := event as InputEventMouseButton
		if mouse_button.button_index == MOUSE_BUTTON_LEFT:
			if mouse_button.pressed:
				if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
					_discard_next_mouse_motion = true
					Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
				else:
					_start_weapon_fire()
			else:
				_fire_held = false

	if event.is_action_pressed("player_aim"):
		_aim_requested = not _aim_requested
		_update_aim_visibility()

	if event.is_action_pressed("player_weapon_1"):
		_switch_weapon(WEAPON_AK74M)
	elif event.is_action_pressed("player_weapon_2"):
		_switch_weapon(WEAPON_AK12)

	if event.is_action_pressed("player_jump"):
		_jump_requested = true


## Blends idle, walking, sprinting, crouched, takeoff, airborne, and landing animations.
func _update_player_animation(delta: float = 1.0 / 60.0) -> void:
	if _body_animation_player == null or _is_landing:
		return

	if _is_jumping:
		if _has_left_ground and _body_animation_player.current_animation == "jump_start":
			if _body_animation_player.current_animation_position >= 0.28:
				_body_animation_player.play("jump", 0.18)
		return

	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	var animation_name := "idle"

	if _is_crouching:
		animation_name = "crouch_walk" if horizontal_speed > 0.12 else "crouch_idle"
	elif horizontal_speed > 0.12:
		animation_name = "sprint" if _is_sprinting else "walk"

	if _body_animation_player.current_animation != animation_name:
		_body_animation_player.play(animation_name, ANIMATION_TRANSITION_TIME)
		if animation_name == "idle":
			_body_animation_player.seek(0.2, true)

	var target_speed_scale := 1.0
	if animation_name == "walk":
		target_speed_scale = clampf(horizontal_speed / WALK_SPEED, 0.75, 1.5)
	elif animation_name == "sprint":
		target_speed_scale = clampf(horizontal_speed / RUN_SPEED, 0.8, 1.35)
	elif animation_name == "crouch_walk":
		target_speed_scale = clampf(horizontal_speed / CROUCH_SPEED, 0.75, 1.3)

	_body_animation_player.speed_scale = move_toward(
		_body_animation_player.speed_scale,
		target_speed_scale,
		delta * 3.5
	)


## Returns the body to locomotion animation after the one-shot landing clip finishes.
func _on_body_animation_finished(animation_name: StringName) -> void:
	if animation_name == "jump_land":
		_is_landing = false
		_update_player_animation()


## Creates the modal pause and return-to-menu confirmation layer above the first-person view.
func _build_pause_dialog() -> void:
	var canvas := CanvasLayer.new()
	canvas.name = "PauseDialogLayer"
	canvas.layer = 100
	canvas.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(canvas)

	_pause_dialog_root = Control.new()
	_pause_dialog_root.name = "PauseDialog"
	_pause_dialog_root.process_mode = Node.PROCESS_MODE_ALWAYS
	_pause_dialog_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pause_dialog_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_pause_dialog_root.hide()
	canvas.add_child(_pause_dialog_root)

	var dimmer := ColorRect.new()
	dimmer.color = Color(0.0, 0.0, 0.0, 0.78)
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	_pause_dialog_root.add_child(dimmer)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pause_dialog_root.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(560, 280)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.055, 0.068, 0.058, 0.99)
	panel_style.border_color = Color(0.48, 0.34, 0.16, 1.0)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(3)
	panel_style.content_margin_left = 38.0
	panel_style.content_margin_top = 34.0
	panel_style.content_margin_right = 38.0
	panel_style.content_margin_bottom = 34.0
	panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(panel)

	var content := VBoxContainer.new()
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 22)
	panel.add_child(content)

	_pause_dialog_title = Label.new()
	_pause_dialog_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pause_dialog_title.add_theme_font_size_override("font_size", 32)
	_pause_dialog_title.add_theme_color_override("font_color", Color(0.86, 0.78, 0.61, 1.0))
	content.add_child(_pause_dialog_title)

	_pause_dialog_message = Label.new()
	_pause_dialog_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pause_dialog_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_pause_dialog_message.add_theme_font_size_override("font_size", 19)
	_pause_dialog_message.add_theme_color_override("font_color", Color(0.75, 0.78, 0.70, 1.0))
	content.add_child(_pause_dialog_message)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 16)
	content.add_child(buttons)

	_pause_dialog_confirm_button = _create_pause_dialog_button("", _confirm_return_to_main_menu)
	_pause_dialog_confirm_button.custom_minimum_size = Vector2(230, 54)
	buttons.add_child(_pause_dialog_confirm_button)

	_pause_dialog_cancel_button = _create_pause_dialog_button("", _close_pause_dialog)
	_pause_dialog_cancel_button.custom_minimum_size = Vector2(230, 54)
	buttons.add_child(_pause_dialog_cancel_button)


## Creates a styled, keyboard-focusable pause dialog button connected to the supplied action.
func _create_pause_dialog_button(label_text: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = Vector2(230, 54)
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size", 18)

	var normal_style := StyleBoxFlat.new()
	normal_style.bg_color = Color(0.11, 0.145, 0.125, 0.96)
	normal_style.border_color = Color(0.25, 0.32, 0.26, 1.0)
	normal_style.set_border_width_all(1)
	normal_style.set_corner_radius_all(3)

	var hover_style := normal_style.duplicate() as StyleBoxFlat
	hover_style.bg_color = Color(0.17, 0.22, 0.18, 1.0)

	button.add_theme_stylebox_override("normal", normal_style)
	button.add_theme_stylebox_override("hover", hover_style)
	button.add_theme_color_override("font_color", Color(0.79, 0.82, 0.74, 1.0))
	button.add_theme_color_override("font_hover_color", Color(0.94, 0.95, 0.89, 1.0))
	button.pressed.connect(callback)
	return button


## Opens or closes the pause dialog and pauses only an offline single-player session.
func _toggle_pause_dialog() -> void:
	if _pause_dialog_open:
		_close_pause_dialog()
	else:
		_open_pause_dialog(_is_network_game())


## Returns whether the current scene is attached to an active non-offline multiplayer peer.
func _is_network_game() -> bool:
	var peer := multiplayer.multiplayer_peer
	return peer != null and not peer is OfflineMultiplayerPeer


## Shows the localized return-to-menu confirmation and pauses offline gameplay.
func _open_pause_dialog(network_game: bool) -> void:
	_pause_dialog_open = true
	_pause_tree_requested = not network_game
	_aim_requested = false
	_aim_blend = 0.0
	_update_aim_visibility()
	if _camera != null:
		_camera.fov = HIP_FOV
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	var locale := GameSettings.get_locale()
	if locale == "en":
		_pause_dialog_title.text = "PAUSED" if not network_game else "LEAVE MULTIPLAYER GAME?"
		_pause_dialog_message.text = (
			"Game paused. Return to the main menu?"
			if not network_game
			else "The session will continue for other players. Return to the main menu?"
		)
		_pause_dialog_confirm_button.text = "RETURN TO MENU"
		_pause_dialog_cancel_button.text = "CONTINUE"
	else:
		_pause_dialog_title.text = "ПАУЗА" if not network_game else "ВЫХОД ИЗ СЕТЕВОЙ ИГРЫ"
		_pause_dialog_message.text = (
			"Игра приостановлена. Вернуться в главное меню?"
			if not network_game
			else "Игра продолжится для остальных игроков. Вернуться в главное меню?"
		)
		_pause_dialog_confirm_button.text = "В ГЛАВНОЕ МЕНЮ"
		_pause_dialog_cancel_button.text = "ПРОДОЛЖИТЬ"

	_pause_dialog_root.show()
	_pause_dialog_cancel_button.grab_focus()
	if _pause_tree_requested:
		get_tree().paused = true


## Closes the pause dialog, resumes offline gameplay, and restores mouse capture.
func _close_pause_dialog() -> void:
	_pause_dialog_root.hide()
	_pause_dialog_open = false
	if _pause_tree_requested:
		get_tree().paused = false
	_pause_tree_requested = false
	_discard_next_mouse_motion = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Leaves the current multiplayer session and loads the main menu after confirmation.
func _confirm_return_to_main_menu() -> void:
	_pause_dialog_root.hide()
	_pause_dialog_open = false
	get_tree().paused = false
	_pause_tree_requested = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	if _is_network_game():
		multiplayer.multiplayer_peer = null

	var error := get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	if error != OK:
		push_error("Unable to return to the main menu: %s" % error_string(error))


## Applies smoothed movement, crouch dimensions, gravity, jumping, and locomotion animation.
func _physics_process(delta: float) -> void:
	if get_tree().paused or _pause_dialog_open:
		return

	_is_crouching = Input.is_action_pressed("player_crouch")
	_is_sprinting = Input.is_action_pressed("player_sprint") and not _is_crouching and not _aim_requested
	_crouch_blend = move_toward(_crouch_blend, 1.0 if _is_crouching else 0.0, delta * 5.0)

	var crouch_height := lerpf(1.8, 1.18, _crouch_blend)
	_collision_capsule.height = crouch_height
	_collision_shape.position.y = crouch_height * 0.5

	var input_direction := Vector2(
		Input.get_axis("player_move_left", "player_move_right"),
		Input.get_axis("player_move_back", "player_move_forward")
	).limit_length(1.0)

	var forward := -global_transform.basis.z
	var right := global_transform.basis.x
	var move_direction := (right * input_direction.x + forward * input_direction.y).normalized()
	var move_speed := CROUCH_SPEED if _is_crouching else RUN_SPEED if _is_sprinting else WALK_SPEED
	move_speed *= lerpf(1.0, AIM_MOVE_SPEED_MULTIPLIER, _aim_blend)
	var target_velocity := move_direction * move_speed
	var horizontal_velocity := Vector2(velocity.x, velocity.z)
	var target_horizontal_velocity := Vector2(target_velocity.x, target_velocity.z)
	var acceleration := GROUND_ACCELERATION if move_direction.length_squared() > 0.0001 else GROUND_DECELERATION
	horizontal_velocity = horizontal_velocity.move_toward(target_horizontal_velocity, acceleration * delta)
	velocity.x = horizontal_velocity.x
	velocity.z = horizontal_velocity.y

	var grounded_before_move := is_on_floor()
	if _jump_requested and grounded_before_move:
		velocity.y = JUMP_VELOCITY
		_is_jumping = true
		_has_left_ground = false
		_is_landing = false
		_body_animation_player.play("jump_start", 0.12)
	_jump_requested = false

	if not grounded_before_move:
		velocity.y -= float(ProjectSettings.get_setting("physics/3d/default_gravity")) * delta
	elif not _is_jumping:
		velocity.y = 0.0

	move_and_slide()

	if _is_jumping:
		if not is_on_floor():
			_has_left_ground = true
		elif _has_left_ground:
			_is_jumping = false
			_has_left_ground = false
			_is_landing = true
			_body_animation_player.play("jump_land", 0.16)

	_update_player_animation(delta)

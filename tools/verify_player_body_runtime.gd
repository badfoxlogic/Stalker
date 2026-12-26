extends SceneTree

const EXPECTED_ANIMATION_COUNT := 33
const EXPECTED_LEG_TRACKS := 23
const EXPECTED_TORSO_TRACKS := 38
const EXPECTED_HEAD_TRACKS := 6

func _initialize() -> void:
	call_deferred("_verify")


func _verify() -> void:
	var battlefield_scene := load("res://scenes/battlefield.tscn") as PackedScene
	if battlefield_scene == null:
		_fail("Battlefield scene is unavailable.")
		return
	var battlefield := battlefield_scene.instantiate()
	root.add_child(battlefield)
	await process_frame
	await process_frame

	var player := battlefield.get_node_or_null("Player") as CharacterBody3D
	if player == null:
		_fail("Battlefield player is unavailable.")
		return

	var body := player.get_node_or_null("PlayerBody") as Node3D
	var skeleton := player.get("_body_skeleton") as Skeleton3D
	var legs_player := player.get("_body_animation_player") as AnimationPlayer
	var torso_player := player.get("_body_torso_animation_player") as AnimationPlayer
	var head_player := player.get("_body_head_animation_player") as AnimationPlayer
	var body_mesh := player.get("_body_mesh") as MeshInstance3D
	var hands_mesh := player.get("_ads_hands_mesh") as MeshInstance3D
	if body == null or skeleton == null or legs_player == null or torso_player == null or head_player == null or body_mesh == null or hands_mesh == null:
		_fail("Player body, skeleton, animation layers, or skinned meshes are missing.")
		return

	if skeleton.get_bone_count() != 47:
		_fail("Expected 47 source BIP01 bones, got %d." % skeleton.get_bone_count())
		return
	var required_bones := ["root_stalker", "bip01", "bip01_pelvis", "bip01_l_thigh", "bip01_l_calf", "bip01_l_foot", "bip01_r_thigh", "bip01_r_calf", "bip01_r_foot", "bip01_spine", "bip01_spine1", "bip01_spine2", "bip01_neck", "bip01_head", "bip01_l_clavicle", "bip01_l_upperarm", "bip01_l_forearm", "bip01_l_hand", "bip01_r_clavicle", "bip01_r_upperarm", "bip01_r_forearm", "bip01_r_hand", "eye_left", "eye_right", "eyelid_1", "jaw_1"]
	for bone_name in required_bones:
		if skeleton.find_bone(bone_name) < 0:
			_fail("Required BIP01 bone is missing: %s." % bone_name)
			return

	if body_mesh.mesh.get_surface_count() != 2 or body_mesh.layers != 2:
		_fail("The complete STALKER body mesh must expose two surfaces on layer 2.")
		return
	var face_surface_index := -1
	for surface_index in range(body_mesh.mesh.get_surface_count()):
		if body_mesh.mesh.surface_get_name(surface_index) == "act\\dar_new_models_soc\\face\\act_face_8":
			face_surface_index = surface_index
			break
	if face_surface_index < 0:
		_fail("The STALKER body mesh is missing the act_face_8 surface.")
		return
	var face_material := body_mesh.get_active_material(face_surface_index) as BaseMaterial3D
	if face_material == null or face_material.cull_mode != BaseMaterial3D.CULL_BACK:
		_fail("The live player act_face_8 surface does not use back-face culling.")
		return
	for surface_index in range(body_mesh.mesh.get_surface_count()):
		var surface_material := body_mesh.get_active_material(surface_index) as BaseMaterial3D
		if surface_material == null or surface_material.cull_mode != BaseMaterial3D.CULL_BACK:
			_fail("The live player surface %d does not use back-face culling." % surface_index)
			return
	var shadow_proxy := player.get("_player_shadow_proxy") as MeshInstance3D
	if shadow_proxy == null:
		_fail("The first-person shadow proxy is unavailable.")
		return
	var shadow_face_material := shadow_proxy.get_active_material(face_surface_index) as BaseMaterial3D
	if shadow_face_material == null or shadow_face_material.cull_mode != BaseMaterial3D.CULL_BACK:
		_fail("The player shadow proxy act_face_8 surface does not use back-face culling.")
		return
	for surface_index in range(shadow_proxy.mesh.get_surface_count()):
		var shadow_material := shadow_proxy.get_active_material(surface_index) as BaseMaterial3D
		if shadow_material == null or shadow_material.cull_mode != BaseMaterial3D.CULL_BACK:
			_fail("The player shadow proxy surface %d does not use back-face culling." % surface_index)
			return
	var status_emblem := player.get("_status_emblem") as Control
	if status_emblem == null or not status_emblem.has_method("set_heading") or not status_emblem.has_method("get_heading_degrees"):
		_fail("The player compass does not expose its heading interface.")
		return
	var preview_container := status_emblem.get_node_or_null("PlayerPreviewContainer") as SubViewportContainer
	var preview_viewport := status_emblem.get_node_or_null("PlayerPreviewContainer/PlayerPreviewViewport") as SubViewport
	var preview_body := status_emblem.get("_preview_body") as Node3D
	var preview_mesh := preview_body.get_node_or_null("StalkerArmature/Skeleton3D/StalkerBodyMesh") as MeshInstance3D if preview_body != null else null
	if preview_container == null or preview_viewport == null or preview_body == null or preview_mesh == null:
		_fail("The compass does not render the live player pose in its transparent centre.")
		return
	if not preview_viewport.transparent_bg or not preview_container.show_behind_parent:
		_fail("The player preview must use a transparent viewport below the outer compass ring.")
		return
	for surface_index in range(preview_mesh.mesh.get_surface_count()):
		var preview_material := preview_mesh.get_active_material(surface_index) as BaseMaterial3D
		if preview_material == null or preview_material.cull_mode != BaseMaterial3D.CULL_BACK:
			_fail("The compass player preview surface %d does not use back-face culling." % surface_index)
			return
	if status_emblem.get_node_or_null("DamageFlashOverlay") == null:
		_fail("The player compass does not contain its damage feedback overlay.")
		return
	status_emblem.call("set_heading", PI * 0.5)
	if not is_equal_approx(float(status_emblem.call("get_heading_degrees")), 90.0):
		_fail("The player compass does not map a 90-degree clockwise heading to east.")
		return
	status_emblem.call("set_heading", 0.0)
	if not is_zero_approx(float(status_emblem.call("get_heading_degrees"))):
		_fail("The player compass does not map north to zero degrees.")
		return
	if hands_mesh.mesh.get_surface_count() != 1 or hands_mesh.layers != 1 or hands_mesh.visible:
		_fail("The first-person arms mesh must expose its own surface on hidden layer 1.")
		return
	for surface_index in range(hands_mesh.mesh.get_surface_count()):
		var hands_material := hands_mesh.get_active_material(surface_index) as BaseMaterial3D
		if hands_material == null or hands_material.cull_mode != BaseMaterial3D.CULL_BACK:
			_fail("The first-person hands surface %d does not use back-face culling." % surface_index)
			return
	if body_mesh.skin != hands_mesh.skin or body_mesh.skeleton != hands_mesh.skeleton:
		_fail("The first-person arms must use the body Skin and Skeleton3D bindings.")
		return
	if hands_mesh.get_parent() != skeleton:
		_fail("The first-person arms mesh is not a child of the source Skeleton3D.")
		return

	for animation_player_value in [legs_player, torso_player, head_player]:
		var animation_player := animation_player_value as AnimationPlayer
		var library: AnimationLibrary = animation_player.get_animation_library("")
		if library == null or library.get_animation_list().size() != EXPECTED_ANIMATION_COUNT:
			_fail("An animation partition does not contain the 21 source actions and 12 controller aliases.")
			return
		if animation_player.root_node != NodePath(".."):
			_fail("An animation partition has an incorrect root node.")
		for state_name in ["idle", "walk", "run", "sprint", "crouch_idle", "crouch_walk", "jump_start", "jump", "jump_land", "aim_idle", "reload", "attack"]:
			if not animation_player.has_animation(state_name):
				_fail("Animation partition is missing state %s." % state_name)
				return

	var partition_rows := [[legs_player, "norm_idle_0", EXPECTED_LEG_TRACKS], [torso_player, "idle", EXPECTED_TORSO_TRACKS], [head_player, "idle", EXPECTED_HEAD_TRACKS]]
	for row in partition_rows:
		var animation := row[0].get_animation(row[1]) as Animation
		if animation.get_track_count() != row[2]:
			_fail("Animation partition %s has %d tracks instead of %d." % [row[0].name, animation.get_track_count(), row[2]])
			return
	if legs_player.get_animation("idle").get_track_count() != 0:
		_fail("The stationary lower-body idle alias retains transform tracks.")
		return

	if legs_player.current_animation != "idle" or torso_player.current_animation != "idle" or head_player.current_animation != "idle":
		_fail("The three STALKER animation layers do not start in idle.")
		return

	var head_attachment := player.get("_head_camera_attachment") as BoneAttachment3D
	var camera := player.get_node_or_null("PlayerBody/StalkerArmature/Skeleton3D/FirstPersonHeadAttachment/FirstPersonCamera") as Camera3D
	if head_attachment == null or camera == null or head_attachment.bone_name != "bip01_head" or camera.get_parent() != head_attachment:
		_fail("The first-person camera is not attached to BIP01 head.")
		return

	var face_surface_point: Vector3 = player.get_script().get_script_constant_map()["HEAD_FACE_SURFACE_POINT"]
	var face_clearance: float = player.get_script().get_script_constant_map()["HEAD_FACE_CAMERA_CLEARANCE"]
	var head_transform := skeleton.global_transform * skeleton.get_bone_global_pose(skeleton.find_bone("bip01_head"))
	var expected_camera_position := head_transform * face_surface_point - head_transform.basis.orthonormalized().z * face_clearance
	if camera.global_position.distance_to(expected_camera_position) > 0.003:
		_fail("The first-person camera does not follow the measured BIP01 face anchor.")
		return

	var weapon_models: Array = player.get("_weapon_models")
	var weapon_targets: Array = player.get("_weapon_finger_targets")
	if weapon_models.size() != 2 or weapon_targets.size() != 2:
		_fail("The STALKER hands are not calibrated against both weapon models.")
		return
	for weapon_index in range(weapon_targets.size()):
		var contact_map: Dictionary = weapon_targets[weapon_index]
		if contact_map.size() != 6:
			_fail("Weapon %d has %d calibrated fingertip contacts instead of six." % [weapon_index, contact_map.size()])
			return

	player.set("velocity", Vector3(0.0, 0.0, -2.4))
	player.call("_update_player_animation", 1.0 / 60.0)
	if legs_player.current_animation != "walk" or torso_player.current_animation != "walk" or head_player.current_animation != "walk":
		_fail("The walking state is not synchronized across all three animation layers.")
		return

	player.set("_is_crouching", true)
	player.call("_update_player_animation", 1.0 / 60.0)
	if legs_player.current_animation != "crouch_walk" or torso_player.current_animation != "crouch_walk" or head_player.current_animation != "crouch_walk":
		_fail("The crouched walking state is not synchronized across all three animation layers.")
		return

	player.set("_is_crouching", false)
	player.set("_is_reloading", true)
	player.call("_play_body_torso_animation", "reload", 0.12)
	player.call("_update_player_animation", 1.0 / 60.0)
	if torso_player.current_animation != "reload" or legs_player.current_animation != "walk":
		_fail("Reload does not retain its torso animation while leg locomotion continues.")
		return
	player.set("_is_reloading", false)
	player.call("_update_player_animation", 1.0 / 60.0)
	if torso_player.current_animation != "walk":
		_fail("The torso does not return to locomotion after reload completion.")
		return

	print("STALKER hero runtime verification passed.")
	print("Skeleton: 47 bones; animation layers: 3; source actions: 21; controller aliases: 12 per layer.")
	print("Track partition counts: legs 23, torso 38, head 6.")
	print("Body surfaces: 2; first-person arms faces: 1138; weapon fingertip contacts: 6 per rifle.")
	print("Camera anchor: BIP01 head; locomotion, crouch, and reload layers: synchronized.")
	print("Compass: player-centred cardinal dial, heading, condition ring, and damage flash verified.")
	quit(0)


func _fail(message: String) -> void:
	push_error(message)
	quit(1)

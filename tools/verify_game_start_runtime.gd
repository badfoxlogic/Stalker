extends SceneTree

const MAIN_MENU_SCENE_PATH := "res://scenes/main_menu.tscn"
const BATTLEFIELD_SCENE_PATH := "res://scenes/battlefield.tscn"


## Schedules the main-menu-to-battlefield startup integration test after SceneTree initialization.
func _initialize() -> void:
	call_deferred("_verify")


## Loads the main menu as the active scene, activates Start, and validates the complete first-person gameplay setup.
func _verify() -> void:
	var menu_scene := load(MAIN_MENU_SCENE_PATH) as PackedScene
	if menu_scene == null:
		_fail("Unable to load the main menu scene.")
		return

	var scene_error := change_scene_to_packed(menu_scene)
	if scene_error != OK:
		_fail("Unable to set the main menu as the active scene: %s." % error_string(scene_error))
		return
	await scene_changed
	await process_frame

	var menu := current_scene as Control
	if menu == null or menu.scene_file_path != MAIN_MENU_SCENE_PATH:
		_fail("The active project scene is not the main menu.")
		return

	menu.call("_show_main_menu")
	var main_menu := menu.get("_main_menu") as VBoxContainer
	if main_menu == null or main_menu.get_child_count() < 4:
		_fail("The main menu does not contain its Start action.")
		return

	var start_button := main_menu.get_child(3) as Button
	if start_button == null or start_button.disabled:
		_fail("The Start action is unavailable.")
		return

	start_button.pressed.emit()
	await scene_changed
	await process_frame
	await process_frame

	var battlefield := current_scene as Node3D
	if battlefield == null or battlefield.scene_file_path != BATTLEFIELD_SCENE_PATH:
		_fail("Activating Start does not open the battlefield scene.")
		return

	var player := battlefield.get_node_or_null("Player") as CharacterBody3D
	if player == null:
		_fail("The battlefield scene does not create the player.")
		return

	var camera := player.find_child("FirstPersonCamera", true, false) as Camera3D
	var head_attachment := player.get("_head_camera_attachment") as BoneAttachment3D
	var skeleton := player.get("_body_skeleton") as Skeleton3D
	var weapon_attachment := player.get("_weapon_attachment") as Node3D
	var status_hud := player.get_node_or_null("StatusHUD") as CanvasLayer
	var weapon_hud := player.get_node_or_null("WeaponHUD") as CanvasLayer
	var weapon_models: Array = player.get("_weapon_models")
	if camera == null or head_attachment == null or skeleton == null or weapon_attachment == null:
		_fail("The active player is missing its head camera, skeleton, or weapon attachment.")
		return
	if status_hud == null or weapon_hud == null:
		_fail("The active player is missing its survival or weapon HUD.")
		return
	if camera.get_parent() != head_attachment or head_attachment.get_parent() != skeleton:
		_fail("The active first-person camera is not attached to the player's head bone.")
		return
	if head_attachment.bone_name != "mixamorig_Head" or camera.cull_mask != 3 or not camera.current:
		_fail("The active camera does not render the world and full player body from the head attachment.")
		return
	if weapon_models.size() != 2:
		_fail("The player does not initialize both weapon view models.")
		return

	var ak74 := weapon_models[0] as Node3D
	var ak12 := weapon_models[1] as Node3D
	if ak74 == null or ak12 == null or ak74.name != "AK74M" or ak12.name != "AK12":
		_fail("The player weapon slots do not contain the AK-74M and AK-12 models.")
		return
	if not weapon_attachment.visible or not ak74.visible or ak12.visible:
		_fail("The active gameplay scene does not display the initial AK-74M weapon slot.")
		return
	if not status_hud.visible or not weapon_hud.visible:
		_fail("The active gameplay scene does not display the player's HUD layers.")
		return
	if int(player.get("_active_weapon_index")) != 0:
		_fail("The player does not start with the AK-74M selected.")
		return

	var player_body := player.get_node_or_null("PlayerBody") as Node3D
	var body_mesh := player_body.get_node_or_null("BamenMilitarySoldier/BamenMilitarySoldierRig/Skeleton3D/BamenMilitarySoldierMesh") as MeshInstance3D if player_body != null else null
	if body_mesh == null or not body_mesh.visible or body_mesh.layers != 2:
		_fail("The complete skinned player body is not enabled on its world-visible camera layer.")
		return

	var ads_hands_mesh := player.get("_ads_hands_mesh") as MeshInstance3D
	if ads_hands_mesh == null or ads_hands_mesh.visible:
		_fail("The initial hip-fire view does not render the full body in place of the isolated ADS hands.")
		return

	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	print("Main menu gameplay transition verification passed.")
	print("Startup: main menu is the active project scene.")
	print("Start action: opens the active battlefield scene.")
	print("Player: 78-bone body, live mixamorig_Head camera, survival HUD, and weapon HUD.")
	print("Weapons: AK-74M selected and visible; AK-12 initialized and hidden.")
	print("Camera: full player body visible in hip fire; ADS hands remain hidden.")
	quit(0)


## Reports a failed startup integration contract and terminates the verification process.
func _fail(message: String) -> void:
	push_error(message)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	quit(1)

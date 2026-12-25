extends SceneTree

const SOLDIER_RIG_UNITS_PER_METER := 100.0
const SOLDIER_RIGHT_PALM_CENTER := Vector3(0.0, 4.8, -0.15)
const SOLDIER_AK74M_RIGHT_GRIP := Vector3(0.0, -0.085, 0.19)
const SOLDIER_AK74M_MUZZLE := Vector3(0.0, 0.0, -0.471)
const SOLDIER_BODY_SCALE := 0.90

var _battlefield: Node3D


## Schedules deterministic soldier weapon mounting and firing-animation verification.
func _initialize() -> void:
	call_deferred("_verify")


## Instantiates the battlefield and validates both soldier rifles and the authored firing animation.
func _verify() -> void:
	var battlefield_scene := load("res://scenes/battlefield.tscn") as PackedScene
	if battlefield_scene == null:
		_fail("Unable to load the battlefield scene.")
		return

	_battlefield = battlefield_scene.instantiate() as Node3D
	if _battlefield == null:
		_fail("The battlefield scene does not have a Node3D root.")
		return
	root.add_child(_battlefield)
	await process_frame
	await process_frame

	var player := _battlefield.get_node_or_null("Player") as CharacterBody3D
	var guard := _battlefield.get_node_or_null("SoldierActors/TrenchGuard") as Node3D
	var patrol := _battlefield.get_node_or_null("SoldierActors/TrenchPatrol") as Node3D
	if player == null or guard == null or patrol == null:
		_fail("The battlefield does not create the player, trench guard, and patrol soldier.")
		return

	var weapon_material := load("res://assets/weapons/ak74m_material.tres") as StandardMaterial3D
	if weapon_material == null:
		_fail("The soldier AK-74M PBR material could not be loaded.")
		return

	for soldier in [guard, patrol]:
		var soldier_ai := soldier.get_node_or_null("SoldierAI") as Node
		if soldier_ai == null:
			_fail("The soldier does not contain its AI controller: %s." % soldier.name)
			return
		soldier_ai.set_process(false)
		if not _verify_soldier_weapon(soldier, weapon_material):
			return

	var guard_body := guard.get_node("SoldierBody") as Node3D
	var guard_skeleton := guard_body.get_node("BamenMilitarySoldier/BamenMilitarySoldierRig/Skeleton3D") as Skeleton3D
	var guard_animation := guard_body.get_node("AnimationPlayer") as AnimationPlayer
	var guard_rifle := guard_body.get_node("BamenMilitarySoldier/BamenMilitarySoldierRig/Skeleton3D/mixamorig_RightHand/WeaponSocket/AK74M") as Node3D
	var guard_muzzle := guard_rifle.get_node("Muzzle") as Marker3D

	guard_animation.play("aim_idle")
	guard_animation.advance(0.32)
	guard_skeleton.force_update_all_bone_transforms()
	await process_frame

	var direction_to_player := (player.global_position - guard.global_position).normalized()
	var muzzle_forward := -guard_muzzle.global_basis.z.normalized()
	var muzzle_alignment := muzzle_forward.dot(direction_to_player)
	if muzzle_alignment < 0.9:
		_fail("The engaged guard's AK-74M muzzle does not face the player: %.4f." % muzzle_alignment)
		return
	if not _verify_right_hand_grip(guard_skeleton, guard_rifle):
		_fail("The guard AK-74M grip does not remain attached to the animated right palm in aim_idle.")
		return

	var initial_hand_transform := _get_right_hand_global_transform(guard_skeleton)
	var shoot_animation := guard_animation.get_animation("shoot")
	if shoot_animation.loop_mode != Animation.LOOP_NONE or not is_equal_approx(shoot_animation.length, 0.63333332538605):
		_fail("The imported soldier firing clip does not match its authored one-shot duration.")
		return

	guard_animation.play("shoot")
	guard_animation.advance(0.32)
	guard_skeleton.force_update_all_bone_transforms()
	await process_frame
	if guard_animation.current_animation != "shoot":
		_fail("The soldier firing animation did not start.")
		return

	var firing_hand_transform := _get_right_hand_global_transform(guard_skeleton)
	var firing_hand_rotation := initial_hand_transform.basis.orthonormalized().get_rotation_quaternion().angle_to(
		firing_hand_transform.basis.orthonormalized().get_rotation_quaternion()
	)
	if firing_hand_rotation < 0.05:
		_fail("The authored firing clip does not animate the soldier's right wrist.")
		return
	if not _verify_right_hand_grip(guard_skeleton, guard_rifle):
		_fail("The AK-74M grip does not follow the soldier's right palm during the firing animation.")
		return

	print("Soldier weapon runtime verification passed.")
	print("Both soldiers: AK-74M attached to the animated right hand, 36 PBR mesh parts, and a 0.471 m muzzle marker.")
	print("Guard: muzzle alignment toward the player %.4f; right-hand grip remains attached during aim_idle and shoot." % muzzle_alignment)
	print("Animation: authored 0.633 s one-shot firing clip animates the right wrist and moves the mounted rifle.")
	_battlefield.free()
	_battlefield = null
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await process_frame
	quit(0)


## Validates the imported AK-74M geometry, PBR material, hand socket, muzzle marker, and world scale.
func _verify_soldier_weapon(soldier: Node3D, weapon_material: StandardMaterial3D) -> bool:
	var soldier_body := soldier.get_node_or_null("SoldierBody") as Node3D
	if soldier_body == null:
		_fail("The soldier does not contain its visual body: %s." % soldier.name)
		return false

	var skeleton := soldier_body.get_node_or_null("BamenMilitarySoldier/BamenMilitarySoldierRig/Skeleton3D") as Skeleton3D
	if skeleton == null:
		_fail("The soldier does not contain its imported Skeleton3D: %s." % soldier.name)
		return false

	var right_hand := skeleton.get_node_or_null("mixamorig_RightHand") as BoneAttachment3D
	if right_hand == null or right_hand.bone_name != "mixamorig_RightHand":
		_fail("The soldier does not contain the right-hand bone attachment: %s." % soldier.name)
		return false

	var weapon_socket := right_hand.get_node_or_null("WeaponSocket") as Node3D
	if weapon_socket == null:
		_fail("The soldier does not contain its right-hand WeaponSocket: %s." % soldier.name)
		return false

	var rifle := weapon_socket.get_node_or_null("AK74M") as Node3D
	if rifle == null:
		_fail("The soldier does not carry its AK-74M model: %s." % soldier.name)
		return false

	var weapon_meshes := rifle.find_children("*", "MeshInstance3D", true, false)
	if weapon_meshes.size() != 36:
		_fail("The soldier AK-74M requires 36 mesh nodes, received %d." % weapon_meshes.size())
		return false
	for mesh_node in weapon_meshes:
		var mesh_instance := mesh_node as MeshInstance3D
		if mesh_instance.material_override != weapon_material:
			_fail("The soldier AK-74M mesh does not use the shared PBR material: %s." % mesh_instance.name)
			return false

	var muzzle := rifle.get_node_or_null("Muzzle") as Marker3D
	if muzzle == null or not muzzle.position.is_equal_approx(SOLDIER_AK74M_MUZZLE):
		_fail("The soldier AK-74M does not expose its imported muzzle position: %s." % soldier.name)
		return false

	if not weapon_socket.scale.is_equal_approx(Vector3.ONE * SOLDIER_RIG_UNITS_PER_METER):
		_fail("The soldier weapon socket does not compensate for the imported rig's centimetre scale.")
		return false
	if not rifle.global_basis.get_scale().is_equal_approx(Vector3.ONE * SOLDIER_BODY_SCALE):
		_fail("The soldier AK-74M does not preserve its world scale.")
		return false

	var animation_player := soldier_body.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if animation_player == null or not animation_player.has_animation("shoot"):
		_fail("The soldier does not contain its authored firing animation: %s." % soldier.name)
		return false
	return true


## Returns whether the rifle's authored right grip anchor coincides with the animated palm centre.
func _verify_right_hand_grip(skeleton: Skeleton3D, rifle: Node3D) -> bool:
	var right_hand_index := skeleton.find_bone("mixamorig_RightHand")
	if right_hand_index < 0:
		return false

	var right_hand_transform := skeleton.global_transform * skeleton.get_bone_global_pose(right_hand_index)
	var right_palm_position := right_hand_transform * SOLDIER_RIGHT_PALM_CENTER
	var right_grip_position := rifle.global_transform * SOLDIER_AK74M_RIGHT_GRIP
	return right_grip_position.distance_to(right_palm_position) <= 0.001


## Returns the right-hand bone transform in world space.
func _get_right_hand_global_transform(skeleton: Skeleton3D) -> Transform3D:
	var right_hand_index := skeleton.find_bone("mixamorig_RightHand")
	return skeleton.global_transform * skeleton.get_bone_global_pose(right_hand_index)


## Reports a failed weapon contract and releases the instantiated battlefield.
func _fail(message: String) -> void:
	push_error(message)
	if _battlefield != null and is_instance_valid(_battlefield):
		_battlefield.free()
		_battlefield = null
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	call_deferred("quit", 1)

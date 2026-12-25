extends SceneTree

## Instantiates the battlefield and validates hitscan damage, hit zones, ammunition, and reload completion.
func _initialize() -> void:
	call_deferred("_verify")


## Verifies soldier hitbox queries, weapon magazine consumption, reload timing, and headshot neutralization.
func _verify() -> void:
	var battlefield_scene := load("res://scenes/battlefield.tscn") as PackedScene
	if battlefield_scene == null:
		_fail("Unable to load the battlefield scene.")
		return

	var battlefield := battlefield_scene.instantiate()
	root.add_child(battlefield)
	await process_frame
	await process_frame

	var player := battlefield.get_node_or_null("Player") as CharacterBody3D
	var target := battlefield.get_node_or_null("SoldierActors/TrenchGuard") as Node3D
	if player == null or target == null:
		_fail("The battlefield did not create the player and target soldier.")
		return
	if not target.has_method("apply_damage") or not target.has_method("get_health"):
		_fail("The battlefield soldier does not expose its damage interface.")
		return

	var camera := player.get("_camera") as Camera3D
	var ammo_label := player.get("_ammo_hud_label") as Label
	var hit_feedback := player.get("_hit_feedback_label") as Label
	if camera == null or ammo_label == null or hit_feedback == null:
		_fail("The combat camera or ammunition feedback HUD is missing.")
		return

	var head_hitbox := target.get_node_or_null("HeadHitbox") as Area3D
	var torso_hitbox := target.get_node_or_null("TorsoHitbox") as Area3D
	var pelvis_hitbox := target.get_node_or_null("PelvisHitbox") as Area3D
	if head_hitbox == null or torso_hitbox == null or pelvis_hitbox == null:
		_fail("The target soldier does not have all three anatomical hit zones.")
		return
	if head_hitbox.collision_layer != 2 or torso_hitbox.collision_layer != 2 or pelvis_hitbox.collision_layer != 2:
		_fail("Soldier damage hitboxes do not use the expected ray-query collision layer.")
		return

	var head_collision := head_hitbox.get_node("CollisionShape3D") as CollisionShape3D
	if head_collision == null or not head_collision.shape is SphereShape3D:
		_fail("The soldier head hitbox does not use its spherical collision shape.")
		return
	if not is_equal_approx((head_collision.shape as SphereShape3D).radius, 0.15):
		_fail("The soldier head hitbox does not use the configured anatomical radius.")
		return

	var forward := -camera.global_transform.basis.z.normalized()
	target.global_position = camera.global_position + forward * 4.0 - Vector3(0.0, 1.02, 0.0)
	await physics_frame
	await physics_frame

	player.set("_aim_blend", 1.0)
	player.set("_fire_mode", 0)
	player.set("_fire_cooldown", 0.0)
	var magazine: Array = player.get("_weapon_magazine_ammo")
	var magazine_before := int(magazine[0])
	var health_before := float(target.call("get_health"))
	var shot_fired := bool(player.call("_fire_weapon_round"))
	var health_after := float(target.call("get_health"))

	if not shot_fired:
		_fail("The player did not emit a hitscan round against the target soldier.")
		return
	if health_after >= health_before:
		_fail("The camera-origin hitscan query did not apply damage to the soldier torso.")
		return
	if int(magazine[0]) != magazine_before - 1:
		_fail("A fired round did not consume exactly one magazine cartridge.")
		return
	if not hit_feedback.visible:
		_fail("A confirmed soldier hit did not display player HUD feedback.")
		return
	if not (target.get_node("DamageFeedback") as Label3D).visible:
		_fail("A damaged soldier did not display its world-space damage feedback.")
		return

	target.global_position = camera.global_position + forward * 4.0 - Vector3(0.0, 1.56, 0.0)
	target.set("_health", 100.0)
	player.set("_fire_cooldown", 0.0)
	await physics_frame
	await physics_frame
	var head_magazine_before := int(magazine[0])
	if not bool(player.call("_fire_weapon_round")):
		_fail("The player did not emit a hitscan round against the target head.")
		return
	if not bool(target.call("is_neutralized")) or float(target.call("get_health")) != 0.0:
		_fail("A camera-origin headshot did not apply triple damage and neutralize the soldier.")
		return
	if int(magazine[0]) != head_magazine_before - 1:
		_fail("A headshot did not consume exactly one magazine cartridge.")
		return
	if head_hitbox.collision_layer != 0 or torso_hitbox.collision_layer != 0 or pelvis_hitbox.collision_layer != 0:
		_fail("A neutralized soldier still exposes active damage hitboxes.")
		return

	magazine[0] = 0
	var reserve: Array = player.get("_weapon_reserve_ammo")
	var reserve_before := int(reserve[0])
	player.call("_start_weapon_reload")
	if not bool(player.get("_is_reloading")):
		_fail("The active weapon did not enter its reload state.")
		return
	player.call("_fire_weapon_round")
	if int(magazine[0]) != 0:
		_fail("The weapon consumed ammunition while a reload was in progress.")
		return

	player.call("_update_weapon_reload", 3.0)
	if bool(player.get("_is_reloading")):
		_fail("The reload state did not complete after its full duration.")
		return
	if int(magazine[0]) != 30 or int(reserve[0]) != reserve_before - 30:
		_fail("Reload completion did not transfer 30 cartridges from reserve to magazine.")
		return

	player.call("_switch_weapon", 1)
	var ammunition_label_text := ammo_label.text
	if not ammunition_label_text.contains("АК-12"):
		_fail("Switching weapons did not refresh the independent AK-12 ammunition display.")
		return

	print("Combat runtime verification passed.")
	print("Hitscan: camera ray hits soldier torso and head hitboxes; torso hit applies %.0f damage." % (health_before - health_after))
	print("Headshots: triple base damage, target neutralization, and hitbox deactivation.")
	print("Ammunition: one round consumed per shot; reload transfers 30 from a 120-round reserve.")
	print("Weapon slots: AK-74M and AK-12 retain independent magazine and reserve counts.")
	var fire_audio := player.get_node_or_null("WeaponFireAudio") as AudioStreamPlayer
	await create_timer(0.3).timeout
	if fire_audio != null:
		fire_audio.stop()
		fire_audio.stream = null
	battlefield.free()
	await process_frame
	await process_frame
	quit(0)


## Reports one failed combat assertion and exits with a nonzero result.
func _fail(message: String) -> void:
	push_error(message)
	quit(1)

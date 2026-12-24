extends SceneTree


## Schedules the single-player pause and multiplayer return-dialog verification after tree initialization.
func _initialize() -> void:
	call_deferred("_verify")


## Validates Escape toggling, offline tree pausing, and multiplayer non-pausing behavior.
func _verify() -> void:
	var game_settings := root.get_node("GameSettings")
	var original_locale: String = game_settings.get_locale()
	game_settings.set_locale("ru")

	var battlefield_scene := load("res://scenes/battlefield.tscn") as PackedScene
	if battlefield_scene == null:
		_fail("Unable to load the battlefield scene.")
		return

	var battlefield := battlefield_scene.instantiate()
	root.add_child(battlefield)
	await process_frame
	await process_frame

	var player := battlefield.get_node_or_null("Player") as CharacterBody3D
	if player == null:
		_fail("The battlefield does not contain its player character.")
		return

	var dialog := player.get("_pause_dialog_root") as Control
	var title := player.get("_pause_dialog_title") as Label
	var message := player.get("_pause_dialog_message") as Label
	var confirm_button := player.get("_pause_dialog_confirm_button") as Button
	var cancel_button := player.get("_pause_dialog_cancel_button") as Button
	if dialog == null or title == null or message == null or confirm_button == null or cancel_button == null:
		_fail("The player pause dialog does not contain all required controls.")
		return

	if dialog.visible:
		_fail("The player pause dialog is visible before Escape is pressed.")
		return
	if player.call("_is_network_game"):
		_fail("The offline battlefield is incorrectly detected as a network session.")
		return

	var escape_event := InputEventKey.new()
	escape_event.keycode = KEY_ESCAPE
	escape_event.physical_keycode = KEY_ESCAPE
	escape_event.pressed = true

	player.call("_unhandled_input", escape_event)
	if not dialog.visible or not paused:
		_fail("Escape does not open the single-player pause dialog and pause the scene tree.")
		return
	if title.text != "ПАУЗА" or not message.text.contains("Вернуться в главное меню?"):
		_fail("The single-player pause dialog does not display its Russian pause and return confirmation.")
		return
	if player.get("_pause_tree_requested") != true:
		_fail("The single-player pause dialog does not record responsibility for pausing the scene tree.")
		return
	if player.process_mode != Node.PROCESS_MODE_ALWAYS or cancel_button.focus_mode != Control.FOCUS_ALL:
		_fail("The pause controller or its dialog buttons cannot process keyboard input while paused.")
		return

	player.call("_unhandled_input", escape_event)
	if dialog.visible or paused or player.get("_pause_dialog_open"):
		_fail("A second Escape does not close the pause dialog and resume single-player gameplay.")
		return

	player.call("_open_pause_dialog", false)
	if not paused:
		_fail("The single-player pause dialog does not pause the scene tree when opened directly.")
		return
	var enter_event := InputEventKey.new()
	enter_event.keycode = KEY_ENTER
	enter_event.pressed = true
	cancel_button.grab_focus()
	player.call("_unhandled_input", enter_event)
	if paused or dialog.visible:
		_fail("Enter on the focused Continue button does not resume single-player gameplay.")
		return

	player.call("_open_pause_dialog", true)
	if paused:
		_fail("The multiplayer return dialog pauses the shared scene tree.")
		return
	if not dialog.visible or title.text != "ВЫХОД ИЗ СЕТЕВОЙ ИГРЫ":
		_fail("The multiplayer session does not display its dedicated return-to-menu confirmation.")
		return
	if player.get("_pause_tree_requested") != false:
		_fail("The multiplayer return dialog requests a local scene-tree pause.")
		return
	if not message.text.contains("Игра продолжится для остальных игроков"):
		_fail("The multiplayer return dialog does not explain that the session continues for other players.")
		return

	player.call("_unhandled_input", escape_event)
	if dialog.visible or paused:
		_fail("A second Escape does not close the multiplayer return dialog without pausing gameplay.")
		return

	print("Pause and return-dialog verification passed.")
	print("Single player: Escape pauses the scene tree and opens the pause dialog.")
	print("Single player: a second Escape and Continue both resume gameplay.")
	print("Multiplayer: the return confirmation is shown without pausing the scene tree.")
	print("Multiplayer: a second Escape closes the dialog while gameplay remains unpaused.")
	game_settings.set_locale(original_locale)
	quit(0)


## Reports a verification error and ends the headless test with a failure exit code.
func _fail(message: String) -> void:
	push_error(message)
	quit(1)

extends SceneTree


## Schedules the startup audio-warning screen verification after the scene tree initializes.
func _initialize() -> void:
	call_deferred("_verify")


## Validates the missing-output warning, its bilingual font coverage, and the continue transition.
func _verify() -> void:
	var menu_scene := load("res://scenes/main_menu.tscn") as PackedScene
	if menu_scene == null:
		_fail("Unable to load the main menu scene.")
		return

	var menu := menu_scene.instantiate() as Control
	root.add_child(menu)
	await process_frame

	var driver_name := AudioServer.get_driver_name().to_lower()
	if driver_name != "dummy":
		_fail("The headless test is expected to use the Dummy audio driver, received %s." % driver_name)
		return

	var warning_screen := menu.get("_audio_warning_screen") as Control
	var intro_screen := menu.get("_intro_screen") as Control
	var main_menu := menu.get("_main_menu") as Control
	var settings_menu := menu.get("_settings_menu") as Control
	if warning_screen == null or intro_screen == null or main_menu == null or settings_menu == null:
		_fail("The main menu did not create every startup and settings panel.")
		return

	if not warning_screen.visible or main_menu.visible or settings_menu.visible:
		_fail("An unavailable audio output does not block the main menu with the warning screen.")
		return

	var menu_theme := menu.theme as Theme
	if menu_theme == null or menu_theme.default_font == null:
		_fail("The main menu does not use its bundled bilingual interface font.")
		return

	var menu_font := menu_theme.default_font
	var required_characters := "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyzАБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯабвгдеёжзийклмнопрстуфхцчшщъыьэюя"
	for character in required_characters:
		var character_code := character.unicode_at(0)
		if not menu_font.has_char(character_code):
			_fail("The interface font is missing required character U+%04X." % character_code)
			return

	var continue_button := menu.find_child("AudioWarningContinueButton", true, false) as Button
	if continue_button == null:
		_fail("The audio warning screen does not contain its continue button.")
		return

	continue_button.pressed.emit()
	await process_frame
	if warning_screen.visible or not intro_screen.visible or main_menu.visible or settings_menu.visible:
		_fail("The continue button does not close the warning and show the first game splash screen.")
		return

	menu.call("_finish_intro_transition")
	if not intro_screen.visible or menu.get("_intro_screen_index") != 1:
		_fail("The first splash screen does not advance to the second screen.")
		return
	menu.call("_finish_intro_transition")
	if intro_screen.visible or not main_menu.visible or settings_menu.visible:
		_fail("The second splash screen does not complete startup and open the main menu.")
		return
	if not root.get_node("GameSettings").startup_sequence_completed:
		_fail("Completing the splash screens does not record the startup sequence for this session.")
		return

	menu.queue_free()
	await process_frame
	var returned_menu := menu_scene.instantiate() as Control
	root.add_child(returned_menu)
	await process_frame
	var returned_warning := returned_menu.get("_audio_warning_screen") as Control
	var returned_intro := returned_menu.get("_intro_screen") as Control
	var returned_main := returned_menu.get("_main_menu") as Control
	if returned_warning.visible or returned_intro.visible or not returned_main.visible:
		_fail("Creating the main menu again during the same session reopens a startup screen.")
		return

	print("Audio output warning verification passed.")
	print("Audio driver: %s" % AudioServer.get_driver_name())
	print("Startup order: audio warning, two splash screens, main menu.")
	print("Return to menu: startup warning and splash screens are not repeated.")
	print("Interface font: Latin A-Z and Cyrillic Ж-Я/Ё glyphs verified.")
	quit(0)


## Reports a verification error and ends the headless test with a failure exit code.
func _fail(message: String) -> void:
	push_error(message)
	quit(1)

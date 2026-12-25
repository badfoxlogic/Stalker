extends SceneTree

const SETTINGS_PATH := "user://settings.cfg"


## Schedules the localized menu, settings, and input-remapping verification after tree initialization.
func _initialize() -> void:
	call_deferred("_verify")


## Validates language flags, translated settings categories, audio controls, input remapping, and saved settings isolation.
func _verify() -> void:
	if ProjectSettings.get_setting("application/run/main_scene") != "res://scenes/main_menu.tscn":
		_fail("The project default scene does not open the main menu.")
		return

	var original_settings := FileAccess.get_file_as_bytes(SETTINGS_PATH) if FileAccess.file_exists(SETTINGS_PATH) else PackedByteArray()
	var had_settings_file := FileAccess.file_exists(SETTINGS_PATH)
	var game_settings := root.get_node("GameSettings")
	var graphics_settings := root.get_node("GraphicsSettings")
	game_settings.startup_sequence_completed = false
	game_settings.set_locale("en")
	game_settings.set_master_volume(0.63)
	game_settings.set_audio_muted(true)
	graphics_settings.set_quality("Средний")
	var language_config := ConfigFile.new()
	if language_config.load(SETTINGS_PATH) != OK:
		_fail("The user settings file is not created.")
		return
	if language_config.get_value("interface", "language", "") != "en":
		_fail("Selecting English does not persist the interface language.")
		return
	if absf(float(language_config.get_value("audio", "master_volume", -1.0)) - 0.63) > 0.001 or not bool(language_config.get_value("audio", "muted", false)):
		_fail("Master volume and mute preferences are not persisted.")
		return
	if language_config.get_value("graphics", "quality", "") != "Средний":
		_fail("The selected graphics profile is not persisted.")
		return

	var menu_scene := load("res://scenes/main_menu.tscn") as PackedScene
	if menu_scene == null:
		_fail("Unable to load the main menu scene.")
		return

	var menu := menu_scene.instantiate() as Control
	root.add_child(menu)
	await process_frame

	var language_picker := menu.get("_language_picker") as HBoxContainer
	var main_menu := menu.get("_main_menu") as VBoxContainer
	var settings_menu := menu.get("_settings_menu") as VBoxContainer
	var warning_screen := menu.get("_audio_warning_screen") as Control
	var intro_screen := menu.get("_intro_screen") as Control
	var exit_confirmation := menu.get("_exit_confirmation_screen") as Control
	if language_picker == null or main_menu == null or settings_menu == null or warning_screen == null or intro_screen == null or exit_confirmation == null:
		_fail("The menu does not contain all required interface panels.")
		return

	if language_picker.get_child_count() != 2:
		_fail("The main menu does not contain both language flag buttons.")
		return

	if not warning_screen.visible:
		_fail("The Dummy audio driver does not open the Russian audio warning.")
		return

	var warning_text := _collect_text(warning_screen)
	if not warning_text.contains("АУДИОВЫХОД НЕДОСТУПЕН") or not warning_text.contains("ПЕРЕЗАПУСТИТЬ ИГРУ"):
		_fail("The audio warning is not fully displayed in Russian.")
		return
	if warning_text.contains("Connect speakers") or warning_text.contains("AUDIO RESTORATION"):
		_fail("The audio warning contains English text.")
		return

	var enter_event := InputEventKey.new()
	enter_event.keycode = KEY_ENTER
	enter_event.pressed = true
	var escape_event := InputEventKey.new()
	escape_event.keycode = KEY_ESCAPE
	escape_event.pressed = true
	menu.call("_unhandled_key_input", enter_event)
	if warning_screen.visible or not intro_screen.visible or main_menu.visible or language_picker.visible:
		_fail("Enter does not dismiss the audio warning and open the first startup splash screen.")
		return
	menu.call("_unhandled_key_input", enter_event)
	if not bool(menu.get("_intro_transition_active")):
		_fail("Enter does not immediately start the first splash screen fade-out.")
		return
	await create_timer(0.36).timeout
	if menu.get("_intro_screen_index") != 1 or not intro_screen.visible:
		_fail("Enter does not advance the first startup splash screen to the second screen after fading out.")
		return
	menu.call("_unhandled_key_input", escape_event)
	if not bool(menu.get("_intro_transition_active")):
		_fail("Escape does not immediately start the second splash screen fade-out.")
		return
	await create_timer(0.36).timeout
	if intro_screen.visible or not main_menu.visible or not language_picker.visible:
		_fail("The second startup splash screen does not open the main menu with language flags after fading out.")
		return
	if not game_settings.startup_sequence_completed:
		_fail("The completed splash sequence is not stored for the current session.")
		return

	if menu.get("_current_locale") != "en" or main_menu.get_child(1).text != "2030  /  FIELD PROTOTYPE":
		_fail("The saved English language is not applied after the Russian audio warning.")
		return
	if main_menu.get_child(3).text != "START" or main_menu.get_child(4).text != "SETTINGS":
		_fail("The English main menu actions are not translated.")
		return
	var start_button := main_menu.get_child(3) as Button
	var settings_button := main_menu.get_child(4) as Button
	if start_button.focus_mode != Control.FOCUS_ALL or not start_button.has_focus():
		_fail("The main menu does not focus its first action for arrow-key navigation.")
		return

	var arrow_down := InputEventKey.new()
	arrow_down.keycode = KEY_DOWN
	arrow_down.physical_keycode = KEY_DOWN
	arrow_down.pressed = true
	Input.parse_input_event(arrow_down)
	await process_frame
	if not settings_button.has_focus():
		_fail("The Down arrow does not move focus from Start to Settings.")
		return

	var arrow_up := InputEventKey.new()
	arrow_up.keycode = KEY_UP
	arrow_up.physical_keycode = KEY_UP
	arrow_up.pressed = true
	Input.parse_input_event(arrow_up)
	await process_frame
	if not start_button.has_focus():
		_fail("The Up arrow does not move focus from Settings to Start.")
		return

	settings_button.grab_focus()
	menu.call("_unhandled_key_input", enter_event)
	if not settings_menu.visible:
		_fail("Enter does not open the focused Settings menu action.")
		return
	menu.call("_on_back_pressed")

	menu.call("_show_audio_warning")
	menu.call("_unhandled_key_input", escape_event)
	if warning_screen.visible or not intro_screen.visible or main_menu.visible:
		_fail("Escape does not dismiss the startup audio warning and advance to the first splash screen.")
		return
	menu.call("_unhandled_key_input", enter_event)
	await create_timer(0.36).timeout
	menu.call("_unhandled_key_input", escape_event)
	await create_timer(0.36).timeout
	if intro_screen.visible or not main_menu.visible:
		_fail("The splash screens do not return to the main menu after the audio warning is dismissed.")
		return

	menu.call("_show_intro_screens")
	var mouse_click := InputEventMouseButton.new()
	mouse_click.button_index = MOUSE_BUTTON_LEFT
	mouse_click.pressed = true
	menu.call("_input", mouse_click)
	if not bool(menu.get("_intro_transition_active")):
		_fail("A left mouse click does not immediately start the first splash screen fade-out.")
		return
	await create_timer(0.36).timeout
	if menu.get("_intro_screen_index") != 1 or not intro_screen.visible:
		_fail("A left mouse click does not advance the first splash screen after fading out.")
		return
	menu.call("_input", mouse_click)
	if not bool(menu.get("_intro_transition_active")):
		_fail("A left mouse click does not immediately start the second splash screen fade-out.")
		return
	await create_timer(0.36).timeout
	if intro_screen.visible or not main_menu.visible or not language_picker.visible:
		_fail("A left mouse click does not finish the startup splash sequence after fading out.")
		return

	menu.call("_on_settings_pressed")
	var english_tabs := settings_menu.get_child(1) as HBoxContainer
	if settings_menu.get_child(0).text != "SETTINGS" or english_tabs.get_child(0).text != "GRAPHICS" or english_tabs.get_child(1).text != "AUDIO" or english_tabs.get_child(2).text != "CONTROLS":
		_fail("The English settings categories are not translated.")
		return
	if english_tabs.get_child(0).focus_mode != Control.FOCUS_ALL or not english_tabs.get_child(0).has_focus():
		_fail("The settings tabs do not focus their first category for keyboard navigation.")
		return
	if menu.get("_audio_panel").get_child(0).text != "AUDIO SETTINGS" or menu.get("_controls_panel").get_child(0).text != "CONTROL SETTINGS":
		_fail("The English audio and controls panels are not translated.")
		return

	menu.call("_on_back_pressed")
	menu.call("_on_language_selected", "ru")
	var russian_language_config := ConfigFile.new()
	if russian_language_config.load(SETTINGS_PATH) != OK or russian_language_config.get_value("interface", "language", "") != "ru":
		_fail("Selecting Russian does not persist the interface language.")
		return
	if main_menu.get_child(1).text != "2030  /  ПОЛЕВОЙ ПРОТОТИП":
		_fail("Selecting the Russian flag does not restore the Russian main menu.")
		return

	menu.call("_on_exit_pressed")
	if not exit_confirmation.visible:
		_fail("The main menu exit action does not open its confirmation dialog.")
		return
	if menu.get("_exit_confirmation_cancel_button").focus_mode != Control.FOCUS_ALL:
		_fail("The exit dialog cancel action cannot receive keyboard focus.")
		return
	menu.call("_unhandled_key_input", escape_event)
	if exit_confirmation.visible or not main_menu.visible:
		_fail("Escape does not close the main menu exit confirmation.")
		return
	menu.call("_unhandled_key_input", escape_event)
	if not exit_confirmation.visible:
		_fail("Escape from the main menu does not open the exit confirmation.")
		return
	menu.call("_unhandled_key_input", escape_event)
	if exit_confirmation.visible:
		_fail("A second Escape does not close the main menu exit confirmation.")
		return

	menu.call("_on_exit_pressed")
	menu.call("_unhandled_key_input", enter_event)
	if exit_confirmation.visible:
		_fail("Enter does not activate the focused safe action in the exit confirmation.")
		return

	menu.call("_on_settings_pressed")
	if not settings_menu.visible or language_picker.visible:
		_fail("Opening settings does not switch away from the main menu language picker.")
		return
	menu.call("_unhandled_key_input", escape_event)
	if settings_menu.visible or not main_menu.visible:
		_fail("Escape from settings does not return to the main menu.")
		return

	var graphics_panel := menu.get("_graphics_panel") as Control
	var audio_panel := menu.get("_audio_panel") as Control
	var controls_panel := menu.get("_controls_panel") as Control
	if graphics_panel == null or audio_panel == null or controls_panel == null:
		_fail("One or more settings categories are missing.")
		return

	menu.call("_show_settings_panel", "graphics")
	if not graphics_panel.visible or audio_panel.visible or controls_panel.visible:
		_fail("The graphics settings tab does not show only the graphics panel.")
		return
	var quality_option := menu.get("_quality_option") as OptionButton
	quality_option.grab_focus()
	menu.call("_unhandled_key_input", enter_event)
	if not quality_option.get_popup().visible:
		_fail("Enter does not open the focused graphics parameter selector.")
		return
	quality_option.get_popup().hide()

	menu.call("_show_settings_panel", "audio")
	if not audio_panel.visible or graphics_panel.visible or controls_panel.visible:
		_fail("The audio settings tab does not show only the audio panel.")
		return
	if menu.get("_master_volume_slider") == null or menu.get("_mute_audio_toggle") == null:
		_fail("The audio settings do not contain master volume and mute controls.")
		return

	menu.call("_show_settings_panel", "controls")
	if not controls_panel.visible or graphics_panel.visible or audio_panel.visible:
		_fail("The controls settings tab does not show only the controls panel.")
		return

	var binding_buttons: Dictionary = menu.get("_binding_buttons")
	if binding_buttons.size() != game_settings.get_action_order().size() * 2:
		_fail("Every player action must have separate keyboard and gamepad remapping buttons.")
		return

	var forward_keyboard: String = game_settings.get_keyboard_binding_display("player_move_forward")
	if forward_keyboard != "W":
		_fail("The default forward movement key is not mapped to W: %s." % forward_keyboard)
		return
	if game_settings.get_joypad_binding_display("player_move_forward") != "L-STICK Y −":
		_fail("The default forward movement axis is not mapped to the left stick.")
		return

	var rebind_key := InputEventKey.new()
	rebind_key.keycode = KEY_F9
	rebind_key.physical_keycode = KEY_F9
	rebind_key.pressed = true
	menu.call("_begin_binding", "player_move_forward", "keyboard")
	menu.call("_input", rebind_key)
	if game_settings.get_keyboard_binding_display("player_move_forward") != "F9":
		_fail("The keyboard remapping flow does not store the selected key.")
		return
	if not InputMap.event_is_action(rebind_key, "player_move_forward"):
		_fail("The remapped keyboard key is not connected to the player movement action.")
		return

	var rebind_button := InputEventJoypadButton.new()
	rebind_button.button_index = JOY_BUTTON_B
	rebind_button.pressed = true
	menu.call("_begin_binding", "player_jump", "joypad")
	menu.call("_input", rebind_button)
	if game_settings.get_joypad_binding_display("player_jump") != "B":
		_fail("The gamepad remapping flow does not store the selected button.")
		return
	if not InputMap.event_is_action(rebind_button, "player_jump"):
		_fail("The remapped gamepad button is not connected to the player jump action.")
		return

	var rebind_axis := InputEventJoypadMotion.new()
	rebind_axis.axis = JOY_AXIS_RIGHT_X
	rebind_axis.axis_value = 1.0
	game_settings.set_joypad_binding("player_look_right", rebind_axis)
	if game_settings.get_joypad_binding_display("player_look_right") != "R-STICK X +":
		_fail("The gamepad remapping flow does not store the selected axis.")
		return
	if not InputMap.event_is_action(rebind_axis, "player_look_right"):
		_fail("The remapped gamepad axis is not connected to the player look action.")
		return

	var saved_keyboard := ConfigFile.new()
	if saved_keyboard.load(SETTINGS_PATH) != OK:
		_fail("The remapped keyboard and gamepad settings were not saved.")
		return
	var keyboard_overrides: Dictionary = saved_keyboard.get_value("controls", "keyboard", {})
	var joypad_overrides: Dictionary = saved_keyboard.get_value("controls", "joypad", {})
	if not keyboard_overrides.has("player_move_forward") or not joypad_overrides.has("player_jump"):
		_fail("The saved settings file does not contain the remapped keyboard and gamepad events.")
		return

	for action in game_settings.get_action_order():
		InputMap.action_erase_events(action)
	game_settings.call("_initialize_input_map")
	if game_settings.get_keyboard_binding_display("player_move_forward") != "F9":
		_fail("The saved keyboard binding is not restored when the input map is initialized.")
		return
	if game_settings.get_joypad_binding_display("player_jump") != "B" or game_settings.get_joypad_binding_display("player_look_right") != "R-STICK X +":
		_fail("The saved gamepad button and axis are not restored when the input map is initialized.")
		return

	game_settings.reset_control_bindings()
	if game_settings.get_keyboard_binding_display("player_move_forward") != "W":
		_fail("Reset controls does not restore the default keyboard layout.")
		return

	if had_settings_file:
		var settings_file := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
		if settings_file == null:
			_fail("Unable to restore the original user settings after verification.")
			return
		settings_file.store_buffer(original_settings)
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SETTINGS_PATH))

	print("Localized menu and settings verification passed.")
	print("Language flags: Russian and English.")
	print("Settings categories: graphics, audio, keyboard, and gamepad.")
	print("Input remapping: keyboard key, gamepad button, and analog axis.")
	print("Settings persistence: verified and original user settings restored.")
	print("Audio warning: Russian-only text.")
	quit(0)


## Collects every label and button string below a control for localized-text assertions.
func _collect_text(node: Node) -> String:
	var result := ""
	if node is Label:
		result += (node as Label).text + "\n"
	elif node is Button:
		result += (node as Button).text + "\n"
	for child in node.get_children():
		result += _collect_text(child)
	return result


## Reports a verification error and ends the headless test with a failure exit code.
func _fail(message: String) -> void:
	push_error(message)
	quit(1)

extends Node

const SETTINGS_PATH := "user://settings.cfg"
const DEFAULT_LOCALE := "ru"
const MASTER_VOLUME_DEFAULT := 0.8
const ACTION_BINDINGS := {
	"player_move_forward": {"key": KEY_W, "axis": JOY_AXIS_LEFT_Y, "axis_value": -1.0},
	"player_move_back": {"key": KEY_S, "axis": JOY_AXIS_LEFT_Y, "axis_value": 1.0},
	"player_move_left": {"key": KEY_A, "axis": JOY_AXIS_LEFT_X, "axis_value": -1.0},
	"player_move_right": {"key": KEY_D, "axis": JOY_AXIS_LEFT_X, "axis_value": 1.0},
	"player_sprint": {"key": KEY_SHIFT, "button": JOY_BUTTON_LEFT_STICK},
	"player_crouch": {"key": KEY_CTRL},
	"player_jump": {"key": KEY_SPACE, "button": JOY_BUTTON_A},
	"player_aim": {"mouse_button": MOUSE_BUTTON_RIGHT, "button": JOY_BUTTON_RIGHT_SHOULDER},
	"player_weapon_1": {"key": KEY_1, "button": JOY_BUTTON_DPAD_LEFT},
	"player_weapon_2": {"key": KEY_2, "button": JOY_BUTTON_DPAD_RIGHT},
	"player_look_left": {"axis": JOY_AXIS_RIGHT_X, "axis_value": -1.0},
	"player_look_right": {"axis": JOY_AXIS_RIGHT_X, "axis_value": 1.0},
	"player_look_up": {"axis": JOY_AXIS_RIGHT_Y, "axis_value": -1.0},
	"player_look_down": {"axis": JOY_AXIS_RIGHT_Y, "axis_value": 1.0}
}

const ACTION_ORDER: Array[String] = [
	"player_move_forward",
	"player_move_back",
	"player_move_left",
	"player_move_right",
	"player_sprint",
	"player_crouch",
	"player_jump",
	"player_aim",
	"player_weapon_1",
	"player_weapon_2",
	"player_look_left",
	"player_look_right",
	"player_look_up",
	"player_look_down"
]

const JOY_BUTTON_NAMES := {
	JOY_BUTTON_A: "A",
	JOY_BUTTON_B: "B",
	JOY_BUTTON_X: "X",
	JOY_BUTTON_Y: "Y",
	JOY_BUTTON_BACK: "BACK",
	JOY_BUTTON_GUIDE: "GUIDE",
	JOY_BUTTON_START: "START",
	JOY_BUTTON_LEFT_STICK: "L3",
	JOY_BUTTON_RIGHT_STICK: "R3",
	JOY_BUTTON_LEFT_SHOULDER: "LB",
	JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_DPAD_UP: "D-PAD ↑",
	JOY_BUTTON_DPAD_DOWN: "D-PAD ↓",
	JOY_BUTTON_DPAD_LEFT: "D-PAD ←",
	JOY_BUTTON_DPAD_RIGHT: "D-PAD →"
}

const JOY_AXIS_NAMES := {
	JOY_AXIS_LEFT_X: "L-STICK X",
	JOY_AXIS_LEFT_Y: "L-STICK Y",
	JOY_AXIS_RIGHT_X: "R-STICK X",
	JOY_AXIS_RIGHT_Y: "R-STICK Y",
	JOY_AXIS_TRIGGER_LEFT: "LT",
	JOY_AXIS_TRIGGER_RIGHT: "RT"
}

var current_locale := DEFAULT_LOCALE
## Tracks startup sequence completion for the current game process.
var startup_sequence_completed := false
var master_volume := MASTER_VOLUME_DEFAULT
var audio_muted := false


## Loads the language, audio preferences, and saved input overrides, then registers the player input map.
func _ready() -> void:
	_initialize_input_map()
	_load_settings()
	_apply_audio_settings()


## Returns the currently selected interface language.
func get_locale() -> String:
	return current_locale


## Selects the interface language and stores the choice in the user settings file.
func set_locale(locale: String) -> void:
	if locale not in ["ru", "en"]:
		push_error("Unsupported interface language: %s" % locale)
		return

	current_locale = locale
	_save_settings()


## Returns the action names in their menu display order.
func get_action_order() -> Array[String]:
	return ACTION_ORDER.duplicate()


## Returns the display text for the current keyboard binding of an action.
func get_keyboard_binding_display(action: String) -> String:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			return (event as InputEventKey).as_text().replace(" (Physical)", "")
	return "—"


## Returns the display text for the current gamepad button or axis binding of an action.
func get_joypad_binding_display(action: String) -> String:
	for event in InputMap.action_get_events(action):
		if event is InputEventJoypadButton:
			var button_event := event as InputEventJoypadButton
			return str(JOY_BUTTON_NAMES.get(button_event.button_index, "BUTTON %d" % button_event.button_index))
		if event is InputEventJoypadMotion:
			var axis_event := event as InputEventJoypadMotion
			var axis_name: String = JOY_AXIS_NAMES.get(axis_event.axis, "AXIS %d" % axis_event.axis)
			return "%s %s" % [axis_name, "+" if axis_event.axis_value > 0.0 else "−"]
	return "—"


## Replaces the keyboard event for an action while preserving its mouse and gamepad bindings.
func set_keyboard_binding(action: String, event: InputEventKey) -> void:
	if not ACTION_BINDINGS.has(action):
		push_error("Unknown player input action: %s" % action)
		return

	for existing_event in InputMap.action_get_events(action):
		if existing_event is InputEventKey:
			InputMap.action_erase_event(action, existing_event)

	var binding := event.duplicate() as InputEventKey
	binding.device = -1
	binding.pressed = false
	binding.echo = false
	InputMap.action_add_event(action, binding)

	var config := _load_config()
	var saved_bindings: Dictionary = config.get_value("controls", "keyboard", {})
	saved_bindings[action] = {
		"keycode": int(binding.keycode),
		"physical_keycode": int(binding.physical_keycode),
		"unicode": int(binding.unicode),
		"shift_pressed": binding.shift_pressed,
		"ctrl_pressed": binding.ctrl_pressed,
		"alt_pressed": binding.alt_pressed,
		"meta_pressed": binding.meta_pressed
	}
	config.set_value("controls", "keyboard", saved_bindings)
	_save_config(config)


## Replaces the gamepad event for an action while preserving its keyboard and mouse bindings.
func set_joypad_binding(action: String, event: InputEvent) -> void:
	if not ACTION_BINDINGS.has(action):
		push_error("Unknown player input action: %s" % action)
		return
	if not (event is InputEventJoypadButton or event is InputEventJoypadMotion):
		push_error("Unsupported gamepad binding event for action: %s" % action)
		return

	for existing_event in InputMap.action_get_events(action):
		if existing_event is InputEventJoypadButton or existing_event is InputEventJoypadMotion:
			InputMap.action_erase_event(action, existing_event)

	var binding := event.duplicate() as InputEvent
	binding.device = -1
	if binding is InputEventJoypadButton:
		(binding as InputEventJoypadButton).pressed = false
	elif binding is InputEventJoypadMotion:
		var axis_binding := binding as InputEventJoypadMotion
		axis_binding.axis_value = -1.0 if axis_binding.axis_value < 0.0 else 1.0
	InputMap.action_add_event(action, binding)

	var config := _load_config()
	var saved_bindings: Dictionary = config.get_value("controls", "joypad", {})
	if binding is InputEventJoypadButton:
		saved_bindings[action] = {
			"type": "button",
			"button_index": (binding as InputEventJoypadButton).button_index
		}
	else:
		var axis_binding := binding as InputEventJoypadMotion
		saved_bindings[action] = {
			"type": "axis",
			"axis": axis_binding.axis,
			"axis_value": axis_binding.axis_value
		}
	config.set_value("controls", "joypad", saved_bindings)
	_save_config(config)


## Restores the keyboard and gamepad bindings defined by the built-in player control layout.
func reset_control_bindings() -> void:
	for action in ACTION_ORDER:
		for event in InputMap.action_get_events(action):
			if event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton or event is InputEventJoypadMotion:
				InputMap.action_erase_event(action, event)
	_add_default_bindings()

	var config := _load_config()
	config.erase_section_key("controls", "keyboard")
	config.erase_section_key("controls", "joypad")
	_save_config(config)


## Sets the master output volume and persists the selected level.
func set_master_volume(volume: float) -> void:
	master_volume = clampf(volume, 0.0, 1.0)
	_apply_audio_settings()
	_save_settings()


## Enables or disables the master audio bus and persists the selection.
func set_audio_muted(muted: bool) -> void:
	audio_muted = muted
	_apply_audio_settings()
	_save_settings()


## Returns the names of currently connected gamepad devices.
func get_connected_controller_names() -> Array[String]:
	var controller_names: Array[String] = []
	for device in Input.get_connected_joypads():
		controller_names.append(Input.get_joy_name(device))
	return controller_names


## Creates the player input actions and assigns the default keyboard, mouse, and gamepad events.
func _initialize_input_map() -> void:
	for action in ACTION_ORDER:
		if not InputMap.has_action(action):
			InputMap.add_action(action, 0.2)
		InputMap.action_set_deadzone(action, 0.2)
	_add_default_bindings()

	var config := _load_config()
	var saved_keyboard: Dictionary = config.get_value("controls", "keyboard", {})
	for action in saved_keyboard:
		if not ACTION_BINDINGS.has(action):
			continue
		var binding_data: Dictionary = saved_keyboard[action]
		var key_event := InputEventKey.new()
		key_event.keycode = int(binding_data.get("keycode", 0)) as Key
		key_event.physical_keycode = int(binding_data.get("physical_keycode", 0)) as Key
		key_event.unicode = int(binding_data.get("unicode", 0))
		key_event.shift_pressed = bool(binding_data.get("shift_pressed", false))
		key_event.ctrl_pressed = bool(binding_data.get("ctrl_pressed", false))
		key_event.alt_pressed = bool(binding_data.get("alt_pressed", false))
		key_event.meta_pressed = bool(binding_data.get("meta_pressed", false))
		_replace_default_keyboard_binding(action, key_event)

	var saved_joypad: Dictionary = config.get_value("controls", "joypad", {})
	for action in saved_joypad:
		if not ACTION_BINDINGS.has(action):
			continue
		var binding_data: Dictionary = saved_joypad[action]
		var event: InputEvent
		if binding_data.get("type", "") == "button":
			var button_event := InputEventJoypadButton.new()
			button_event.button_index = int(binding_data.get("button_index", 0)) as JoyButton
			event = button_event
		elif binding_data.get("type", "") == "axis":
			var axis_event := InputEventJoypadMotion.new()
			axis_event.axis = int(binding_data.get("axis", 0)) as JoyAxis
			axis_event.axis_value = float(binding_data.get("axis_value", 1.0))
			event = axis_event
		if event != null:
			_replace_default_joypad_binding(action, event)


## Adds the built-in keyboard, mouse, and standard gamepad layout to every player action.
func _add_default_bindings() -> void:
	for action in ACTION_ORDER:
		var binding: Dictionary = ACTION_BINDINGS[action]
		if binding.has("key"):
			var key_event := InputEventKey.new()
			key_event.keycode = binding["key"]
			key_event.physical_keycode = binding["key"]
			key_event.device = -1
			InputMap.action_add_event(action, key_event)
		if binding.has("mouse_button"):
			var mouse_event := InputEventMouseButton.new()
			mouse_event.button_index = binding["mouse_button"]
			InputMap.action_add_event(action, mouse_event)
		if binding.has("button"):
			var button_event := InputEventJoypadButton.new()
			button_event.button_index = binding["button"]
			button_event.device = -1
			InputMap.action_add_event(action, button_event)
		if binding.has("axis"):
			var axis_event := InputEventJoypadMotion.new()
			axis_event.axis = binding["axis"]
			axis_event.axis_value = binding["axis_value"]
			axis_event.device = -1
			InputMap.action_add_event(action, axis_event)


## Replaces only keyboard events for one action during saved-layout loading.
func _replace_default_keyboard_binding(action: String, event: InputEventKey) -> void:
	for existing_event in InputMap.action_get_events(action):
		if existing_event is InputEventKey:
			InputMap.action_erase_event(action, existing_event)
	event.device = -1
	InputMap.action_add_event(action, event)


## Replaces only gamepad events for one action during saved-layout loading.
func _replace_default_joypad_binding(action: String, event: InputEvent) -> void:
	for existing_event in InputMap.action_get_events(action):
		if existing_event is InputEventJoypadButton or existing_event is InputEventJoypadMotion:
			InputMap.action_erase_event(action, existing_event)
	event.device = -1
	InputMap.action_add_event(action, event)


## Applies the saved master volume and mute state to the Master audio bus.
func _apply_audio_settings() -> void:
	var master_bus := AudioServer.get_bus_index("Master")
	if master_bus < 0:
		push_error("The Master audio bus is not available.")
		return
	AudioServer.set_bus_volume_linear(master_bus, master_volume)
	AudioServer.set_bus_mute(master_bus, audio_muted)


## Loads the user's settings configuration without replacing settings owned by other systems.
func _load_config() -> ConfigFile:
	var config := ConfigFile.new()
	var error := config.load(SETTINGS_PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_error("Unable to load game settings: %s" % error_string(error))
	return config


## Loads the language, master volume, mute state, and saved control overrides.
func _load_settings() -> void:
	var config := _load_config()
	current_locale = str(config.get_value("interface", "language", DEFAULT_LOCALE))
	if current_locale not in ["ru", "en"]:
		current_locale = DEFAULT_LOCALE
	master_volume = clampf(float(config.get_value("audio", "master_volume", MASTER_VOLUME_DEFAULT)), 0.0, 1.0)
	audio_muted = bool(config.get_value("audio", "muted", false))


## Saves language and audio preferences while preserving graphics and control settings.
func _save_settings() -> void:
	var config := _load_config()
	config.set_value("interface", "language", current_locale)
	config.set_value("audio", "master_volume", master_volume)
	config.set_value("audio", "muted", audio_muted)
	_save_config(config)


## Writes the complete merged configuration to the user's Godot settings directory.
func _save_config(config: ConfigFile) -> void:
	var error := config.save(SETTINGS_PATH)
	if error != OK:
		push_error("Unable to save game settings: %s" % error_string(error))

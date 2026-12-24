extends Control

const UI_FONT := preload("res://assets/fonts/RobotoCondensed.ttf")
const FLAG_RU := preload("res://assets/ui/flag_ru.svg")
const FLAG_EN := preload("res://assets/ui/flag_en.svg")
const QUALITY_KEYS: Array[String] = [
	"quality_very_low",
	"quality_low",
	"quality_medium",
	"quality_high"
]

const TRANSLATIONS := {
	"ru": {
		"subtitle": "2030  /  ПОЛЕВОЙ ПРОТОТИП",
		"start": "НАЧАТЬ",
		"settings": "НАСТРОЙКИ",
		"exit": "ВЫХОД",
		"footer": "ЭКСПЕРИМЕНТАЛЬНАЯ СБОРКА",
		"settings_title": "НАСТРОЙКИ",
		"tab_graphics": "ГРАФИКА",
		"tab_audio": "ЗВУК",
		"tab_controls": "УПРАВЛЕНИЕ",
		"graphics_title": "НАСТРОЙКИ ГРАФИКИ",
		"quality_label": "Качество изображения",
		"profile_hint": "Профиль применяется сразу и сохраняется.",
		"low_hint": "Для этой машины рекомендуется «Очень низкий».",
		"quality_very_low": "Очень низкий",
		"quality_low": "Низкий",
		"quality_medium": "Средний",
		"quality_high": "Высокий",
		"audio_title": "НАСТРОЙКИ ЗВУКА",
		"master_volume": "Общая громкость",
		"mute_audio": "Без звука",
		"audio_hint": "Громкость применяется сразу и сохраняется.",
		"controls_title": "НАСТРОЙКИ УПРАВЛЕНИЯ",
		"keyboard_header": "КЛАВИАТУРА",
		"controller_header": "ГЕЙМПАД",
		"controls_hint": "Нажмите кнопку рядом с действием, затем клавишу, кнопку или отклоните ось для назначения.",
		"controller_support": "Поддерживаются XInput и геймпады, которые Godot передаёт как игровые устройства. В Windows Godot 4.8 использует SDL3/XInput и распознаёт до четырёх контроллеров. DirectInput-only устройства могут требовать Steam Input или преобразователь XInput. Нестандартную раскладку можно переназначить.",
		"controller_none": "Геймпады не подключены.",
		"controller_connected": "Подключено: ",
		"reset_controls": "СБРОСИТЬ УПРАВЛЕНИЕ",
		"back": "НАЗАД",
		"not_assigned": "—",
		"right_mouse": "ПКМ",
		"press_key": "НАЖМИТЕ КЛАВИШУ…",
		"press_button": "НАЖМИТЕ КНОПКУ…",
		"action_player_move_forward": "Движение вперёд",
		"action_player_move_back": "Движение назад",
		"action_player_move_left": "Движение влево",
		"action_player_move_right": "Движение вправо",
		"action_player_sprint": "Бег",
		"action_player_crouch": "Присесть",
		"action_player_jump": "Прыжок",
		"action_player_aim": "Прицеливание",
		"action_player_weapon_1": "Выбрать АК-74М",
		"action_player_weapon_2": "Выбрать АК-12",
		"action_player_look_left": "Обзор влево",
		"action_player_look_right": "Обзор вправо",
		"action_player_look_up": "Обзор вверх",
		"action_player_look_down": "Обзор вниз",
		"audio_warning_status": "СИСТЕМНОЕ СООБЩЕНИЕ  /  АУДИО",
		"audio_warning_title": "АУДИОВЫХОД НЕДОСТУПЕН",
		"audio_warning_description": "Не удалось подключиться к устройству вывода звука. Игра будет запущена без аудио.",
		"audio_warning_instructions": "Подключите динамики или наушники либо устраните проблему с аудиоустройством. После этого полностью перезапустите игру — только при новом запуске звук сможет восстановиться.",
		"audio_warning_continue": "ПРОДОЛЖИТЬ БЕЗ ЗВУКА",
		"audio_warning_restart": "ДЛЯ ВОССТАНОВЛЕНИЯ ЗВУКА НЕОБХОДИМО ПЕРЕЗАПУСТИТЬ ИГРУ",
		"exit_dialog_title": "ВЫХОД ИЗ ИГРЫ",
		"exit_dialog_message": "Вы действительно хотите закрыть игру?",
		"exit_dialog_confirm": "ВЫЙТИ",
		"exit_dialog_cancel": "ОСТАТЬСЯ",
		"intro_first_kicker": "ПОЛЕВОЙ АРХИВ  /  2030",
		"intro_first_title": "STALKER",
		"intro_first_subtitle": "ТЕРРИТОРИЯ, КОТОРАЯ НЕ ОТПУСКАЕТ",
		"intro_second_kicker": "ЗАПИСЬ ИЗ ПОЛЕВОГО ЖУРНАЛА",
		"intro_second_title": "ЗОНА НЕ ПРОЩАЕТ ОШИБОК",
		"intro_second_subtitle": "Каждый шаг оставляет след. Каждый выбор имеет цену.",
		"intro_continue": "ENTER / ESC  —  ПРОДОЛЖИТЬ"
	},
	"en": {
		"subtitle": "2030  /  FIELD PROTOTYPE",
		"start": "START",
		"settings": "SETTINGS",
		"exit": "EXIT",
		"footer": "EXPERIMENTAL BUILD",
		"settings_title": "SETTINGS",
		"tab_graphics": "GRAPHICS",
		"tab_audio": "AUDIO",
		"tab_controls": "CONTROLS",
		"graphics_title": "GRAPHICS SETTINGS",
		"quality_label": "Image quality",
		"profile_hint": "The profile is applied immediately and saved.",
		"low_hint": "“Very Low” is recommended for this machine.",
		"quality_very_low": "Very Low",
		"quality_low": "Low",
		"quality_medium": "Medium",
		"quality_high": "High",
		"audio_title": "AUDIO SETTINGS",
		"master_volume": "Master volume",
		"mute_audio": "Mute audio",
		"audio_hint": "Volume is applied immediately and saved.",
		"controls_title": "CONTROL SETTINGS",
		"keyboard_header": "KEYBOARD",
		"controller_header": "GAMEPAD",
		"controls_hint": "Select a binding, then press a key, a gamepad button, or move an axis to assign it.",
		"controller_support": "XInput controllers and gamepads exposed to Godot as game devices are supported. On Windows, Godot 4.8 uses SDL3/XInput and supports up to four controllers. DirectInput-only devices may require Steam Input or an XInput wrapper. Non-standard layouts can be remapped.",
		"controller_none": "No gamepads connected.",
		"controller_connected": "Connected: ",
		"reset_controls": "RESET CONTROLS",
		"back": "BACK",
		"not_assigned": "—",
		"right_mouse": "RIGHT MOUSE",
		"press_key": "PRESS A KEY…",
		"press_button": "PRESS A BUTTON…",
		"action_player_move_forward": "Move forward",
		"action_player_move_back": "Move backward",
		"action_player_move_left": "Move left",
		"action_player_move_right": "Move right",
		"action_player_sprint": "Sprint",
		"action_player_crouch": "Crouch",
		"action_player_jump": "Jump",
		"action_player_aim": "Aim",
		"action_player_weapon_1": "Select AK-74M",
		"action_player_weapon_2": "Select AK-12",
		"action_player_look_left": "Look left",
		"action_player_look_right": "Look right",
		"action_player_look_up": "Look up",
		"action_player_look_down": "Look down",
		"audio_warning_status": "SYSTEM MESSAGE  /  AUDIO",
		"audio_warning_title": "АУДИОВЫХОД НЕДОСТУПЕН",
		"audio_warning_description": "Не удалось подключиться к устройству вывода звука. Игра будет запущена без аудио.",
		"audio_warning_instructions": "Подключите динамики или наушники либо устраните проблему с аудиоустройством. После этого полностью перезапустите игру — только при новом запуске звук сможет восстановиться.",
		"audio_warning_continue": "ПРОДОЛЖИТЬ БЕЗ ЗВУКА",
		"audio_warning_restart": "ДЛЯ ВОССТАНОВЛЕНИЯ ЗВУКА НЕОБХОДИМО ПЕРЕЗАПУСТИТЬ ИГРУ",
		"exit_dialog_title": "EXIT GAME",
		"exit_dialog_message": "Are you sure you want to quit the game?",
		"exit_dialog_confirm": "QUIT",
		"exit_dialog_cancel": "STAY",
		"intro_first_kicker": "FIELD ARCHIVE  /  2030",
		"intro_first_title": "STALKER",
		"intro_first_subtitle": "A TERRITORY THAT NEVER LETS GO",
		"intro_second_kicker": "ENTRY FROM THE FIELD JOURNAL",
		"intro_second_title": "THE ZONE FORGIVES NO MISTAKES",
		"intro_second_subtitle": "Every step leaves a trace. Every choice has a price.",
		"intro_continue": "ENTER / ESC  —  CONTINUE"
	}
}

var _main_menu: VBoxContainer
var _settings_menu: VBoxContainer
var _audio_warning_screen: PanelContainer
var _intro_screen: Control
var _intro_kicker: Label
var _intro_title: Label
var _intro_subtitle: Label
var _intro_continue_hint: Label
var _intro_timer: Timer
var _intro_transition_tween: Tween
var _intro_transition_active := false
var _intro_screen_index := -1
var _exit_confirmation_screen: Control
var _exit_confirmation_cancel_button: Button
var _language_picker: HBoxContainer
var _quality_option: OptionButton
var _master_volume_slider: HSlider
var _mute_audio_toggle: CheckButton
var _graphics_panel: VBoxContainer
var _audio_panel: VBoxContainer
var _controls_panel: VBoxContainer
var _controller_status: Label
var _controls_hint: Label
var _binding_buttons: Dictionary = {}
var _current_locale := "ru"
var _pending_binding_action := ""
var _pending_binding_device := ""


## Loads the saved language and starts the audio check and splash sequence only on the first menu visit of this game process.
func _ready() -> void:
	var menu_theme := Theme.new()
	menu_theme.default_font = UI_FONT
	menu_theme.default_font_size = 18
	theme = menu_theme
	_current_locale = GameSettings.get_locale()
	Input.joy_connection_changed.connect(_on_joy_connection_changed)

	_build_interface()
	_apply_language()
	if GameSettings.startup_sequence_completed:
		_show_main_menu()
	elif _is_audio_output_unavailable():
		_show_audio_warning()
	else:
		_show_intro_screens()


## Creates the main menu, language picker, settings categories, audio warning, splash screens, and full-screen background.
func _build_interface() -> void:
	var background := ColorRect.new()
	background.color = Color(0.035, 0.047, 0.044, 1.0)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var upper_shade := ColorRect.new()
	upper_shade.color = Color(0.09, 0.12, 0.105, 0.35)
	upper_shade.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	upper_shade.offset_bottom = 210.0
	upper_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.add_child(upper_shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var menu_host := VBoxContainer.new()
	menu_host.custom_minimum_size = Vector2(900, 600)
	menu_host.alignment = BoxContainer.ALIGNMENT_CENTER
	menu_host.add_theme_constant_override("separation", 14)
	center.add_child(menu_host)

	_build_main_menu(menu_host)
	_build_settings_menu(menu_host)
	_build_audio_warning(menu_host)
	_build_intro_screens()
	_build_language_picker()
	_build_exit_confirmation()

	_settings_menu.hide()
	_audio_warning_screen.hide()
	_exit_confirmation_screen.hide()


## Creates the localized title screen and its primary navigation buttons.
func _build_main_menu(menu_host: VBoxContainer) -> void:
	_main_menu = VBoxContainer.new()
	_main_menu.alignment = BoxContainer.ALIGNMENT_CENTER
	_main_menu.add_theme_constant_override("separation", 14)
	menu_host.add_child(_main_menu)

	_main_menu.add_child(_create_label("title_placeholder", "STALKER", 58, Color(0.78, 0.81, 0.72, 1.0), true))

	var subtitle := _create_localized_label("subtitle", 16, Color(0.48, 0.56, 0.48, 1.0))
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_main_menu.add_child(subtitle)

	var spacer := Control.new()
	spacer.custom_minimum_size.y = 30
	_main_menu.add_child(spacer)

	_main_menu.add_child(_create_localized_button("start", _on_start_pressed))
	_main_menu.add_child(_create_localized_button("settings", _on_settings_pressed))
	_main_menu.add_child(_create_localized_button("exit", _on_exit_pressed))

	var footer := _create_localized_label("footer", 13, Color(0.38, 0.43, 0.38, 1.0))
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_main_menu.add_child(footer)


## Creates graphics, audio, and controls settings panels with separate navigation tabs.
func _build_settings_menu(menu_host: VBoxContainer) -> void:
	_settings_menu = VBoxContainer.new()
	_settings_menu.custom_minimum_size = Vector2(860, 560)
	_settings_menu.alignment = BoxContainer.ALIGNMENT_CENTER
	_settings_menu.add_theme_constant_override("separation", 12)
	menu_host.add_child(_settings_menu)

	var settings_title := _create_localized_label("settings_title", 32, Color(0.78, 0.81, 0.72, 1.0))
	settings_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_settings_menu.add_child(settings_title)

	var tabs := HBoxContainer.new()
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs.add_theme_constant_override("separation", 10)
	_settings_menu.add_child(tabs)
	tabs.add_child(_create_tab_button("tab_graphics", "graphics"))
	tabs.add_child(_create_tab_button("tab_audio", "audio"))
	tabs.add_child(_create_tab_button("tab_controls", "controls"))

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(840, 430)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_settings_menu.add_child(scroll)

	var panel_host := VBoxContainer.new()
	panel_host.custom_minimum_size.x = 820
	panel_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(panel_host)

	_build_graphics_panel(panel_host)
	_build_audio_panel(panel_host)
	_build_controls_panel(panel_host)

	var back_row := HBoxContainer.new()
	back_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_settings_menu.add_child(back_row)
	back_row.add_child(_create_localized_button("back", _on_back_pressed))
	_show_settings_panel("graphics")


## Creates the graphics quality selection panel.
func _build_graphics_panel(panel_host: VBoxContainer) -> void:
	_graphics_panel = VBoxContainer.new()
	_graphics_panel.alignment = BoxContainer.ALIGNMENT_CENTER
	_graphics_panel.add_theme_constant_override("separation", 16)
	panel_host.add_child(_graphics_panel)

	var title := _create_localized_label("graphics_title", 25, Color(0.78, 0.81, 0.72, 1.0))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_graphics_panel.add_child(title)

	var quality_label := _create_localized_label("quality_label", 18, Color(0.68, 0.73, 0.66, 1.0))
	_graphics_panel.add_child(quality_label)

	_quality_option = OptionButton.new()
	_quality_option.custom_minimum_size = Vector2(420, 48)
	_quality_option.add_theme_font_size_override("font_size", 18)
	_quality_option.item_selected.connect(_on_quality_selected)
	_graphics_panel.add_child(_quality_option)

	_graphics_panel.add_child(_create_localized_label("profile_hint", 14, Color(0.52, 0.58, 0.51, 1.0)))
	_graphics_panel.add_child(_create_localized_label("low_hint", 14, Color(0.52, 0.58, 0.51, 1.0)))


## Creates master volume and mute controls.
func _build_audio_panel(panel_host: VBoxContainer) -> void:
	_audio_panel = VBoxContainer.new()
	_audio_panel.alignment = BoxContainer.ALIGNMENT_CENTER
	_audio_panel.add_theme_constant_override("separation", 18)
	panel_host.add_child(_audio_panel)

	var title := _create_localized_label("audio_title", 25, Color(0.78, 0.81, 0.72, 1.0))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_audio_panel.add_child(title)

	_audio_panel.add_child(_create_localized_label("master_volume", 18, Color(0.68, 0.73, 0.66, 1.0)))

	_master_volume_slider = HSlider.new()
	_master_volume_slider.custom_minimum_size = Vector2(500, 30)
	_master_volume_slider.min_value = 0.0
	_master_volume_slider.max_value = 1.0
	_master_volume_slider.step = 0.01
	_master_volume_slider.value = GameSettings.master_volume
	_master_volume_slider.value_changed.connect(_on_master_volume_changed)
	_audio_panel.add_child(_master_volume_slider)

	_mute_audio_toggle = CheckButton.new()
	_mute_audio_toggle.button_pressed = GameSettings.audio_muted
	_mute_audio_toggle.toggled.connect(_on_audio_mute_toggled)
	_mute_audio_toggle.set_meta("locale_key", "mute_audio")
	_audio_panel.add_child(_mute_audio_toggle)

	_audio_panel.add_child(_create_localized_label("audio_hint", 14, Color(0.52, 0.58, 0.51, 1.0)))


## Creates keyboard and gamepad remapping rows for every player action.
func _build_controls_panel(panel_host: VBoxContainer) -> void:
	_controls_panel = VBoxContainer.new()
	_controls_panel.add_theme_constant_override("separation", 10)
	panel_host.add_child(_controls_panel)

	var title := _create_localized_label("controls_title", 25, Color(0.78, 0.81, 0.72, 1.0))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_controls_panel.add_child(title)

	_controls_hint = _create_localized_label("controls_hint", 15, Color(0.62, 0.68, 0.60, 1.0))
	_controls_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_controls_panel.add_child(_controls_hint)

	var headers := HBoxContainer.new()
	_controls_panel.add_child(headers)
	var spacer := Control.new()
	spacer.custom_minimum_size.x = 270
	headers.add_child(spacer)
	var keyboard_header := _create_localized_label("keyboard_header", 14, Color(0.70, 0.76, 0.68, 1.0))
	keyboard_header.custom_minimum_size.x = 150
	keyboard_header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	headers.add_child(keyboard_header)
	var controller_header := _create_localized_label("controller_header", 14, Color(0.70, 0.76, 0.68, 1.0))
	controller_header.custom_minimum_size.x = 150
	controller_header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	headers.add_child(controller_header)

	for action in GameSettings.get_action_order():
		var action_row := HBoxContainer.new()
		action_row.add_theme_constant_override("separation", 8)
		_controls_panel.add_child(action_row)

		var action_label := _create_localized_label("action_%s" % action, 16, Color(0.73, 0.77, 0.70, 1.0))
		action_label.custom_minimum_size.x = 270
		action_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		action_row.add_child(action_label)

		var keyboard_button := Button.new()
		keyboard_button.custom_minimum_size = Vector2(150, 40)
		keyboard_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		keyboard_button.pressed.connect(_begin_binding.bind(action, "keyboard"))
		action_row.add_child(keyboard_button)
		_binding_buttons["%s:keyboard" % action] = keyboard_button

		var joypad_button := Button.new()
		joypad_button.custom_minimum_size = Vector2(150, 40)
		joypad_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		joypad_button.pressed.connect(_begin_binding.bind(action, "joypad"))
		action_row.add_child(joypad_button)
		_binding_buttons["%s:joypad" % action] = joypad_button

	_controller_status = _create_localized_label("controller_none", 14, Color(0.52, 0.58, 0.51, 1.0))
	_controller_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_controls_panel.add_child(_controller_status)
	_controls_panel.add_child(_create_localized_label("controller_support", 14, Color(0.48, 0.56, 0.50, 1.0)))

	var reset_row := HBoxContainer.new()
	reset_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_controls_panel.add_child(reset_row)
	reset_row.add_child(_create_localized_button("reset_controls", _on_reset_controls_pressed))


## Creates the Russian-only audio warning displayed before the main menu.
func _build_audio_warning(menu_host: VBoxContainer) -> void:
	_audio_warning_screen = PanelContainer.new()
	_audio_warning_screen.custom_minimum_size = Vector2(720, 440)
	var warning_panel_style := StyleBoxFlat.new()
	warning_panel_style.bg_color = Color(0.055, 0.068, 0.058, 0.98)
	warning_panel_style.border_color = Color(0.48, 0.34, 0.16, 1.0)
	warning_panel_style.set_border_width_all(1)
	warning_panel_style.set_corner_radius_all(3)
	warning_panel_style.content_margin_left = 44.0
	warning_panel_style.content_margin_top = 36.0
	warning_panel_style.content_margin_right = 44.0
	warning_panel_style.content_margin_bottom = 36.0
	_audio_warning_screen.add_theme_stylebox_override("panel", warning_panel_style)
	menu_host.add_child(_audio_warning_screen)

	var warning_content := VBoxContainer.new()
	warning_content.alignment = BoxContainer.ALIGNMENT_CENTER
	warning_content.add_theme_constant_override("separation", 18)
	_audio_warning_screen.add_child(warning_content)

	warning_content.add_child(_create_warning_label("СИСТЕМНОЕ СООБЩЕНИЕ  /  АУДИО", 15, Color(0.70, 0.49, 0.24, 1.0)))
	warning_content.add_child(_create_warning_label("АУДИОВЫХОД НЕДОСТУПЕН", 34, Color(0.86, 0.78, 0.61, 1.0)))

	var description := _create_warning_label("Не удалось подключиться к устройству вывода звука. Игра будет запущена без аудио.", 19, Color(0.75, 0.78, 0.70, 1.0))
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	warning_content.add_child(description)

	var instructions := _create_warning_label("Подключите динамики или наушники либо устраните проблему с аудиоустройством. После этого полностью перезапустите игру — только при новом запуске звук сможет восстановиться.", 18, Color(0.66, 0.71, 0.64, 1.0))
	instructions.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	warning_content.add_child(instructions)

	var warning_spacer := Control.new()
	warning_spacer.custom_minimum_size.y = 4
	warning_content.add_child(warning_spacer)

	var continue_button := _create_button("ПРОДОЛЖИТЬ БЕЗ ЗВУКА", _on_audio_warning_continue_pressed)
	continue_button.name = "AudioWarningContinueButton"
	warning_content.add_child(continue_button)

	warning_content.add_child(_create_warning_label("ДЛЯ ВОССТАНОВЛЕНИЯ ЗВУКА НЕОБХОДИМО ПЕРЕЗАПУСТИТЬ ИГРУ", 12, Color(0.42, 0.48, 0.42, 1.0)))


## Creates the two localized startup splash screens and their automatic advance timer.
func _build_intro_screens() -> void:
	_intro_screen = Control.new()
	_intro_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_intro_screen.mouse_filter = Control.MOUSE_FILTER_STOP
	_intro_screen.z_index = 90
	add_child(_intro_screen)

	var background := ColorRect.new()
	background.color = Color(0.025, 0.035, 0.031, 1.0)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intro_screen.add_child(background)

	var top_rule := ColorRect.new()
	top_rule.color = Color(0.55, 0.39, 0.19, 0.9)
	top_rule.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top_rule.offset_left = 72.0
	top_rule.offset_top = 54.0
	top_rule.offset_right = -72.0
	top_rule.offset_bottom = 56.0
	top_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intro_screen.add_child(top_rule)

	var bottom_rule := ColorRect.new()
	bottom_rule.color = Color(0.25, 0.31, 0.26, 0.9)
	bottom_rule.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_rule.offset_left = 72.0
	bottom_rule.offset_top = -58.0
	bottom_rule.offset_right = -72.0
	bottom_rule.offset_bottom = -56.0
	bottom_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intro_screen.add_child(bottom_rule)

	var left_rule := ColorRect.new()
	left_rule.color = Color(0.55, 0.39, 0.19, 0.9)
	left_rule.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	left_rule.offset_left = 72.0
	left_rule.offset_right = 74.0
	left_rule.offset_top = 72.0
	left_rule.offset_bottom = -72.0
	left_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intro_screen.add_child(left_rule)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intro_screen.add_child(center)

	var content := VBoxContainer.new()
	content.custom_minimum_size = Vector2(980, 400)
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 24)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(content)

	_intro_kicker = Label.new()
	_intro_kicker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_intro_kicker.add_theme_font_size_override("font_size", 16)
	_intro_kicker.add_theme_color_override("font_color", Color(0.66, 0.49, 0.29, 1.0))
	content.add_child(_intro_kicker)

	var accent_bar := ColorRect.new()
	accent_bar.custom_minimum_size = Vector2(110, 3)
	accent_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	accent_bar.color = Color(0.55, 0.39, 0.19, 1.0)
	content.add_child(accent_bar)

	_intro_title = Label.new()
	_intro_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_intro_title.add_theme_font_size_override("font_size", 76)
	_intro_title.add_theme_color_override("font_color", Color(0.82, 0.84, 0.76, 1.0))
	_intro_title.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.8))
	_intro_title.add_theme_constant_override("shadow_offset_x", 2)
	_intro_title.add_theme_constant_override("shadow_offset_y", 3)
	content.add_child(_intro_title)

	_intro_subtitle = Label.new()
	_intro_subtitle.custom_minimum_size.x = 900
	_intro_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_intro_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_intro_subtitle.add_theme_font_size_override("font_size", 23)
	_intro_subtitle.add_theme_color_override("font_color", Color(0.64, 0.70, 0.62, 1.0))
	content.add_child(_intro_subtitle)

	_intro_continue_hint = Label.new()
	_intro_continue_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_intro_continue_hint.offset_left = -440.0
	_intro_continue_hint.offset_top = -48.0
	_intro_continue_hint.offset_right = -76.0
	_intro_continue_hint.offset_bottom = -24.0
	_intro_continue_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_intro_continue_hint.add_theme_font_size_override("font_size", 13)
	_intro_continue_hint.add_theme_color_override("font_color", Color(0.48, 0.55, 0.47, 1.0))
	_intro_screen.add_child(_intro_continue_hint)

	_intro_timer = Timer.new()
	_intro_timer.one_shot = true
	_intro_timer.wait_time = 3.2
	_intro_timer.timeout.connect(_request_intro_advance)
	add_child(_intro_timer)


## Displays the localized splash screen and starts its timer after the optional fade-in.
func _display_intro_screen(fade_in: bool = false) -> void:
	var prefix := "intro_first" if _intro_screen_index == 0 else "intro_second"
	_intro_kicker.text = _tr(prefix + "_kicker")
	_intro_title.text = _tr(prefix + "_title")
	_intro_subtitle.text = _tr(prefix + "_subtitle")
	_intro_title.add_theme_font_size_override("font_size", 76 if _intro_screen_index == 0 else 52)
	_intro_continue_hint.text = _tr("intro_continue")

	if fade_in:
		_intro_screen.modulate.a = 0.0
		_intro_transition_tween = create_tween()
		_intro_transition_tween.set_trans(Tween.TRANS_SINE)
		_intro_transition_tween.set_ease(Tween.EASE_OUT)
		_intro_transition_tween.tween_property(_intro_screen, "modulate:a", 1.0, 0.32)
		_intro_transition_tween.tween_callback(_start_intro_timer)
	else:
		_intro_screen.modulate = Color.WHITE
		_intro_timer.start()


## Starts the automatic splash timer after its fade-in has finished.
func _start_intro_timer() -> void:
	if _intro_screen.visible and not _intro_transition_active:
		_intro_timer.start()


## Shows the first splash screen after the audio warning or at normal game startup.
func _show_intro_screens() -> void:
	_stop_intro_transition()
	_intro_timer.stop()
	_intro_screen_index = 0
	_main_menu.hide()
	_settings_menu.hide()
	_audio_warning_screen.hide()
	_exit_confirmation_screen.hide()
	_language_picker.hide()
	_intro_screen.show()
	_display_intro_screen()


## Starts a fade-out immediately when the active splash screen receives an input or its timer expires.
func _request_intro_advance() -> void:
	if not _intro_screen.visible or _intro_transition_active:
		return

	_intro_timer.stop()
	_intro_transition_active = true
	if _intro_transition_tween != null and _intro_transition_tween.is_running():
		_intro_transition_tween.kill()

	_intro_transition_tween = create_tween()
	_intro_transition_tween.set_trans(Tween.TRANS_SINE)
	_intro_transition_tween.set_ease(Tween.EASE_IN)
	_intro_transition_tween.tween_property(_intro_screen, "modulate:a", 0.0, 0.32)
	_intro_transition_tween.tween_callback(_finish_intro_transition)


## Advances the splash sequence after the current screen has faded out.
func _finish_intro_transition() -> void:
	_intro_transition_active = false
	if not _intro_screen.visible:
		return

	if _intro_screen_index == 0:
		_intro_screen_index = 1
		_display_intro_screen(true)
	else:
		_complete_startup_sequence()


## Stops the active splash tween and clears the transition lock.
func _stop_intro_transition() -> void:
	if _intro_transition_tween != null and _intro_transition_tween.is_running():
		_intro_transition_tween.kill()
	_intro_transition_active = false


## Marks the startup sequence as complete for this game session and opens the main menu.
func _complete_startup_sequence() -> void:
	_stop_intro_transition()
	_intro_timer.stop()
	_intro_screen.modulate = Color.WHITE
	_intro_screen.hide()
	_intro_screen_index = -1
	GameSettings.startup_sequence_completed = true
	_show_main_menu()



## Creates the language flag buttons at the upper-right corner of the main menu.
func _build_language_picker() -> void:
	_language_picker = HBoxContainer.new()
	_language_picker.alignment = BoxContainer.ALIGNMENT_END
	_language_picker.add_theme_constant_override("separation", 10)
	_language_picker.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_language_picker.offset_left = -150.0
	_language_picker.offset_top = 20.0
	_language_picker.offset_right = -24.0
	_language_picker.offset_bottom = 62.0
	add_child(_language_picker)

	var russian_button := _create_language_button(FLAG_RU, "ru", "Русский")
	_language_picker.add_child(russian_button)
	var english_button := _create_language_button(FLAG_EN, "en", "English")
	_language_picker.add_child(english_button)


## Creates one flag texture button connected to the requested language.
func _create_language_button(flag: Texture2D, locale: String, tooltip_text: String) -> TextureButton:
	var button := TextureButton.new()
	button.texture_normal = flag
	button.ignore_texture_size = true
	button.stretch_mode = TextureButton.STRETCH_SCALE
	button.custom_minimum_size = Vector2(56, 36)
	button.tooltip_text = tooltip_text
	button.focus_mode = Control.FOCUS_NONE
	button.set_meta("locale", locale)
	button.pressed.connect(_on_language_selected.bind(locale))
	return button


## Creates a centered localized label and stores its translation key for language changes.
func _create_localized_label(key: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.set_meta("locale_key", key)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.text = _tr(key)
	return label


## Creates a non-localized label used by the fixed Russian audio warning.
func _create_warning_label(label_text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = label_text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


## Creates a title or other static label without a translation key.
func _create_label(key: String, label_text: String, font_size: int, color: Color, centered: bool) -> Label:
	var label := Label.new()
	label.text = label_text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	if centered:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label


## Creates a styled localized menu button connected to the supplied action.
func _create_localized_button(key: String, callback: Callable) -> Button:
	var button := _create_button(_tr(key), callback)
	button.set_meta("locale_key", key)
	return button


## Creates a styled, keyboard-focusable button connected to the supplied action.
func _create_button(label_text: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = Vector2(380, 54)
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size", 19)

	var normal_style := StyleBoxFlat.new()
	normal_style.bg_color = Color(0.11, 0.145, 0.125, 0.92)
	normal_style.border_color = Color(0.25, 0.32, 0.26, 1.0)
	normal_style.set_border_width_all(1)
	normal_style.set_corner_radius_all(3)
	normal_style.content_margin_top = 10
	normal_style.content_margin_bottom = 10

	var hover_style := normal_style.duplicate() as StyleBoxFlat
	hover_style.bg_color = Color(0.17, 0.22, 0.18, 1.0)

	var pressed_style := normal_style.duplicate() as StyleBoxFlat
	pressed_style.bg_color = Color(0.08, 0.11, 0.095, 1.0)

	button.add_theme_stylebox_override("normal", normal_style)
	button.add_theme_stylebox_override("hover", hover_style)
	button.add_theme_stylebox_override("pressed", pressed_style)
	button.add_theme_color_override("font_color", Color(0.79, 0.82, 0.74, 1.0))
	button.add_theme_color_override("font_hover_color", Color(0.94, 0.95, 0.89, 1.0))
	button.pressed.connect(callback)
	return button


## Creates a tab button that opens one settings category.
func _create_tab_button(key: String, category: String) -> Button:
	var button := _create_localized_button(key, _show_settings_panel.bind(category))
	button.custom_minimum_size = Vector2(230, 44)
	button.toggle_mode = true
	return button


## Returns the localized text for a key in the selected interface language.
func _tr(key: String) -> String:
	var translations: Dictionary = TRANSLATIONS.get(_current_locale, TRANSLATIONS["ru"])
	return str(translations.get(key, TRANSLATIONS["ru"].get(key, key)))


## Applies the selected language to every localized control and refreshes dynamic binding labels.
func _apply_language() -> void:
	_apply_language_to_node(self)
	_quality_option.clear()
	for quality_key in QUALITY_KEYS:
		_quality_option.add_item(_tr(quality_key))
	var selected_index := GraphicsSettings.get_quality_names().find(GraphicsSettings.current_quality)
	_quality_option.select(maxi(selected_index, 0))
	_refresh_binding_buttons()
	_refresh_controller_status()
	_update_language_picker_style()


## Updates the visual state of the flag corresponding to the active interface language.
func _update_language_picker_style() -> void:
	for child in _language_picker.get_children():
		var button := child as TextureButton
		button.modulate = Color.WHITE if button.get_meta("locale") == _current_locale else Color(0.55, 0.58, 0.54, 1.0)


## Applies localized text to controls that carry a translation key.
func _apply_language_to_node(node: Node) -> void:
	if node.has_meta("locale_key"):
		var key := str(node.get_meta("locale_key"))
		if node is Label:
			(node as Label).text = _tr(key)
		elif node is Button:
			(node as Button).text = _tr(key)

	for child in node.get_children():
		_apply_language_to_node(child)


## Returns whether the active audio driver or detected output-device list indicates unavailable audio output.
func _is_audio_output_unavailable() -> bool:
	var driver_name := AudioServer.get_driver_name().to_lower()
	var output_devices := AudioServer.get_output_device_list()
	return driver_name == "dummy" or output_devices.is_empty()


## Displays the startup warning while the game has no usable audio output.
func _show_audio_warning() -> void:
	_stop_intro_transition()
	_intro_timer.stop()
	_intro_screen.modulate = Color.WHITE
	_intro_screen.hide()
	_intro_screen_index = -1
	_main_menu.hide()
	_settings_menu.hide()
	_language_picker.hide()
	_exit_confirmation_screen.hide()
	_audio_warning_screen.show()
	var continue_button := _audio_warning_screen.find_child("AudioWarningContinueButton", true, false) as Button
	if continue_button != null:
		continue_button.grab_focus()


## Displays the main menu and language selector without restarting the session startup sequence.
func _show_main_menu() -> void:
	_stop_intro_transition()
	_intro_timer.stop()
	_intro_screen.modulate = Color.WHITE
	_intro_screen.hide()
	_intro_screen_index = -1
	_main_menu.show()
	_settings_menu.hide()
	_audio_warning_screen.hide()
	_exit_confirmation_screen.hide()
	_language_picker.show()
	_main_menu.get_child(3).grab_focus()


## Opens the graphics, audio, or controls settings category.
func _show_settings_panel(category: String) -> void:
	_graphics_panel.visible = category == "graphics"
	_audio_panel.visible = category == "audio"
	_controls_panel.visible = category == "controls"
	for child in _settings_menu.get_children():
		if child is HBoxContainer:
			for tab in child.get_children():
				if tab is Button:
					var tab_key := str((tab as Button).get_meta("locale_key", ""))
					(tab as Button).button_pressed = (
						tab_key == "tab_graphics" and category == "graphics"
						or tab_key == "tab_audio" and category == "audio"
						or tab_key == "tab_controls" and category == "controls"
					)


## Opens the battlefield scene.
func _on_start_pressed() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var error := get_tree().change_scene_to_file("res://scenes/battlefield.tscn")
	if error != OK:
		push_error("Unable to open battlefield scene: %s" % error_string(error))


## Opens the settings categories.
func _on_settings_pressed() -> void:
	_main_menu.hide()
	_language_picker.hide()
	_settings_menu.show()
	_show_settings_panel("graphics")
	var tabs := _settings_menu.get_child(1) as HBoxContainer
	if tabs.get_child_count() > 0:
		(tabs.get_child(0) as Button).grab_focus()


## Applies the graphics profile selected in the settings panel.
func _on_quality_selected(index: int) -> void:
	var quality_names := GraphicsSettings.get_quality_names()
	if index >= 0 and index < quality_names.size():
		GraphicsSettings.set_quality(quality_names[index])


## Returns from the settings screen to the main menu.
func _on_back_pressed() -> void:
	_show_main_menu()


## Stores the language selected by its flag button and updates the menu.
func _on_language_selected(locale: String) -> void:
	_current_locale = locale
	GameSettings.set_locale(locale)
	_apply_language()


## Applies the master volume selected in the audio settings panel.
func _on_master_volume_changed(volume: float) -> void:
	GameSettings.set_master_volume(volume)


## Applies the mute state selected in the audio settings panel.
func _on_audio_mute_toggled(muted: bool) -> void:
	GameSettings.set_audio_muted(muted)


## Begins capturing a keyboard or gamepad event for the specified player action.
func _begin_binding(action: String, device: String) -> void:
	_pending_binding_action = action
	_pending_binding_device = device
	_refresh_binding_buttons()


## Captures splash clicks and keyboard or gamepad events used for input remapping.
func _input(event: InputEvent) -> void:
	if _intro_screen.visible and event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.pressed and mouse_event.button_index in [
			MOUSE_BUTTON_LEFT,
			MOUSE_BUTTON_RIGHT,
			MOUSE_BUTTON_MIDDLE,
			MOUSE_BUTTON_XBUTTON1,
			MOUSE_BUTTON_XBUTTON2
		]:
			_request_intro_advance()
			get_viewport().set_input_as_handled()
			return

	if _pending_binding_action.is_empty():
		return

	if _pending_binding_device == "keyboard" and event is InputEventKey:
		var key_event := event as InputEventKey
		if not key_event.pressed or key_event.echo:
			return
		if key_event.keycode == KEY_ESCAPE:
			_cancel_binding()
			get_viewport().set_input_as_handled()
			return
		GameSettings.set_keyboard_binding(_pending_binding_action, key_event)
		_finish_binding()
		return

	if _pending_binding_device == "joypad":
		if event is InputEventJoypadButton:
			var button_event := event as InputEventJoypadButton
			if not button_event.pressed:
				return
			GameSettings.set_joypad_binding(_pending_binding_action, button_event)
			_finish_binding()
		elif event is InputEventJoypadMotion:
			var axis_event := event as InputEventJoypadMotion
			if absf(axis_event.axis_value) < 0.65:
				return
			GameSettings.set_joypad_binding(_pending_binding_action, axis_event)
			_finish_binding()


## Ends the active input capture and refreshes the displayed bindings.
func _finish_binding() -> void:
	_pending_binding_action = ""
	_pending_binding_device = ""
	_refresh_binding_buttons()
	get_viewport().set_input_as_handled()


## Cancels the active input capture without changing the selected binding.
func _cancel_binding() -> void:
	_pending_binding_action = ""
	_pending_binding_device = ""
	_refresh_binding_buttons()


## Refreshes keyboard and gamepad binding button labels from the active InputMap.
func _refresh_binding_buttons() -> void:
	for binding_key in _binding_buttons:
		var parts := str(binding_key).split(":")
		var action: String = parts[0]
		var device: String = parts[1]
		var button := _binding_buttons[binding_key] as Button
		if _pending_binding_action == action and _pending_binding_device == device:
			button.text = _tr("press_key") if device == "keyboard" else _tr("press_button")
		else:
			var binding_text := (
				GameSettings.get_keyboard_binding_display(action)
				if device == "keyboard"
				else GameSettings.get_joypad_binding_display(action)
			)
			if device == "keyboard" and action == "player_aim" and binding_text == "—":
				binding_text = _tr("right_mouse")
			button.text = _tr("not_assigned") if binding_text == "—" else binding_text


## Refreshes the connected gamepad list when a controller is connected or disconnected.
func _on_joy_connection_changed(device: int, connected: bool) -> void:
	_refresh_controller_status()


## Updates the connected gamepad list displayed in the controls settings panel.
func _refresh_controller_status() -> void:
	if _controller_status == null:
		return
	var controller_names := GameSettings.get_connected_controller_names()
	if controller_names.is_empty():
		_controller_status.text = _tr("controller_none")
	else:
		_controller_status.text = _tr("controller_connected") + ", ".join(controller_names)


## Restores all player keyboard and gamepad bindings to their default assignments.
func _on_reset_controls_pressed() -> void:
	_cancel_binding()
	GameSettings.reset_control_bindings()
	_refresh_binding_buttons()


## Continues from the audio warning to the game's startup splash screens.
func _on_audio_warning_continue_pressed() -> void:
	_show_intro_screens()




## Opens the confirmation dialog before closing the game.
func _on_exit_pressed() -> void:
	_show_exit_confirmation()


## Creates the modal confirmation dialog used by the main menu exit action.
func _build_exit_confirmation() -> void:
	_exit_confirmation_screen = Control.new()
	_exit_confirmation_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_exit_confirmation_screen.mouse_filter = Control.MOUSE_FILTER_STOP
	_exit_confirmation_screen.z_index = 100
	add_child(_exit_confirmation_screen)

	var dimmer := ColorRect.new()
	dimmer.color = Color(0.0, 0.0, 0.0, 0.76)
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	_exit_confirmation_screen.add_child(dimmer)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_exit_confirmation_screen.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(520, 250)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.055, 0.068, 0.058, 0.99)
	panel_style.border_color = Color(0.48, 0.34, 0.16, 1.0)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(3)
	panel_style.content_margin_left = 34.0
	panel_style.content_margin_top = 30.0
	panel_style.content_margin_right = 34.0
	panel_style.content_margin_bottom = 30.0
	panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(panel)

	var content := VBoxContainer.new()
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 20)
	panel.add_child(content)

	var title := _create_localized_label("exit_dialog_title", 28, Color(0.86, 0.78, 0.61, 1.0))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(title)

	var message := _create_localized_label("exit_dialog_message", 19, Color(0.75, 0.78, 0.70, 1.0))
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(message)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 16)
	content.add_child(buttons)

	var confirm_button := _create_localized_button("exit_dialog_confirm", _confirm_exit_game)
	confirm_button.custom_minimum_size = Vector2(190, 50)
	buttons.add_child(confirm_button)

	_exit_confirmation_cancel_button = _create_localized_button("exit_dialog_cancel", _close_exit_confirmation)
	_exit_confirmation_cancel_button.custom_minimum_size = Vector2(190, 50)
	buttons.add_child(_exit_confirmation_cancel_button)


## Shows the main menu quit confirmation and focuses the safe default action.
func _show_exit_confirmation() -> void:
	_pending_binding_action = ""
	_pending_binding_device = ""
	_refresh_binding_buttons()
	_exit_confirmation_screen.show()
	_exit_confirmation_cancel_button.grab_focus()


## Closes the quit confirmation without leaving the game.
func _close_exit_confirmation() -> void:
	_exit_confirmation_screen.hide()
	if _main_menu.visible:
		_main_menu.get_child(3).grab_focus()
	elif _settings_menu.visible:
		_settings_menu.get_child(1).get_child(0).grab_focus()


## Quits the application after the user confirms the main menu exit dialog.
func _confirm_exit_game() -> void:
	get_tree().quit()


## Advances splash screens with keyboard input and handles audio warnings, settings navigation, and quit confirmation.
func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return

	var is_escape := key_event.keycode == KEY_ESCAPE or key_event.physical_keycode == KEY_ESCAPE
	var is_enter := key_event.keycode == KEY_ENTER or key_event.keycode == KEY_KP_ENTER

	if _audio_warning_screen.visible and (is_escape or is_enter):
		_on_audio_warning_continue_pressed()
		get_viewport().set_input_as_handled()
		return

	if _intro_screen.visible and (is_escape or is_enter):
		_request_intro_advance()
		get_viewport().set_input_as_handled()
		return

	if is_escape:
		if not _pending_binding_action.is_empty():
			_cancel_binding()
		elif _exit_confirmation_screen.visible:
			_close_exit_confirmation()
		elif _settings_menu.visible:
			_on_back_pressed()
		elif _main_menu.visible:
			_show_exit_confirmation()
		get_viewport().set_input_as_handled()
		return

	if is_enter:
		var focused_control := get_viewport().gui_get_focus_owner()
		if focused_control is OptionButton:
			(focused_control as OptionButton).show_popup()
		elif focused_control is CheckButton:
			var check_button := focused_control as CheckButton
			check_button.button_pressed = not check_button.button_pressed
			check_button.toggled.emit(check_button.button_pressed)
		elif focused_control is Button:
			(focused_control as Button).pressed.emit()
		get_viewport().set_input_as_handled()

extends Node

const SETTINGS_PATH := "user://settings.cfg"
const DEFAULT_QUALITY := "Очень низкий"
const QUALITY_NAMES: Array[String] = [
	"Очень низкий",
	"Низкий",
	"Средний",
	"Высокий"
]

const QUALITY_PRESETS := {
	"Очень низкий": {
		"render_scale": 0.60,
		"msaa": Viewport.MSAA_DISABLED,
		"shadows": false,
		"fog": false,
		"glow": false,
		"rain_amount": 0,
		"smoke_amount": 0
	},
	"Низкий": {
		"render_scale": 0.75,
		"msaa": Viewport.MSAA_DISABLED,
		"shadows": false,
		"fog": true,
		"glow": false,
		"rain_amount": 0,
		"smoke_amount": 16
	},
	"Средний": {
		"render_scale": 0.85,
		"msaa": Viewport.MSAA_2X,
		"shadows": true,
		"fog": true,
		"glow": true,
		"rain_amount": 120,
		"smoke_amount": 36
	},
	"Высокий": {
		"render_scale": 1.0,
		"msaa": Viewport.MSAA_4X,
		"shadows": true,
		"fog": true,
		"glow": true,
		"rain_amount": 240,
		"smoke_amount": 68
	}
}

var current_quality: String = DEFAULT_QUALITY


func _ready() -> void:
	_load_settings()
	apply_quality()


## Returns the names of the graphics profiles displayed in the settings menu.
func get_quality_names() -> Array[String]:
	return QUALITY_NAMES.duplicate()


## Selects a graphics profile, applies it to the active viewport and scene, and saves it.
func set_quality(quality: String) -> void:
	if not QUALITY_PRESETS.has(quality):
		push_error("Unknown graphics profile: %s" % quality)
		return

	current_quality = quality
	apply_quality()
	_save_settings()


## Applies the selected render scale, antialiasing, shadows, fog, glow, and weather particle quality.
func apply_quality() -> void:
	if not QUALITY_PRESETS.has(current_quality):
		current_quality = DEFAULT_QUALITY

	var preset: Dictionary = QUALITY_PRESETS[current_quality]
	var viewport := get_viewport()
	viewport.scaling_3d_scale = float(preset["render_scale"])
	viewport.msaa_3d = int(preset["msaa"])

	for light in get_tree().get_nodes_in_group("quality_shadows"):
		if light is Light3D:
			(light as Light3D).shadow_enabled = bool(preset["shadows"])

	for world_environment in get_tree().get_nodes_in_group("quality_environment"):
		if world_environment is WorldEnvironment:
			var environment := (world_environment as WorldEnvironment).environment
			if environment != null:
				environment.fog_enabled = bool(preset["fog"])

	for world_environment in get_tree().get_nodes_in_group("quality_glow"):
		if world_environment is WorldEnvironment:
			var environment := (world_environment as WorldEnvironment).environment
			if environment != null:
				environment.glow_enabled = bool(preset["glow"])

	for fog_panel in get_tree().get_nodes_in_group("quality_fog_panels"):
		if fog_panel is VisualInstance3D:
			(fog_panel as VisualInstance3D).visible = bool(preset["fog"])

	for rain_particle in get_tree().get_nodes_in_group("quality_rain_particles"):
		if rain_particle is CPUParticles3D:
			var rain_amount := int(preset["rain_amount"])
			(rain_particle as CPUParticles3D).amount = maxi(rain_amount, 1)
			(rain_particle as CPUParticles3D).emitting = rain_amount > 0

	for smoke_particle in get_tree().get_nodes_in_group("quality_smoke_particles"):
		if smoke_particle is CPUParticles3D:
			var smoke_amount := int(preset["smoke_amount"])
			(smoke_particle as CPUParticles3D).amount = maxi(smoke_amount, 1)
			(smoke_particle as CPUParticles3D).emitting = smoke_amount > 0


## Loads the saved graphics profile or uses the lightweight default profile.
func _load_settings() -> void:
	var config := ConfigFile.new()
	var error := config.load(SETTINGS_PATH)
	if error != OK:
		current_quality = DEFAULT_QUALITY
		return

	var saved_quality: String = config.get_value("graphics", "quality", DEFAULT_QUALITY)
	if QUALITY_PRESETS.has(saved_quality):
		current_quality = saved_quality
	else:
		current_quality = DEFAULT_QUALITY


## Saves the selected graphics profile in the user's Godot configuration directory.
func _save_settings() -> void:
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("graphics", "quality", current_quality)
	var error := config.save(SETTINGS_PATH)
	if error != OK:
		push_error("Unable to save graphics settings: %s" % error_string(error))

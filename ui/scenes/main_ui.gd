extends Control

@onready var content_area: PanelContainer = $RootMargin/MainVBox/ContentArea
@onready var bottom_nav: HBoxContainer = $RootMargin/MainVBox/BottomNav
@onready var top_bar: PanelContainer = $RootMargin/MainVBox/TopBar

var current_screen := "Home"

const STATE_FILE_PATH := "res://data/fake_hardware_state.json"

var fake_state := {
	"system": {
		"git_version": "dev-local",
		"screen_resolution": "1280x800",
		"cpu_temp": "N/A"
	},
	"connectivity": {
		"bluetooth_connected": false,
		"phone_name": "No phone connected"
	},
	"audio": {
		"audio_device_detected": false,
		"volume": 42,
		"muted": false
	},
	"vehicle": {
		"ignition_on": true,
		"reverse_signal": false
	},
	"climate": {
		"temperature": 72,
		"fan_speed": 2,
		"vent_mode": "Face",
		"ac_on": false,
		"heat_on": false,
		"defrost_on": false
	},
	"ui": {
		"brightness": 80,
		"theme": "dark-red"
	}
}

func _ready() -> void:
	load_fake_state()
	build_top_bar()
	build_bottom_nav()
	show_home_screen()

func load_fake_state() -> void:
	if not FileAccess.file_exists(STATE_FILE_PATH):
		print("State file not found: ", STATE_FILE_PATH)
		return

	var file_text := FileAccess.get_file_as_string(STATE_FILE_PATH)
	var parsed = JSON.parse_string(file_text)

	if parsed == null:
		print("Failed to parse fake hardware state JSON")
		return

	if typeof(parsed) != TYPE_DICTIONARY:
		print("Fake hardware state JSON is not a dictionary")
		return

	fake_state = parsed
	print("Loaded fake hardware state from JSON")

func clear_content() -> void:
	for child in content_area.get_children():
		child.queue_free()

func make_label(text: String, font_size: int = 32) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label

func make_button(text: String, min_size := Vector2(180, 90)) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = min_size
	button.add_theme_font_size_override("font_size", 28)
	return button

func build_top_bar() -> void:
	for child in top_bar.get_children():
		child.queue_free()

	var bar := HBoxContainer.new()
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bar.add_theme_constant_override("separation", 24)

	var title := make_label("Mustang Infotainment", 30)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var bt_status := "On" if fake_state["connectivity"]["bluetooth_connected"] else "Off"
	var ignition_status := "On" if fake_state["vehicle"]["ignition_on"] else "Off"

	var status := make_label("BT: Off   Vol: %s   Ignition: On" % fake_state["audio"]["volume"], 24)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	bar.add_child(title)
	bar.add_child(status)
	top_bar.add_child(bar)

func build_bottom_nav() -> void:
	for child in bottom_nav.get_children():
		child.queue_free()

	bottom_nav.add_theme_constant_override("separation", 16)

	var screens := ["Home", "Music", "Maps", "Climate", "Settings", "Diagnostics"]

	for screen in screens:
		var button := make_button(screen, Vector2(180, 88))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(func(): switch_screen(screen))
		bottom_nav.add_child(button)

func switch_screen(screen_name: String) -> void:
	current_screen = screen_name

	match screen_name:
		"Home":
			show_home_screen()
		"Music":
			show_music_screen()
		"Maps":
			show_maps_screen()
		"Climate":
			show_climate_screen()
		"Settings":
			show_settings_screen()
		"Diagnostics":
			show_diagnostics_screen()

func make_screen_container(title_text: String) -> VBoxContainer:
	clear_content()

	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 24)

	var title := make_label(title_text, 44)
	title.custom_minimum_size = Vector2(0, 80)
	box.add_child(title)

	content_area.add_child(box)
	return box

func show_home_screen() -> void:
	var box := make_screen_container("Home")

	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 24)

	var home_buttons := ["Music", "Maps", "Climate", "Settings", "Diagnostics"]

	for screen in home_buttons:
		var button := make_button(screen, Vector2(240, 130))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.size_flags_vertical = Control.SIZE_EXPAND_FILL
		button.pressed.connect(func(): switch_screen(screen))
		grid.add_child(button)

	box.add_child(grid)

func show_diagnostics_screen() -> void:
	var box := make_screen_container("Diagnostics")

	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 32)
	grid.add_theme_constant_override("v_separation", 16)

	add_diagnostic_row(grid, "Git version", fake_state["system"]["git_version"])
	add_diagnostic_row(grid, "Screen resolution", fake_state["system"]["screen_resolution"])
	add_diagnostic_row(grid, "Bluetooth connected", yes_no(fake_state["connectivity"]["bluetooth_connected"]))
	add_diagnostic_row(grid, "Phone", fake_state["connectivity"]["phone_name"])
	add_diagnostic_row(grid, "Audio device", detected(fake_state["audio"]["audio_device_detected"]))
	add_diagnostic_row(grid, "Ignition", on_off(fake_state["vehicle"]["ignition_on"]))
	add_diagnostic_row(grid, "Reverse signal", on_off(fake_state["vehicle"]["reverse_signal"]))
	add_diagnostic_row(grid, "CPU temp", fake_state["system"]["cpu_temp"])
	add_diagnostic_row(grid, "Volume level", str(fake_state["audio"]["volume"]))

	box.add_child(grid)

func add_diagnostic_row(grid: GridContainer, name: String, value: String) -> void:
	var left := make_label(name, 26)
	left.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

	var right := make_label(value, 26)
	right.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	grid.add_child(left)
	grid.add_child(right)

func yes_no(value: bool) -> String:
	return "Yes" if value else "No"

func on_off(value: bool) -> String:
	return "On" if value else "Off"

func detected(value: bool) -> String:
	return "Detected" if value else "Not detected"

func show_music_screen() -> void:
	var box := make_screen_container("Music")

	var main_row := HBoxContainer.new()
	main_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_row.add_theme_constant_override("separation", 32)

	var album_art := ColorRect.new()
	album_art.color = Color(0.18, 0.18, 0.22)
	album_art.custom_minimum_size = Vector2(300, 300)

	var music_info := VBoxContainer.new()
	music_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	music_info.size_flags_vertical = Control.SIZE_EXPAND_FILL
	music_info.add_theme_constant_override("separation", 20)

	var song_title := make_label("Song Title Placeholder", 38)
	song_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

	var artist := make_label("Artist Placeholder", 28)
	artist.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 20)

	var back_button := make_button("Back", Vector2(150, 90))
	var play_button := make_button("Play", Vector2(150, 90))
	var next_button := make_button("Forward", Vector2(150, 90))

	controls.add_child(back_button)
	controls.add_child(play_button)
	controls.add_child(next_button)

	var volume_label := make_label("Volume", 26)
	volume_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

	var volume_slider := HSlider.new()
	volume_slider.min_value = 0
	volume_slider.max_value = 100
	volume_slider.value = fake_state["audio"]["volume"]
	volume_slider.custom_minimum_size = Vector2(500, 70)
	volume_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	music_info.add_child(song_title)
	music_info.add_child(artist)
	music_info.add_child(controls)
	music_info.add_child(volume_label)
	music_info.add_child(volume_slider)

	main_row.add_child(album_art)
	main_row.add_child(music_info)
	box.add_child(main_row)

func show_maps_screen() -> void:
	var box := make_screen_container("Maps")

	var placeholder := make_label("Maps placeholder\nLater this can open navigation, phone mirroring, or OpenAuto.", 30)
	placeholder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(placeholder)

func show_climate_screen() -> void:
	var box := make_screen_container("Climate")

	var temp_row := HBoxContainer.new()
	temp_row.add_theme_constant_override("separation", 24)
	temp_row.alignment = BoxContainer.ALIGNMENT_CENTER

	var temp_down := make_button("-", Vector2(120, 100))
	var temp_label := make_label("%s°F" % fake_state["climate"]["temperature"], 54)
	temp_label.custom_minimum_size = Vector2(240, 100)
	var temp_up := make_button("+", Vector2(120, 100))

	temp_row.add_child(temp_down)
	temp_row.add_child(temp_label)
	temp_row.add_child(temp_up)

	var climate_grid := GridContainer.new()
	climate_grid.columns = 3
	climate_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	climate_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	climate_grid.add_theme_constant_override("h_separation", 24)
	climate_grid.add_theme_constant_override("v_separation", 24)

	var climate_buttons := [
		"Fan -",
		"Fan Speed: %s" % fake_state["climate"]["fan_speed"],
		"Fan +",
		"Vent: %s" % fake_state["climate"]["vent_mode"],
		"Defrost",
		"A/C",
		"Heat",
		"Auto",
		"Off"
	]

	for item in climate_buttons:
		var button := make_button(item, Vector2(220, 110))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.size_flags_vertical = Control.SIZE_EXPAND_FILL
		climate_grid.add_child(button)

	box.add_child(temp_row)
	box.add_child(climate_grid)

func show_settings_screen() -> void:
	var box := make_screen_container("Settings")

	var settings_grid := GridContainer.new()
	settings_grid.columns = 2
	settings_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	settings_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	settings_grid.add_theme_constant_override("h_separation", 24)
	settings_grid.add_theme_constant_override("v_separation", 24)

	var settings_buttons := [
		"Brightness",
		"Theme",
		"Restart UI",
		"Shutdown System",
		"Update from GitHub"
	]

	for item in settings_buttons:
		var button := make_button(item, Vector2(280, 110))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.size_flags_vertical = Control.SIZE_EXPAND_FILL
		settings_grid.add_child(button)

	box.add_child(settings_grid)

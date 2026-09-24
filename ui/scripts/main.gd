extends Control


@onready var home_screen = $ScreenContainer/HomeScreen
@onready var maps_screen = $ScreenContainer/MapsScreen


func _ready():
	home_screen.maps_requested.connect(show_maps)
	maps_screen.back_requested.connect(show_home)
	show_home()


func show_home():
	home_screen.show()
	maps_screen.hide()


func show_maps():
	home_screen.hide()
	maps_screen.show()

func _on_home_screen_maps_requested() -> void:
	show_maps() # Replace with function body.

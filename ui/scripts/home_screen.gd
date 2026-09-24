extends Control


signal maps_requested


func _on_fullscreen_maps_button_pressed():
	#maps_requested.emit()
	print("MAP BUTTON PRESSED")
	maps_requested.emit()

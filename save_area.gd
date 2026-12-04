extends Area2D


func _on_area_entered(area: Area2D) -> void:
	var player = area.get_parent().get_parent()
	var save_data: Dictionary = {
		"position": player.global_position
	}
	var save_file = FileAccess.open(Globals.SAVE_FILE, FileAccess.WRITE)
	
	if save_file == null:
		printerr("Save Failed %d" % FileAccess.get_open_error())
		return
	
	save_file.store_var(save_data)
	print("file saved!")
	save_file.close()
	queue_free()

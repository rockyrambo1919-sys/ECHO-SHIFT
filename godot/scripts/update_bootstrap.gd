extends Node

func _enter_tree() -> void:
	var cached_pack := "user://echo_shift_update.pck"
	if FileAccess.file_exists(cached_pack):
		var pack_path := ProjectSettings.globalize_path(cached_pack)
		if not ProjectSettings.load_resource_pack(pack_path, true):
			push_warning("ECHO SHIFT: cached content update could not be loaded")

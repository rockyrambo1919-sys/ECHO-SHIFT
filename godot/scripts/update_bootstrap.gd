extends Node

# Loads an already downloaded content pack before the main scene starts.
# Network updates are handled only by race.gd's visible "UPDATE PRÜFEN" button.
# Keeping a single network updater avoids two simultaneous downloads racing
# to overwrite user://echo_shift_update.pck.

const PACK_FILE := "user://echo_shift_update.pck"

func _enter_tree() -> void:
	if not FileAccess.file_exists(PACK_FILE):
		return

	var cached_path := ProjectSettings.globalize_path(PACK_FILE)
	if not ProjectSettings.load_resource_pack(cached_path, true):
		push_warning("ECHO SHIFT: cached update could not be loaded")

extends SceneTree

const CATALOG_PATH := "res://assets/supercars/catalog.json"

func _initialize() -> void:
	call_deferred("_validate_catalog")

func _validate_catalog() -> void:
	if not FileAccess.file_exists(CATALOG_PATH):
		_fail("Supercar catalog is missing: " + CATALOG_PATH)
		return

	var catalog_text := FileAccess.get_file_as_string(CATALOG_PATH)
	var catalog: Variant = JSON.parse_string(catalog_text)
	if not catalog is Dictionary or not catalog.has("models") or not catalog["models"] is Array:
		_fail("Supercar catalog is not valid JSON or has no models array.")
		return

	var models: Array = catalog["models"]
	if models.size() != 9:
		_fail("Expected exactly 9 catalog models, found %d." % models.size())
		return

	var seen_slots := {}
	for entry in models:
		if not entry is Dictionary:
			_fail("Catalog contains a malformed model entry.")
			return
		var file_name := str(entry.get("file", "")).strip_edges()
		var slot := int(entry.get("garage_slot", 0))
		if file_name.is_empty() or slot < 1 or slot > 9 or seen_slots.has(slot):
			_fail("Invalid model filename or duplicate/out-of-range garage slot: %s / %d" % [file_name, slot])
			return
		seen_slots[slot] = true

		var model_path := "res://assets/supercars/" + file_name
		if not ResourceLoader.exists(model_path):
			_fail("Model is not imported into the Godot project: " + model_path)
			return
		var packed := ResourceLoader.load(model_path) as PackedScene
		if packed == null:
			_fail("Model did not import as a PackedScene: " + model_path)
			return
		var instance := packed.instantiate()
		if not instance is Node3D:
			_fail("Model root is not Node3D: " + model_path)
			instance.free()
			return

		var mesh_count := _count_meshes(instance)
		instance.free()
		if mesh_count < 1:
			_fail("Imported model contains no renderable meshes: " + model_path)
			return
		print("SUPERCAR_OK slot=%d meshes=%d file=%s" % [slot, mesh_count, file_name])

	if seen_slots.size() != 9:
		_fail("Garage slot mapping is incomplete.")
		return
	print("SUPERCAR_VALIDATION_PASSED: all 9 imported garage models contain renderable meshes.")
	quit(0)

func _count_meshes(node: Node) -> int:
	var count := 0
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		count += 1
	for child in node.get_children():
		count += _count_meshes(child)
	return count

func _fail(message: String) -> void:
	push_error("SUPERCAR_VALIDATION_FAILED: " + message)
	quit(1)

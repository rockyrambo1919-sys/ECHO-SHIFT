extends Node

const RELEASES_API := "https://api.github.com/repos/rockyrambo1919-sys/ECHO-SHIFT/releases?per_page=20"
const VERSION_FILE := "user://echo_shift_content_version.txt"
const PACK_FILE := "user://echo_shift_update.pck"

var http: HTTPRequest

func _enter_tree() -> void:
	if FileAccess.file_exists(PACK_FILE):
		var cached_path := ProjectSettings.globalize_path(PACK_FILE)
		if not ProjectSettings.load_resource_pack(cached_path, true):
			push_warning("ECHO SHIFT: cached update could not be loaded")
var downloading_version := ""

func _ready() -> void:
	http = HTTPRequest.new()
	http.timeout = 45.0
	http.body_size_limit = 0
	add_child(http)
	http.request_completed.connect(_on_request_completed)
	var error := http.request(RELEASES_API, PackedStringArray(["Accept: application/vnd.github+json", "User-Agent: ECHO-SHIFT-Android"]))
	if error != OK:
		push_warning("ECHO SHIFT: update check could not start")

func _on_request_completed(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		push_warning("ECHO SHIFT: update request failed (HTTP %s)" % code)
		downloading_version = ""
		return
	if downloading_version.is_empty():
		_find_update(body)
	else:
		_save_update(body)

func _find_update(body: PackedByteArray) -> void:
	var releases: Variant = JSON.parse_string(body.get_string_from_utf8())
	if not releases is Array:
		push_warning("ECHO SHIFT: invalid update response")
		return
	var installed := FileAccess.get_file_as_string(VERSION_FILE).strip_edges() if FileAccess.file_exists(VERSION_FILE) else ""
	for release in releases:
		if not release is Dictionary:
			continue
		var version := str(release.get("tag_name", ""))
		if not version.begins_with("content-"):
			continue
		if version == installed:
			return
		for asset in release.get("assets", []):
			if asset is Dictionary and str(asset.get("name", "")).ends_with(".pck"):
				var url := str(asset.get("browser_download_url", ""))
				if url.is_empty():
					return
				downloading_version = version
				if http.request(url, PackedStringArray(["User-Agent: ECHO-SHIFT-Android"])) != OK:
					downloading_version = ""
					push_warning("ECHO SHIFT: content download could not start")
				return
		push_warning("ECHO SHIFT: update release has no PCK file")
		return

func _save_update(data: PackedByteArray) -> void:
	if data.is_empty():
		downloading_version = ""
		push_warning("ECHO SHIFT: downloaded update is empty")
		return
	var file := FileAccess.open(PACK_FILE, FileAccess.WRITE)
	if file == null:
		downloading_version = ""
		push_warning("ECHO SHIFT: cannot save update")
		return
	file.store_buffer(data)
	file.close()
	var path := ProjectSettings.globalize_path(PACK_FILE)
	if not ProjectSettings.load_resource_pack(path, true):
		DirAccess.remove_absolute(path)
		downloading_version = ""
		push_warning("ECHO SHIFT: downloaded PCK is invalid")
		return
	var version_file := FileAccess.open(VERSION_FILE, FileAccess.WRITE)
	if version_file != null:
		version_file.store_string(downloading_version)
		version_file.close()
	print("ECHO SHIFT: content update installed: ", downloading_version)
	downloading_version = ""

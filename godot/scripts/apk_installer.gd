class_name ApkInstaller
extends RefCounted

const PLUGIN_NAME := "EchoShiftInstaller"
var _plugin: Object

func _init() -> void:
    if Engine.has_singleton(PLUGIN_NAME):
        _plugin = Engine.get_singleton(PLUGIN_NAME)

func is_available() -> bool:
    return _plugin != null

func download_and_install(apk_url: String, expected_sha256: String) -> bool:
    if _plugin == null or not apk_url.begins_with("https://"):
        return false
    if expected_sha256.length() != 64 or not expected_sha256.is_valid_hex_number(false):
        return false
    _plugin.downloadAndInstallApk(apk_url, expected_sha256.to_lower())
    return true

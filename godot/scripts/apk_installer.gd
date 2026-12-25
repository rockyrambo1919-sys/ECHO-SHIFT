class_name ApkInstaller
extends RefCounted

const PLUGIN_NAME := "EchoShiftInstaller"
var _plugin: Object

func _init() -> void:
    if Engine.has_singleton(PLUGIN_NAME):
        _plugin = Engine.get_singleton(PLUGIN_NAME)

func is_available() -> bool:
    return _plugin != null

func download_and_install(apk_url: String) -> bool:
    if _plugin == null or not apk_url.begins_with("https://"):
        return false
    _plugin.downloadAndInstallApk(apk_url)
    return true

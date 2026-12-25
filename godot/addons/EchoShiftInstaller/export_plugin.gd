@tool
extends EditorPlugin

var export_plugin: AndroidExportPlugin

func _enter_tree() -> void:
    export_plugin = AndroidExportPlugin.new()
    add_export_plugin(export_plugin)

func _exit_tree() -> void:
    remove_export_plugin(export_plugin)
    export_plugin = null

class AndroidExportPlugin extends EditorExportPlugin:
    var plugin_name := "EchoShiftInstaller"

    func _supports_platform(platform) -> bool:
        return platform is EditorExportPlatformAndroid

    func _get_android_libraries(_platform, debug: bool) -> PackedStringArray:
        if debug:
            return PackedStringArray([plugin_name + "/bin/debug/" + plugin_name + "-debug.aar"])
        return PackedStringArray([plugin_name + "/bin/release/" + plugin_name + "-release.aar"])

    func _get_name() -> String:
        return plugin_name

@tool
extends EditorPlugin

# The global variable name developers will use
const AUTOLOAD_NAME = "Analytics"

func _enter_tree():
	# Automatically adds 'Analytics' as a Singleton (Autoload)
	add_autoload_singleton(AUTOLOAD_NAME, "res://addons/godot_analytics_bridge/AnalyticsManager.gd")
	print("[Analytics Bridge] Plugin Enabled. 'Analytics' singleton is ready.")

func _exit_tree():
	# Cleans up when the plugin is disabled
	remove_autoload_singleton(AUTOLOAD_NAME)
	print("[Analytics Bridge] Plugin Disabled.")

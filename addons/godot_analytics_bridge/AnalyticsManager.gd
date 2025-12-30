extends Node

# --- Configuration & State ---
var _game_id: String = ""
var _session_name: String = ""
var _is_initialized: bool = false

# --- Data Store (Strict Schema) ---
var _report_data: Dictionary = {
	"gameId": "",
	"name": "",
	"xpEarnedTotal": 0, # Cumulative session specific later to be compared before patching database
	"rawData": [],      # Array of {key, value}
	"diagnostics": {
		"levels": []    # Array of Level Objects
	}
}

# --- Signals ---
signal analytics_sent(payload)

# --- Public API ---

## Initialize the analytics session. Must be called at game start.
func initialize(game_id: String, session_name: String) -> void:
	_game_id = game_id
	_session_name = session_name
	
	_report_data.gameId = game_id
	_report_data.name = session_name
	_report_data.diagnostics.levels = []
	_report_data.rawData = []
	_report_data.xpEarnedTotal = 0
	
	_is_initialized = true
	print("[Analytics] Initialized for: %s" % game_id)

## Adds a generic metric (FPS, Latency, etc)
func add_raw_metric(key: String, value: String) -> void:
	if not _is_initialized: return
	_report_data.rawData.append({ "key": key, "value": value })

## Starts tracking a new level
func start_level(level_id: String) -> void:
	if not _is_initialized: return
	var level_entry = {
		"levelId": level_id,
		"successful": false,
		"timeTaken": 0,
		"timeDirection": false,
		"xpEarned": 0,
		"tasks": []
	}
	_report_data.diagnostics.levels.append(level_entry)

## Completes a level and updates totals
func end_level(level_id: String, successful: bool, time_taken_ms: int, xp: int) -> void:
	var lvl = _get_level_by_id(level_id)
	if lvl:
		lvl.successful = successful
		lvl.timeTaken = time_taken_ms
		lvl.xpEarned = xp
		
		# Update global session totals
		_report_data.xpEarnedTotal += xp
	else:
		push_warning("[Analytics] End Level called for unknown level: %s" % level_id)

## Records a specific user action/task within a level
func record_task(level_id: String, task_id: String, question: String, correct_choice: String, choice_made: String, time_ms: int, xp: int) -> void:
	var lvl = _get_level_by_id(level_id)
	if lvl:
		var is_successful = (correct_choice == choice_made)
		var task_data = {
			"taskId": task_id,
			"question": question,
			"options": "[]", # Can be expanded to pass actual options array if needed
			"correctChoice": correct_choice,
			"choiceMade": choice_made,
			"successful": is_successful,
			"timeTaken": time_ms,
			"xpEarned": xp
		}
		lvl.tasks.append(task_data)

## Submits the final report to the React Native host
func submit_report() -> void:
	if not _is_initialized:
		push_error("[Analytics] Attempted to submit without initialization.")
		return

	var json_string = JSON.stringify(_report_data)
	
	if OS.has_feature("web"):
		_send_via_js_bridge(json_string)
	else:
		# Editor Debugging Fallback
		print("------------------------------------------")
		print("[Analytics-Editor-Sim] SUBMITTING PAYLOAD:")
		print(JSON.stringify(_report_data, "\t"))
		print("------------------------------------------")
	
	emit_signal("analytics_sent", _report_data)

# --- Internal Helpers ---

func _get_level_by_id(id: String):
	# Iterate backwards to find the most recent instance of this level
	var levels = _report_data.diagnostics.levels
	for i in range(levels.size() - 1, -1, -1):
		if levels[i].levelId == id:
			return levels[i]
	return null

func _send_via_js_bridge(json_payload: String) -> void:
	# Godot 4.x uses JavaScriptBridge. Godot 3.x uses JavaScript.
	# This implementation targets Godot 4.x.
	if JavaScriptBridge:
		# Safe injection that checks if the React Native Bridge exists
		var js_code = """
			if (window.ReactNativeWebView) {
				window.ReactNativeWebView.postMessage('%s');
			} else {
				console.warn('Godot Analytics: ReactNativeWebView not found. Payload:', '%s');
			}
		""" % [json_payload, json_payload]
		
		JavaScriptBridge.eval(js_code)

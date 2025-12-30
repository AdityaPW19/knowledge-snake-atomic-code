# godot_analytics_bridge
> A  game analytics layer for the Godot Engine.

---

## 🛠 Installation Instructions
1. **Copy Files**: Copy the `godot_analytics_bridge` folder into your project's `res://addons/` directory.
2. **Enable Plugin**:
    * Open Godot.
    * Navigate to **Project** -> **Project Settings**.
    * Click the **Plugins** tab.
    * Find **"Godot Analytics Bridge"** and check the **Enable** box.
3. **Verify**: You should see `[Analytics Bridge] Plugin Enabled` in the Output console. You can now use the global `Analytics` singleton anywhere in your code.

---

## 🚀 Usage Example
The following GDScript demonstrates how to implement the analytics bridge within a standard gameplay script.

```gdscript
extends Node

func _ready():
    # 1. Initialize (e.g., in your Main Menu or Game Manager)
    Analytics.initialize("space-invaders-v1", "session-" + str(Time.get_unix_time_from_system()))

func start_gameplay():
    # 2. Start Level
    Analytics.start_level("level-1")

func player_fired_weapon(did_hit: bool):
    # 3. Record Task
    Analytics.record_task(
        "level-1",           # Level ID
        "task-shot-1",       # Task ID
        "Destroy Enemy",     # Question/Context
        "hit",               # Correct Choice
        "hit" if did_hit else "miss", # Actual Choice
        1200,                # Time taken (ms)
        10                   # XP Earned
    )

func game_over():
    # 4. End Level
    Analytics.end_level("level-1", false, 45000, 150)
    
    # 5. Add Performance Metrics
    Analytics.add_raw_metric("fps", str(Engine.get_frames_per_second()))
    
    # 6. Submit to App
    Analytics.submit_report()
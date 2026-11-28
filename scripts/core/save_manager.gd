extends Node
## Versioned JSON save file stored in the app's user:// directory.
const SAVE_PATH := "user://crime_city_save.json"
const SAVE_VERSION := 1

func save_data(payload: Dictionary) -> bool:
    var data := payload.duplicate(true)
    data["save_version"] = SAVE_VERSION
    data["saved_at_unix"] = int(Time.get_unix_time_from_system())
    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file == null:
        return false
    file.store_string(JSON.stringify(data))
    return file.get_error() == OK

func load_data() -> Dictionary:
    if not FileAccess.file_exists(SAVE_PATH):
        return {}
    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if file == null:
        return {}
    var parsed = JSON.parse_string(file.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY:
        return {}
    if int(parsed.get("save_version", 0)) != SAVE_VERSION:
        return {}
    return parsed

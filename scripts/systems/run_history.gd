extends RefCounted
## Completed offline dispatches only. Isolated from ranked records and options.
const PATH := "user://recent-runs.json"
const LIMIT := 8
const BYTE_LIMIT := 16384

static func _bounded(value: Variant, high: int) -> bool:
	return (value is float or value is int) and is_finite(value) and value >= 0 and value <= high and floor(value) == value

static func read(maps: Array) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	if not FileAccess.file_exists(PATH):
		return rows
	var file := FileAccess.open(PATH, FileAccess.READ)
	if file == null or file.get_length() > BYTE_LIMIT:
		return rows
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK or not parser.data is Array:
		return rows
	for entry: Variant in parser.data:
		if not entry is Dictionary or entry.size() != 6:
			continue
		if not _bounded(entry.get("time"), 253402300799) or not _bounded(entry.get("score"), 999999999):
			continue
		if not _bounded(entry.get("difficulty"), 2) or not _bounded(entry.get("format"), 1):
			continue
		if not entry.get("won") is bool or not entry.get("sector") is String:
			continue
		for arena: Dictionary in maps:
			if entry.sector == arena.id:
				rows.append(entry)
				break
		if rows.size() >= LIMIT:
			break
	return rows

static func record(game: Node, won: bool) -> Error:
	if game.simulate:
		return OK
	var rows := read(game.MAPS)
	rows.push_front({"time": int(Time.get_unix_time_from_system()), "sector": game.active_map.id,
		"score": game.score, "difficulty": game.run_difficulty, "format": game.run_format, "won": won})
	if rows.size() > LIMIT:
		rows.pop_back()
	var staged := PATH + ".tmp"
	var file := FileAccess.open(staged, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	var written := file.store_string(JSON.stringify(rows))
	file.flush()
	var status := file.get_error()
	file.close()
	if not written or status != OK:
		return ERR_FILE_CANT_WRITE
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(staged), ProjectSettings.globalize_path(PATH))

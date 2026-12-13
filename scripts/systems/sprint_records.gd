extends RefCounted
## Practice PBs are integer milliseconds, never ranked points or dispatch entries.
const PATH := "user://sprint-times-v1.json"
const REVERSE_PATH := "user://reverse-sprint-times-v1.json"
const GOLD := 8000
const SILVER := 14000
var times: Dictionary = {}
var previous := 0
var result := 0
var feedback := ""

var save_path := PATH
var _load_failed := false

func _init(reverse_route := false) -> void:
	save_path = REVERSE_PATH if reverse_route else PATH

func load_times(maps: Array) -> void:
	times.clear()
	# A missing file is a fresh profile. An existing file that cannot be
	# decoded may contain other sectors' bests; never replace it as empty.
	_load_failed = FileAccess.file_exists(save_path)
	if not _load_failed:
		return
	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null or file.get_length() > 4096:
		return
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK or not parser.data is Dictionary:
		return
	_load_failed = false
	for sector: Dictionary in maps:
		var value: Variant = parser.data.get(sector.id)
		if (value is float or value is int) and is_finite(value) and value > 0 and value < 30000 and floor(value) == value:
			times[sector.id] = int(value)

func best(id: String) -> int:
	return int(times.get(id, 0))

func display(ms: int) -> String:
	return "%.3fs" % (ms / 1000.0) if ms > 0 else "None"

func medal(ms: int) -> String:
	if ms <= 0 or ms >= 30000:
		return "No medal"
	return "Gold" if ms <= GOLD else ("Silver" if ms <= SILVER else "Bronze")

func goal(id: String) -> String:
	var ms := best(id)
	if ms == 0:
		return "Bronze: link three before 30s"
	if ms > SILVER:
		return "Silver: finish in 14s or less"
	if ms > GOLD:
		return "Gold: finish in 8s or less"
	return "Gold earned. Beat " + display(ms)

func finish(id: String, elapsed: float, won: bool, simulate: bool) -> void:
	previous = best(id)
	result = clampi(roundi(elapsed * 1000.0), 1, 29999) if won else 30000
	if not won:
		feedback = "Time up. Your best is unchanged."
	elif simulate:
		feedback = "Simulation only. No time saved."
	elif _load_failed:
		feedback = "Time not saved: unreadable records file."
	elif result == previous:
		feedback = "Tied your personal best."
	elif previous > 0 and previous < result:
		feedback = "%s behind your best." % display(result - previous)
	else:
		var updated := times.duplicate()
		updated[id] = result
		if not _save(updated):
			feedback = "Could not save this time. Previous best kept."
			return
		times = updated
		feedback = "First time saved." if previous == 0 else "New best! %s faster." % display(previous - result)

func _save(updated: Dictionary) -> bool:
	var temp := save_path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if not file:
		return false
	var written := file.store_string(JSON.stringify(updated))
	file.flush()
	var ok := written and file.get_error() == OK
	file.close()
	return ok and DirAccess.rename_absolute(ProjectSettings.globalize_path(temp), ProjectSettings.globalize_path(save_path)) == OK

extends AudioStreamPlayer
## Original short two-oscillator earcons; no files, random numbers or external samples.
## One voice: new information replaces an old cue rather than stacking volume.
const RATE := 22050
const PATTERNS := {
	&"relay": [523.25, 783.99],
	&"heal": [659.26, 880.0, 1046.50],
	&"damage": [196.0, 130.81],
	&"pulse": [987.77, 698.46, 987.77],
	&"dash_ready": [739.99, 1108.73],
	&"shield_ready": [293.66, 369.99, 440.0],
	&"clear": [392.0, 523.25, 659.26, 1046.50],
}
const LEVEL_DB := [-20.0, -10.0, -4.0]
var bank := {}
var readiness := false
var relay_chime := true
const READY_KEYS := [&"dash_ready", &"shield_ready"]
var brief_ready := false:
	set(value):
		if value == brief_ready:
			return
		brief_ready = value
		cancel_readiness()
		for key in READY_KEYS:
			if bank.has(key):
				bank[key] = synthesize(key)
var level := 1:
	set(value):
		level = clampi(value, 0, LEVEL_DB.size() - 1)
		volume_db = LEVEL_DB[level]
var long_cues := false:
	set(value):
		if long_cues == value:
			return
		long_cues = value
		# Rebuild only on preference changes, never during a gameplay cue.
		for key in bank.keys():
			bank[key] = synthesize(key)

var muted := false:
	set(value):
		muted = value
		if muted:
			stop()
			stream = null

func _ready() -> void:
	volume_db = LEVEL_DB[level]
	# Do not allocate a bank or enqueue playback in unattended simulations.
	if DisplayServer.get_name() != "headless":
		for key in PATTERNS:
			bank[key] = synthesize(key)

func synthesize(key: StringName) -> AudioStreamWAV:
	var notes: Array = PATTERNS[key]
	var length := 2400 if key == &"clear" else 1800
	if brief_ready and key in READY_KEYS:
		length = 900
	if long_cues:
		length *= 2
	var bytes := PackedByteArray()
	bytes.resize(2 * length * notes.size())
	for index in notes.size():
		var pitch: float = notes[index]
		for i in length:
			var phase := TAU * pitch * i / RATE
			var envelope := minf(1.0, i / 96.0) * pow(1.0 - i / float(length - 1), 1.5)
			var tone := sin(phase) + 0.22 * sin(phase * 2.0)
			bytes.encode_s16(2 * (index * length + i), roundi(19000.0 * envelope * tone))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.data = bytes
	return clip

func cue(key: StringName) -> void:
	if muted or not bank.has(key):
		return
	stream = bank[key]
	play()

func ready_signal(scoped: bool) -> void:
	# Readiness is advisory: never interrupt a warning or queue a stale signal.
	if readiness and not playing:
		cue(&"shield_ready" if scoped else &"dash_ready")

func cancel_readiness() -> void:
	if stream != null and (stream == bank.get(&"dash_ready") or stream == bank.get(&"shield_ready")):
		stop()
		stream = null

func cancel_gameplay_alerts() -> void:
	cancel_readiness()
	if stream != null and stream == bank.get(&"pulse"):
		stop()
		stream = null

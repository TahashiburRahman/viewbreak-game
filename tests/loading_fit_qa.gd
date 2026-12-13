extends SceneTree
## Layout only: full landscape and 100-point safe insets, real story copy.
func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var story: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/viewbreak/dispatch_story.json"))
	var failures := 0
	for dims in [Vector2(1280,720), Vector2(1600,720), Vector2(1080,520), Vector2(1400,520)]:
		var area := Control.new()
		root.add_child(area)
		area.size = dims
		for sector in story.sectors:
			var screen := preload("res://scripts/ui/loading_screen.gd").new()
			area.add_child(screen)
			screen.setup("Falling Signal",sector,story.sectors[sector].briefing)
			for i in 4:
				await process_frame
			var bottom := 0.0
			for entry in screen.get_child(-1).get_children():
				var rect: Rect2 = entry.get_global_rect()
				if not area.get_global_rect().encloses(rect) or rect.position.y < bottom or rect.end.y > dims.y-30:
					failures += 1
				bottom = rect.end.y
			screen.free()
		area.free()
	print("Loading layout: 64 checks, ", failures, " failures")
	quit(1 if failures else 0)

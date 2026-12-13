extends SceneTree
var checks := 0
var failures := 0
func _initialize() -> void:
	call_deferred("_run")
func check(ok:bool,what:String) -> void:
	checks += 1
	if not ok:
		printerr("FAIL ",what)
		failures += 1
func settle() -> void:
	for i in 3:
		await process_frame
func show(s:String):
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("../"+s+".png")
func _run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.simulate = true
	var unique:={}
	for day in range(40):
		var pair:Vector2i=game.Roster.daily_pair(day,4)
		check(pair.x>=0 and pair.x<10 and pair.y>=0 and pair.y<4,"valid")
		unique[pair]=1
		check(game.Roster.daily_pair(day-40,4)==pair and game.Roster.daily_pair(day+40,4)==pair,"cycle")
	check(unique.size()==40,"cartesian")
	for w in [1280,1600]:
		root.size=Vector2i(w,720)
		game.ui.show_page("characters")
		await settle()
		var select:Node=game.ui.menu.get_child(0)
		var featured:Vector2i=select.featured
		check(select.dispatch_hint.text.contains(game.MAPS[featured.y].name) and select.dispatch_hint.text.contains(game.Roster.CHARACTERS[featured.x].name),"preview")
		check(select.dispatch_hint.size.x>340,"no clip")
		await show("roster"+str(w))
		game._click_button("Daily dispatch")
		await settle()
		check(game.ui.page=="maps" and game.character_index==featured.x and game.map_index==featured.y,"daily")
		select=game.ui.menu.get_child(0)
		check(select.dispatch_hint.size.x>340,"no map clip")
		for i in 4:
			game.record.set_value("scores",game.MAPS[i].id,[2400,500,1200,490][i])
		game._click_button("Practice weakest")
		await settle()
		check(game.map_index==3 and game.character_index==featured.x and select.dispatch_hint.text.contains("10 to Bronze"),"weakest")
		await show("maps"+str(w))
		for i in 3:
			select._choose(i)
			check(select.dispatch_hint.text.contains(["Gold","700 to Silver","1200 to Gold"][i]),"rank")
		for i in 4:
			game.record.set_value("scores",game.MAPS[i].id,0)
		for i in 4:
			game._click_button("Practice weakest")
			check(game.map_index==(3+i)%4,"tie")
		game._click_button("Back")
		await settle()
		check(game.ui.page=="characters" and game.character_index==featured.x,"back")
		game._click_button("Daily dispatch")
		await settle()
		game._click_button("Deploy")
		for i in 180:
			if game.state=="play":
				break
			await process_frame
		check(game.state=="play" and game.active_map.id==game.MAPS[featured.y].id and game.character_index==featured.x,"deploy")
		game.main_menu()
		await settle()
	print("Daily/Practice: ",checks," checks / ",failures," failures")
	quit(1 if failures else 0)

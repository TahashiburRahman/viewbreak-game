extends SceneTree

var game: Node
var failures := 0
var checks := 0

func _initialize() -> void:
    call_deferred("_run")

func expect(condition: bool, label: String) -> void:
    checks += 1
    if not condition:
        failures += 1
    print("%s %s" % ["PASS" if condition else "FAIL", label])

func frames(count: int = 2) -> void:
    for i in count:
        await physics_frame
        await process_frame

func touch(pos: Vector2, pressed: bool, index: int = 5, canceled: bool = false) -> void:
    var event := InputEventScreenTouch.new()
    event.position = pos
    event.pressed = pressed
    event.canceled = canceled
    event.index = index
    root.push_input(event, true)

func drag(pos: Vector2, by: Vector2, index: int = 5) -> void:
    var event := InputEventScreenDrag.new()
    event.position = pos
    event.relative = by
    event.screen_relative = by
    event.index = index
    root.push_input(event, true)

func tap(pos: Vector2) -> void:
    touch(pos, true)
    touch(pos, false)
    await frames()

func _run() -> void:
    root.size = Vector2i(1600, 720) if "--wide" in OS.get_cmdline_user_args() else Vector2i(1280, 720)
    var scene := load("res://scenes/main.tscn") as PackedScene
    if not scene:
        expect(false, "load current project")
        quit(1)
        return
    game = scene.instantiate()
    root.add_child(game)
    await frames()
    if "touch_mode" in game and game.touch_mode:
        expect(game.ui.page == "menu", "boot lands on menu")
        await mouse_gui("Field controls")
        expect(game.ui.page == "controls", "touch first-run controls opens")
        game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
        await frames()
        expect(game.ui.page == "menu", "system Back returns controls to menu")
        await mouse_gui("Play")
        expect(game.ui.page == "characters", "touch Play opens character picker")
        await mouse_gui("Choose map")
        expect(game.ui.page == "maps", "touch Choose map opens maps")
        game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
        await frames()
        expect(game.ui.page == "characters", "system Back returns maps to roster")
        await mouse_gui("Choose map")
        await mouse_gui("Deploy")
        await frames(4)
        expect(game.ui.page == "play", "touch Deploy reaches live match")
    else:
        game.start()
    await frames()
    game.spawn_timer = 1e6
    expect(game.state == "play" and game.health == 100 and game.overhead.current, "fresh real scene runs with overhead camera")
    var player_before: Node = game.player
    var position_before: Vector3 = player_before.position
    var health_before: int = game.health
    var elapsed_before: float = game.elapsed
    game._set_scope(true)
    await frames(8)
    expect(game.scoped and game.scope.current and not game.avatar.visible, "scope is current and overhead avatar is hidden")
    expect(game.player == player_before and game.player.position.distance_to(position_before) < 0.05, "scope uses same player/world position")
    expect(game.health == health_before and game.elapsed > elapsed_before, "scope shares health and advancing clock")
    game.grace_left = 0
    game.shield_left = 0
    game._damage(12)
    game._set_scope(false)
    await frames()
    expect(game.health == health_before - 12 and game.overhead.current and game.avatar.visible, "damage persists exiting scope; avatar and overhead restored")
    game.pause_game()
    var paused_time: float = game.elapsed
    await frames(6)
    expect(game.state == "pause" and is_equal_approx(game.elapsed, paused_time), "pause suspends survival clock")
    game.resume_game()
    await frames()
    expect(game.state == "play" and game.elapsed > paused_time and not game.scoped, "resume restores overhead and run clock")
    for i in 3:
        game._damage(1000)
        await frames()
        expect(game.state == "defeat", "defeat before restart %d" % (i+1))
        if "touch_mode" in game and game.touch_mode:
            await mouse_gui("Restart")
        else:
            game.start()
        await frames()
        expect(game.state == "play" and game.health == 100 and game.score == 0 and not game.scoped and game.bots.is_empty() and game.bolts.is_empty(), "restart %d clears prior run" % (i+1))
    await _touch_checks()
    await _final_checks()
    print("QA: %d checks, %d failures" % [checks, failures])
    quit(1 if failures else 0)

func mouse_gui(label: String) -> void:
    for node in game.ui.root.find_children("*", "Button", true, false):
        if node.text != label or not node.is_visible_in_tree():
            continue
        var point: Vector2 = node.get_global_rect().get_center()
        for pressed in [true, false]:
            var event := InputEventScreenTouch.new()
            event.index = 0
            event.position = point
            event.pressed = pressed
            Input.parse_input_event(event)
            Input.flush_buffered_events()
            await process_frame
        await frames()
        return
    expect(false, "visible mobile button: " + label)

func _touch_checks() -> void:
    if not ("touch_mode" in game) or not game.touch_mode:
        print("SKIP synthetic touch; requires candidate and --touch-ui")
        return
    game.spawn_timer = 1e6
    var center := Vector2(460, 415)
    var p: Vector3 = game.player.position
    touch(center, true)
    expect(game.touch_index == 5, "first touch owns the playfield")
    touch(center + Vector2(20, 0), true, 8)
    drag(center + Vector2(-100, 0), Vector2(-120, 0), 8)
    expect(game.touch_index == 5 and game.touch_axis.is_zero_approx(), "second pointer does not move or steal the owner")
    touch(center, false, 8)
    drag(center + Vector2(128, 0), Vector2(128, 0))
    await frames(10)
    expect(game.touch_axis.x > 0.9 and game.player.position.distance_to(p) > 0.15, "held drag actuates analog movement")
    touch(center + Vector2(128, 0), false, 5, true)
    expect(game.touch_index == -1 and game.touch_axis.is_zero_approx(), "cancelled drag clears owner and axis")
    await frames(16)
    expect(game.player.velocity.length() < 0.15, "velocity settles after cancellation")
    await mouse_gui("Dash")
    expect(game.dash_timer > 0, "touch Dash starts cooldown")
    await mouse_gui("Scope")
    expect(game.scoped and game.scope.current, "on-screen scope button toggles persistent first-person")
    await frames(9)
    await mouse_gui("Shield")
    expect(game.shield_left > 0 and game.shield_timer > 0, "touch Shield activates inside scope")
    var facing: float = game.yaw
    var old_pitch: float = game.pitch
    touch(center, true)
    drag(center + Vector2(74, -36), Vector2(74, -36))
    expect(absf(game.yaw - facing) > 0.1 and game.pitch > old_pitch, "scope swipe changes yaw and pitch")
    touch(center + Vector2(74, -36), false)
    expect(game.fire_timer <= 0, "scope swipe release does not fire")
    touch(center, true)
    touch(center, false, 5, true)
    expect(game.fire_timer <= 0, "scope cancelled tap does not fire")
    var bolt_count: int = game.bolts.size()
    await tap(center)
    expect(game.fire_timer > 0 or game.bolts.size() > bolt_count, "scope tap fires")
    await mouse_gui("Overhead")
    expect(not game.scoped and game.overhead.current, "on-screen overhead button exits scope")
    await frames(9)
    touch(center, true, 8)
    drag(center + Vector2(85, 0), Vector2(85, 0), 8)
    expect(game.touch_index == 8, "old pointer does not block fresh touch")
    game.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
    await frames()
    expect(game.state == "pause" and game.touch_index == -1 and game.touch_axis.is_zero_approx(), "backgrounding pauses and releases movement owner")
    await mouse_gui("Resume")
    expect(game.state == "play" and game.touch_index == -1, "resume awaits fresh touch")
    var p_resume: Vector3 = game.player.position
    drag(center + Vector2(-90, 0), Vector2(-90, 0), 8)
    await frames(10)
    expect(game.touch_index == -1 and game.player.position.distance_to(p_resume) < 0.15, "stale native pointer after resume cannot move player")


func _final_checks() -> void:
    expect(not ProjectSettings.get_setting("application/config/quit_on_go_back", true), "Android no longer auto-quits on system Back")
    game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
    await frames()
    expect(game.state == "pause" and game.ui.page == "pause" and game.touch_index == -1, "system Back pauses live run safely")
    game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
    await frames()
    expect(game.state == "play" and not game.scoped, "system Back resumes overhead from Pause")
    game.elapsed = 27.5
    await frames(2)
    expect(game.heat_level == 1, "hazard stays at 1 before time threshold")
    game.elapsed = 28.02
    await frames(2)
    expect(game.heat_level == 2 and "HAZARD 2" in game.ui.goal_text.text, "hazard increases and HUD reflects it")
    game.elapsed = 200.0
    await frames(2)
    expect(game.heat_level == 5 and game.health == 100, "hazard is capped at 5 and has no direct unavoidable damage")
    game.player.position = Vector3(0, 9, 0)
    game._spawn_bot()
    var bot: Node3D = game.bots[0].body
    bot.position = Vector3(0, 9, -6)
    await frames(3)
    await mouse_gui("Scope")
    expect(game.scoped and game.aim_lock, "visible in-line enemy gives scope lock")
    var wall := StaticBody3D.new()
    wall.collision_layer = 1
    wall.collision_mask = 0
    var coll := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = Vector3(9, 5, 1)
    coll.shape = box
    wall.add_child(coll)
    game.arena.add_child(wall)
    wall.position = Vector3(0, 10.2, -2.8)
    await frames(4)
    expect(not game.aim_lock, "reticle cannot lock through opaque geometry")
    await mouse_gui("Overhead")
    game.player.rotation.y = 1.0
    await mouse_gui("Scope")
    expect(is_equal_approx(game.yaw, 1.0), "scope entry does not snap to enemy through wall")

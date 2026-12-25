extends "res://tests/run_tests.gd"
## What posing one person and one animal costs, and what the engine then does with it.
func run() -> void:
	w = main.world; p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true); main.begin(); main.title_spin = false; fresh(40); p.teleport(Vector2i(63, 68)); for i in 60: await get_tree().process_frame
	var people := w.about().filter(func(n: Npc) -> bool: return n.model != null and n.model.humanoid and n.model.sk != null)
	print("POSE %d people about" % people.size())
	var n: Npc = people[0]
	for what: Array in [["standing", false, ""], ["walking", true, ""], ["working", false, "chop"]]:
		n.model.moving = what[1]; n.model.loop_anim = what[2]
		var a := Time.get_ticks_usec(); for i in 400: n.model.t += 0.016; n.model._pose_person(0.016)
		print("POSE %-9s %.1f us" % [what[0], (Time.get_ticks_usec() - a) / 400.0])
	var a2 := Time.get_ticks_usec(); for i in 4000: n.model._step()
	print("POSE step %.2f us, bones %d" % [(Time.get_ticks_usec() - a2) / 4000.0, n.model.sk.get_bone_count()])
	get_tree().quit()

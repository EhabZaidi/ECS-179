extends SceneTree

const State = preload("res://puzzle_state.gd")
var checks := 0
var failures := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func snapshot(s) -> Array:
	return [s.inventory.duplicate(), s.fire_rewritten, s.curator_rewritten,
		s.has_archive_key, s.archive_entered, s.final_rewritten, s.escaped,
		s.captured, s.checkpoint]

func _initialize() -> void:
	var s = State.new()
	var initial := snapshot(s)
	for action in [
		func(): s.collect_card("invalid"),
		func(): s.collect_card("curator_missing"),
		func(): s.collect_card("escape_future"),
		func(): s.place_card("fire_exhibit", "fire_1987"),
		func(): s.place_card("unknown", "fire_1987"),
		func(): s.take_key(), func(): s.enter_archive(),
		func(): s.exit_museum(), func(): s.capture(), func(): s.retry()]:
		action.call()
		check(snapshot(s) == initial, "invalid initial action preserves all state")
	s.collect_card("fire_1987")
	s.collect_card("fire_1987")
	check(s.inventory.size() == 1, "collection is idempotent")
	s.place_card("curator_exhibit", "fire_1987")
	check(not s.curator_rewritten and s.inventory.size() == 1, "wrong placement retains card")
	s.place_card("fire_exhibit", "fire_1987")
	check(s.fire_rewritten and s.collector_active(), "fire opens route and activates threat")
	check(s.checkpoint == "lobby", "fire checkpoint is safe lobby")
	var after_fire := snapshot(s)
	s.place_card("fire_exhibit", "fire_1987")
	check(snapshot(s) == after_fire, "repeated rewrite has no effect")
	s.capture()
	check(s.captured, "active Collector can capture")
	var dead := snapshot(s)
	s.collect_card("curator_missing")
	s.place_card("curator_exhibit", "curator_missing")
	s.take_key()
	s.enter_archive()
	s.exit_museum()
	check(snapshot(s) == dead, "capture blocks gameplay mutations")
	s.retry()
	check(snapshot(s) == after_fire, "retry restores committed progress")
	s.collect_card("curator_missing")
	s.place_card("curator_exhibit", "curator_missing")
	check(s.curator_rewritten and s.checkpoint == "office", "office rewrite")
	check(not s.has_archive_key, "office does not grant key")
	s.enter_archive()
	check(not s.archive_entered, "archive needs key even after office opens")
	s.take_key()
	var with_key := snapshot(s)
	s.take_key()
	check(snapshot(s) == with_key, "key pickup idempotent")
	s.capture()
	s.retry()
	check(snapshot(s) == with_key, "retry retains key")
	s.enter_archive()
	check(s.archive_entered and s.checkpoint == "archive", "archive checkpoint")
	s.collect_card("escape_future")
	var before_final := snapshot(s)
	s.place_card("final_exhibit", "curator_missing")
	check(snapshot(s) == before_final, "wrong final card does not change progress")
	s.capture()
	s.retry()
	check(snapshot(s) == before_final, "retry retains escape card")
	s.place_card("final_exhibit", "escape_future")
	check(s.final_rewritten and not s.escaped, "rewrite unlocks but does not win")
	check(not s.collector_active(), "final rewrite ends threat")
	s.capture()
	check(not s.captured, "cannot capture on safe return")
	s.exit_museum()
	check(s.escaped, "exit completes run")
	var complete := snapshot(s)
	s.exit_museum()
	s.collect_card("fire_1987")
	check(snapshot(s) == complete, "completion idempotent and terminal")
	s.restart()
	check(snapshot(s) == initial, "restart resets entire run")
	# Also restart while captured, not only after winning.
	s.collect_card("fire_1987")
	s.place_card("fire_exhibit", "fire_1987")
	s.capture()
	s.restart()
	check(snapshot(s) == initial, "restart clears capture")
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://content.json"))
	check(data is Dictionary, "content parses")
	check(data["cards"].size() == 3, "three descriptions supplied")
	var ids: Array = []
	for card in data["cards"]:
		check(State.MATCHES.get(card["exhibit"]) == card["id"], "content matches logic IDs")
		check(not card["text"].is_empty(), "description has text")
		check(card["id"] not in ids, "description IDs unique")
		ids.append(card["id"])
	print("%d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)

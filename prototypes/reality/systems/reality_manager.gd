extends Node
## Projects GameState flags onto the world. Other systems listen to reality_shifted.

## Emitted once whenever a reality flag flips (true on rewrite, false on restart).
signal reality_shifted(flag: String, value: bool)

const FLAGS := ["fire_rewritten", "curator_rewritten", "final_rewritten"]
var _last := {}

func _ready() -> void:
	GameState.changed.connect(_on_state_changed)
	_snapshot()

func _on_state_changed() -> void:
	apply_all()
	for f in FLAGS:
		var now: bool = GameState.get(f)
		if now != _last.get(f, false):
			_last[f] = now
			reality_shifted.emit(f, now)

## Re-applies every variant in the current scene. Safe to call any time.
func apply_all() -> void:
	for v in get_tree().get_nodes_in_group("reality_variant"):
		if v.flag in GameState:
			v.apply(GameState.get(v.flag))
	_rebake_navigation()

func _rebake_navigation() -> void:
	# Wait one physics frame so the deferred collision changes have happened first.
	await get_tree().physics_frame
	for region in get_tree().get_nodes_in_group("reality_nav"):
		if region is NavigationRegion3D:
			region.bake_navigation_mesh()

func _snapshot() -> void:
	for f in FLAGS:
		_last[f] = GameState.get(f)

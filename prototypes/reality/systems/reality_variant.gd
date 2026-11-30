class_name RealityVariant
extends Node3D
## Shows this node (and enables its collision) only in one version of reality.

## Name of a bool variable in GameState, e.g. "fire_rewritten".
@export var flag: String = "fire_rewritten"
## true  = this is the ALTERED version (shown after the rewrite)
## false = this is the NORMAL version (shown before the rewrite)
@export var active_when: bool = true

func _ready() -> void:
	add_to_group("reality_variant")
	if not flag in GameState:
		push_warning("%s: GameState has no flag '%s'" % [name, flag])
		return
	apply(GameState.get(flag))

func apply(flag_value: bool) -> void:
	var on := flag_value == active_when
	visible = on
	_set_collision(self, on)

func _set_collision(node: Node, on: bool) -> void:
	for child in node.get_children():
		if child is CollisionShape3D:
			child.set_deferred("disabled", not on)
		_set_collision(child, on)

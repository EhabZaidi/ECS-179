extends Node
## Visual feedback only. GameState remains the source of truth.

@export var light_path: NodePath
@export var normal_color := Color(1.0, 0.92, 0.79)
@export var altered_color := Color(0.65, 0.79, 1.0)
@export var normal_energy := 1.0
@export var altered_energy := 0.65
@export var show_controls := true

var _light: Light3D
var _flash: ColorRect
var _hint: Label
var _animation: Tween

func _ready() -> void:
	if not light_path.is_empty():
		_light = get_node_or_null(light_path) as Light3D
	var layer := CanvasLayer.new()
	layer.layer = 0
	add_child(layer)
	_flash = ColorRect.new()
	_flash.color = Color(0.68, 0.83, 1.0, 0.0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_flash)
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hint = Label.new()
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_color_override("font_shadow_color", Color.BLACK)
	_hint.add_theme_constant_override("shadow_offset_x", 2)
	_hint.add_theme_constant_override("shadow_offset_y", 2)
	layer.add_child(_hint)
	_hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_hint.position.y = 60
	_hint.visible = show_controls
	RealityManager.reality_shifted.connect(_on_reality_shifted)
	GameState.changed.connect(_update_hint)
	_apply_lighting()
	_update_hint()

func _apply_lighting() -> void:
	var altered: bool = GameState.fire_rewritten and not GameState.final_rewritten
	if is_instance_valid(_light):
		_light.light_color = altered_color if altered else normal_color
		_light.light_energy = altered_energy if altered else normal_energy

func _on_reality_shifted(_flag: String, value: bool) -> void:
	_apply_lighting()
	if _animation and _animation.is_valid():
		_animation.kill()
	_flash.color.a = 0.0
	if value:
		# A soft, single fade instead of a flashing screen.
		_flash.color.a = 0.22
		_animation = create_tween()
		_animation.tween_property(_flash, "color:a", 0.0, 0.65)

func _update_hint() -> void:
	if not show_controls:
		return
	_hint.visible = not GameState.captured and not GameState.escaped and not GameState.fire_rewritten
	if GameState.inventory.is_empty():
		_hint.text = "WASD Move  |  Mouse Look  |  E Interact"
	else:
		_hint.text = "I Open inventory and select a description  |  E Use it at an exhibit"

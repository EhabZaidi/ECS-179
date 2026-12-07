class_name Player
extends CharacterBody3D

@export var walk_speed := 3.0
@export var sprint_speed := 4.5
@export var mouse_sensitivity := 0.002
@export var game_ui_path: NodePath

@onready var head: Node3D = $Head
@onready var ray: RayCast3D = $Head/Camera3D/InteractRay

var game_ui: Node
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _target: Object = null
var _state_changed := false


func _ready() -> void:
	game_ui = get_node_or_null(game_ui_path)
	if game_ui == null:
		push_warning("Player: game_ui_path is not set, prompts and feedback will not show.")
	ray.add_exception(self)
	GameState.changed.connect(_on_state_changed)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if _menu_open():
		return
	if event is InputEventMouseButton and event.pressed \
			and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		head.rotate_x(-event.relative.y * mouse_sensitivity)
		head.rotation.x = clampf(head.rotation.x, deg_to_rad(-85), deg_to_rad(85))
	elif event.is_action_pressed("interact"):
		_interact()


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta

	var input := Vector2.ZERO
	if not _menu_open():
		input = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input.x, 0, input.y)).normalized()
	var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	move_and_slide()

	_update_target()


func respawn(at: Transform3D) -> void:
	global_position = at.origin
	rotation = Vector3(0, at.basis.get_euler().y, 0)
	head.rotation = Vector3.ZERO
	velocity = Vector3.ZERO
	_target = null


func _update_target() -> void:
	var hit: Object = ray.get_collider() if ray.is_colliding() else null
	if hit != null and not hit.has_method("interact"):
		hit = null
	_target = hit
	if game_ui == null:
		return
	if _target != null and _target.has_method("get_prompt") and _target.get_prompt() != "":
		game_ui.show_interaction_prompt(_target.get_prompt())
	else:
		game_ui.hide_interaction_prompt()


func _interact() -> void:
	ray.force_raycast_update()
	_update_target()
	if _target == null or not is_instance_valid(_target):
		return
	var selected := ""
	if game_ui != null and game_ui.get_selected_card_id() != null:
		selected = game_ui.get_selected_card_id()
	_state_changed = false
	var message: String = _target.interact(selected)
	if game_ui != null and message != "":
		game_ui.show_feedback(message, _state_changed)


func _on_state_changed() -> void:
	_state_changed = true


func _menu_open() -> bool:
	return game_ui != null and game_ui.is_menu_open()

extends Node3D
## Additive art layer: no changes to the original scenes, AI or puzzle scripts.
const MODEL_DIR := "res://art_integration/"
@export var enable_wall_textures: bool = true
@export var enable_room_preview: bool = true
@export var museum_path: NodePath = NodePath("Museum")
@onready var museum: Node3D = get_node(museum_path)
var main_map: Node3D
var suit_pivot: Node3D
var collector: CharacterBody3D
var elapsed := 0.0

func _ready() -> void:
	main_map = museum.get_node_or_null("Museum/Map") as Node3D
	if not _preflight():
		return
	if enable_wall_textures:
		_style_architecture()
	# Each exhibit retains its original interaction body and script.
	# The card is a child of a RealityVariant, so restart hides it again.
	_setup_exhibit("FireExhibit", "fire_rewritten", "fire_1987", Vector3(-2.95, 0.6, -13.25), Vector3(-3.02, 0, -11.9))
	_setup_exhibit("CuratorExhibit", "curator_rewritten", "curator_missing", Vector3(3.05, 0.6, -28.45), Vector3(-3.15, 0, -25.0))
	_setup_exhibit("FinalExhibit", "final_rewritten", "escape_future", Vector3(-0.75, 0.6, -35.5), Vector3(-3.15, 0, -33.1))
	if museum.has_node("StaticArt"):
		_use_saved_furniture()
	else:
		_replace_furniture()
	_replace_key_visual()
	var pickup_names := ["FirePickup", "CuratorPickup", "EscapePickup"]
	var card_names := ["fire_1987", "curator_missing", "escape_future"]
	for i in range(pickup_names.size()):
		var pickup := museum.get_node(pickup_names[i]) as Node3D
		_hide_placeholder(pickup)
		_tex(pickup, card_names[i], Vector2(0.44, 0.29), Vector3(0, 0.025, 0), Vector3(-PI / 2.0, 0, 0))
	if not museum.has_node("StaticArt"):
		# Paintings include their own gilded borders; wall plaques are decorative only.
		_gallery_frame("lobby", "The Grand Museum", "A vision of the museum in its former glory.", Vector3(-3.88, 1.95, -3.8))
		_gallery_frame("great_fire", "City in Flames", "A city consumed by fire; its history survives in fragments.", Vector3(-3.88, 1.95, -14.5))
		_gallery_frame("curator", "The Curator", "A keeper of objects, records and forgotten histories.", Vector3(-3.88, 1.95, -26.0))
		_gallery_frame("hidden_study", "Candlelit Study", "A private study of manuscripts and sealed correspondence.", Vector3(4.48 if main_map != null else 4.38, 1.95, -26.8), 1.0)
		_gallery_frame("archive", "Scholars in the Archive", "The preservation of knowledge across generations.", Vector3(-3.88, 1.95, -34.0))
		for z in [-3.55, -0.45]:
			_add_prop_collision(_model(museum, "museum_bench", Vector3(3.55, 0, z), PI))
		_add_table("LobbyTable", Vector3(3.35, 0, -2.0))
	_add_saved_prop_collisions()
	_ensure_gallery_floor_collision()
	_add_lobby_columns()
	# Two versions of the same exhibit share a location and switch with the rewrite.
	var normal_case := _variant(museum, "FireDisplayNormal", false)
	normal_case.position = Vector3(-3.02, 0, -11.9)
	var intact := _model(normal_case, "display_case", Vector3.ZERO, PI / 2.0)
	intact.scale = Vector3(1.55, 1.65, 1.55)
	_add_prop_collision(intact, true)
	var altered_case := _variant(museum, "FireDisplayAltered", true)
	altered_case.position = normal_case.position
	var broken := _model(altered_case, "broken_into_display_case", Vector3.ZERO, PI / 2.0)
	broken.scale = intact.scale
	_add_prop_collision(broken, true)
	_glass_shards(altered_case)
	# Children were added after _ready; reapply state to their new colliders.
	normal_case.apply(GameState.fire_rewritten)
	altered_case.apply(GameState.fire_rewritten)
	# Office seating is included in the new desk model.
	var debris := _variant(museum, "BrokenPillarReveal", true)
	var pillar := _model(debris, "broken_columns", Vector3(-3.2, 0, -16.2), PI / 2.0)
	pillar.scale = Vector3(2.5, 7.5, 2.5)
	# Replace the two primitive rubble visuals, retain their original collision.
	_replace("G1_WallBreached/Rubble1", "broken_columns", Vector3(0, -0.2, 0))
	_replace("G1_WallBreached/Rubble2", "broken_columns", Vector3(0, -0.2, 0), PI)
	for rubble_path in ["G1_WallBreached/Rubble1", "G1_WallBreached/Rubble2"]:
		var rubble := museum.get_node(_source_path(rubble_path)).get_node("broken_columns") as Node3D
		rubble.scale = Vector3(0.65, 1.0, 0.65)
	collector = museum.get_node("Collector") as CharacterBody3D
	_hide_placeholder(collector)
	suit_pivot = Node3D.new()
	suit_pivot.name = "ArtSuitPivot"
	collector.add_child(suit_pivot)
	# The model's shirt front appears to face +Z; AI faces -Z.
	_model(suit_pivot, "suit", Vector3.ZERO, PI)
	print("Museum art layer loaded; Collector activates after fire rewrite.")

func _source_path(path: String) -> String:
	if main_map != null and path.begins_with("G1_WallBreached/"):
		return "Museum/Map/" + path.replace("G1_WallBreached/", "G1_FireWall_Breached/")
	return path

func _preflight() -> bool:
	var ok := true
	for asset in ["bookshelf", "broken_columns", "broken_into_display_case", "chair", "chair_desk", "description_plaque", "display_case", "exhibit_descrption_stand", "museum_bench", "pedestal", "picture_frame", "suit"]:
		var path: String = MODEL_DIR + asset + ".tscn"
		if not ResourceLoader.exists(path) or not (load(path) is PackedScene):
			push_error("Museum art missing or failed to import: " + path)
			ok = false
	for path in ["FireExhibit", "CuratorExhibit", "FinalExhibit", "FireBench", "CuratorDesk", "OfficeDesk", "ArchiveDesk", "FirePickup", "CuratorPickup", "EscapePickup", "ArchiveKey", "G1_WallBreached/Rubble1", "G1_WallBreached/Rubble2", "Collector"]:
		if not museum.has_node(_source_path(path)):
			push_error("Museum art expected source node: " + path)
			ok = false
	for texture in ["fire_1987", "curator_missing", "escape_future", "plaque"]:
		var path: String = MODEL_DIR + "textures/" + texture + ".png"
		if not ResourceLoader.exists(path) or not (load(path) is Texture2D):
			push_error("Museum art texture missing: " + path)
			ok = false
	return ok

func _setup_exhibit(path: String, flag: String, card: String, stand_at: Vector3, case_at: Vector3) -> void:
	var body := museum.get_node(path) as Node3D
	# Keep every interactive description stand beside its associated display case.
	body.position = stand_at
	_hide_placeholder(body)
	var stand := _model(body, "exhibit_descrption_stand", Vector3(0, -0.6, 0), -PI / 2.0)
	stand.scale = Vector3.ONE * 1.15
	# Measured from the exported stand's sloped top. Offset along its normal.
	var card_variant := _variant(body, "PlacedDescription", true, flag)
	_tex(card_variant, card, Vector2(0.68, 0.43), Vector3(0, 0.654, 0.007), Vector3(-1.014, 0, 0))
	# Align the interaction collision to the stand rather than to the old cube.
	var col := body.get_node("CollisionShape3D") as CollisionShape3D
	var box := BoxShape3D.new()
	box.size = Vector3(0.85, 1.65, 0.85)
	col.shape = box
	col.transform = Transform3D(Basis.IDENTITY, Vector3(0, 0.225, 0))
	if flag == "final_rewritten":
		# A generous upper target lets the player aim at the sloped plaque itself.
		# It belongs to the same Exhibit body, so the existing E interaction works.
		var plaque_target := CollisionShape3D.new()
		plaque_target.name = "PlacementTarget"
		var plaque_box := BoxShape3D.new()
		plaque_box.size = Vector3(1.05, 0.55, 1.05)
		plaque_target.shape = plaque_box
		body.add_child(plaque_target)
		plaque_target.position = Vector3(0, 0.75, 0)
	# Fire gallery already has a permanently broken display; keep only that one.
	if flag == "fire_rewritten":
		return
	var case_anchor := Node3D.new()
	case_anchor.name = path + "DisplayCase"
	museum.add_child(case_anchor)
	case_anchor.position = case_at
	var intact_model := _model(case_anchor, "display_case", Vector3.ZERO)
	intact_model.scale = Vector3(1.55, 1.65, 1.55)
	_add_prop_collision(intact_model)

func _hide_placeholder(body: Node3D) -> void:
	var old := body.get_node_or_null("MeshInstance3D") as Node3D
	if old != null:
		old.hide()

func _model(parent: Node3D, asset: String, at: Vector3, yaw: float = 0.0) -> Node3D:
	var packed := load(MODEL_DIR + asset + ".tscn") as PackedScene
	var instance := packed.instantiate() as Node3D
	instance.name = asset
	parent.add_child(instance)
	instance.position = at
	instance.rotation.y = yaw
	return instance

func _replace(path: String, asset: String, at: Vector3, yaw: float = 0.0) -> void:
	var body := museum.get_node(_source_path(path)) as Node3D
	_hide_placeholder(body)
	_model(body, asset, at, yaw)

func _variant(parent: Node3D, variant_name: String, altered: bool, flag: String = "fire_rewritten") -> Node3D:
	var variant := RealityVariant.new()
	variant.name = variant_name
	variant.flag = flag
	variant.active_when = altered
	parent.add_child(variant)
	return variant

func _process(delta: float) -> void:
	if not is_instance_valid(suit_pivot) or not collector.visible:
		return
	elapsed += delta
	var chasing: bool = collector.get("state") == 2
	var rate := 5.0 if chasing else 2.2
	suit_pivot.position.y = 0.055 + sin(elapsed * rate) * 0.045
	suit_pivot.rotation.z = sin(elapsed * rate * 0.65) * 0.035
	suit_pivot.rotation.x = lerpf(suit_pivot.rotation.x, -0.12 if chasing else 0.0, minf(delta * 5.0, 1.0))

func _tex(parent: Node3D, asset: String, size: Vector2, at: Vector3, angles: Vector3) -> void:
	var quad := QuadMesh.new()
	quad.size = size
	var mat := StandardMaterial3D.new()
	var texture_path := MODEL_DIR + "textures/" + asset + ".png"
	if asset == "gallery_fire" and ResourceLoader.exists(MODEL_DIR + "textures/Great_Fire_London.jpg"):
		texture_path = MODEL_DIR + "textures/Great_Fire_London.jpg"
	mat.albedo_texture = load(texture_path) as Texture2D
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	quad.material = mat
	var mesh := MeshInstance3D.new()
	mesh.mesh = quad
	parent.add_child(mesh)
	mesh.position = at
	mesh.rotation = angles

func _case_collision(parent: Node3D) -> void:
	var body := StaticBody3D.new()
	parent.add_child(body)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.04, 2.22, 1.04)
	col.shape = shape
	body.add_child(col)
	col.position.y = 1.11

func _glass_shards(parent: Node3D) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.58, 0.83, 0.88, 0.62)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.18
	var rng := RandomNumberGenerator.new()
	rng.seed = 1987
	for i in range(18):
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		var w := rng.randf_range(0.05, 0.18)
		surface.add_vertex(Vector3(-w, 0, -w * 0.4))
		surface.add_vertex(Vector3(w, 0, 0))
		surface.add_vertex(Vector3(0, 0.025, w))
		surface.generate_normals()
		var shard := MeshInstance3D.new()
		shard.mesh = surface.commit()
		shard.material_override = mat
		parent.add_child(shard)
		var angle := rng.randf_range(0.0, TAU)
		var radius := rng.randf_range(0.58, 0.9)
		shard.position = Vector3(cos(angle) * radius, 0.022, sin(angle) * radius)
		shard.rotation.y = rng.randf_range(0.0, TAU)


# Visual-only materials on the existing CSG architecture. No new collision.
func _wall_material(texture_name: String, tint: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = load(MODEL_DIR + "textures/" + texture_name + ".jpg") as Texture2D
	mat.albedo_color = tint
	mat.roughness = 0.95
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_scale = Vector3(0.38, 0.38, 0.38)
	mat.uv1_triplanar_sharpness = 1.0
	return mat

func _style_architecture() -> void:
	var aged := _wall_material("aged_plaster", Color(0.83, 0.79, 0.72))
	var marble := _optional_surface_material("lobby_marble.jpg", Color(0.85, 0.83, 0.79), Vector3(0.32, 0.32, 0.32))
	marble.roughness = 0.55
	var curator_wall := _theme_finish("curator_wall.jpg", "aged_plaster.jpg", Color(0.55, 0.60, 0.40))
	var study_wall := _theme_finish("study_wall.jpg", "aged_plaster.jpg", Color(0.84, 0.64, 0.42))
	var archive_wall := _theme_finish("archive_wall.jpg", "archive_concrete.jpg", Color(0.65, 0.72, 0.79))
	if main_map != null:
		for room in main_map.get_children():
			if room is CSGCombiner3D:
				room.material_override = marble if room.name == "R1_LOBBY" else aged
				match String(room.name):
					"R3_CURATOR_GALLERY": room.material_override = curator_wall
					"R4_HIDDEN_OFFICE": room.material_override = study_wall
					"R5_CENTRAL_ARCHIVE": room.material_override = archive_wall
				if room.name in ["R2_EAST_FIRE_GALLERY", "R6_SERVICE_LOOP"] and (ResourceLoader.exists(MODEL_DIR + "textures/fire_wall.jpg") or ResourceLoader.exists(MODEL_DIR + "textures/burned_wall_pattern.jpg")):
					var burned := _theme_finish("fire_wall.jpg", "burned_wall_pattern.jpg", Color(0.85, 0.82, 0.78))
					burned.uv1_scale = Vector3(0.12, 0.12, 0.12) if room.name == "R6_SERVICE_LOOP" else Vector3(0.24, 0.24, 0.24)
					burned.uv1_triplanar_sharpness = 1.0
					burned.texture_repeat = true
					if room.name == "R6_SERVICE_LOOP":
						burned.uv1_offset = Vector3(0.19, 0.28, 0.13)
					room.material_override = burned
	else:
		var shell := museum.get_node_or_null("Museum") as CSGCombiner3D
		if shell == null:
			return
		shell.material_override = aged
	# Puzzle walls are separate meshes, not part of the CSG room shells.
	# Texture both intact and breached variants without touching their visibility or collision.
	var fire_wall := aged
	if (ResourceLoader.exists(MODEL_DIR + "textures/fire_wall.jpg") or ResourceLoader.exists(MODEL_DIR + "textures/burned_wall_pattern.jpg")):
		fire_wall = _theme_finish("fire_wall.jpg", "burned_wall_pattern.jpg", Color(0.85, 0.82, 0.78))
		fire_wall.uv1_scale = Vector3(0.24, 0.24, 0.24)
	if main_map != null:
		for wall_path in ["G1_FireWall_Intact/Wall/MeshInstance3D", "G1_FireWall_Breached/WallLeft/MeshInstance3D", "G1_FireWall_Breached/WallRight/MeshInstance3D", "G1_FireWall_Breached/WallTop/MeshInstance3D"]:
			_apply_wall_finish(main_map, wall_path, curator_wall)
			var barrier := main_map.get_node_or_null(wall_path) as MeshInstance3D
			if barrier != null:
				# BoxMesh faces 0/1 are the front/back pair; use a thin two-sided visual overlay only on fire-facing +Z.
				var box_mesh := barrier.mesh as BoxMesh
				if box_mesh != null:
					var facing := QuadMesh.new()
					facing.size = Vector2(box_mesh.size.x, box_mesh.size.y)
					facing.material = fire_wall
					var face := MeshInstance3D.new()
					face.name = "FireFacingFinish"
					face.mesh = facing
					face.position.z = box_mesh.size.z / 2.0 + 0.002
					barrier.add_child(face)
		_apply_wall_finish(main_map, "G3_OfficeWall_Sealed/Wall/MeshInstance3D", curator_wall)
		# The sealed partition is shared: +X faces the hidden study.
		var office_seal := main_map.get_node_or_null("G3_OfficeWall_Sealed/Wall/MeshInstance3D") as MeshInstance3D
		_add_partition_face(office_seal, study_wall, true)
	else:
		for wall_path in ["G1_WallIntact/Wall/MeshInstance3D", "G1_WallBreached/WallLeft/MeshInstance3D", "G1_WallBreached/WallRight/MeshInstance3D", "G1_WallBreached/WallTop/MeshInstance3D"]:
			_apply_wall_finish(museum, wall_path, fire_wall)
	# The archive barrier is a separate interactive door. Its wall-like finish
	# should match the surrounding gallery while retaining its original script.
	_apply_wall_finish(museum, "ExitDoor_G4/MeshInstance3D", marble)
	_apply_wall_finish(museum, "ArchiveDoor_G2/MeshInstance3D", curator_wall)
	var archive_seal := museum.get_node_or_null("ArchiveDoor_G2/MeshInstance3D") as MeshInstance3D
	_add_partition_face(archive_seal, archive_wall, false)
	# Door artwork is mapped once per face, never tiled like the room walls.
	_door_art(museum.get_node_or_null("ExitDoor_G4/MeshInstance3D") as MeshInstance3D, "lobby", Vector3(0, 0, -1))
	_door_art(archive_seal, "curator", Vector3(0, 0, 1))
	_door_art(archive_seal, "archive", Vector3(0, 0, -1))
	if main_map != null:
		var fire_gate := main_map.get_node_or_null("G1_FireWall_Intact/Wall/MeshInstance3D") as MeshInstance3D
		_door_art(fire_gate, "fire", Vector3(0, 0, 1), 1.8, 2.5)
		_door_art(fire_gate, "curator", Vector3(0, 0, -1), 1.8, 2.5)
		var study_gate := main_map.get_node_or_null("G3_OfficeWall_Sealed/Wall/MeshInstance3D") as MeshInstance3D
		_door_art(study_gate, "curator", Vector3(-1, 0, 0))
		_door_art(study_gate, "study", Vector3(1, 0, 0))
	# Thin visual-only planes cover the existing floor without changing physics.
	_floor_surface("MainFloorArt", Vector3(0, 0.008, -19), Vector2(8.0, 38.0), "stone_floor", Color(0.92, 0.89, 0.84))
	var curator_floor := _theme_finish("curator_floor.jpg", "stone_floor.jpg", Color(0.58, 0.55, 0.49))
	curator_floor.uv1_scale = Vector3(0.65, 0.65, 0.65)
	_surface_panel("CuratorFloor", Vector3(0, 0.016, -24.8), Vector2(7.99, 9.99), curator_floor)
	var archive_floor := _theme_finish("archive_floor.jpg", "stone_floor.jpg", Color(0.78, 0.80, 0.82))
	archive_floor.uv1_scale = Vector3(0.65, 0.65, 0.65)
	_surface_panel("ArchiveFloor", Vector3(0, 0.016, -34.2), Vector2(7.99, 7.99), archive_floor)
	var study_floor := _theme_finish("study_floor.jpg", "stone_floor.jpg", Color(0.75, 0.66, 0.56))
	study_floor.uv1_triplanar = false
	study_floor.uv1_world_triplanar = false
	study_floor.roughness = 0.78
	study_floor.uv1_scale = Vector3(2.0, 2.0, 1.0)
	_surface_panel("OfficeFloorArt", Vector3(6.9, 0.016, -24.8), Vector2(5.0, 5.0), study_floor)
	# Separate visual ceiling panels hide the repeated wall projection overhead.
	if main_map != null:
		for room_data in [[Vector3(0, 3.485, -2), Vector2(8, 10)], [Vector3(0, 3.485, -13.4), Vector2(8, 12)], [Vector3(0, 3.485, -24.8), Vector2(8, 10)], [Vector3(6.9, 3.485, -24.8), Vector2(5, 5)], [Vector3(0, 3.485, -34.2), Vector2(8, 8)], [Vector3(7.15, 3.485, -10.2), Vector2(5.5, 3)], [Vector3(8.4, 3.485, -13.2), Vector2(3, 3)], [Vector3(7.15, 3.485, -16.2), Vector2(5.5, 3)]]:
			var ceiling_mat := StandardMaterial3D.new()
			ceiling_mat.albedo_color = Color(0.46, 0.43, 0.39)
			ceiling_mat.roughness = 1.0
			_surface_panel("CeilingArt", room_data[0], room_data[1], marble if room_data[0] == Vector3(0, 3.485, -2) else ceiling_mat, true)
	_surface_panel("LobbyMarble", Vector3(0, 0.015, -2), Vector2(7.98, 9.98), marble)
	var rug := _optional_surface_material("lobby_rug.jpg", Color(0.7, 0.15, 0.12), Vector3(1.6, 1.6, 1.6))
	if not museum.has_node("StaticArt"):
		_surface_panel("LobbyRedRunner", Vector3(0, 0.025, -2), Vector2(2.0, 7.5), rug)
	else:
		var runner := museum.get_node("StaticArt/Lobby/RedRug") as MeshInstance3D
		runner.material_override = rug
	var colors := {"Light_R1": Color(1.0, 0.86, 0.68), "Light_R2": Color(1.0, 0.73, 0.52), "Light_R3": Color(0.80, 0.86, 0.96), "Light_R4": Color(1.0, 0.87, 0.68), "Light_R5": Color(0.66, 0.79, 0.94)}
	for light_name in colors:
		var light_root: Node3D = main_map if main_map != null else museum
		var light := light_root.get_node_or_null(light_name) as OmniLight3D
		if light != null and not (main_map != null and light_name == "Light_R2"):
			light.light_color = colors[light_name]
			light.light_energy = 1.15


func _theme_finish(file_name: String, fallback: String, tint: Color) -> StandardMaterial3D:
	var mat := _optional_surface_material(file_name, tint, Vector3(0.24, 0.24, 0.24))
	if mat.albedo_texture == null:
		mat.albedo_texture = load(MODEL_DIR + "textures/" + fallback) as Texture2D
	return mat

# Three columns per side, clear of the central carpet and doors.
func _add_lobby_columns() -> void:
	var path := MODEL_DIR + "models/COLUMN.glb"
	if not ResourceLoader.exists(path):
		path = MODEL_DIR + "museum_room_assets/models/COLUMN.glb"
	var packed: PackedScene = null
	if ResourceLoader.exists(path):
		packed = load(path) as PackedScene
	var group := Node3D.new()
	group.name = "LobbyColumns"
	museum.add_child(group)
	var finish := _optional_surface_material("lobby_marble.jpg", Color(0.78, 0.75, 0.69), Vector3(0.4, 0.4, 0.4))
	for x in [-1.95, 1.95]:
		for z in [-5.2, -2.0, 1.2]:
			var body := StaticBody3D.new()
			group.add_child(body, true)
			body.position = Vector3(x, 0, z)
			if packed != null:
				var pivot := Node3D.new()
				body.add_child(pivot)
				pivot.add_child(packed.instantiate())
				var bounds := _mesh_bounds(pivot, pivot)
				if bounds.size.y > 0.001:
					pivot.scale = Vector3.ONE * (3.45 / bounds.size.y)
					pivot.position = -Vector3(bounds.get_center().x, bounds.position.y, bounds.get_center().z) * pivot.scale
				for child in pivot.find_children("*", "MeshInstance3D", true, false):
					(child as MeshInstance3D).material_override = finish
			else:
				# Match the uploaded model's simple shaft and square end blocks.
				var shaft := CylinderMesh.new()
				shaft.top_radius = 0.22
				shaft.bottom_radius = 0.22
				shaft.height = 3.30
				shaft.radial_segments = 12
				shaft.material = finish
				var visual := MeshInstance3D.new()
				visual.mesh = shaft
				body.add_child(visual)
				visual.position.y = 1.725
				for y in [0.0375, 3.4125]:
					var block := BoxMesh.new()
					block.size = Vector3(0.58, 0.075, 0.58)
					block.material = finish
					var cap := MeshInstance3D.new()
					cap.mesh = block
					body.add_child(cap)
					cap.position.y = y
			var collision := CollisionShape3D.new()
			var cylinder := CylinderShape3D.new()
			cylinder.radius = 0.29
			cylinder.height = 3.45
			collision.shape = cylinder
			body.add_child(collision)
			collision.position.y = 1.725

# Match the opposite face without altering the shared door or wall collision.
func _door_art(barrier: MeshInstance3D, theme: String, normal: Vector3, width_limit: float = 0.0, height_limit: float = 0.0) -> void:
	if barrier == null or not barrier.mesh is BoxMesh:
		return
	var path := MODEL_DIR + "textures/doors/" + theme + "_door.jpg"
	if not ResourceLoader.exists(path):
		return
	var texture := load(path) as Texture2D
	if texture == null:
		return
	var box := barrier.mesh as BoxMesh
	var width := box.size.z if absf(normal.x) > 0.5 else box.size.x
	var height := box.size.y
	if width_limit > 0.0:
		width = minf(width, width_limit)
	if height_limit > 0.0:
		height = minf(height, height_limit)
	var finish := StandardMaterial3D.new()
	finish.albedo_texture = texture
	finish.roughness = 0.82
	finish.texture_repeat = false
	var quad := QuadMesh.new()
	quad.size = Vector2(width, height)
	quad.material = finish
	var face := MeshInstance3D.new()
	face.name = theme.capitalize() + "DoorArt"
	face.mesh = quad
	face.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	barrier.add_child(face, true)
	face.rotation.y = atan2(normal.x, normal.z)
	var depth := box.size.x if absf(normal.x) > 0.5 else box.size.z
	face.position = normal * (depth / 2.0 + 0.006)
	face.position.y = (height - box.size.y) / 2.0

func _add_partition_face(barrier: MeshInstance3D, finish: StandardMaterial3D, east: bool) -> void:
	if barrier == null or not barrier.mesh is BoxMesh:
		return
	var box := barrier.mesh as BoxMesh
	var quad := QuadMesh.new()
	quad.size = Vector2(box.size.z if east else box.size.x, box.size.y)
	quad.material = finish
	var face := MeshInstance3D.new()
	face.name = "OppositeRoomFinish"
	face.mesh = quad
	barrier.add_child(face)
	if east:
		face.rotation.y = PI / 2.0
		face.position.x = box.size.x / 2.0 + 0.002
	else:
		face.rotation.y = PI
		face.position.z = -box.size.z / 2.0 - 0.002

func _apply_wall_finish(root: Node3D, path: String, finish: StandardMaterial3D) -> void:
	var wall_mesh := root.get_node_or_null(path) as MeshInstance3D
	if wall_mesh != null:
		wall_mesh.material_override = finish

func _optional_surface_material(file_name: String, fallback: Color, uv_scale: Vector3) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	var path := MODEL_DIR + "textures/" + file_name
	if not ResourceLoader.exists(path):
		path = MODEL_DIR + "museum_room_assets/textures/" + file_name
	mat.albedo_color = fallback
	if ResourceLoader.exists(path):
		mat.albedo_texture = load(path) as Texture2D
		mat.albedo_color = Color.WHITE
	mat.roughness = 0.95
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_scale = uv_scale
	return mat

func _surface_panel(node_name: String, at: Vector3, size: Vector2, mat: StandardMaterial3D, ceiling: bool = false) -> void:
	var plane := PlaneMesh.new()
	plane.size = size
	plane.material = mat
	var panel := MeshInstance3D.new()
	panel.name = node_name
	panel.mesh = plane
	panel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	museum.add_child(panel, true)
	panel.position = at
	if ceiling:
		panel.rotation.x = PI

func _floor_surface(node_name: String, at: Vector3, size: Vector2, texture_name: String, tint: Color) -> void:
	var plane := PlaneMesh.new()
	plane.size = size
	var mat := _wall_material(texture_name, tint)
	mat.uv1_scale = Vector3(0.85, 0.85, 0.85)
	plane.material = mat
	var floor_mesh := MeshInstance3D.new()
	floor_mesh.name = node_name
	floor_mesh.mesh = plane
	floor_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	museum.add_child(floor_mesh)
	floor_mesh.position = at

# Replace furniture meshes while keeping the original gameplay bodies and pickup scripts.
# Scene-owned furniture stays editable; only pickup alignment is calculated at runtime.
func _use_saved_furniture() -> void:
	var decor := museum.get_node("StaticArt") as Node3D
	# Keep the painting and its plaque entirely outside the office doorway.
	var study_painting := decor.get_node_or_null("HiddenOffice/Painting") as Node3D
	if study_painting != null:
		study_painting.position = Vector3(4.48, 1.95, -26.8)
		study_painting.scale = Vector3.ONE * 0.5
	for body_name in ["FireBench", "CuratorDesk", "OfficeDesk", "ArchiveDesk"]:
		var body := museum.get_node(body_name) as Node3D
		_hide_placeholder(body)
	var fire_table := decor.get_node("FireGallery/FireTable") as Node3D
	_move_pickup("FirePickup", museum.to_local(fire_table.to_global(Vector3(0, 0.78, 0))))
	var curator := museum.get_node("CuratorDesk") as Node3D
	_move_pickup("CuratorPickup", museum.to_local(curator.to_global(Vector3(0, 0.885, 0))))
	var office := museum.get_node("OfficeDesk") as Node3D
	var key := museum.get_node("ArchiveKey") as Node3D
	key.position = museum.to_local(office.to_global(Vector3(0, 0.64, 0.32)))
	var archive := museum.get_node("ArchiveDesk") as Node3D
	var archive_art := archive.get_node_or_null("ArtModel") as Node3D
	var pickup_at := archive.to_global(Vector3(0, 0.885, 0))
	if archive_art != null:
		pickup_at.x = archive_art.global_position.x
		pickup_at.z = archive_art.global_position.z
	_move_pickup("EscapePickup", museum.to_local(pickup_at))

func _replace_furniture() -> void:
	# Bench is 1.60 m long and approximately 0.72 m tall after normalization.
	_support("FireBench", "museum_bench", Vector3(3.35, 0, -12.6), Vector3.ONE, PI, Vector3(0.49, 0.72, 1.60))
	var table_at := Vector3(3.25, 0, -14.25)
	if _add_table("FireTable", table_at):
		_move_pickup("FirePickup", table_at + Vector3(0, 0.78, 0))
	else:
		_move_pickup("FirePickup", Vector3(3.35, 0.74, -12.6))
	# Keep the pedestal against the west wall, away from the central patrol lane.
	_support("CuratorDesk", "pedestal", Vector3(-3.2, 0, -22.5), Vector3(1.15, 0.72, 1.15), 0.0, Vector3(0.73, 0.864, 0.73))
	_move_pickup("CuratorPickup", Vector3(-3.2, 0.885, -22.5))
	# Desk and chair supplied as one asset; position the key over the desktop.
	_support("OfficeDesk", "chair_desk", Vector3(7.8, 0, -25), Vector3.ONE, 0.0, Vector3(2.19, 0.60, 0.67), Vector3(0, 0, 0.32))
	var key := museum.get_node("ArchiveKey") as Node3D
	key.position = Vector3(7.8, 0.64, -24.68)
	# Bookshelf is independent decoration with its own collision.
	var shelf_body := StaticBody3D.new()
	shelf_body.name = "OfficeBookshelf"
	museum.add_child(shelf_body)
	shelf_body.position = Vector3(7.55, 0, -26.98)
	_model(shelf_body, "bookshelf", Vector3.ZERO)
	var shelf_col := CollisionShape3D.new()
	var shelf_shape := BoxShape3D.new()
	shelf_shape.size = Vector3(1.66, 2.17, 0.575)
	shelf_col.shape = shelf_shape
	shelf_body.add_child(shelf_col)
	shelf_col.position.y = 1.085
	print("Office furniture loaded: ", museum.get_node("OfficeDesk/chair_desk").get_path(), " and ", shelf_body.get_path())
	# Final pickup rests on its own display pedestal, not a brown box.
	_support("ArchiveDesk", "pedestal", Vector3(3, 0, -31.5), Vector3(1.15, 0.72, 1.15), 0.0, Vector3(0.73, 0.864, 0.73))
	_move_pickup("EscapePickup", Vector3(3, 0.885, -31.5))

# Normalize the imported table to a usable footprint regardless of Blender units.
# Preserve the original ArchiveKey body, interaction and pickup state.
func _replace_key_visual() -> void:
	var key := museum.get_node("ArchiveKey") as Node3D
	var path := MODEL_DIR + "museum_room_assets/models/scene.glb"
	if not ResourceLoader.exists(path):
		push_warning("Archive key model missing: " + path)
		return
	var packed := load(path) as PackedScene
	if packed == null:
		return
	var pivot := Node3D.new()
	pivot.name = "KeyArt"
	key.add_child(pivot)
	pivot.add_child(packed.instantiate())
	var bounds := _mesh_bounds(pivot, pivot)
	var longest := maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z))
	if longest <= 0.0001:
		pivot.queue_free()
		return
	# Normalize to a readable 26 cm key and center it just above the desk.
	pivot.scale = Vector3.ONE * (0.26 / longest)
	pivot.position = Vector3(-bounds.get_center().x, -bounds.position.y, -bounds.get_center().z) * pivot.scale
	_hide_placeholder(key)

# Build simple, solid collision from the visible model at its saved transform.
# Use a separate body so interactive pickups retain their existing raycast targets.
func _add_prop_collision(prop: Node3D, include_hidden: bool = false) -> void:
	if prop == null or (not include_hidden and not prop.is_visible_in_tree()) or prop.has_node("ArtSolid"):
		return
	# Keep collision in world-sized units; imported GLBs can have extreme scales.
	var bounds := _mesh_bounds(prop, museum)
	if bounds.size.x < 0.001 or bounds.size.y < 0.001 or bounds.size.z < 0.001:
		return
	var body := StaticBody3D.new()
	body.name = "ArtSolid"
	body.collision_layer = 1
	body.collision_mask = 0
	prop.add_child(body)
	body.top_level = true
	var center := museum.to_global(bounds.get_center())
	var size := bounds.size
	if prop.name in ["display_case", "broken_into_display_case"]:
		# Explicit footprint centered on the display, not any stray exported mesh.
		size = Vector3(0.95, 1.75, 0.95)
		center = prop.global_position + Vector3(0, 0.875, 0)
	else:
		# Guard against invisible room-sized collision from malformed import bounds.
		if size.x > 3.0 or size.z > 3.0 or size.y > 3.0:
			body.queue_free()
			return
	body.global_transform = Transform3D(Basis.IDENTITY, center)
	var collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	collision.shape = box
	body.add_child(collision)

func _add_saved_prop_collisions() -> void:
	for path in ["StaticArt/Lobby/Bench1", "StaticArt/Lobby/Bench2", "full_bookshelf", "full_bookshelf2", "full_bookshelf3", "full_bookshelf4", "table", "StaticArt/HiddenOffice/Bookshelf/full_bookshelf3", "StaticArt/HiddenOffice/Bookshelf/full_bookshelf4"]:
		_add_prop_collision(museum.get_node_or_null(path) as Node3D)
	# Retain the original compact collision shapes on existing furniture bodies.
	# Do not merge imported mesh bounds into interactive or multi-prop bodies.

func _ensure_gallery_floor_collision() -> void:
	if main_map == null:
		return
	# Visual floor planes have no physics; provide a thin backup below floor level.
	for room_data in [[Vector3(0, -0.06, -24.8), Vector3(8.0, 0.12, 10.0)], [Vector3(6.9, -0.06, -24.8), Vector3(5.0, 0.12, 5.0)], [Vector3(0, -0.06, -34.2), Vector3(8.0, 0.12, 8.0)], [Vector3(0, -0.06, -19.5), Vector3(7.0, 0.12, 0.8)], [Vector3(4.2, -0.06, -24.8), Vector3(0.5, 0.12, 2.0)], [Vector3(0, -0.06, -30.0), Vector3(2.0, 0.12, 0.8)]]:
		var body := StaticBody3D.new()
		body.name = "GalleryFloorBackup"
		body.collision_layer = 1
		body.collision_mask = 0
		museum.add_child(body, true)
		body.position = room_data[0]
		var shape := BoxShape3D.new()
		shape.size = room_data[1]
		var col := CollisionShape3D.new()
		col.shape = shape
		body.add_child(col)

func _mesh_bounds(node: Node3D, relative_to: Node3D) -> AABB:
	var bounds := AABB()
	var found := false
	for child in node.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := child as MeshInstance3D
		if mesh_node.mesh == null:
			continue
		var local_box := (relative_to.global_transform.affine_inverse() * mesh_node.global_transform) * mesh_node.get_aabb()
		bounds = bounds.merge(local_box) if found else local_box
		found = true
	return bounds

func _add_table(table_name: String, at: Vector3) -> bool:
	var path := MODEL_DIR + "models/table.glb"
	if not ResourceLoader.exists(path):
		push_warning("Table model missing: " + path)
		return false
	var packed := load(path) as PackedScene
	if packed == null:
		return false
	var body := StaticBody3D.new()
	body.name = table_name
	museum.add_child(body)
	body.position = at
	var pivot := Node3D.new()
	body.add_child(pivot)
	var model := packed.instantiate() as Node3D
	pivot.add_child(model)
	var bounds := _mesh_bounds(pivot, pivot)
	if bounds.size.x <= 0.001 or bounds.size.y <= 0.001 or bounds.size.z <= 0.001:
		body.queue_free()
		return false
	var target := Vector3(0.85, 0.76, 0.85)
	pivot.scale = target / bounds.size
	pivot.position = -Vector3(bounds.get_center().x, bounds.position.y, bounds.get_center().z) * pivot.scale
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = target
	col.shape = box
	body.add_child(col)
	col.position.y = target.y / 2.0
	return true

func _support(path: String, asset: String, floor_at: Vector3, model_scale: Vector3, yaw: float, size: Vector3, offset: Vector3 = Vector3.ZERO) -> void:
	var body := museum.get_node(path) as Node3D
	body.position = floor_at
	_hide_placeholder(body)
	var model := _model(body, asset, Vector3.ZERO, yaw)
	model.scale = model_scale
	var col := body.get_node("CollisionShape3D") as CollisionShape3D
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	col.position = Vector3(0, size.y / 2.0, 0) + offset

func _move_pickup(path: String, at: Vector3) -> void:
	var body := museum.get_node(path) as Node3D
	body.position = at
	var col := body.get_node("CollisionShape3D") as CollisionShape3D
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.48, 0.12, 0.33)
	col.shape = shape
	col.position = Vector3(0, 0.055, 0)

# All artwork is decorative. The original interactions and collision paths stay intact.
func _gallery_frame(texture_name: String, heading: String, description: String, at: Vector3, width: float = 2.8) -> void:
	var texture_path := MODEL_DIR + "textures/paintings/" + texture_name + ".png"
	var texture := load(texture_path) as Texture2D
	if texture == null:
		push_warning("Painting unavailable: " + texture_path)
		return
	var height := width * float(texture.get_height()) / float(texture.get_width())
	var piece := Node3D.new()
	piece.name = texture_name + "_GalleryPiece"
	museum.add_child(piece)
	piece.position = at
	piece.rotation.y = PI / 2.0
	var canvas := QuadMesh.new()
	canvas.size = Vector2(width, height)
	var paint := StandardMaterial3D.new()
	paint.albedo_texture = texture
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	canvas.material = paint
	var artwork := MeshInstance3D.new()
	artwork.mesh = canvas
	piece.add_child(artwork)
	# Keep plaque centered below the frame, with room for two lines of text.
	var plaque_y := -height / 2.0 - 0.25
	var plate := MeshInstance3D.new()
	var plate_mesh := BoxMesh.new()
	plate_mesh.size = Vector3(width * 0.49, 0.34, 0.035)
	var plate_mat := StandardMaterial3D.new()
	plate_mat.albedo_color = Color(0.16, 0.105, 0.055)
	plate_mat.roughness = 0.85
	plate_mesh.material = plate_mat
	plate.mesh = plate_mesh
	piece.add_child(plate)
	plate.position = Vector3(0, plaque_y, 0.025)
	var title_label := Label3D.new()
	title_label.text = heading
	title_label.font_size = 48
	title_label.pixel_size = 0.0022
	title_label.modulate = Color(0.98, 0.88, 0.67)
	title_label.outline_size = 0
	piece.add_child(title_label)
	title_label.position = Vector3(0, plaque_y + 0.075, 0.05)
	var detail := Label3D.new()
	detail.text = description
	detail.font_size = 30
	detail.pixel_size = 0.0015
	detail.modulate = Color(0.92, 0.85, 0.72)
	detail.outline_size = 0
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.width = width * 0.45 / detail.pixel_size
	piece.add_child(detail)
	detail.position = Vector3(0, plaque_y - 0.055, 0.05)

# Debug-only room tour: F1-F5, no puzzle state mutation or AI changes.
func _unhandled_input(event: InputEvent) -> void:
	if not enable_room_preview or not OS.is_debug_build():
		return
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var spots: Array[Vector3] = [Vector3(0, 0.05, -3), Vector3(0, 0.05, -14), Vector3(0, 0.05, -24), Vector3(5.5, 0.05, -24), Vector3(0, 0.05, -34)]
	var i: int = event.keycode - KEY_F1
	if i < 0 or i >= spots.size():
		return
	var player := museum.get_node_or_null("Player") as CharacterBody3D
	if player != null:
		player.global_position = museum.to_global(spots[i])
		player.velocity = Vector3.ZERO
		get_viewport().set_input_as_handled()

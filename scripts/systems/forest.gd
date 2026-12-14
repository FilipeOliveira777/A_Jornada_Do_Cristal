
extends Node2D

@onready var victory_screen: CanvasLayer = $VictoryScreen


func _enter_tree() -> void:
	GameManager.reset_crystals()


func _ready() -> void:
	GameManager.victory_ready.connect(_on_victory_ready)
	$World/Player.explosion_availability_changed.connect(_on_explosion_availability_changed)
	generate_level()


func _on_victory_ready() -> void:
	victory_screen.show_victory()

func _on_explosion_availability_changed(available: bool) -> void:
	if available:
		$HUD/MagicLabel.text = "Q - EXPLOSÃO: PRONTA"
		$HUD/MagicLabel.add_theme_color_override("font_color", Color("#35CFFF"))
	else:
		$HUD/MagicLabel.text = "Q - EXPLOSÃO: RECARGA"
		$HUD/MagicLabel.add_theme_color_override("font_color", Color("#153B80"))



# ==========================================
# GERAÇÃO PROCEDURAL EQUILIBRADA (FASE COMPLETA)
# ==========================================

@export var crystal_scene: PackedScene
@export var enemy_scene: PackedScene

@export_group("Configurações da Fase")
@export var map_width: int = 110
@export var map_height: int = 84
@export var num_clearings: int = 9
@export var total_crystals: int = 9
@export var total_enemies: int = 16

@onready var ground_layer: TileMapLayer = $Ground
@onready var trees_layer: TileMapLayer = $World/Environment/trees
@onready var player: CharacterBody2D = $World/Player
@onready var crystals_container: Node2D = $World/Crystals
@onready var enemies_container: Node2D = $World/Enemies

const SOURCE_ID = 0

# COORDENADAS CORRIGIDAS DO CHÃO
const GRASS_CLEAN = Vector2i(1, 1)      # Grama verde (corrigido!)
const DIRT_CLEAN = Vector2i(0, 3)       # Terra marrom lisa para as estradas (corrigido!)

# DECORAÇÕES E OBSTÁCULOS
const STUMP = Vector2i(3, 4)            # Tronco cortado
const STUMP_AXE = Vector2i(4, 4)        # Tronco com machado
const CAMPFIRE = Vector2i(5, 4)         # Fogueira
const ROCK = Vector2i(3, 5)             # Pedra
const BUSH = Vector2i(4, 3)             # Arbusto
const SIGNPOST = Vector2i(7, 3)         # Plaquinha

var reserved_cells: Dictionary = {}
var road_cells: Dictionary = {}

func generate_level() -> void:
	if ground_layer.tile_set == null:
		return
		
	ground_layer.clear()
	trees_layer.clear()
	reserved_cells.clear()
	road_cells.clear()
	
	var half_w: int = int(map_width / 2.0)
	var half_h: int = int(map_height / 2.0)
	var border_thickness: int = 4
	
	# 1. Preenche o chão inteiro com Grama Verde
	for x in range(-half_w, half_w):
		for y in range(-half_h, half_h):
			ground_layer.set_cell(Vector2i(x, y), SOURCE_ID, GRASS_CLEAN)
	
	# 2. Cria 9 Clareiras equilibradas pelo mapa
	var centers: Array[Vector2i] = [Vector2i.ZERO]
	var radii: Array[int] = [7]
	reserve_circle(Vector2i.ZERO, 8)
	
	var attempts = 0
	while centers.size() < num_clearings and attempts < 500:
		attempts += 1
		var cx = randi_range(-half_w + border_thickness + 10, half_w - border_thickness - 10)
		var cy = randi_range(-half_h + border_thickness + 10, half_h - border_thickness - 10)
		var candidate = Vector2i(cx, cy)
		
		var too_close = false
		for c in centers:
			if candidate.distance_to(c) < 22:
				too_close = true
				break
				
		if not too_close:
			var r = 9 if centers.size() == num_clearings - 1 else randi_range(6, 7)
			centers.append(candidate)
			radii.append(r)
			reserve_circle(candidate, r + 1)
	
	# 3. Conecta todas as clareiras com estradas de terra marrom lisa
	var connected: Array[int] = [0]
	var unconnected: Array[int] = []
	for i in range(1, centers.size()):
		unconnected.append(i)
		
	while unconnected.size() > 0:
		var best_from = -1
		var best_to = -1
		var best_dist = 999999.0
		
		for u in unconnected:
			for c in connected:
				var d = centers[u].distance_to(centers[c])
				if d < best_dist:
					best_dist = d
					best_from = c
					best_to = u
					
		carve_clean_road(centers[best_from], centers[best_to])
		connected.append(best_to)
		unconnected.erase(best_to)
		
	# Cria 2 caminhos alternativos para o jogador poder dar a volta no mapa
	if centers.size() >= 6:
		carve_clean_road(centers[1], centers[4])
		carve_clean_road(centers[2], centers[-1])
	
	for road_pos in road_cells.keys():
		ground_layer.set_cell(road_pos, SOURCE_ID, DIRT_CLEAN)
	
	# 4. BORDA EXTERNA: Moldura fechada de árvores nos 4 lados do mapa
	for y in range(-half_h + 2, half_h, 2):
		for x in range(-half_w, half_w - 1, 2):
			var is_edge = (x < -half_w + border_thickness) or (x >= half_w - border_thickness - 1) \
					   or (y < -half_h + border_thickness + 2) or (y >= half_h - border_thickness)
			if is_edge:
				place_full_tree(Vector2i(x, y), randf() < 0.25)
	
	# 5. MEIO-TERMO DE ÁRVORES NO INTERIOR (Nem vazio, nem entupido: ~45% nas áreas livres)
	var tree_spots: Array[Vector2i] = []
	for y in range(-half_h + border_thickness + 4, half_h - border_thickness - 2, 3):
		for x in range(-half_w + border_thickness + 2, half_w - border_thickness - 3, 3):
			var base = Vector2i(x, y)
			if not is_area_reserved(base, 2) and randf() < 0.45:
				var jitter = Vector2i(randi_range(-1, 1), randi_range(-1, 1))
				var final_pos = base + jitter
				if not is_area_reserved(final_pos, 2) and not is_near_other_tree(final_pos, tree_spots, 3):
					place_full_tree(final_pos, randf() < 0.25)
					tree_spots.append(final_pos)
	
	# 6. ACAMPAMENTO INICIAL (Clareira 0)
	player.position = ground_layer.map_to_local(Vector2i.ZERO)
	trees_layer.set_cell(Vector2i(0, -3), SOURCE_ID, CAMPFIRE)
	trees_layer.set_cell(Vector2i(-2, -2), SOURCE_ID, STUMP_AXE)
	trees_layer.set_cell(Vector2i(2, -2), SOURCE_ID, STUMP)
	trees_layer.set_cell(Vector2i(3, 1), SOURCE_ID, SIGNPOST)
	
	# 7. POVOA AS CLAREIRAS COM CRISTAIS, INIMIGOS E DETALHES NA MEDIDA CERTA
	var blocked_tiles: Dictionary = {
		Vector2i.ZERO: true, Vector2i(0, -3): true,
		Vector2i(-2, -2): true, Vector2i(2, -2): true, Vector2i(3, 1): true
	}
	var crystal_positions: Array[Vector2i] = []
	var crystals_placed = 0
	var enemies_placed = 0
	
	for i in range(1, centers.size()):
		var c_pos = centers[i]
		var c_rad = radii[i]
		var is_final_arena = (i == centers.size() - 1)
		
		var inner_tiles: Array[Vector2i] = []
		var outer_tiles: Array[Vector2i] = []
		
		for dx in range(-c_rad + 1, c_rad):
			for dy in range(-c_rad + 1, c_rad):
				var t = c_pos + Vector2i(dx, dy)
				var dist = Vector2i(dx, dy).length()
				if dist <= c_rad - 2 and not blocked_tiles.has(t):
					inner_tiles.append(t)
				elif dist > c_rad - 2 and dist <= c_rad and not road_cells.has(t) and not blocked_tiles.has(t):
					outer_tiles.append(t)
					
		inner_tiles.shuffle()
		outer_tiles.shuffle()
		
		# Cristais sempre acessíveis no interior da clareira
		var c_count = 2 if is_final_arena else 1
		for k in range(c_count):
			if crystals_placed < total_crystals and inner_tiles.size() > 0 and crystal_scene != null:
				var tile = inner_tiles.pop_back()
				blocked_tiles[tile] = true
				crystal_positions.append(tile)
				var crystal = crystal_scene.instantiate()
				crystal.position = ground_layer.map_to_local(tile)
				crystals_container.add_child(crystal)
				crystals_placed += 1
				
		# Inimigos guardando cada área
		var e_count = 4 if is_final_arena else randi_range(1, 2)
		for k in range(e_count):
			if enemies_placed < total_enemies and inner_tiles.size() > 0 and enemy_scene != null:
				var tile = inner_tiles.pop_back()
				blocked_tiles[tile] = true
				var enemy = enemy_scene.instantiate()
				enemy.position = ground_layer.map_to_local(tile)
				enemies_container.add_child(enemy)
				enemies_placed += 1
				
		# 3 detalhes na borda da clareira (pedras, arbustos e troncos para dar vida sem travar o caminho)
		var decor_options = [ROCK, BUSH, STUMP, STUMP_AXE]
		for k in range(3):
			if outer_tiles.size() > 0:
				var tile = outer_tiles.pop_back()
				if not is_near_any_crystal(tile, crystal_positions, 3):
					blocked_tiles[tile] = true
					trees_layer.set_cell(tile, SOURCE_ID, decor_options.pick_random())

func reserve_circle(center: Vector2i, radius: int) -> void:
	for x in range(center.x - radius, center.x + radius + 1):
		for y in range(center.y - radius, center.y + radius + 1):
			var pos = Vector2i(x, y)
			if pos.distance_to(center) <= radius:
				reserved_cells[pos] = true

func carve_clean_road(from: Vector2i, to: Vector2i) -> void:
	var current = from
	while current != to:
		for dx in range(-3, 5):
			for dy in range(-3, 5):
				reserved_cells[current + Vector2i(dx, dy)] = true
				
		for rx in range(0, 2):
			for ry in range(0, 2):
				road_cells[current + Vector2i(rx, ry)] = true
				
		if current.x != to.x and (current.y == to.y or randf() < 0.5):
			current.x += 1 if to.x > current.x else -1
		elif current.y != to.y:
			current.y += 1 if to.y > current.y else -1

func is_area_reserved(base_pos: Vector2i, radius: int) -> bool:
	for dx in range(-radius, radius + 2):
		for dy in range(-radius, radius + 1):
			if reserved_cells.has(base_pos + Vector2i(dx, dy)):
				return true
	return false

func is_near_other_tree(pos: Vector2i, existing: Array[Vector2i], min_dist: float) -> bool:
	for t in existing:
		if pos.distance_to(t) < min_dist:
			return true
	return false

func is_near_any_crystal(pos: Vector2i, crystals: Array[Vector2i], min_dist: float) -> bool:
	for c in crystals:
		if pos.distance_to(c) < min_dist:
			return true
	return false

func place_full_tree(base_pos: Vector2i, orange: bool) -> void:
	var start_x = 5 if orange else 3
	trees_layer.set_cell(base_pos + Vector2i(0, 0), SOURCE_ID, Vector2i(start_x, 11))
	trees_layer.set_cell(base_pos + Vector2i(1, 0), SOURCE_ID, Vector2i(start_x + 1, 11))
	trees_layer.set_cell(base_pos + Vector2i(0, -1), SOURCE_ID, Vector2i(start_x, 10))
	trees_layer.set_cell(base_pos + Vector2i(1, -1), SOURCE_ID, Vector2i(start_x + 1, 10))
	trees_layer.set_cell(base_pos + Vector2i(0, -2), SOURCE_ID, Vector2i(start_x, 9))
	trees_layer.set_cell(base_pos + Vector2i(1, -2), SOURCE_ID, Vector2i(start_x + 1, 9))


extends Node

@onready var crystal: TextureRect = $"../CrystalSprite"
@onready var particles: GPUParticles2D = $"../MagicParticles"
@onready var victory_title: Label = $"../VictoryTitle"
@onready var overlay: ColorRect = $"../../Overlay"
@onready var victory_menu: Control = $"../../VictoryMenu"

var original_crystal_scale: Vector2


func _ready() -> void:
	original_crystal_scale = crystal.scale

	# Estado inicial da celebração
	overlay.modulate.a = 0.0

	crystal.modulate.a = 0.0
	crystal.scale = original_crystal_scale * 0.4
	crystal.pivot_offset = crystal.size / 2.0

	victory_title.modulate.a = 0.0
	victory_title.scale = Vector2(0.7, 0.7)
	victory_title.pivot_offset = victory_title.size / 2.0

	particles.emitting = false
	victory_menu.hide()



func play_victory() -> void:
	# 1. Escurece o cenário lentamente
	var tween = create_tween()
	tween.tween_property(overlay, "modulate:a", 1.0, 2.0)

	await tween.finished
	await get_tree().create_timer(0.8).timeout

	# 2. Cristal aparece lentamente
	var crystal_tween = create_tween()
	crystal_tween.set_parallel(true)

	crystal_tween.tween_property(
		crystal,
		"modulate:a",
		1.0,
		2.0
	)

	crystal_tween.tween_property(
		crystal,
		"scale",
		original_crystal_scale,
		2.0
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	particles.emitting = true

	await crystal_tween.finished
	await get_tree().create_timer(1.2).timeout

	# 3. Título aparece suavemente
	var title_tween = create_tween()
	title_tween.set_parallel(true)

	title_tween.tween_property(
		victory_title,
		"modulate:a",
		1.0,
		1.5
	)

	title_tween.tween_property(
		victory_title,
		"scale",
		Vector2.ONE,
		1.5
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	await title_tween.finished
	await get_tree().create_timer(1.5).timeout

	# 4. Painel aparece lentamente
	victory_menu.show()
	victory_menu.modulate.a = 0.0

	var menu_tween = create_tween()
	menu_tween.tween_property(
		victory_menu,
		"modulate:a",
		1.0,
		1.8
	)

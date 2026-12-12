
extends Node2D

@onready var victory_screen: CanvasLayer = $VictoryScreen


func _enter_tree() -> void:
	GameManager.reset_crystals()


func _ready() -> void:
	GameManager.victory_ready.connect(_on_victory_ready)
	$World/Player.explosion_availability_changed.connect(_on_explosion_availability_changed)


func _on_victory_ready() -> void:
	victory_screen.show_victory()

func _on_explosion_availability_changed(available: bool) -> void:
	if available:
		$HUD/MagicLabel.text = "Q - EXPLOSÃO: PRONTA"
		$HUD/MagicLabel.add_theme_color_override("font_color", Color("#35CFFF"))
	else:
		$HUD/MagicLabel.text = "Q - EXPLOSÃO: RECARGA"
		$HUD/MagicLabel.add_theme_color_override("font_color", Color("#153B80"))

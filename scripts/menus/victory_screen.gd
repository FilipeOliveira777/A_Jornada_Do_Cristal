
extends CanvasLayer

@onready var victory_animation: Node = $Celebration/VictoryAnimation

@onready var continue_button: Button = $VictoryMenu/CenterContainer/Panel/VBoxContainer/ContinueButton
@onready var restart_button: Button = $VictoryMenu/CenterContainer/Panel/VBoxContainer/RestartButton
@onready var main_menu_button: Button = $VictoryMenu/CenterContainer/Panel/VBoxContainer/MainMenuButton
@onready var quit_button: Button = $VictoryMenu/CenterContainer/Panel/VBoxContainer/QuitButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	continue_button.pressed.connect(_on_continue_pressed)
	restart_button.pressed.connect(_on_restart_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

	hide()


func show_victory() -> void:
	show()
	get_tree().paused = true
	victory_animation.play_victory()


func _on_continue_pressed() -> void:
	get_tree().paused = false
	hide()


func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/menus/mainmenu.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit()


extends CanvasLayer

@onready var victory_animation: Node = $Celebration/VictoryAnimation

@onready var continue_button: Button = $VictoryMenu/CenterContainer/Panel/VBoxContainer/ContinueButton
@onready var restart_button: Button = $VictoryMenu/CenterContainer/Panel/VBoxContainer/RestartButton
@onready var main_menu_button: Button = $VictoryMenu/CenterContainer/Panel/VBoxContainer/MainMenuButton
@onready var quit_button: Button = $VictoryMenu/CenterContainer/Panel/VBoxContainer/QuitButton

@onready var hover_sound: AudioStreamPlayer = $UIHoverSound
@onready var click_sound: AudioStreamPlayer = $UIClickSound
@onready var victory_sound: AudioStreamPlayer = $VictorySound


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	continue_button.pressed.connect(_on_continue_pressed)
	restart_button.pressed.connect(_on_restart_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

	setup_button_sounds(continue_button)
	setup_button_sounds(restart_button)
	setup_button_sounds(main_menu_button)
	setup_button_sounds(quit_button)

	hide()


func setup_button_sounds(button: Button) -> void:
	button.mouse_entered.connect(_on_button_hover)


func _on_button_hover() -> void:
	hover_sound.play()


func show_victory() -> void:
	show()
	get_tree().paused = true

	victory_sound.play()
	victory_animation.play_victory()


func _on_continue_pressed() -> void:
	click_sound.play()
	await click_sound.finished

	get_tree().paused = false
	hide()


func _on_restart_pressed() -> void:
	click_sound.play()
	await click_sound.finished

	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_main_menu_pressed() -> void:
	click_sound.play()
	await click_sound.finished

	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/menus/mainmenu.tscn")


func _on_quit_pressed() -> void:
	click_sound.play()
	await click_sound.finished
	get_tree().quit()

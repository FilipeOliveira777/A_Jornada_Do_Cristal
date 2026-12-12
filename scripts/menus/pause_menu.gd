
extends CanvasLayer

@onready var resume_button: Button = $Overlay/CenterContainer/Panel/VBoxContainer/ResumeButton
@onready var main_menu_button: Button = $Overlay/CenterContainer/Panel/VBoxContainer/MainMenuButton
@onready var quit_button: Button = $Overlay/CenterContainer/Panel/VBoxContainer/QuitButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	resume_button.pressed.connect(_on_resume_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

	hide()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not event.is_echo():
		if visible:
			close_pause()
		else:
			open_pause()

		get_viewport().set_input_as_handled()


func open_pause() -> void:
	show()
	get_tree().paused = true


func close_pause() -> void:
	get_tree().paused = false
	hide()


func _on_resume_pressed() -> void:
	close_pause()


func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/menus/mainmenu.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit()

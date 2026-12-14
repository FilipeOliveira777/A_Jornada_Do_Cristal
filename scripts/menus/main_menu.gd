
extends Control

@onready var menu_container: Control = $CenterContainer/MenuContainer_VBoxContainer

@onready var play_button: Button = $CenterContainer/MenuContainer_VBoxContainer/PlayButton
@onready var options_button: Button = $CenterContainer/MenuContainer_VBoxContainer/OptionsButton
@onready var quit_button: Button = $CenterContainer/MenuContainer_VBoxContainer/QuitButton

@onready var instructions_panel: Control = $InstructionsPanel
@onready var begin_button: Button = $InstructionsPanel/VBoxContainer/BeginButton

@onready var hover_sound: AudioStreamPlayer = $UIHoverSound
@onready var click_sound: AudioStreamPlayer = $UIClickSound


func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	options_button.pressed.connect(_on_options_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	begin_button.pressed.connect(_on_begin_pressed)

	setup_button_animation(play_button)
	setup_button_animation(options_button)
	setup_button_animation(quit_button)
	setup_button_animation(begin_button)

	instructions_panel.hide()


func setup_button_animation(button: Button) -> void:
	button.pivot_offset = button.size / 2.0

	button.mouse_entered.connect(_on_button_hover.bind(button))
	button.mouse_exited.connect(_on_button_exit.bind(button))


func _on_button_hover(button: Button) -> void:
	hover_sound.play()
	animate_button(button, Vector2(1.05, 1.05))


func _on_button_exit(button: Button) -> void:
	animate_button(button, Vector2(1.0, 1.0))


func animate_button(button: Button, target_scale: Vector2) -> void:
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(button, "scale", target_scale, 0.15)


func _on_play_pressed() -> void:
	click_sound.play()
	await click_sound.finished

	menu_container.hide()
	instructions_panel.show()


func _on_begin_pressed() -> void:
	click_sound.play()
	await click_sound.finished

	get_tree().change_scene_to_file("res://scenes/world/forest.tscn")


func _on_options_pressed() -> void:
	click_sound.play()
	await click_sound.finished

	get_tree().change_scene_to_file("res://scenes/menus/options_menu.tscn")


func _on_quit_pressed() -> void:
	click_sound.play()
	await click_sound.finished

	get_tree().quit()


extends Control

@onready var master_slider: HSlider = $CenterContainer/Panel/VBoxContainer/TabContainer/ÁUDIO/MasterRow/MasterSlider
@onready var music_slider: HSlider = $CenterContainer/Panel/VBoxContainer/TabContainer/ÁUDIO/MusicRow/MusicSlider
@onready var sfx_slider: HSlider = $CenterContainer/Panel/VBoxContainer/TabContainer/ÁUDIO/SFXRow/SFXSlider
@onready var back_button: Button = $CenterContainer/Panel/VBoxContainer/BackButton
@onready var fullscreen_check: CheckBox = $CenterContainer/Panel/VBoxContainer/TabContainer/VÍDEO/FullscreenCheck
@onready var resolution_option: OptionButton = $CenterContainer/Panel/VBoxContainer/TabContainer/VÍDEO/ResolutionRow/ResolutionOption

@onready var hover_sound: AudioStreamPlayer = $UIHoverSound
@onready var click_sound: AudioStreamPlayer = $UIClickSound

var resolutions: Array[Vector2i] = [
	Vector2i(1152, 648),
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080)
]


func _ready() -> void:
	# VOLUME GERAL
	var master_bus = AudioServer.get_bus_index("Master")
	master_slider.value = AudioServer.get_bus_volume_linear(master_bus)
	master_slider.value_changed.connect(_on_master_volume_changed)

	# MÚSICA
	var music_bus = AudioServer.get_bus_index("Music")
	music_slider.value = AudioServer.get_bus_volume_linear(music_bus)
	music_slider.value_changed.connect(_on_music_volume_changed)

	# EFEITOS SONOROS
	var sfx_bus = AudioServer.get_bus_index("SFX")
	sfx_slider.value = AudioServer.get_bus_volume_linear(sfx_bus)
	sfx_slider.value_changed.connect(_on_sfx_volume_changed)

	# BOTÃO VOLTAR
	back_button.pressed.connect(_on_back_pressed)

	# TELA CHEIA
	fullscreen_check.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)

	# RESOLUÇÕES
	resolution_option.clear()

	for resolution in resolutions:
		resolution_option.add_item("%d x %d" % [resolution.x, resolution.y])

	_update_resolution_selection()
	resolution_option.item_selected.connect(_on_resolution_selected)

	# SONS DE HOVER
	setup_button_sounds(master_slider)
	setup_button_sounds(music_slider)
	setup_button_sounds(sfx_slider)
	setup_button_sounds(back_button)
	setup_button_sounds(fullscreen_check)
	setup_button_sounds(resolution_option)


func setup_button_sounds(control: Control) -> void:
	control.mouse_entered.connect(_on_control_hover)


func _on_control_hover() -> void:
	hover_sound.play()


func _on_master_volume_changed(value: float) -> void:
	var bus_index = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_linear(bus_index, value)


func _on_music_volume_changed(value: float) -> void:
	var bus_index = AudioServer.get_bus_index("Music")
	AudioServer.set_bus_volume_linear(bus_index, value)


func _on_sfx_volume_changed(value: float) -> void:
	var bus_index = AudioServer.get_bus_index("SFX")
	AudioServer.set_bus_volume_linear(bus_index, value)


func _on_back_pressed() -> void:
	click_sound.play()
	await click_sound.finished
	get_tree().change_scene_to_file("res://scenes/menus/mainmenu.tscn")


func _on_fullscreen_toggled(enabled: bool) -> void:
	click_sound.play()

	if enabled:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

	await get_tree().process_frame
	_update_resolution_selection()


func _on_resolution_selected(index: int) -> void:
	if index < 0 or index >= resolutions.size():
		return

	click_sound.play()

	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		fullscreen_check.button_pressed = false
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

	DisplayServer.window_set_size(resolutions[index])

	await get_tree().process_frame
	_update_resolution_selection()


func _update_resolution_selection() -> void:
	var current_size = DisplayServer.window_get_size()

	for i in range(resolutions.size()):
		if resolutions[i] == current_size:
			resolution_option.select(i)
			return

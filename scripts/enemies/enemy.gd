
extends CharacterBody2D

@export var speed: float = 55.0
@export var max_health: int = 30

@export var contact_damage: int = 10
@export var contact_distance: float = 25.0
@export var damage_cooldown: float = 1.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var detection_area: Area2D = $DetectionArea
@onready var damage_sound: AudioStreamPlayer2D = $DamageSound

var current_health: int
var player: Node2D = null
var cooldown_timer: float = 0.0

var is_taking_damage: bool = false
var is_dead: bool = false


func _ready() -> void:
	current_health = max_health
	anim.play("spider_idle")

	detection_area.body_entered.connect(_on_body_entered)
	detection_area.body_exited.connect(_on_body_exited)
	anim.animation_finished.connect(_on_animation_finished)


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	cooldown_timer = maxf(0.0, cooldown_timer - delta)

	if is_taking_damage:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if not is_instance_valid(player):
		player = null
		velocity = Vector2.ZERO
		move_and_slide()

		if anim.animation != "spider_idle":
			anim.play("spider_idle")

		return

	var distance = global_position.distance_to(
		player.global_position
	)

	if distance > contact_distance:
		var direction = global_position.direction_to(
			player.global_position
		)

		velocity = direction * speed

		if anim.animation != "spider_run":
			anim.play("spider_run")
	else:
		velocity = Vector2.ZERO

		if anim.animation != "spider_idle":
			anim.play("spider_idle")

	move_and_slide()

	check_contact_damage()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player = body
		print("Jogador detectado!")


func _on_body_exited(body: Node2D) -> void:
	if body == player:
		player = null
		velocity = Vector2.ZERO


func check_contact_damage() -> void:
	if is_dead or is_taking_damage:
		return

	if not is_instance_valid(player):
		return

	var distance = global_position.distance_to(
		player.global_position
	)

	if distance <= contact_distance and cooldown_timer <= 0.0:
		if player.has_method("take_damage"):
			player.take_damage(contact_damage)
			print("Aranha causou ", contact_damage, " de dano!")

			cooldown_timer = damage_cooldown


func take_damage(amount: int) -> void:
	if is_dead:
		return

	current_health = maxi(0, current_health - amount)

	print("Vida da aranha: ", current_health)

	is_taking_damage = true
	velocity = Vector2.ZERO

	damage_sound.play()
	anim.play("spider_damage")

	if current_health <= 0:
		is_dead = true


func die() -> void:
	queue_free()


func _on_animation_finished() -> void:
	if anim.animation != "spider_damage":
		return

	if is_dead:
		die()
		return

	is_taking_damage = false

	if is_instance_valid(player):
		var distance = global_position.distance_to(
			player.global_position
		)

		if distance > contact_distance:
			anim.play("spider_run")
		else:
			anim.play("spider_idle")
	else:
		anim.play("spider_idle")

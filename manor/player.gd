extends CharacterBody2D

@export var move_speed := 200.0
@export var acceleration := 1400.0
@export var friction := 1400.0
@export var push_force := 180.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var touch_area: Area2D = $TouchArea

var attacking := false
var has_coin := false
var has_key := false


func _ready():
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.play("idle")


func _physics_process(delta):
	var input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")

	if input_vector != Vector2.ZERO:
		velocity = velocity.move_toward(input_vector * move_speed, acceleration * delta)
		rotation = input_vector.angle() + PI / 2
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)

	if not attacking:
		sprite.play("walk" if input_vector != Vector2.ZERO else "idle")

	move_and_slide()

	for i in get_slide_collision_count():
		var col := get_slide_collision(i)
		if col.get_collider() is RigidBody2D:
			col.get_collider().apply_central_impulse(-col.get_normal() * push_force)

	for body in touch_area.get_overlapping_bodies():
		if body.has_method("can_see_player"):
			if body.state == body.State.CHASE or body.can_see_player():
				get_tree().call_deferred("change_scene_to_file", "res://cutscenes/fail_cutscene.tscn")
			elif attacking:
				body.queue_free()


func _unhandled_input(event):
	if event.is_action_pressed("attack") and not attacking:
		attacking = true
		sprite.play("attack")
	elif event.is_action_pressed("interact"):
		for area in touch_area.get_overlapping_areas():
			if area.has_method("interact"):
				area.interact(self)
			elif area.get_parent() and area.get_parent().has_method("interact"):
				area.get_parent().interact(self)
		for body in touch_area.get_overlapping_bodies():
			if body.has_method("interact"):
				body.interact(self)


func _on_animation_finished():
	if sprite.animation == "attack":
		attacking = false

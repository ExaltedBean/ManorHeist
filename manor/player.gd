extends CharacterBody2D

@export var move_speed := 200.0

func _physics_process(delta):

	var input_vector = Vector2(
		Input.get_action_strength("move_right")
		- Input.get_action_strength("move_left"),

		Input.get_action_strength("move_down")
		- Input.get_action_strength("move_up")
	)

	input_vector = input_vector.normalized()

	velocity = input_vector * move_speed

	move_and_slide()

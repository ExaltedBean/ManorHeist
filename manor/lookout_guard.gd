extends CharacterBody2D

enum State {
	PATROL,
	CHASE
}

@export var look_angles: Array[float] = [180.0, 90.0, 180.0, -90.0]
@export var chase_speed := 115.0

@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D
@onready var vision_cone: Area2D = $VisionCone
@onready var vision_ray: RayCast2D = $VisionRay
@onready var look_timer: Timer = $LookTimer

var state := State.PATROL
var angle_index := 0
var player: Node2D = null
var player_in_cone := false
var home_position: Vector2


func _ready():
	home_position = global_position
	rotation_degrees = look_angles[0]
	vision_cone.body_entered.connect(_on_vision_body_entered)
	vision_cone.body_exited.connect(_on_vision_body_exited)
	look_timer.timeout.connect(_on_look_timer_timeout)


func _physics_process(_delta):
	if can_see_player():
		state = State.CHASE
	if state == State.CHASE and player != null:
		if nav_agent.target_position.distance_to(player.global_position) > 4.0:
			nav_agent.target_position = player.global_position
		var dir := global_position.direction_to(nav_agent.get_next_path_position())
		velocity = dir * chase_speed
		if dir != Vector2.ZERO:
			rotation = dir.angle() + PI / 2
		move_and_slide()
		if is_on_wall():
			var n := get_wall_normal()
			var tangent := Vector2(-n.y, n.x)
			if tangent.dot(dir) < 0.0:
				tangent = -tangent
			velocity = (n * 0.5 + tangent).normalized() * chase_speed
			move_and_slide()
		if not can_see_player() and global_position.distance_to(player.global_position) > 220.0:
			state = State.PATROL
	else:
		if global_position.distance_to(home_position) > 12.0:
			if nav_agent.target_position.distance_to(home_position) > 4.0:
				nav_agent.target_position = home_position
			var dir := global_position.direction_to(nav_agent.get_next_path_position())
			velocity = dir * 70.0
			if dir != Vector2.ZERO:
				rotation = dir.angle() + PI / 2
			move_and_slide()
		else:
			velocity = Vector2.ZERO


func can_see_player() -> bool:
	if player == null or not player_in_cone:
		return false
	vision_ray.target_position = to_local(player.global_position)
	vision_ray.force_raycast_update()
	return vision_ray.is_colliding() and vision_ray.get_collider() == player


func _on_look_timer_timeout():
	if state == State.PATROL and not look_angles.is_empty():
		angle_index = (angle_index + 1) % look_angles.size()
		rotation_degrees = look_angles[angle_index]


func _on_vision_body_entered(body):
	if body.is_in_group("player"):
		player = body
		player_in_cone = true


func _on_vision_body_exited(body):
	if body == player:
		player_in_cone = false

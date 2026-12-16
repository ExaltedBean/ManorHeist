extends CharacterBody2D

enum State {
	PATROL,
	CHASE,
	SEARCH
}

@export var patrol_points: Array[Node2D]

@export var patrol_speed := 70.0
@export var chase_speed := 100.0

@onready var nav_agent = $NavigationAgent2D
@onready var vision_cone = $VisionCone
@onready var vision_ray = $VisionRay
@onready var search_timer = $SearchTimer
@onready var chase_lost_timer = $ChaseLostTimer

var state = State.PATROL

var patrol_index := 0

var player: Node2D = null
var player_in_cone := false

var last_known_position: Vector2


func _ready():

	vision_cone.body_entered.connect(_on_vision_body_entered)
	vision_cone.body_exited.connect(_on_vision_body_exited)

	search_timer.timeout.connect(_on_search_timer_timeout)
	chase_lost_timer.timeout.connect(_on_chase_lost_timer_timeout)

	if patrol_points.size() > 0:
		nav_agent.target_position = patrol_points[0].global_position


func _physics_process(_delta):

	match state:
		State.PATROL:
			patrol()

		State.CHASE:
			chase()

		State.SEARCH:
			search()

	var move_speed := velocity.length()
	move_and_slide()
	if is_on_wall() and move_speed > 0.0:
		var n := get_wall_normal()
		var to_next := global_position.direction_to(nav_agent.get_next_path_position())
		var tangent := Vector2(-n.y, n.x)
		if tangent.dot(to_next) < 0.0:
			tangent = -tangent
		velocity = (n * 0.5 + tangent).normalized() * move_speed
		move_and_slide()


func patrol():

	if patrol_points.is_empty():
		velocity = Vector2.ZERO
		return

	var target = patrol_points[patrol_index].global_position

	set_nav_target(target)

	move_along_navigation(patrol_speed)

	if nav_agent.is_navigation_finished():

		patrol_index = (patrol_index + 1) % patrol_points.size()

	check_for_player()


func chase():

	if can_see_player():

		last_known_position = player.global_position

		if not chase_lost_timer.is_stopped():
			chase_lost_timer.stop()

		set_nav_target(player.global_position)

		move_along_navigation(chase_speed)

		var face_direction = global_position.direction_to(
			player.global_position
		)

		if face_direction != Vector2.ZERO:
			rotate_guard(face_direction)

	else:

		if chase_lost_timer.is_stopped():
			chase_lost_timer.start()

		set_nav_target(last_known_position)

		move_along_navigation(chase_speed)


func search():

	if can_see_player():

		state = State.CHASE

		last_known_position = player.global_position

		search_timer.stop()

		return

	set_nav_target(last_known_position)

	move_along_navigation(patrol_speed)

	if nav_agent.is_navigation_finished():

		velocity = Vector2.ZERO

		if search_timer.is_stopped():
			search_timer.start()


func set_nav_target(pos: Vector2):
	if nav_agent.target_position.distance_to(pos) > 4.0:
		nav_agent.target_position = pos


func move_along_navigation(speed: float):

	var next_point = nav_agent.get_next_path_position()

	var direction = global_position.direction_to(next_point)

	velocity = direction * speed

	if direction != Vector2.ZERO:
		rotate_guard(direction)


func check_for_player():

	if can_see_player():

		last_known_position = player.global_position

		state = State.CHASE


func can_see_player() -> bool:

	if player == null:
		return false

	if !player_in_cone:
		return false

	vision_ray.target_position = to_local(player.global_position)

	vision_ray.force_raycast_update()

	if vision_ray.is_colliding():

		return vision_ray.get_collider() == player

	return false


func rotate_guard(direction):

	if direction == Vector2.ZERO:
		return

	rotation = direction.angle() + PI / 2


func find_closest_patrol_point():

	if patrol_points.is_empty():
		return

	var closest_index := 0
	var closest_distance := INF

	for i in patrol_points.size():

		var distance_to_point = global_position.distance_to(
			patrol_points[i].global_position
		)

		if distance_to_point < closest_distance:

			closest_distance = distance_to_point
			closest_index = i

	patrol_index = closest_index


func begin_search():

	state = State.SEARCH

	chase_lost_timer.stop()

	nav_agent.target_position = last_known_position


func _on_vision_body_entered(body):

	if body.is_in_group("player"):

		player = body

		player_in_cone = true

		last_known_position = body.global_position


func _on_vision_body_exited(body):

	if body == player:

		player_in_cone = false


func _on_chase_lost_timer_timeout():

	begin_search()


func _on_search_timer_timeout():

	find_closest_patrol_point()

	state = State.PATROL

	if patrol_points.size() > 0:

		nav_agent.target_position = patrol_points[patrol_index].global_position

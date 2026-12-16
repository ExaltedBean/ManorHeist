extends CharacterBody2D

@export var patrol_points: Array[Node2D]
@export var move_speed := 60.0

@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D
@onready var dialogue_anchor: Node2D = $DialogueAnchor
@onready var label: Label = $DialogueAnchor/Label

var patrol_index := 0
var talking_to: Node2D = null


func _ready():
	label.visible = false
	if patrol_points.size() > 0:
		nav_agent.target_position = patrol_points[0].global_position


func _physics_process(_delta):
	dialogue_anchor.global_rotation = 0.0
	if talking_to != null and is_instance_valid(talking_to):
		if global_position.distance_to(talking_to.global_position) <= 56.0:
			velocity = Vector2.ZERO
			rotation = global_position.direction_to(talking_to.global_position).angle() + PI / 2
			return
		talking_to = null
		label.visible = false
	if patrol_points.is_empty():
		velocity = Vector2.ZERO
		return
	var target := patrol_points[patrol_index].global_position
	if nav_agent.target_position.distance_to(target) > 4.0:
		nav_agent.target_position = target
	var next_point := nav_agent.get_next_path_position()
	var direction := global_position.direction_to(next_point)
	velocity = direction * move_speed
	if direction != Vector2.ZERO:
		rotation = direction.angle() + PI / 2
	if nav_agent.is_navigation_finished():
		patrol_index = (patrol_index + 1) % patrol_points.size()
	move_and_slide()
	if is_on_wall():
		var n := get_wall_normal()
		var tangent := Vector2(-n.y, n.x)
		if tangent.dot(direction) < 0.0:
			tangent = -tangent
		velocity = (n * 0.5 + tangent).normalized() * move_speed
		move_and_slide()


func interact(player):
	talking_to = player
	velocity = Vector2.ZERO
	rotation = global_position.direction_to(player.global_position).angle() + PI / 2
	label.visible = true
	if player.has_key:
		label.text = Dialogue.MAID_HAS_KEY
	elif player.has_coin:
		player.has_coin = false
		player.has_key = true
		label.text = Dialogue.MAID_GIVE_KEY
	else:
		label.text = Dialogue.MAID_NEED_COIN

extends Area2D

@export var target_gate: Node2D
@export var on_texture: Texture2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var label: Label = $Label

var triggered := false


func interact(_player):
	if triggered:
		return
	triggered = true
	if on_texture:
		sprite.texture = on_texture
	label.text = Dialogue.SWITCH_USED
	label.visible = true
	if is_instance_valid(target_gate):
		target_gate.queue_free()

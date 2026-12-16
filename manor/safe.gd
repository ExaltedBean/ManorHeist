extends Area2D

@onready var label: Label = $Label


func interact(player):
	if player.has_key:
		get_tree().change_scene_to_file("res://cutscenes/win_cutscene.tscn")
	else:
		label.text = Dialogue.SAFE_LOCKED
		label.visible = true

extends Control

@export_enum("INTRO", "WIN", "FAIL") var dialogue_key := "INTRO"
@export_file("*.tscn") var next_scene := "res://levels/floor_1.tscn"
@export var button_text := "Continue"

@onready var dialogue_label: Label = $DialogueBox/DialogueLabel
@onready var next_button: Button = $DialogueBox/NextButton

var lines: Array = []
var index := 0


func _ready():
	lines = Dialogue.CUTSCENES.get(dialogue_key, [])
	next_button.pressed.connect(_advance)
	_show_line()


func _unhandled_input(event):
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("interact"):
		_advance()


func _show_line():
	if lines.is_empty():
		get_tree().change_scene_to_file(next_scene)
		return
	dialogue_label.text = lines[index]
	next_button.text = button_text if index >= lines.size() - 1 else "Next"


func _advance():
	index += 1
	if index >= lines.size():
		get_tree().change_scene_to_file(next_scene)
	else:
		_show_line()

class_name DrawingBoard
extends Node2D

@onready var line_base: Line2D = $Line_Base
@onready var lines_parent: Node2D = $LinesParent

@export var size: Vector2 = Vector2(540, 540)
@export var point_distance: float = 1.0

var current_line: Line2D
var listening_for_input: bool = false
var is_drawing: bool = false
var last_point: Vector2

func resize_board():
	pass

func _input(event: InputEvent) -> void:
	if listening_for_input:
		if event.is_action_pressed("touch"):
			start_line()
			add_point(event.position)
			is_drawing = true
		elif event.is_action_released("touch") && is_drawing:
			is_drawing = false
		elif event is InputEventMouseMotion && is_drawing:
			if last_point.distance_to(event.position) > point_distance:
				add_point(event.position)
		
		elif event.is_action_pressed("right_click"):
			clear_lines()

func start_line():
	var new_line = line_base.duplicate()
	lines_parent.add_child(new_line)
	current_line = new_line

func add_point(pos: Vector2):
	current_line.add_point(pos)
	last_point = pos

func clear_lines():
	for c in lines_parent.get_children():
		c.queue_free()

func _on_background_mouse_entered() -> void:
	listening_for_input = true

func _on_background_mouse_exited() -> void:
	listening_for_input = false
	if  is_drawing:
		is_drawing = false

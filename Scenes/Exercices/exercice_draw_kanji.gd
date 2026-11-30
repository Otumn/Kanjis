extends BaseExercice

@onready var viewport_answer: SubViewport = $SubViewportContainer/Viewport_Answer
@onready var label_target_kanji: Label = $SubViewportContainer/Viewport_Answer/Label_TargetKanji
@onready var container_drawing: SubViewportContainer = $VBoxContainer/MarginContainer/Container_Drawing
@onready var viewport_drawing: SubViewport = $VBoxContainer/MarginContainer/Container_Drawing/Viewport_Drawing
@onready var drawing_board: DrawingBoard = $VBoxContainer/MarginContainer/Container_Drawing/Viewport_Drawing/DrawingBoard

func setup_exercice():
	await RenderingServer.frame_post_draw
	var test = viewport_answer.get_texture().get_image()
	test.save_png("res://answer.png")
	super.setup_exercice()

func _on_btn_validate_button_down() -> void:
	await RenderingServer.frame_post_draw
	var result = viewport_drawing.get_texture().get_image()
	result.resize(128, 128)
	result.save_png("res://submitted.png")
	analyse()
	fail_exercice()

func analyse() -> float:
	#TODO : try to pass these as arguments somehow? the loading doesn't work
	var answer:Image = load("res://answer.png").get_image()
	var submit:Image = load("res://answer.png").get_image()
	
	var a: Color = Color.BLACK
	var s: Color = Color.BLACK
	var score:float = 0.0
	#16384
	for x in 128:
		for y in 128:
			a = answer.get_pixel(x, y)
			s = submit.get_pixel(x, y)
			score += (1.0 + a.r) / (1.0 + s.r)
	
	score /= 16384
	return score

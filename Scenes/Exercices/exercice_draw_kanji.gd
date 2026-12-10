extends BaseExercice

@onready var viewport_answer: SubViewport = $SubViewportContainer/Viewport_Answer
@onready var label_translation: Label = $VBoxContainer/Label_Translation
@onready var label_target_kanji: Label = $SubViewportContainer/Viewport_Answer/Label_TargetKanji
@onready var container_drawing: SubViewportContainer = $VBoxContainer/MarginContainer/Container_Drawing
@onready var viewport_drawing: SubViewport = $VBoxContainer/MarginContainer/Container_Drawing/Viewport_Drawing
@onready var drawing_board: DrawingBoard = $VBoxContainer/MarginContainer/Container_Drawing/Viewport_Drawing/DrawingBoard
@onready var texture_result_success: TextureRect = $ResultsParent/SuccessParent/Texture_ResultSuccess
@onready var texture_result_failure: TextureRect = $ResultsParent/FailureParent/Texture_ResultFailure
@onready var label_clue: Label = $VBoxContainer/Label_Clue

@export var correct_color:Color = Color.GREEN
@export var missed_color:Color = Color.BLUE
@export var wrong_color:Color = Color.RED

func setup_exercice():
	select_tested_card()
	var card = SaveLogic.data.elements[tested_card]
	label_target_kanji.text = card.base_writing
	label_translation.text = card.translation
	label_clue.text = card.get_sorted_clue()
	await RenderingServer.frame_post_draw
	var test = viewport_answer.get_texture().get_image()
	test.save_png("res://answer.png")
	super.setup_exercice()

func _on_btn_validate_button_down() -> void:
	await RenderingServer.frame_post_draw
	var result = viewport_drawing.get_texture().get_image()
	result.resize(128, 128)
	result.save_png("res://submitted.png")
	var score:float = analyse()
	print("Drawing score : " + str(score))
	if score > 0.98:
		validate_exercice()
	else :
		fail_exercice()
	drawing_board.clear_lines()

func _on_btn_clear_button_down() -> void:
	drawing_board.clear_lines()

func analyse() -> float:
	var answer:Image = Image.new()
	answer.load("res://answer.png")
	var submit:Image = Image.new()
	submit.load("res://submitted.png")
	
	var a: Color = Color.BLACK
	var s: Color = Color.BLACK
	var score:float = 0.0
	var comparator:Image = Image.create(128, 128, false, Image.FORMAT_RGB8)
	
	#16384
	for x in 128:
		for y in 128:
			a = answer.get_pixel(x, y)
			s = submit.get_pixel(x, y)
			score += (1.0 + a.r) / (1.0 + s.r)
			if (1.0 + a.r) == (1.0 + s.r): #right
				if a.r > 0 :
					comparator.set_pixel(x, y, Color.WHITE)
				else:
					comparator.set_pixel(x, y, correct_color)
			elif (1.0 + a.r) > (1.0 + s.r): #wrong
				comparator.set_pixel(x, y, wrong_color)
			elif (1.0 + a.r) < (1.0 + s.r): #missed
				comparator.set_pixel(x, y, missed_color)
	var text:Texture = ImageTexture.create_from_image(comparator)
	texture_result_success.texture = text
	texture_result_failure.texture = text
	score /= 16384
	return score

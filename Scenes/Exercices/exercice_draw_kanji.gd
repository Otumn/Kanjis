extends BaseExercice

@onready var viewport_answer: SubViewport = $SubViewportContainer/Viewport_Answer
@onready var label_target_kanji: Label = $SubViewportContainer/Viewport_Answer/Label_TargetKanji
@onready var texture_answer: TextureRect = $VBoxContainer/MarginContainer/Texture_Answer
@onready var container_drawing: SubViewportContainer = $VBoxContainer/MarginContainer/Container_Drawing
@onready var viewport_drawing: SubViewport = $VBoxContainer/MarginContainer/Container_Drawing/Viewport_Drawing

func setup_exercice():
	await RenderingServer.frame_post_draw
	texture_answer.texture = viewport_answer.get_texture()
	var test = texture_answer.texture.get_image()
	test.save_png("res://answer.png")
	super.setup_exercice()

func _on_btn_validate_button_down() -> void:
	await RenderingServer.frame_post_draw
	var result = viewport_drawing.get_texture().get_image()
	result.resize(128, 128)
	result.save_png("res://result.png")
	fail_exercice()

func _on_color_rect_mouse_entered() -> void:
	pass

func _on_color_rect_mouse_exited() -> void:
	pass

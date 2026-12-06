extends BaseMenu

@onready var exercices_parent: Control = $VBoxContainer/Container/ScrollContainer/MarginContainer/Content/ExercicesParent
@onready var error_parent: VBoxContainer = $VBoxContainer/Container/ScrollContainer/MarginContainer/ErrorParent

var exercices : Array[BaseExercice]
var current_exercice : BaseExercice

func _ready() -> void:
	for c in exercices_parent.get_children():
		c = c as BaseExercice
		exercices.append(c)
		c.visible = false
	super._ready()

func menu_selected():
	display_new_exercice()

func menu_deselected():
	disconnect_exo()

func display_new_exercice():
	error_parent.visible = false
	var possible_exercices: Array[BaseExercice] = []
	for e in exercices:
		#if SaveLogic.data.exercice_memory.has(e.exercice_name):
			#continue
		if !e.used:
			continue
		match e.type:
			BaseExercice.ExerciceType.WORD_AND_KANJI:
				if SaveLogic.data.get_total_number_cards() < 6 : 
					continue 
			BaseExercice.ExerciceType.WORD_ONLY:
				if SaveLogic.data.get_total_number_words() < 6 : 
					continue
			BaseExercice.ExerciceType.KANJI_ONLY:
				if SaveLogic.data.get_total_number_kanji() < 6 : 
					continue
		possible_exercices.append(e)
	
	if possible_exercices.is_empty():
		error_parent.visible = true
		return
	
	current_exercice = possible_exercices.pick_random()
	
	current_exercice.on_exercice_success.connect(_on_exo_success)
	current_exercice.on_exercice_fail.connect(_on_exo_failure)
	current_exercice.setup_exercice()
	current_exercice.visible = true

func _on_exo_success():
	disconnect_exo()
	display_new_exercice()

func _on_exo_failure():
	disconnect_exo()
	display_new_exercice()

func disconnect_exo():
	if current_exercice == null:
		return
	SaveLogic.add_exercice(current_exercice.exercice_name)
	SaveLogic.save_data()
	current_exercice.on_exercice_success.disconnect(_on_exo_success)
	current_exercice.on_exercice_fail.disconnect(_on_exo_failure)
	current_exercice.visible = false
	current_exercice = null

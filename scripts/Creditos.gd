extends Control

signal minijuego_completado

var _phase: int = 0
var _branch_name: String = ""

@onready var credits_text: Label = $CreditsText
@onready var cliffhanger_text: Label = $CliffhangerText
@onready var continue_btn: TextureButton = $ContinueBtn
@onready var continue_lbl: Label = $ContinueBtn/Lbl_Continuar

func _ready() -> void:
	continue_btn.visible = false
	cliffhanger_text.visible = false
	var gs = get_node_or_null("/root/GameState")
	var branch = "exponer"
	if gs:
		for b in ["exponer", "negociar", "encubrir"]:
			if gs.narrative_flags.get("branch_" + b, false):
				branch = b
				break
	match branch:
		"exponer": _branch_name = "EXPONER — El abuelo vuelve a casa"
		"negociar": _branch_name = "NEGOCIAR — Libertad con deuda moral"
		_: _branch_name = "ENCUBRIR — El abuelo, chivo expiatorio"
	credits_text.text = "— CRÉDITOS —\n\nRama: " + _branch_name + "\n\nDiseño y programación\n[TU NOMBRE]\n\nArte pixel art\n[ARTISTA]\n\nMúsica y sonido\n[MÚSICO]\n\nFuentes\nMonogram Extended Italic — CC0\nPress Start 2P — SIL OFL\n\nAgradecimientos\nA Puerto Libro y sus habitantes\n\nGracias por jugar"
	_phase = 0

func _on_continue_pressed() -> void:
	if _phase == 0:
		credits_text.visible = false
		cliffhanger_text.visible = true
		continue_lbl.text = "Continuar →"
		_phase = 1
	elif _phase == 1:
		_complete()

func _complete() -> void:
	var gs = get_node_or_null("/root/GameState")
	if gs:
		gs.reset_to_defaults()
	emit_signal("minijuego_completado")
	get_tree().change_scene_to_file("res://scenes/Menu/MainMenu.tscn")

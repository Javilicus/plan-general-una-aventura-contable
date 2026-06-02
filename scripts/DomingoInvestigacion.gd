extends Control

signal minijuego_completado

const NarrativeData = preload("res://scripts/SabadoNarrativeData.gd")

var _sunday_data: Dictionary = {}
var _current_page: int = 0
var _pages: Array = []
var _is_completing: bool = false
var _correct_answer: int = -1
var _has_puzzle: bool = false

@onready var doc_text: RichTextLabel = $PaperPanel/DocText
@onready var continue_btn: TextureButton = $PaperPanel/ContinueBtn
@onready var continue_lbl: Label = $PaperPanel/ContinueBtn/Lbl_Continuas
@onready var title_label: Label = $PaperPanel/DocTitle
@onready var back_btn: TextureButton = $PaperPanel/BackBtn
@onready var feedback_label: Label = $PaperPanel/FeedbackLabel
@onready var choices_container: VBoxContainer = $PaperPanel/ChoicesContainer
@onready var keyword_btn: TextureButton = $PaperPanel/KeywordBtn
@onready var keyword_lbl: Label = $PaperPanel/KeywordBtn/Lbl_Keyword

var _option_buttons: Array = []

func _ready() -> void:
	var tm = get_node_or_null("/root/TimeManager")
	var week = tm.week_number() if tm != null else 1
	if week == 12:
		_complete_event()
		return
	_sunday_data = NarrativeData.get_sunday_data(week)
	_pages = _sunday_data.get("pages", [])
	if _pages.is_empty():
		_complete_event()
		return
	keyword_btn.visible = false
	continue_btn.visible = true
	choices_container.visible = false
	feedback_label.visible = false
	_current_page = 0
	_show_page(0)

func _show_page(index: int) -> void:
	if index >= _pages.size():
		_show_puzzle()
		return
	var page = _pages[index]
	title_label.text = _sunday_data.get("title", "Informe semanal")
	doc_text.text = page.get("text", "")
	continue_lbl.text = "Continuar →"
	continue_btn.visible = true
	choices_container.visible = false
	feedback_label.visible = false
	if back_btn:
		back_btn.visible = (index > 0)

func _on_continue_pressed() -> void:
	if _is_completing:
		return
	if continue_lbl.text == "Finalizar →":
		_complete_event()
		return
	_current_page += 1
	if _current_page >= _pages.size():
		if _sunday_data.has("options"):
			_show_puzzle()
		else:
			_show_keyword()
	else:
		_show_page(_current_page)

func _show_keyword() -> void:
	continue_btn.visible = false
	choices_container.visible = false
	feedback_label.visible = false
	keyword_btn.visible = true
	if back_btn:
		back_btn.visible = false
	var kw = _sunday_data.get("keyword", "")
	keyword_lbl.text = kw

func _on_keyword_pressed() -> void:
	if _is_completing:
		return
	keyword_btn.visible = false
	var resolution = _sunday_data.get("resolution", "")
	title_label.text = "Descubrimiento"
	doc_text.text = resolution
	continue_btn.visible = true
	continue_lbl.text = "Finalizar →"
	if back_btn:
		back_btn.visible = false

func _show_puzzle() -> void:
	continue_btn.visible = false
	keyword_btn.visible = false
	feedback_label.visible = false
	choices_container.visible = true
	if back_btn:
		back_btn.visible = false
	_clear_options()
	var options = _sunday_data.get("options", [])
	_correct_answer = _sunday_data.get("correct_index", 0)
	for i in range(options.size()):
		var btn = TextureButton.new()
		btn.custom_minimum_size = Vector2(260, 48)
		btn.size_flags_horizontal = SIZE_SHRINK_CENTER
		var lbl = Label.new()
		lbl.text = options[i]
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 14)
		btn.add_child(lbl)
		choices_container.add_child(btn)
		_option_buttons.append(btn)
		var idx = i
		btn.pressed.connect(_on_option_pressed.bind(idx))

func _clear_options() -> void:
	for btn in _option_buttons:
		if is_instance_valid(btn):
			btn.queue_free()
	_option_buttons.clear()

func _on_option_pressed(index: int) -> void:
	if _is_completing:
		return
	if index == _correct_answer:
		_clear_options()
		choices_container.visible = false
		feedback_label.visible = false
		var resolution = _sunday_data.get("resolution", "")
		title_label.text = "Descubrimiento"
		doc_text.text = resolution
		continue_btn.visible = true
		continue_lbl.text = "Finalizar →"
		if back_btn:
			back_btn.visible = false
	else:
		feedback_label.text = "No encaja. Relee con atención."
		feedback_label.visible = true
		if back_btn:
			back_btn.visible = true
			back_btn.disconnect("pressed", Callable(self, "_on_back_from_puzzle"))
			back_btn.pressed.connect(_on_back_from_puzzle)

func _on_back_from_puzzle() -> void:
	_clear_options()
	choices_container.visible = false
	feedback_label.visible = false
	_current_page = max(0, _pages.size() - 1)
	_show_page(_current_page)

func _on_back_pressed() -> void:
	if _is_completing or _current_page <= 0:
		return
	_current_page -= 1
	_show_page(_current_page)

func _complete_event() -> void:
	if _is_completing:
		return
	_is_completing = true
	var tm = get_node_or_null("/root/TimeManager")
	var gs = get_node_or_null("/root/GameState")
	if tm and gs:
		var week = tm.week_number()
		gs.investigation_flags["week_" + str(week)] = true
		if gs.has_method("_save_global"):
			gs._save_global()
	emit_signal("minijuego_completado")

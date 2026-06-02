extends "res://scripts/MinigameBase.gd"

signal minijuego_finalizado()

# RecepcionFactura: recibe facturas desde FacturaManager y las muestra en botones.
# Godot 4.6 — tipado explícito y llamadas seguras.

@export var debug: bool = true

@onready var btn_numero: TextureButton = $ContenedorUI/CamposVBox/Campo_Numero/TextureButton as TextureButton
@onready var btn_fecha: TextureButton = $ContenedorUI/CamposVBox/Campo_Fecha/TextureButton as TextureButton
@onready var btn_proveedor: TextureButton = $ContenedorUI/CamposVBox/Campo_Proveedor/TextureButton as TextureButton
@onready var btn_cliente: TextureButton = $ContenedorUI/CamposVBox/Campo_Cliente/TextureButton as TextureButton
@onready var btn_descripcion: TextureButton = $ContenedorUI/CamposVBox/Campo_Descripcion/TextureButton as TextureButton
@onready var btn_base: TextureButton = $ContenedorUI/CamposVBox/Campo_Base/TextureButton as TextureButton
@onready var btn_iva: TextureButton = $ContenedorUI/CamposVBox/Campo_TipoIVA/TextureButton as TextureButton
@onready var btn_total: TextureButton = $ContenedorUI/CamposVBox/Campo_Total/TextureButton as TextureButton
@onready var btn_validar: TextureButton = $ContenedorUI/Btn_Validar as TextureButton
@onready var btn_descartar: TextureButton = $ContenedorUI/Btn_Saltar as TextureButton
@onready var lbl_resumen: RichTextLabel = $ContenedorUI/PanelDetalleFactura/Lbl_ResumenFactura as RichTextLabel

var factura_manager: Node = null
var current_factura: Dictionary = {}
var selected_errors: Array = []

# Contadores y UI de feedback
var count_correct: int = 0
var count_incorrect: int = 0
var count_omitted: int = 0
var processed_count: int = 0
var max_invoices: int = 20  # máximo de facturas a procesar
@export var button_fixed_height: int = 20  # altura fija en píxeles para evitar expansión vertical
var lbl_count_correct: Label = null
var lbl_count_incorrect: Label = null
var lbl_count_omitted: Label = null
var lbl_count_remaining: Label = null
var progress_bar: ProgressBar = null
var lbl_progress_text: Label = null
var lbl_correct_omit: Label = null

# Mapa de campo -> botón (se inicializa en _ready)
var field_button_map: Dictionary = {}
# Guardar posiciones/tamaños originales para restaurar y evitar solapamientos
var button_orig: Dictionary = {}

# Nuevos maps para filas (HBoxContainer), nombres y valores
var field_row_map: Dictionary = {}
var field_name_labels: Dictionary = {}
var field_value_labels: Dictionary = {}
var _row_orig: Dictionary = {}

# Nombres completos de campo para los labels
const FIELD_NAMES: Dictionary = {
	"numero": "Número",
	"fecha": "Fecha",
	"proveedor": "Proveedor",
	"cliente": "Cliente",
	"descripcion": "Descripción",
	"base": "Base",
	"iva": "IVA",
	"total": "Total",
}

@export var label_width_min: int = 48
@export var label_width_ratio: float = 0.25
@export var row_spacing: int = 4

# Botón siguiente (aparece tras completar 20 facturas)
var btn_next: Button = null
var next_minijuego_path: String = "res://scenes/Minijuegos/Balance.tscn"
var session_done: bool = false  # true cuando se han procesado max_invoices facturas, bloqueando UI
var _session_initialized: bool = false  # true tras fijar max_invoices una vez

# ProductoSelector
var producto_selector_container: HBoxContainer = null
var producto_selector_visible: bool = false

# Compilación de facturas procesadas para el siguiente minijuego
var processed_facturas: Array = []  # array de Dict con {tipo, importe, concepto}

# Hint system
var _active_hint_overlays: Array = []
var _active_hint_tweens: Array = []

func _update_feedback(msg: String, color: Color) -> void:
	if lbl_resumen != null:
		lbl_resumen.text = msg
		lbl_resumen.modulate = color

func _ready() -> void:
	# Localizar FacturaManager en /root
	factura_manager = get_node_or_null("/root/FacturaManager")
	if factura_manager == null:
		push_error("[RecepcionFactura] No se encontró FacturaManager en /root/FacturaManager")
	else:
		if debug:
			print("[RecepcionFactura] FacturaManager localizado")

	# Conectar botones de campos para toggle de selección (con comprobaciones y debug)
	for pair in [[btn_numero, "numero"], [btn_fecha, "fecha"], [btn_proveedor, "proveedor"], [btn_cliente, "cliente"], [btn_descripcion, "descripcion"], [btn_base, "base"], [btn_iva, "iva"], [btn_total, "total"]]:
		var btn = pair[0]
		var key = pair[1]
		if btn != null:
			var c: Callable = Callable(self, "_on_field_pressed").bind(key, btn)
			btn.connect("pressed", c)
			if debug:
				print("[RecepcionFactura] Conectado botón de campo:", key, "->", btn.get_name())
		else:
			push_warning("[RecepcionFactura] Falta nodo de UI para campo: %s" % key)

	# Conectar acciones
	if btn_descartar != null:
		btn_descartar.connect("pressed", Callable(self, "discard_current_invoice"))
		if debug:
			print("[RecepcionFactura] Botón descartar conectado ->", btn_descartar.get_name())
	else:
		push_warning("[RecepcionFactura] Falta Btn_Saltar (descartar)")
	if btn_validar != null:
		btn_validar.connect("pressed", Callable(self, "validate_current_invoice"))
		if debug:
			print("[RecepcionFactura] Botón validar conectado ->", btn_validar.get_name())
	else:
		push_warning("[RecepcionFactura] Falta Btn_Validar (validar)")

	# Asegurar que ContenedorUI no absorba eventos del ratón (permitir recibir clicks en botones)
	if $ContenedorUI != null:
		# Permitir que los eventos pasen a los hijos
		$ContenedorUI.mouse_filter = Control.MOUSE_FILTER_PASS
		# Dar focus al primer campo para que la navegación por teclado funcione
		if btn_numero and btn_numero is TextureButton:
			btn_numero.grab_focus()
		# Asegurar botones con MOUSE_FILTER_STOP (por defecto) para que capturen clics correctamente
		for b in [btn_numero, btn_fecha, btn_proveedor, btn_cliente, btn_descripcion, btn_base, btn_iva, btn_total, btn_validar, btn_descartar]:
			if b:
				b.mouse_filter = Control.MOUSE_FILTER_STOP
				b.disabled = false

	# Preparar contadores UI y asignar mapa de botones
	# asociar claves de campo a sus botones para feedback visual
	field_button_map = {
		"numero": btn_numero,
		"fecha": btn_fecha,
		"proveedor": btn_proveedor,
		"cliente": btn_cliente,
		"descripcion": btn_descripcion,
		"base": btn_base,
		"iva": btn_iva,
		"total": btn_total,
	}

	# Inicializar maps de filas (HBoxContainer), labels de nombre y de valor
	var _row_names = ["Numero", "Fecha", "Proveedor", "Cliente", "Descripcion", "Base", "TipoIVA", "Total"]
	var _keys = ["numero", "fecha", "proveedor", "cliente", "descripcion", "base", "iva", "total"]
	for i in range(_keys.size()):
		var key = _keys[i]
		var row = $ContenedorUI/CamposVBox.get_node("Campo_" + _row_names[i]) as HBoxContainer
		if row == null:
			continue
		field_row_map[key] = row
		field_name_labels[key] = row.get_node("Lbl_Nombre") as Label
		field_value_labels[key] = row.get_node("TextureButton/Lbl_Valor") as Label

		# Asignar abreviatura al label de nombre
		if FIELD_NAMES.has(key):
			field_name_labels[key].text = FIELD_NAMES[key]

	# Guardar posiciones y tamaños originales de las filas (HBoxContainer)
	_row_orig = {}
	for key in _keys:
		var row = field_row_map.get(key)
		if row == null:
			continue
		var pos := Vector2(row.position.x, row.position.y)
		var sz := Vector2(row.size.x if row.size.x > 0 else 500.0, row.size.y if row.size.y > 0 else 45.0)
		_row_orig[key] = {"pos": pos, "size": sz}
	# Compatibilidad con código legacy que usa button_orig
	button_orig = _row_orig.duplicate()

	var cvb := $ContenedorUI/CamposVBox
	if cvb:
		cvb.add_theme_constant_override("separation", row_spacing)

	_ensure_counters_ui()
	_ensure_producto_selector()
	_ensure_next_button()
	_update_counters_ui()
	# restaurar layout inicial para evitar que botones se muevan verticalmente
	_restore_all_button_layouts()
	# Aplicar fuentes: Monogram a toda la UI, luego Press Start 2P en títulos (sobrescribe)
	_apply_monogram_to_labels(self)
	_apply_button_bgs(self)
	_apply_panel_bgs(self)
	_apply_title_font($ContenedorUI/Lbl_Puntos, 14)
	if debug:
		print("[RecepcionFactura] _ready() completado — esperando set_factura() desde GameState")
	# Fallback con retardo de 2 frames para evitar race condition con
	# call_deferred("set_factura", ...) de GameState.start_minigame().
	# En Godot el orden es: timers → process_frame → deferred.
	# Si usáramos await timer(0.05), el timer podía dispararse ANTES de que
	# process_frame permitiera a GameState deferir set_factura, consumiendo
	# una factura extra del pipeline que luego era sobrescrita por el deferred.
	call_deferred("_delayed_fallback")

	# Habilitar detección de input sin procesar para diagnóstico de control debajo del ratón
	set_process_unhandled_input(true)


func _delayed_fallback() -> void:
	# Esperar 2 frames para que cualquier deferred set_factura de GameState se ejecute
	await get_tree().process_frame
	await get_tree().process_frame
	if current_factura.size() == 0:
		if factura_manager != null:
			if debug:
				print("[RecepcionFactura] No se recibió factura vía payload — solicitando al manager (fallback)")
			if not _session_initialized:
				_session_initialized = true
				var pipeline_count := 0
				if factura_manager.has_method("get_pending_count_for_mj"):
					pipeline_count = factura_manager.get_pending_count_for_mj("RecepcionFactura")
				max_invoices = max(1, pipeline_count)
				if debug:
					print("[RecepcionFactura] max_invoices fijado en: %d (fallback)" % max_invoices)
			request_next_invoice()


# API pública: llamada por FacturaManager.abrir_minijuego_escena(scene_path, factura)
func set_factura(factura: Dictionary) -> void:
	if factura == null:
		push_warning("[RecepcionFactura] set_factura recibió factura nula")
		return
	
	# Inicializar max_invoices UNA VEZ: factura actual + pipeline restante
	if not _session_initialized:
		_session_initialized = true
		var pipeline_count := 0
		if factura_manager != null and factura_manager.has_method("get_pending_count_for_mj"):
			pipeline_count = factura_manager.get_pending_count_for_mj("RecepcionFactura")
		max_invoices = max(1, pipeline_count + 1)  # +1 por esta factura
		if debug:
			print("[RecepcionFactura] max_invoices fijado en: %d (pipeline:%d + actual:1)" % [max_invoices, pipeline_count])

	if debug:
		print("[RecepcionFactura] set_factura llamado con:", factura.keys())
	
	current_factura = factura.duplicate(true)
	selected_errors.clear()
	_clear_selected_styles()
	_clear_all_hints()

	# Verificar y asegurar producto_id
	var pid = str(current_factura.get("producto_id", "")).strip_edges()
	if pid == "":
		var conc = str(current_factura.get("concepto", current_factura.get("descripcion", "")))
		if factura_manager != null and factura_manager.has_method("inferir_producto"):
			pid = factura_manager.inferir_producto(conc)
		if pid != "":
			current_factura["producto_id"] = pid
			current_factura["producto_asignado_por"] = "inferencia"
			current_factura["estado_producto"] = "asignado"
			if debug:
				print("[RecepcionFactura] Producto inferido:", pid)
		elif not current_factura.has("concepto") or str(current_factura.get("concepto", "")).strip_edges() == "":
			# Factura vieja sin concepto ni producto: asignar default "saco" para no bloquear
			current_factura["producto_id"] = "saco"
			current_factura["producto_asignado_por"] = "fallback_incierto"
			current_factura["estado_producto"] = "asignado"
			if debug:
				print("[RecepcionFactura] Factura sin concepto — producto default: saco")
		else:
			current_factura["estado_producto"] = "pendiente_producto"
			if debug:
				print("[RecepcionFactura] Producto pendiente — mostrando selector")
	elif not current_factura.has("estado_producto") or str(current_factura.get("estado_producto", "")).strip_edges() == "":
		current_factura["estado_producto"] = "asignado"
	
	# Al recibir nueva factura, asegurarse botones activos (si la sesión no ha acabado)
	if not session_done:
		for b in [btn_numero, btn_fecha, btn_proveedor, btn_cliente, btn_descripcion, btn_base, btn_iva, btn_total]:
			if b:
				b.disabled = false
		if btn_validar:
			btn_validar.disabled = false
		if btn_descartar:
			btn_descartar.disabled = false
	
	if btn_next and btn_next is Button:
		btn_next.disabled = false
	
	_restore_all_button_layouts()
	if debug:
		print("[RecepcionFactura] Recibida factura:", current_factura.get("numero", "—"), "errores esperados:", current_factura.get("errores", []))
	
	_update_ui()
	if debug:
		var errores = current_factura.get("errores", [])
		print("[RecepcionFactura][HINTS] Errores a hintear:", errores, "total:", errores.size())
	_apply_hints()

func request_next_invoice() -> void:
	if session_done or processed_count >= max_invoices:
		session_done = true
		_show_next_button_if_done()
		if debug:
			print("[RecepcionFactura] Session finished — no pedir más facturas")
		return

	if factura_manager == null:
		if debug:
			print("[RecepcionFactura] FacturaManager no disponible para pedir factura")
		return
	if debug:
		print("[RecepcionFactura] Pidiendo siguiente factura al manager... (%d/%d)" % [processed_count, max_invoices])
	var inv: Dictionary = {}
	if factura_manager != null and factura_manager.has_method("get_next_pending_invoice"):
		inv = factura_manager.get_next_pending_invoice()
	if typeof(inv) == TYPE_DICTIONARY and inv.size() > 0:
		if debug:
			print("[RecepcionFactura] Factura recibida id:", inv.get("id", "—"), "fallos_aplicados:", inv.get("fallos_aplicados", 0))
		set_factura(inv)
	else:
		if debug:
			print("[RecepcionFactura] No hay factura recibida al pedir siguiente")
		# Mostrar mensaje al jugador y deshabilitar la UI: no hay más facturas hoy
		lbl_resumen.clear()
		lbl_resumen.add_text("No hay más facturas hoy. Duerme para generar nuevas.")
		# Deshabilitar botones para evitar acciones
		_disable_game_buttons()
		return

func _on_field_pressed(field_key: String, btn) -> void:
	if debug:
		print("[RecepcionFactura] Toggle field:", field_key, "btn:", btn.get_name())
	if field_key in selected_errors:
		selected_errors.erase(field_key)
		btn.modulate = Color(1, 1, 1)
		if debug:
			print("[RecepcionFactura] Deseleccionado:", field_key)
	else:
		selected_errors.append(field_key)
		btn.modulate = Color(0.75, 1.0, 0.75)
		if debug:
			print("[RecepcionFactura] Seleccionado:", field_key)
	if debug:
		print("[RecepcionFactura] Selected errors now:", selected_errors)

func discard_current_invoice() -> void:
	if current_factura.size() == 0:
		if debug:
			print("[RecepcionFactura] No hay factura activa para descartar")
		return
	if producto_selector_visible:
		_update_feedback("Asigna un producto antes de descartar.", Color(0.8, 0, 0))
		return
	var prev_id = current_factura.get("id", "—")
	var prev_estado = current_factura.get("estado", "—")
	current_factura["estado"] = "descartada"
	current_factura["errores_detectados"] = selected_errors.duplicate()
	if debug:
		print("[RecepcionFactura] Descartando factura:", prev_id, "prev_estado:", prev_estado, "errores_detectados:", current_factura["errores_detectados"])
	
	# Compilar factura: extraer solo tipo, importe, concepto
	_compile_factura_for_next_minigame()
	if factura_manager != null and factura_manager.has_method("advance_through_pipeline"):
		factura_manager.advance_through_pipeline(current_factura, "RecepcionFactura")
	_clear_all_hints()
	
	# aumentar contador de omitidas
	count_omitted += 1
	
	# Mostrar mensaje breve y pasar a la siguiente factura
	lbl_resumen.clear()
	lbl_resumen.add_text("Factura descartada.\nErrores detectados: %s" % [str(current_factura.get("errores_detectados", []))])
	if debug:
		print("[RecepcionFactura] Factura marcada como descartada")
	
	# Aumentar contador de procesadas y mostrar botón siguiente si corresponde
	processed_count += 1
	# asegurar que no exceda el máximo
	if processed_count > max_invoices:
		processed_count = max_invoices
	
	_show_next_button_if_done()
	# Actualizar UI tras incrementar processed_count (evita que se quede en N-1/N)
	_update_counters_ui()
	
	# Flash rojo por descarte
	_flash_panel(Color(0.8, 0, 0, 0.3), 0.5)
	# Fade out antes de la pausa
	_fade_out_factura(0.3)
	await get_tree().create_timer(0.5).timeout
	
	# Solicitar siguiente factura localmente al manager (workflow local)
	request_next_invoice()
	# Fade in con la nueva factura
	_fade_in_factura(0.3)

func validate_current_invoice() -> void:
	if current_factura.size() == 0:
		if debug:
			print("[RecepcionFactura] No hay factura activa para validar")
		return
	# Bloquear validación si el producto está pendiente
	if str(current_factura.get("estado_producto", "")) == "pendiente_producto":
		_update_feedback("Debes asignar un producto antes de validar.", Color(0.8, 0, 0))
		return
	# Guardar las detecciones del jugador
	current_factura["errores_detectados"] = selected_errors.duplicate()
	var expected: Array = current_factura.get("errores", []) as Array
	# comparar como sets
	if debug:
		print("[RecepcionFactura] Validando factura:", current_factura.get("id", "—"))
		print("[RecepcionFactura] Esperados:", expected, "Detectados:", selected_errors)
	var ok: bool = true
	# comprobar campo a campo
	var fields: Array = ["numero", "fecha", "proveedor", "cliente", "descripcion", "base", "iva", "total"]
	for f in fields:
		var actual_err: bool = (f in expected)
		var player_marked: bool = (f in selected_errors)
		if actual_err != player_marked:
			ok = false
	# resultado global
	if ok:
		current_factura["resultado"] = "correcta"
		count_correct += 1
		if debug:
			print("[RecepcionFactura] Resultado: CORRECTO")
	else:
		current_factura["resultado"] = "incorrecta"
		count_incorrect += 1
		if debug:
			print("[RecepcionFactura] Resultado: INCORRECTO")
	current_factura["estado"] = "validada"
	
	# Registrar intento en FacturaManager
	if factura_manager != null and factura_manager.has_method("registrar_intento"):
		factura_manager.registrar_intento(current_factura.get("id", ""), "RecepcionFactura", ok)
	
	# Compilar factura: extraer solo tipo, importe, concepto
	_compile_factura_for_next_minigame()
	if factura_manager != null and factura_manager.has_method("advance_through_pipeline"):
		factura_manager.advance_through_pipeline(current_factura, "RecepcionFactura")
	_clear_all_hints()
	
	# Mostrar feedback por campo
	_show_field_feedback(expected, selected_errors)
	if debug:
		print("[RecepcionFactura] Factura validada (resultado):", current_factura.get("resultado"))
	
	# Aumentar contador de procesadas y mostrar botón siguiente si corresponde
	processed_count += 1
	# asegurar que no exceda el máximo
	if processed_count > max_invoices:
		processed_count = max_invoices
	
	_show_next_button_if_done()
	# Actualizar UI tras incrementar processed_count (evita que se quede en N-1/N)
	_update_counters_ui()
	
	# Flash según resultado
	if current_factura.get("resultado") == "correcta":
		_flash_panel(Color(0, 0.8, 0, 0.3), 0.5)
	else:
		_flash_panel(Color(0.8, 0, 0, 0.3), 0.5)
	# Fade out antes de la pausa
	_fade_out_factura(0.3)
	await get_tree().create_timer(0.5).timeout
	
	# Ir a la siguiente
	request_next_invoice()
	# Fade in con la nueva factura
	_fade_in_factura(0.3)

func _clear_selected_styles() -> void:
	for b in [btn_numero, btn_fecha, btn_proveedor, btn_cliente, btn_descripcion, btn_base, btn_iva, btn_total]:
		if b:
			b.modulate = Color(1, 1, 1)

func _ensure_counters_ui() -> void:
	# Buscar o crear contenedor VBox para progreso en esquina superior izquierda
	var contenedor: Node = $ContenedorUI.get_node_or_null("ProgressPanel")
	if contenedor == null:
		contenedor = VBoxContainer.new()
		contenedor.name = "ProgressPanel"
		contenedor.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		contenedor.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		$ContenedorUI.add_child(contenedor)
		contenedor.anchor_left = 0.0
		contenedor.anchor_top = 0.0
		contenedor.anchor_right = 0.0
		contenedor.anchor_bottom = 0.0
		contenedor.offset_left = 8
		contenedor.offset_top = 8

	if contenedor.get_child_count() == 0:
		# Barra de progreso
		progress_bar = ProgressBar.new()
		progress_bar.name = "ProgressBar"
		progress_bar.custom_minimum_size = Vector2(200, 20)
		progress_bar.max_value = max_invoices
		progress_bar.value = processed_count
		contenedor.add_child(progress_bar)

		# Texto de progreso "Progreso: X / Y"
		lbl_progress_text = Label.new()
		lbl_progress_text.name = "LblProgressText"
		lbl_progress_text.text = "Progreso: 0 / %d" % max_invoices
		lbl_progress_text.add_theme_font_size_override("font_size", 14)
		contenedor.add_child(lbl_progress_text)

		# Correctas / Omitidas
		lbl_correct_omit = Label.new()
		lbl_correct_omit.name = "LblCorrectOmit"
		lbl_correct_omit.text = "Correctas: 0  |  Omitidas: 0"
		lbl_correct_omit.add_theme_font_size_override("font_size", 13)
		lbl_correct_omit.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
		contenedor.add_child(lbl_correct_omit)

		# Asegurar z-index
		if typeof(contenedor.set_z_index) == TYPE_NIL:
			contenedor.z_index = 100
		else:
			contenedor.set_z_index(100)
	else:
		progress_bar = contenedor.get_node_or_null("ProgressBar") as ProgressBar
		lbl_progress_text = contenedor.get_node_or_null("LblProgressText") as Label
		lbl_correct_omit = contenedor.get_node_or_null("LblCorrectOmit") as Label

func _update_counters_ui() -> void:
	var remaining: int = max_invoices - processed_count
	if remaining < 0:
		remaining = 0
	if session_done:
		remaining = 0

	if progress_bar:
		progress_bar.max_value = max_invoices
		progress_bar.value = processed_count
	if lbl_progress_text:
		lbl_progress_text.text = "Progreso: %d / %d" % [processed_count, max_invoices]
	if lbl_correct_omit:
		lbl_correct_omit.text = "Correctas: %d  |  Omitidas: %d  |  Pendientes: %d" % [count_correct, count_omitted, remaining]

func _ensure_producto_selector() -> void:
	var contenedor: Node = $ContenedorUI.get_node_or_null("ProductoSelector")
	if contenedor == null:
		producto_selector_container = HBoxContainer.new()
		producto_selector_container.name = "ProductoSelector"
		producto_selector_container.visible = false
		producto_selector_container.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		$ContenedorUI.add_child(producto_selector_container)

		var label = Label.new()
		label.text = "Producto: "
		label.add_theme_color_override("font_color", Color(1, 0.65, 0))
		producto_selector_container.add_child(label)

		var productos = ["saco", "caja", "botella", "paquetes", "pale", "bobina"]
		for pid in productos:
			var btn = Button.new()
			btn.name = "BtnProd_" + pid
			btn.text = pid.capitalize()
			btn.custom_minimum_size = Vector2(90, 36)
			btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			btn.connect("pressed", Callable(self, "_on_producto_selector_pressed").bind(pid))
			producto_selector_container.add_child(btn)
		producto_selector_container.move_to_front()
	else:
		producto_selector_container = contenedor as HBoxContainer
		for child in producto_selector_container.get_children():
			if (child is TextureButton or child is Button) and child.name.begins_with("BtnProd_"):
				var pid = child.name.trim_prefix("BtnProd_")
				if child.is_connected("pressed", Callable(self, "_on_producto_selector_pressed")) == false:
					child.connect("pressed", Callable(self, "_on_producto_selector_pressed").bind(pid))

func _on_producto_selector_pressed(producto: String) -> void:
	if current_factura.is_empty():
		return
	current_factura["producto_id"] = producto
	current_factura["producto_asignado_por"] = "recepcion_manual"
	current_factura["estado_producto"] = "asignado"
	producto_selector_visible = false
	if producto_selector_container != null:
		producto_selector_container.visible = false
	if btn_validar != null:
		btn_validar.disabled = false
	if btn_descartar != null:
		btn_descartar.disabled = false
	_update_feedback("Producto asignado manualmente: %s" % producto.capitalize(), Color(0, 0.6, 0))
	if debug:
		print("[RecepcionFactura] Producto asignado manualmente:", producto)

func _show_producto_selector() -> void:
	producto_selector_visible = true
	if producto_selector_container != null:
		producto_selector_container.visible = true
		producto_selector_container.move_to_front()
	if btn_validar != null:
		btn_validar.disabled = true
	if btn_descartar != null:
		btn_descartar.disabled = true
	_update_feedback("Selecciona un producto para esta factura.", Color(1, 0.65, 0))

func _show_field_feedback(expected: Array, selected: Array) -> void:
	# Construir texto plano con resultado por campo
	var fields: Array = ["numero", "fecha", "proveedor", "cliente", "descripcion", "base", "iva", "total"]
	var feedback_plain: String = "Feedback por campo:\n"
	for f in fields:
		var actual_err: bool = (f in expected)
		var player_marked: bool = (f in selected)
		if actual_err == player_marked:
			# acierto en ese campo
			feedback_plain += "✅ %s\n" % f
		else:
			# fallo en ese campo
			feedback_plain += "❌ %s (esperado: %s, marcado: %s)\n" % [f, str(actual_err), str(player_marked)]
	# añadir al resumen para que el jugador lo vea (texto plano)
	lbl_resumen.add_text("\n" + feedback_plain)
	# aplicar feedback visual en los botones
	_apply_visual_feedback(expected, selected)
	# actualizar contadores visuales
	_update_counters_ui()

func _ensure_next_button() -> void:
	var btn = $ContenedorUI.get_node_or_null("BotonSiguiente")
	if btn == null:
		btn_next = Button.new()
		btn_next.name = "BotonSiguiente"
		btn_next.size_flags_horizontal = Control.SIZE_SHRINK_END
		btn_next.size_flags_vertical = Control.SIZE_SHRINK_END
		$ContenedorUI.add_child(btn_next)
		btn_next.connect("pressed", Callable(self, "_on_next_pressed"))
		_setup_next_button(btn_next)
		btn_next.visible = true
	else:
		btn_next = btn as Button
		btn_next.disabled = false
		btn_next.visible = true
		if btn_next.is_connected("pressed", Callable(self, "_on_next_pressed")) == false:
			btn_next.connect("pressed", Callable(self, "_on_next_pressed"))
		_setup_next_button(btn_next)

func _show_next_button_if_done() -> void:
	if processed_count >= max_invoices:
		session_done = true
		# Deshabilitar botones de campos y acciones al terminar
		_disable_game_buttons()
		if debug:
			print("[RecepcionFactura] Ya completadas %d facturas, deshabilitando UI" % max_invoices)

func _on_next_pressed() -> void:
	_clear_all_hints()
	# Si hay factura actual sin procesar, compilarla como corregida
	if current_factura.size() > 0 and current_factura.get("estado", "") == "":
		current_factura["estado"] = "validada"
		current_factura["resultado"] = "correcta"
		_compile_factura_for_next_minigame()
		if factura_manager != null and factura_manager.has_method("advance_through_pipeline"):
			factura_manager.advance_through_pipeline(current_factura, "RecepcionFactura")

	# Drenar pipeline restante: avanzar todas las facturas que queden en por_validar
	# y compilarlas como saltadas para que pasen al siguiente minijuego.
	if factura_manager != null and factura_manager.has_method("consume_next_pending_invoice"):
		var extra = factura_manager.consume_next_pending_invoice()
		while typeof(extra) == TYPE_DICTIONARY and extra.size() > 0:
			if factura_manager.has_method("registrar_skip"):
				factura_manager.registrar_skip(extra.get("id", ""), "RecepcionFactura")
			extra["estado"] = "saltada"
			extra["resultado"] = "correcta"
			_compile_invoice_as(extra, "correcta")
			if factura_manager.has_method("advance_through_pipeline"):
				factura_manager.advance_through_pipeline(extra, "RecepcionFactura")
			extra = factura_manager.consume_next_pending_invoice()

	if debug:
		print("[RecepcionFactura] Botón siguiente pulsado: emitiendo minijuego_completado con %d facturas compiladas" % processed_facturas.size())
		print("[RecepcionFactura] Facturas compiladas:", processed_facturas)
	
	# Almacenar en GameState ANTES de emitir la señal
	var game_state: Node = get_node_or_null("/root/GameState")
	if game_state and game_state.has_method("set_minigame_result"):
		game_state.call("set_minigame_result", {
			"processed_facturas": processed_facturas,
			"stats": {
				"correct": count_correct,
				"incorrect": count_incorrect,
				"omitted": count_omitted,
				"total": processed_facturas.size()
			}
		})
		if debug:
			print("[RecepcionFactura] Datos enviados a GameState")
	else:
		push_warning("[RecepcionFactura] No se pudo acceder a GameState para almacenar resultados")
	
	# Emitir señal de finalización sin parámetros (compatible con GameState)
	emit_signal("minijuego_finalizado")
	
	# GameState se encargará de lanzar el siguiente minijuego (Balance.tscn)
	return

func _disable_game_buttons() -> void:
	for b in [btn_numero, btn_fecha, btn_proveedor, btn_cliente, btn_descripcion, btn_base, btn_iva, btn_total]:
		if b:
			b.disabled = true
	if btn_validar:
		btn_validar.disabled = true
	if btn_descartar:
		btn_descartar.disabled = true
	if btn_next and btn_next is Button:
		btn_next.disabled = false
		btn_next.visible = true
	_clear_selected_styles()

func _restore_all_button_layouts() -> void:
	if typeof(_row_orig) != TYPE_DICTIONARY:
		return
	var campos_vbox = $ContenedorUI/CamposVBox
	var row_w: float = 500.0
	if campos_vbox and is_instance_valid(campos_vbox) and campos_vbox.size.x > 0:
		row_w = campos_vbox.size.x
	for key in _row_orig.keys():
		var row = field_row_map.get(key, null)
		if row and is_instance_valid(row):
			row.custom_minimum_size = Vector2(row_w, float(button_fixed_height))
			var lbl = field_name_labels.get(key)
			if lbl and is_instance_valid(lbl):
				var label_w = maxi(int(row_w * label_width_ratio), label_width_min)
				lbl.custom_minimum_size.x = label_w
				lbl.size_flags_vertical |= Control.SIZE_FILL

		var btn = field_button_map.get(key, null)
		if btn and is_instance_valid(btn):
			btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER

func _apply_visual_feedback(expected: Array, selected: Array) -> void:
	var fields: Array = ["numero", "fecha", "proveedor", "cliente", "descripcion", "base", "iva", "total"]
	for f in fields:
		var actual_err: bool = (f in expected)
		var player_marked: bool = (f in selected)
		var btn = field_button_map.get(f, null)
		if btn and is_instance_valid(btn):
			if actual_err == player_marked:
				btn.modulate = Color(0, 0.8, 0)
			else:
				btn.modulate = Color(0.8, 0, 0)


func _apply_font_size_for_label(label: Label, btn: TextureButton) -> void:
	if not label or not is_instance_valid(label):
		return
	var f = _get_font("monogram")
	if f:
		label.add_theme_font_override("font", f)
	label.add_theme_font_size_override("font_size", 12)


func _set_value_text(key: String, text: String) -> void:
	var label = field_value_labels.get(key)
	if label and is_instance_valid(label):
		label.text = text


func _update_ui() -> void:
	var num_val: String = str(current_factura.get("numero", "")).strip_edges()
	_set_value_text("numero", "(vacío)" if num_val == "" else num_val)
	var fecha_val: String = str(current_factura.get("fecha", "")).strip_edges()
	_set_value_text("fecha", "(vacío)" if fecha_val == "" else fecha_val)
	var prov_val: String = str(current_factura.get("proveedor", "")).strip_edges()
	_set_value_text("proveedor", "(vacío)" if prov_val == "" else prov_val)
	var cli_val: String = str(current_factura.get("cliente", "")).strip_edges()
	_set_value_text("cliente", "(vacío)" if cli_val == "" else cli_val)
	var desc_val: String = str(current_factura.get("descripcion", "")).strip_edges()
	_set_value_text("descripcion", "(vacío)" if desc_val == "" else desc_val)
	var base_raw = current_factura.get("base", null)
	var base_text: String = "(vacío)"
	if base_raw != null and str(base_raw).strip_edges() != "":
		if typeof(base_raw) == TYPE_FLOAT or typeof(base_raw) == TYPE_INT:
			base_text = "%0.2f €" % [float(base_raw)]
		else:
			var parsed_base: float = 0.0
			parsed_base = float(str(base_raw))
			base_text = "%0.2f €" % [parsed_base]
	_set_value_text("base", base_text)
	var iva_raw = current_factura.get("iva", null)
	var iva_text: String = "(vacío)"
	if iva_raw != null and str(iva_raw).strip_edges() != "":
		iva_text = "%d%%" % [str(iva_raw).to_int()]
	_set_value_text("iva", iva_text)
	var total_raw = current_factura.get("total", null)
	var total_text: String = "(vacío)"
	if total_raw != null and str(total_raw).strip_edges() != "":
		if typeof(total_raw) == TYPE_FLOAT or typeof(total_raw) == TYPE_INT:
			total_text = "%0.2f €" % [float(total_raw)]
		else:
			var parsed_total: float = 0.0
			parsed_total = float(str(total_raw))
			total_text = "%0.2f €" % [parsed_total]
	_set_value_text("total", total_text)

	var resumen: String = ""
	resumen += "ID: %s\n" % [str(current_factura.get("id", "—"))]
	resumen += "Número: %s\n" % [str(current_factura.get("numero", "—"))]
	resumen += "Fecha: %s\n" % [str(current_factura.get("fecha", "—"))]
	resumen += "Proveedor: %s\n" % [str(current_factura.get("proveedor", "—"))]
	resumen += "Cliente: %s\n" % [str(current_factura.get("cliente", "—"))]
	var npc_id = str(current_factura.get("npc_id", ""))
	if npc_id != "" and npc_id != "gestoria":
		if factura_manager != null and factura_manager.has_method("_get_npc_theme"):
			var theme = factura_manager._get_npc_theme(npc_id)
			resumen += "Negocio: %s\n" % theme.get("business", npc_id)
	resumen += "Base: %s\n" % [base_text]
	resumen += "IVA: %s\n" % [iva_text]
	resumen += "Total: %s\n" % [total_text]

	if debug:
		resumen += "Errores esperados: %s\n" % [str(current_factura.get("errores", []))]

	lbl_resumen.bbcode_enabled = false
	lbl_resumen.clear()
	lbl_resumen.add_text(resumen)
	for key in field_value_labels:
		var label = field_value_labels.get(key)
		var btn = field_button_map.get(key)
		if label and is_instance_valid(label) and btn and is_instance_valid(btn):
			_apply_font_size_for_label(label, btn)
	if debug:
		print("[RecepcionFactura] UI actualizada para factura:", current_factura.get("id", "—"))
		# Debug: imprimir estado de botones
		for b in [btn_numero, btn_fecha, btn_proveedor, btn_cliente, btn_descripcion, btn_base, btn_iva, btn_total, btn_validar, btn_descartar]:
			if b:
				print("[RecepcionFactura][BTN_STATE]", b.get_name(), "visible:", b.visible, "disabled:", b.disabled, "mouse_filter:", b.mouse_filter)
		# Debug: ContenedorUI properties
		var cont: Control = $ContenedorUI
		if cont:
			print("[RecepcionFactura][CONT_STATE] visible:", cont.visible, "mouse_filter:", cont.mouse_filter, "rect_size:", cont.get("rect_size"))

	# Mostrar ProductoSelector si el producto está pendiente
	var estado_prod = str(current_factura.get("estado_producto", ""))
	if estado_prod == "pendiente_producto":
		_show_producto_selector()
	else:
		producto_selector_visible = false
		if producto_selector_container != null:
			producto_selector_container.visible = false
		if btn_validar != null:
			btn_validar.disabled = false
		if btn_descartar != null:
			btn_descartar.disabled = false

	# actualizar contadores visibles
	_update_counters_ui()

func _unhandled_input(event: InputEvent) -> void:
	# Diagnóstico: detectar qué control recibe el click
	if event is InputEventMouseButton and event.pressed:
		var pos: Vector2 = event.position
		# En Godot 4, usar get_viewport().get_mouse_focus() en lugar de gui_pick
		var picked: Control = get_viewport().gui_get_focus_owner() as Control
		var picked_class = picked.get_class() if picked else "nulo"
		var s = "[RecepcionFactura][DIAG] Click en %s -> focus control: %s clase: %s" % [str(pos), str(picked), str(picked_class)]
		print(s)

func _fade_out_factura(duration: float = 0.3) -> void:
	var panel = $ContenedorUI/PanelDetalleFactura
	if panel == null:
		return
	var tween = create_tween()
	tween.tween_property(panel, "modulate:a", 0.0, duration)

func _fade_in_factura(duration: float = 0.3) -> void:
	var panel = $ContenedorUI/PanelDetalleFactura
	if panel == null:
		return
	var tween = create_tween()
	tween.tween_property(panel, "modulate:a", 1.0, duration)

func _flash_panel(color: Color, duration: float = 0.5) -> void:
	var panel = $ContenedorUI/PanelDetalleFactura
	if panel == null:
		return
	var orig = panel.modulate
	panel.modulate = color
	var tween = create_tween()
	tween.tween_property(panel, "modulate", orig, duration)

func _compile_invoice_as(invoice: Dictionary, resultado: String) -> void:
	var compiled: Dictionary = invoice.duplicate(true)

	# Restaurar valores originales siempre (resolución interna de errores)
	for campo in compiled.get("errores", []):
		var orig_key = "original_" + str(campo)
		if compiled.has(orig_key):
			compiled[campo] = compiled[orig_key]
			compiled.erase(orig_key)

	compiled["estado_validacion"] = "válida"
	compiled["resultado"] = resultado

	processed_facturas.append(compiled)

	if debug:
		print("[RecepcionFactura] Factura compilada (completa):", compiled.keys())
		print("[RecepcionFactura] Total compiladas: %d" % processed_facturas.size())

func _compile_factura_for_next_minigame() -> void:
	_compile_invoice_as(current_factura, current_factura.get("resultado", "pendiente"))

# ═══ Hint System ═════════════════════════════════════════════════════════════
# Brillo pulsante dorado sobre los campos que contienen errores.

func _clear_all_hints() -> void:
	for t in _active_hint_tweens:
		if is_instance_valid(t):
			t.kill()
	_active_hint_tweens.clear()

	for n in _active_hint_overlays:
		if is_instance_valid(n):
			if n.get_parent():
				n.get_parent().remove_child(n)
			n.queue_free()
	_active_hint_overlays.clear()

func _apply_hints() -> void:
	var errores = current_factura.get("errores", [])
	for field_key in errores:
		var btn = field_button_map.get(field_key)
		if not btn or not is_instance_valid(btn):
			continue
		_hint_glow(field_key, btn)

func _hint_glow(field_key: String, _btn) -> void:
	var label = field_value_labels.get(field_key)
	if not label or not is_instance_valid(label):
		return
	var overlay = ColorRect.new()
	overlay.name = "HintGlow_" + field_key
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.color = Color(1, 0.85, 0.15, 0.2)
	label.add_child(overlay)
	_active_hint_overlays.append(overlay)

	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(overlay, "color:a", 0.35, 0.6)
	tween.tween_property(overlay, "color:a", 0.08, 0.6)
	_active_hint_tweens.append(tween)

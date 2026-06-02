# ControladorRecepcionFactura.gd
# Godot 4 - GDScript
extends Control
class_name ControladorRecepcionFactura

# --- Configuración exportable ---
@export_range(0, 10, 1) var puntos_por_acierto := 3
@export_range(0, 10, 1) var penalizacion_falso_positivo := 2
@export_range(0, 10, 1) var penalizacion_error_no_detectado := 2
@export var penalizacion_saltar := 1
@export var max_errores_por_factura := 3
@export var min_errores_por_factura := 0

# --- Mapeo de campos (índices) ---
# 0: numero
# 1: fecha
# 2: proveedor
# 3: cliente
# 4: descripcion
# 5: base
# 6: tipo_iva
# 7: total
const NOMBRES_CAMPOS := [
    "numero",
    "fecha",
    "proveedor",
    "cliente",
    "descripcion",
    "base",
    "tipo_iva",
    "total"
]

# --- Estado runtime ---
var factura_actual := {}
var indices_errores := []
var indices_seleccionados := []
var puntos := 0
var contador_facturas := 0

# --- Nodos UI (usar exactamente los nombres indicados en la escena) ---
@onready var botones_campos := [
    $ContenedorUI/PanelCamposIzquierda/BtnCampo_Numero,
    $ContenedorUI/PanelCamposIzquierda/BtnCampo_Fecha,
    $ContenedorUI/PanelCamposIzquierda/BtnCampo_Proveedor,
    $ContenedorUI/PanelCamposIzquierda/BtnCampo_Cliente,
    $ContenedorUI/PanelCamposIzquierda/BtnCampo_Descripcion,
    $ContenedorUI/PanelCamposIzquierda/BtnCampo_Base,
    $ContenedorUI/PanelCamposIzquierda/BtnCampo_TipoIVA,
    $ContenedorUI/PanelCamposIzquierda/BtnCampo_Total
]
@onready var btn_validar := $ContenedorUI/PanelAcciones/Btn_Validar
@onready var btn_saltar := $ContenedorUI/PanelAcciones/Btn_Saltar
@onready var lbl_resumen := $ContenedorUI/PanelDetalleFactura/Lbl_ResumenFactura
@onready var lbl_puntos := $ContenedorUI/PanelAcciones/Lbl_Puntos

# --- Nodo gestor de facturas (FacturaManager.gd) ---
@onready var gestor_facturas := get_node_or_null("FacturaManagerNodo")

# --- Señal pública ---
signal factura_comprobada(exito: bool, delta_puntos: int)

func _ready() -> void:
    # Conectar señales de botones de campo (pasando índice)
    for i in range(botones_campos.size()):
        var btn = botones_campos[i]
        if btn.has_signal("pressed"):
            btn.pressed.connect(_on_campo_presionado, [i])
        elif btn.has_signal("toggled"):
            btn.toggled.connect(_on_campo_presionado, [i])
    # Conectar botones de acción
    btn_validar.pressed.connect(_on_btn_validar_presionado)
    btn_saltar.pressed.connect(_on_btn_saltar_presionado)

    # Conectar con GestorFacturasNodo si existe
    if gestor_facturas:
        if gestor_facturas.has_signal("factura_lista"):
            gestor_facturas.connect("factura_lista", Callable(self, "_on_factura_lista"))
        if gestor_facturas.has_method("solicitar_factura"):
            gestor_facturas.call("solicitar_factura")
        elif gestor_facturas.has_method("obtener_siguiente_factura"):
            var inv = gestor_facturas.call("obtener_siguiente_factura")
            _on_factura_lista(inv)
    else:
        _generar_factura_local_prueba()

    _actualizar_label_puntos()

# -------------------------
# Recepción de facturas
# -------------------------
func _on_factura_lista(factura: Dictionary) -> void:
    if typeof(factura) != TYPE_DICTIONARY:
        push_error("ControladorRecepcionFactura: factura no válida recibida.")
        return
    factura_actual = factura.duplicate(true)
    contador_facturas += 1
    if factura_actual.has("errors") and typeof(factura_actual["errors"]) == TYPE_ARRAY:
        indices_errores = factura_actual["errors"].duplicate()
    else:
        indices_errores = _detectar_errores_basicos(factura_actual)
    indices_seleccionados.clear()
    _actualizar_ui_factura()
    _actualizar_ui_selecciones()

# -------------------------
# Validaciones básicas (fallback)
# -------------------------
func _detectar_errores_basicos(inv: Dictionary) -> Array:
    var errs := []
    # 0: numero
    if not inv.has("numero") or str(inv["numero"]).strip_edges() == "":
        errs.append(0)
    # 1: fecha (YYYY-MM-DD y no futura)
    if not inv.has("fecha") or not _fecha_valida(str(inv["fecha"])):
        errs.append(1)
    # 2: proveedor
    if not inv.has("proveedor") or typeof(inv["proveedor"]) != TYPE_DICTIONARY:
        errs.append(2)
    else:
        var p = inv["proveedor"]
        if not p.has("nif") or not _nif_valido(str(p["nif"])):
            errs.append(2)
    # 3: cliente
    if not inv.has("cliente") or typeof(inv["cliente"]) != TYPE_DICTIONARY:
        errs.append(3)
    else:
        var c = inv["cliente"]
        if not c.has("nif") or not _nif_valido(str(c["nif"])):
            errs.append(3)
    # 4: descripcion
    if not inv.has("descripcion") or str(inv["descripcion"]).strip_edges() == "":
        errs.append(4)
    # 5: base
    if not inv.has("base") or float(inv["base"]) < 0.0:
        errs.append(5)
    # 6: tipo_iva
    if not inv.has("tipo_iva") or not [0.0,4.0,10.0,21.0].has(float(inv["tipo_iva"])):
        errs.append(6)
    # 7: total
    if not inv.has("total") or not inv.has("base") or not inv.has("tipo_iva"):
        errs.append(7)
    else:
        var esperado = float(inv["base"]) * (1.0 + float(inv["tipo_iva"]) / 100.0)
        if abs(float(inv["total"]) - esperado) > 0.5:
            errs.append(7)
    return errs

func _fecha_valida(fecha_str: String) -> bool:
    var partes = fecha_str.split("-")
    if partes.size() != 3:
        return false
    var y = int(partes[0]); var m = int(partes[1]); var d = int(partes[2])
    if y <= 0 or m < 1 or m > 12 or d < 1 or d > 31:
        return false
    var hoy = Time.get_date_dict_from_system()
    var fnum = "%04d%02d%02d" % [y,m,d]
    var tnum = "%04d%02d%02d" % [hoy.year, hoy.month, hoy.day]
    return int(fnum) <= int(tnum)

func _nif_valido(nif: String) -> bool:
    var s = nif.strip_edges()
    if s.length() < 8:
        return false
    for c in s:
        if not (c.is_digit() or c.is_alpha()):
            return false
    return true

# -------------------------
# UI actualización
# -------------------------
func _actualizar_ui_factura() -> void:
    var s := "Factura:\n"
    s += "Nº: %s\n" % str(factura_actual.get("numero", ""))
    s += "Fecha: %s\n" % str(factura_actual.get("fecha", ""))
    var prov = factura_actual.get("proveedor", {})
    s += "Proveedor: %s (%s)\n" % [prov.get("nombre",""), prov.get("nif","")]
    var cli = factura_actual.get("cliente", {})
    s += "Cliente: %s (%s)\n" % [cli.get("nombre",""), cli.get("nif","")]
    s += "Descripción: %s\n" % str(factura_actual.get("descripcion",""))
    s += "Base: %.2f\n" % float(factura_actual.get("base", 0.0))
    s += "IVA tipo: %.2f\n" % float(factura_actual.get("tipo_iva", 0.0))
    s += "Total: %.2f\n" % float(factura_actual.get("total", 0.0))
    lbl_resumen.text = s

func _actualizar_ui_selecciones() -> void:
    for i in range(botones_campos.size()):
        var btn = botones_campos[i]
        if indices_seleccionados.has(i):
            btn.modulate = Color(0.6, 1.0, 0.6)
        else:
            btn.modulate = Color(1,1,1)

func _actualizar_label_puntos() -> void:
    lbl_puntos.text = "Puntos: %d" % puntos

# -------------------------
# Interacción del jugador
# -------------------------
func _on_campo_presionado(indice: int) -> void:
    if indices_seleccionados.has(indice):
        indices_seleccionados.erase(indice)
    else:
        indices_seleccionados.append(indice)
    _actualizar_ui_selecciones()

func _on_btn_validar_presionado() -> void:
    var delta := _evaluar_seleccion()
    puntos += delta
    emit_signal("factura_comprobada", delta >= 0, delta)
    _actualizar_label_puntos()
    _mostrar_retroalimentacion(delta)
    # Solicitar siguiente factura
    if gestor_facturas and gestor_facturas.has_method("solicitar_factura"):
        gestor_facturas.call("solicitar_factura")
    elif gestor_facturas and gestor_facturas.has_method("obtener_siguiente_factura"):
        var inv = gestor_facturas.call("obtener_siguiente_factura")
        _on_factura_lista(inv)
    else:
        _generar_factura_local_prueba()

func _on_btn_saltar_presionado() -> void:
    puntos -= penalizacion_saltar
    emit_signal("factura_comprobada", false, -penalizacion_saltar)
    _actualizar_label_puntos()
    # Pedir siguiente factura
    if gestor_facturas and gestor_facturas.has_method("solicitar_factura"):
        gestor_facturas.call("solicitar_factura")
    elif gestor_facturas and gestor_facturas.has_method("obtener_siguiente_factura"):
        var inv = gestor_facturas.call("obtener_siguiente_factura")
        _on_factura_lista(inv)
    else:
        _generar_factura_local_prueba()

# -------------------------
# Evaluación
# -------------------------
func _evaluar_seleccion() -> int:
    var delta := 0
    var seleccion := indices_seleccionados.duplicate()
    var errores := indices_errores.duplicate()
    for idx in seleccion:
        if errores.has(idx):
            delta += puntos_por_acierto
            errores.erase(idx)
        else:
            delta -= penalizacion_falso_positivo
    for restante in errores:
        delta -= penalizacion_error_no_detectado
    return delta

func _mostrar_retroalimentacion(delta: int) -> void:
    if delta > 0:
        lbl_resumen.text = lbl_resumen.text + "\n¡Buen trabajo! Ganaste %d puntos." % delta
    elif delta == 0:
        lbl_resumen.text = lbl_resumen.text + "\nSin cambios en puntos."
    else:
        lbl_resumen.text = lbl_resumen.text + "\nPerdiste %d puntos." % -delta

# -------------------------
# Factura local de prueba (si no hay gestor)
# -------------------------
func _generar_factura_local_prueba() -> void:
    var inv := {
        "numero": str(1000 + contador_facturas + 1),
        "fecha": "2024-05-01",
        "proveedor": {"nombre":"Proveedor S.L.","nif":"B12345678"},
        "cliente": {"nombre":"Cliente S.A.","nif":"A87654321"},
        "descripcion": "Servicios profesionales",
        "base": 120.0,
        "tipo_iva": 21.0,
        "total": 145.2
    }
    var n_err := randi() % (max_errores_por_factura - min_errores_por_factura + 1) + min_errores_por_factura
    var indices := []
    var disponibles := NOMBRES_CAMPOS.duplicate()
    while indices.size() < n_err and disponibles.size() > 0:
        var idx := randi() % disponibles.size()
        var campo: String = disponibles[idx]
        var campo_index := NOMBRES_CAMPOS.find(campo)
        disponibles.remove_at(idx)
        indices.append(campo_index)
        match campo_index:
            0: inv["numero"] = "DUP-" + inv["numero"]
            1: inv["fecha"] = "2099-01-01"
            2: inv["proveedor"]["nif"] = "INVALID"
            3: inv["cliente"]["nif"] = "00000000Z"
            4: inv["descripcion"] = ""
            5: inv["base"] = -10.0
            6: inv["tipo_iva"] = 99.0
            7: inv["total"] = 1.0
    inv["errors"] = indices
    _on_factura_lista(inv)

# -------------------------
# Util para testing
# -------------------------
func forzar_factura(factura: Dictionary, errores: Array[int]) -> void:
    factura_actual = factura.duplicate(true)
    indices_errores = errores.duplicate()
    indices_seleccionados.clear()
    _actualizar_ui_factura()
    _actualizar_ui_selecciones()
    _actualizar_label_puntos()

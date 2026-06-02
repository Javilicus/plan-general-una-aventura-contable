extends Node

# FacturaManager - Persistencia y lógica central de facturas
# Todas las funciones son idempotentes y preservan datos existentes

var _facturas: Dictionary = {}
var _inventario_data: Dictionary = {}
var _historial_fifo: Array = []
var _impuestos_data: Dictionary = {}
var _auditoria_data: Dictionary = {}

# Pipeline por etapas — cada MJ consume de su etapa y pasa al siguiente
var _pipeline_stages: Dictionary = {
	"por_validar":       [],  # MJ1 RecepcionFactura
	"validados":         [],  # MJ2 Balance
	"clasificados":      [],  # MJ3 CuentasContables
	"con_cuentas":       [],  # MJ4 ClasificacionIva
	"con_iva":           [],  # MJ5 ConciliacionBancaria
	"conciliados":       [],  # MJ6 Inventario
	"inventariados":     [],  # MJ7 Impuestos
	"con_impuestos":     [],  # MJ8 Nominas
	"con_nominas":       [],  # MJ9 CierreContable
	"para_cierre":       [],  # MJ10 Auditoria
	"auditados":         [],  # Pipeline completa
}

# ID secuencial para facturas
var _next_factura_id: int = 0
var _next_nomina_id: int = 0

# Historial por factura para trazabilidad + recompensas
var _historial_mj: Dictionary = {}

signal facturas_actualizadas()
signal inventario_actualizado()
signal impuestos_actualizados()

# ─── Temáticas NPC ──────────────────────────────────────────────────────────

const NPC_THEMES: Dictionary = {
	"gestoria": {
		"name": "Tu Gestoría",
		"business": "Gestoría Contable",
		"proveedores": ["Alquileres Urbanos SA", "Informática Profesional SL", "Material de Oficina Jiménez",
			"Telefónica Empresas", "Seguros Generales SA", "Software Contable SL", "Limpiezas García",
			"Suministros Eléctricos del Norte", "Grupo Editorial Contable", "Mobiliario de Oficina SL"],
		"clientes": ["Gestoría Contable", "Despacho Profesional"],
		"conceptos": {
			"Gastos": ["Alquiler de oficina", "Suscripción software contable", "Material de oficina",
				"Suministro electricidad", "Seguro de responsabilidad civil", "Conexión internet",
				"Limpieza de oficinas", "Mantenimiento informático", "Formación empleados",
				"Suscripción BOE"],
			"Ingresos": ["Honorarios mensuales gestoría", "Servicios de asesoría fiscal",
				"Confección de nóminas", "Presentación modelo 303", "Consultoría contable",
				"Tramitación IVA intracomunitario", "Auditoría de cuentas"],
			"Activo": ["Equipo informático", "Mobiliario de oficina", "Servidor de datos",
				"Impresora multifunción", "Licencia software contable", "Aire acondicionado"],
			"Pasivo": ["Préstamo bancario", "Línea de crédito", "Tarjeta de crédito empresa",
				"Póliza de crédito ICO"],
			"Patrimonio": ["Aportación del socio", "Ampliación de capital", "Prima de emisión"]
		},
		"producto_kw": ["oficina", "papel", "informatico", "software", "internet", "electricidad",
			"servidor", "impresora", "formacion", "limpieza", "aire", "suscripcion"]
	},
	"don_emilio": {
		"name": "Don Emilio",
		"business": "Panadería El Horno",
		"proveedores": ["Harinas del Molino SL", "Levaduras López", "Hornos Industriales SA",
			"Distribuidora de Pan SL", "Envasados del Norte", "Transportes Urgentes SA"],
		"clientes": ["Panadería El Horno", "Pastelerías Reunidas", "Supermercados del Barrio"],
		"conceptos": {
			"Gastos": ["Compra de harina", "Compra de levadura", "Mantenimiento de horno",
				"Envasado de pan", "Reparto de panadería", "Compra de sal",
				"Compra de aceite", "Materia prima bollería"],
			"Ingresos": ["Venta de pan artesanal", "Venta de bollería", "Venta de pan integral",
				"Venta de pan de molde", "Venta a hostelería", "Venta de pasteles"],
			"Activo": ["Amasadora industrial", "Horno de pan", "Cámara de fermentación",
				"Estantería de secado", "Carro de reparto"],
			"Pasivo": ["Préstamo equipamiento panadería", "Crédito proveedor harinas"],
			"Patrimonio": ["Aportación socio panadería"]
		},
		"producto_kw": ["harina", "levadura", "horno", "masa", "pan", "bolleria", "fermentacion",
			"panader", "sal", "aceite", "pastel", "reparto"]
	},
	"antonio": {
		"name": "Antonio",
		"business": "Museo",
		"proveedores": ["Vitrinas y Expositores SL", "Restauración de Arte SA",
			"Seguros Museo SL", "Climatización Profesional SA", "Iluminación Museística SL",
			"Transporte de Obras SA"],
		"clientes": ["Museo", "Visitantes", "Escuelas y Talleres"],
		"conceptos": {
			"Gastos": ["Compra de material expositivo", "Mantenimiento de vitrinas",
				"Seguro de obras", "Climatización de salas", "Iluminación especializada",
				"Transporte de piezas", "Restauración preventiva"],
			"Ingresos": ["Entrada general", "Entrada reducida", "Visitas guiadas",
				"Talleres educativos", "Eventos privados", "Tienda del museo"],
			"Activo": ["Vitrina expositora", "Sistema de climatización", "Equipo de iluminación LED",
				"Sistema de seguridad", "Cámara de restauración"],
			"Pasivo": ["Préstamo reforma sala", "Crédito proveedor vitrinas"],
			"Patrimonio": ["Aportación fundador museo"]
		},
		"producto_kw": ["museo", "vitrina", "exposicion", "obra", "arte", "restauracion",
			"seguridad", "iluminacion", "entrada", "taller", "guia", "climatizacion"]
	},
	"rosa": {
		"name": "Rosa Moreno",
		"business": "Cafetería La Rosa",
		"proveedores": ["Tostadores de Café SL", "Lácteas del Norte", "Distribuidora Bebidas SA",
			"Pastelería Industrial SL", "Vajillas y Menaje SL"],
		"clientes": ["Cafetería La Rosa", "Hotel Central", "Oficinas del Paseo"],
		"conceptos": {
			"Gastos": ["Compra de café en grano", "Compra de leche", "Compra de azúcar",
				"Mantenimiento cafetera", "Vajilla y menaje", "Compra de infusiones",
				"Servilletas y papel"],
			"Ingresos": ["Venta de café", "Venta de desayunos", "Venta de bocadillos",
				"Servicio de catering", "Venta de bollería"],
			"Activo": ["Máquina de café profesional", "Vitrina refrigerada", "Mesa de trabajo inox",
				"Cafetera exprés"],
			"Pasivo": ["Préstamo equipamiento hostelería", "Crédito proveedor café"],
			"Patrimonio": ["Aportación socio cafetería"]
		},
		"producto_kw": ["cafe", "cafeter", "leche", "taza", "bebida", "lacteo", "catering",
			"desayuno", "bocadillo", "infusion", "vitrina"]
	},
	"sara": {
		"name": "Sara",
		"business": "Pastelería Delicias",
		"proveedores": ["Mantequeras Unidas", "Azucareras Reunidas", "Huevos Camperos SL",
			"Crema y Nata SA", "Congelados Martínez"],
		"clientes": ["Pastelería Delicias", "Bodas y Eventos SL", "Catering de Lujo"],
		"conceptos": {
			"Gastos": ["Compra de mantequilla", "Compra de azúcar glass", "Compra de nata",
				"Compra de huevos", "Moldes de repostería", "Colorantes alimentarios"],
			"Ingresos": ["Venta de tartas", "Venta de pasteles personalizados",
				"Venta de dulces navideños", "Servicio de catering dulce", "Venta de macarons"],
			"Activo": ["Batidora industrial", "Horno de pastelería", "Cámara frigorífica",
				"Mesa de trabajo", "Molde especial"],
			"Pasivo": ["Préstamo equipamiento pastelería", "Crédito proveedor huevos"],
			"Patrimonio": ["Aportación socia pastelería"]
		},
		"producto_kw": ["mantequilla", "azucar", "nata", "crema", "huevo", "molde", "tarta",
			"pastel", "dulce", "reposter", "macaron", "frigorific"]
	},
	"carlos": {
		"name": "Carlos",
		"business": "Ferretería",
		"proveedores": ["Aceros del Sur SA", "Tornillería López", "Pinturas y Barnices SL",
			"Tuberías del Norte", "Herramientas Profesionales SA", "Iluminación LED SL"],
		"clientes": ["Ferretería", "Construcciones García", "Bricolaje Express",
			"Talleres Mecánicos SL"],
		"conceptos": {
			"Gastos": ["Compra de tornillería", "Compra de pintura", "Compra de tuberías",
				"Compra de cemento", "Compra de herramientas", "Compra de material eléctrico",
				"Compra de madera"],
			"Ingresos": ["Venta de ferretería general", "Venta de material construcción",
				"Venta de pintura y barnices", "Venta de fontanería", "Alquiler de maquinaria"],
			"Activo": ["Estantería metálica industrial", "Cizalla hidráulica", "Cortadora de ladrillos",
				"Carretilla elevadora"],
			"Pasivo": ["Préstamo almacén ferretería", "Crédito proveedor aceros"],
			"Patrimonio": ["Aportación socio ferretería"]
		},
		"producto_kw": ["tornillo", "pintura", "tuberia", "cemento", "herramienta", "electric",
			"madera", "construccion", "fontaner", "maquinaria", "ladrillo", "cizalla", "carretill"]
	},
	"sandra": {
		"name": "Sandra López",
		"business": "Gimnasio Fuerza Total",
		"proveedores": ["Equipamiento Deportivo SL", "Suplementos Nutrición SA", "Textiles Deportivos SL",
			"Maquinaria Fitness SA", "Productos de Limpieza SL"],
		"clientes": ["Gimnasio Fuerza Total", "Club Deportivo Municipal", "Centro de Estética"],
		"conceptos": {
			"Gastos": ["Compra de pesas", "Compra de complementos nutrición",
				"Compra de toallas", "Mantenimiento máquinas cardio", "Productos limpieza",
				"Compra de esterillas"],
			"Ingresos": ["Cuotas mensuales gimnasio", "Venta de suplementos",
				"Clases dirigidas", "Entrenador personal", "Venta de ropa deportiva"],
			"Activo": ["Cinta de correr profesional", "Máquina de poleas", "Bicicleta estática",
				"Banco de musculación", "Máquina de press"],
			"Pasivo": ["Préstamo equipamiento gimnasio", "Crédito proveedor máquinas"],
			"Patrimonio": ["Aportación socia gimnasio"]
		},
		"producto_kw": ["pesa", "suplemento", "toalla", "cardio", "maquina", "esterilla",
			"musculacion", "polea", "bicicleta", "cinta", "ropa", "deportiv"]
	},
	"roberto": {
		"name": "Roberto",
		"business": "Granja El Roble",
		"proveedores": ["Semillas Selectas SA", "Abonos Naturales SL", "Piensos del Campo SL",
			"Maquinaria Agrícola SA", "Veterinaria Rural SL", "Invernaderos del Sur"],
		"clientes": ["Granja El Roble", "Mercado Central", "Cooperativa Agrícola",
			"Restaurantes de la Zona"],
		"conceptos": {
			"Gastos": ["Compra de semillas", "Compra de abono", "Compra de pienso",
				"Compra de fitosanitarios", "Mantenimiento tractor", "Compra de malla riego",
				"Vacunación animales"],
			"Ingresos": ["Venta de hortalizas", "Venta de frutas", "Venta de huevos",
				"Venta directa mercado", "Venta de leche", "Subvención PAC"],
			"Activo": ["Tractor agrícola", "Sistema de riego", "Invernadero",
				"Remolque", "Ordeñadora mecánica"],
			"Pasivo": ["Préstamo maquinaria agrícola", "Crédito campaña siembra"],
			"Patrimonio": ["Aportación socio granja"]
		},
		"producto_kw": ["semilla", "abono", "pienso", "tractor", "riego", "invernadero",
			"hortaliza", "fruta", "huevo", "leche", "veterinar", "granja", "agricol"]
	},
	"julia": {
		"name": "Julia",
		"business": "Tienda Música y Acordes",
		"proveedores": ["Instrumentos Musicales SL", "Partituras Universal", "Cuerdas y Más SA",
			"Electrónica Musical SL", "Iluminación Escénica SA"],
		"clientes": ["Tienda Música y Acordes", "Banda Municipal", "Escuela de Música",
			"Estudio de Grabación"],
		"conceptos": {
			"Gastos": ["Compra de guitarras", "Compra de partituras", "Compra de cuerdas",
				"Compra de amplificadores", "Compra de baterías", "Compra de micrófonos",
				"Mantenimiento equipo sonido"],
			"Ingresos": ["Venta de instrumentos", "Venta de partituras", "Venta de accesorios musicales",
				"Alquiler de instrumentos", "Clases de música", "Reparación de instrumentos"],
			"Activo": ["Guitarra profesional", "Piano de cola", "Equipo de sonido",
				"Amplificador valvular", "Batería profesional"],
			"Pasivo": ["Préstamo tienda música", "Crédito proveedor instrumentos"],
			"Patrimonio": ["Aportación socia tienda música"]
		},
		"producto_kw": ["guitarra", "partitura", "cuerda", "amplificador", "bateria", "microfono",
			"sonido", "piano", "instrumento", "musical", "accesorio"]
	},
	"sra_chen": {
		"name": "Sra. Chen",
		"business": "Bazar Oriente Express",
		"proveedores": ["Importaciones Asia SL", "Electrónica Mayorista SA", "Textiles del Mundo SL",
			"Juguetes y Hobby SA", "Decoración Oriental SL"],
		"clientes": ["Bazar Oriente Express", "Tiendas de Barrio", "Comercio Local"],
		"conceptos": {
			"Gastos": ["Compra de electrónica", "Compra de juguetes", "Compra de decoración",
				"Compra de ropa", "Compra de menaje hogar", "Compra de bisutería",
				"Importación lote variado"],
			"Ingresos": ["Venta de electrónica", "Venta de juguetes", "Venta de decoración",
				"Venta de menaje", "Venta de bisutería", "Venta de textiles"],
			"Activo": ["Estantería expositora", "Cámaras seguridad", "TPV táctil",
				"Escáner códigos"],
			"Pasivo": ["Préstamo importación", "Crédito proveedor Asia"],
			"Patrimonio": ["Aportación socia bazar"]
		},
		"producto_kw": ["electronica", "juguete", "decoracion", "ropa", "menaje", "bisuteria",
			"textil", "importacion", "tpv", "expositor"]
	},
	"hector_laura": {
		"name": "Héctor & Natalia",
		"business": "Huerta Fresca",
		"proveedores": ["Semillas Ecológicas SL", "Abonos Orgánicos SA", "Cestas y Envases SL",
			"Transporte Refrigerado SA", "Certificación Ecológica SL"],
		"clientes": ["Huerta Fresca", "Restaurantes Ecológicos", "Tienda Bio",
			"Particulares suscripción"],
		"conceptos": {
			"Gastos": ["Compra de semillas ecológicas", "Compra de abono orgánico",
				"Compra de cestas", "Compra de envases compostables", "Certificación ecológica",
				"Transporte refrigerado", "Compra de plantones"],
			"Ingresos": ["Cesta semanal ecológica", "Venta de verduras ecológicas",
				"Venta de frutas ecológicas", "Suscripción mensual", "Venta a restaurantes",
				"Venta online"],
			"Activo": ["Vehículo refrigerado", "Sistema de riego por goteo",
				"Invernadero ecológico", "Cámara de conservación"],
			"Pasivo": ["Préstamo vehículo refrigerado", "Crédito campaña ecológica"],
			"Patrimonio": ["Aportación socios huerta"]
		},
		"producto_kw": ["ecologica", "ecologico", "abono", "cesta", "envase", "compostable",
			"planton", "verdura", "hortaliza", "fruta", "suscripcion", "refrigerado", "vehiculo"]
	},
	"laura": {
		"name": "Laura",
		"business": "Restaurante Japonés",
		"proveedores": ["Pescados del Cantábrico SL", "Arroces Asiáticos SA",
			"Algas y Especias SL", "Sake Importación SL", "Vajilla Oriental SA",
			"Distribuidora de Sushi SL"],
		"clientes": ["Restaurante Japonés", "Comida a Domicilio", "Eventos Corporativos"],
		"conceptos": {
			"Gastos": ["Compra de salmón fresco", "Compra de arroz sushi", "Compra de algas nori",
				"Importación de sake", "Vajilla japonesa", "Compra de wasabi y jengibre",
				"Mantenimiento cocina"],
			"Ingresos": ["Servicio de sushi", "Venta de ramen", "Cena japonesa tradicional",
				"Menú degustación", "Takeaway", "Talleres de cocina japonesa"],
			"Activo": ["Mesa de sushi refrigerada", "Cortadora de pescado", "Arrocera industrial",
				"Freidora tempura", "Decoración japonesa"],
			"Pasivo": ["Préstamo cocina restaurante", "Crédito proveedor pescado"],
			"Patrimonio": ["Aportación socia restaurante"]
		},
		"producto_kw": ["sushi", "ramen", "pescado", "arroz", "alga", "sake", "wasabi",
			"jengibre", "tempura", "japones", "nori", "salmon"]
	}
}

func _date_for_day(day: int) -> String:
	var mes := int((day - 1) / 7) + 1
	var dia := (day % 28) + 1
	return "2026-%02d-%02d" % [mes, dia]

func _get_npc_theme(npc_id: String) -> Dictionary:
	return NPC_THEMES.get(npc_id, NPC_THEMES["gestoria"])

func _ready() -> void:
	call_deferred("_generate_initial_invoices")

func _generate_initial_invoices() -> void:
	if not _pipeline_stages["por_validar"].is_empty():
		return
	var tm := get_node_or_null("/root/TimeManager")
	if tm == null:
		return
	if tm.current_day != 1:
		return
	var gs := get_node_or_null("/root/GameState")
	var mj_unlocked := 1
	if gs != null and gs.has_method("get_unlocked_minigame_count"):
		mj_unlocked = gs.get_unlocked_minigame_count()
	var npcs_extra: int = 0
	if gs != null and gs.has_method("get_total_extra_invoices"):
		npcs_extra = gs.get_total_extra_invoices()
	var count = generate_daily_invoices(1, mj_unlocked, npcs_extra)
	print("[FacturaManager] Generadas %d facturas para día 1" % count)

# ─── Facturas base ──────────────────────────────────────────────────────────

func set_facturas(facturas: Array) -> void:
	_facturas.clear()
	for f in facturas:
		if typeof(f) == TYPE_DICTIONARY and f.has("id"):
			_facturas[str(f["id"])] = f.duplicate(true)
	emit_signal("facturas_actualizadas")

func get_factura(id: String) -> Dictionary:
	return _facturas.get(id, {}).duplicate(true)

func get_all_facturas() -> Dictionary:
	return _facturas.duplicate(true)

func get_all_facturas_as_array() -> Array:
	var arr: Array = []
	for fid in _facturas:
		arr.append(_facturas[fid].duplicate(true))
	return arr

func actualizar_factura(id: String, datos: Dictionary) -> void:
	if not _facturas.has(id):
		return
	for key in datos:
		_facturas[id][key] = datos[key]
	emit_signal("facturas_actualizadas")

# ─── Pipeline por etapas ────────────────────────────────────────────────────

func get_stage(stage_name: String) -> Array:
	return _pipeline_stages.get(stage_name, [])

func pop_from_stage(stage_name: String) -> Dictionary:
	var arr = _pipeline_stages.get(stage_name, [])
	if arr.is_empty():
		return {}
	return arr.pop_front()

func move_to_next_stage(factura: Dictionary, current_stage: String, next_stage: String) -> void:
	var fid = str(factura.get("id", ""))
	if fid != "":
		_facturas[fid] = factura.duplicate(true)
	var arr = _pipeline_stages.get(current_stage, [])
	var idx = -1
	for i in range(arr.size()):
		if typeof(arr[i]) == TYPE_DICTIONARY and str(arr[i].get("id", "")) == fid:
			idx = i
			break
	if idx >= 0:
		arr.remove_at(idx)
	if _pipeline_stages.has(next_stage):
		var already: bool = false
		for existing in _pipeline_stages[next_stage]:
			if typeof(existing) == TYPE_DICTIONARY and str(existing.get("id", "")) == fid:
				already = true
				break
		if not already:
			_pipeline_stages[next_stage].append(factura.duplicate(true))
	emit_signal("facturas_actualizadas")

func advance_through_pipeline(factura: Dictionary, completed_minigame: String) -> void:
	var stage_map := {
		"RecepcionFactura":  "validados",
		"Balance":           "clasificados",
		"CuentasContables":  "con_cuentas",
		"ClasificacionIva":  "con_iva",
		"ConciliacionBancaria": "conciliados",
		"Inventario":        "inventariados",
		"Impuestos":         "con_impuestos",
		"Nominas":           "con_nominas",
		"CierreContable":    "para_cierre",
		"Auditoria":         "auditados",
	}
	var next_stage = stage_map.get(completed_minigame, "auditados")
	var previous_stage = _stage_for_minigame(completed_minigame)
	if previous_stage != "":
		move_to_next_stage(factura, previous_stage, next_stage)
	else:
		var fid = str(factura.get("id", ""))
		if fid != "":
			_facturas[fid] = factura.duplicate(true)
		if _pipeline_stages.has(next_stage):
			_pipeline_stages[next_stage].append(factura.duplicate(true))

func _stage_for_minigame(mj_name: String) -> String:
	var mj_to_stage := {
		"RecepcionFactura":  "por_validar",
		"Balance":           "validados",
		"CuentasContables":  "clasificados",
		"ClasificacionIva":  "con_cuentas",
		"ConciliacionBancaria": "con_iva",
		"Inventario":        "conciliados",
		"Impuestos":         "inventariados",
		"Nominas":           "con_impuestos",
		"CierreContable":    "con_nominas",
		"Auditoria":         "para_cierre",
	}
	return mj_to_stage.get(mj_name, "")

func get_pending_count_for_mj(mj_name: String) -> int:
	var stage = _stage_for_minigame(mj_name)
	if stage == "":
		return 0
	return _pipeline_stages.get(stage, []).size()

func get_pipeline_total() -> int:
	var total := 0
	for stage in _pipeline_stages.values():
		total += stage.size()
	return total

# ─── Generación diaria de facturas ──────────────────────────────────────────

func generate_daily_invoices(current_day: int, mj_unlocked: int, _npcs_extra: int = 0) -> int:
	var quota := _compute_quota(mj_unlocked)
	var gs = get_node_or_null("/root/GameState")
	var npc_list: Array = []
	if gs != null and gs.has_method("get_unlocked_npcs_with_extras"):
		npc_list = gs.get_unlocked_npcs_with_extras()
	var npc_ids: Array = []
	for entry in npc_list:
		npc_ids.append(entry.id)

	var count := 0
	var idx := 0
	var tipos_orden: Array[String] = ["Activo", "Pasivo", "Patrimonio", "Ingresos", "Gastos"]

	# 1) Generar extras de NPCs desbloqueados (excluyendo gestoria)
	for entry in npc_list:
		if entry.id == "gestoria":
			continue
		for e in range(entry.extra):
			var forced = tipos_orden[idx] if idx < tipos_orden.size() else ""
			var factura = _create_factura(current_day, idx, forced, entry.id)
			_pipeline_stages["por_validar"].append(factura)
			count += 1
			idx += 1

	# 2) Generar cuota base distribuyendo entre gestoria + NPCs desbloqueados
	for i in range(quota):
		var forced = tipos_orden[idx] if idx < tipos_orden.size() else ""
		var npc_id = npc_ids[i % npc_ids.size()] if npc_ids.size() > 0 else "gestoria"
		var factura = _create_factura(current_day, idx, forced, npc_id)
		_pipeline_stages["por_validar"].append(factura)
		count += 1
		idx += 1

	# Si MJ8 (Nominas) está desbloqueado y es lunes, generar nóminas semanales
	if gs != null and gs.has_method("is_minigame_unlocked") and gs.is_minigame_unlocked("Nominas"):
		var tm = get_node_or_null("/root/TimeManager")
		if tm != null and tm.day_of_week() == 0:
			var nom_count = _generate_nominas(current_day)
			count += nom_count

	# Ajustar ecuación contable: ACTIVO = PASIVO + PATRIMONIO
	_ensure_balance_adjustment()

	emit_signal("facturas_actualizadas")
	return count

func _generate_nominas(current_day: int) -> int:
	var npcs = preload("res://Resources/Nominas/npc_data.gd").get_all()
	var count := 0
	for npc in npcs:
		_next_nomina_id += 1
		var nomina_id = "NOM-%05d" % _next_nomina_id

		var salario_base = npc.get("sueldo_base", 1000.0)
		var factor := 0.75
		match str(npc.get("tipo_empleado", "Fijo")):
			"Fijo": factor = 0.75
			"Temporal": factor = 0.80
			"Media jornada": factor = 0.50
		var salario: float = snapped(salario_base * factor, 0.01)
		var cotizaciones: float = snapped(salario * 0.0635, 0.01)
		var irpf: float = snapped(salario * 0.15, 0.01)
		var liquido: float = snapped(salario - cotizaciones - irpf, 0.01)
		var coste_empresa: float = snapped(salario + cotizaciones, 0.01)

		var factura: Dictionary = {
			"id": nomina_id,
			"proveedor": str(npc.get("nombre", "NPC")),
			"concepto": "Nómina " + str(npc.get("nombre", "NPC")),
			"tipo": "Gastos",
			"naturaleza_contable": "GASTO",
			"cuenta_pgc": 640,
			"base": salario,
			"iva": 0.0,
			"total": coste_empresa,
			"importe": coste_empresa,
			"fecha": _date_for_day(current_day),
			"producto_id": "saco",
			"producto_asignado_por": "generado",
			"estado_producto": "asignado",
			"npc_id": str(npc.get("id", "")),
			"tipo_empleado": str(npc.get("tipo_empleado", "Fijo")),
			"salario_base": salario,
			"cotizaciones": cotizaciones,
			"irpf": irpf,
			"liquido_empleado": liquido,
			"coste_empresa": coste_empresa,
			"tiene_prorrata": npc.get("tiene_prorrata", false),
			"tiene_complemento": npc.get("tiene_complemento", false),
			"horas_extra": npc.get("horas_extra", false),
			"estado_validacion": "valida",
			"_nomina": true
		}

		_facturas[nomina_id] = factura.duplicate(true)
		_pipeline_stages["por_validar"].append(factura)
		count += 1
	return count

func _compute_quota(mj_unlocked: int) -> int:
	return 8

func _ensure_balance_adjustment() -> void:
	var total_activo: float = 0.0
	var total_pasivo: float = 0.0
	var total_patrimonio: float = 0.0
	var best_idx: int = -1
	var best_amount: float = -1.0
	var best_tipo: String = ""

	for i in range(_pipeline_stages["por_validar"].size()):
		var f = _pipeline_stages["por_validar"][i]
		var tipo: String = str(f.get("tipo", ""))
		var importe_val: float = float(f.get("importe", 0.0))
		match tipo:
			"Activo":
				total_activo += importe_val
			"Pasivo":
				total_pasivo += importe_val
			"Patrimonio":
				total_patrimonio += importe_val
		if tipo in ["Activo", "Pasivo", "Patrimonio"] and importe_val > best_amount:
			best_amount = importe_val
			best_idx = i
			best_tipo = tipo

	var diff: float = snapped(total_activo - (total_pasivo + total_patrimonio), 0.01)
	if abs(diff) < 0.01 or best_idx < 0:
		return

	var f = _pipeline_stages["por_validar"][best_idx]
	var old_importe: float = float(f.get("importe", 0.0))
	var adjustment: float = -diff if best_tipo == "Activo" else diff
	var new_importe: float = snapped(old_importe + adjustment, 0.01)
	if new_importe <= 0.0:
		return

	var old_total: float = float(f.get("total", 0.0))
	var proportion: float = new_importe / old_importe if old_importe > 0 else 1.0

	f["base"] = new_importe
	f["base_imponible"] = new_importe
	f["total"] = snapped(old_total * proportion, 0.01)
	f["importe"] = new_importe
	if _facturas.has(str(f.get("id", ""))):
		_facturas[str(f.get("id", ""))] = f.duplicate(true)

func _next_id() -> String:
	_next_factura_id += 1
	return "FAC-%05d" % _next_factura_id

func _create_factura(day: int, index: int, forced_tipo: String = "", npc_id: String = "gestoria") -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(day) + "-" + str(index))

	var tipos: Array[String] = ["Activo", "Pasivo", "Patrimonio", "Ingresos", "Gastos"]
	var tipo: String
	if forced_tipo != "":
		tipo = forced_tipo
		rng.randi_range(0, 4)
	else:
		tipo = tipos[rng.randi_range(0, 4)]

	# Temática NPC
	var theme := _get_npc_theme(npc_id)
	var conc_list: Array = theme.conceptos[tipo]
	var concepto: String = conc_list[rng.randi_range(0, conc_list.size() - 1)]
	var theme_provs: Array = theme.proveedores
	var proveedor: String = theme_provs[rng.randi_range(0, theme_provs.size() - 1)]

	# Cantidad manejable (1-5)
	var cantidad := rng.randi_range(1, 5)
	var precio_unitario: float = snapped(rng.randf_range(50.0, 2000.0), 0.01)
	var base: float = snapped(cantidad * precio_unitario, 0.01)

	# IVA legal español
	var iva_rate: float = [21.0, 10.0, 4.0][rng.randi_range(0, 2)]
	var iva_importe: float = snapped(base * iva_rate / 100.0, 0.01)
	var total: float = snapped(base + iva_importe, 0.01)

	# Producto semántico: primero keywords del NPC, luego genéricas
	var npc_kw: Array = theme.get("producto_kw", [])
	var conc_to_prod: Dictionary = {
		"saco": ["equipamiento", "maquinaria", "instalacion", "renovacion", "vehiculo", "construc",
			"harina", "levadura", "abono", "pienso", "semilla", "cemento", "arena", "grava"],
		"caja": ["carton", "embalaje", "envase", "caja", "oficina", "material", "papel", "suministro",
			"molde", "instrumento", "juguete", "cesta", "menaje", "herramienta", "tornillo", "tarta"],
		"botella": ["botella", "vidrio", "vino", "aceite", "liquido", "leche", "nata", "crema",
			"cafe", "infusion", "pintura", "suplemento", "bebida"],
		"paquetes": ["paquete", "documentacion", "folleto", "publicidad", "seguro", "consultor",
			"comision", "servicio", "logistica", "transporte", "partitura", "toalla",
			"esterilla", "ropa", "bisuteria", "cuerda", "planton"],
		"pale": ["pale", "palet", "madera", "tarima", "granel", "hipoteca", "credito",
			"prestamo", "deuda", "capital", "aporta", "reserva", "ampliacion", "prima",
			"ladrillo", "tuberia", "tractor", "carretill"],
		"bobina": ["bobina", "cable", "hilo", "alambre", "film", "informatico", "royalti",
			"amplificador", "microfono", "sonido", "bateria", "piano", "cinta",
			"maquina", "polea", "cardio", "cizalla", "riego", "refrigerado"]
	}
	for kw in npc_kw:
		if concepto.to_lower().find(kw) >= 0:
			break
	var producto_id := ""
	var c_lower := concepto.to_lower()
	for pid in conc_to_prod:
		for kw in conc_to_prod[pid]:
			if c_lower.find(kw) >= 0:
				producto_id = pid
				break
		if producto_id != "":
			break
	if producto_id == "":
		var productos_fallback: Array[String] = ["saco", "caja", "botella", "paquetes", "pale", "bobina"]
		producto_id = productos_fallback[rng.randi_range(0, 5)]

	var pais := _infer_pais(concepto, tipo, rng)
	var fid = _next_id()

	# Número con año fiscal (secuencial)
	var ano := int((day - 1) / 7) + 1
	var numero_str := "%d-%04d" % [2026, _next_factura_id]

	var factura: Dictionary = {
		"id": fid,
		"numero": numero_str,
		"npc_id": npc_id,
		"proveedor": proveedor,
		"cliente": theme.get("clientes", [""])[rng.randi_range(0, theme.get("clientes", [""]).size() - 1)] if tipo == "Ingresos" else (theme.get("clientes", [""])[0] if theme.get("clientes", [""]).size() > 0 else ""),
		"fecha": _date_for_day(day),
		"concepto": concepto,
		"descripcion": concepto,
		"tipo": tipo,
		"naturaleza_contable": tipo.to_upper(),
		"base": base,
		"base_imponible": base,
		"cantidad": cantidad,
		"precio_unitario": precio_unitario,
		"iva": iva_rate,
		"iva_importe": iva_importe,
		"total": total,
		"pais": pais,
		"producto_id": producto_id,
		"producto_asignado_por": "generado_npc" if npc_id != "gestoria" else "generado",
		"estado_producto": "asignado",
		"importe": base,
		"errores": [],
		"estado_validacion": "pendiente",
		"step1_esperado": _infer_step1(concepto, tipo),
		"step2_esperado": _infer_step2(concepto, tipo),
		"cuenta_esperada": _infer_cuenta(concepto, tipo),
	}

	# ~50% de introducir errores realistas
	if rng.randf() < 0.5:
		var campos_error: Array = []
		var candidatos: Array = ["base", "iva", "total", "fecha", "proveedor", "numero"]
		for campo in candidatos:
			if rng.randf() < 0.4:
				campos_error.append(campo)
				factura["original_" + campo] = factura[campo]
				match campo:
					"base":
						factura["base"] = snapped(base * 1.21, 0.01)
					"iva":
						var tasas_invalidas: Array[float] = [7.0, 15.0, 3.0, -21.0]
						factura["iva"] = tasas_invalidas[rng.randi_range(0, tasas_invalidas.size() - 1)]
					"total":
						factura["total"] = snapped(base * (1.0 + rng.randf_range(0.05, 0.15)), 0.01)
					"fecha":
						factura["fecha"] = _date_for_day(day + 7)
					"proveedor":
						factura["proveedor"] = ""
					"numero":
						var formatos_invalidos: Array[String] = ["XXXX-XXXX", "FAC-ABC!!", "ERROR-0001", "12345"]
						factura["numero"] = formatos_invalidos[rng.randi_range(0, formatos_invalidos.size() - 1)]
		if campos_error.size() > 0:
			factura["errores"] = campos_error

	return factura

func _infer_pais(concepto: String, tipo: String, rng: RandomNumberGenerator) -> String:
	var step1 = _infer_step1(concepto, tipo)
	match step1:
		"intracomunitaria":
			var intra: Array[String] = ["Francia", "Alemania", "Italia", "Portugal", "Países Bajos", "Bélgica"]
			return intra[rng.randi_range(0, intra.size() - 1)]
		"importacion_no_ue", "exportacion_no_ue":
			var extra: Array[String] = ["China", "EE.UU.", "Japón", "Brasil", "Marruecos", "Reino Unido", "México"]
			return extra[rng.randi_range(0, extra.size() - 1)]
		_:
			return "España"

func _infer_step1(concepto: String, tipo: String) -> String:
	var c = concepto.to_lower()
	if c.find("aportacion") >= 0 or c.find("capital") >= 0 or c.find("reserva") >= 0 \
		or c.find("ampliacion") >= 0 or c.find("prima") >= 0 or tipo == "Patrimonio":
		return "exenta"
	if c.find("seguro") >= 0:
		return "exenta"
	if c.find("intra") >= 0 or c.find("royalti") >= 0:
		return "intracomunitaria"
	if c.find("importacion") >= 0:
		return "importacion_no_ue"
	if c.find("exportacion") >= 0:
		return "exportacion_no_ue"
	if c.find("equipo") >= 0 or c.find("maquinaria") >= 0 or c.find("instalacion") >= 0 \
		or c.find("vehiculo") >= 0 or c.find("informatico") >= 0:
		return "importacion_no_ue"
	if c.find("servicio") >= 0 or c.find("consultor") >= 0:
		return "nacional"
	if c.find("prestacion") >= 0:
		return "exportacion_no_ue"
	if c.find("inmueble") >= 0:
		return "nacional"
	if c.find("alquiler") >= 0:
		return "nacional"
	return "nacional"

func _infer_step2(concepto: String, tipo: String) -> String:
	var s1 = _infer_step1(concepto, tipo)
	match s1:
		"exenta": return "cero_exento"
		"intracomunitaria": return "cero_intra"
		"exportacion_no_ue": return "cero_exporta"
		"importacion_no_ue":
			if concepto.to_lower().find("servicio") >= 0 or concepto.to_lower().find("informatico") >= 0:
				return "cero_factura"
			return "cero_dua"
		_:
			var c = concepto.to_lower()
			if c.find("inmueble") >= 0: return "nac_4"
			if c.find("alquiler") >= 0: return "nac_10"
			return "nac_21"

func _infer_cuenta(concepto: String, tipo: String) -> int:
	var c = concepto.to_lower()
	var kw := {
		"equipamiento": 217, "mobiliario": 218, "maquinaria": 217,
		"instalacion": 217, "vehiculo": 218, "informatico": 217,
		"proveedor": 400, "deuda": 520, "prestamo": 520, "credito": 520,
		"hipoteca": 170, "pagaré": 401, "linea de credito": 520,
		"aportacion": 100, "capital": 100, "socio": 551,
		"reserva": 100, "ampliacion": 100, "prima": 100,
		"venta": 700, "comisiones": 705, "prestacion": 705,
		"consultor": 705, "royalti": 705,
		"electricidad": 623, "suministro": 623, "publicidad": 629,
		"alquiler": 621, "seguro": 625, "material": 629, "oficina": 629,
		"transporte": 624, "logistica": 624,
		"renovacion": 622, "construc": 622,
	}
	for kw_text in kw:
		if c.find(kw_text) >= 0:
			return kw[kw_text]
	var tipo_to_cuenta := {"Activo": 300, "Pasivo": 400, "Patrimonio": 100, "Ingresos": 700, "Gastos": 600}
	return tipo_to_cuenta.get(tipo, 600)

# ─── Facturas extra (NPCs, eventos) ─────────────────────────────────────────

func add_extra_invoices_to_pipeline(extra_count: int, current_day: int, npc_id: String = "gestoria") -> int:
	var count := 0
	for i in range(extra_count):
		var factura = _create_factura(current_day, randi() % 1000, "", npc_id)
		factura["producto_asignado_por"] = "generado_extra"
		_pipeline_stages["por_validar"].append(factura)
		count += 1
	if count > 0:
		emit_signal("facturas_actualizadas")
	return count

# ─── Historial MJ / Trazabilidad ────────────────────────────────────────────

func registrar_historial_mj(factura_id: String, minijuego: String, correcto: bool, intentos: int, recompensa: float, penalizado: bool = false) -> void:
	if not _historial_mj.has(factura_id):
		_historial_mj[factura_id] = {
			"minijuegos": {},
			"recompensa_total": 0.0,
			"errores_totales": 0
		}
	var h = _historial_mj[factura_id]
	h["minijuegos"][minijuego] = {
		"estado": "completado" if correcto else "fallido",
		"intentos": intentos,
		"recompensa": recompensa,
		"penalizado": penalizado
	}
	h["recompensa_total"] += recompensa
	if not correcto:
		h["errores_totales"] += 1

func get_historial_mj(factura_id: String) -> Dictionary:
	return _historial_mj.get(factura_id, {}).duplicate(true)

func get_all_historial_mj() -> Dictionary:
	return _historial_mj.duplicate(true)

func get_recompensa_total() -> float:
	var total := 0.0
	for fid in _historial_mj:
		total += _historial_mj[fid].get("recompensa_total", 0.0)
	return total

# ─── Sistema híbrido de penalización (2 intentos → 50% recompensa) ─────────

# Contador de intentos por factura+minijuego (NO persistido, resetea al cerrar juego)
var _attempt_counters: Dictionary = {}

func registrar_intento(factura_id: String, minijuego: String, correcto: bool) -> Dictionary:
	var key = factura_id + "|" + minijuego
	if not _attempt_counters.has(key):
		_attempt_counters[key] = 0
	_attempt_counters[key] += 1
	var intentos: int = _attempt_counters[key]
	var recompensa := 0.0
	var force := false

	if correcto:
		if intentos == 1:
			recompensa = 100.0
		else:
			recompensa = 50.0
	else:
		if intentos >= 3:
			force = true
			recompensa = 0.0

	registrar_historial_mj(factura_id, minijuego, correcto or force, intentos, recompensa, (not correcto) and force)

	if correcto or force:
		var gs = get_node_or_null("/root/GameState")
		if gs != null and gs.has_method("award_money"):
			gs.award_money(recompensa)

	return {
		"correcto": correcto or force,
		"force_advance": force,
		"recompensa": recompensa,
		"intentos": intentos
	}

# Llamado por BotonSiguiente — marca facturas no procesadas como saltadas con 25€
func registrar_skip(factura_id: String, minijuego: String) -> void:
	if not _historial_mj.has(factura_id):
		_historial_mj[factura_id] = {
			"minijuegos": {},
			"recompensa_total": 0.0,
			"errores_totales": 0
		}
	var h = _historial_mj[factura_id]
	h["minijuegos"][minijuego] = {
		"estado": "completado",
		"intentos": 0,
		"recompensa": 25.0,
		"penalizado": true
	}
	h["recompensa_total"] += 25.0
	var gs = get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("award_money"):
		gs.award_money(25.0)

# ─── API legada: RecepcionFactura necesita una cola de pendientes ────────────

func has_pending_invoices() -> bool:
	return not _pipeline_stages.get("por_validar", []).is_empty()

func get_next_pending_invoice() -> Dictionary:
	var arr = _pipeline_stages.get("por_validar", [])
	if arr.is_empty():
		return {}
	var inv = arr[0].duplicate(true)
	return inv

func consume_next_pending_invoice() -> Dictionary:
	var arr = _pipeline_stages.get("por_validar", [])
	if arr.is_empty():
		return {}
	return arr.pop_front()

func inferir_producto(concepto: String) -> String:
	var c := concepto.to_lower().strip_edges()
	var kw: Dictionary = {
		"saco": ["saco", "cemento", "arena", "grava", "hormigon", "material construc",
			"harina", "levadura", "abono", "pienso", "semilla", "amasador",
			"maquinaria", "equipamiento", "instalacion", "renovacion", "vehiculo"],
		"caja": ["caja", "carton", "embalaje", "envase", "tarta", "molde",
			"instrumento", "juguete", "cesta", "menaje", "herramienta", "tornillo",
			"oficina", "material", "papel", "suministro"],
		"botella": ["botella", "vidrio", "vino", "aceite", "liquido", "leche",
			"nata", "crema", "cafe", "infusion", "pintura", "suplemento", "bebida",
			"tinte", "barniz", "disolvente"],
		"paquetes": ["paquete", "documentacion", "papel", "oficina", "folleto",
			"publicidad", "seguro", "consultor", "comision", "servicio", "logistica",
			"transporte", "partitura", "toalla", "esterilla", "ropa", "bisuteria",
			"cuerda", "planton", "envase compostable", "colorante"],
		"pale": ["pale", "palet", "madera", "tarima", "granel", "ladrillo",
			"tuberia", "tractor", "carretill", "hipoteca", "credito", "prestamo",
			"deuda", "capital", "aporta", "reserva", "ampliacion", "prima"],
		"bobina": ["bobina", "cable", "hilo", "alambre", "film", "informatico",
			"amplificador", "microfono", "sonido", "bateria", "piano", "cinta",
			"maquina", "polea", "cardio", "cizalla", "riego", "refrigerado",
			"sistema riego", "server", "servidor", "electric", "royalti"]
	}
	for pid in kw:
		for kword in kw[pid]:
			if c.find(kword) >= 0:
				return pid
	return ""

func _on_minijuego_finalizado(factura_actualizada: Dictionary, siguiente: String = "") -> void:
	var fid := str(factura_actualizada.get("id", ""))
	if fid != "":
		_facturas[fid] = factura_actualizada.duplicate(true)
		emit_signal("facturas_actualizadas")

# ─── Inventario / FIFO ─────────────────────────────────────────────────────

func has_inventario_data() -> bool:
	return not _inventario_data.is_empty()

func iniciar_inventario() -> void:
	_inventario_data.clear()
	_historial_fifo.clear()
	for fid in _facturas:
		var f = _facturas[fid]
		var prod = f.get("producto_id", "")
		if prod == "":
			continue
		if not _inventario_data.has(prod):
			_inventario_data[prod] = []
		var nc = str(f.get("naturaleza_contable", "")).to_upper()
		if nc == "GASTO":
			var cant := int(f.get("cantidad", 1))
			var lote = {
				"lote_id": "LOT_%s" % fid,
				"producto": prod,
				"fecha": f.get("fecha", ""),
				"cantidad_inicial": cant,
				"cantidad_restante": cant,
				"origen_factura": fid
			}
			_inventario_data[prod].append(lote)
	emit_signal("inventario_actualizado")

func get_stock(producto: String) -> int:
	var cola = _inventario_data.get(producto, [])
	var total := 0
	for lote in cola:
		total += lote.get("cantidad_restante", 0)
	return total

func get_cola(producto: String) -> Array:
	return _inventario_data.get(producto, []).duplicate(true)

func get_historial_fifo() -> Array:
	return _historial_fifo.duplicate(true)

func aplicar_compra(producto: String, cantidad: int, fecha: String, factura_id: String) -> Dictionary:
	var nok: Dictionary = {"ok": false, "error": "cantidad_invalida"}
	if cantidad <= 0:
		return nok
	if not _inventario_data.has(producto):
		_inventario_data[producto] = []
	var lote = {
		"lote_id": "LOT_%s_%s" % [factura_id, _inventario_data[producto].size()],
		"producto": producto,
		"fecha": fecha,
		"cantidad_inicial": cantidad,
		"cantidad_restante": cantidad,
		"origen_factura": factura_id
	}
	_inventario_data[producto].append(lote)
	_historial_fifo.append({
		"factura_id": factura_id,
		"producto": producto,
		"fecha_operacion": fecha,
		"tipo": "compra",
		"consumos": [{"lote_id": lote.lote_id, "cantidad": cantidad}]
	})
	emit_signal("inventario_actualizado")
	return {"ok": true, "lote_id": lote.lote_id}

func aplicar_venta_fifo(producto: String, cantidad: int, fecha: String, factura_id: String) -> Dictionary:
	var resultado: Dictionary = {"success": false, "error": "", "consumos": []}
	if cantidad <= 0:
		resultado["error"] = "cantidad_invalida"
		return resultado
	var stock = get_stock(producto)
	if stock < cantidad:
		resultado["error"] = "stock_insuficiente"
		return resultado
	var cola = _inventario_data.get(producto, [])
	var restante = cantidad
	var consumos: Array = []
	for i in range(cola.size()):
		if restante <= 0:
			break
		var lote = cola[i]
		var disp = lote.get("cantidad_restante", 0)
		if disp <= 0:
			continue
		var tomar = mini(restante, disp)
		lote["cantidad_restante"] = disp - tomar
		restante -= tomar
		consumos.append({"lote_id": lote["lote_id"], "cantidad": tomar})
	_inventario_data[producto] = cola
	_historial_fifo.append({
		"factura_id": factura_id,
		"producto": producto,
		"fecha_operacion": fecha,
		"tipo": "venta",
		"consumos": consumos
	})
	# Limpiar lotes vacíos
	_inventario_data[producto] = _inventario_data[producto].filter(
		func(l): return l.get("cantidad_restante", 0) > 0
	)
	resultado["success"] = true
	resultado["consumos"] = consumos
	emit_signal("inventario_actualizado")
	return resultado

# ─── Impuestos ──────────────────────────────────────────────────────────────

func aplicar_respuesta(id_factura: String, respuesta_key: String, respuesta_valor) -> void:
	if not _facturas.has(id_factura):
		return
	if not _facturas[id_factura].has("respuestas"):
		_facturas[id_factura]["respuestas"] = {}
	_facturas[id_factura]["respuestas"][respuesta_key] = respuesta_valor
	_facturas[id_factura]["impuestos_origen"] = "Impuestos"
	emit_signal("impuestos_actualizados")

func recalcular_resumen(ids_incluidas: Array) -> Dictionary:
	var total_base := 0.0
	var iva_soportado := 0.0
	var iva_repercutido := 0.0
	for fid in ids_incluidas:
		var f = _facturas.get(fid, {})
		if f.is_empty():
			continue
		var base = float(f.get("base_imponible", f.get("base", 0.0)))
		var resp = f.get("respuestas", {})
		var tasa_str = str(f.get("tratamiento_iva", "0"))
		var tipo = str(f.get("tipo_iva_soportado_repercutido", "SOPORTADO"))
		if resp.get("p3") == "no" and resp.get("p3_alternativa", "") != "":
			tasa_str = str(resp["p3_alternativa"])
		if resp.get("p4") == "no" and resp.get("p4_alternativa", 0) > 0:
			pass # cuenta cambiada, no afecta IVA
		if tipo == "" or tipo == "compra":
			tipo = "SOPORTADO"
		elif tipo == "venta":
			tipo = "REPERCUTIDO"
		var tasa = 0.0
		if tasa_str == "21" or tasa_str == "10" or tasa_str == "4":
			tasa = float(tasa_str)
		var iva = base * (tasa / 100.0)
		total_base += base
		if tipo == "REPERCUTIDO":
			iva_repercutido += iva
		else:
			iva_soportado += iva
	return {
		"total_base": snapped(total_base, 0.01),
		"iva_soportado": snapped(iva_soportado, 0.01),
		"iva_repercutido": snapped(iva_repercutido, 0.01),
		"iva_resultado": snapped(iva_repercutido - iva_soportado, 0.01)
	}

func detectar_excepciones(facturas_in: Dictionary) -> Array:
	var excepciones: Array = []
	for fid in facturas_in:
		var f = facturas_in[fid]
		var resp = f.get("respuestas", {})
		if resp.get("p3") == "no" and resp.get("p3_alternativa", "") != "":
			var iva_orig = str(f.get("tratamiento_iva", ""))
			if iva_orig != "" and iva_orig != resp["p3_alternativa"]:
				excepciones.append({
					"id_factura": fid,
					"tipo": "iva_sobrescrito",
					"original": iva_orig,
					"nuevo": resp["p3_alternativa"]
				})
		if resp.get("p4") == "no" and resp.get("p4_alternativa", 0) > 0:
			var cta_orig = f.get("cuenta_pgc", 0)
			if cta_orig > 0 and cta_orig != resp["p4_alternativa"]:
				excepciones.append({
					"id_factura": fid,
					"tipo": "cuenta_sobrescrita",
					"original": cta_orig,
					"nuevo": resp["p4_alternativa"]
				})
		var p1_ans = resp.get("p1", "")
		if p1_ans == "no":
			excepciones.append({
				"id_factura": fid,
				"tipo": "fuera_periodo",
				"original": "incluida",
				"nuevo": "excluida"
			})
	return excepciones

func guardar_liquidacion(estado: String, resumen: Dictionary, pendientes: Array, historial: Array) -> void:
	_impuestos_data["liquidacion"] = {
		"estado": estado,
		"fecha": Time.get_date_string_from_system(),
		"total_base": resumen.get("total_base", 0.0),
		"iva_soportado": resumen.get("iva_soportado", 0.0),
		"iva_repercutido": resumen.get("iva_repercutido", 0.0),
		"iva_resultado": resumen.get("iva_resultado", 0.0),
		"facturas_pendientes": pendientes.duplicate()
	}
	if historial.size() > 0:
		if not _impuestos_data.has("historial_acciones"):
			_impuestos_data["historial_acciones"] = []
		_impuestos_data["historial_acciones"] += historial
	emit_signal("impuestos_actualizados")

func crear_factura_ajuste(tipo: String, base: float) -> Dictionary:
	var fid = "AJUSTE_%s_%s" % [tipo, str(Time.get_date_string_from_system().replace("-", ""))]
	var fa: Dictionary = {
		"id_factura": fid,
		"id": fid,
		"proveedor_cliente": "Sistema (Ajuste)",
		"concepto": "Ajuste de liquidacion - %s" % tipo,
		"base_imponible": base,
		"base": base,
		"iva_declarado": 0,
		"estado_validacion": "valida",
		"naturaleza_contable": "GASTO" if base < 0 else "INGRESO",
		"cuenta_pgc": 600 if base < 0 else 700,
		"tratamiento_iva": "0_EXENTO",
		"tipo_iva_soportado_repercutido": "SOPORTADO" if base < 0 else "REPERCUTIDO",
		"respuestas": {"p1": "si", "p2": "compra" if base < 0 else "venta", "p3": "si", "p4": "si"},
		"impuestos_origen": "Ajuste",
		"fecha": Time.get_date_string_from_system()
	}
	if tipo == "ajuste_iva":
		fa["iva_clasificado"] = true
	_facturas[fid] = fa
	emit_signal("facturas_actualizadas")
	return fa.duplicate(true)

# ─── Persistencia a archivo ────────────────────────────────────────────────

func get_save_data() -> Dictionary:
	return {
		"facturas": _facturas.duplicate(true),
		"inventario": _inventario_data.duplicate(true),
		"historial_fifo": _historial_fifo.duplicate(true),
		"impuestos": _impuestos_data.duplicate(true),
		"auditoria": _auditoria_data.duplicate(true),
		"next_factura_id": _next_factura_id,
		"next_nomina_id": _next_nomina_id,
		"pipeline_stages": _pipeline_stages.duplicate(true),
		"historial_mj": _historial_mj.duplicate(true)
	}

func set_save_data(data: Dictionary) -> void:
	if data.has("facturas") and typeof(data["facturas"]) == TYPE_DICTIONARY:
		_facturas = data["facturas"]
	if data.has("inventario") and typeof(data["inventario"]) == TYPE_DICTIONARY:
		_inventario_data = data["inventario"]
	if data.has("historial_fifo") and typeof(data["historial_fifo"]) == TYPE_ARRAY:
		_historial_fifo = data["historial_fifo"]
	if data.has("impuestos") and typeof(data["impuestos"]) == TYPE_DICTIONARY:
		_impuestos_data = data["impuestos"]
	if data.has("auditoria") and typeof(data["auditoria"]) == TYPE_DICTIONARY:
		_auditoria_data = data["auditoria"]
	if data.has("next_factura_id") and typeof(data["next_factura_id"]) == TYPE_INT:
		_next_factura_id = data["next_factura_id"]
	if data.has("next_nomina_id") and typeof(data["next_nomina_id"]) == TYPE_INT:
		_next_nomina_id = data["next_nomina_id"]
	if data.has("pipeline_stages") and typeof(data["pipeline_stages"]) == TYPE_DICTIONARY:
		_pipeline_stages = data["pipeline_stages"]
	if data.has("historial_mj") and typeof(data["historial_mj"]) == TYPE_DICTIONARY:
		_historial_mj = data["historial_mj"]
	emit_signal("facturas_actualizadas")
	emit_signal("inventario_actualizado")
	emit_signal("impuestos_actualizados")

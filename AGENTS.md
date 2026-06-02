---
description: Instrucciones personalizadas para el asistente AI en este proyecto Godot.
---

> La numeración de minijuegos asume MJ6 eliminado (Asientos Contables), antiguos 7–11 renumerados como 6–10.

# AGENTS.md

## 1. Reglas del proyecto

| # | Regla |
|---|-------|
| 1 | **Facturas nunca se destruyen**. Desaparecen visualmente pero siempre en memoria |
| 2 | **Cada MJ añade información**. Nunca sobrescribe campos anteriores |
| 3 | **Flujo lineal**: RecepciónFacturas → Balance → CuentasContables → ClasificacionIva → ConciliacionBancaria → Inventario → Impuestos → Nóminas → CierreContable |
| 4 | **Persistencia total**. Todas las facturas pasan al siguiente MJ |
| 5 | **Simplicidad jugador**: decisiones simples, lógica contable real interna |
| 6 | **Coherencia contable**: cuentas PGC según naturaleza; IVA según tipo operación; Balance: ACTIVO = PASIVO + PATRIMONIO |
| 7 | **PROHIBIDO modificar escala, zoom, layout_mode, anchors o stretch**. La configuración de pantalla (viewport 640×360, stretch canvas_items + expand, renderer gl_compatibility) es fija. También queda **PROHIBIDO** modificar `scale` del nodo raíz de cualquier minijuego (actualmente `Vector2(0.33, 0.33)`), el `zoom` de cualquier Camera2D, o el `scale` del sprite del player. Cualquier cambio que afecte cómo se ve o escala el juego debe ser aprobado explícitamente. |
| 8 | **PROHIBIDO añadir/eliminar/mover el ratón de filtro (mouse_filter) en TextureButton o Button**. Si un botón no funciona, buscar otra causa. |

## 2. Modelo de datos (factura)

**Campos base (MJ1):** id_factura, proveedor_cliente, pais, fecha, concepto, sub_concepto, base_imponible, iva_declarado, estado_validacion (válida/rechazada)

**MJ1 adicionales:** producto_id (saco|caja|botella|paquetes|pale|bobina), producto_asignado_por (generado|inferencia|recepcion_manual|fallback_incierto), estado_producto (asignado|pendiente_producto)

**MJ2 (Balance):** naturaleza_contable (ACTIVO|PASIVO|PATRIMONIO|INGRESO|GASTO)

**MJ3 (CuentasContables):** cuenta_pgc (ej: 700, 600, 217...)

**MJ4 (ClasificacionIva):** tipo_operacion (NACIONAL|INTRACOMUNITARIA|IMPORTACION_NO_UE|EXPORTACION_NO_UE|EXENTA), tratamiento_iva (21|10|4|0_EXENTO|0_INTRA|0_EXPORTA|0_FACTURA|0_MAS_DUA), tipo_iva_soportado_repercutido (SOPORTADO|REPERCUTIDO), iva_clasificado (bool)

## 3. Minijuegos (10 total)

**MJ1 — RecepciónFacturas:** Valida campos, detecta errores, asigna producto_id (inferencia por keywords o selección manual con 6 botones). Solo válidas continúan.

**MJ2 — Balance:** Clasificar en Activo/Pasivo/Patrimonio/Ingresos/Gastos. Se cumple ACTIVO = PASIVO + PATRIMONIO. Si faltan categorías, se generan automáticamente.

**MJ3 — CuentasContables:** Asignar cuenta PGC según naturaleza. Activo: 300/217/218/430/572/570. Pasivo: 400/410/520. Patrimonio: 100/551. Ingresos: 700/705. Gastos: 600/623/629/621/640. Feedback verde/rojo.

**MJ4 — ClasificacionIva:** Dos pasos: (1) tipo operación (Nacional/Intracomunitaria/Importación/Exportación/Exenta), (2) tratamiento IVA (8 botones en 3 bloques). Mapeo concepto→IVA esperado documentado. Fallback por cuenta_pgc o por tipo.

**MJ5 — Conciliación Bancaria:** Emparejar movimientos bancarios con facturas. Drag & drop. Verde=conciliado, Rojo=error. Añade conciliado=true, fecha_conciliacion, movimiento_bancario_id.

**MJ6 — Inventario (FIFO):** Gestionar existencias por producto (6 productos). Compras crean lotes, ventas consumen FIFO. Lógica en FacturaManager, UI es capa de presentación. Persiste en `user://inventario.json`.

**MJ7 — Impuestos:** Calcular IVA soportado/repercutido. Seleccionar modelo (303/111) e importes. Añade modelo_presentado, importe_liquidacion.

**MJ8 — Nóminas:** Montar nómina por bloques (salario base, cotizaciones, IRPF, líquido). Añade nomina_generada=true, coste_empresa, liquido_empleado.

**MJ9 — Cierre Contable:** Cerrar cuentas de ingresos/gastos, traspasar resultado al patrimonio. Añade cierre_realizado=true, resultado_ejercicio.

**MJ10 — Auditoría:** Detectar errores en facturas/asientos/conciliaciones. Sistema genera errores típicos. Añade errores_detectados, auditoria_completada=true.

## 4. UI/UX (todos los MJs)

- **Estructura:** Control(root) → PanelFactura(arriba) → PanelAcciones(centro) → PanelFeedback(abajo opcional)
- **Colores:** Verde #4CAF50 (correcto), Rojo #E53935 (error), Azul #2196F3 (activo), Naranja #FB8C00 (coste), Verde claro #8BC34A (ingreso), Gris #BDBDBD (neutro)
- **Interacción:** Un clic = una acción, sin doble confirmación, facturas desaparecen al clasificarse, MJ avanza automáticamente al terminar
- **Accesibilidad:** Botón mínimo 120×40px, texto 14px, contraste 4.5:1
- **Escala:** Todos los MJs tienen `scale = Vector2(0.33, 0.33)` en nodo raíz

## 5. Botón Siguiente (obligatorio)

| Propiedad | Valor |
|-----------|-------|
| Nombre | `BotonSiguiente` |
| Tipo | `TextureButton` (con `Lbl_SiguienteTexto` Label hijo) |
| Posición | Abajo-derecha, siempre visible |
| Color/Textura | Asignar `texture_normal/pressed/hover` con tiles pixel art |
| Texto | "Siguiente →" (en Label hijo, fuente Monogram 20px) |
| Función | `_on_boton_siguiente_pressed()` |
| Comportamiento | Carga siguiente MJ o vuelve a main.tscn si es el último |
| Seguridad | No borra facturas ni altera datos contables |
| Helper | `_setup_next_button(btn)` en `MinigameBase.gd` — crea `Lbl_SiguienteTexto` si no existe y aplica fuente Monogram |

**Nota:** Todos los minijuegos deben llamar `_setup_next_button(boton_siguiente)` desde `_ready()` o `_ensure_next_button()`.

## 6. Pipeline y recompensas

**Orden fijo:** RecepcionFactura → Balance → CuentasContables → ClasificacionIva → ConciliacionBancaria → Inventario (ruteo centralizado en GameState)

Tras Inventario se evalúa día/semana:
- Viernes semana 3/6/9 → Impuestos → Nóminas → mapa
- Viernes semana 12 → Impuestos → Nóminas → CierreContable → mapa
- Viernes otras semanas → Nóminas → mapa
- Otro día → mapa

**Pipeline acumulativo:** por_validar → validados → clasificados → con_cuentas → con_iva → conciliados → inventariados → con_impuestos → con_nominas → para_cierre

**Recompensas:** 1er intento correcto=100€, acierto con fallos previos=50€, skip=25€, fallada(3er intento)=0€, Inventario=25€/factura

## 6b. Sistema de misiones (Quest System)

Cada semana tiene una **misión** que guía al jugador hacia el NPC correspondiente. El sistema está gestionado por `QuestManager` (autoload) con datos estáticos en `QuestData.gd`.

### Estructura de cada misión

| Componente | Descripción |
|:-----------|:------------|
| **Excusa de entrada** | Por qué el jugador tiene que ir a ese NPC. Nace del monólogo reflexivo de la semana anterior. |
| **Stages** | 3-4 pasos: entrar, hablar, inspeccionar, decidir. |
| **Triggers** | Cada stage se activa por un trigger físico (Area2D `QuestTrigger` en la escena) o por una elección de diálogo. |
| **Recompensa** | Al completar: clue, evidence, unlock del NPC como cliente. |

### Flujo semanal con misiones

```
LUNES:  QuestManager activa la misión de la semana automáticamente
		FreeRoamUI muestra destino + excusa en el HUD

SÁBADO: La puerta del NPC se desbloquea automáticamente
		(controlado por DoorTrigger: npc_id + required_week en el Inspector)
		Jugador pulsa Espacio en la puerta → DoorTrigger detecta NPC no desbloqueado
		→ Dispara SabadoEvento.tscn (overlay de diálogo narrativo)
		→ Sin transición de escena — el jugador se queda en Main.tscn
		→ Al completar: unlock_npc(), misión completada, pista añadida

A PARTIR DE AHÍ: La puerta funciona normal (transición a la escena NPC)

DOMINGO: Investigación (sistema existente vía teléfono, DomingoInvestigacion.tscn)
```

## 6c. Trama narrativa y sábados

**Sábado narrativo:** Ya NO se activa por teléfono. Se activa al pulsar Espacio en la puerta del NPC correspondiente (`DoorTrigger` con `npc_id` + `required_week`). El teléfono solo gestiona investigación de domingo y daily events entre semana.

Cada sábado tiene **6 escenas** en `SabadoEvento.tscn`:
| Escena | Tipo | Contenido |
|:------:|:----:|:----------|
| 0 | Entrada sensorial | Ambientación: olores, sonidos, texturas |
| 1 | Primera decisión | 3 choices con consecuencias (relación, peligro, pistas) |
| 2 | Revelación | El NPC muestra la pista clave de la semana |
| 3 | Segunda decisión | 3 choices. Uno avanza la misión. |
| 4 | Cierre | El NPC se despide. Último detalle. |
| 5 | MONÓLOGO REFLEXIVO | El jugador conecta la pista con el cuadro general. Explica por qué mañana toca ir al siguiente sitio. |

**Elecciones con impacto:** Cada choice puede incluir `add_relation`, `add_clue`, `peligro_points`, `add_npc_arc`, `advance_quest_stage`, `activate_quest`.

## 6d. Arcos narrativos (v4)

### Jugador (ex-aprendiz que se fue enfadado)

El jugador no vuelve "porque el abuelo ha desaparecido". Vuelve porque el abuelo le dejó **un puzzle** — el número 2147. Sabía que al jugador no podría resistirse.

- **Pasado:** El abuelo enseñó contabilidad al jugador. Fue su mentor. Pero el jugador pensó que el abuelo era un paranoico. Tuvieron una discusión. El jugador se fue. La última palabra fue una pelea.
- **Motivación inicial:** Ego. "Me dejó un acertijo. Voy a resolverlo."
- **Motivación real (descubierta en sem 5):** Dentro de la carpeta 2147 encuentras las notas de vigilancia de tu abuelo. Semanas anotando movimientos en el almacén del polígono. Él sabía. No estaba solo en su obsesión.
- **Sem 11 — Carta del abuelo:** Escondida al fondo del cajón secreto, bajo el Libro Diario, donde nadie la vio durante once semanas. No se revela hasta que el Tinta Azul roba el libro y el jugador mete la mano hasta el fondo. *"Gracias por terminar lo que empecé."* Es el único documento auténtico del abuelo.
- **Arco:** Ego → Curiosidad → Culpa → Determinación → Aceptación

**Las excusas de entrada en QuestData.gd deben reflejar esta relación**, no solo ser informativas.

### Antonio (socio fallido del abuelo)

Antonio y el abuelo montaron una **tienda de artesanía** hace 15 años. Quebró. El abuelo recuperó su inversión. Antonio lo perdió todo. Desde entonces, Antonio cree que el abuelo no confiaba en él.

- **Herida:** El abuelo trató a Antonio con paternalismo, no como a un igual. El préstamo personal fue una humillación disfrazada de ayuda.
- **Obsesión:** Demostrar que puede construir algo grande sin el abuelo. El museo y el fraude son su respuesta.
- **No es descuidado — es arrogante.** La nota «C. — 2147 — 309» no fue un error; fue un órdago para medir al jugador. Antonio quería saber si el aprendiz estaba a la altura del maestro.
- **Por qué cultiva la creencia de que retiene al abuelo:** El abuelo no es su prisionero — pero Antonio **cultiva esa ficción**. Que el pueblo crea que tiene poder le da autoridad. Si el abuelo aparece, dirá que lo liberó; si no, el miedo hace su trabajo. En el fondo sabe que el abuelo está fuera de su control, y eso le aterra.

El choice "Tú y mi abuelo fuisteis socios antes del museo, ¿verdad?" en sem 2 revela esta historia.

### Midpoint (semana 5 — Carlos): dos golpes

**Golpe 1 — Cuaderno de vigilancia del abuelo:** Dentro de la carpeta 2147, entre los papeles de Carlos, el jugador encuentra un cuaderno con la letra de su abuelo. Son semanas de anotaciones: fechas, horas, matrículas, movimientos en el almacén del polígono. Al final, una frase: "No es paranoia. Lo que vi es real. Y ellos lo saben." El jugador descubre que el abuelo no estaba solo en su obsesión.

**Golpe 2 — Reloj del abuelo:** Al salir de la ferretería, Sara espera al jugador en la puerta con el reloj. Apareció en la puerta de la pastelería esa mañana, dentro de un sobre sin nombre. Las agujas paradas: 3:47. Una mancha oscura en la correa. Una nota con su letra: "Lo siento." (La nota es auténtica del abuelo, no escrita por los antagonistas. La dejó dentro del reloj antes de irse. El Tinta Azul encontró el reloj al registrar el motel, y Carlos lo usó para sembrar miedo).

**Semana 7 (Roberto):** La IP externa sigue activa. Alguien usa el acceso del abuelo. El jugador no sabe si es él, quien lo retiene, o un tercero. Roberto confirma que la mancha en el reloj **es sangre real**. La nota "Lo siento" no era una despedida — era una advertencia. Esa noche, alguien hackea el servidor de Roberto en directo y deja un archivo: *"Deja de mirar."*

### Tema central: "La verdad no se encuentra. Se reconoce."

Aplicado en:
- Sem 1: Don Emilio: "Las cuentas guardan memoria"
- Sem 5 (midpoint): "No era paranoia. Lo que vi era real."
- Sem 8: Nota del abuelo: "07-2147-309 = M-309-07" — ya estaba todo escrito
- Sem 11: Carta del abuelo: "Cada vez que callaste... también."
- Sem 12: El jugador reconoce la verdad actuando

### Pregunta dramática: "¿Estás preparado para saber quién tenía razón?"

Implicita en sem 1. Explicita en sem 5 (midpoint). Respondida en sem 12.

### Arco del pueblo

| Sem | Fase | Síntoma |
|:---:|:-----|:--------|
| 1-2 | Confianza | Bienvenidas cálidas |
| 3-4 | Inquietud | "Algo raro pasa" |
| 5-7 | División | Midpoint. Unos quieren parar. Alguien hackea el servidor de Roberto. |
| 8-10 | Paranoia | Gente no habla por teléfono. Clientes se van. |
| 11 | Unión | Sara convoca. Todos van. |
| 12 | Enfrentamiento | El pueblo decide. |

**Eventos clave:** Sem 7 — Alguien hackea el servidor de Roberto en directo y deja un archivo con la advertencia "Deja de mirar". Sem 8 — Julia pierde un cliente de 10 años por "hablar demasiado".

**Semana 2: villano — Antonio (Museo).** Pack decoración propio en `Resources/Decoracion/Museo/`. Sin empleados ni nóminas. Desbloqueo exclusivo vía sábado.

**Semana 9: Laura (Rest. Japonés).** Personaje adicional sin facturas extra. Desbloqueo exclusivo vía sábado.

**Calendario semanal (sábado + domingo, 12 semanas):**

| Sem | Sábado (desbloqueo) | Domingo (investigación) |
|:---:|:--------------------|:------------------------|
| 1 | Don Emilio (Panadería) | Investigar panadería |
| 2 | **Antonio (Museo)** 🦹 | Investigar museo |
| 3 | Rosa (Cafetería) | Investigar cafetería |
| 4 | Sara (Pastelería) | Investigar pastelería |
| 5 | Carlos (Ferretería) | Investigar ferretería |
| 6 | Sandra (Gimnasio) | Investigar gimnasio |
| 7 | Roberto (Granja) | Investigar granja |
| 8 | Julia (Tienda Música) | Investigar tienda música |
| 9 | **Laura (Rest. Japonés)** 🆕 | **Investigar restaurante** |
| 10 | Sra. Chen (Bazar) | Investigar bazar |
| 11 | Héctor & Natalia (Huerta) | Investigar huerta |
| 12 | **Confrontación + cliffhanger** | **Post-créditos** |

**DomingoInvestigacion:** Minijuego narrativo que explora la pista del sábado. Muestra texto con palabras clave en cursiva (`[i]` BBCode). Al final, botón con la palabra clave para resolver. Sin impacto contable.

**Confrontacion.gd (semana 12):** Clímax con 3 ramas (exponer/negociar/encubrir). Incluye Barra de Peligro (0-10) que determina el tono de cada final. Si peligro está entre 4 y 10, se muestra una **escena de redención** opcional: recuerdo de la carta del abuelo (sem 11) + reflexión del jugador + 2 opciones.
- **Peligro 4-6:** redimirse → `peligro = 2` → cae a 2 → final **Exponer**
- **Peligro 7-8:** redimirse → `peligro = 4` → cae a 4 → final **Negociar**
- **Peligro 9-10:** redimirse → `peligro = 6` → cae a 6 → final **Negociar** (límite, diálogos más duros)

**Puente desde Mesa:** Si el jugador llega desde Btn_CerrarCaso en la Mesa de Investigación (sem12), Confrontacion muestra primero una narración de transición (*"Cierro la carpeta. Apago la lámpara. El pueblo está en silencio. Todos me esperan."*) antes de las ramas.

Integra flags `abuelo_rescatado`, `abuelo_chivo` y envío "ABUELO — URGENTE" como conexión al cliffhanger post-créditos.

**Post-créditos (semana 12 domingo):** Héctor descifra L-0-0-0-0-N: es una cuenta madre que pagaba al encargado de la gestoría. Se revela que el Tinta Azul no era un empleado — era un jefe infiltrado. La cuenta sigue activa. Vuelve al menú principal.

### Barra de Peligro

Nodo fijo `TextureProgressBar` (PeligroBar) en FreeRoamUI. Texturizable con tiles pixel art desde el Inspector. Solo visible cuando `player_peligro > 0`.

| Nodo | Ruta | Export | Propósito |
|:----|:-----|:-------|:----------|
| `PeligroBar` | `FreeRoamUI/PeligroBar` | `bar_bg` | Textura de fondo (`underrun_texture`) |
| `PeligroBar` | `FreeRoamUI/PeligroBar` | `bar_fill_verde` | Relleno 0-3 (riesgo bajo) |
| `PeligroBar` | `FreeRoamUI/PeligroBar` | `bar_fill_naranja` | Relleno 4-6 (riesgo medio) |
| `PeligroBar` | `FreeRoamUI/PeligroBar` | `bar_fill_rojo` | Relleno 7-10 (riesgo alto) |
| `PeligroIcon` | `FreeRoamUI/PeligroIcon` | `peligro_icon.texture` | Icono decorativo (TextureRect) |
| `Lbl_Peligro` | `FreeRoamUI/PeligroBar/Lbl_Peligro` | — | Texto "⚠X/10" con fuente Monogram |

- Escala cromática automática: verde (0-3), naranja (4-6), rojo (7-10)
- `tooltip_text`: "Indica el riesgo de que tu investigación quede incompleta."
- **Sin mensajes post-elección.** El color y la barra son el único feedback.
- El jugador descubre el significado por contexto y al llegar a la Confrontación (sem12).
- **Mide exposición pública**, no negligencia. Opción A = Auditor Silencioso (pruebas frías, bajo perfil). Opción B = Agitador Local (ruido, redes vecinales, te ven venir).

### Tinta Azul (falso encargado de gestoría)

El responsable de las correcciones en tinta azul **nunca fue empleado de la gestoría**. Era un **infiltrado** enviado por alguien por encima de Antonio/Carlos. Su trabajo: alterar documentos, normalizar anomalías, borrar el rastro contable. Las correcciones en azul no son pistas para el jugador — son **intentos de destruir las pruebas que el abuelo dejó**.

El abuelo descubre en 2025 que su rastro está siendo deshecho. Alguien está reescribiendo los mismos documentos que él ha estado vigilando durante años. Ese es el trigger de su desaparición: no porque completara el dossier, sino porque **alguien estaba borrándolo**.

**En el juego:** El jugador descubre las correcciones azules y al principio cree que son pistas. La revelación progresiva (sem5–10) es que el azul no revela — oculta. La escritura indentada que el jugador encuentra bajo la corrección NO es un mensaje dejado a propósito — es el residuo del original que la corrección no pudo ocultar.

**Nunca fue empleado de la gestoría:** Llegó al pueblo meses antes de que el abuelo desapareciera, haciéndose pasar por un inspector de Hacienda destinado a revisar las subvenciones del polígono. Mostró una placa, revisó facturas, y nadie cuestionó su presencia. El abuelo descubrió que no era un inspector real — era un infiltrado — y eso detonó su huida. Cuando el abuelo desapareció, el falso inspector se quedó unos días más para mantener las apariencias y luego se fue.

**Sigue entrando en la oficina (sem10-11):** Conservó las llaves que copió durante su infiltración. Durante meses entró de noche, registrando la oficina a oscuras, buscando el Libro Diario que sabía que existía pero no encontraba. El abuelo lo escondió demasiado bien — en el cajón secreto que solo le enseñó al jugador. En sem11, al ver los movimientos digitales de H&N y la red de Sara, supo que el jugador lo había encontrado. Entró a contrarreloj. Las marcas de palanca en la ventana de la cocina delatan las prisas. El cajón secreto está entreabierto. El Libro Diario ha desaparecido.

**La carta del abuelo:** El abuelo había dejado algo más en ese cajón. La carta no estaba dentro del libro — estaba **debajo**, encajada al fondo del cajón, oculta por el peso del libro durante once semanas. El jugador nunca había metido la mano hasta el final del cajón. El Tinta Azul robó a oscuras y no la vio. Cuando el jugador, al confirmar el vacío, mete la mano hasta el fondo, encuentra el sobre.

**Nota final (post-créditos):** Héctor descifra el código L-0-0-0-0-N: es una cuenta madre que pagaba al encargado de la gestoría. Se revela que el Tinta Azul no era un empleado — era un jefe infiltrado de la trama exterior. Llegó al pueblo dos años antes que el jugador, borró cada rastro de los Gómez, y siguió entrando en la oficina incluso después de que el jugador se instalara. La cuenta sigue activa.

| Nivel | Significado | Final resultado |
|:-----:|:------------|:---------------:|
| 0-3 | Investigaste a fondo | Abuelo: "Sabía que vendrías." |
| 4-6 | Aceptaste algunas explicaciones sin verificar | Abuelo: "Siempre fui íntegro. Esperaba lo mismo de ti." |
| 7-10 | Dejaste pasar demasiadas cosas | Abuelo: "Antonio me usó. Ahora todo el mundo cree que fui yo." |

### FreeRoamUI (HUD unificado)

CanvasLayer persistente (layer 10) que reemplaza al antiguo MoneyHUD. Presente en Main.tscn y Oficina.tscn.

```
┌─────────────────────────────────────────────────────────────┐
│  € 1200    [📋] [📖] [🔍]   ⚠ Peligro: ████░░░░ 4/10  [⚙] │
│                → Panadería — Don Emilio te espera            │
└─────────────────────────────────────────────────────────────┘
```

| Botón | Función |
|:------|:--------|
| 📋 Btn_Quest | Muestra misión activa + diario de misiones (`QuestJournalUI.tscn`) |
| 📖 Btn_Libro | Abre Libro Diario (contabilidad) |
| 🔍 Btn_Investigar | Abre Mesa de Investigación (`MesaInvestigacion.tscn`) — pistas por semana con filtros |
| ⚙ Btn_Menu | Menú de pausa |

Se oculta durante minijuegos, eventos narrativos, decoración, tienda.

### Mesa de Investigación

Overlay accesible desde botón 🔍. Muestra pistas recolectadas agrupadas por semana. Filtros: Todas / Documentos / Testigos / Digitales. Contador de pistas. Semanas sin completar en gris.

**Semana 12:** Aparece el botón **Btn_CerrarCaso** ("Cerrar el caso →"):
- Cuenta semanas 1-11 completadas. Si < 8, muestra advertencia y permite cerrar débilmente (forzando `confrontacion_debil = true`) o seguir investigando.
- Si ≥ 8, setea `confrontacion_lista = true`, `cerrar_caso_desde_mesa = true`, y carga `Confrontacion.tscn` directamente.
- Confrontacion detecta `cerrar_caso_desde_mesa` y muestra una narración de transición antes de las ramas.

### Archivos del sistema narrativo

| Archivo | Rol |
|---------|-----|
| `scripts/SabadoNarrativeData.gd` | Datos estáticos de 12 semanas (sábado 6-7 escenas + domingo) con choices, `peligro_points`, `advance_quest_stage`. Sem7: escena extra vuelta a granja tras hackeo. Sem10: Sra. Chen revela falso inspector de Hacienda. Sem11: carta descubierta al fondo del cajón vacío. |
| `scripts/DailyEventData.gd` | Daily events entre semana con `peligro_points` |
| `scripts/ContextDialogueData.gd` | Diálogos contextuales para NPCs ya desbloqueados: ~70 frases únicas, 1 por NPC/semana, sin spoilers. |
| `scripts/QuestManager.gd` | Autoload: ciclo de vida de misiones (unlock, stage advance, complete, persistencia) |
| `scripts/QuestData.gd` | Datos de 12 misiones con excusas, stages, triggers, on_complete rewards. Sem12: stages "revisar_mesa" y "cerrar_caso" con hints. |
| `scripts/QuestTrigger.gd` | Area2D en escenas NPC para avanzar stages de misión |
| `scripts/FreeRoamUI.gd` | HUD unificado con money, quest, date, peligro bar, botones |
| `scenes/UI/FreeRoamUI.tscn` | Escena del HUD |
| `scripts/MesaInvestigacion.gd` | Overlay de pistas recolectadas con filtros. Sem12: Btn_CerrarCaso con protección <8 semanas (permite débil), carga Confrontacion. Pistas sem11 protegidas del wipe. |
| `scenes/UI/MesaInvestigacion.tscn` | Escena del tablón de pistas |
| `scenes/Narrative/SabadoEvento.tscn` | Escena UI del diálogo narrativo (sábado) |
| `scripts/SabadoEvento.gd` | Controlador: reproduce escenas, choices, `peligro_points`, quest hooks |
| `scenes/Narrative/DomingoInvestigacion.tscn` | Escena de investigación (domingo) |
| `scripts/DomingoInvestigacion.gd` | Controlador: muestra pistas en cursiva, botón palabra clave |
| `scenes/Narrative/Creditos.tscn` | Escena de créditos + cliffhanger (semana 12 domingo) |
| `scripts/Creditos.gd` | Controlador: créditos → cliffhanger → menú |
| `scripts/DoorTrigger.gd` | Control de puertas: `npc_id` + `required_week`, bloqueo si semana < required, dispara SabadoEvento si no desbloqueado. Si NPC ya desbloqueado y es de semana anterior, muestra diálogo contextual (ContextDialogueData.gd) antes de la transición. |
| `scripts/TelefonoTrigger.gd` | Solo investigación domingo + daily events. Ya NO dispara SabadoEvento en sábado. |
| `scripts/Confrontacion.gd` | Clímax semana 12: 3 ramas, redención escalonada (4-6→2, 7-8→4, 9-10→6), Antonio confiesa nota fue órdago, Carlos confiesa origen sangre, puente narrativo desde Mesa, cliffhanger |
| `scripts/GameState.gd` | `quest_flags`, `player_peligro`, `abuelo_rescatado`, `abuelo_chivo` en save/load |

**NPCClient:** Desbloqueo solo vía narrativa (sábado → DoorTrigger → SabadoEvento → unlock_npc). Sin `spend_money`. Si no desbloqueado: "Todavía no es el momento". Si desbloqueado: "Ya eres cliente". El dinero se usa solo para decoración.

## 7. Calendario y progresión

- 1 semana real = 1 mes contable. 12 semanas = año fiscal
- MJ1–MJ6 desbloqueados desde día 1. Loop diario: MJ1→MJ2→MJ3→MJ4→MJ5→MJ6 (sin volver al mapa)
- Quota base: 8 facturas/día + extras de NPCs desbloqueados + nóminas (lunes)
- Facturas base por día: **8** (FacturaManager._compute_quota), no 10 como decía versión anterior

## 8. Debug Console (F12)

| Comando | Efecto |
|---------|--------|
| `/dia N` | Salta al día N |
| `/dinero N` | Establece saldo |
| `/dar N` | Añade N€ |
| `/desbloquear todo` | Desbloquea todos los MJs |
| `/desbloquear MJ` | Desbloquea MJ concreto |
| `/facturas N` | Genera N facturas extra |
| `/semana N` | Salta a semana N |
| `/ahora` | Muestra día/mes/trimestre |
| `/total` | Estado global |
| `/libro` | Libro Diario |
| `/ayuda` | Lista comandos |

## 9. Arquitectura de escenas

**Main.tscn (mapa exterior):** Node2D, 5 TileMapLayer (Suelo/Agua/Edificio/Mobiliario/Objetos), tileset 48×48, PlayerSpawn, FreeRoamUI, MinigamesContainer, PuertaOficina (Area2D + DoorTrigger), 11 puertas NPC con `npc_id` + `required_week`

**Oficina.tscn (interior):** Node2D, 4 TileMapLayer interiores, Decoracion/ contenedor, PlayerSpawn, PuertaSalida (vuelve a Main), áreas trigger (RecepcionFactura, Shop, Sleep, etc.), FreeRoamUI, MinigamesContainer

**SceneManager (autoload):** `transition_to(scene_path, spawn_point)` — reparentea el Player entre escenas sin perder estado. Guarda flag `_transitioning` para evitar dobles transiciones.

**DoorTrigger (Area2D):** Ahora incluye `npc_id` + `required_week`. Si el NPC ya está desbloqueado → muestra diálogo contextual (`ContextDialogueData.gd`) con una frase semanal única y luego transición normal. Si no está desbloqueado y `semana >= required_week` → dispara SabadoEvento (sin transición). Si `semana < required_week` → puerta bloqueada, sin interacción.

**Autoloads:** GameState, FacturaManager, InteractionManager, TimeManager, DecorationManager, SceneManager, QuestManager. MinigameBase es script compartido (no autoload).

## 10. Clientes NPC (11)

| # | NPC | Negocio | Semana | +Fact/día | Empleados |
|---|-----|---------|:------:|:---------:|:---------:|
| 1 | Don Emilio | Panadería "El Horno" | 1 | +3 | Valero, Mercedes |
| 2 | **Antonio** | **Museo** | **2** | **+0** | **(ninguno)** |
| 3 | Rosa Moreno | Cafetería "La Rosa" | 3 | +3 | Javier, Pilar, Manuel |
| 4 | Sara | Pastelería "Delicias" | 4 | +2 | Marta, Cristina, Eva |
| 5 | Carlos Mendoza | Ferretería "Mendoza S.L." | 5 | +3 | Diego, Isabel, Óscar, Raúl |
| 6 | Sandra López | Gimnasio "Fuerza Total" | 6 | +2 | Nuria, David |
| 7 | Roberto | Granja "El Roble" | 7 | +2 | Vicente, Julián, Carmen |
| 8 | Julia | Tienda "Música y Acordes" | 8 | +2 | Alejandro, Teresa |
| 9 | **Laura** | **Restaurante Japonés** | **9** | **+0** | **Takeshi, Yuki** |
| 10 | Sra. Chen | Bazar "Oriente Express" | 10 | +3 | Wei, Ling |
| 11 | Héctor & Natalia | "Huerta Fresca" (online) | 11 | +3 | Pablo |

**Implementación:** `NPCClient.gd` (reemplaza don_emilio.gd), `NegocioTemplate.tscn` reutilizable, 11 escenas en `scenes/NPCs/`. Desbloqueo estrictamente narrativo (sábado). El jugador ya no paga por desbloquear NPCs — el dinero se usa solo para decoración.

**Mapeo NPC→Pack decoración (usa nombres de carpeta de Resources/Decoracion/):**

| NPC | Pack | NPC | Pack |
|-----|:----:|-----|:----:|
| Don Emilio | Panaderia | Roberto | Granja |
| **Antonio** | **Museo** | Julia | TiendaMusica |
| Rosa | Cafeteria | Sra. Chen | Bazar |
| Sara | Pasteleria | Héctor & Natalia | Huerta |
| Carlos | Ferreteria | Sandra | Gimnasio |
| **Laura** | **RestauranteJapones** | | |

## 11. Sistema de Decoración

**Archivos:** DecorationManager.gd (autoload, catálogo), DecorationShopUI.gd (tienda), DecorationModeUI.gd (colocación), DecoracionButton.gd (DecoLayer), DecoracionLoader.gd (carga items), 3 escenas (.tscn)

**Tienda (DecorationShopUI):** Full-screen, pestañas por pack, grid 4×1 (viewport 360p), items 50€, botón X para cerrar. State memory: recuerda pack/página por escena (static var _saved_state con scene instance ID).

**Modo Colocación (DecorationModeUI):** Panel transparente (StyleBoxEmpty), pestañas de capa (Suelo/Pared/Muebles/Objetos) con z-index, pestañas de pack (solo comprados), grid 4×1. Click→ghost sprite→coloca con snap 48×48. Click derecho elimina. Rojo si posición bloqueada (solo capa Mobiliario). State memory igual.

**DecoLayer (DecoracionButton.gd):** CanvasLayer con botón "Decorar" flotante en escenas decorables (Panaderia + 8 NPCs, Oficina, Main).

**Persistencia:** `user://decorations.json` (packs, items comprados, colocados). Estado de UI NO se persiste a disco.

## 12. Fuentes

El proyecto usa dos fuentes pixel art:

| Fuente | Archivo | Uso | Licencia |
|:-------|:--------|:----|:---------|
| **Monogram Extended Italic** | `Resources/Fonts/monogram-extended-italic.ttf` | Texto general, UI, botones, etiquetas | CC0 (dominio público) |
| **Press Start 2P** | `Resources/Fonts/PressStart2P.ttf` | Títulos de menú, encabezados importantes | SIL OFL |

**Aplicación:**

- **Monogram** se aplica como fuente global en Proyecto → Ajustes → Gui → Theme → Custom Font (FontVariation con `font_data` apuntando al .ttf)
- **Press Start 2P** se aplica por nodo individual usando `add_theme_font_override("font", font)` desde `MinigameBase.gd` (función `_apply_title_font()`)

Helpers disponibles en `MinigameBase.gd`: `_apply_pixel_font(control, "monogram"|"press_start", size)`, `_apply_monogram_to_labels(parent, size)` (aplica Monogram recursivamente a todos los Labels y añade StyleBoxTexture tile), `_add_label_bg(label)` (añade StyleBoxTexture con tile + bordes 4px), `_make_tb_label(tb, name)` (crea Label hijo en TextureButton), `_apply_button_bgs(parent)` (aplica bg a todos los TextureButton y Button), `_apply_panel_bgs(parent)` (aplica bg a todos los Panel). Exports: `label_bg_texture/left/center/right` para labels, `tex_btn_bg_*` para TextureButton (normal/hover/pressed), `btn_bg_*` para Button (normal/hover/pressed), `panel_bg_texture/left/center/right` para Panel, cada uno con su propio tile único o 3 tiles left/center/right.

**Descarga:**
- Monogram: https://datagoblin.itch.io/monogram (bajar `monogram-extended-italic.ttf`)
- Press Start 2P: Google Fonts o https://fonts.google.com/specimen/Press+Start+2P

## 13. Label y Button Backgrounds (StyleBoxTexture 9-slice)

Todos los Labels y TextureButton de los minijuegos pueden recibir fondos tile pixel art configurados desde el Inspector del nodo raíz. El sistema soporta **tile único** (stretch) o **3 tiles** (left + center + right combinados en runtime para 9-slice horizontal).

### Labels (`_apply_monogram_to_labels` + `_add_label_bg`)

| Export | Uso |
|--------|-----|
| `label_bg_texture` | **Fallback** — tile único, se estira al tamaño del Label |
| `label_bg_left` | Tile izquierdo (borde fijo, ej. 48×48) |
| `label_bg_center` | Tile centro (se repite horizontalmente) |
| `label_bg_right` | Tile derecho (borde fijo, ej. 48×48) |

**Reglas:**
- Si `left+center+right` están seteados → se combinan en runtime (`Image.blit_rect`) en una tira horizontal. `StyleBoxTexture` con `texture_margin_left/right` = ancho del tile lateral y `content_margin = 4` para padding del texto. `axis_stretch_horizontal = TILE`, `vertical = STRETCH`.
- Si solo `label_bg_texture` está seteado → `StyleBoxTexture` con `texture_margin = 4` (padding simple, stretch total).
- Si nada → no se añade fondo.
- Se llaman `_apply_monogram_to_labels(self)` + `_add_label_bg(child)` automáticamente desde cada `_ready()` de minijuego.
- **No aplica** a Labels con nombre `Lbl_Valor` o `Lbl_SiguienteTexto` (son hijos de TextureButton, su fondo lo gestiona el botón).

### Buttons (`_apply_button_bgs` + `_add_txr_btn_bg` / `_add_btn_std_bg`)

Dos tipos de botón, cada uno con su propio set de exports (3 estados × 4 exports = 12 exports por tipo):

| Tipo | Export prefix | Ejemplo tile único | Ejemplo 3 tiles |
|------|:-------------:|:------------------:|:---------------:|
| **TextureButton** | `tex_btn_bg_` | `tex_btn_bg_normal` | `tex_btn_bg_normal_left/center/right` |
| **Button** | `btn_bg_` | `btn_bg_normal` | `btn_bg_normal_left/center/right` |

**Para `TextureButton` (3 estados, 12 exports):**

| Estado | Tile único | 3 tiles (9-slice) |
|--------|-----------|-------------------|
| Normal | `tex_btn_bg_normal` | `tex_btn_bg_normal_left/center/right` |
| Hover | `tex_btn_bg_hover` | `tex_btn_bg_hover_left/center/right` |
| Pressed | `tex_btn_bg_pressed` | `tex_btn_bg_pressed_left/center/right` |

**Para `Button` (3 estados, 12 exports):**

| Estado | Tile único | 3 tiles (9-slice) |
|--------|-----------|-------------------|
| Normal | `btn_bg_normal` | `btn_bg_normal_left/center/right` |
| Hover | `btn_bg_hover` | `btn_bg_hover_left/center/right` |
| Pressed | `btn_bg_pressed` | `btn_bg_pressed_left/center/right` |

**Reglas por estado (TextureButton vs Button):**

- **TextureButton con 3 tiles (`left+center+right`)** → combino strip, creo `NinePatchRect` como hijo (nombre `_NPR_normal/hover/pressed`) con `patch_margin_left/right` = ancho del tile lateral y `stretch_mode = TILE` (9-slice real). Tres NPR por botón, visibilidad intercambiada por señales `mouse_entered/exited/button_down/up` conectadas desde `_ensure_npr_signals()`. El TextureButton no usa `texture_*` para estos estados.
- **TextureButton con tile único** → asigna directo a `texture_{state}` (stretch simple).
- **Button con 3 tiles** → combino strip, `StyleBoxTexture` con 9-slice vía `add_theme_stylebox_override(state, sb)`.
- **Button con tile único** → crea `StyleBoxTexture` con stretch (Button no tiene `texture_*`).
- **Sin exports** → no se toca.

### Panels (`_apply_panel_bgs` + `_add_panel_bg`)

| Export | Uso |
|--------|-----|
| `panel_bg_texture` | **Fallback** — tile único, stretch |
| `panel_bg_left` | Tile izquierdo (borde fijo) |
| `panel_bg_center` | Tile centro (se repite) |
| `panel_bg_right` | Tile derecho (borde fijo) |

**Reglas:** Igual que Labels. Si `left+center+right` seteados → 9-slice combinado. Si solo `panel_bg_texture` → stretch. Si nada → no se toca. Se aplican vía `add_theme_stylebox_override("panel", sb)`.

**Auto‑aplicación:**
- `_apply_button_bgs(self)` recorre recursivamente todos los hijos y aplica bg a cada `TextureButton` y `Button`.
- `_apply_panel_bgs(self)` recorre recursivamente todos los hijos y aplica bg a cada `Panel`.
- Se llaman desde cada `_ready()` de minijuego tras `_apply_monogram_to_labels(self)`.
- Sobrescribe cualquier estilo que el nodo tuviera previamente en el editor (asignación por código).

### Flujo completo en `_ready()` de cada minijuego

```gdscript
_apply_monogram_to_labels(self)   # 1. Labels: Monogram + bg tile
_apply_button_bgs(self)           # 2. Buttons: bg tile (9-slice o único)
_apply_panel_bgs(self)            # 3. Panels: bg tile
_apply_title_font(nodo, size)     # 4. Opcional: Press Start 2P en títulos
```

### Key technical details (Godot 4)

- La combinación de 3 tiles se hace en `_get_combined_strip()` / `_get_tex_btn_strip()` / `_get_btn_std_strip()` / `_get_panel_combined_strip()` usando `Image.create(w, h)`, `blit_rect()` para pegar left/center/right, y `ImageTexture.create_from_image()`.
- Cache: `_combined_strip` (una para labels), `_tex_btn_strip_cache[state]` (una por estado TextureButton), `_btn_std_strip_cache[state]` (una por estado Button), `_panel_combined_strip` (una para Panels).
- **Labels/Buttons/Panels** usan `StyleBoxTexture` con `texture_margin_left/right` para 9-slice. `set_content_margin(SIDE_LEFT, 4)` define el **padding interno** entre el borde y el contenido. `axis_stretch_horizontal = TILE`, `vertical = STRETCH`.
- **TextureButton** usa `NinePatchRect` como hijo con `patch_margin_left/right` para 9-slice real. Tres NPR por botón (normal/hover/pressed) con visibilidad intercambiada por señales. `NinePatchRect.AXIS_STRETCH_MODE_TILE` para el centro (Godot 4.6+).
- El tamaño del NPR se sincroniza con el padre via `resized` signal (conectado en `_ensure_npr_signals`). Si el botón ya tiene tamaño al crearse, se asigna directo; si no, `_on_tex_btn_npr_resized(btn)` lo actualiza cuando el layout del contenedor se resuelve.
- `_apply_button_bgs()` usa `call_deferred` para ejecutarse después de que todos los layouts de contenedores (HBoxContainer, etc.) estén resueltos. Esto evita que los NPRs se creen con `size.y = 0`.
- `_add_txr_btn_bg()` fuerza `size_flags_vertical |= SIZE_FILL` si el padre es un `Container`, asegurando que el TextureButton herede la altura del contenedor en vez de quedar con `size.y = 0`.

## 14. Convenciones de código Godot 4

- `String.get_baseline()` no existe, usar `get_basename()`
- `TextureRect.EXPAND_KEEP_ASPECT_CENTERED` no existe, usar `STRETCH_KEEP_ASPECT_CENTERED`
- Scripts que extienden Node2D no pueden declarar `var area: Area2D = self` (usar tipado dinámico)
- Autoloads con prefijo `*` para carga temprana
- `is_instance_valid()` antes de operar con nodos liberados
- `call_deferred()` para operaciones post-escena
- **Todos los botones en minijuegos son `TextureButton`** (no `Button`) para permitir texturas tile pixel art. El texto se muestra mediante un `Label` hijo (`Lbl_Valor` o `Lbl_SiguienteTexto`).
- **Scripts drag:** `ReorderButton.gd`, `ClasificacionBotones.gd`, `DragButton.gd`, `DropButton.gd` extienden `TextureButton` y guardan su texto en `var _label_text: String` para compatibilidad (TextureButton no tiene propiedad `text`). Usar `set_label_text()` / `get_label_text()` para leer/escribir.
- **Botón dinámico:** Usar `TextureButton.new()` + `_make_tb_label(btn)` (helper en MinigameBase) en lugar de `Button.new()`. No usar `btn.text`.
- **Type hints:** No usar `: Button` en variables o parámetros; usar tipado dinámico o `TextureButton`.

## 15. Bugs conocidos y simplificaciones

- **30.1:** `_resolve_naturaleza_iva()` clasifica IVA solo por naturaleza (INGRESO→REPERCUTIDO, resto→SOPORTADO). Simplificación aceptable, campo es metadato interno.
- **30.2:** Validación multi-cuenta en CuentasContables solo contra `cuenta_esperada` de FacturaManager. En práctica siempre está definida.
- **30.3:** Facturas nunca se destruyen (regla fundamental).
- **30.4:** Sprite del player tiene scale 1.6 por padding del asset. No modificar — ver Regla 7.
- **30.5:** Camera2D zoom = 0.7 para viewport 640×360 (ajustado 2026-05-26). No modificar — ver Regla 7.

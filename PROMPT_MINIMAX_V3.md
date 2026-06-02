# PROMPT PARA MINIMAX V3 — CONTA SEGUIDO VX TRAMA 2.0

## 🎯 OBJETIVO
Construir el mapa exterior del pueblo en Main.tscn y aplicar pixel art a los 10 minijuegos.

---

## 📐 CONFIGURACIÓN GLOBAL (NO MODIFICAR)
- Viewport: 640×360, expandido a 1280×720, `canvas_items` + `expand`
- Renderer: `gl_compatibility`
- Tile size base: **48×48 px**
- Root de minijuegos: `scale = Vector2(0.33, 0.33)`
- Player sprite: `scale = 1.6` (padding del asset)
- **NO** modificar: escala, zoom, layout_mode, anchors, stretch, mouse_filter

---

## 🗺️ MAPA — Capas TileMapLayer en Main.tscn

Crear **5 capas** en Main.tscn (las que no existen hay que crearlas):

| Capa | TileSet | Z-index | Uso |
|------|---------|:-------:|-----|
| `Suelo` | `res://tileset_terreno.tres` (nuevo) | 0 | Hierba, calles, aceras, adoquín |
| `Agua` | `res://tileset_terreno.tres` | 1 | Río, lago |
| `Edificio` | `res://tileset_edificios.tres` (nuevo) | 2 | Todos los edificios |
| `Mobiliario` | `res://tileset_objetos.tres` (nuevo) | 3 | Árboles, farolas, bancos |
| `Objetos` | `res://tileset_objetos.tres` | 4 | Flores, señales, papeleras |

**REGLAS DE OPTIMIZACIÓN:**
- NO pintes Suelo debajo de Edificios (no se ve)
- NO pintes Mobiliario debajo de Edificios (no se ve)
- Pinta solo lo visible. Capas ociosas = draw calls innecesarios
- 5 capas máximo. No crear más.

---

### 📐 MAPA DE REFERENCIA — Grid 16×16 bloques

Cada bloque = **3×3 tiles** = 144×144 px. Mapa total ≈ **48×48 tiles** = 2304×2304 px.

```
     0   1   2   3   4   5   6   7   8   9  10  11  12  13  14  15

 0:  BM  BM  ·   ·   ·   ·   CO  CO  ·   ·   GR  GR  o   o   ·   ~
 1:  BM  BM  ·   ·   ·   ·   CO  CO  ·   ·   GR  GR  ·   ·   ·   ~
 2:  ·   ·   ·   ·   ·   ·   ·   ·   ·   ·   ·   ·   ·   ·   ·   ~
 3:  ·   ·   FE  FE  ·   AY  AY  ·   ·   BZ  BZ  ·   ·   ·   ·   ~
 4:  ·   ·   FE  FE  ·   ·   ·   ·   ·   BZ  BZ  ·   ·   ·   ·   ~
 5:  ·   ·   ·   IG  IG  ·   ++  ++  ·   ·   ·   PN  PN  ·   ·   ~
 6:  ·   ·   ·   ·   ·   ·   GE  GE  TD  ·   ·   PN  PN  ·   ·   ~
 7:  ──── CALLE MAYOR (3 tiles ancho) ───────────────── ·   ~
 8:  ·   MU  MU  ·   ·   ·   ·   ·   ·   CF  CF  PS  PS  ·   ·   ~
 9:  ·   MU  MU  ·   ·   ·   ·   ·   ·   CF  CF  PS  PS  ·   ·   ~
10:  HU  HU  ·   ·   ·   ·   HO  HO  ·   ·   ·   ·   ·   ·   ·   ~
11:  HU  HU  ·   ·   ·   ·   HO  HO  ·   PL  PL  ·   ·   ·   ·   ~
12:  TM  TM  ·   ·   AL  AL  ·   ·   ·   BO  BO  RJ  RJ  ·   ·   ~
13:  TM  TM  ·   ·   AL  AL  ·   ·   ·   BO  BO  RJ  RJ  ·   ·   ~
14:  @   @   GI  PI  PI  ·   MO  MO  ·   ·   ·   ·   ·   ·   ·   ~
15:  #   #   GI  PI  PI  ·   *   *   ·   ·   ·   ·   ·   ·   ·   ~
```

**Leyenda de edificios (3×3 tiles = 1 bloque):**

| Código | Edificio | Semana |
|:------:|----------|:------:|
| BM | Base Militar | — |
| CO | Colegio | — |
| GR | **Granja** (Roberto) | **7** |
| FE | **Ferretería** (Carlos) | **5** |
| AY | Ayuntamiento | — |
| BZ | **Bazar** (Sra. Chen) | **10** |
| IG | Iglesia | — |
| ++ | Plaza Mayor (adoquín + fuente) | — |
| PN | **Panadería** (Don Emilio) | **1** |
| GE | **GESTORÍA** (oficina jugador) | — |
| TD | Tienda (decoración) | — |
| MU | **Museo** (Antonio 🦹) | **2** |
| CF | **Cafetería** (Rosa) | **3** |
| PS | **Pastelería** (Sara) | **4** |
| HU | **Huerta** (Héctor&Laura) | **11** |
| HO | Hospital | — |
| PL | Policía | — |
| TM | **Tienda Música** (Julia) | **8** |
| AL | Almacén/Polígono (clave trama) | — |
| BO | Bomberos | — |
| RJ | **Rest. Japonés** (Laura) | **9** |
| GI | **Gimnasio** (Sandra) | **6** |
| PI | Piscina Municipal | — |
| MO | Motel/Hostal | — |
| @ | Player Spawn | — |
| # | Casas genéricas | — |
| o | Lago | — |
| ~ | Río | — |
| * | Campos cultivo | — |
| `·` | Hierba | — |
| `—` | Calle / carretera | — |

---

### 🚪 Puertas NPC existentes en Main.tscn (ya colocadas, reubicar)

Cada `Puerta{NPC}` (Area2D + DoorTrigger.gd) + su `W{N}_{NPC}` (PhysicalVisitTrigger.gd):

| Puerta | npc_id | required_week | Posición grid (bloque) | Tile aprox |
|--------|--------|:-------------:|:----------------------:|:----------:|
| PuertaPanaderia | don_emilio | 1 | (11, 5-6) → frente sur | (33, 15-18) |
| PuertaMuseo | antonio | 2 | (1, 8-9) → frente sur | (3, 24-27) |
| PuertaCafeteria | rosa | 3 | (9, 8-9) → frente sur | (27, 24-27) |
| PuertaPasteleria | sara | 4 | (12, 8-9) → frente sur | (36, 24-27) |
| PuertaFerreteria | carlos | 5 | (2, 3-4) → frente sur | (6, 9-12) |
| PuertaGimnasio | sandra | 6 | (2, 14-15) → frente sur | (6, 42-45) |
| PuertaGranja | roberto | 7 | (11, 0-1) → frente sur | (33, 0-3) |
| PuertaTiendaMusica | julia | 8 | (0, 12-13) → frente este | (0, 36-39) |
| PuertaRestauranteJapones | laura | 9 | (12, 12-13) → frente sur | (36, 36-39) |
| PuertaBazar | sra_chen | 10 | (10, 3-4) → frente sur | (30, 9-12) |
| PuertaHuerta | hector_laura | 11 | (0, 10-11) → frente este | (0, 30-33) |
| PuertaOficina | — | — | (6, 6) → frente sur | (18, 18) |
| PuertaTienda | — | — | (8, 6) → frente sur | (24, 18) |

**PhysicalVisitTrigger correspondientes** (misma posición, `visit_week` = `required_week`, `visit_day` ver en Main.tscn actual):

| Trigger | visit_week | visit_day |
|---------|:----------:|:---------:|
| W1_Panaderia | 1 | — |
| W2_Panaderia | 2 | — |
| W3_Cafeteria | 3 | 3 |
| W4_Pasteleria | 4 | 1 |
| W5_Ferreteria | 5 | 1 |
| W6_Gimnasio | 6 | 3 |
| W7_Granja | 7 | 3 |
| W8_TiendaMusica | 8 | 1 |
| W9_Restaurante | 9 | 3 |
| W10_Bazar | 10 | 3 |
| W11_Huerta | 11 | 4 |
| W12_Cafeteria | 12 | 2 |

Cada trigger se coloca **junto a su puerta**, 1-2 tiles de distancia para evitar solapamiento de colisiones.

---

### 🔧 Láminas en `Resources/Exterior/` (34 PNGs)

| Lámina | Tamaño | Tiles | Nota |
|--------|:------:|:-----:|------|
| `1_Terrains_48x48.png` | 1536×1104 | 32×23 | ✅ |
| `1_Terrains_and_Fences_48x48.png` | 1536×3552 | 32×74 | ✅ |
| `2_City_Terrains_48x48.png` | 2832×4944 | 59×103 | ⚠️ Ancho no estándar |
| `2_Fences_48x48.png` | 1536×816 | 32×17 | ✅ |
| `3_City_Props_48x48.png` | 1536×10752 | 32×224 | ✅ |
| `3_Props_and_Buildings_48x48.png` | 1536×6720 | 32×140 | ✅ |
| `4_Crops_48x48.png` | 960×1824 | 20×38 | ⚠️ Ancho distinto |
| `4_Generic_Buildings_48x48.png` | 1536×9600 | 32×200 | ✅ |
| `5_Floor_Modular_Buildings_48x48.png` | 1536×12432 | 32×259 | ✅ |
| `5_Fruit_Trees_48x48.png` | 1200×2256 | 25×47 | ⚠️ Ancho distinto |
| `6_Garage_Sales_48x48.png` | 1536×1824 | 32×38 | ✅ |
| `6_Trees_32x32.png` | 2400×9312 | — | ❌ **Escalar de 32×32 a 48×48** o tratarla con tile_size=32 |
| `7_Pickup_Items_48x48.png` | 672×480 | 14×10 | ✅ Pequeña |
| `7_Villas_48x48.png` | 1536×2736 | 32×57 | ✅ |
| `8_Worksite_48x48.png` | 1536×960 | 32×20 | ✅ |
| `9_Shopping_Center_and_Markets_48x48.png` | 1536×3264 | 32×68 | ✅ |
| `10_Vehicles_48x48.png` | 1536×8064 | 32×168 | ✅ |
| `11_Camping_48x48.png` | 1536×8688 | 32×181 | ✅ |
| `12_Hotel_and_Hospital_48x48.png` | 1536×2976 | 32×62 | ✅ |
| `13_School_48x48.png` | 1536×5568 | 32×116 | ✅ |
| `14_Swimming_Pool_48x48.png` | 1536×1488 | 32×31 | ✅ |
| `15_Police_Station_48x48.png` | 1536×3312 | 32×69 | ✅ |
| `16_Office_48x48.png` | 1536×4560 | 32×95 | ✅ |
| `17_Garden_48xx48.png` | 1536×9408 | 32×196 | ✅ (typo en filename, ignorar) |
| `18_Fire_Station_48x48.png` | **1584**×1440 | **33**×30 | ⚠️ **1584 no es múltiplo de 48** → revisar slice manual |
| `19_Graveyard_48x48.png` | 1536×1920 | 32×40 | ✅ |
| `20_Subway_and_Train_Station_48x48.png` | 1536×8880 | 32×185 | ✅ |
| `21_Beach_48x48.png` | 1536×6000 | 32×125 | ✅ |
| `22_Post_Office_48x48.png` | 1536×1440 | 32×30 | ✅ |
| `23_MIlitary_Base_48x48.png` | 1536×**13725** | 32×**285.9** | ⚠️ **13725 no es múltiplo de 48** → padding irregular |
| `24_Additional_Houses_48x48.png` | 1536×14784 | 32×308 | ✅ |
| `Godot_Autotiles_48x48.png` | 576×4992 | 12×104 | 🔹 Formato autotile |
| `Modern_UI_Style_1_48x48.png` | 2928×2064 | 61×43 | ⚠️ Duplicado en `Resources/UI/` — ignorar |
| `Modern_UI_Style_2_48x48.png` | 2352×1632 | 49×34 | ⚠️ Duplicado en `Resources/UI/` — ignorar |

**Crear 4 TileSets nuevos en `Resources/Exterior/`:**
1. `tileset_terreno.tres` → Suelos, terrenos, calles, agua (1_Terrains, 2_City_Terrains, Godot_Autotiles, 21_Beach, etc.)
2. `tileset_edificios.tres` → Edificios (3_Props, 4_Generic, 7_Villas, 9_Shopping, 12_Hotel, 13_School, 15_Police, 16_Office, 18_Fire, 22_Post, 23_Military, 24_Houses, etc.)
3. `tileset_naturaleza.tres` → Árboles, cultivos, jardín (5_Fruit_Trees, 6_Trees*, 17_Garden, 4_Crops, etc.)
4. `tileset_objetos.tres` → Mobiliario, props, vehículos (3_City_Props, 7_Pickup, 8_Worksite, 10_Vehicles, 11_Camping, 19_Graveyard, 20_Subway, etc.)

**Cada atlas source:**
- `tile_size = 48×48`
- Si la lámina tiene retícula regular → auto slice automático
- `18_Fire_Station_48x48.png` (1584px) → el slice automático dará 33 tiles con uno sobrante a la derecha. Revisar.
- `23_MIlitary_Base_48x48.png` (13725px alto) → no es múltiplo de 48. Revisar si tiene padding. Si no se puede slicear bien, ignorar y buscar tiles militares en otras láminas.
- `6_Trees_32x32.png` → escalar a 48×48 o crear con `tile_size=32` en un TileSet aparte.

---

### 🎨 MINIJUEGOS — Pixel Art

**Estructura base para cada MJ (ya implementada en MinigameBase.gd):**
1. Fondo compuesto de tiles 48×48 (NO imagen AI)
2. Labels con `_apply_monogram_to_labels()`
3. Botones TextureButton con `_apply_button_bgs()`
4. Paneles con `_apply_panel_bgs()`
5. Botón "Siguiente →" con `_setup_next_button()`
6. Colores sistema: #4CAF50 (verde), #E53935 (rojo), #2196F3 (azul), #FB8C00 (naranja), #8BC34A (verde claro), #BDBDBD (gris)

**Auditar cada MJ y asegurar que `_ready()` llama a:**
```gdscript
_apply_monogram_to_labels(self)
_apply_button_bgs(self)
_apply_panel_bgs(self)
_setup_next_button(boton_siguiente)
```

**Elementos específicos por MJ:**

| MJ | Nombre | Elementos pixel art necesarios |
|:--:|--------|-------------------------------|
| 1 | RecepciónFactura | Fondo factura, 6 iconos producto (saco/caja/botella/paquetes/pale/bobina) |
| 2 | Balance | 5 iconos categoría (Activo/Pasivo/Patrimonio/Ingreso/Gasto) |
| 3 | CuentasContables | Fondo asiento contable, botones cuenta PGC |
| 4 | ClasificacionIva | 8 botones IVA con iconos (21%/10%/4%/Exento/Intra/Exporta/Factura/DUA) |
| 5 | ConciliacionBancaria | Cheques drag, fondo extracto bancario |
| 6 | Inventario | Estantería, lotes FIFO, 6 sprites producto |
| 7 | Impuestos | Formulario 303/111 |
| 8 | Nóminas | Recibo nómina con bloques |
| 9 | CierreContable | Balance cierre |
| 10 | Auditoría | Checklist con verde/rojo |

---

### 📐 ZOOM DE CÁMARA

Actual: `Camera2D zoom = 0.7` con tiles 48×48.

**MiniMax debe evaluar** si este zoom es adecuado para el mapa final (48×48 tiles ≈ 2304×2304 px). Si sugiere cambiarlo, argumentar por qué. Si lo cambia, actualizar también en Player.tscn o donde esté configurado.

---

### 🧠 REGLAS DE ESTILO (RESUMEN)

1. **Edificios aislados tipo Pokémon** — cada uno 3×3 tiles con espacio alrededor
2. **Calles de 2-3 tiles de ancho**
3. **Río de 2 tiles de ancho** con orillas de tierra/arena
4. **Plaza con adoquín central**, fuente en medio, bancos y árboles alrededor
5. **Señales de zona** en las entradas de cada barrio
6. **Farolas en la Calle Mayor**, árboles en calles secundarias
7. **PlayerSpawn** al sur, carretera de entrada desde abajo
8. **Sin sombras complejas** — pixel art plano, vista 100% cenital
9. **Coherencia narrativa**: el jugador explora del centro a las afueras semana a semana

---

### ✅ CHECKLIST FINAL

- [ ] 5 TileMapLayer creados y pintados (Suelo, Agua, Edificio, Mobiliario, Objetos)
- [ ] 4 TileSets nuevos en `Resources/Exterior/`
- [ ] 34 láminas configuradas como atlas sources
- [ ] 6_Trees_32x32 escalada o tratada aparte
- [ ] 18_Fire_Station y 23_MIlitary_Base revisadas
- [ ] 13 puertas NPC reubicadas en posiciones correctas
- [ ] 12 PhysicalVisitTrigger reubicados
- [ ] PlayerSpawn en bloque (0, 14)
- [ ] Colisiones en edificios y agua
- [ ] Límites de cámara
- [ ] Zoom evaluado y ajustado si procede
- [ ] Decoracion y FreeRoamUI funcionales
- [ ] 10 minijuegos con fondo tile + botones/labels pixel art
- [ ] Colores sistema aplicados en todos los MJs
- [ ] Todos los MJs tienen botón Siguiente funcional

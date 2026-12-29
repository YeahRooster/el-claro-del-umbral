extends Node2D

const VIEW_W := 1920.0
const VIEW_H := 1080.0
const NIGHT_STREAM_SPLIT_X := 940.0
const NIGHT_JUMP_LEFT := Vector2(790.0, 815.0)
const NIGHT_JUMP_RIGHT := Vector2(1090.0, 782.0)

var font_calligraphic: FontFile
var font_hand: FontFile
var font_hand_bold: FontFile

var tex_parchment: Texture2D
var tex_backpack_panel: Texture2D

# Game State
var state := {
	"player_name": "Viajero",
	"avatar": "boy",
	"phase": "day", # "day" | "night" | "complete"
	"time_of_day": "day", # "day" | "night" (persistent across ALL scenes!)
	"water_restored": false,
	"seen_water_in_claro": false,
	"transitioning_time": false,
	"scene": "claro", # "claro" | "compuerta" | "cabana"
	"met_chipy": false,
	"met_arquimedes": false,
	"visited_compuerta": false,
	"cabin_unlocked": false,
	"visited_cabin": false,
	"cabin_dials": [3, 2, 0, 1],
	"inventory": [],
	"journal": [
		"Capítulo 1: Seguiste un orbe de luz más allá del ruido de Valle Alto y cruzaste el arco de raíces hacia el Claro del Umbral."
	],
	"circuit": {
		"lever": false,
		"solar": false,
		"wire": false,
		"switch": false,
		"solved": false
	},
	"lantern_equipped": false,
	"orbs_collected": [],
	"tree_puzzle": {
		"key": false,
		"seed": false,
		"awakened": false
	},
	"visited_observatorio": false,
	"obs_puzzle": {
		"stone_cleaned": false,
		"stone_read": false,
		"lens_inspected": false,
		"compass_calibrated": false,
		"rings": [1, 2, 0], # objetivo: [0, 0, 0]
		"solved": false
	},
	"bark_inspected": false,
	"visited_invernadero": false,
	"greenhouse_puzzle": {
		"code_digits": [1, 0, 0], # objetivo: [4, 2, 7]
		"door_unlocked": false,
		"filter_placed": false,
		"valve_opened": false,
		"solved": false
	}
}

const ITEMS := {
	"rama": {
		"img": "res://assets/objetos/rama.png",
		"name": "Rama resistente",
		"desc": "Rama larga y firme cubierta de musgo. Sirve para hacer palanca o combinarla con un gancho."
	},
	"gancho": {
		"img": "res://assets/objetos/gancho.png",
		"name": "Gancho con cordel",
		"desc": "Gancho antiguo de hierro atado a una soga de cáñamo. Podés combinarlo con una rama larga."
	},
	"vara_gancho": {
		"img": "res://assets/objetos/vara_gancho.png",
		"name": "Vara con gancho",
		"desc": "Herramienta armada por vos: ideal para alcanzar objetos altos en techos y hacer palanca."
	},
	"cable": {
		"img": "res://assets/objetos/cable.png",
		"name": "Cable de cobre",
		"desc": "Un cable enrollado con puntas de cobre intactas. Chipy lo guardó profundo dentro del tronco hueco."
	},
	"celda": {
		"img": "res://assets/objetos/celda.png",
		"name": "Celda solar",
		"desc": "Pequeño panel del antiguo puesto de guardabosques. Todavía genera corriente con la luz del día."
	},
	"farol_apagado": {
		"img": "res://assets/objetos/farol_apagado.png",
		"name": "Farol de bronce apagado",
		"desc": "Hermoso farol antiguo, pero está vacío y sin fuego. Combinálo en la mochila con vela y fósforos."
	},
	"fosforos": {
		"img": "res://assets/objetos/fosforos.png",
		"name": "Vela y caja de fósforos",
		"desc": "Fósforos secos de madera y una vela de cera de abeja. Ideales para encender un farol apagado."
	},
	"farol": {
		"img": "res://assets/objetos/farol.png",
		"name": "Farol cálido encendido",
		"desc": "Farol de bronce con vela encendida por vos. Ilumina la noche mágica sin asustar al bosque."
	},
	"pano": {
		"img": "res://assets/objetos/pano.png",
		"name": "Paño de lino seco",
		"desc": "Lienzo rústico limpio. Si lo mojás en el agua limpia del arroyo servirá para quitar resina vieja."
	},
	"pano_humedo": {
		"img": "res://assets/objetos/pano_humedo.png",
		"name": "Paño de lino húmedo",
		"desc": "Humedecido con agua fresca del arroyo. Perfecto para limpiar placas de piedra y lentes antiguos."
	},
	"semilla": {
		"img": "res://assets/objetos/semilla.png",
		"name": "Semilla luminosa",
		"desc": "Una semilla tibia con vetas doradas que palpita suavemente. Guarda una memoria antigua del bosque."
	},
	"llave": {
		"img": "res://assets/objetos/llave.png",
		"name": "Llave antigua de bronce",
		"desc": "Tiene grabada una hoja en el mango y pátina verde del tiempo. No pertenece a la compuerta..."
	},
	"lupa": {
		"img": "res://assets/objetos/lupa.png",
		"name": "Lupa de latón",
		"desc": "Lupa de botánico muy cuidada. Revela inscripciones diminutas en piedra o talladas en corteza."
	},
	"brujula": {
		"img": "res://assets/objetos/brujula.png",
		"name": "Brújula antigua",
		"desc": "Su aguja apunta hacia lo alto del bosque norte. Indispensable para orientarse rumbo al Observatorio."
	},
	"mapa": {
		"img": "res://assets/objetos/mapa.png",
		"name": "Mapa del Guardabosques",
		"desc": "Pergamino trazado a mano que conecta el Claro, el Observatorio y el Invernadero del Humedal."
	},
	"frasco": {
		"img": "res://assets/objetos/frasco.png",
		"name": "Frasco cilíndrico vacío",
		"desc": "Cilindro de vidrio con bordes de bronce para armar un filtro. Combinálo con grava, carbón y raíces."
	},
	"carbon": {
		"img": "res://assets/objetos/carbon.png",
		"name": "Carbón vegetal y grava",
		"desc": "Piedritas de río y carbón natural que retienen sedimentos e impurezas del agua."
	},
	"raices": {
		"img": "res://assets/objetos/raices.png",
		"name": "Raíces acuáticas vivas",
		"desc": "Juncos del invernadero cuyas raíces oxigenan y purifican naturalmente el agua del humedal."
	},
	"frasco_carbon": {
		"img": "res://assets/objetos/frasco.png",
		"name": "Frasco con grava y carbón",
		"desc": "Ya tiene las dos capas minerales. Combinálo en la mochila con las Raíces acuáticas vivas."
	},
	"frasco_raices": {
		"img": "res://assets/objetos/frasco.png",
		"name": "Frasco con raíces acuáticas",
		"desc": "Ya tiene las plantas purificadoras. Combinálo en la mochila con el Carbón vegetal y grava."
	},
	"mezcla_filtrante": {
		"img": "res://assets/objetos/carbon.png",
		"name": "Capas filtrantes reunidas",
		"desc": "Grava, carbón y raíces listas. Combinálas en la mochila con el Frasco cilíndrico vacío."
	},
	"biofiltro": {
		"img": "res://assets/objetos/biofiltro.png",
		"name": "Biofiltro Vivo del Humedal",
		"desc": "Filtro natural completo en tres capas (grava, carbón y raíces vivas) listo para purificar el estanque."
	}
}

const RECIPES := [
	{"a": "rama", "b": "gancho", "result": "vara_gancho", "msg": "¡Ataste el gancho a la rama! Creaste una Vara con gancho para alcanzar lugares altos."},
	{"a": "farol_apagado", "b": "fosforos", "result": "farol", "msg": "¡Colocaste la vela y la encendiste con los fósforos! Ya tenés el Farol cálido encendido."},
	{"a": "frasco", "b": "carbon", "result": "frasco_carbon", "msg": "Colocaste la grava abajo y el carbón vegetal en el centro del cilindro. Falta sumar las raíces acuáticas."},
	{"a": "frasco", "b": "raices", "result": "frasco_raices", "msg": "Acomodaste las raíces acuáticas en el cilindro. Falta sumar la base de carbón vegetal y grava."},
	{"a": "carbon", "b": "raices", "result": "mezcla_filtrante", "msg": "Preparaste las capas naturales de filtrado. Ahora combinálas con el Frasco cilíndrico vacío."},
	{"a": "frasco_carbon", "b": "raices", "result": "biofiltro", "msg": "¡Armaste el Biofiltro Vivo del Humedal! Tres capas naturales listas para purificar el agua."},
	{"a": "frasco_raices", "b": "carbon", "result": "biofiltro", "msg": "¡Armaste el Biofiltro Vivo del Humedal! Tres capas naturales listas para purificar el agua."},
	{"a": "mezcla_filtrante", "b": "frasco", "result": "biofiltro", "msg": "¡Armaste el Biofiltro Vivo del Humedal! Tres capas naturales listas para purificar el agua."}
]

# Core Nodes
var audio: NatureAudio
var world_root: Node2D
var bg_sprite: Sprite2D
var bg_water_mat: ShaderMaterial
var tex_compuerta_cerrada: Texture2D
var cabin_desk_light: PointLight2D
var ambient_vfx: AmbientVFX
var hotspots_root: Node2D
var chars_root: Node2D
var night_modulate: CanvasModulate
var lantern_light: PointLight2D
var night_orbs_visual: Node2D

var player_puppet: CharacterPuppet
var chipy_puppet: CharacterPuppet
var buho_puppet: CharacterPuppet

# UI Layer
var ui_layer: CanvasLayer
var start_screen: Control
var name_input: LineEdit
var boy_card_btn: Button
var girl_card_btn: Button

var hud_bar: PanelContainer
var badge_lbl: Label
var objective_lbl: Label
var backpack_count_lbl: Label
var audio_icon_rect: TextureRect

var dialogue_panel: PanelContainer
var portrait_rect: TextureRect
var speaker_lbl: Label
var dialogue_lbl: RichTextLabel
var choices_box: HBoxContainer

# Typewriter & Lip-Sync State
var full_dialogue_text: String = ""
var typed_chars: int = 0
var type_accum: float = 0.0
var is_typing: bool = false
var active_char_key: String = ""
var active_closed_tex: Texture2D = null
var active_open_tex: Texture2D = null
var lip_timer: float = 0.0
var lip_is_open: bool = false
var pending_choices: Array = []

# Modals
var scroll_modal: Control
var scroll_chapter_lbl: Label
var scroll_title_lbl: Label
var scroll_body_lbl: RichTextLabel
var scroll_page_lbl: Label
var scroll_prev_btn: Button
var scroll_next_btn: Button
var scroll_pages: Array = []
var scroll_idx: int = 0
var scroll_finish_text: String = "Continuar"
var scroll_cb: Callable = Callable()
var last_scroll_data: Dictionary = {}

var inspect_modal: Control
var inspect_title_lbl: Label
var inspect_img_rect: TextureRect
var inspect_desc_lbl: Label
var pending_inspect_id: String = ""

var backpack_modal: Control
var backpack_grid: GridContainer
var backpack_combine_lbl: Label
var selected_combine_id: String = ""

var journal_modal: Control
var journal_vbox: VBoxContainer

var circuit_modal: Control
var circuit_status_lbls: Dictionary = {}
var circuit_feedback_lbl: Label

var cabin_door_modal: Control
var cabin_dial_btns: Array[Button] = []
var cabin_feedback_lbl: Label

var tree_modal: Control
var tree_status_lbls: Dictionary = {}
var tree_feedback_lbl: Label

var obs_modal: Control
var obs_status_lbls: Dictionary = {}
var obs_ring_btns: Array[Button] = []
var obs_feedback_lbl: Label

var eyepiece_modal: Control
var eyepiece_title_lbl: Label
var eyepiece_desc_lbl: Label
var obs_beacon_visual: Node2D

var bark_zoom_modal: Control
var greenhouse_lock_modal: Control
var greenhouse_digit_lbls: Array[Label] = []
var greenhouse_lock_feedback_lbl: Label
var wetland_basin_modal: Control
var wetland_status_lbls: Dictionary = {}
var wetland_feedback_lbl: Label
var wetland_murky_visual: Node2D

# Scene hotspot nodes dictionary
var item_nodes: Dictionary = {}
var night_orb_nodes: Dictionary = {}
var tree_altar_btn: Button

func _ready() -> void:
	randomize()
	font_calligraphic = load("res://assets/fonts/Caveat.ttf")
	font_hand = load("res://assets/fonts/Kalam-Regular.ttf")
	font_hand_bold = load("res://assets/fonts/Kalam-Bold.ttf")
	tex_parchment = load("res://assets/ui/pergamino_antiguo.png")
	tex_backpack_panel = load("res://assets/ui/panel_mochila.png")

	audio = NatureAudio.new()
	add_child(audio)

	_build_world()
	_build_ui()
	_build_start_screen()

func _build_world() -> void:
	world_root = Node2D.new()
	world_root.visible = false
	add_child(world_root)

	tex_compuerta_cerrada = load("res://assets/fondos/escena_2_compuerta_dia.jpg")
	var water_shader: Shader = load("res://shaders/water_stream.gdshader")
	bg_water_mat = ShaderMaterial.new()
	bg_water_mat.shader = water_shader
	bg_water_mat.set_shader_parameter("closed_tex", tex_compuerta_cerrada)
	bg_water_mat.set_shader_parameter("scene_kind", 0)
	bg_water_mat.set_shader_parameter("gate_lift", 0.0)
	bg_water_mat.set_shader_parameter("stream_flow", 0.0)

	bg_sprite = Sprite2D.new()
	bg_sprite.centered = false
	_set_bg_texture("res://assets/fondos/escena_1_claro_seco_dia.jpg")
	world_root.add_child(bg_sprite)

	hotspots_root = Node2D.new()
	world_root.add_child(hotspots_root)

	chars_root = Node2D.new()
	chars_root.y_sort_enabled = true
	world_root.add_child(chars_root)

	player_puppet = CharacterPuppet.new()
	player_puppet.setup("boy", "Viajero", false)
	player_puppet.position = Vector2(420, 910)
	player_puppet.set_target_height_px(420.0)
	player_puppet.jump_started.connect(func(_p: Vector2) -> void:
		audio.play_sfx("jump")
	)
	player_puppet.jump_landed.connect(func(p: Vector2) -> void:
		audio.play_sfx("land")
		_spawn_walk_ripple(p)
	)
	chars_root.add_child(player_puppet)

	chipy_puppet = CharacterPuppet.new()
	chipy_puppet.setup("chipy", "Chipy", true)
	chipy_puppet.position = Vector2(1055, 866)
	chipy_puppet.set_target_height_px(152.0)
	chipy_puppet.clicked.connect(func(_k: String) -> void: _talk_to_chipy())
	chars_root.add_child(chipy_puppet)

	buho_puppet = CharacterPuppet.new()
	buho_puppet.setup("buho", "Maestro Arquímedes", true)
	buho_puppet.position = Vector2(1385, 864)
	buho_puppet.set_target_height_px(218.0)
	buho_puppet.visible = false
	buho_puppet.clicked.connect(func(_k: String) -> void: _talk_to_arquimedes())
	chars_root.add_child(buho_puppet)

	night_orbs_visual = Node2D.new()
	night_orbs_visual.visible = false
	world_root.add_child(night_orbs_visual)

	_build_obs_beacon_visual()
	_build_wetland_murky_visual()

	ambient_vfx = AmbientVFX.new()
	world_root.add_child(ambient_vfx)

	# Real 2D Twilight Darkness + Warm Lantern PointLight2D
	night_modulate = CanvasModulate.new()
	night_modulate.color = Color(1, 1, 1, 1)
	world_root.add_child(night_modulate)

	lantern_light = PointLight2D.new()
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(1.0, 0.88, 0.58, 1.0), Color(1.0, 0.76, 0.38, 0.45), Color(0.0, 0.0, 0.0, 0.0)])
	grad.offsets = PackedFloat32Array([0.0, 0.48, 1.0])
	var grad_tex := GradientTexture2D.new()
	grad_tex.gradient = grad
	grad_tex.width = 512
	grad_tex.height = 512
	grad_tex.fill = GradientTexture2D.FILL_RADIAL
	grad_tex.fill_from = Vector2(0.5, 0.5)
	grad_tex.fill_to = Vector2(0.5, 0.0)
	lantern_light.texture = grad_tex
	lantern_light.texture_scale = 1.55
	lantern_light.energy = 1.65
	lantern_light.visible = false
	world_root.add_child(lantern_light)

	# Cozy warm desk lantern light inside the Ranger Cabin at night
	cabin_desk_light = PointLight2D.new()
	cabin_desk_light.texture = grad_tex
	cabin_desk_light.texture_scale = 1.25
	cabin_desk_light.energy = 1.15
	cabin_desk_light.position = Vector2(1665, 585)
	cabin_desk_light.visible = false
	world_root.add_child(cabin_desk_light)

	_rebuild_scene_hotspots()

func _set_bg_texture(path: String) -> void:
	var tex: Texture2D = load(path)
	bg_sprite.texture = tex
	var sz := tex.get_size()
	bg_sprite.scale = Vector2(VIEW_W / sz.x, VIEW_H / sz.y)

func _unhandled_input(event: InputEvent) -> void:
	if not world_root.visible or _any_modal_open() or state["transitioning_time"]:
		return

	if event is InputEventMouseMotion and state["time_of_day"] == "night" and state["lantern_equipped"]:
		var mp: Vector2 = get_global_mouse_position()
		lantern_light.position = mp
		if state["scene"] == "claro":
			_update_night_reveals(mp)

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var mp: Vector2 = get_global_mouse_position()
		# Ignore clicks on HUD top or dialogue panel
		if mp.y < 88.0:
			return
		if dialogue_panel.visible and dialogue_panel.get_global_rect().has_point(mp):
			return
		var clamped := _clamp_walk_point(mp)
		_spawn_walk_ripple(clamped)
		_move_player_smart(clamped)

func _any_modal_open() -> bool:
	return (
		start_screen.visible or
		scroll_modal.visible or
		inspect_modal.visible or
		backpack_modal.visible or
		journal_modal.visible or
		circuit_modal.visible or
		cabin_door_modal.visible or
		tree_modal.visible or
		(obs_modal != null and obs_modal.visible) or
		(eyepiece_modal != null and eyepiece_modal.visible) or
		(bark_zoom_modal != null and bark_zoom_modal.visible) or
		(greenhouse_lock_modal != null and greenhouse_lock_modal.visible) or
		(wetland_basin_modal != null and wetland_basin_modal.visible)
	)

func _clamp_walk_point(mp: Vector2) -> Vector2:
	var sc: String = state["scene"]
	var is_night: bool = (state["time_of_day"] == "night")
	var pt: Vector2
	if sc == "invernadero":
		# Sendero plano de lajas de piedra: lejos de escalones izq (x >= 505),
		# delante del invernadero (y >= 834) y a la izq del bordillo del estanque (x <= 1305).
		pt = Vector2(clampf(mp.x, 505.0, 1305.0), clampf(mp.y, 834.0, 956.0))
	elif sc == "observatorio":
		# Seguir la curva real de la baranda izquierda (x=485..755 baja de y=872 a y=824),
		# el borde trasero (y >= 824), el pedestal del telescopio (x > 1015, y >= 898..936) y la mesa de piedra (x <= 1215).
		var x := clampf(mp.x, 485.0, 1215.0)
		var min_y := 824.0
		if x < 755.0:
			var tl := clampf((x - 485.0) / (755.0 - 485.0), 0.0, 1.0)
			min_y = lerpf(874.0, 824.0, tl)
		elif x > 1015.0:
			var tp := clampf((x - 1015.0) / 200.0, 0.0, 1.0)
			min_y = lerpf(898.0, 936.0, tp)
		pt = Vector2(x, clampf(mp.y, min_y, 956.0))
	elif sc == "cabana":
		var x := clampf(mp.x, 380.0, 1135.0)
		var min_y := 818.0
		if x > 920.0:
			var tc := clampf((x - 920.0) / 215.0, 0.0, 1.0)
			min_y = lerpf(818.0, 918.0, tc)
		pt = Vector2(x, clampf(mp.y, min_y, 955.0))
	elif sc == "compuerta":
		# Mantenerse estrictamente sobre el sendero de tierra a la izquierda del muro de piedra
		var x := clampf(mp.x, 350.0, 695.0)
		var t := (x - 350.0) / (695.0 - 350.0)
		var min_y := lerpf(835.0, 678.0, t)
		var max_y := lerpf(935.0, 738.0, t)
		pt = Vector2(x, clampf(mp.y, min_y, max_y))
	elif sc == "claro" and is_night:
		pt = _clamp_night_claro_point(mp)
	else:
		var x := clampf(mp.x, 305.0, 1575.0)
		var min_y := 835.0
		var max_y := 925.0
		if x < 650.0:
			var t := (x - 305.0) / (650.0 - 305.0)
			min_y = lerpf(775.0, 835.0, t)
			max_y = lerpf(845.0, 920.0, t)
		pt = Vector2(x, clampf(mp.y, min_y, max_y))
	return _avoid_companion_overlap(pt)

func _clamp_night_claro_point(mp: Vector2) -> Vector2:
	# En El Claro de Noche el arroyo cruza por el centro (x ~ 800..1080):
	# dividimos en Orilla Izquierda (pasto seco) y Orilla Derecha (pasto seco junto al gran árbol).
	var target_right_bank: bool
	if mp.x <= 795.0:
		target_right_bank = false
	elif mp.x >= 1085.0:
		target_right_bank = true
	else:
		# Si hace clic sobre el agua del arroyo, salta hacia la orilla opuesta!
		target_right_bank = (player_puppet.position.x < NIGHT_STREAM_SPLIT_X)

	if not target_right_bank:
		var lx := clampf(mp.x, 295.0, 792.0)
		if mp.x > 795.0:
			lx = 772.0
		var min_ly := 778.0
		var max_ly := 852.0
		if lx < 480.0:
			var tl := (lx - 295.0) / 185.0
			max_ly = lerpf(824.0, 852.0, tl)
		elif lx > 680.0:
			var tr := (lx - 680.0) / 112.0
			min_ly = lerpf(782.0, 798.0, tr)
			max_ly = lerpf(852.0, 830.0, tr)
		return Vector2(lx, clampf(mp.y, min_ly, max_ly))
	else:
		var rx := clampf(mp.x, 1088.0, 1565.0)
		if mp.x < 1085.0:
			rx = 1108.0
		var t := clampf((rx - 1088.0) / (1565.0 - 1088.0), 0.0, 1.0)
		var min_ry := lerpf(756.0, 780.0, t)
		var max_ry := lerpf(794.0, 840.0, t)
		return Vector2(rx, clampf(mp.y, min_ry, max_ry))

func _move_player_smart(dest: Vector2, arrive_cb: Callable = Callable()) -> void:
	if state["scene"] == "claro" and state["time_of_day"] == "night":
		var start_left := player_puppet.position.x < NIGHT_STREAM_SPLIT_X
		var dest_left := dest.x < NIGHT_STREAM_SPLIT_X
		if start_left != dest_left:
			var takeoff := NIGHT_JUMP_LEFT if start_left else NIGHT_JUMP_RIGHT
			var landing := NIGHT_JUMP_RIGHT if start_left else NIGHT_JUMP_LEFT
			var steps := [
				{"pos": takeoff, "height": _compute_depth_height(takeoff.y), "jump": false},
				{"pos": landing, "height": _compute_depth_height(landing.y), "jump": true},
				{"pos": dest, "height": _compute_depth_height(dest.y), "jump": false}
			]
			player_puppet.walk_path(steps, arrive_cb)
			return
	player_puppet.walk_to(dest, _compute_depth_height(dest.y), arrive_cb)

func _avoid_companion_overlap(pt: Vector2) -> Vector2:
	var out := pt
	for npc in [chipy_puppet, buho_puppet]:
		if npc != null and npc.visible:
			if absf(out.x - npc.position.x) < 72.0 and absf(out.y - npc.position.y) < 26.0:
				out.y = npc.position.y + 30.0
	return out

func _compute_depth_height(pos_y: float) -> float:
	var sc: String = state["scene"]
	if sc == "invernadero":
		var t := clampf((pos_y - 830.0) / 130.0, 0.0, 1.0)
		return lerpf(350.0, 425.0, t)
	elif sc == "observatorio":
		var t := clampf((pos_y - 800.0) / 150.0, 0.0, 1.0)
		return lerpf(340.0, 425.0, t)
	elif sc == "cabana":
		var t := clampf((pos_y - 810.0) / 145.0, 0.0, 1.0)
		return lerpf(420.0, 495.0, t)
	elif sc == "compuerta":
		var t := clampf((pos_y - 650.0) / 265.0, 0.0, 1.0)
		return lerpf(178.0, 315.0, t)
	else:
		var t := clampf((pos_y - 775.0) / 150.0, 0.0, 1.0)
		return lerpf(335.0, 425.0, t)

func _spawn_walk_ripple(pos: Vector2) -> void:
	var ring := Line2D.new()
	var pts := PackedVector2Array()
	for i in range(25):
		var a := TAU * float(i) / 24.0
		pts.append(Vector2(cos(a) * 18.0, sin(a) * 8.0))
	ring.points = pts
	ring.width = 2.2
	ring.default_color = Color(1.0, 0.95, 0.78, 0.85)
	ring.position = pos
	world_root.add_child(ring)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(ring, "scale", Vector2(1.9, 1.9), 0.52)
	tw.tween_property(ring, "modulate:a", 0.0, 0.52)
	tw.chain().tween_callback(ring.queue_free)

func _rebuild_scene_hotspots() -> void:
	for c in hotspots_root.get_children():
		c.queue_free()
	item_nodes.clear()
	night_orb_nodes.clear()
	tree_altar_btn = null

	var sc: String = state["scene"]
	var is_night: bool = (state["time_of_day"] == "night")

	if sc == "claro":
		var inv_claro: Array = state["inventory"]
		if not is_night:
			if not inv_claro.has("rama") and not inv_claro.has("vara_gancho"):
				_add_hidden_object("rama", Vector2(1650, 886), 98.0, -8.0, false)
			_add_hidden_object("cable", Vector2(1148, 574), 44.0, 15.0, true)
			if not inv_claro.has("farol") and not inv_claro.has("farol_apagado"):
				_add_hidden_object("farol_apagado", Vector2(348, 672), 58.0, 0.0, false)
			_add_hidden_object("semilla", Vector2(1348, 613), 36.0, -12.0, false)
			# Marca diminuta tallada en la corteza del gran roble derecho
			_add_bark_carving_hotspot(Vector2(1690, 560), Vector2(1545, 882))
			# Si el agua ya fue restaurada, tocar el arroyo permite mojar el Paño de lino seco
			if state["water_restored"] and (state["inventory"] as Array).has("pano"):
				_add_invisible_zone(Vector2(860, 706), Vector2(250, 88), true, func() -> void:
					player_puppet.walk_to(Vector2(860, 845), _compute_depth_height(845.0), _wet_linen_cloth_in_stream)
				)
			# Invisible natural trail zone leading upstream to Scene 2 (no text banner!)
			_add_invisible_zone(Vector2(920, 505), Vector2(250, 165), false, func() -> void:
				player_puppet.walk_to(Vector2(920, 838), _compute_depth_height(838.0), func() -> void:
					_switch_scene("compuerta")
				)
			)
		else:
			if not inv_claro.has("farol") and not inv_claro.has("farol_apagado"):
				_add_hidden_object("farol_apagado", Vector2(348, 672), 58.0, 0.0, false)
			if not (state["inventory"] as Array).has("semilla"):
				_add_hidden_object("semilla", Vector2(710, 756), 36.0, 0.0, true)
			_add_night_orb("o1", Vector2(250, 810), "Este orbe guarda el recuerdo del musgo húmedo despertando junto a las raíces.")
			_add_night_orb("o2", Vector2(902, 658), "El agua recién liberada reflejó este orbe: cada arroyo conecta todo el bosque.")
			_add_night_orb("o3", Vector2(1630, 788), "Un orbe tibio que flota en silencio, lejos del resplandor de la ciudad.")
			_add_tree_altar(Vector2(1258, 550))
			# Marca diminuta tallada en la corteza derecha del Gran Árbol (leíble con la Lupa)
			_add_bark_carving_hotspot(Vector2(1375, 615), Vector2(1345, 795))
			# Curva superior del arroyo para humedecer el Paño de lino si aún está seco
			if (state["inventory"] as Array).has("pano"):
				_add_invisible_zone(Vector2(745, 725), Vector2(180, 68), true, func() -> void:
					_move_player_smart(Vector2(755, 804), _wet_linen_cloth_in_stream)
				)
			_add_portal_pill("<< Ir al Puesto", Vector2(230, 928), func() -> void:
				_move_player_smart(Vector2(330, 818), func() -> void:
					_switch_scene("compuerta")
				)
			)
			if state["tree_puzzle"]["awakened"]:
				_add_portal_pill("Subir al Observatorio (Cap. 2) >>", Vector2(960, 560), _try_enter_observatorio)
			if state["obs_puzzle"]["solved"]:
				_add_portal_pill("Invernadero del Humedal (Cap. 3) >>", Vector2(1590, 928), func() -> void:
					_move_player_smart(Vector2(1510, 825), func() -> void:
						_switch_scene("invernadero")
					)
				)
	elif sc == "compuerta":
		# Celda solar arriba sobre las tejuelas inclinadas del techo de la cabaña
		_add_hidden_object("celda", Vector2(515, 312), 60.0, -14.0, true)
		_add_hidden_object("llave", Vector2(220, 664), 38.0, 38.0, true)
		if not (state["inventory"] as Array).has("vara_gancho"):
			_add_hidden_object("gancho", Vector2(775, 804), 56.0, 12.0, true)
		# Cabin Door
		_add_invisible_zone(Vector2(634, 496), Vector2(108, 165), true, func() -> void:
			player_puppet.walk_to(Vector2(655, 670), _compute_depth_height(670.0), func() -> void:
				if state["cabin_unlocked"]:
					_switch_scene("cabana")
				else:
					_open_cabin_door_modal()
			)
		)
		# Electrical Junction Box on Wooden Post (se detiene en el sendero junto al poste sin pisar el muro de piedra)
		_add_invisible_zone(Vector2(884, 658), Vector2(106, 130), true, func() -> void:
			if state["circuit"]["solved"]:
				_set_dialogue(state["player_name"], "player", "alegre", "La compuerta ya está levantada y el agua fluye con fuerza hacia el Claro.")
				return
			player_puppet.walk_to(Vector2(692, 732), _compute_depth_height(732.0), func() -> void:
				player_puppet.set_facing_left(false)
				_open_circuit_modal()
			)
		)
		# Return Portal to Claro
		_add_portal_pill("<< Volver al Claro", Vector2(215, 815), func() -> void:
			player_puppet.walk_to(Vector2(355, 885), _compute_depth_height(885.0), func() -> void:
				_switch_scene("claro")
			)
		)
	elif sc == "cabana":
		_add_hidden_object("lupa", Vector2(1220, 670), 66.0, 22.0, true)
		_add_hidden_object("brujula", Vector2(1506, 578), 48.0, -10.0, true)
		_add_hidden_object("mapa", Vector2(1060, 332), 78.0, -5.0, true)
		if not (state["inventory"] as Array).has("farol"):
			# Apoyado sobre la repisa de madera derecha junto a las piñas
			_add_hidden_object("fosforos", Vector2(1715, 422), 56.0, 0.0, false)
		if not (state["inventory"] as Array).has("pano_humedo"):
			_add_hidden_object("pano", Vector2(1042, 682), 62.0, 8.0, true)
		# Open Ranger Diary on workbench
		_add_invisible_zone(Vector2(1354, 654), Vector2(145, 75), true, func() -> void:
			_add_journal("Diario del Guardabosques: Dejó su lupa, brújula, fósforos, paño y mapa, y anotó que talló la clave de 3 cifras del Invernadero en la corteza del gran roble del Claro.")
			_open_scroll("Nota Encontrada · Cabaña del Guardabosques", "Última Entrada del Diario", [
				"“14 de octubre — Hoy cerraron el presupuesto del puesto. Dicen que la ciudad necesita extender la ruta y que este bosque ya no hace falta vigilarlo.”\n\n“Dejo aquí mis fósforos, un paño de lino, mi lupa, la brújula y el mapa del Observatorio de las Copas.”",
				"“Posdata: Cerré con candado numérico el Viejo Invernadero del Humedal para proteger las raíces purificadoras. Por si alguna vez olvido las 3 cifras, las dejé talladas bien chiquitas junto a una hoja de helecho en la corteza derecha del gran roble del Claro, donde solo con mi lupa puedan leerse.”"
			], "Cerrar diario")
		)
		# Exit Cabin Door
		_add_portal_pill("<< Salir de la cabaña", Vector2(330, 520), func() -> void:
			player_puppet.walk_to(Vector2(410, 845), _compute_depth_height(845.0), func() -> void:
				_switch_scene("compuerta")
			)
		)
	elif sc == "observatorio":
		# Mesa de piedra grabada con pergamino estelar (se detiene en los tablones despejados delante, sin pisar pedestal ni mesa)
		_add_invisible_zone(Vector2(1445, 760), Vector2(240, 150), true, func() -> void:
			player_puppet.walk_to(Vector2(1205, 934), _compute_depth_height(934.0), func() -> void:
				player_puppet.set_facing_left(false)
				_inspect_observatory_stone_table()
			)
		)
		# Telescopio y Astrolabio de Bronce (se detiene a la izquierda del pedestal de madera sin superponerse)
		_add_invisible_zone(Vector2(1205, 565), Vector2(215, 250), true, func() -> void:
			player_puppet.walk_to(Vector2(1005, 862), _compute_depth_height(862.0), func() -> void:
				player_puppet.set_facing_left(false)
				_open_observatory_modal()
			)
		)
		# Escalera de regreso al Claro nocturno
		_add_portal_pill("<< Bajar al Claro", Vector2(220, 745), func() -> void:
			player_puppet.walk_to(Vector2(488, 878), _compute_depth_height(878.0), func() -> void:
				_switch_scene("claro")
			)
		)
		if state["obs_puzzle"]["solved"]:
			_add_portal_pill("Ir al Humedal (Cap. 3) >>", Vector2(655, 930), func() -> void:
				player_puppet.walk_to(Vector2(560, 915), _compute_depth_height(915.0), func() -> void:
					_switch_scene("invernadero")
				)
			)
	elif sc == "invernadero":
		var inv_arr: Array = state["inventory"]
		if not inv_arr.has("frasco") and not inv_arr.has("frasco_carbon") and not inv_arr.has("frasco_raices") and not inv_arr.has("biofiltro") and not state["greenhouse_puzzle"]["filter_placed"]:
			_add_hidden_object("frasco", Vector2(1306, 742), 50.0, 0.0, true)
		if not inv_arr.has("carbon") and not inv_arr.has("frasco_carbon") and not inv_arr.has("mezcla_filtrante") and not inv_arr.has("biofiltro") and not state["greenhouse_puzzle"]["filter_placed"]:
			_add_hidden_object("carbon", Vector2(236, 790), 74.0, -5.0, true)

		# Puerta de hierro del Invernadero con cerradura numérica de bronce
		_add_invisible_zone(Vector2(1085, 595), Vector2(165, 250), true, func() -> void:
			player_puppet.walk_to(Vector2(1055, 840), _compute_depth_height(840.0), _interact_greenhouse_door)
		)
		# Estanque de filtrado del humedal y válvula reguladora de bronce
		_add_invisible_zone(Vector2(1625, 735), Vector2(280, 195), true, func() -> void:
			player_puppet.walk_to(Vector2(1295, 882), _compute_depth_height(882.0), func() -> void:
				player_puppet.set_facing_left(false)
				_open_wetland_basin_modal()
			)
		)
		# Escalones de regreso al Claro
		_add_portal_pill("<< Volver al Claro", Vector2(285, 708), func() -> void:
			player_puppet.walk_to(Vector2(510, 848), _compute_depth_height(848.0), func() -> void:
				_switch_scene("claro")
			)
		)

func _add_hidden_object(item_id: String, pos: Vector2, target_w: float, rot_deg: float, deep_camo: bool) -> void:
	if (state["inventory"] as Array).has(item_id):
		return
	var tex: Texture2D = load(ITEMS[item_id]["img"])
	var holder := Node2D.new()
	holder.position = pos
	holder.rotation_degrees = rot_deg
	var sc := target_w / maxf(1.0, tex.get_size().x)

	var spr := Sprite2D.new()
	spr.texture = tex
	spr.scale = Vector2(sc, sc)
	spr.modulate = Color(0.64, 0.62, 0.58, 0.96) if deep_camo else Color(0.85, 0.84, 0.80, 0.98)
	holder.add_child(spr)

	var btn := Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	# No pointer hand cursor & no hover glow so the player genuinely searches!
	btn.mouse_default_cursor_shape = Control.CURSOR_ARROW
	btn.modulate = Color(1, 1, 1, 0)
	var bsz := Vector2(maxf(44.0, tex.get_size().x * sc), maxf(44.0, tex.get_size().y * sc))
	btn.size = bsz
	btn.position = -bsz * 0.5
	btn.pressed.connect(func() -> void: _inspect_item(item_id))
	holder.add_child(btn)

	hotspots_root.add_child(holder)
	item_nodes[item_id] = holder

func _add_invisible_zone(pos: Vector2, sz: Vector2, hand_cursor: bool, cb: Callable) -> void:
	var btn := Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if hand_cursor else Control.CURSOR_ARROW
	btn.modulate = Color(1, 1, 1, 0)
	btn.size = sz
	btn.position = pos - sz * 0.5
	btn.pressed.connect(cb)
	hotspots_root.add_child(btn)

func _add_portal_pill(label_txt: String, pos: Vector2, cb: Callable) -> void:
	var btn := _styled_pill_button(label_txt)
	btn.position = pos - Vector2(95, 18)
	btn.pressed.connect(cb)
	hotspots_root.add_child(btn)

func _add_night_orb(orb_id: String, pos: Vector2, lore: String) -> void:
	if (state["orbs_collected"] as Array).has(orb_id):
		return
	var holder := Node2D.new()
	holder.position = pos
	holder.modulate.a = 0.14

	var glow := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in range(18):
		var a := TAU * float(i) / 18.0
		pts.append(Vector2(cos(a) * 18.0, sin(a) * 18.0))
	glow.polygon = pts
	glow.color = Color(1.0, 0.90, 0.48, 0.92)
	holder.add_child(glow)

	var btn := Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.modulate = Color(1, 1, 1, 0)
	btn.size = Vector2(54, 54)
	btn.position = Vector2(-27, -27)
	btn.pressed.connect(func() -> void: _collect_night_orb(orb_id, lore))
	holder.add_child(btn)

	hotspots_root.add_child(holder)
	night_orb_nodes[orb_id] = holder

func _add_tree_altar(pos: Vector2) -> void:
	var btn := Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.size = Vector2(110, 145)
	btn.position = pos - Vector2(55, 72)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.75, 0.96, 0.80, 0.18)
	sb.border_color = Color(0.96, 0.88, 0.56, 0.65)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(55)
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb)
	btn.modulate.a = 0.08
	btn.pressed.connect(func() -> void:
		_move_player_smart(Vector2(1225, 782), _open_tree_modal)
	)
	hotspots_root.add_child(btn)
	tree_altar_btn = btn

func _update_night_reveals(mp: Vector2) -> void:
	for orb_id in night_orb_nodes.keys():
		var nd: Node2D = night_orb_nodes[orb_id]
		if is_instance_valid(nd) and mp.distance_to(nd.position) < 230.0:
			nd.modulate.a = 1.0
	if is_instance_valid(tree_altar_btn):
		var center := tree_altar_btn.position + tree_altar_btn.size * 0.5
		if mp.distance_to(center) < 240.0:
			tree_altar_btn.modulate.a = 0.95

func _apply_lighting_for_scene() -> void:
	var is_night: bool = (state["time_of_day"] == "night")
	var has_lantern: bool = state["lantern_equipped"]
	var sc: String = state["scene"]
	cabin_desk_light.visible = false

	if not is_night:
		night_modulate.color = Color(1, 1, 1, 1)
		lantern_light.visible = false
	else:
		if sc == "cabana":
			night_modulate.color = Color(0.46, 0.44, 0.56, 1.0)
			cabin_desk_light.visible = true
			lantern_light.visible = has_lantern
		elif sc == "compuerta":
			night_modulate.color = Color(0.38, 0.45, 0.64, 1.0) if has_lantern else Color(0.24, 0.30, 0.47, 1.0)
			lantern_light.visible = has_lantern
		elif sc == "observatorio":
			# El mirador tiene sus dos faroles colgantes encendidos bajo el cielo estrellado
			night_modulate.color = Color(0.84, 0.88, 0.98, 1.0)
			lantern_light.visible = false
		elif sc == "invernadero":
			# Bruma azul-dorada previa al amanecer en la frontera del humedal
			night_modulate.color = Color(0.90, 0.92, 0.98, 1.0)
			lantern_light.visible = false
		else:
			night_modulate.color = Color(0.46, 0.54, 0.74, 1.0) if has_lantern else Color(0.28, 0.34, 0.50, 1.0)
			lantern_light.visible = has_lantern
		if lantern_light.visible:
			lantern_light.position = get_global_mouse_position()

func _switch_scene(target_scene: String) -> void:
	state["scene"] = target_scene
	player_puppet.stop_walk()
	var is_night: bool = (state["time_of_day"] == "night")
	var vfx_key := "%s_%s" % [target_scene, "noche" if is_night else "dia"]
	ambient_vfx.set_scene_mode(vfx_key)

	night_orbs_visual.visible = false
	if obs_beacon_visual != null:
		obs_beacon_visual.visible = false
	if wetland_murky_visual != null:
		wetland_murky_visual.visible = false
	bg_sprite.material = null

	if target_scene == "claro":
		chipy_puppet.visible = true
		buho_puppet.visible = state["met_arquimedes"] or state["water_restored"] or is_night

		if not is_night:
			chipy_puppet.position = Vector2(1055, 866)
			chipy_puppet.set_target_height_px(152.0)
			buho_puppet.position = Vector2(1385, 864)
			buho_puppet.set_target_height_px(218.0)
			player_puppet.position = Vector2(880, 888)
			player_puppet.set_target_height_px(_compute_depth_height(player_puppet.position.y))

			audio.set_mode("day")
			badge_lbl.text = "El Claro del Umbral · Día"
			if state["water_restored"]:
				_set_bg_texture("res://assets/fondos/escena_1_claro_agua_dia.jpg")
				bg_water_mat.set_shader_parameter("scene_kind", 1)
				bg_sprite.material = bg_water_mat
				if not state["seen_water_in_claro"]:
					state["seen_water_in_claro"] = true
					_on_first_return_to_restored_claro()
			else:
				_set_bg_texture("res://assets/fondos/escena_1_claro_seco_dia.jpg")
		else:
			# De noche, Chipy y el jugador están sobre el pasto seco de la orilla izquierda y Arquímedes sobre el pasto seco de la derecha
			chipy_puppet.position = Vector2(685, 825)
			chipy_puppet.set_target_height_px(146.0)
			buho_puppet.position = Vector2(1435, 812)
			buho_puppet.set_target_height_px(212.0)
			player_puppet.position = Vector2(520, 836)
			player_puppet.set_target_height_px(_compute_depth_height(player_puppet.position.y))

			audio.set_mode("night")
			badge_lbl.text = "El Claro Mágico · Noche"
			_set_bg_texture("res://assets/fondos/escena_3_claro_noche.jpg")
			bg_water_mat.set_shader_parameter("scene_kind", 2)
			bg_sprite.material = bg_water_mat
			_populate_ambient_night_orbs()
			night_orbs_visual.visible = true

	elif target_scene == "compuerta":
		audio.set_mode("night_gate" if is_night else "gate")
		_set_bg_texture("res://assets/fondos/escena_2_compuerta_abierta_dia.jpg")
		bg_water_mat.set_shader_parameter("scene_kind", 0)
		if state["water_restored"]:
			bg_water_mat.set_shader_parameter("gate_lift", 1.0)
			bg_water_mat.set_shader_parameter("stream_flow", 1.0)
		else:
			bg_water_mat.set_shader_parameter("gate_lift", 0.0)
			bg_water_mat.set_shader_parameter("stream_flow", 0.0)
		bg_sprite.material = bg_water_mat

		chipy_puppet.visible = false
		buho_puppet.visible = false
		badge_lbl.text = "Antiguo Puesto y Compuerta · %s" % ("Noche" if is_night else "Día")
		player_puppet.position = Vector2(445, 885)
		player_puppet.set_target_height_px(_compute_depth_height(885.0))

		if not state["visited_compuerta"]:
			state["visited_compuerta"] = true
			_open_scroll("Escena 2 · El Borde del Bosque", "El Puesto Olvidado", [
				"Siguiendo el cauce seco del arroyo, el sendero desemboca frente a una pequeña cabaña de madera cubierta de musgo: el antiguo puesto de guardabosques, abandonado hace años cuando el pueblo dejó de mirar hacia este lado del monte.\n\nCruzando el agua, una vieja compuerta de madera y hierro mantiene detenido todo el caudal. A su costado, sobre un poste inclinado, hay una caja eléctrica oxidada que controlaba su apertura."
			], "Explorar el puesto", func() -> void:
				objective_lbl.text = "Objetivo: Explorá la cabaña y repará la caja eléctrica del poste"
				_set_dialogue(state["player_name"], "player", "asombro", "Así que esta es la compuerta... Toda el agua está retenida detrás. Voy a revisar la puerta de la cabaña y la caja eléctrica del poste.")
			)

	elif target_scene == "cabana":
		audio.set_mode("night_cabin" if is_night else "cabin")
		_set_bg_texture("res://assets/fondos/escena_2b_cabana_interior.jpg")
		chipy_puppet.visible = false
		buho_puppet.visible = false
		badge_lbl.text = "Interior de la Cabaña · %s" % ("Noche" if is_night else "Día")
		player_puppet.position = Vector2(490, 885)
		player_puppet.set_target_height_px(_compute_depth_height(885.0))
		if not state["visited_cabin"]:
			state["visited_cabin"] = true
			_set_dialogue(state["player_name"], "player", "asombro", "¡Logré abrir la puerta! Huele a madera vieja y hierbas secas... Hay instrumentos antiguos y un diario abierto sobre la mesa.")

	elif target_scene == "observatorio":
		audio.set_mode("night")
		_set_bg_texture("res://assets/fondos/escena_4_observatorio_noche.jpg")
		chipy_puppet.visible = true
		chipy_puppet.position = Vector2(725, 826)
		chipy_puppet.set_target_height_px(136.0)
		buho_puppet.visible = true
		buho_puppet.position = Vector2(880, 818)
		buho_puppet.set_target_height_px(198.0)
		badge_lbl.text = "Cap. 2 · Observatorio de las Copas · Noche"
		player_puppet.position = Vector2(510, 892)
		player_puppet.set_target_height_px(_compute_depth_height(892.0))
		_populate_ambient_night_orbs()
		night_orbs_visual.visible = true
		if obs_beacon_visual != null:
			obs_beacon_visual.visible = bool(state["obs_puzzle"]["solved"])

		if not state["visited_observatorio"]:
			state["visited_observatorio"] = true
			_open_scroll("Capítulo 2 · Las Alturas del Bosque", "El Mirador del Observatorio", [
				"Guiados por el Mapa del Guardabosques y la aguja fiel de la Brújula antigua, subieron por una escalera de madera y sogas tejida entre las ramas gigantes del roble mayor.\n\nAllí arriba, por encima del murmullo del arroyo, se abría una terraza circular frente a un mar de copas y estrellas. Un antiguo telescopio de bronce y una mesa de piedra tallada aguardaban en silencio.",
				"—Aquí trabajábamos junto al último guardabosques —explicó el Maestro Arquímedes mirando el horizonte—. El resplandor blanco de la ciudad desorienta a las aves migratorias nocturnas. Si limpiamos la resina vieja de la mesa de piedra, la leemos con tu Lupa y calibramos el telescopio, podremos encender otra vez el Faro Estelar de luz ámbar."
			], "Explorar el Observatorio", func() -> void:
				objective_lbl.text = "Objetivo: Limpiá y examiná la mesa de piedra con la Lupa y calibrá el Telescopio"
				_set_dialogue("Maestro Arquímedes", "buho", "asombro", "Inspeccioná primero la mesa de piedra de la derecha usando un Paño húmedo y tu Lupa de latón, %s." % state["player_name"])
			)

	elif target_scene == "invernadero":
		audio.set_mode("gate")
		_set_bg_texture("res://assets/fondos/escena_5_invernadero_humedal.jpg")
		chipy_puppet.visible = true
		chipy_puppet.position = Vector2(735, 825)
		chipy_puppet.set_target_height_px(138.0)
		buho_puppet.visible = true
		buho_puppet.position = Vector2(885, 820)
		buho_puppet.set_target_height_px(202.0)
		badge_lbl.text = "Cap. 3 · Invernadero del Humedal · Bruma del Alba"
		player_puppet.position = Vector2(545, 888)
		player_puppet.set_target_height_px(_compute_depth_height(888.0))
		_populate_ambient_night_orbs()
		night_orbs_visual.visible = true
		if wetland_murky_visual != null:
			wetland_murky_visual.visible = not bool(state["greenhouse_puzzle"]["solved"])

		if not state["visited_invernadero"]:
			state["visited_invernadero"] = true
			_open_scroll("Capítulo 3 · La Frontera del Bosque", "El Viejo Invernadero del Humedal", [
				"Siguiendo lo que vieron por el ocular del telescopio, descendieron entre la bruma azul del alba hasta donde el bosque toca los primeros límites de Valle Alto.\n\nFrente a un sendero de lajas antiguas se alzaba la cúpula de hierro y vidrio del Viejo Invernadero. A su derecha, una tubería gris de las obras volcaba agua turbia sobre el estanque del humedal.",
				"—Este humedal es el riñón natural entre el bosque y tu pueblo —explicó el Maestro Arquímedes señalando el estanque—. Adentro del invernadero crecen las raíces acuáticas purificadoras, pero el Guardabosques cerró la puerta con un código de 3 cifras que dejó tallado en la corteza del gran roble del Claro."
			], "Explorar el Humedal", func() -> void:
				objective_lbl.text = "Objetivo: Abrí el Invernadero (código en el roble del Claro con Lupa) y armá el Biofiltro"
				_set_dialogue("Chipy", "chipy", "asombro", "¡Mirá esa cañería gris ensuciando el estanque, %s! Busquemos materiales por acá y abramos la puerta de hierro del Invernadero para armar un filtro vivo en tu Mochila." % state["player_name"])
			)

	_apply_lighting_for_scene()
	_rebuild_scene_hotspots()

func _populate_ambient_night_orbs() -> void:
	for c in night_orbs_visual.get_children():
		c.queue_free()
	var coords := [Vector2(280, 740), Vector2(560, 610), Vector2(830, 670), Vector2(1010, 520), Vector2(1460, 710), Vector2(1660, 590)]
	for p in coords:
		var dot := Polygon2D.new()
		dot.polygon = PackedVector2Array([Vector2(-6, 0), Vector2(0, -6), Vector2(6, 0), Vector2(0, 6)])
		dot.color = Color(1.0, 0.93, 0.62, 0.75)
		dot.position = p
		night_orbs_visual.add_child(dot)

# ---------------- UI & ARTISANAL MODALS ----------------

func _styled_pill_button(txt: String) -> Button:
	var btn := Button.new()
	btn.text = txt
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_font_override("font", font_hand_bold)
	btn.add_theme_font_size_override("font_size", 18)
	btn.add_theme_color_override("font_color", Color(0.18, 0.13, 0.08))
	btn.add_theme_color_override("font_hover_color", Color(0.10, 0.07, 0.04))

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.96, 0.93, 0.85, 0.92)
	sb.border_color = Color(0.46, 0.36, 0.24, 0.88)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	btn.add_theme_stylebox_override("normal", sb)

	var sbh := sb.duplicate() as StyleBoxFlat
	sbh.bg_color = Color(0.91, 0.95, 0.89, 0.98)
	sbh.border_color = Color(0.34, 0.46, 0.33, 1.0)
	btn.add_theme_stylebox_override("hover", sbh)
	btn.add_theme_stylebox_override("pressed", sbh)
	return btn

func _primary_green_button(txt: String) -> Button:
	var btn := Button.new()
	btn.text = txt
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_font_override("font", font_hand_bold)
	btn.add_theme_font_size_override("font_size", 21)
	btn.add_theme_color_override("font_color", Color(1, 1, 1))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.34, 0.46, 0.33, 1.0)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 20
	sb.content_margin_right = 20
	sb.content_margin_top = 9
	sb.content_margin_bottom = 9
	btn.add_theme_stylebox_override("normal", sb)
	var sbh := sb.duplicate() as StyleBoxFlat
	sbh.bg_color = Color(0.27, 0.38, 0.26, 1.0)
	btn.add_theme_stylebox_override("hover", sbh)
	btn.add_theme_stylebox_override("pressed", sbh)
	return btn

func _build_ui() -> void:
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)

	# Top Floating HUD
	hud_bar = PanelContainer.new()
	hud_bar.visible = false
	hud_bar.position = Vector2(24, 16)
	hud_bar.size = Vector2(VIEW_W - 48, 62)
	var hud_sb := StyleBoxFlat.new()
	hud_sb.bg_color = Color(0.95, 0.91, 0.83, 0.90)
	hud_sb.border_color = Color(0.68, 0.58, 0.44, 0.9)
	hud_sb.set_border_width_all(2)
	hud_sb.set_corner_radius_all(14)
	hud_sb.content_margin_left = 18
	hud_sb.content_margin_right = 18
	hud_sb.content_margin_top = 8
	hud_sb.content_margin_bottom = 8
	hud_bar.add_theme_stylebox_override("panel", hud_sb)
	ui_layer.add_child(hud_bar)

	var hud_row := HBoxContainer.new()
	hud_row.add_theme_constant_override("separation", 14)
	hud_bar.add_child(hud_row)

	badge_lbl = Label.new()
	badge_lbl.text = "El Claro del Umbral · Día"
	badge_lbl.add_theme_font_override("font", font_hand_bold)
	badge_lbl.add_theme_font_size_override("font_size", 19)
	badge_lbl.add_theme_color_override("font_color", Color(0.22, 0.16, 0.10))
	hud_row.add_child(badge_lbl)

	objective_lbl = Label.new()
	objective_lbl.text = "Objetivo: Explorá el claro"
	objective_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	objective_lbl.add_theme_font_override("font", font_hand)
	objective_lbl.add_theme_font_size_override("font_size", 19)
	objective_lbl.add_theme_color_override("font_color", Color(0.36, 0.28, 0.20))
	hud_row.add_child(objective_lbl)

	hud_row.add_child(_hud_icon_btn("res://assets/ui/icono_historia.png", "Historia", func() -> void:
		if not last_scroll_data.is_empty():
			_open_scroll(last_scroll_data["chapter"], last_scroll_data["title"], last_scroll_data["pages"], "Cerrar pergamino")
	))
	hud_row.add_child(_hud_icon_btn("res://assets/ui/icono_libro.png", "Libro", _open_journal_modal))

	var bp_btn := _hud_icon_btn("res://assets/ui/icono_mochila.png", "Mochila", _open_backpack_modal)
	backpack_count_lbl = Label.new()
	backpack_count_lbl.text = "(0)"
	backpack_count_lbl.add_theme_font_override("font", font_hand_bold)
	backpack_count_lbl.add_theme_font_size_override("font_size", 18)
	backpack_count_lbl.add_theme_color_override("font_color", Color(0.22, 0.16, 0.10))
	bp_btn.get_child(0).add_child(backpack_count_lbl)
	hud_row.add_child(bp_btn)

	var aud_btn := _styled_pill_button("")
	audio_icon_rect = TextureRect.new()
	audio_icon_rect.texture = load("res://assets/ui/icono_volumen.png")
	audio_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	audio_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	audio_icon_rect.custom_minimum_size = Vector2(28, 28)
	aud_btn.custom_minimum_size = Vector2(46, 40)
	aud_btn.add_child(audio_icon_rect)
	audio_icon_rect.position = Vector2(9, 6)
	aud_btn.pressed.connect(func() -> void:
		var m := audio.toggle_mute()
		audio_icon_rect.texture = load("res://assets/ui/icono_volumen_mute.png" if m else "res://assets/ui/icono_volumen.png")
	)
	hud_row.add_child(aud_btn)

	var fs_btn := _styled_pill_button("[ ]")
	fs_btn.tooltip_text = "Pantalla completa"
	fs_btn.pressed.connect(func() -> void:
		var cur := DisplayServer.window_get_mode()
		if cur == DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	)
	hud_row.add_child(fs_btn)

	# Bottom Floating Dialogue Box
	dialogue_panel = PanelContainer.new()
	dialogue_panel.visible = false
	dialogue_panel.position = Vector2(360, VIEW_H - 188)
	dialogue_panel.size = Vector2(1200, 168)
	var d_sb := hud_sb.duplicate() as StyleBoxFlat
	d_sb.bg_color = Color(0.96, 0.92, 0.84, 0.95)
	dialogue_panel.add_theme_stylebox_override("panel", d_sb)
	dialogue_panel.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and is_typing:
			_finish_typing_now()
	)
	ui_layer.add_child(dialogue_panel)

	var d_hbox := HBoxContainer.new()
	d_hbox.add_theme_constant_override("separation", 18)
	dialogue_panel.add_child(d_hbox)

	portrait_rect = TextureRect.new()
	portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	portrait_rect.custom_minimum_size = Vector2(128, 128)
	d_hbox.add_child(portrait_rect)

	var d_vbox := VBoxContainer.new()
	d_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	d_hbox.add_child(d_vbox)

	var d_top := HBoxContainer.new()
	d_vbox.add_child(d_top)
	speaker_lbl = Label.new()
	speaker_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	speaker_lbl.add_theme_font_override("font", font_calligraphic)
	speaker_lbl.add_theme_font_size_override("font_size", 32)
	speaker_lbl.add_theme_color_override("font_color", Color(0.49, 0.21, 0.23))
	d_top.add_child(speaker_lbl)

	var hide_d_btn := _styled_pill_button("X")
	hide_d_btn.pressed.connect(func() -> void:
		_finish_typing_now()
		dialogue_panel.visible = false
	)
	d_top.add_child(hide_d_btn)

	dialogue_lbl = RichTextLabel.new()
	dialogue_lbl.fit_content = true
	dialogue_lbl.scroll_active = false
	dialogue_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dialogue_lbl.add_theme_font_override("normal_font", font_hand)
	dialogue_lbl.add_theme_font_size_override("normal_font_size", 21)
	dialogue_lbl.add_theme_color_override("default_color", Color(0.17, 0.13, 0.09))
	d_vbox.add_child(dialogue_lbl)

	choices_box = HBoxContainer.new()
	choices_box.add_theme_constant_override("separation", 10)
	d_vbox.add_child(choices_box)

	_build_parchment_scroll_modal()
	_build_inspect_modal()
	_build_backpack_modal()
	_build_journal_modal()
	_build_circuit_modal()
	_build_cabin_door_modal()
	_build_tree_modal()
	_build_observatory_modal()
	_build_eyepiece_modal()
	_build_bark_zoom_modal()
	_build_greenhouse_lock_modal()
	_build_wetland_basin_modal()

func _hud_icon_btn(icon_path: String, txt: String, cb: Callable) -> Button:
	var btn := _styled_pill_button("")
	var hb := HBoxContainer.new()
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_theme_constant_override("separation", 6)
	var ic := TextureRect.new()
	ic.texture = load(icon_path)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.custom_minimum_size = Vector2(26, 26)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(ic)
	var lb := Label.new()
	lb.text = txt
	lb.add_theme_font_override("font", font_hand_bold)
	lb.add_theme_font_size_override("font_size", 18)
	lb.add_theme_color_override("font_color", Color(0.18, 0.13, 0.08))
	lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(lb)
	btn.custom_minimum_size = Vector2(132, 40)
	btn.add_child(hb)
	hb.position = Vector2(12, 6)
	btn.pressed.connect(cb)
	return btn

func _make_modal_backdrop() -> ColorRect:
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.04, 0.03, 0.74)
	bg.size = Vector2(VIEW_W, VIEW_H)
	bg.visible = false
	ui_layer.add_child(bg)
	return bg

func _build_parchment_scroll_modal() -> void:
	scroll_modal = _make_modal_backdrop()

	var paper := TextureRect.new()
	paper.texture = tex_parchment
	paper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	paper.stretch_mode = TextureRect.STRETCH_SCALE
	paper.size = Vector2(1180, 760)
	paper.position = Vector2((VIEW_W - 1180) * 0.5, (VIEW_H - 760) * 0.5)
	scroll_modal.add_child(paper)

	var vbox := VBoxContainer.new()
	vbox.position = Vector2(135, 92)
	vbox.size = Vector2(910, 575)
	vbox.add_theme_constant_override("separation", 10)
	paper.add_child(vbox)

	scroll_chapter_lbl = Label.new()
	scroll_chapter_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	scroll_chapter_lbl.add_theme_font_override("font", font_hand_bold)
	scroll_chapter_lbl.add_theme_font_size_override("font_size", 19)
	scroll_chapter_lbl.add_theme_color_override("font_color", Color(0.48, 0.22, 0.18))
	vbox.add_child(scroll_chapter_lbl)

	scroll_title_lbl = Label.new()
	scroll_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	scroll_title_lbl.add_theme_font_override("font", font_calligraphic)
	scroll_title_lbl.add_theme_font_size_override("font_size", 52)
	scroll_title_lbl.add_theme_color_override("font_color", Color(0.20, 0.13, 0.06))
	vbox.add_child(scroll_title_lbl)

	scroll_body_lbl = RichTextLabel.new()
	scroll_body_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll_body_lbl.add_theme_font_override("normal_font", font_calligraphic)
	scroll_body_lbl.add_theme_font_size_override("normal_font_size", 35)
	scroll_body_lbl.add_theme_color_override("default_color", Color(0.18, 0.12, 0.06))
	vbox.add_child(scroll_body_lbl)

	var foot := HBoxContainer.new()
	vbox.add_child(foot)

	scroll_page_lbl = Label.new()
	scroll_page_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_page_lbl.add_theme_font_override("font", font_hand_bold)
	scroll_page_lbl.add_theme_font_size_override("font_size", 19)
	scroll_page_lbl.add_theme_color_override("font_color", Color(0.36, 0.25, 0.14))
	foot.add_child(scroll_page_lbl)

	scroll_prev_btn = _styled_pill_button("<< Anterior")
	scroll_prev_btn.pressed.connect(func() -> void:
		if scroll_idx > 0:
			scroll_idx -= 1
			audio.play_sfx("paper")
			_refresh_scroll_page()
	)
	foot.add_child(scroll_prev_btn)

	scroll_next_btn = _primary_green_button("Siguiente >>")
	scroll_next_btn.pressed.connect(func() -> void:
		if scroll_idx < scroll_pages.size() - 1:
			scroll_idx += 1
			audio.play_sfx("paper")
			_refresh_scroll_page()
		else:
			scroll_modal.visible = false
			if scroll_cb.is_valid():
				var cb := scroll_cb
				scroll_cb = Callable()
				cb.call()
	)
	foot.add_child(scroll_next_btn)

func _open_scroll(chapter: String, title: String, pages: Array, finish_txt: String = "Continuar", cb: Callable = Callable()) -> void:
	scroll_pages = pages
	scroll_idx = 0
	scroll_finish_text = finish_txt
	scroll_cb = cb
	last_scroll_data = {"chapter": chapter, "title": title, "pages": pages}
	scroll_chapter_lbl.text = chapter
	scroll_title_lbl.text = title
	_refresh_scroll_page()
	scroll_modal.visible = true
	audio.play_sfx("paper")

func _refresh_scroll_page() -> void:
	scroll_body_lbl.text = scroll_pages[scroll_idx]
	scroll_page_lbl.text = "Página %d de %d" % [scroll_idx + 1, scroll_pages.size()]
	scroll_prev_btn.visible = scroll_idx > 0
	scroll_next_btn.text = scroll_finish_text if scroll_idx == scroll_pages.size() - 1 else "Siguiente >>"

func _build_inspect_modal() -> void:
	inspect_modal = _make_modal_backdrop()
	var paper := TextureRect.new()
	paper.texture = tex_parchment
	paper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	paper.stretch_mode = TextureRect.STRETCH_SCALE
	paper.size = Vector2(820, 580)
	paper.position = Vector2((VIEW_W - 820) * 0.5, (VIEW_H - 580) * 0.5)
	inspect_modal.add_child(paper)

	var vb := VBoxContainer.new()
	vb.position = Vector2(115, 76)
	vb.size = Vector2(590, 428)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 12)
	paper.add_child(vb)

	inspect_title_lbl = Label.new()
	inspect_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inspect_title_lbl.add_theme_font_override("font", font_calligraphic)
	inspect_title_lbl.add_theme_font_size_override("font_size", 46)
	inspect_title_lbl.add_theme_color_override("font_color", Color(0.22, 0.14, 0.06))
	vb.add_child(inspect_title_lbl)

	inspect_img_rect = TextureRect.new()
	inspect_img_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	inspect_img_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	inspect_img_rect.custom_minimum_size = Vector2(220, 175)
	vb.add_child(inspect_img_rect)

	inspect_desc_lbl = Label.new()
	inspect_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inspect_desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inspect_desc_lbl.add_theme_font_override("font", font_hand)
	inspect_desc_lbl.add_theme_font_size_override("font_size", 20)
	inspect_desc_lbl.add_theme_color_override("font_color", Color(0.24, 0.17, 0.10))
	vb.add_child(inspect_desc_lbl)

	var store_btn := _primary_green_button("Guardar en la mochila")
	store_btn.pressed.connect(_confirm_store_inspected)
	vb.add_child(store_btn)

func _inspect_item(item_id: String) -> void:
	if item_id == "celda":
		if not (state["inventory"] as Array).has("vara_gancho"):
			player_puppet.walk_to(Vector2(525, 775), _compute_depth_height(775.0), func() -> void:
				_set_dialogue(
					state["player_name"], "player", "enojo",
					"¡Allá arriba, sobre las tejuelas del techo de la cabaña, quedó una Celda solar! Está muy alta para alcanzarla con la mano... si combino una rama larga con algún gancho en mi Mochila voy a poder bajarla."
				)
			)
			return
		# Camina hasta debajo del alero y la baja con la Vara con gancho
		player_puppet.walk_to(Vector2(525, 775), _compute_depth_height(775.0), func() -> void:
			_open_inspect_modal_now("celda")
		)
		return
	_open_inspect_modal_now(item_id)

func _open_inspect_modal_now(item_id: String) -> void:
	pending_inspect_id = item_id
	inspect_title_lbl.text = ITEMS[item_id]["name"]
	inspect_img_rect.texture = load(ITEMS[item_id]["img"])
	inspect_desc_lbl.text = ITEMS[item_id]["desc"]
	inspect_modal.visible = true
	audio.play_sfx("chime")

func _confirm_store_inspected() -> void:
	if pending_inspect_id == "":
		return
	var item_id := pending_inspect_id
	pending_inspect_id = ""
	if not (state["inventory"] as Array).has(item_id):
		(state["inventory"] as Array).append(item_id)
		backpack_count_lbl.text = "(%d)" % (state["inventory"] as Array).size()
	if item_nodes.has(item_id) and is_instance_valid(item_nodes[item_id]):
		(item_nodes[item_id] as Node).queue_free()
	inspect_modal.visible = false

	if item_id == "llave":
		_add_journal("Misterio: Encontraste una llave antigua de bronce con una hoja grabada.")
	elif item_id == "semilla":
		_add_journal("Misterio: Encontraste una semilla luminosa tibia al tacto.")

	var future := item_id in ["llave", "semilla", "lupa", "brujula", "mapa"]
	_set_dialogue(
		state["player_name"], "player",
		"asombro" if future else "alegre",
		"¡Qué hallazgo! Guardé \"%s\" en mi mochila." % ITEMS[item_id]["name"]
	)

func _build_backpack_modal() -> void:
	backpack_modal = _make_modal_backdrop()
	var satchel := TextureRect.new()
	satchel.texture = tex_backpack_panel
	satchel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	satchel.stretch_mode = TextureRect.STRETCH_SCALE
	satchel.size = Vector2(1080, 710)
	satchel.position = Vector2((VIEW_W - 1080) * 0.5, (VIEW_H - 710) * 0.5)
	backpack_modal.add_child(satchel)

	var vb := VBoxContainer.new()
	vb.position = Vector2(96, 68)
	vb.size = Vector2(888, 574)
	vb.add_theme_constant_override("separation", 12)
	satchel.add_child(vb)

	var head := HBoxContainer.new()
	vb.add_child(head)
	var title := Label.new()
	title.text = "Tu Mochila de Exploración"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_override("font", font_calligraphic)
	title.add_theme_font_size_override("font_size", 44)
	title.add_theme_color_override("font_color", Color(0.22, 0.15, 0.08))
	head.add_child(title)
	var cl := _styled_pill_button("X Cerrar")
	cl.pressed.connect(func() -> void:
		selected_combine_id = ""
		backpack_modal.visible = false
	)
	head.add_child(cl)

	backpack_combine_lbl = Label.new()
	backpack_combine_lbl.text = "Tip: Tocá 'Combinar...' en un objeto y luego elegí otro para crear herramientas nuevas."
	backpack_combine_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	backpack_combine_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	backpack_combine_lbl.add_theme_font_override("font", font_hand_bold)
	backpack_combine_lbl.add_theme_font_size_override("font_size", 18)
	backpack_combine_lbl.add_theme_color_override("font_color", Color(0.32, 0.22, 0.11))
	vb.add_child(backpack_combine_lbl)

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(sc)
	backpack_grid = GridContainer.new()
	backpack_grid.columns = 3
	backpack_grid.add_theme_constant_override("h_separation", 16)
	backpack_grid.add_theme_constant_override("v_separation", 16)
	sc.add_child(backpack_grid)

func _find_recipe(item_a: String, item_b: String) -> Dictionary:
	for r in RECIPES:
		if (r["a"] == item_a and r["b"] == item_b) or (r["a"] == item_b and r["b"] == item_a):
			return r
	return {}

func _try_combine_items(item_a: String, item_b: String) -> void:
	var rec := _find_recipe(item_a, item_b)
	selected_combine_id = ""
	if rec.is_empty():
		audio.play_sfx("click")
		if (item_a == "pano" or item_b == "pano"):
			backpack_combine_lbl.text = "Para humedecer el Paño de lino seco, acercate al agua limpia del arroyo (o usá 'Mojar en el arroyo')."
		else:
			backpack_combine_lbl.text = "No parece servir unir \"%s\" con \"%s\"." % [ITEMS[item_a]["name"], ITEMS[item_b]["name"]]
		_refresh_backpack_grid()
		return

	var inv: Array = state["inventory"]
	var res_id: String = rec["result"]
	inv.erase(item_a)
	inv.erase(item_b)
	if not inv.has(res_id):
		inv.append(res_id)
	backpack_count_lbl.text = "(%d)" % inv.size()
	audio.play_sfx("orb")
	_add_journal("Combinación en Mochila: Uniste %s + %s -> %s." % [ITEMS[item_a]["name"], ITEMS[item_b]["name"], ITEMS[res_id]["name"]])
	_rebuild_scene_hotspots()
	_refresh_backpack_grid()
	backpack_combine_lbl.text = rec["msg"]
	_set_dialogue(state["player_name"], "player", "alegre", rec["msg"])

func _wet_linen_cloth_in_stream() -> void:
	var inv: Array = state["inventory"]
	if not inv.has("pano"):
		return
	inv.erase("pano")
	if not inv.has("pano_humedo"):
		inv.append("pano_humedo")
	backpack_count_lbl.text = "(%d)" % inv.size()
	audio.play_sfx("chime")
	_add_journal("Preparaste un Paño de lino húmedo con el agua limpia del arroyo.")
	_rebuild_scene_hotspots()
	if backpack_modal.visible:
		_refresh_backpack_grid()
		backpack_combine_lbl.text = "¡Humedeciste el paño en el agua limpia del arroyo! Obtuviste Paño de lino húmedo."
	_set_dialogue(state["player_name"], "player", "alegre", "¡Mojé el paño de lino en el agua cristalina del arroyo! Ahora tengo un Paño de lino húmedo para limpiar resina o piedra.")

func _open_backpack_modal() -> void:
	selected_combine_id = ""
	backpack_combine_lbl.text = "Tip: Tocá 'Combinar...' en un objeto y luego elegí otro para crear herramientas nuevas."
	_refresh_backpack_grid()
	backpack_modal.visible = true

func _refresh_backpack_grid() -> void:
	for c in backpack_grid.get_children():
		c.queue_free()
	var inv: Array = state["inventory"]
	if inv.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "Tu mochila está vacía todavía. Buscá bien entre los rincones del bosque."
		empty_lbl.add_theme_font_override("font", font_calligraphic)
		empty_lbl.add_theme_font_size_override("font_size", 32)
		empty_lbl.add_theme_color_override("font_color", Color(0.28, 0.20, 0.12))
		backpack_grid.add_child(empty_lbl)
		return

	for item_id_v in inv:
		var item_id: String = item_id_v
		var is_selected := (selected_combine_id == item_id)
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(280, 232)
		var csb := StyleBoxFlat.new()
		csb.bg_color = Color(0.91, 0.96, 0.89, 0.98) if is_selected else Color(0.97, 0.94, 0.87, 0.94)
		csb.border_color = Color(0.30, 0.50, 0.30, 1.0) if is_selected else Color(0.56, 0.43, 0.28, 0.85)
		csb.set_border_width_all(3 if is_selected else 2)
		csb.set_corner_radius_all(12)
		csb.content_margin_left = 10
		csb.content_margin_right = 10
		csb.content_margin_top = 8
		csb.content_margin_bottom = 8
		card.add_theme_stylebox_override("panel", csb)

		var cv := VBoxContainer.new()
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 4)
		card.add_child(cv)

		var ir := TextureRect.new()
		ir.texture = load(ITEMS[item_id]["img"])
		ir.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ir.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ir.custom_minimum_size = Vector2(76, 62)
		cv.add_child(ir)

		var nm := Label.new()
		nm.text = ITEMS[item_id]["name"]
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.add_theme_font_override("font", font_hand_bold)
		nm.add_theme_font_size_override("font_size", 18)
		nm.add_theme_color_override("font_color", Color(0.20, 0.14, 0.08))
		cv.add_child(nm)

		var ds := Label.new()
		ds.text = ITEMS[item_id]["desc"]
		ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ds.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ds.add_theme_font_override("font", font_hand)
		ds.add_theme_font_size_override("font_size", 13)
		ds.add_theme_color_override("font_color", Color(0.36, 0.28, 0.20))
		cv.add_child(ds)

		var btn_row := HBoxContainer.new()
		btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
		btn_row.add_theme_constant_override("separation", 6)
		cv.add_child(btn_row)

		if item_id == "farol" and state["time_of_day"] == "night":
			var eq_btn := _primary_green_button("Equipado (OK)" if state["lantern_equipped"] else "Alumbrar")
			eq_btn.add_theme_font_size_override("font_size", 16)
			eq_btn.pressed.connect(func() -> void:
				state["lantern_equipped"] = true
				backpack_modal.visible = false
				_apply_lighting_for_scene()
				objective_lbl.text = "Objetivo: Buscá los 3 orbes con el farol (%d/3) e inspeccioná el gran árbol" % (state["orbs_collected"] as Array).size()
				if state["scene"] == "claro":
					_talk_to_chipy()
			)
			btn_row.add_child(eq_btn)

		if item_id == "pano" and state["water_restored"] and (state["scene"] in ["claro", "compuerta", "invernadero"]):
			var wet_btn := _primary_green_button("Mojar en arroyo")
			wet_btn.add_theme_font_size_override("font_size", 15)
			wet_btn.pressed.connect(_wet_linen_cloth_in_stream)
			btn_row.add_child(wet_btn)

		if selected_combine_id == "":
			if inv.size() >= 2:
				var cb_btn := _styled_pill_button("Combinar...")
				cb_btn.add_theme_font_size_override("font_size", 15)
				cb_btn.pressed.connect(func() -> void:
					selected_combine_id = item_id
					audio.play_sfx("click")
					backpack_combine_lbl.text = "Combinar \"%s\" con... (elegí otro objeto de la mochila)" % ITEMS[item_id]["name"]
					_refresh_backpack_grid()
				)
				btn_row.add_child(cb_btn)
		elif is_selected:
			var cancel_btn := _styled_pill_button("Cancelar")
			cancel_btn.add_theme_font_size_override("font_size", 15)
			cancel_btn.pressed.connect(func() -> void:
				selected_combine_id = ""
				audio.play_sfx("click")
				backpack_combine_lbl.text = "Combinación cancelada."
				_refresh_backpack_grid()
			)
			btn_row.add_child(cancel_btn)
		else:
			var join_btn := _primary_green_button("Unir con este")
			join_btn.add_theme_font_size_override("font_size", 15)
			join_btn.pressed.connect(func() -> void:
				_try_combine_items(selected_combine_id, item_id)
			)
			btn_row.add_child(join_btn)

		backpack_grid.add_child(card)

func _build_journal_modal() -> void:
	journal_modal = _make_modal_backdrop()
	var paper := TextureRect.new()
	paper.texture = tex_parchment
	paper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	paper.stretch_mode = TextureRect.STRETCH_SCALE
	paper.size = Vector2(1080, 720)
	paper.position = Vector2((VIEW_W - 1080) * 0.5, (VIEW_H - 720) * 0.5)
	journal_modal.add_child(paper)

	var vb := VBoxContainer.new()
	vb.position = Vector2(135, 86)
	vb.size = Vector2(810, 548)
	vb.add_theme_constant_override("separation", 12)
	paper.add_child(vb)

	var head := HBoxContainer.new()
	vb.add_child(head)
	var title := Label.new()
	title.text = "Libro del Claro — Maestro Arquímedes"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_override("font", font_calligraphic)
	title.add_theme_font_size_override("font_size", 46)
	title.add_theme_color_override("font_color", Color(0.22, 0.14, 0.06))
	head.add_child(title)
	var cl := _styled_pill_button("X Cerrar")
	cl.pressed.connect(func() -> void: journal_modal.visible = false)
	head.add_child(cl)

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(sc)
	journal_vbox = VBoxContainer.new()
	journal_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	journal_vbox.add_theme_constant_override("separation", 12)
	sc.add_child(journal_vbox)

func _open_journal_modal() -> void:
	for c in journal_vbox.get_children():
		c.queue_free()
	for entry in state["journal"]:
		var lb := Label.new()
		lb.text = "-  " + str(entry)
		lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lb.add_theme_font_override("font", font_calligraphic)
		lb.add_theme_font_size_override("font_size", 32)
		lb.add_theme_color_override("font_color", Color(0.20, 0.13, 0.06))
		journal_vbox.add_child(lb)
	journal_modal.visible = true
	audio.play_sfx("paper")

# ---------------- PUZZLES ----------------

func _build_circuit_modal() -> void:
	circuit_modal = _make_modal_backdrop()
	var satchel := TextureRect.new()
	satchel.texture = tex_backpack_panel
	satchel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	satchel.stretch_mode = TextureRect.STRETCH_SCALE
	satchel.size = Vector2(1140, 650)
	satchel.position = Vector2((VIEW_W - 1140) * 0.5, (VIEW_H - 650) * 0.5)
	circuit_modal.add_child(satchel)

	var vb := VBoxContainer.new()
	vb.position = Vector2(96, 68)
	vb.size = Vector2(948, 514)
	vb.add_theme_constant_override("separation", 18)
	satchel.add_child(vb)

	var head := HBoxContainer.new()
	vb.add_child(head)
	var title := Label.new()
	title.text = "Caja Eléctrica de la Compuerta"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_override("font", font_calligraphic)
	title.add_theme_font_size_override("font_size", 44)
	title.add_theme_color_override("font_color", Color(0.20, 0.14, 0.08))
	head.add_child(title)
	var cl := _styled_pill_button("X")
	cl.pressed.connect(func() -> void: circuit_modal.visible = false)
	head.add_child(cl)

	var hint := Label.new()
	hint.text = "Para abrir la compuerta del arroyo, la corriente debe recorrer un circuito cerrado completo."
	hint.add_theme_font_override("font", font_hand)
	hint.add_theme_font_size_override("font_size", 20)
	hint.add_theme_color_override("font_color", Color(0.32, 0.24, 0.16))
	vb.add_child(hint)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	vb.add_child(row)

	_add_circuit_step(row, "lever", "1. Palanca", "Atascada con hojas", "Usar Rama", func() -> void:
		var inv_c: Array = state["inventory"]
		if not inv_c.has("rama") and not inv_c.has("vara_gancho"):
			circuit_feedback_lbl.text = "Necesitás una rama resistente (o tu vara con gancho) para destrabar la palanca."
			return
		state["circuit"]["lever"] = true
		audio.play_sfx("click")
		circuit_feedback_lbl.text = "Despejaste la palanca con firmeza."
		_refresh_circuit_ui()
	)
	_add_circuit_step(row, "solar", "2. Celda Solar", "Sin fuente", "Colocar Celda", func() -> void:
		if not (state["inventory"] as Array).has("celda"):
			circuit_feedback_lbl.text = "Todavía no encontraste la celda solar cerca de la cabaña."
			return
		state["circuit"]["solar"] = true
		audio.play_sfx("click")
		circuit_feedback_lbl.text = "Celda solar conectada: ¡ya hay energía!"
		_refresh_circuit_ui()
	)
	_add_circuit_step(row, "wire", "3. Cable de Cobre", "Circuito abierto", "Unir Cable", func() -> void:
		if not (state["inventory"] as Array).has("cable"):
			circuit_feedback_lbl.text = "Falta el cable de cobre (Chipy lo escondió dentro del tronco hueco del Claro)."
			return
		state["circuit"]["wire"] = true
		audio.play_sfx("click")
		circuit_feedback_lbl.text = "Cable de cobre conectado."
		_refresh_circuit_ui()
	)
	_add_circuit_step(row, "switch", "4. Interruptor", "Apagado", "Encender", func() -> void:
		var c: Dictionary = state["circuit"]
		if not (c["lever"] and c["solar"] and c["wire"]):
			circuit_feedback_lbl.text = "Maestro Arquímedes: “Antes de accionar el interruptor, completá todo el camino del circuito.”"
			return
		c["switch"] = true
		c["solved"] = true
		_refresh_circuit_ui()
		circuit_modal.visible = false
		_play_sluice_gate_water_opening()
	)

	circuit_feedback_lbl = Label.new()
	circuit_feedback_lbl.text = "Revisá qué piezas tenés en la mochila para cerrar el circuito."
	circuit_feedback_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	circuit_feedback_lbl.add_theme_font_override("font", font_hand_bold)
	circuit_feedback_lbl.add_theme_font_size_override("font_size", 20)
	circuit_feedback_lbl.add_theme_color_override("font_color", Color(0.24, 0.17, 0.10))
	vb.add_child(circuit_feedback_lbl)

func _add_circuit_step(parent_row: HBoxContainer, key: String, title_t: String, status_t: String, btn_t: String, cb: Callable) -> void:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(210, 220)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.98, 0.95, 0.89, 0.95)
	sb.border_color = Color(0.58, 0.46, 0.32, 0.9)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	card.add_theme_stylebox_override("panel", sb)

	var cv := VBoxContainer.new()
	cv.alignment = BoxContainer.ALIGNMENT_CENTER
	cv.add_theme_constant_override("separation", 12)
	card.add_child(cv)

	var tl := Label.new()
	tl.text = title_t
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_font_override("font", font_hand_bold)
	tl.add_theme_font_size_override("font_size", 20)
	tl.add_theme_color_override("font_color", Color(0.18, 0.13, 0.08))
	cv.add_child(tl)

	var sl := Label.new()
	sl.text = status_t
	sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sl.add_theme_font_override("font", font_hand)
	sl.add_theme_font_size_override("font_size", 16)
	sl.add_theme_color_override("font_color", Color(0.38, 0.30, 0.22))
	cv.add_child(sl)
	circuit_status_lbls[key] = sl

	var b := _primary_green_button(btn_t)
	b.pressed.connect(cb)
	cv.add_child(b)
	parent_row.add_child(card)

func _open_circuit_modal() -> void:
	_refresh_circuit_ui()
	circuit_modal.visible = true

func _refresh_circuit_ui() -> void:
	var c: Dictionary = state["circuit"]
	(circuit_status_lbls["lever"] as Label).text = "Despejada (OK)" if c["lever"] else "Atascada con hojas"
	(circuit_status_lbls["solar"] as Label).text = "Conectada (3V)" if c["solar"] else "Sin fuente"
	(circuit_status_lbls["wire"] as Label).text = "Cable unido (OK)" if c["wire"] else "Circuito abierto"
	(circuit_status_lbls["switch"] as Label).text = "Cerrado (ON)" if c["switch"] else "Apagado"

func _play_sluice_gate_water_opening() -> void:
	state["water_restored"] = true
	audio.stream_unlocked = true
	audio.play_sfx("water_open")
	_add_journal("Electricidad simple: Un circuito cerrado permite que la energía fluya, levantando la compuerta y devolviendo el agua al arroyo.")
	ambient_vfx.trigger_water_splash(Vector2(1140, 825))

	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_method(func(v: float) -> void: bg_water_mat.set_shader_parameter("gate_lift", v), 0.0, 1.0, 2.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_method(func(v: float) -> void: bg_water_mat.set_shader_parameter("stream_flow", v), 0.0, 1.0, 3.0).set_delay(0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	_set_dialogue(
		state["player_name"], "player", "alegre",
		"¡Mirá cómo sube la compuerta y sale el agua con espuma! Todo el cauce seco se está llenando y corre hacia el Claro del Umbral. ¡Voy a volver al Claro para ver cómo cambió!"
	)
	objective_lbl.text = "Objetivo: Regresá al Claro del Umbral para ver el arroyo restaurado"

func _on_first_return_to_restored_claro() -> void:
	state["met_arquimedes"] = true
	buho_puppet.visible = true
	objective_lbl.text = "Objetivo: Hablá con el Maestro Arquímedes cuando quieras aguardar el anochecer"
	_set_dialogue(
		"Chipy", "chipy", "alegre",
		"¡Volvió el agua, %s! ¡Mirá cómo corre cristalina entre las piedras y el musgo! El claro entero volvió a respirar." % state["player_name"],
		[{"label": "Escuchar al Maestro Arquímedes >>", "cb": _arquimedes_propose_dusk}]
	)

func _arquimedes_propose_dusk() -> void:
	_set_dialogue(
		"Maestro Arquímedes", "buho", "alegre",
		"Le devolviste la vida al arroyo, %s. Observá las copas: la tarde empieza a dorarse. Podemos aguardar juntos a que caiga la noche para ver despertar las luces del bosque, o podés seguir recorriendo de día todo lo que quieras." % state["player_name"],
		[
			{"label": "Aguardar juntos a que caiga la noche >>", "cb": _begin_gradual_sunset_to_night},
			{"label": "Seguir explorando de día un rato más", "cb": _keep_exploring_day}
		]
	)

func _keep_exploring_day() -> void:
	_set_dialogue("Maestro Arquímedes", "buho", "alegre", "Tomate tu tiempo, joven viajero. Cuando quieras que aguardemos juntos el anochecer, solo vení a hablar conmigo.")

func _begin_gradual_sunset_to_night() -> void:
	if state["transitioning_time"]:
		return
	state["transitioning_time"] = true
	dialogue_panel.visible = false
	badge_lbl.text = "El Claro del Umbral · Atardecer"
	objective_lbl.text = "El sol cae suavemente detrás de los robles antiguos..."

	var tw := create_tween()
	# 1. Warm golden-amber sunset glow
	tw.tween_property(night_modulate, "color", Color(1.0, 0.78, 0.54, 1.0), 1.5).set_trans(Tween.TRANS_SINE)
	# 2. Deep twilight blue transition
	tw.tween_property(night_modulate, "color", Color(0.26, 0.32, 0.48, 1.0), 1.6).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(_complete_nightfall)

func _complete_nightfall() -> void:
	state["transitioning_time"] = false
	state["time_of_day"] = "night"
	state["phase"] = "night"
	_switch_scene("claro")
	_open_scroll("Escena 3 · El Primer Anochecer", "Cuando el Bosque Enciende sus Luces", [
		"El sol terminó de esconderse tras las colinas y una brisa fresca recorrió el Claro del Umbral. El arroyo recién liberado cantaba ahora bajo las primeras estrellas.\n\nLa noche no cayó de golpe ni trajo sombras temibles: envolvió todo el bosque —desde el claro hasta el viejo puesto— en un azul sereno mientras pequeñas esferas doradas empezaban a flotar sobre el agua."
	], "Explorar la noche mágica", func() -> void:
		objective_lbl.text = "Objetivo: Abrí tu Mochila y encendé el Farol cálido"
		_set_dialogue("Maestro Arquímedes", "buho", "asombro", "Ha llegado la noche a todo el bosque, %s. Abrí tu Mochila y encendé el Farol cálido: la oscuridad no es un enemigo, sino un lienzo donde aparecen las luces de la memoria." % state["player_name"])
	)

func _build_cabin_door_modal() -> void:
	cabin_door_modal = _make_modal_backdrop()
	var paper := TextureRect.new()
	paper.texture = tex_parchment
	paper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	paper.stretch_mode = TextureRect.STRETCH_SCALE
	paper.size = Vector2(980, 630)
	paper.position = Vector2((VIEW_W - 980) * 0.5, (VIEW_H - 630) * 0.5)
	cabin_door_modal.add_child(paper)

	var vb := VBoxContainer.new()
	vb.position = Vector2(130, 82)
	vb.size = Vector2(720, 466)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 16)
	paper.add_child(vb)

	var head := HBoxContainer.new()
	vb.add_child(head)
	var title := Label.new()
	title.text = "Pasador Antiguo de la Cabaña"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_override("font", font_calligraphic)
	title.add_theme_font_size_override("font_size", 46)
	title.add_theme_color_override("font_color", Color(0.20, 0.13, 0.06))
	head.add_child(title)
	var cl := _styled_pill_button("X")
	cl.pressed.connect(func() -> void: cabin_door_modal.visible = false)
	head.add_child(cl)

	var riddle := Label.new()
	riddle.text = "“Para abrir el refugio del bosque, ordená el ciclo que sostiene la vida:\nde la luz que despierta, al agua que nutre, al brote que nace, hasta el árbol que da sombra.”"
	riddle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	riddle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	riddle.add_theme_font_override("font", font_calligraphic)
	riddle.add_theme_font_size_override("font_size", 31)
	riddle.add_theme_color_override("font_color", Color(0.24, 0.16, 0.08))
	vb.add_child(riddle)

	var d_row := HBoxContainer.new()
	d_row.alignment = BoxContainer.ALIGNMENT_CENTER
	d_row.add_theme_constant_override("separation", 22)
	vb.add_child(d_row)

	var syms := ["I. SOL", "II. AGUA", "III. BROTE", "IV. ÁRBOL"]
	cabin_dial_btns.clear()
	for i in range(4):
		var db := _styled_pill_button(syms[state["cabin_dials"][i]])
		db.custom_minimum_size = Vector2(148, 86)
		db.add_theme_font_size_override("font_size", 22)
		var idx := i
		db.pressed.connect(func() -> void:
			if state["cabin_unlocked"]:
				return
			var dials: Array = state["cabin_dials"]
			dials[idx] = (int(dials[idx]) + 1) % 4
			audio.play_sfx("click")
			for k in range(4):
				cabin_dial_btns[k].text = syms[dials[k]]
			if dials[0] == 0 and dials[1] == 1 and dials[2] == 2 and dials[3] == 3:
				state["cabin_unlocked"] = true
				audio.play_sfx("chime")
				cabin_feedback_lbl.text = "¡Clac! El pasador cedió. Abriendo la puerta..."
				_add_journal("Cabaña del Guardabosques: Destrabaste la puerta ordenando el ciclo natural (Sol → Agua → Brote → Árbol).")
				get_tree().create_timer(0.75).timeout.connect(func() -> void:
					cabin_door_modal.visible = false
					_switch_scene("cabana")
				)
		)
		cabin_dial_btns.append(db)
		d_row.add_child(db)

	cabin_feedback_lbl = Label.new()
	cabin_feedback_lbl.text = "Tocá cada disco de madera para girar su símbolo."
	cabin_feedback_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cabin_feedback_lbl.add_theme_font_override("font", font_hand_bold)
	cabin_feedback_lbl.add_theme_font_size_override("font_size", 19)
	cabin_feedback_lbl.add_theme_color_override("font_color", Color(0.32, 0.22, 0.12))
	vb.add_child(cabin_feedback_lbl)

func _open_cabin_door_modal() -> void:
	var syms := ["I. SOL", "II. AGUA", "III. BROTE", "IV. ÁRBOL"]
	for k in range(4):
		cabin_dial_btns[k].text = syms[state["cabin_dials"][k]]
	cabin_door_modal.visible = true

func _build_tree_modal() -> void:
	tree_modal = _make_modal_backdrop()
	var satchel := TextureRect.new()
	satchel.texture = tex_backpack_panel
	satchel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	satchel.stretch_mode = TextureRect.STRETCH_SCALE
	satchel.size = Vector2(1060, 630)
	satchel.position = Vector2((VIEW_W - 1060) * 0.5, (VIEW_H - 630) * 0.5)
	tree_modal.add_child(satchel)

	var vb := VBoxContainer.new()
	vb.position = Vector2(96, 68)
	vb.size = Vector2(868, 494)
	vb.add_theme_constant_override("separation", 18)
	satchel.add_child(vb)

	var head := HBoxContainer.new()
	vb.add_child(head)
	var title := Label.new()
	title.text = "Cavidad del Árbol Antiguo"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_override("font", font_calligraphic)
	title.add_theme_font_size_override("font_size", 46)
	title.add_theme_color_override("font_color", Color(0.20, 0.14, 0.08))
	head.add_child(title)
	var cl := _styled_pill_button("X")
	cl.pressed.connect(func() -> void: tree_modal.visible = false)
	head.add_child(cl)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 20)
	vb.add_child(row)

	_add_tree_step(row, "key", "1. Sello de Bronce", "Cerrado", "Usar Llave", func() -> void:
		if not (state["inventory"] as Array).has("llave"):
			tree_feedback_lbl.text = "Necesitás la Llave antigua de bronce (está entre las raíces del árbol izquierdo en el Puesto)."
			return
		state["tree_puzzle"]["key"] = true
		audio.play_sfx("click")
		tree_feedback_lbl.text = "¡El sello antiguo de bronce se abrió!"
		_refresh_tree_ui()
	)
	_add_tree_step(row, "seed", "2. Cavidad Viva", "Vacía", "Plantar Semilla", func() -> void:
		if not state["tree_puzzle"]["key"]:
			tree_feedback_lbl.text = "Primero abrí el sello de bronce con la llave antigua."
			return
		if not (state["inventory"] as Array).has("semilla"):
			tree_feedback_lbl.text = "Falta la Semilla luminosa (buscala cerca del arroyo o entre los hongos)."
			return
		state["tree_puzzle"]["seed"] = true
		audio.play_sfx("chime")
		tree_feedback_lbl.text = "Plantaste la Semilla luminosa en el corazón del árbol."
		_refresh_tree_ui()
	)
	_add_tree_step(row, "orbs", "3. Orbes de Memoria", "0 / 3", "Despertar Árbol", func() -> void:
		if not (state["tree_puzzle"]["key"] and state["tree_puzzle"]["seed"]):
			tree_feedback_lbl.text = "Primero abrí el sello y plantá la semilla luminosa."
			return
		var cnt := (state["orbs_collected"] as Array).size()
		if cnt < 3:
			tree_feedback_lbl.text = "Todavía te faltan orbes por reunir con el farol (%d/3)." % cnt
			return
		state["tree_puzzle"]["awakened"] = true
		state["phase"] = "complete"
		audio.play_sfx("orb")
		tree_modal.visible = false
		_finish_chapter_one()
	)

	tree_feedback_lbl = Label.new()
	tree_feedback_lbl.text = "Explorá la noche con tu farol y usá los objetos antiguos guardados en tu mochila."
	tree_feedback_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tree_feedback_lbl.add_theme_font_override("font", font_hand_bold)
	tree_feedback_lbl.add_theme_font_size_override("font_size", 20)
	tree_feedback_lbl.add_theme_color_override("font_color", Color(0.24, 0.17, 0.10))
	vb.add_child(tree_feedback_lbl)

func _add_tree_step(parent_row: HBoxContainer, key: String, title_t: String, status_t: String, btn_t: String, cb: Callable) -> void:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(255, 230)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.98, 0.95, 0.89, 0.95)
	sb.border_color = Color(0.58, 0.46, 0.32, 0.9)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	card.add_theme_stylebox_override("panel", sb)

	var cv := VBoxContainer.new()
	cv.alignment = BoxContainer.ALIGNMENT_CENTER
	cv.add_theme_constant_override("separation", 12)
	card.add_child(cv)

	var tl := Label.new()
	tl.text = title_t
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_font_override("font", font_hand_bold)
	tl.add_theme_font_size_override("font_size", 21)
	tl.add_theme_color_override("font_color", Color(0.18, 0.13, 0.08))
	cv.add_child(tl)

	var sl := Label.new()
	sl.text = status_t
	sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sl.add_theme_font_override("font", font_hand)
	sl.add_theme_font_size_override("font_size", 17)
	sl.add_theme_color_override("font_color", Color(0.38, 0.30, 0.22))
	cv.add_child(sl)
	tree_status_lbls[key] = sl

	var b := _primary_green_button(btn_t)
	b.pressed.connect(cb)
	cv.add_child(b)
	parent_row.add_child(card)

func _open_tree_modal() -> void:
	if not state["lantern_equipped"]:
		_set_dialogue(state["player_name"], "player", "enojo", "Siento un relieve antiguo en el tronco, pero necesito encender mi Farol desde la Mochila para verlo bien.")
		return
	_refresh_tree_ui()
	tree_modal.visible = true

func _refresh_tree_ui() -> void:
	var tp: Dictionary = state["tree_puzzle"]
	(tree_status_lbls["key"] as Label).text = "Sello abierto (OK)" if tp["key"] else "Cerrado con llave"
	(tree_status_lbls["seed"] as Label).text = "Semilla plantada (OK)" if tp["seed"] else "Esperando semilla"
	(tree_status_lbls["orbs"] as Label).text = "%d / 3 reunidos" % (state["orbs_collected"] as Array).size()

func _collect_night_orb(orb_id: String, lore: String) -> void:
	if not state["lantern_equipped"]:
		_set_dialogue(state["player_name"], "player", "enojo", "Primero tengo que encender mi Farol desde la Mochila para acercarme a esa luz.")
		return
	if not (state["orbs_collected"] as Array).has(orb_id):
		(state["orbs_collected"] as Array).append(orb_id)
	if night_orb_nodes.has(orb_id) and is_instance_valid(night_orb_nodes[orb_id]):
		(night_orb_nodes[orb_id] as Node).queue_free()
	audio.play_sfx("orb")
	var cnt := (state["orbs_collected"] as Array).size()
	_add_journal("Orbe de Memoria (%d/3): %s" % [cnt, lore])
	objective_lbl.text = "Objetivo: Reuniste los 3 orbes. Inspeccioná el tronco del gran árbol" if cnt == 3 else "Objetivo: Buscá los 3 orbes con el farol (%d/3)" % cnt
	_set_dialogue(state["player_name"], "player", "asombro", "%s (%d de 3 orbes reunidos)." % [lore, cnt])

func _finish_chapter_one() -> void:
	_rebuild_scene_hotspots()
	_add_journal("Fin del Capítulo 1: Despertaste el Árbol del Umbral y abriste la senda hacia el Observatorio de las Copas.")
	_open_scroll("Epílogo · Capítulo 1 Completado", "El Despertar del Umbral", [
		"Al liberar los tres orbes sobre la semilla recién plantada, un haz tibio subió por la corteza del árbol antiguo como si el bosque volviera a respirar profundo después de muchos años.\n\nLas espirales talladas en la madera dibujaron en el aire un sendero de luces hacia lo alto de la montaña, donde asoma el viejo Observatorio de las Copas.",
		"—¿Ves, %s? —murmuró el Maestro Arquímedes mientras el agua cantaba detrás—. No hiciste magia de la nada: escuchaste, entendiste cómo se cierra un circuito, guardaste herramientas olvidadas y te animaste a mirar en la oscuridad.\n\nCon el Mapa, la Brújula y la Lupa de la cabaña, ya podés subir al Observatorio de las Copas (Capítulo 2)." % state["player_name"]
	], "Desbloquear Capítulo 2", func() -> void:
		objective_lbl.text = "Objetivo: Subí al Observatorio de las Copas (o buscá Mapa, Brújula y Lupa en la cabaña)"
		_set_dialogue("Maestro Arquímedes", "buho", "alegre", "¡Magnífico trabajo, %s! Se abrió el sendero luminoso en el centro del claro para subir al Observatorio de las Copas. Asegurate de llevar el Mapa, la Brújula y la Lupa de la cabaña." % state["player_name"])
	)

func _try_enter_observatorio() -> void:
	var inv: Array = state["inventory"]
	if not inv.has("mapa") or not inv.has("brujula"):
		_set_dialogue(
			"Maestro Arquímedes", "buho", "enojo",
			"El sendero hacia las copas altas es intrincado de noche, %s. Necesitás el Mapa del Guardabosques y la Brújula antigua que quedaron dentro de la cabaña del puesto." % state["player_name"]
		)
		return
	_move_player_smart(Vector2(1135, 776), func() -> void:
		_switch_scene("observatorio")
	)

func _inspect_observatory_stone_table() -> void:
	var inv: Array = state["inventory"]
	if not state["obs_puzzle"]["stone_cleaned"]:
		if inv.has("pano_humedo"):
			state["obs_puzzle"]["stone_cleaned"] = true
			audio.play_sfx("paper")
			_add_journal("Observatorio: Limpiaste la resina antigua de la mesa de piedra usando el Paño de lino húmedo.")
		elif inv.has("pano"):
			_set_dialogue(state["player_name"], "player", "enojo", "La tabla de piedra está cubierta de resina seca y polvo de años. Tengo el Paño de lino en mi mochila, pero necesito mojarlo primero en el agua limpia del arroyo en el Claro.")
			return
		else:
			_set_dialogue(state["player_name"], "player", "enojo", "La piedra tallada está cubierta de resina vieja y polvo. Necesito el Paño de lino de la cabaña humedecido en el agua limpia del arroyo para limpiarla.")
			return
	if not inv.has("lupa"):
		_set_dialogue(state["player_name"], "player", "enojo", "La piedra ya quedó limpia con el paño húmedo, pero las inscripciones son tan diminutas que necesito la Lupa de latón de la cabaña para leerlas.")
		return
	state["obs_puzzle"]["stone_read"] = true
	audio.play_sfx("chime")
	_add_journal("Código del Observatorio (leído con Lupa): I. Horizonte Norte · II. Constelación del Búho Mayor · III. Filtro Ámbar Suave (protege a las aves de la contaminación lumínica).")
	_open_scroll("Descubrimiento con Lupa · Mesa de Piedra", " Tabla Astronómica del Guardabosques", [
		"Al acercar la Lupa de latón a la piedra tallada, las líneas diminutas cobran total nitidez:\n\n“Para encender el Faro Guía sin encandilar a las aves nocturnas, calibrá el telescopio en tres pasos:”",
		"“1. Horizonte: MONTE NORTE (guiado por la Brújula).\n 2. Estrella Guía: BÚHO MAYOR.\n 3. Cristal del Prisma: ÁMBAR SUAVE (la luz blanca artificial desorienta el vuelo nocturno; la luz ámbar tenue acompaña sin dañar el ecosistema).”"
	], "Ir al Telescopio", func() -> void:
		objective_lbl.text = "Objetivo: Tocá el Telescopio de bronce y alineá los 3 anillos según la tabla"
	)

func _build_observatory_modal() -> void:
	obs_modal = _make_modal_backdrop()
	var satchel := TextureRect.new()
	satchel.texture = tex_backpack_panel
	satchel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	satchel.stretch_mode = TextureRect.STRETCH_SCALE
	satchel.size = Vector2(1120, 670)
	satchel.position = Vector2((VIEW_W - 1120) * 0.5, (VIEW_H - 670) * 0.5)
	obs_modal.add_child(satchel)

	var vb := VBoxContainer.new()
	vb.position = Vector2(96, 68)
	vb.size = Vector2(928, 534)
	vb.add_theme_constant_override("separation", 14)
	satchel.add_child(vb)

	var head := HBoxContainer.new()
	vb.add_child(head)
	var title := Label.new()
	title.text = "Telescopio y Faro Estelar del Observatorio"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_override("font", font_calligraphic)
	title.add_theme_font_size_override("font_size", 44)
	title.add_theme_color_override("font_color", Color(0.20, 0.14, 0.08))
	head.add_child(title)
	var cl := _styled_pill_button("X")
	cl.pressed.connect(func() -> void: obs_modal.visible = false)
	head.add_child(cl)

	var prep_row := HBoxContainer.new()
	prep_row.alignment = BoxContainer.ALIGNMENT_CENTER
	prep_row.add_theme_constant_override("separation", 18)
	vb.add_child(prep_row)

	_add_obs_prep_card(prep_row, "lens", "1. Ocular Grabado", "Sin inspeccionar", "Usar Lupa", func() -> void:
		if not (state["inventory"] as Array).has("lupa"):
			obs_feedback_lbl.text = "Necesitás la Lupa de latón (está sobre la mesa dentro de la Cabaña del Guardabosques)."
			return
		state["obs_puzzle"]["lens_inspected"] = true
		audio.play_sfx("click")
		obs_feedback_lbl.text = "Con la lupa descubriste las marcas milimétricas de calibración en el ocular."
		_refresh_obs_ui()
	)
	_add_obs_prep_card(prep_row, "compass", "2. Rumbo del Pedestal", "Sin orientar", "Usar Brújula y Mapa", func() -> void:
		if not (state["inventory"] as Array).has("brujula") or not (state["inventory"] as Array).has("mapa"):
			obs_feedback_lbl.text = "Necesitás la Brújula antigua y el Mapa del Guardabosques."
			return
		state["obs_puzzle"]["compass_calibrated"] = true
		audio.play_sfx("click")
		obs_feedback_lbl.text = "Alineaste la base del telescopio con el norte magnético del Mapa."
		_refresh_obs_ui()
	)

	var rings_lbl := Label.new()
	rings_lbl.text = "3. Alineá los tres anillos de bronce (consultá la mesa de piedra con tu Lupa):"
	rings_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rings_lbl.add_theme_font_override("font", font_hand_bold)
	rings_lbl.add_theme_font_size_override("font_size", 19)
	rings_lbl.add_theme_color_override("font_color", Color(0.24, 0.16, 0.08))
	vb.add_child(rings_lbl)

	var ring_row := HBoxContainer.new()
	ring_row.alignment = BoxContainer.ALIGNMENT_CENTER
	ring_row.add_theme_constant_override("separation", 16)
	vb.add_child(ring_row)

	var ring_options := [
		["Horizonte: MONTE NORTE", "Horizonte: VALLE SUR", "Horizonte: RUTA ESTE"],
		["Estrella: BÚHO MAYOR", "Estrella: FLECHA ROJA", "Estrella: RÍO DE PLATA"],
		["Prisma: ÁMBAR SUAVE", "Prisma: BLANCO INTENSO", "Prisma: AZUL FRÍO"]
	]
	obs_ring_btns.clear()
	for i in range(3):
		var rb := _styled_pill_button(ring_options[i][state["obs_puzzle"]["rings"][i]])
		rb.custom_minimum_size = Vector2(280, 56)
		var r_idx := i
		rb.pressed.connect(func() -> void:
			if state["obs_puzzle"]["solved"]:
				return
			var rings: Array = state["obs_puzzle"]["rings"]
			rings[r_idx] = (int(rings[r_idx]) + 1) % 3
			audio.play_sfx("click")
			_refresh_obs_ui()
		)
		obs_ring_btns.append(rb)
		ring_row.add_child(rb)

	var activate_btn := _primary_green_button("Encender Faro Estelar >>")
	activate_btn.pressed.connect(_try_solve_observatory)
	vb.add_child(activate_btn)

	obs_feedback_lbl = Label.new()
	obs_feedback_lbl.text = "Inspeccioná primero la mesa de piedra junto al telescopio con tu Lupa para conocer la combinación."
	obs_feedback_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	obs_feedback_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	obs_feedback_lbl.add_theme_font_override("font", font_hand_bold)
	obs_feedback_lbl.add_theme_font_size_override("font_size", 18)
	obs_feedback_lbl.add_theme_color_override("font_color", Color(0.24, 0.17, 0.10))
	vb.add_child(obs_feedback_lbl)

func _add_obs_prep_card(parent_row: HBoxContainer, key: String, title_t: String, status_t: String, btn_t: String, cb: Callable) -> void:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(360, 155)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.98, 0.95, 0.89, 0.95)
	sb.border_color = Color(0.58, 0.46, 0.32, 0.9)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	card.add_theme_stylebox_override("panel", sb)

	var cv := VBoxContainer.new()
	cv.alignment = BoxContainer.ALIGNMENT_CENTER
	cv.add_theme_constant_override("separation", 6)
	card.add_child(cv)

	var tl := Label.new()
	tl.text = title_t
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_font_override("font", font_hand_bold)
	tl.add_theme_font_size_override("font_size", 19)
	tl.add_theme_color_override("font_color", Color(0.18, 0.13, 0.08))
	cv.add_child(tl)

	var sl := Label.new()
	sl.text = status_t
	sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sl.add_theme_font_override("font", font_hand)
	sl.add_theme_font_size_override("font_size", 16)
	sl.add_theme_color_override("font_color", Color(0.38, 0.30, 0.22))
	cv.add_child(sl)
	obs_status_lbls[key] = sl

	var b := _primary_green_button(btn_t)
	b.pressed.connect(cb)
	cv.add_child(b)
	parent_row.add_child(card)

func _open_observatory_modal() -> void:
	if state["obs_puzzle"]["solved"]:
		_open_eyepiece_modal()
		return
	_refresh_obs_ui()
	obs_modal.visible = true

func _build_obs_beacon_visual() -> void:
	obs_beacon_visual = Node2D.new()
	obs_beacon_visual.visible = false
	# Haz cálido ámbar saliendo coaxialmente de la boca circular frontal del telescopio (1147,474)-(1173,432)
	var beam_outer := Polygon2D.new()
	beam_outer.polygon = PackedVector2Array([
		Vector2(1147, 474),
		Vector2(1173, 432),
		Vector2(575, 0),
		Vector2(385, 0)
	])
	beam_outer.color = Color(1.0, 0.78, 0.34, 0.18)
	obs_beacon_visual.add_child(beam_outer)

	var beam_core := Polygon2D.new()
	beam_core.polygon = PackedVector2Array([
		Vector2(1153, 465),
		Vector2(1167, 441),
		Vector2(520, 0),
		Vector2(440, 0)
	])
	beam_core.color = Color(1.0, 0.88, 0.52, 0.25)
	obs_beacon_visual.add_child(beam_core)

	# Brillo elíptico ajustado exactamente a la lente frontal inclinada del tubo de bronce
	var lens_glow := Polygon2D.new()
	var h_pts := PackedVector2Array()
	var rot_a := deg_to_rad(-58.0)
	for i in range(24):
		var a := TAU * float(i) / 24.0
		var lx := cos(a) * 23.0
		var ly := sin(a) * 10.0
		var rx := lx * cos(rot_a) - ly * sin(rot_a)
		var ry := lx * sin(rot_a) + ly * cos(rot_a)
		h_pts.append(Vector2(1159, 453) + Vector2(rx, ry))
	lens_glow.polygon = h_pts
	lens_glow.color = Color(1.0, 0.90, 0.52, 0.52)
	obs_beacon_visual.add_child(lens_glow)
	world_root.add_child(obs_beacon_visual)

func _build_eyepiece_modal() -> void:
	eyepiece_modal = _make_modal_backdrop()
	var paper := TextureRect.new()
	paper.texture = tex_parchment
	paper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	paper.stretch_mode = TextureRect.STRETCH_SCALE
	paper.size = Vector2(1060, 680)
	paper.position = Vector2((VIEW_W - 1060) * 0.5, (VIEW_H - 680) * 0.5)
	eyepiece_modal.add_child(paper)

	var vb := VBoxContainer.new()
	vb.position = Vector2(138, 86)
	vb.size = Vector2(784, 508)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 14)
	paper.add_child(vb)

	var head := HBoxContainer.new()
	vb.add_child(head)
	var title := Label.new()
	title.text = "Vista por el Ocular del Telescopio"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_override("font", font_calligraphic)
	title.add_theme_font_size_override("font_size", 46)
	title.add_theme_color_override("font_color", Color(0.20, 0.13, 0.06))
	head.add_child(title)
	var cl := _styled_pill_button("X")
	cl.pressed.connect(func() -> void: eyepiece_modal.visible = false)
	head.add_child(cl)

	var sub := Label.new()
	sub.text = "Con el Faro Estelar encendido, enfocá la lente de bronce hacia tres puntos lejanos del valle:"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_font_override("font", font_hand_bold)
	sub.add_theme_font_size_override("font_size", 19)
	sub.add_theme_color_override("font_color", Color(0.32, 0.22, 0.12))
	vb.add_child(sub)

	var sights := [
		{
			"btn": "1. Bandada del Norte",
			"title": "Corredor Aéreo del Monte Norte",
			"desc": "A través de la lente se distingue una bandada de aves migratorias planeando en formación serena bajo el pulso ámbar del faro. Ya no giran desorientadas hacia los reflectores blancos de la ruta.",
			"journal": "Avistamiento 1: Las aves migratorias recuperaron su corredor nocturno gracias al filtro ámbar."
		},
		{
			"btn": "2. Invernadero Fronterizo",
			"title": "El Viejo Invernadero del Humedal",
			"desc": "Donde el arroyo baja hacia los límites de Valle Alto asoma una cúpula antigua de hierro y vidrio cubierta de enredaderas. Allí las raíces del humedal filtraban el agua antes de llegar al pueblo... parece un lugar clave para explorar pronto.",
			"journal": "Avistamiento 2: Divisaste un antiguo Invernadero en el humedal fronterizo entre el bosque y Valle Alto."
		},
		{
			"btn": "3. Peñón de los Ecos",
			"title": "Las Grietas de Cristal en la Ladera",
			"desc": "En la pared rocosa del norte brillan pequeños cuarzos que vibran con el viento. El Maestro Arquímedes cuenta que allí habitan murciélagos polinizadores que se guían por el eco y sufren el ruido de las máquinas.",
			"journal": "Avistamiento 3: Descubriste el Peñón de los Ecos en la ladera norte, refugio de fauna nocturna."
		}
	]

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 14)
	vb.add_child(btn_row)

	for s in sights:
		var sb_item: Dictionary = s
		var b := _styled_pill_button(sb_item["btn"])
		b.pressed.connect(func() -> void:
			audio.play_sfx("chime")
			eyepiece_title_lbl.text = sb_item["title"]
			eyepiece_desc_lbl.text = sb_item["desc"]
			_add_journal(sb_item["journal"])
		)
		btn_row.add_child(b)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(740, 195)
	var csb := StyleBoxFlat.new()
	csb.bg_color = Color(0.14, 0.18, 0.28, 0.94)
	csb.border_color = Color(0.76, 0.60, 0.32, 0.95)
	csb.set_border_width_all(3)
	csb.set_corner_radius_all(18)
	csb.content_margin_left = 22
	csb.content_margin_right = 22
	csb.content_margin_top = 16
	csb.content_margin_bottom = 16
	card.add_theme_stylebox_override("panel", csb)
	vb.add_child(card)

	var cv := VBoxContainer.new()
	cv.alignment = BoxContainer.ALIGNMENT_CENTER
	cv.add_theme_constant_override("separation", 8)
	card.add_child(cv)

	eyepiece_title_lbl = Label.new()
	eyepiece_title_lbl.text = sights[0]["title"]
	eyepiece_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eyepiece_title_lbl.add_theme_font_override("font", font_calligraphic)
	eyepiece_title_lbl.add_theme_font_size_override("font_size", 36)
	eyepiece_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.56))
	cv.add_child(eyepiece_title_lbl)

	eyepiece_desc_lbl = Label.new()
	eyepiece_desc_lbl.text = sights[0]["desc"]
	eyepiece_desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eyepiece_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	eyepiece_desc_lbl.add_theme_font_override("font", font_hand)
	eyepiece_desc_lbl.add_theme_font_size_override("font_size", 19)
	eyepiece_desc_lbl.add_theme_color_override("font_color", Color(0.95, 0.94, 0.90))
	cv.add_child(eyepiece_desc_lbl)

	var go_ch3_btn := _primary_green_button("Descender al Invernadero del Humedal (Cap. 3) >>")
	go_ch3_btn.pressed.connect(func() -> void:
		eyepiece_modal.visible = false
		_switch_scene("invernadero")
	)
	vb.add_child(go_ch3_btn)

func _open_eyepiece_modal() -> void:
	audio.play_sfx("click")
	eyepiece_modal.visible = true

# ---------------- LUPA BARK CARVING & CHAPTER 3 WETLAND GREENHOUSE ----------------

func _add_bark_carving_hotspot(pos: Vector2, walk_dest: Vector2) -> void:
	var holder := Node2D.new()
	holder.position = pos
	# Sutil marca de corteza raspada integrada al tronco (sin carteles ni brillo)
	var scratch := Line2D.new()
	scratch.points = PackedVector2Array([Vector2(-8, -5), Vector2(6, -3), Vector2(-6, 4), Vector2(8, 5)])
	scratch.width = 1.6
	scratch.default_color = Color(0.18, 0.13, 0.08, 0.45)
	holder.add_child(scratch)

	var btn := Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.modulate = Color(1, 1, 1, 0)
	btn.size = Vector2(78, 78)
	btn.position = Vector2(-39, -39)
	btn.pressed.connect(func() -> void:
		_move_player_smart(walk_dest, func() -> void:
			player_puppet.set_facing_left(false)
			_inspect_carved_bark()
		)
	)
	holder.add_child(btn)
	hotspots_root.add_child(holder)

func _inspect_carved_bark() -> void:
	var inv: Array = state["inventory"]
	if not inv.has("lupa"):
		_set_dialogue(
			state["player_name"], "player", "enojo",
			"Se notan unos raspones minúsculos tallados en la corteza de este roble antiguo, pero a simple vista son demasiado chiquitos para distinguir qué dicen. Necesito mirarlos con una Lupa."
		)
		return
	state["bark_inspected"] = true
	audio.play_sfx("chime")
	_add_journal("Corteza del Gran Roble (vista con Lupa): Descubriste tres cifras talladas junto a una hoja de helecho del humedal.")
	bark_zoom_modal.visible = true

func _build_bark_zoom_modal() -> void:
	bark_zoom_modal = _make_modal_backdrop()
	var paper := TextureRect.new()
	paper.texture = tex_parchment
	paper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	paper.stretch_mode = TextureRect.STRETCH_SCALE
	paper.size = Vector2(920, 640)
	paper.position = Vector2((VIEW_W - 920) * 0.5, (VIEW_H - 640) * 0.5)
	bark_zoom_modal.add_child(paper)

	var vb := VBoxContainer.new()
	vb.position = Vector2(130, 82)
	vb.size = Vector2(660, 476)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 12)
	paper.add_child(vb)

	var title := Label.new()
	title.text = "Aumento con Lupa de Latón · Corteza del Roble"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", font_calligraphic)
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color(0.20, 0.13, 0.06))
	vb.add_child(title)

	var zoom_img := TextureRect.new()
	zoom_img.texture = load("res://assets/objetos/corteza_427.png")
	zoom_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	zoom_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	zoom_img.custom_minimum_size = Vector2(280, 260)
	vb.add_child(zoom_img)

	var desc := Label.new()
	desc.text = "Al acercar la lente a la corteza del roble antiguo, se distinguen tres cifras talladas a cuchillo por el Guardabosques junto a una pequeña hoja de helecho."
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_override("font", font_hand_bold)
	desc.add_theme_font_size_override("font_size", 19)
	desc.add_theme_color_override("font_color", Color(0.26, 0.18, 0.10))
	vb.add_child(desc)

	var close_b := _primary_green_button("Guardar pista en mi memoria")
	close_b.pressed.connect(func() -> void: bark_zoom_modal.visible = false)
	vb.add_child(close_b)

func _build_wetland_murky_visual() -> void:
	wetland_murky_visual = Node2D.new()
	wetland_murky_visual.visible = false
	var murky := Polygon2D.new()
	murky.polygon = PackedVector2Array([
		Vector2(1545, 735),
		Vector2(1795, 650),
		Vector2(1835, 815),
		Vector2(1535, 835)
	])
	murky.color = Color(0.36, 0.31, 0.22, 0.56)
	wetland_murky_visual.add_child(murky)
	world_root.add_child(wetland_murky_visual)

func _interact_greenhouse_door() -> void:
	if state["greenhouse_puzzle"]["door_unlocked"]:
		var inv: Array = state["inventory"]
		if not inv.has("raices") and not inv.has("frasco_raices") and not inv.has("mezcla_filtrante") and not inv.has("biofiltro") and not state["greenhouse_puzzle"]["filter_placed"]:
			_inspect_item("raices")
		else:
			_set_dialogue(state["player_name"], "player", "alegre", "La puerta del Invernadero ya está abierta y rescaté las raíces acuáticas purificadoras.")
		return
	_refresh_greenhouse_lock_ui()
	greenhouse_lock_modal.visible = true

func _build_greenhouse_lock_modal() -> void:
	greenhouse_lock_modal = _make_modal_backdrop()
	var paper := TextureRect.new()
	paper.texture = tex_parchment
	paper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	paper.stretch_mode = TextureRect.STRETCH_SCALE
	paper.size = Vector2(980, 640)
	paper.position = Vector2((VIEW_W - 980) * 0.5, (VIEW_H - 640) * 0.5)
	greenhouse_lock_modal.add_child(paper)

	var vb := VBoxContainer.new()
	vb.position = Vector2(135, 82)
	vb.size = Vector2(710, 476)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 14)
	paper.add_child(vb)

	var head := HBoxContainer.new()
	vb.add_child(head)
	var title := Label.new()
	title.text = "Cerradura de Bronce del Invernadero"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_override("font", font_calligraphic)
	title.add_theme_font_size_override("font_size", 46)
	title.add_theme_color_override("font_color", Color(0.20, 0.13, 0.06))
	head.add_child(title)
	var cl := _styled_pill_button("X")
	cl.pressed.connect(func() -> void: greenhouse_lock_modal.visible = false)
	head.add_child(cl)

	var desc := Label.new()
	desc.text = "El candado mecánico tiene grabada una pequeña hoja de helecho y tres ruedas numéricas (0 al 9).\nIngresá el código de 3 cifras que el Guardabosques talló en la corteza del gran roble del Claro:"
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_override("font", font_hand)
	desc.add_theme_font_size_override("font_size", 19)
	desc.add_theme_color_override("font_color", Color(0.26, 0.18, 0.10))
	vb.add_child(desc)

	var wheels_row := HBoxContainer.new()
	wheels_row.alignment = BoxContainer.ALIGNMENT_CENTER
	wheels_row.add_theme_constant_override("separation", 34)
	vb.add_child(wheels_row)

	greenhouse_digit_lbls.clear()
	for i in range(3):
		var col := VBoxContainer.new()
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		col.add_theme_constant_override("separation", 6)
		var d_idx := i

		var up_b := _styled_pill_button("+")
		up_b.custom_minimum_size = Vector2(96, 40)
		up_b.pressed.connect(func() -> void:
			var digs: Array = state["greenhouse_puzzle"]["code_digits"]
			digs[d_idx] = (int(digs[d_idx]) + 1) % 10
			audio.play_sfx("click")
			_refresh_greenhouse_lock_ui()
		)
		col.add_child(up_b)

		var d_card := PanelContainer.new()
		d_card.custom_minimum_size = Vector2(96, 76)
		var dsb := StyleBoxFlat.new()
		dsb.bg_color = Color(0.22, 0.17, 0.10, 0.95)
		dsb.border_color = Color(0.76, 0.60, 0.32, 1.0)
		dsb.set_border_width_all(3)
		dsb.set_corner_radius_all(12)
		d_card.add_theme_stylebox_override("panel", dsb)

		var dl := Label.new()
		dl.text = str(state["greenhouse_puzzle"]["code_digits"][i])
		dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		dl.add_theme_font_override("font", font_calligraphic)
		dl.add_theme_font_size_override("font_size", 50)
		dl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.66))
		d_card.add_child(dl)
		greenhouse_digit_lbls.append(dl)
		col.add_child(d_card)

		var dn_b := _styled_pill_button("-")
		dn_b.custom_minimum_size = Vector2(96, 40)
		dn_b.pressed.connect(func() -> void:
			var digs: Array = state["greenhouse_puzzle"]["code_digits"]
			digs[d_idx] = (int(digs[d_idx]) + 9) % 10
			audio.play_sfx("click")
			_refresh_greenhouse_lock_ui()
		)
		col.add_child(dn_b)
		wheels_row.add_child(col)

	var try_b := _primary_green_button("Probar Combinación >>")
	try_b.pressed.connect(_try_unlock_greenhouse)
	vb.add_child(try_b)

	greenhouse_lock_feedback_lbl = Label.new()
	greenhouse_lock_feedback_lbl.text = "Pista: Revisá con tu Lupa de latón la corteza derecha del gran roble en El Claro."
	greenhouse_lock_feedback_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	greenhouse_lock_feedback_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	greenhouse_lock_feedback_lbl.add_theme_font_override("font", font_hand_bold)
	greenhouse_lock_feedback_lbl.add_theme_font_size_override("font_size", 18)
	greenhouse_lock_feedback_lbl.add_theme_color_override("font_color", Color(0.32, 0.22, 0.12))
	vb.add_child(greenhouse_lock_feedback_lbl)

func _refresh_greenhouse_lock_ui() -> void:
	var digs: Array = state["greenhouse_puzzle"]["code_digits"]
	for i in range(3):
		greenhouse_digit_lbls[i].text = str(digs[i])

func _try_unlock_greenhouse() -> void:
	var digs: Array = state["greenhouse_puzzle"]["code_digits"]
	if int(digs[0]) == 4 and int(digs[1]) == 2 and int(digs[2]) == 7:
		state["greenhouse_puzzle"]["door_unlocked"] = true
		audio.play_sfx("chime")
		greenhouse_lock_modal.visible = false
		_add_journal("Invernadero del Humedal: Abriste la cerradura mecánica con el código 4-2-7 tallado en el roble.")
		_inspect_item("raices")
		objective_lbl.text = "Objetivo: Combiná Frasco + Carbón y grava + Raíces en tu Mochila para crear el Biofiltro"
	else:
		audio.play_sfx("click")
		greenhouse_lock_feedback_lbl.text = "El cerrojo no cede con %d-%d-%d. Buscá los números tallados en la corteza derecha del gran roble en El Claro usando tu Lupa." % [digs[0], digs[1], digs[2]]

func _build_wetland_basin_modal() -> void:
	wetland_basin_modal = _make_modal_backdrop()
	var satchel := TextureRect.new()
	satchel.texture = tex_backpack_panel
	satchel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	satchel.stretch_mode = TextureRect.STRETCH_SCALE
	satchel.size = Vector2(1060, 630)
	satchel.position = Vector2((VIEW_W - 1060) * 0.5, (VIEW_H - 630) * 0.5)
	wetland_basin_modal.add_child(satchel)

	var vb := VBoxContainer.new()
	vb.position = Vector2(96, 68)
	vb.size = Vector2(868, 494)
	vb.add_theme_constant_override("separation", 18)
	satchel.add_child(vb)

	var head := HBoxContainer.new()
	vb.add_child(head)
	var title := Label.new()
	title.text = "Estanque Purificador del Humedal"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_override("font", font_calligraphic)
	title.add_theme_font_size_override("font_size", 46)
	title.add_theme_color_override("font_color", Color(0.20, 0.14, 0.08))
	head.add_child(title)
	var cl := _styled_pill_button("X")
	cl.pressed.connect(func() -> void: wetland_basin_modal.visible = false)
	head.add_child(cl)

	var desc := Label.new()
	desc.text = "La tubería gris de la ruta vuelca sedimentos turbios al estanque. Instalá un Biofiltro Vivo para que las tres capas naturales depuren el agua antes de unir el bosque con Valle Alto."
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_override("font", font_hand)
	desc.add_theme_font_size_override("font_size", 19)
	desc.add_theme_color_override("font_color", Color(0.28, 0.20, 0.12))
	vb.add_child(desc)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	vb.add_child(row)

	_add_wetland_card(row, "filter", "1. Soporte de Bronce", "Sin filtro instalado", "Colocar Biofiltro Vivo", _place_wetland_biofilter)
	_add_wetland_card(row, "valve", "2. Válvula Reguladora", "Cerrada", "Abrir Caudal Limpio >>", _activate_wetland_purification)

	wetland_feedback_lbl = Label.new()
	wetland_feedback_lbl.text = "Armá primero el Biofiltro Vivo en tu Mochila combinando Frasco + Carbón y grava + Raíces acuáticas."
	wetland_feedback_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wetland_feedback_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	wetland_feedback_lbl.add_theme_font_override("font", font_hand_bold)
	wetland_feedback_lbl.add_theme_font_size_override("font_size", 18)
	wetland_feedback_lbl.add_theme_color_override("font_color", Color(0.24, 0.17, 0.10))
	vb.add_child(wetland_feedback_lbl)

func _add_wetland_card(parent_row: HBoxContainer, key: String, title_t: String, status_t: String, btn_t: String, cb: Callable) -> void:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(360, 175)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.98, 0.95, 0.89, 0.95)
	sb.border_color = Color(0.58, 0.46, 0.32, 0.9)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	card.add_theme_stylebox_override("panel", sb)

	var cv := VBoxContainer.new()
	cv.alignment = BoxContainer.ALIGNMENT_CENTER
	cv.add_theme_constant_override("separation", 8)
	card.add_child(cv)

	var tl := Label.new()
	tl.text = title_t
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_font_override("font", font_hand_bold)
	tl.add_theme_font_size_override("font_size", 20)
	tl.add_theme_color_override("font_color", Color(0.18, 0.13, 0.08))
	cv.add_child(tl)

	var sl := Label.new()
	sl.text = status_t
	sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sl.add_theme_font_override("font", font_hand)
	sl.add_theme_font_size_override("font_size", 17)
	sl.add_theme_color_override("font_color", Color(0.38, 0.30, 0.22))
	cv.add_child(sl)
	wetland_status_lbls[key] = sl

	var b := _primary_green_button(btn_t)
	b.pressed.connect(cb)
	cv.add_child(b)
	parent_row.add_child(card)

func _open_wetland_basin_modal() -> void:
	if state["greenhouse_puzzle"]["solved"]:
		_set_dialogue("Maestro Arquímedes", "buho", "alegre", "El Biofiltro Vivo funciona a la perfección: la grava, el carbón y las raíces devuelven agua cristalina hacia Valle Alto.")
		return
	_refresh_wetland_ui()
	wetland_basin_modal.visible = true

func _refresh_wetland_ui() -> void:
	var gp: Dictionary = state["greenhouse_puzzle"]
	(wetland_status_lbls["filter"] as Label).text = "Biofiltro instalado (OK)" if gp["filter_placed"] else "Sin filtro instalado"
	(wetland_status_lbls["valve"] as Label).text = "Purificando caudal (OK)" if gp["valve_opened"] else "Cerrada"

func _place_wetland_biofilter() -> void:
	var gp: Dictionary = state["greenhouse_puzzle"]
	if gp["filter_placed"]:
		return
	var inv: Array = state["inventory"]
	if not inv.has("biofiltro"):
		wetland_feedback_lbl.text = "Necesitás el Biofiltro Vivo del Humedal (combiná en tu Mochila: Frasco cilíndrico + Carbón y grava + Raíces acuáticas)."
		return
	inv.erase("biofiltro")
	backpack_count_lbl.text = "(%d)" % inv.size()
	gp["filter_placed"] = true
	audio.play_sfx("chime")
	wetland_feedback_lbl.text = "¡Encastraste el Biofiltro Vivo en el soporte de bronce! Ahora abrí la Válvula Reguladora."
	_refresh_wetland_ui()

func _activate_wetland_purification() -> void:
	var gp: Dictionary = state["greenhouse_puzzle"]
	if not gp["filter_placed"]:
		wetland_feedback_lbl.text = "Primero instalá el Biofiltro Vivo en el soporte de bronce."
		return
	gp["valve_opened"] = true
	gp["solved"] = true
	if wetland_murky_visual != null:
		wetland_murky_visual.visible = false
	wetland_basin_modal.visible = false
	audio.play_sfx("water_open")
	ambient_vfx.trigger_water_splash(Vector2(1610, 760))
	_add_journal("Capítulo 3 Completado: Purificaste el estanque fronterizo con un Biofiltro Vivo (grava, carbón vegetal y raíces acuáticas), protegiendo tanto al bosque como a Valle Alto.")
	_open_scroll("Epílogo · Capítulo 3 Completado", "El Puente Vivo del Humedal", [
		"Al girar la válvula de bronce, el caudal gris pasó lentamente a través de las tres capas del cilindro: la grava retuvo el barro grueso, el carbón vegetal atrapó las impurezas oscuras y las raíces vivas oxigenaron el agua hasta devolverla transparente al estanque.\n\nEntre los juncos recién limpios volvieron a elevarse destellos dorados mientras las primeras luces del alba pintaban los techos lejanos de Valle Alto.",
		"—Mirá hacia tu pueblo y luego hacia el bosque, %s —dijo el Maestro Arquímedes apoyando el ala sobre su viejo libro—. Muchos creen que donde empieza la humanidad termina la naturaleza. Hoy demostraste que, cuando observamos con paciencia y entendemos sus ciclos, podemos ser quienes la cuidan.\n\n¡Felicitaciones! Completaste los Capítulos 1, 2 y 3 de El Claro del Umbral." % state["player_name"]
	], "Celebrar en el Humedal", func() -> void:
		objective_lbl.text = "Capítulos 1, 2 y 3 completados — El Claro, el Cielo y el Humedal están en armonía"
		_set_dialogue("Chipy", "chipy", "alegre", "¡Agua cristalina desde la compuerta hasta el humedal de tu pueblo, %s! ¡Ya quiero ver qué animales vuelven cuando salga del todo el sol!" % state["player_name"])
	)

func _refresh_obs_ui() -> void:
	var op: Dictionary = state["obs_puzzle"]
	(obs_status_lbls["lens"] as Label).text = "Calibrado con Lupa (OK)" if op["lens_inspected"] else "Sin inspeccionar"
	(obs_status_lbls["compass"] as Label).text = "Orientado al Norte (OK)" if op["compass_calibrated"] else "Sin orientar"
	var ring_options := [
		["Horizonte: MONTE NORTE", "Horizonte: VALLE SUR", "Horizonte: RUTA ESTE"],
		["Estrella: BÚHO MAYOR", "Estrella: FLECHA ROJA", "Estrella: RÍO DE PLATA"],
		["Prisma: ÁMBAR SUAVE", "Prisma: BLANCO INTENSO", "Prisma: AZUL FRÍO"]
	]
	for i in range(3):
		obs_ring_btns[i].text = ring_options[i][op["rings"][i]]

func _try_solve_observatory() -> void:
	var op: Dictionary = state["obs_puzzle"]
	if not op["lens_inspected"] or not op["compass_calibrated"]:
		obs_feedback_lbl.text = "Primero calibrá el ocular con la Lupa y orientá el pedestal con la Brújula y el Mapa."
		return
	var rings: Array = op["rings"]
	if rings[0] == 0 and rings[1] == 0 and rings[2] == 0:
		op["solved"] = true
		if obs_beacon_visual != null:
			obs_beacon_visual.visible = true
		audio.play_sfx("orb")
		obs_modal.visible = false
		_add_journal("Capítulo 2 Completado: Encendiste el Faro Estelar de luz ámbar, protegiendo el vuelo nocturno de las aves migratorias.")
		_open_scroll("Epílogo · Capítulo 2 Completado", "El Faro de las Copas", [
			"El prisma de bronce capturó el brillo de la constelación del Búho Mayor y proyectó un pulso tibio de luz ámbar sobre las copas más altas, sin encandilar al bosque.\n\nA lo lejos, una bandada silenciosa de aves nocturnas corrigió su rumbo alejándose del resplandor artificial de las grúas para descansar en las ramas seguras del valle.",
			"—La ciencia y el respeto caminan juntos, %s —dijo el Maestro Arquímedes acomodándose los anteojos—. No hace falta apagar al mundo humano para salvar al bosque; alcanza con aprender a iluminar sin cegar.\n\nAhora podés tocar el Telescopio calibrado para observar el horizonte lejano a través de su ocular." % state["player_name"]
		], "Observar el Mirador", func() -> void:
			objective_lbl.text = "Faro Estelar encendido — Tocá el Telescopio para explorar el horizonte por el ocular"
			_set_dialogue("Chipy", "chipy", "alegre", "¡Mirá ese haz dorado en el cielo, %s! ¡Asomate de nuevo al Telescopio para espiar qué se ve a lo lejos en el valle!" % state["player_name"])
		)
	else:
		obs_feedback_lbl.text = "La luz todavía se dispersa o encandila. Revisá la tabla en la mesa de piedra con tu Lupa (Monte Norte · Búho Mayor · Ámbar Suave)."

# ---------------- DIALOGUES & LIP-SYNC ----------------

func _set_dialogue(speaker: String, char_key: String, mood: String, text: String, choices: Array = []) -> void:
	dialogue_panel.visible = true
	speaker_lbl.text = speaker
	full_dialogue_text = text
	typed_chars = 0
	type_accum = 0.0
	is_typing = true
	active_char_key = char_key
	pending_choices = choices

	for c in choices_box.get_children():
		c.queue_free()

	player_puppet.is_speaking = (char_key == "player")
	chipy_puppet.is_speaking = (char_key == "chipy")
	buho_puppet.is_speaking = (char_key == "buho")
	buho_puppet.set_beak_open(false)

	if char_key == "":
		portrait_rect.visible = false
		active_closed_tex = null
		active_open_tex = null
	else:
		var resolved := (state["avatar"] as String) if char_key == "player" else char_key
		active_closed_tex = load("res://assets/expresiones/%s_%s.jpg" % [resolved, mood])
		if char_key == "buho":
			active_open_tex = load("res://assets/expresiones/buho_%s_open.jpg" % mood)
		else:
			active_open_tex = load("res://assets/expresiones/%s_hablando.jpg" % resolved)
		portrait_rect.texture = active_closed_tex
		portrait_rect.visible = true

	dialogue_lbl.text = ""

func _finish_typing_now() -> void:
	is_typing = false
	dialogue_lbl.text = full_dialogue_text
	if active_closed_tex:
		portrait_rect.texture = active_closed_tex
	player_puppet.is_speaking = false
	chipy_puppet.is_speaking = false
	buho_puppet.is_speaking = false
	buho_puppet.set_beak_open(false)

	for c in choices_box.get_children():
		c.queue_free()
	for ch in pending_choices:
		var b := _styled_pill_button(ch["label"])
		var callback: Callable = ch["cb"]
		b.pressed.connect(callback)
		choices_box.add_child(b)

func _update_character_depth_sort() -> void:
	if chars_root == null:
		return
	var puppets: Array[Node2D] = [player_puppet, chipy_puppet, buho_puppet]
	puppets.sort_custom(func(a: Node2D, b: Node2D) -> bool:
		return a.position.y < b.position.y
	)
	for i in range(puppets.size()):
		if puppets[i].get_index() != i:
			chars_root.move_child(puppets[i], i)

func _process(delta: float) -> void:
	_update_character_depth_sort()
	if obs_beacon_visual != null and obs_beacon_visual.visible:
		obs_beacon_visual.modulate.a = 0.84 + 0.16 * sin(float(Time.get_ticks_msec()) * 0.0025)
	if not is_typing:
		return
	type_accum += delta
	var chars_to_advance := int(type_accum / 0.024)
	if chars_to_advance <= 0:
		return
	type_accum -= float(chars_to_advance) * 0.024
	typed_chars = mini(full_dialogue_text.length(), typed_chars + chars_to_advance)
	dialogue_lbl.text = full_dialogue_text.substr(0, typed_chars)

	lip_timer += float(chars_to_advance) * 0.024
	if active_closed_tex and active_open_tex and lip_timer >= 0.085:
		lip_timer = 0.0
		var cur_ch := full_dialogue_text.substr(maxi(0, typed_chars - 1), 1).to_lower()
		var is_vowel := cur_ch in ["a", "e", "i", "o", "u", "á", "é", "í", "ó", "ú"]
		var is_pause := cur_ch in [" ", ".", ",", ";", ":", "!", "?"]
		if is_pause:
			lip_is_open = false
		elif is_vowel:
			lip_is_open = not lip_is_open
		else:
			lip_is_open = false
		portrait_rect.texture = active_open_tex if lip_is_open else active_closed_tex
		if active_char_key == "buho":
			buho_puppet.set_beak_open(lip_is_open)

	if typed_chars >= full_dialogue_text.length():
		_finish_typing_now()

func _talk_to_chipy() -> void:
	if state["scene"] == "invernadero":
		if state["greenhouse_puzzle"]["solved"]:
			_set_dialogue("Chipy", "chipy", "alegre", "¡Mirá qué transparente quedó el estanque, %s! Hasta los juncos parecen más verdes ahora que armamos el Biofiltro Vivo." % state["player_name"])
		elif not state["greenhouse_puzzle"]["door_unlocked"]:
			_set_dialogue("Chipy", "chipy", "enojo", "¡Esa puerta de hierro tiene un candado con 3 numeritos! Yo vi unas marquitas chiquitas raspadas en la corteza derecha del gran árbol en El Claro... ¿probaste mirarlas con tu Lupa?")
		else:
			_set_dialogue("Chipy", "chipy", "asombro", "¡Ya tenemos las raíces del invernadero! Buscá también el frasco de vidrio y el carbón con grava por acá afuera, y combinálos en tu Mochila.")
		return
	elif state["scene"] == "observatorio":
		if state["obs_puzzle"]["solved"]:
			_set_dialogue("Chipy", "chipy", "alegre", "¡El Faro Estelar brilla hermoso! Tocá el Telescopio para mirar por el ocular y bajar hacia el Viejo Invernadero del Humedal.")
		else:
			_set_dialogue("Chipy", "chipy", "asombro", "¡Qué alto estamos! Acordate de limpiar la resina de la mesa de piedra con el Paño húmedo y después mirarla con tu Lupa.")
		return

	if state["time_of_day"] == "night" or state["phase"] == "complete":
		var eq: bool = state["lantern_equipped"]
		_set_dialogue(
			"Chipy", "chipy", "asombro" if eq else "enojo",
			("¡Guau, %s! Con esa luz tibia ya no asustan las sombras. ¡Mirá cómo brillan los orbes y las espirales del gran árbol!" % state["player_name"]) if eq else "Mmm... cayó la noche. Si tu farol está apagado, combinálo en tu Mochila con la vela y los fósforos de la cabaña para encenderlo."
		)
		return

	if not state["met_chipy"]:
		state["met_chipy"] = true
		_set_dialogue(
			"Chipy", "chipy", "enojo",
			"¡No está! ¡Ayer había un arroyo acá y hoy hay pura tierra y piedras secas! ¡Epa! ¿Y vos quién sos? ¿Venís con los de las máquinas grandes?",
			[
				{"label": "“Tranquila, solo seguí una luz hasta acá.”", "cb": _after_chipy_intro},
				{"label": "“Hola, soy %s. ¿Por qué se secó el arroyo?”" % state["player_name"], "cb": _after_chipy_intro}
			]
		)
	elif not state["water_restored"]:
		_set_dialogue("Chipy", "chipy", "enojo", "¡Sin agua el musgo se seca y me quedo sin escondites! Yo guardé un cable brillante bien adentro del tronco hueco... y por el sendero del fondo se llega a la vieja compuerta.")
	else:
		_set_dialogue(
			"Chipy", "chipy", "alegre",
			"¡Agua fresca corriendo otra vez por el claro! ¡Sos increíble, %s! ¿Aguardamos con el Maestro Arquímedes a que caiga la noche para ver las luces del bosque?" % state["player_name"],
			[{"label": "Aguardar juntos a que caiga la noche >>", "cb": _begin_gradual_sunset_to_night}]
		)

func _after_chipy_intro() -> void:
	state["met_arquimedes"] = true
	buho_puppet.visible = true
	objective_lbl.text = "Objetivo: Explorá el claro y descubrí el sendero del fondo hacia la compuerta"
	_add_journal("Ecología del Claro: Sin el arroyo, el musgo y los insectos desaparecen, alterando todo el hábitat de Chipy.")
	_set_dialogue(
		"Maestro Arquímedes", "buho", "alegre",
		"Respirá hondo, Chipy. Bienvenido al Claro del Umbral, %s. Si caminás por el sendero del fondo llegarás a la vieja compuerta del puesto de guardabosques: quedó cerrada y sin energía cuando ampliaron la ruta." % state["player_name"],
		[
			{"label": "“¿Qué necesito para abrirla?”", "cb": _reply_arquimedes_how},
			{"label": "Preguntar algo filosófico", "cb": _reply_arquimedes_philo}
		]
	)

func _reply_arquimedes_how() -> void:
	_set_dialogue("Maestro Arquímedes", "buho", "alegre", "Tendrás que cerrar un circuito eléctrico sencillo: fuente solar, cable conductor y destrabar la palanca. Observá cada rincón con calma y guardá en tu mochila lo que parezca olvidado.")

func _reply_arquimedes_philo() -> void:
	_add_journal("Reflexión de Arquímedes: Cuidar un lugar empieza por notar las conexiones invisibles que lo sostienen.")
	_set_dialogue("Maestro Arquímedes", "buho", "enojo", "Dime, %s: ¿crees que un bosque deja de importar solo porque la ciudad deja de mirarlo? A veces creemos que lo lejano es ajeno, hasta que comprendemos que toda vida está entrelazada." % state["player_name"])

func _talk_to_arquimedes() -> void:
	if state["scene"] == "invernadero":
		if state["greenhouse_puzzle"]["solved"]:
			_set_dialogue("Maestro Arquímedes", "buho", "alegre", "La naturaleza lleva millones de años perfeccionando cómo limpiar el agua con grava, carbón y raíces vivas. Hoy tendiste un puente sano entre el bosque y Valle Alto.")
		elif not state["greenhouse_puzzle"]["door_unlocked"]:
			_set_dialogue("Maestro Arquímedes", "buho", "asombro", "El Guardabosques talló el código de 3 cifras del Invernadero en la corteza derecha del gran roble del Claro. Acercá tu Lupa de latón a esa marca para leerlo.")
		else:
			_set_dialogue("Maestro Arquímedes", "buho", "alegre", "Un humedal purifica en capas: la grava frena sedimentos, el carbón absorbe impurezas y las raíces oxigenan. Combiná los tres elementos dentro del frasco en tu Mochila.")
		return
	elif state["scene"] == "observatorio":
		if state["obs_puzzle"]["solved"]:
			_set_dialogue("Maestro Arquímedes", "buho", "alegre", "La luz ámbar guía sin encandilar. Asomate por el ocular del Telescopio para descender hacia el Invernadero del Humedal.")
		else:
			_set_dialogue("Maestro Arquímedes", "buho", "asombro", "Limpiá primero la mesa de piedra con el Paño húmedo, leé la tabla con tu Lupa y alineá los tres anillos de bronce del telescopio.")
		return

	if state["time_of_day"] == "night" or state["phase"] == "complete":
		var eq: bool = state["lantern_equipped"]
		_set_dialogue(
			"Maestro Arquímedes", "buho", "asombro" if eq else "alegre",
			("Bien hecho, %s. Reuní los 3 Orbes de Memoria con tu farol, inspeccioná el gran árbol y recordá observar también las marcas de su corteza con la Lupa." % state["player_name"]) if eq else "La noche revela lo que el sol encandila. Combiná en tu Mochila el Farol apagado con la Vela y los fósforos de la cabaña, y luego encendelo."
		)
	elif state["water_restored"]:
		_arquimedes_propose_dusk()
	else:
		_set_dialogue("Maestro Arquímedes", "buho", "alegre", "La energía eléctrica es como el agua del arroyo: si el camino está cortado en un punto, no puede dar la vuelta completa. Explorá el claro y buscá el sendero del fondo.")

func _add_journal(entry: String) -> void:
	if not (state["journal"] as Array).has(entry):
		(state["journal"] as Array).append(entry)

# ---------------- START SCREEN ----------------

func _build_start_screen() -> void:
	start_screen = Control.new()
	start_screen.size = Vector2(VIEW_W, VIEW_H)
	ui_layer.add_child(start_screen)

	var bg_tex := TextureRect.new()
	bg_tex.texture = load("res://assets/fondos/escena_1_claro_seco_dia.jpg")
	bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg_tex.size = Vector2(VIEW_W, VIEW_H)
	bg_tex.modulate = Color(0.58, 0.56, 0.50, 1.0)
	start_screen.add_child(bg_tex)

	var paper := TextureRect.new()
	paper.texture = tex_parchment
	paper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	paper.stretch_mode = TextureRect.STRETCH_SCALE
	paper.size = Vector2(1060, 720)
	paper.position = Vector2((VIEW_W - 1060) * 0.5, (VIEW_H - 720) * 0.5)
	start_screen.add_child(paper)

	var vb := VBoxContainer.new()
	vb.position = Vector2(150, 92)
	vb.size = Vector2(760, 536)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 10)
	paper.add_child(vb)

	var ey := Label.new()
	ey.text = "AVENTURA ILUSTRADA · CAPÍTULOS 1 AL 3"
	ey.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ey.add_theme_font_override("font", font_hand_bold)
	ey.add_theme_font_size_override("font_size", 18)
	ey.add_theme_color_override("font_color", Color(0.34, 0.46, 0.33))
	vb.add_child(ey)

	var ti := Label.new()
	ti.text = "El Claro del Umbral"
	ti.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ti.add_theme_font_override("font", font_calligraphic)
	ti.add_theme_font_size_override("font_size", 58)
	ti.add_theme_color_override("font_color", Color(0.18, 0.12, 0.06))
	vb.add_child(ti)

	var nl := Label.new()
	nl.text = "¿Cómo te llamás?"
	nl.add_theme_font_override("font", font_hand_bold)
	nl.add_theme_font_size_override("font_size", 20)
	nl.add_theme_color_override("font_color", Color(0.22, 0.15, 0.08))
	vb.add_child(nl)

	name_input = LineEdit.new()
	name_input.placeholder_text = "Escribí tu nombre..."
	name_input.max_length = 20
	name_input.add_theme_font_override("font", font_hand)
	name_input.add_theme_font_size_override("font_size", 22)
	name_input.add_theme_color_override("font_color", Color(0.16, 0.11, 0.06))
	var le_sb := StyleBoxFlat.new()
	le_sb.bg_color = Color(0.99, 0.97, 0.92, 0.95)
	le_sb.border_color = Color(0.58, 0.46, 0.32, 0.9)
	le_sb.set_border_width_all(2)
	le_sb.set_corner_radius_all(10)
	le_sb.content_margin_left = 14
	le_sb.content_margin_top = 8
	le_sb.content_margin_bottom = 8
	name_input.add_theme_stylebox_override("normal", le_sb)
	name_input.add_theme_stylebox_override("focus", le_sb)
	name_input.text_submitted.connect(func(_t: String) -> void: _start_adventure())
	vb.add_child(name_input)

	var av_row := HBoxContainer.new()
	av_row.alignment = BoxContainer.ALIGNMENT_CENTER
	av_row.add_theme_constant_override("separation", 24)
	vb.add_child(av_row)

	boy_card_btn = _make_avatar_card("res://assets/personaje_base.png", "Viajero", true, func() -> void:
		state["avatar"] = "boy"
		_update_avatar_selection()
	)
	girl_card_btn = _make_avatar_card("res://assets/personaje_femenino.png", "Viajera", false, func() -> void:
		state["avatar"] = "girl"
		_update_avatar_selection()
	)
	av_row.add_child(boy_card_btn)
	av_row.add_child(girl_card_btn)

	var st_btn := _primary_green_button("Comenzar la aventura")
	st_btn.pressed.connect(_start_adventure)
	vb.add_child(st_btn)

func _make_avatar_card(img_p: String, label_t: String, selected: bool, cb: Callable) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(195, 205)
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.pressed.connect(cb)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.size = Vector2(195, 198)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(vb)

	var tr := TextureRect.new()
	tr.texture = load(img_p)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.custom_minimum_size = Vector2(165, 150)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(tr)

	var lb := Label.new()
	lb.text = label_t
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lb.add_theme_font_override("font", font_hand_bold)
	lb.add_theme_font_size_override("font_size", 20)
	lb.add_theme_color_override("font_color", Color(0.18, 0.12, 0.06))
	lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(lb)

	_style_avatar_btn(b, selected)
	return b

func _style_avatar_btn(b: Button, selected: bool) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.91, 0.96, 0.90, 0.96) if selected else Color(0.99, 0.97, 0.92, 0.86)
	sb.border_color = Color(0.34, 0.48, 0.33, 1.0) if selected else Color(0.62, 0.50, 0.36, 0.8)
	sb.set_border_width_all(3 if selected else 2)
	sb.set_corner_radius_all(14)
	b.add_theme_stylebox_override("normal", sb)
	b.add_theme_stylebox_override("hover", sb)
	b.add_theme_stylebox_override("pressed", sb)

func _update_avatar_selection() -> void:
	_style_avatar_btn(boy_card_btn, state["avatar"] == "boy")
	_style_avatar_btn(girl_card_btn, state["avatar"] == "girl")

func _start_adventure() -> void:
	var raw := name_input.text.strip_edges()
	if raw == "":
		raw = "Viajera" if state["avatar"] == "girl" else "Viajero"
	state["player_name"] = raw

	player_puppet.setup(state["avatar"], raw, false)
	player_puppet.position = Vector2(420, 900)
	player_puppet.set_target_height_px(_compute_depth_height(900.0))

	start_screen.visible = false
	world_root.visible = true
	hud_bar.visible = true
	audio.set_mode("day")

	_open_scroll(
		"Prólogo · Crónica del Umbral",
		"El Otro Lado de las Raíces",
		[
			"Durante años, el pueblo de Valle Alto convivió en paz con el gran bosque del norte. Pero en los últimos meses todo empezó a cambiar demasiado rápido: calles nuevas, máquinas pesadas, muros de cemento y faroles que borran las estrellas.\n\nPara casi todos los adultos era simplemente “progreso”. Pero %s notaba algo que nadie más parecía escuchar: cada mañana había menos pájaros cerca de casa, y el arroyo llegaba casi sin agua." % raw,
			"Una tarde de aire tibio, buscando un poco de silencio lejos del ruido de las obras, %s caminó hasta el viejo alambrado del fondo, donde terminan los patios y empiezan los robles antiguos.\n\nAllí, flotando entre dos troncos cubiertos de musgo, apareció una pequeña esfera de luz dorada que avanzó despacio hacia un arco natural formado por raíces gigantes." % raw,
			"Sin pensarlo demasiado, %s se agachó con su mochila al hombro y cruzó bajo el arco de raíces.\n\nAl instante, el sonido lejano de los camiones desapareció por completo. Del otro lado se abría un claro antiguo, tibio y vivo... aunque su arroyo estaba seco, y alguien parecía estar a punto de perder la paciencia." % raw
		],
		"Entrar al Claro",
		func() -> void:
			objective_lbl.text = "Objetivo: Caminá por el sendero y hablá con Chipy"
			_set_dialogue(raw, "player", "asombro", "¡Guau! El ruido de la ciudad desapareció por completo... Las hojas caen en silencio y se ven pájaros a lo lejos, aunque el arroyo está seco. Allá hay una ardilla bastante alterada.")
	)

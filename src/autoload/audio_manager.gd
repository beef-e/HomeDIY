extends Node

var acque_attive: Dictionary = {}

@onready var sfx_click: AudioStreamPlayer = $SfxClick
@onready var sfx_interruttoreON: AudioStreamPlayer = $SfxInterruttoreON
@onready var sfx_interruttoreOFF: AudioStreamPlayer = $SfxInterruttoreOFF
@onready var sfx_Hammer: AudioStreamPlayer = $SfxHammer
@onready var BookOpen: AudioStreamPlayer = $BookOpen
@onready var BookTurn: AudioStreamPlayer = $BookTurn
@onready var BookClose: AudioStreamPlayer = $BookClose
@onready var PianoON: AudioStreamPlayer = $PianoON
@onready var PianoGas: AudioStreamPlayer = $PianoGas
@onready var PianoOFF: AudioStreamPlayer = $PianoOFF
@onready var sfx_stura_su: AudioStreamPlayer = $SfxSturaSu
@onready var sfx_stura_giù: AudioStreamPlayer = $SfxSturaGiù
@onready var sfx_salvavita: AudioStreamPlayer = $SfxSalvavita
@onready var sfx_acqua_loop: AudioStreamPlayer = $SfxAcquaLoop
@onready var sfx_lavatrice_loop: AudioStreamPlayer = $SfxLavatriceLoop
@onready var sfx_lavatrice_bip: AudioStreamPlayer = $SfxLavatriceBip
@onready var sfx_cassetta_apri: AudioStreamPlayer = $SfxCassettaApri
@onready var sfx_cassetta_chiudi: AudioStreamPlayer = $SfxCassettaChiudi
@onready var sfx_cassettiera_apri: AudioStreamPlayer = $SfxCassettieraApri
@onready var sfx_cassettiera_chiudi: AudioStreamPlayer = $SfxCassettieraChiudi
@onready var sfx_lampadina_avvita: AudioStreamPlayer = $SfxLampadinaAvvita
@onready var sfx_lampadina_svita: AudioStreamPlayer = $SfxLampadinaSvita
@onready var sfx_vite_svita: AudioStreamPlayer = $SfxViteSvita

func _ready() -> void:
	EventBus.play_sfx.connect(_on_play_sfx)
	EventBus.stop_sfx.connect(_on_stop_sfx)
	
	get_tree().node_added.connect(_on_node_added)
	call_deferred("_collega_bottoni_ricorsivo", get_tree().root)

func _on_play_sfx(nome_suono: String) -> void:
	match nome_suono:
		"click":
			play_click()
		"interruttore":
			play_interruttore()
		"martello":
			sfx_Hammer.play()
		"book_open":
			BookOpen.play()
		"book_turn":
			play_BookTurn()
		"book_close":
			BookClose.play()
		"piano_on":
			play_piano()
		"stura_su":
			sfx_stura_su.play()
		"stura_giù":
			sfx_stura_giù.play()
		"salvavita":
			sfx_salvavita.play()
		"acqua_on":
			if not sfx_acqua_loop.playing:
				sfx_acqua_loop.play()
		"lavatrice_bip":
			sfx_lavatrice_bip.play()
		"lavatrice_on":
			if not sfx_lavatrice_loop.playing:
				sfx_lavatrice_loop.play()
		"cassetta_apri":
			sfx_cassetta_apri.play()
		"cassetta_chiudi":
			sfx_cassetta_chiudi.play()
		"cassettiera_apri":
			sfx_cassettiera_apri.play()
		"cassettiera_chiudi":
			sfx_cassettiera_chiudi.play()
		"lampadina_avvita":
			sfx_lampadina_avvita.play()
		"lampadina_svita":
			sfx_lampadina_svita.play()
		"vite_svita":
			sfx_vite_svita.pitch_scale = randf_range(0.95, 1.05)
			sfx_vite_svita.play()

func _on_stop_sfx(nome_suono: String) -> void:
	match nome_suono:
		"piano_off":
			if (PianoON.playing):
				await PianoON.finished
			PianoGas.stop()
			PianoOFF.play()
		"acqua_off":
			sfx_acqua_loop.stop()
		"lavatrice_off":
			sfx_lavatrice_loop.stop()

func play_click() -> void:
	sfx_click.pitch_scale = randf_range(1.8, 1.97)
	sfx_click.play()

func play_interruttore() -> void:
	call_deferred("play_interruttore_sfondo")

func play_interruttore_sfondo() -> void:
	var scena_corrente = get_tree().current_scene
	if not scena_corrente:
		return
	
	var sfondo_light = scena_corrente.find_child("sfondo_light", true, false)
	if sfondo_light and sfondo_light is CanvasItem:
		if sfondo_light.visible:
			sfx_interruttoreON.play()
		else:
			sfx_interruttoreOFF.play()

func play_BookTurn() -> void:
	BookTurn.pitch_scale = randf_range(0.95, 1.05)
	BookTurn.play()

func play_piano() -> void:
	PianoON.play()
	await PianoON.finished
	if not PianoGas.playing:
		PianoGas.play()

#func toggle_acqua(bottone: BaseButton) -> void:
	#
	#if(sfx_acqua_loop.playing):
		#return
	#
	#
	#return
	#var chiave: String = get_tree().current_scene.name + "_" + bottone.name
	#
	#if acque_attive.has(chiave):
		#acque_attive.erase(chiave)
	#else:
		#acque_attive[chiave] = true
	#
	#if acque_attive.is_empty():
		#EventBus.stop_sfx.emit("acqua_off")
	#else:
		#if not sfx_acqua_loop.playing:
			#EventBus.play_sfx.emit("acqua_on")

func _on_node_added(nodo: Node) -> void:
	if nodo is BaseButton:
		_connetti_bottone(nodo)
		
func _collega_bottoni_ricorsivo(nodo: Node) -> void:
	if nodo is BaseButton:
		_connetti_bottone(nodo)
	for figlio in nodo.get_children():
		_collega_bottoni_ricorsivo(figlio)

func _connetti_bottone(bottone: BaseButton) -> void:
	if bottone.is_in_group("Interrutori"):
		bottone.pressed.connect(func(): EventBus.play_sfx.emit("interruttore"))
	#elif bottone.is_in_group("Acqua"):
		#bottone.pressed.connect(func(): EventBus.play_sfx.emit("martello"))
		#bottone.pressed.connect(func(): toggle_acqua(bottone))
	elif bottone.is_in_group("Martello"):
		bottone.pressed.connect(func(): EventBus.play_sfx.emit("martello"))
	elif bottone.is_in_group("NoSfx") or bottone.is_in_group("no_sfx"):
		pass
	else:
		bottone.pressed.connect(func(): EventBus.play_sfx.emit("click"))

class_name PaginaManuale
extends Resource

enum Categoria {
	GENERALE,
	ATTREZZI,
	ELETTRICO,
}

@export_group("Argomento")
@export var id: String = ""
@export var categoria: Categoria = Categoria.GENERALE
@export var ordine: int = 10
@export var titolo: String = ""

@export_group("Pagina Sinistra")
@export var leftTitle: String = ""
@export_multiline var leftText: String = ""
@export var leftImage: Texture2D
@export var leftCaption: String = ""

@export_group("Pagina Destra")
@export var rightTitle: String = ""
@export_multiline var rightText: String = ""
@export var rightImage: Texture2D
@export var rightCaption: String = ""

@export_group("Approfondimento Online")
@export var label: String = "Guida completa online ↗"
@export var url: String = ""

# Segnalibri laterali
static func get_nome_categoria(cat: Categoria) -> String:
	match cat:
		Categoria.GENERALE:
			return "Generale"
		Categoria.ATTREZZI:
			return "Attrezzi"
		Categoria.ELETTRICO:
			return "Elettrico"
		_:
			return "Altro"

class_name NodoElettrico
extends NodoImpianto

enum Status {SANO, NON_ISOLATO, ROTTO}
var tensione: bool
var potenza: int 
var condizione: Status

func _init(p_id: String, p_nome: String, p_potenza: int, p_tipo: TipoNodo, p_tensione: bool = true,) -> void:
	super._init(p_id, p_nome, p_tipo)
	tensione = p_tensione
	potenza = p_potenza
	condizione = Status.SANO
	if (tipo == NodoImpianto.TipoNodo.TERMINALE):
		trigger = true

func is_working() -> bool:
	return (is_on() and (condizione == Status.SANO) and tensione)

func reset() -> void:
	tensione = false

func attiva() -> void:
	tensione = true

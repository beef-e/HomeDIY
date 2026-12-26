class_name NodoElettrico
extends NodoImpianto

enum Status {SANO, NON_ISOLATO, ROTTO, ASSENTE}
var tensione: bool
var potenza: int 
var condizione: Status
var probIsolamento: float 

func _init(p_id: String, p_nome: String, p_potenza: int, p_tipo: TipoNodo, p_peso: float = 0.0, p_isolamento: float = 0.0, p_tensione: bool = true) -> void:
	super._init(p_id, p_nome, p_tipo)
	tensione = p_tensione
	potenza = p_potenza
	condizione = Status.SANO
	pesoGuasto = p_peso
	probIsolamento = p_isolamento
	if (tipo == NodoImpianto.TipoNodo.TERMINALE):
		trigger = true

func is_working() -> bool:
	return (is_on() and (condizione == Status.SANO) and tensione)

func reset() -> void:
	tensione = false

func attiva(nodoAttuale: NodoImpianto, idPadre: String) -> void:
	tensione = true

class_name NodoIdraulico
extends NodoImpianto

enum Pressione {
	BASSA = 0,
	MEDIO_BASSA = 1,
	MEDIA = 2,
	MEDIO_ALTA = 3,
	ALTA = 4}
enum Guarnizione {INTEGRA, PERDITA, OTTURATO, ASSENTE}

var statoGuarnizione: Guarnizione
var statoPressione: Pressione

func _init(p_id: String, p_nome: String, p_tipo: TipoNodo, p_peso: float = 0.0, p_guarnizione: Guarnizione = Guarnizione.INTEGRA, p_pressione: Pressione = Pressione.MEDIA) -> void:
	super._init(p_id, p_nome, p_tipo)
	pesoGuasto = p_peso
	statoGuarnizione = p_guarnizione
	statoPressione = p_pressione
	if (tipo == NodoImpianto.TipoNodo.TERMINALE):
		trigger = false

func sano() -> bool:
	if statoGuarnizione != Guarnizione.INTEGRA:
		return false
	#if statoPressione != Pressione.MEDIA:
		#return false
	return true

func haAcqua() -> bool:
	return getPressioneUscita() != Pressione.BASSA

# Da utilizzate SOLO per modificare direttamente l'impostazione della sorgente
func cambiaPressioneDelta(delta: int) -> void:
	if tipo != TipoNodo.SORGENTE:
		return
	statoPressione = clampi(int(statoPressione) + delta, Pressione.BASSA, Pressione.ALTA) as Pressione

func getDeltaGuastoPressione() -> int:
	match statoGuarnizione:
		Guarnizione.PERDITA: return -1
		Guarnizione.OTTURATO: return -3
		_: return 0

func getGuastoDescription() -> String:
	match statoGuarnizione:
		Guarnizione.PERDITA:
			return "Perdita d'acqua su: " + nome
		Guarnizione.OTTURATO:
			return "Ostruzione su: " + nome
		_:
			if statoPressione != Pressione.MEDIA:
				var tipologia: String 
				if (int(statoPressione) > int(Pressione.MEDIA)):
					tipologia = "alta"
				else:
					tipologia = "bassa"
				return "Pressione troppo %s su: %s" % [tipologia, nome]
			return ""

func reset() -> void:
	if tipo != NodoImpianto.TipoNodo.SORGENTE:
		statoPressione = 0

func attiva(nodoAttuale: NodoImpianto, idPadre: String) -> void:
	var padre := ImpiantiManager.idraulico.ricercaNodo(idPadre) as NodoIdraulico
	if padre == null or tipo == TipoNodo.SORGENTE:
		return
	var in_arrivo: Pressione = padre.getPressioneUscita()
	if int(in_arrivo) > int(statoPressione):
		statoPressione = in_arrivo

func is_working() -> bool:
	return trigger and haAcqua()

func getPressioneUscita() -> Pressione:
	return clampi(
		int(statoPressione) + getDeltaGuastoPressione(),
		Pressione.BASSA,
		Pressione.ALTA
	) as Pressione

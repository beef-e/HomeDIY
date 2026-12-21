extends Node

# --- Segnali di Interazione Mondo ---
signal interactable_clicked(node_id: String)
# signal open_detail_view(impianto_id: String, component_id: String)
# signal close_detail_view()

# --- Segnali Inventario ---
# signal tool_picked_up(tool_id: String)
# signal tool_dropped(tool_id: String)
signal inventory_updated(slots: Array[String])
signal inventory_full(itemName: String)

# --- Segnali Impianti e Missioni ---
signal graph_state_changed(impianto_id: String)
signal critical_failure(reason: String, safety_rule: String)
signal guasto_scoperto(impianto_id: String, nodo_id: String, descrizione: String)
signal riparazione_completata(impianto_id: String, nodo_id: String)
signal feedback_azione(messaggio: String, is_errore: bool)
signal mission_update(numero_attive: int)

# servers/llm/saga_client.gd - autoload SagaClient (socle v2.0)
extends Node
const VERSION: String = "2.0"
var _cle: String = ""
var _modele: String = "gemini-2.0-flash"
func definir_cle(cle: String) -> void:
	_cle = cle.strip_edges()
func definir_modele(modele: String) -> void:
	if not modele.is_empty():
		_modele = modele
func est_configure() -> bool:
	return not _cle.is_empty()
func modele_courant() -> String:
	return _modele
func cle_masquee() -> String:
	if _cle.is_empty():
		return "aucune"
	return _cle.substr(0, 4) + "..."
func bilan() -> Dictionary:
	return {"ok": true, "resultat": {"configure": est_configure(), "modele": _modele}, "error": ""}

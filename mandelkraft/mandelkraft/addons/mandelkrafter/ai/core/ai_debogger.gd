# addons/mandelkrafter/ai/core/ai_debogger.gd - autoload AIDebogger (socle v2.1)
extends Node
const VERSION: String = "2.1"
const PLAFOND: int = 200
signal message_emis(canal: String, texte: String)
var _journal: Array[String] = []
var _erreurs: int = 0
func _empiler(canal: String, texte: String) -> void:
	_journal.append(canal + " : " + texte)
	if _journal.size() > PLAFOND:
		_journal.remove_at(0)
	message_emis.emit(canal, texte)
func log_info(texte: String) -> void:
	_empiler("info", texte)
func log_erreur(texte: String) -> void:
	_erreurs += 1
	_empiler("erreur", texte)
func log_error(texte: String) -> void:
	log_erreur(texte)
func log_project(texte: String) -> void:
	_empiler("projet", texte)
func bilan() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _journal.size(), "erreurs": _erreurs}, "error": ""}
func dump() -> String:
	return "\n".join(_journal)

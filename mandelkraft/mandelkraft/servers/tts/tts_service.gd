# servers/tts/tts_service.gd - autoload TTSService (socle v2.0)
extends Node
const VERSION: String = "2.0"
const PLAFOND: int = 64
signal parole_enfilee(texte: String)
var _file: Array[String] = []
var actif: bool = true
func parler(texte: String) -> void:
	if not actif or texte.strip_edges().is_empty():
		return
	if _file.size() >= PLAFOND:
		_file.remove_at(0)
	_file.append(texte)
	parole_enfilee.emit(texte)
func suivant() -> String:
	if _file.is_empty():
		return ""
	var texte: String = _file[0]
	_file.remove_at(0)
	return texte
func vider() -> void:
	_file.clear()
func en_attente() -> int:
	return _file.size()
func bilan() -> Dictionary:
	return {"ok": true, "resultat": {"file": _file.size(), "actif": actif}, "error": ""}

class_name OnboardOnboarding
extends RefCounted

## Parcours de premier demarrage : etapes cochrables, progression,
## conseils. Persistance user://ia/onboarding.json.

const ETAPES: Array = [
	"lancer ollama",
	"choisir un modele",
	"envoyer une premiere tache",
	"lancer le banc de tests",
	"creer une sauvegarde",
	"personnaliser les raccourcis"
]

var faites: Dictionary = {}
var chemin: String = "user://ia/onboarding.json"

func _init() -> void:
	charger()

func charger() -> void:
	faites = {}
	if not FileAccess.file_exists(chemin):
		return
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		return
	var d: Variant = JSON.parse_string(f.get_as_text())
	if typeof(d) != TYPE_DICTIONARY:
		return
	for cle: String in d.keys():
		if ETAPES.has(cle) and bool(d[cle]):
			faites[cle] = true

func _sauver() -> void:
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(faites))

func cocher(etape: String, etat: bool) -> Dictionary:
	if not ETAPES.has(etape):
		return {"ok": false, "erreur": "etape inconnue : " + etape}
	if etat:
		faites[etape] = true
	else:
		faites.erase(etape)
	_sauver()
	return {"ok": true, "erreur": ""}

func progression() -> int:
	return int(faites.size() * 100 / ETAPES.size())

func prochaine() -> String:
	for etape: String in ETAPES:
		if not faites.has(etape):
			return etape
	return ""

func conseil(etape: String) -> String:
	if etape == "lancer ollama":
		return "verifiez ollama.exe puis /ollama"
	if etape == "choisir un modele":
		return "/model qwen2.5-coder:1.5b pour 8 Go de RAM"
	if etape == "envoyer une premiere tache":
		return "tapez un objectif court dans la console"
	if etape == "lancer le banc de tests":
		return "/tests puis verifiez le verdict"
	if etape == "creer une sauvegarde":
		return "/backup avant toute auto-modification"
	if etape == "personnaliser les raccourcis":
		return "/binds definir <action> <touches>"
	return ""

func reinitialiser() -> void:
	faites = {}
	_sauver()

func rapport() -> String:
	var p: String = str(progression())
	var ligne: String = "onboarding : " + p + " % (" + str(faites.size()) + "/" + str(ETAPES.size()) + ")"
	var suiv: String = prochaine()
	if suiv != "":
		ligne += ", prochaine etape : " + suiv
	return ligne

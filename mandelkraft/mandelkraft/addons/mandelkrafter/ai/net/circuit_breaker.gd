class_name NetBreaker
extends RefCounted
## CircuitBreaker : coupe-circuit pour les appels reseau du routeur
## (ollama, saga), complement de RetryBudget. etats : ferme (appels
## autorises), ouvert (autorise() refuse apres seuil echecs
## consecutifs), mi_ouvert (une sonde autorisee apres repos_s) :
## succes referme, echec rouvre. horloge injectable (set_horloge)
## pour les tests. ascii pur, typage strict, tabs, aucun reseau :
## testable headless.

const SEUIL_MAX: int = 64
const REPOS_MAX: int = 3600

var seuil: int = 3
var repos_s: int = 60
var etat: String = "ferme"
var echecs: int = 0

var _ouvert_a: int = 0
var _horloge: Callable

func _init() -> void:
	_horloge = Callable(self, "_horloge_defaut")

func _horloge_defaut() -> int:
	return int(Time.get_unix_time_from_system())

func set_horloge(h: Callable) -> void:
	_horloge = h

func set_seuil(s: int) -> void:
	seuil = clampi(s, 1, SEUIL_MAX)

func set_repos(s: int) -> void:
	repos_s = clampi(s, 1, REPOS_MAX)

func autorise() -> bool:
	if etat == "ferme":
		return true
	if etat == "ouvert":
		if int(_horloge.call()) - _ouvert_a >= repos_s:
			etat = "mi_ouvert"
			return true
		return false
	return true

func succes() -> void:
	echecs = 0
	etat = "ferme"

func echec() -> void:
	if etat == "mi_ouvert":
		_ouvrir()
		return
	echecs += 1
	if echecs >= seuil:
		_ouvrir()

func _ouvrir() -> void:
	etat = "ouvert"
	echecs = seuil
	_ouvert_a = int(_horloge.call())

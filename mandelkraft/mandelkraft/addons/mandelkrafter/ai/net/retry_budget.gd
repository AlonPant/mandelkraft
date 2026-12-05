class_name RetryBudget
extends RefCounted
## RetryBudget : budget de tentatives pour les appels reseau du routeur
## (ollama, saga). principe : chaque essai consomme un jeton
## (try_take), un succes rend son jeton (refund), les jetons se
## reconstituent avec le temps (remplissage_par_seconde). quand le
## budget est vide, l appelant attend au lieu de marteler le reseau.
## horloge injectable (set_horloge) pour les tests. capacite bornee
## (CAPACITE_MAX). ascii pur, typage strict, tabs, aucun reseau :
## testable headless.

const CAPACITE_MAX: int = 64

var capacite: int = 8
var jetons: float = 8.0
var remplissage_par_seconde: float = 1.0

var _horloge: Callable
var _dernier: int = 0

func _init() -> void:
	_horloge = Callable(self, "_horloge_defaut")
	_dernier = int(_horloge.call())

func _horloge_defaut() -> int:
	return int(Time.get_unix_time_from_system())

func set_horloge(h: Callable) -> void:
	_horloge = h
	_dernier = int(_horloge.call())

func set_capacite(c: int) -> void:
	capacite = clampi(c, 1, CAPACITE_MAX)
	jetons = minf(jetons, float(capacite))

func set_remplissage(par_seconde: float) -> void:
	remplissage_par_seconde = clampf(par_seconde, 0.1, 60.0)

func _rafraichir() -> void:
	var maintenant: int = int(_horloge.call())
	var ecoule: float = float(maxi(0, maintenant - _dernier))
	_dernier = maintenant
	jetons = minf(float(capacite), jetons + ecoule * remplissage_par_seconde)

func try_take(n: int = 1) -> bool:
	if n < 1:
		return false
	_rafraichir()
	if jetons >= float(n):
		jetons -= float(n)
		return true
	return false

func refund(n: int = 1) -> void:
	_rafraichir()
	jetons = minf(float(capacite), jetons + float(maxi(0, n)))

func disponible() -> int:
	_rafraichir()
	return int(jetons)

func attendre_suggeree() -> float:
	## secondes a attendre avant le prochain essai si le budget est vide.
	_rafraichir()
	if jetons >= 1.0:
		return 0.0
	if remplissage_par_seconde <= 0.0:
		return 1.0
	return (1.0 - jetons) / remplissage_par_seconde

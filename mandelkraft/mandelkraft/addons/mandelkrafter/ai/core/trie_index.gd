class_name TrieIndex
extends RefCounted

## Arbre de prefixes (trie) en dictionnaires imbriques. Chaque noeud est
## un Dictionary : enfants (Dictionary lettre -> noeud) et fin (bool).
## Sert a l autocompletion et a la recherche par prefixe, sans RegEx
## et sans aucune dependance aux autres modules.

var _racine: Dictionary = {}
var _nb: int = 0

func _init() -> void:
	_racine = {"enfants": {}, "fin": false}

func ajouter(mot: String) -> bool:
	## enregistre un mot (true si nouveau, false si deja present ou vide).
	var t: String = mot.strip_edges()
	if t == "":
		return false
	var noeud: Dictionary = _racine
	for i: int in range(t.length()):
		var c: String = t[i]
		if not noeud["enfants"].has(c):
			noeud["enfants"][c] = {"enfants": {}, "fin": false}
		noeud = noeud["enfants"][c]
	if bool(noeud["fin"]):
		return false
	noeud["fin"] = true
	_nb += 1
	return true

func contient(mot: String) -> bool:
	## true si le mot exact est enregistre.
	var noeud: Dictionary = _noeud_de(mot)
	if noeud.is_empty():
		return false
	return bool(noeud["fin"])

func a_prefixe(prefixe: String) -> bool:
	## true si au moins un mot enregistre commence par ce prefixe.
	return not _noeud_de(prefixe).is_empty()

func supprimer(mot: String) -> bool:
	## retire un mot exact (false si absent ou vide).
	var t: String = mot.strip_edges()
	if t == "" or not contient(t):
		return false
	var noeud: Dictionary = _racine
	for i: int in range(t.length()):
		noeud = noeud["enfants"][t[i]]
	noeud["fin"] = false
	_nb -= 1
	return true

func compter() -> int:
	## nombre de mots enregistres.
	return _nb

func mots() -> Array:
	## tous les mots enregistres, tries par ordre alphabetique.
	var sortie: Array = []
	_collecter(_racine, "", sortie)
	sortie.sort()
	return sortie

func plus_long_prefixe(s: String) -> String:
	## le plus long prefixe de s present comme mot complet (chaine vide sinon).
	var meilleur: String = ""
	var courant: String = ""
	var noeud: Dictionary = _racine
	for i: int in range(s.length()):
		var c: String = s[i]
		if not noeud["enfants"].has(c):
			break
		noeud = noeud["enfants"][c]
		courant += c
		if bool(noeud["fin"]):
			meilleur = courant
	return meilleur

func _noeud_de(s: String) -> Dictionary:
	## noeud atteint en lisant s depuis la racine (dictionnaire vide si absent).
	var noeud: Dictionary = _racine
	for i: int in range(s.length()):
		var c: String = s[i]
		if not noeud["enfants"].has(c):
			return {}
		noeud = noeud["enfants"][c]
	return noeud

func _collecter(noeud: Dictionary, prefixe: String, sortie: Array) -> void:
	if bool(noeud["fin"]):
		sortie.append(prefixe)
	var enfants: Dictionary = noeud["enfants"]
	var cles: Array = enfants.keys()
	cles.sort()
	for i: int in range(cles.size()):
		_collecter(enfants[cles[i]], prefixe + str(cles[i]), sortie)

func rapport() -> String:
	return "trie pret : " + str(_nb) + " mot(s) enregistre(s)"
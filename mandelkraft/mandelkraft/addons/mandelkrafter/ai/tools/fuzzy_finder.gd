class_name FuzzyFinder
extends RefCounted

## recherche floue globale des commandes et actions de l IDE : score de
## sous-sequence insensible a la casse, bonus consecutif et debut de mot,
## sans reseau ni allocation lourde. registre dynamique pour les commandes
## ajoutees par les agents. ascii pur, typage strict.

const DEFAULT_LIMIT: int = 8
const MAX_EXTRA: int = 200
const MAX_ENTRY_LEN: int = 120

const COMMANDS: Array = [
	"/tests : banc de tests headless du projet",
	"/graph : graphe de raisonnement de l agent",
	"/perf : mode de ressources (eco, equilibre, performance, auto)",
	"/img : image procedurale avec apercu",
	"/debug : diagnostic du code et de la memoire",
	"/spell : correcteur orthographique des commentaires",
	"/prefs : preferences persistantes de l IDE",
	"/patchvis : previsualisation coloree d un patch unifie",
	"/plan : plan de taches partage avec l agent",
	"/snip : bibliotheque de snippets",
	"/hist : historique des commandes (fleches et Tab)",
	"/store : etat global partage (registre cle-valeur)",
	"/undo : annuler la derniere modification",
	"/redo : retablir la derniere annulation",
	"/watch : surveillance des scripts du projet",
	"/detach : detacher la console dans une fenetre",
	"/tour : visite guidee de l IDE",
	"/memhyg : hygiene memoire (purges et rapport RAM)",
	"/scaffold : generateur de gabarits (node, ref, autoload, scene)",
	"/validate : validation de la structure du projet",
	"/net : reseau (serveur, client, transfert de fichiers)",
	"/sem : recherche semantique locale dans les scripts",
	"/find : recherche floue des commandes de l IDE",
	"/session : sauvegarde et restauration de session",
	"/mission : mission multi-agents (architecte, codeurs, testeur)",
	"/saga : cle du connecteur cloud",
	"/model : choix du modele (local ou cloud)",
	"/turns : plafond de tours de l agent (60 a 15250)",
	"/help : aide vivante de l IDE"
]

var _extra: Array = []

# =====================================================================
# api publique
# =====================================================================

func fuzzy_score(query: String, cible: String) -> float:
	## score de sous-sequence : 0.0 si la requete n est pas une sous-sequence
	## de la cible (insensible a la casse), sinon 10 points par caractere
	## trouve, +6 si consecutif, +4 en debut de mot.
	var q: String = query.strip_edges().to_lower()
	var c: String = cible.to_lower()
	if q == "":
		return 0.0
	var score: float = 0.0
	var qi: int = 0
	var last_hit: int = -2
	for i in range(0, c.length()):
		if qi >= q.length():
			break
		if c[i] == q[qi]:
			score += 10.0
			if i == last_hit + 1:
				score += 6.0
			if i == 0 or c[i - 1] == " " or c[i - 1] == "/" or c[i - 1] == "_":
				score += 4.0
			last_hit = i
			qi += 1
	if qi < q.length():
		return 0.0
	return score

func search(query: String, limit: int = DEFAULT_LIMIT) -> Array:
	## recherche floue : renvoie un Array de {cmd, score} trie par score
	## decroissant, plafonne a limit.
	var q: String = query.strip_edges()
	if q == "":
		return []
	var keep: int = clampi(limit, 1, 30)
	var hits: Array = []
	for e in _entries():
		var s: float = fuzzy_score(q, str(e))
		if s > 0.0:
			hits.append({"cmd": str(e), "score": s})
	hits.sort_custom(_desc_score)
	if hits.size() > keep:
		hits = hits.slice(0, keep)
	return hits

func register(entry: String) -> bool:
	## enregistre une commande supplementaire (deduplication, plafond).
	var e: String = entry.strip_edges()
	if e == "" or e.length() > MAX_ENTRY_LEN:
		return false
	if _extra.has(e) or COMMANDS.has(e):
		return false
	if _extra.size() >= MAX_EXTRA:
		return false
	_extra.append(e)
	return true

func list_all() -> Array:
	## toutes les entrees connues (const + registre dynamique).
	return _entries()

func count() -> int:
	return _entries().size()

# =====================================================================
# interne
# =====================================================================

func _entries() -> Array:
	var out: Array = []
	for e in COMMANDS:
		out.append(str(e))
	for e in _extra:
		if not out.has(str(e)):
			out.append(str(e))
	return out

func _desc_score(a: Variant, b: Variant) -> bool:
	return float((a as Dictionary)["score"]) > float((b as Dictionary)["score"])

class_name NetTools
extends RefCounted

## NetTools : execution de TOOLs du serveur pour les clients authentifies.
## le serveur declare une liste blanche d outils (vide = tout refuser) et un
## dispatch injectable (le _execute_tool de AIAgentManager en production,
## faux dispatch dans les tests). le client soumet {tag, outil, args} ; le
## serveur valide, execute sur son fil principal (JAMAIS dans un thread),
## borne la charge reponse (12000 caracteres) et renvoie le resultat au
## demandeur seul. aucune ecriture disque ici : le confinement d ecriture
## reste la responsabilite des TOOLs appeles (PathGuard).
## typage strict, ascii pur, aucun walrus.

const MAX_TAG: int = 64
const MAX_OUTIL: int = 48
const MAX_AUTORISES: int = 64
const MAX_CHARGE: int = 12000

## liste blanche des outils executables a distance (vide = tout refuser).
var autorises: Array = []
## dispatch injectable : func(outil: String, args: Dictionary) -> Variant.
var dispatch: Callable = Callable()

func autoriser(nom: String) -> int:
	## ajoute un outil a la liste blanche (deduplique, plafond 64).
	## rend le nombre d outils autorises.
	var n: String = nom.strip_edges()
	if n == "" or n.length() > MAX_OUTIL:
		return autorises.size()
	if not autorises.has(n) and autorises.size() < MAX_AUTORISES:
		autorises.append(n)
	return autorises.size()

func executer(peer: int, tag: String, outil: String, args: Dictionary) -> Dictionary:
	## valide la demande puis execute l outil via le dispatch. rend
	## {ok, charge, error} ; la charge ne part que vers le demandeur (peer).
	var out: Dictionary = {"ok": false, "charge": "", "error": ""}
	if int(peer) <= 0:
		out["error"] = "pair invalide"
		return out
	var t: String = str(tag).strip_edges()
	if t == "" or t.length() > MAX_TAG:
		out["error"] = "tag invalide"
		return out
	var o: String = str(outil).strip_edges()
	if o == "" or o.length() > MAX_OUTIL:
		out["error"] = "nom d outil invalide"
		return out
	if not autorises.has(o):
		out["error"] = "outil non autorise : " + o
		return out
	if not dispatch.is_valid():
		out["error"] = "dispatch absent"
		return out
	var res: Variant = dispatch.call(o, args)
	var charge: String = ""
	if typeof(res) == TYPE_DICTIONARY or typeof(res) == TYPE_ARRAY:
		charge = JSON.stringify(res)
	else:
		charge = str(res)
	if charge.length() > MAX_CHARGE:
		charge = charge.substr(0, MAX_CHARGE)
	if typeof(res) == TYPE_DICTIONARY and not bool(res.get("ok", true)):
		out["error"] = str(res.get("error", "outil en echec"))
		out["charge"] = charge
		return out
	out["ok"] = true
	out["charge"] = charge
	return out

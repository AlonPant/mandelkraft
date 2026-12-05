extends Node
## HelpDoc : aide centralisee de l IDE (autoload, PAS de class_name ;
## acces par /root/HelpDoc). deux etages :
##  - sujets par defaut (const DEFAULTS, livres avec l IDE) ;
##  - base personnelle persistante user://ia/help.json, enrichie par
##    l agent (add_help) : l aide est VIVANTE, chaque module peut la
##    completer sans reecrire les sujets existants.
## get_help renvoie "" pour un sujet inconnu (jamais d erreur bloquante).
## typage strict, ascii.

const MAX_PERSO: int = 200
const MAX_TEXT: int = 4000

const DEFAULTS: Dictionary = {
	"tests": "banc headless : TOOL run_tests ou /tests ; chaque methode test_ renvoie vide si OK.",
	"mission": "mission multi-agents : /mission <objectif> ; architecte, codeurs en parallele, testeur.",
	"mem": "souvenirs durables : /mem liste, onglet memoire pour editer, contexte permanent injecte a chaque tache.",
	"saga": "cloud : /saga <cle> puis /model gemini-2.0-flash ; repli variable SAGA_API_KEY ou GEMINI_API_KEY.",
	"perf": "modes de ressources : /perf describe ou /perf eco|equilibre|performance|auto.",
	"img": "image procedurale : /img type=noise palette=neon size=256 ; apercu automatique.",
	"diffview": "differences colorees : /diffview <ancien> <nouveau>.",
	"debug": "diagnostic : /debug (audit ascii, walrus, indentation, memoire, autoloads).",
	"spell": "orthographe : /spell <fichier>, /spell add <mot>, /spell dico.",
	"prefs": "preferences persistantes : /prefs (police, tours, perf, voix).",
	"patchvis": "previsualisation d un patch unifie : /patchvis <fichier> <patch>.",
	"plan": "plan de taches persistant : /plan, /plan add, /plan done, /plan clear.",
	"snip": "snippets : /snip liste, /snip <nom>, /snip search <mot>.",
	"hist": "historique des commandes : fleches haut/bas, Tab pour completer, /hist clear.",
	"store": "etat global : /store cle=valeur, /store cle (lecture), /store list.",
	"undo": "annule la derniere modification validee (piles globales, plafond 50).",
	"redo": "retablit la derniere annulation.",
	"watch": "surveillance des .gd : /watch (Timer 2 s, debounce 500 ms), /watch off.",
	"detach": "detache la console dans une fenetre native ; fermeture = retour a la place d origine.",
	"ws": "workspaces : /ws <nom> isole les ecritures dans res://workspace/<nom>/, /ws off."
}

var perso_path: String = "user://ia/help.json"
var _perso: Dictionary = {}

func _ready() -> void:
	_load_perso()

func _load_perso() -> void:
	_perso = {}
	if not FileAccess.file_exists(perso_path):
		return
	var f: FileAccess = FileAccess.open(perso_path, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary:
		_perso = parsed

func _save_perso() -> void:
	var parent: String = perso_path.get_base_dir()
	if parent != "" and not DirAccess.dir_exists_absolute(parent):
		DirAccess.make_dir_recursive_absolute(parent)
	var f: FileAccess = FileAccess.open(perso_path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(_perso, "\t"))
	f.close()

func get_help(topic: String) -> String:
	var t: String = topic.strip_edges().to_lower()
	if _perso.has(t):
		return str(_perso[t])
	if DEFAULTS.has(t):
		return str(DEFAULTS[t])
	return ""

func add_help(topic: String, texte: String) -> Dictionary:
	var t: String = topic.strip_edges().to_lower()
	var txt: String = texte.strip_edges()
	if t == "" or txt == "":
		return {"ok": false, "error": "sujet ou texte vide"}
	if txt.length() > MAX_TEXT:
		return {"ok": false, "error": "texte trop long (plafond " + str(MAX_TEXT) + ")"}
	if not _perso.has(t) and _perso.size() >= MAX_PERSO:
		return {"ok": false, "error": "base personnelle pleine (plafond " + str(MAX_PERSO) + ")"}
	_perso[t] = txt
	_save_perso()
	return {"ok": true, "error": ""}

func remove_help(topic: String) -> bool:
	var t: String = topic.strip_edges().to_lower()
	if not _perso.has(t):
		return false
	_perso.erase(t)
	_save_perso()
	return true

func list_topics() -> PackedStringArray:
	var seen: Dictionary = {}
	var out: PackedStringArray = PackedStringArray()
	for k in DEFAULTS.keys():
		var s: String = str(k)
		if not seen.has(s):
			seen[s] = true
			out.append(s)
	for k in _perso.keys():
		var s2: String = str(k)
		if not seen.has(s2):
			seen[s2] = true
			out.append(s2)
	out.sort()
	return out

func search(mot: String) -> PackedStringArray:
	var m: String = mot.strip_edges().to_lower()
	var out: PackedStringArray = PackedStringArray()
	if m == "":
		return out
	for t in list_topics():
		var texte: String = get_help(t).to_lower()
		if t.contains(m) or texte.contains(m):
			out.append(t)
			if out.size() >= 20:
				break
	return out

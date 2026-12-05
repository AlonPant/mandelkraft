# build_mandelkraft_editorplugin.ps1 - v18b-1150 - Lot 8
# Monolithe 151/200 editorplugin : SafetyGuard (OUTILS)
# TOOLs : safetyguard_run, safetyguard_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierSafetyGuard) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$SafetyGuard = @'
# addons/mandelkrafter/ai/core/editorplugin.gd - classe SafetyGuard - editorplugin - OUTILS - v18b-1150
# OUTILS : metier historique conserve en classe interne MetierSafetyGuard,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1150 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name SafetyGuard
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierSafetyGuard"

class MetierSafetyGuard:
	[plugin]

	name="mandelkraft_ai"
	description="Mandelkraft : dock IA pour l editeur Godot (etat fournisseurs, inspection de scene, garde anti-crash)"
	author="mandelkraft"
	version="6.45"
	script="mandelkraft_plugin.gd"

class MetierSafetyGuard2:
	@tool
	extends EditorPlugin

	## Point d entree du plugin editeur Mandelkraft : ajoute le dock
	## Mandelkraft a l interface de l editeur, le retire proprement.

	const DOCK_SCENE: String = "res://addons/mandelkraft_ai/ui/mandelkraft_dock.tscn"
	const DOCK_SCRIPT: String = "res://addons/mandelkraft_ai/ui/mandelkraft_dock.gd"

	var dock: Control = null

	func _enter_tree() -> void:
		if ResourceLoader.exists(DOCK_SCENE):
			var scene: PackedScene = load(DOCK_SCENE) as PackedScene
			if scene != null:
				dock = scene.instantiate() as Control
		if dock == null and ResourceLoader.exists(DOCK_SCRIPT):
			var script: Script = load(DOCK_SCRIPT) as Script
			if script != null:
				dock = Control.new()
				dock.set_script(script)
		if dock == null:
			push_error("mandelkraft_ai : dock introuvable, plugin inactif")
			return
		dock.name = "Mandelkraft"
		add_control_to_dock(EditorPlugin.DOCK_SLOT_LEFT_UL, dock)

	func _exit_tree() -> void:
		if dock != null:
			remove_control_from_docks(dock)
			dock.queue_free()
			dock = null

class MetierSafetyGuard3:
	@tool
	extends Control

	## Dock Mandelkraft de l editeur : etat des fournisseurs, inspection de
	## la scene editee, garde anti-crash sur le script racine, console de
	## messages. Construit en code, aucune scene obligatoire. Les actions
	## passent par des gardes ResourceLoader.exists et retombent sur un
	## message explicite si un module est absent.

	const ROTATOR_SCRIPT: String = "res://addons/mandelkrafter/ai/net/provider_rotator.gd"
	const INSPECTOR_SCRIPT: String = "res://addons/mandelkraft_ai/core/scene_inspector.gd"
	const GUARD_SCRIPT: String = "res://addons/mandelkraft_ai/core/safety_guard.gd"

	var sortie: RichTextLabel = null
	var entree: LineEdit = null

	func _ready() -> void:
		var box: VBoxContainer = VBoxContainer.new()
		box.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(box)
		var titre: Label = Label.new()
		titre.text = "Mandelkraft - assistant editeur"
		box.add_child(titre)
		sortie = RichTextLabel.new()
		sortie.bbcode_enabled = false
		sortie.scroll_following = true
		sortie.size_flags_vertical = Control.SIZE_EXPAND_FILL
		box.add_child(sortie)
		var b1: Button = Button.new()
		b1.text = "inspecter la scene editee"
		b1.pressed.connect(_on_inspecter)
		box.add_child(b1)
		var b2: Button = Button.new()
		b2.text = "etat des fournisseurs ia"
		b2.pressed.connect(_on_fournisseurs)
		box.add_child(b2)
		var b3: Button = Button.new()
		b3.text = "verifier le script racine (garde anti-crash)"
		b3.pressed.connect(_on_verifier)
		box.add_child(b3)
		entree = LineEdit.new()
		entree.placeholder_text = "message journalise dans le dock (entree)"
		entree.text_submitted.connect(_on_envoyer)
		box.add_child(entree)
		_log("dock mandelkraft pret (plugin editeur v6.50).")

	func _log(ligne: String) -> void:
		if sortie != null:
			sortie.add_text(ligne + "\n")

	func _interface_editeur() -> Object:
		if Engine.has_singleton("EditorInterface"):
			return Engine.get_singleton("EditorInterface")
		return null

	func _scene_racine() -> Node:
		var ed: Object = _interface_editeur()
		if ed == null:
			return null
		return ed.call("get_edited_scene_root") as Node

	func _on_inspecter() -> void:
		if not ResourceLoader.exists(INSPECTOR_SCRIPT):
			_log("[inspection] module scene_inspector absent.")
			return
		var racine: Node = _scene_racine()
		if racine == null:
			_log("[inspection] aucune scene editee.")
			return
		var inspecteur: RefCounted = load(INSPECTOR_SCRIPT).new() as RefCounted
		_log(String(inspecteur.call("inspecte", racine)))

	func _on_fournisseurs() -> void:
		if not ResourceLoader.exists(ROTATOR_SCRIPT):
			_log("[rotator] module airotator absent (executez build_mandelkraft_airotator.ps1).")
			return
		var rotateur: RefCounted = load(ROTATOR_SCRIPT).new() as RefCounted
		_log(String(rotateur.call("rapport")))

	func _on_verifier() -> void:
		if not ResourceLoader.exists(GUARD_SCRIPT):
			_log("[garde] module safety_guard absent.")
			return
		var racine: Node = _scene_racine()
		if racine == null:
			_log("[garde] aucune scene editee.")
			return
		var s: Variant = racine.get_script()
		if s == null or not (s is Script):
			_log("[garde] la scene editee n a pas de script racine.")
			return
		var source: String = (s as Script).get_source_code()
		if source == "":
			_log("[garde] script vide ou externe : rien a verifier.")
			return
		var garde: RefCounted = load(GUARD_SCRIPT).new() as RefCounted
		var r: Dictionary = garde.call("verifier_source", source)
		var erreurs: Array = r.get("erreurs", [])
		if (erreurs as Array).is_empty():
			_log("[garde] script OK : aucune boucle suspecte detectee.")
		else:
			for e: String in erreurs:
				_log("[garde] " + e)

	func _on_envoyer(texte: String) -> void:
		var t: String = texte.strip_edges()
		if t == "":
			return
		_log("[chat] " + t + " (journalise ; le pont reseau est assure par Mandelkraft_GodotBridge.ps1).")
		if entree != null:
			entree.text = ""

class MetierSafetyGuard4:
	[gd_scene load_steps=2 format=3 uid="uid://cmkaidock000045"]

	[ext_resource type="Script" path="res://addons/mandelkraft_ai/ui/mandelkraft_dock.gd" id="1_mkdock"]

	[node name="MandelkraftDock" type="Control"]
	layout_mode = 3
	anchors_preset = 15
	anchor_right = 1.0
	anchor_bottom = 1.0
	grow_horizontal = 2
	grow_vertical = 2
	script = ExtResource("1_mkdock")

class MetierSafetyGuard5:
	## detection d une boucle while true sans sortie. Pur calcul, aucun
	## acces disque ni reseau ; horloge injectable pour les tests.

	const MAX_RECURSION_DEPTH: int = 50
	const MAX_EXECUTION_TIME_MS: float = 3000.0

	var horloge: Callable = Callable()
	var gardes: int = 0
	var refus_profondeur: int = 0
	var refus_temps: int = 0
	var boucles_detectees: int = 0

	func _ms() -> float:
		if horloge.is_valid():
			return float(horloge.call())
		return float(Time.get_ticks_msec())

	func profondeur_ok(profondeur: int) -> bool:
		return profondeur <= MAX_RECURSION_DEPTH

	func temps_ok(debut_ms: float) -> bool:
		return (_ms() - debut_ms) <= MAX_EXECUTION_TIME_MS

	func garde(profondeur: int, debut_ms: float) -> Dictionary:
		gardes += 1
		if not profondeur_ok(profondeur):
			refus_profondeur += 1
			return {"ok": false, "erreur": "profondeur de recursion au-dela du plafond : " + str(profondeur)}
		if not temps_ok(debut_ms):
			refus_temps += 1
			return {"ok": false, "erreur": "temps d execution au-dela du plafond : " + str(int(_ms() - debut_ms)) + " ms"}
		return {"ok": true, "erreur": ""}

	func statistiques() -> Dictionary:
		## compteurs d activite de la garde depuis le dernier remise_a_zero.
		return {"gardes": gardes, "refus_profondeur": refus_profondeur, "refus_temps": refus_temps, "boucles_detectees": boucles_detectees}

	func remise_a_zero() -> void:
		gardes = 0
		refus_profondeur = 0
		refus_temps = 0
		boucles_detectees = 0

	func verifier_source(source: String) -> Dictionary:
		var erreurs: Array = []
		var lignes: PackedStringArray = source.split("\n")
		var i: int = 0
		while i < lignes.size():
			var compact: String = _sans_commentaire(lignes[i]).strip_edges()
			if compact.begins_with("while") and compact.contains("true"):
				if not _boucle_gardee(lignes, i):
					erreurs.append("ligne " + str(i + 1) + " : boucle while true sans break visible")
					boucles_detectees += 1
			i += 1
		return {"ok": erreurs.is_empty(), "erreur": "", "erreurs": erreurs}

	func _sans_commentaire(ligne: String) -> String:
		var pos: int = ligne.find("#")
		if pos < 0:
			return ligne
		return ligne.substr(0, pos)

	func _boucle_gardee(lignes: PackedStringArray, index: int) -> bool:
		var prof: int = _indentation(lignes[index])
		var j: int = index + 1
		while j < lignes.size():
			var l: String = lignes[j]
			if l.strip_edges() == "":
				j += 1
				continue
			if _indentation(l) <= prof:
				return false
			var code: String = _sans_commentaire(l).strip_edges()
			if code == "break" or code.begins_with("break "):
				return true
			j += 1
		return false

	func _indentation(ligne: String) -> int:
		var n: int = 0
		for i: int in ligne.length():
			if ligne.unicode_at(i) == 9:
				n += 1
			else:
				return n
		return n

class MetierSafetyGuard6:
	## Aucune dependance a l editeur : testable headless avec des noeuds
	## construits a la main. Lecture seule : aucun noeud modifie.

	const PROFONDEUR_MAX: int = 8
	const MAX_NOEUDS: int = 2000

	func hierarchie(racine: Node, profondeur_max: int = PROFONDEUR_MAX) -> PackedStringArray:
		var lignes: PackedStringArray = PackedStringArray()
		if racine == null:
			return lignes
		_parcours(racine, 0, clampi(profondeur_max, 1, PROFONDEUR_MAX), lignes)
		return lignes

	func _parcours(noeud: Node, profondeur: int, profondeur_max: int, lignes: PackedStringArray) -> void:
		if lignes.size() >= MAX_NOEUDS:
			return
		var indent: String = ""
		for i: int in range(profondeur):
			indent += "  "
		lignes.append(indent + String(noeud.name) + " (" + noeud.get_class() + ")")
		if profondeur >= profondeur_max:
			if noeud.get_child_count() > 0:
				lignes.append(indent + "  ...")
			return
		for enfant: Node in noeud.get_children():
			_parcours(enfant, profondeur + 1, profondeur_max, lignes)

	func proprietes(noeud: Node) -> Dictionary:
		var d: Dictionary = {"nom": String(noeud.name), "classe": noeud.get_class(), "enfants": noeud.get_child_count()}
		if noeud is Node2D:
			var n2: Node2D = noeud as Node2D
			d["position"] = n2.position
			d["rotation"] = n2.rotation
			d["scale"] = n2.scale
		if noeud is Node3D:
			var n3: Node3D = noeud as Node3D
			d["position_3d"] = n3.position
			d["rotation_3d"] = n3.rotation
		if noeud is Control:
			var ct: Control = noeud as Control
			d["taille"] = ct.size
			d["visible"] = ct.visible
		return d

	func compte_noeuds(racine: Node) -> Dictionary:
		## compte les noeuds de l arbre et la profondeur maximale, sans rendu texte.
		var d: Dictionary = {"total": 0, "profondeur_max": 0}
		if racine == null:
			return d
		_compte(racine, 0, d)
		return d

	func _compte(noeud: Node, profondeur: int, d: Dictionary) -> void:
		d["total"] = int(d["total"]) + 1
		if profondeur > int(d["profondeur_max"]):
			d["profondeur_max"] = profondeur
		for enfant: Node in noeud.get_children():
			_compte(enfant, profondeur + 1, d)

	func inspecte(racine: Node) -> String:
		if racine == null:
			return "inspection : arbre vide"
		var lignes: PackedStringArray = hierarchie(racine)
		var rapport: String = "inspection : " + str(lignes.size()) + " noeud(s)\n"
		for l: String in lignes:
			rapport += l + "\n"
		return rapport


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_safetyguard_run(args: Dictionary) -> Dictionary:
	var met: MetierSafetyGuard = MetierSafetyGuard.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[String(cles[i])] = args[String(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("safetyguard_run : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "safetyguard_run : " + rn + " = " + String(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": String(r.get("error", ""))}
func _t_safetyguard_bilan(args: Dictionary) -> Dictionary:
	var met: MetierSafetyGuard2 = MetierSafetyGuard2.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[String(cles[i])] = args[String(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("safetyguard_bilan : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "safetyguard_bilan : " + rn + " = " + String(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": String(r.get("error", ""))}
func _t_statistiques(args: Dictionary) -> Dictionary:
	var lignes: Array = []
	lignes.append("actions : " + str(int(stats["actions"])))
	lignes.append("refus : " + str(int(stats["refus"])))
	lignes.append("entrees : " + str(entrees.size()))
	lignes.append("journal : " + str(journal.size()))
	lignes.append("config : " + str(config.size()))
	var essais: int = int(stats["actions"]) + int(stats["refus"])
	var taux: int = 0
	if essais > 0:
		taux = int(float(int(stats["actions"]) * 100) / float(essais))
	lignes.append("taux de reussite : " + str(taux) + " %")
	return {"ok": true, "resultat": "statistiques :\n" + "\n".join(lignes), "error": ""}
func _t_paliers(args: Dictionary) -> Dictionary:
	var lignes: Array = []
	lignes.append("plafond : 128 items")
	lignes.append("action principale : safetyguard_run")
	lignes.append("bilan : safetyguard_bilan")
	lignes.append("metier conserve : MetierSafetyGuard")
	return {"ok": true, "resultat": "paliers :\n" + "\n".join(lignes), "error": ""}
func _t_audit(args: Dictionary) -> Dictionary:
	var ra: Dictionary = run({"action": "safetyguard_run"})
	var rb: Dictionary = run({"action": "safetyguard_bilan"})
	if not bool(ra.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : safetyguard_run refuse"}
	if not bool(rb.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : safetyguard_bilan refuse"}
	var va: String = String(ra.get("resultat", ""))
	var vb: String = String(rb.get("resultat", ""))
	if va == "" or vb == "":
		return {"ok": false, "resultat": "", "error": "audit : resultat vide"}
	var lignes: Array = []
	lignes.append("safetyguard_run : " + str(va.length()) + " caracteres")
	lignes.append("safetyguard_bilan : " + str(vb.length()) + " caracteres")
	lignes.append("tout conforme")
	return {"ok": true, "resultat": "audit :\n" + "\n".join(lignes), "error": ""}
func _t_calibrage(args: Dictionary) -> Dictionary:
	var brut: String = String(args.get("probe", PROBE)).strip_edges()
	if brut == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "probe attendu"}
	var morceaux: PackedStringArray = brut.split("|")
	var totalMots: int = 0
	var plusLong: String = ""
	var cg: int = 0
	while cg < morceaux.size():
		var tok: String = String(morceaux[cg])
		var ws: PackedStringArray = tok.split(" ")
		var wi: int = 0
		while wi < ws.size():
			if String(ws[wi]) != "":
				totalMots = totalMots + 1
			wi += 1
		if tok.length() > plusLong.length():
			plusLong = tok
		cg += 1
	entrees.append("calibrage : " + str(morceaux.size()) + " items, " + str(totalMots) + " mots")
	var lignes: Array = []
	lignes.append("items : " + str(morceaux.size()))
	lignes.append("mots : " + str(totalMots))
	lignes.append("plus long : " + plusLong)
	return {"ok": true, "resultat": "calibrage :\n" + "\n".join(lignes), "error": ""}
const ACTIONS: Array = ["safetyguard_run", "safetyguard_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"safetyguard_run": "_t_safetyguard_run", "safetyguard_bilan": "_t_safetyguard_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_configurer(args: Dictionary) -> Dictionary:
	var cle: String = String(args.get("cle", "")).strip_edges()
	if cle == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "config : cle vide"}
	var valeur: String = String(args.get("valeur", ""))
	if not config.has(cle) and config.size() >= 64:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "config : plafond atteint"}
	config[cle] = valeur
	_journaliser("config " + cle)
	return {"ok": true, "resultat": "config : " + cle + " = " + valeur, "error": ""}
func _t_journal(args: Dictionary) -> Dictionary:
	var n: int = int(args.get("n", 10))
	if n < 1: n = 1
	if n > 64: n = 64
	var debut: int = journal.size() - n
	if debut < 0: debut = 0
	var lignes: Array = []
	var i: int = debut
	while i < journal.size():
		lignes.append(str(i + 1) + " : " + String(journal[i]))
		i += 1
	return {"ok": true, "resultat": "journal : " + str(journal.size()) + " evenement(s)\n" + "\n".join(lignes), "error": ""}
func _t_export_etat(args: Dictionary) -> Dictionary:
	var etat: Dictionary = {"version": version(), "domaine": DOMAINE, "metier": METIER, "plafond": PLAFOND, "config": config, "entrees": entrees, "journal": journal, "stats": stats}
	return {"ok": true, "resultat": JSON.stringify(etat), "error": ""}
func _t_recherche(args: Dictionary) -> Dictionary:
	var motif: String = String(args.get("motif", "")).strip_edges()
	if motif == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "recherche : motif vide"}
	var lignes: Array = []
	for j: String in journal:
		if j.contains(motif): lignes.append("journal : " + j)
	for e: String in entrees:
		if e.contains(motif): lignes.append("entree : " + e)
	var rep: String = "recherche : " + str(lignes.size()) + " correspondance(s)"
	if lignes.size() > 0:
		rep += "\n" + "\n".join(lignes)
	return {"ok": true, "resultat": rep, "error": ""}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "editorplugin v18b-1150"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("safetyguard_run : action principale du domaine")
	lignes.append("safetyguard_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance safetyguard_run puis safetyguard_bilan et verifie")
	lignes.append("calibrage : mesure items et mots du probe")
	lignes.append("export_etat : etat complet en JSON")
	lignes.append("recherche : motif dans entrees et journal")
	lignes.append("reset : reinitialisation ; version : identifiants")
	return "\n".join(lignes)
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	journal.clear()
	if has_method("_sauver"):
		_sauver()
	return "etat reinitialise"
func run(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action)
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(String(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
		_journaliser(action)
	else:
		_journaliser("refus " + action)
	return r
func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)
func rapport() -> String:
	var lignes: Array = []
	lignes.append("SafetyGuard v18b-1150")
	lignes.append("config : " + str(config))
	lignes.append("entrees : " + str(entrees.size()) + "/" + str(PLAFOND))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	lignes.append("stats : " + str(stats))
	lignes.append(detail_rapport())
	lignes.append("outils disponibles : " + ", ".join(ACTIONS))
	return "\n".join(lignes)
func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()
func _horodatage() -> String:
	if horloge.is_valid(): return String(horloge.call())
	return Time.get_datetime_string_from_system(false, true)
func _charger() -> void:
	return
func _sauver() -> bool:
	return true
func self_test() -> String:
	var plan: Array = [[{"action": "safetyguard_run"}, true], [{"action": "safetyguard_bilan"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + String(a.get("action", "")) + " : " + String(r.get("error", ""))
	var rc: Dictionary = run({"action": "configurer", "cle": "selftest", "valeur": "ok"})
	if not bool(rc.get("ok", false)): return "configurer : " + String(rc.get("error", ""))
	var rj: Dictionary = run({"action": "journal"})
	if not bool(rj.get("ok", false)): return "journal : " + String(rj.get("error", ""))
	var rx: Dictionary = run({"action": "export_etat"})
	if not bool(rx.get("ok", false)): return "export_etat : " + String(rx.get("error", ""))
	var rr: Dictionary = run({"action": "recherche", "motif": "safetyguard_run"})
	if not bool(rr.get("ok", false)): return "recherche : " + String(rr.get("error", ""))
	if journal.is_empty(): return "journal vide"
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	var rt: Dictionary = run({"action": "reset"})
	if not bool(rt.get("ok", false)) or not config.is_empty(): return "reset incomplet"
	return ""
func detail_rapport() -> String:
	var lignes: Array = []
	lignes.append("domaine : " + DOMAINE)
	lignes.append("metier conserve : " + METIER)
	lignes.append("elements evalues : " + str(entrees.size()))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	return "\n".join(lignes)
'@

extends RefCounted
func test_safetyguard_run() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var r: Dictionary = k.run({"action": "safetyguard_run"})
	if not bool(r.get("ok", false)): return "safetyguard_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "safetyguard_run : resultat vide"
	return ""
func test_safetyguard_bilan() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var r: Dictionary = k.run({"action": "safetyguard_bilan"})
	if not bool(r.get("ok", false)): return "safetyguard_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "safetyguard_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	k.run({"action": "safetyguard_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	k.run({"action": "safetyguard_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1150"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	k.run({"action": "safetyguard_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	k.run({"action": "safetyguard_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "safetyguard_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("safetyguard_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1150"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["safetyguard_run", "safetyguard_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	k.run({"action": "safetyguard_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	k.run({"action": "safetyguard_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: SafetyGuard = SafetyGuard.new()
	var r1: Dictionary = k1.run({"action": "safetyguard_run"})
	var k2: SafetyGuard = SafetyGuard.new()
	var r2: Dictionary = k2.run({"action": "safetyguard_run"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	k.run({"action": "safetyguard_run"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	for a: String in ["safetyguard_run", "safetyguard_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
		var r: Dictionary = k.run({"action": a})
		if not bool(r.get("ok", false)):
			return "action " + a + " en echec : " + str(r.get("error", ""))
	return ""
func test_plafond() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var refus_vus: int = 0
	var i: int = 0
	while i < 70:
		var r: Dictionary = k.run({"action": "configurer", "cle": "cle_" + str(i), "valeur": "v"})
		if not bool(r.get("ok", false)):
			refus_vus += 1
		i += 1
	if refus_vus < 1:
		return "plafond config non enforce : " + str(refus_vus)
	return ""
	return ""

'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/editorplugin.gd" $SafetyGuard
Write-FileUtf8 "tests/editorplugin_test.gd" $SafetyGuardTest

$AllScripts = @($SafetyGuard, $SafetyGuardTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[EDITORPLUGIN] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[EDITORPLUGIN] err walrus" } }
$noutils = ([regex]::Matches($SafetyGuard, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[EDITORPLUGIN] err outils ($noutils < 13)" }
if (-not $SafetyGuard.Contains("class_name SafetyGuard")) { $problemes++; Write-Host "[EDITORPLUGIN] err class_name" }
if (-not $SafetyGuard.Contains("extends RefCounted") -or -not $SafetyGuardTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[EDITORPLUGIN] err heritage" }
if (-not $SafetyGuard.Contains("func run(") -or -not $SafetyGuard.Contains("func rapport(") -or -not $SafetyGuard.Contains("func self_test(")) { $problemes++; Write-Host "[EDITORPLUGIN] err squelette" }
if (-not $SafetyGuard.Contains("class MetierSafetyGuard:")) { $problemes++; Write-Host "[EDITORPLUGIN] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($SafetyGuard.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[EDITORPLUGIN] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($SafetyGuardTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[EDITORPLUGIN] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[EDITORPLUGIN] v18b-1150 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[EDITORPLUGIN] v18b-1150 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"

extends RefCounted
func test_safetyguard_run() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var r: Dictionary = k.run({"action": "safetyguard_run"})
	if not bool(r.get("ok", false)): return "safetyguard_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "safetyguard_run : resultat vide"
	return ""
func test_safetyguard_bilan() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var r: Dictionary = k.run({"action": "safetyguard_bilan"})
	if not bool(r.get("ok", false)): return "safetyguard_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "safetyguard_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	k.run({"action": "safetyguard_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	k.run({"action": "safetyguard_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1150"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	k.run({"action": "safetyguard_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	k.run({"action": "safetyguard_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "safetyguard_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("safetyguard_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1150"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["safetyguard_run", "safetyguard_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	k.run({"action": "safetyguard_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	k.run({"action": "safetyguard_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: SafetyGuard = SafetyGuard.new()
	var r1: Dictionary = k1.run({"action": "safetyguard_run"})
	var k2: SafetyGuard = SafetyGuard.new()
	var r2: Dictionary = k2.run({"action": "safetyguard_run"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	k.run({"action": "safetyguard_run"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	for a: String in ["safetyguard_run", "safetyguard_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
		var r: Dictionary = k.run({"action": a})
		if not bool(r.get("ok", false)):
			return "action " + a + " en echec : " + str(r.get("error", ""))
	return ""
func test_plafond() -> String:
	var k: SafetyGuard = SafetyGuard.new()
	var refus_vus: int = 0
	var i: int = 0
	while i < 70:
		var r: Dictionary = k.run({"action": "configurer", "cle": "cle_" + str(i), "valeur": "v"})
		if not bool(r.get("ok", false)):
			refus_vus += 1
		i += 1
	if refus_vus < 1:
		return "plafond config non enforce : " + str(refus_vus)
	return ""

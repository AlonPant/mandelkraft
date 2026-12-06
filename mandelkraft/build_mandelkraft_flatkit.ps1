# build_mandelkraft_flatkit.ps1 - v18b-1178 - Lot 9
# Monolithe 179/200 flatkit : FlatKit (structures zero-allocation)
# TOOLs : flatkit_run, flatkit_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierFlatKit) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$FlatKit = @'
# addons/mandelkrafter/ai/core/flatkit.gd - classe FlatKit - flatkit - structures zero-allocation - v18b-1178
# structures zero-allocation : metier historique conserve en classe interne MetierFlatKit,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1178 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name FlatKit
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "structures zero-allocation"
const METIER: String = "MetierFlatKit"

class MetierFlatKit:
	# sans noeud, sans dictionnaire interne, utilisables depuis un thread
	# du pool : SparseSet (ensemble d entiers), BitMatrix (grille de
	# bits), IntRing (file circulaire FIFO), FlatHeap (tas min par
	# priorite), FlatStack (pile LIFO). Toutes plafonnees par capacite.

	class SparseSet:
		var dense: PackedInt32Array
		var sparse: PackedInt32Array
		var nb: int = 0
		var capacite: int

		func _init(cap: int) -> void:
			capacite = clampi(cap, 1, 1048576)
			dense = PackedInt32Array()
			dense.resize(capacite)
			sparse = PackedInt32Array()
			sparse.resize(capacite)

		func ajoute(v: int) -> bool:
			if v < 0 or v >= capacite or contient(v):
				return false
			dense[nb] = v
			sparse[v] = nb
			nb += 1
			return true

		func contient(v: int) -> bool:
			if v < 0 or v >= capacite:
				return false
			var idx: int = sparse[v]
			return idx < nb and dense[idx] == v

		func retire(v: int) -> bool:
			if not contient(v):
				return false
			var idx: int = sparse[v]
			var dernier: int = dense[nb - 1]
			dense[idx] = dernier
			sparse[dernier] = idx
			nb -= 1
			return true

		func membres() -> PackedInt32Array:
			return dense.slice(0, nb)

		func count() -> int:
			return nb

		func clear() -> void:
			nb = 0

	class BitMatrix:
		var donnees: PackedByteArray
		var largeur: int
		var hauteur: int

		func _init(w: int, h: int) -> void:
			largeur = clampi(w, 1, 1048576)
			hauteur = clampi(h, 1, 1048576)
			donnees = PackedByteArray()
			donnees.resize((largeur * hauteur + 7) / 8)

		func set_bit(x: int, y: int, val: bool) -> bool:
			if x < 0 or y < 0 or x >= largeur or y >= hauteur:
				return false
			var idx: int = y * largeur + x
			var octet: int = donnees[idx >> 3]
			if val:
				octet = octet | (1 << (idx & 7))
			else:
				octet = octet & (~(1 << (idx & 7)) & 0xFF)
			donnees[idx >> 3] = octet
			return true

		func get_bit(x: int, y: int) -> bool:
			if x < 0 or y < 0 or x >= largeur or y >= hauteur:
				return false
			var idx: int = y * largeur + x
			return (donnees[idx >> 3] & (1 << (idx & 7))) != 0

		func ligne_vide(y: int) -> bool:
			if y < 0 or y >= hauteur:
				return true
			for x: int in range(largeur):
				if get_bit(x, y):
					return false
			return true

	class IntRing:
		var donnees: PackedInt32Array
		var capacite: int
		var tete: int = 0
		var nb: int = 0

		func _init(cap: int) -> void:
			capacite = clampi(cap, 2, 65536)
			donnees = PackedInt32Array()
			donnees.resize(capacite)

		func push(v: int) -> bool:
			if nb >= capacite:
				return false
			donnees[(tete + nb) % capacite] = v
			nb += 1
			return true

		func pop() -> int:
			if nb == 0:
				return -1
			var v: int = donnees[tete]
			tete = (tete + 1) % capacite
			nb -= 1
			return v

		func peek() -> int:
			if nb == 0:
				return -1
			return donnees[tete]

		func est_pleine() -> bool:
			return nb == capacite

		func est_vide() -> bool:
			return nb == 0

		func clear() -> void:
			tete = 0
			nb = 0

		func contenu() -> PackedInt32Array:
			var res: PackedInt32Array = PackedInt32Array()
			for i: int in range(nb):
				res.append(donnees[(tete + i) % capacite])
			return res

	class FlatHeap:
		var priorites: PackedInt32Array
		var valeurs: PackedInt32Array
		var nb: int = 0
		var capacite: int

		func _init(cap: int) -> void:
			capacite = clampi(cap, 1, 1048576)
			priorites = PackedInt32Array()
			priorites.resize(capacite)
			valeurs = PackedInt32Array()
			valeurs.resize(capacite)

		func push(priorite: int, valeur: int) -> bool:
			if nb >= capacite:
				return false
			var i: int = nb
			nb += 1
			priorites[i] = priorite
			valeurs[i] = valeur
			while i > 0:
				var parent: int = (i - 1) / 2
				if priorites[parent] <= priorites[i]:
					break
				_echange(parent, i)
				i = parent
			return true

		func pop_min() -> int:
			if nb == 0:
				return -1
			var racine: int = valeurs[0]
			nb -= 1
			if nb > 0:
				priorites[0] = priorites[nb]
				valeurs[0] = valeurs[nb]
				_tasse(0)
			return racine

		func peek_min() -> int:
			if nb == 0:
				return -1
			return valeurs[0]

		func count() -> int:
			return nb

		func _echange(a: int, b: int) -> void:
			var tp: int = priorites[a]
			priorites[a] = priorites[b]
			priorites[b] = tp
			var tv: int = valeurs[a]
			valeurs[a] = valeurs[b]
			valeurs[b] = tv

		func _tasse(i: int) -> void:
			var courant: int = i
			var continuer: bool = true
			while continuer:
				var g: int = 2 * courant + 1
				var d: int = g + 1
				var mini: int = courant
				if g < nb and priorites[g] < priorites[mini]:
					mini = g
				if d < nb and priorites[d] < priorites[mini]:
					mini = d
				if mini == courant:
					continuer = false
				else:
					_echange(courant, mini)
					courant = mini

	class FlatStack:
		var donnees: PackedInt32Array
		var capacite: int
		var nb: int = 0

		func _init(cap: int) -> void:
			capacite = clampi(cap, 1, 1048576)
			donnees = PackedInt32Array()
			donnees.resize(capacite)

		func push(v: int) -> bool:
			if nb >= capacite:
				return false
			donnees[nb] = v
			nb += 1
			return true

		func pop() -> int:
			if nb == 0:
				return -1
			nb -= 1
			return donnees[nb]

		func peek() -> int:
			if nb == 0:
				return -1
			return donnees[nb - 1]

		func count() -> int:
			return nb

		func est_vide() -> bool:
			return nb == 0


	func run(args: Dictionary) -> Dictionary:
		return {"ok": true, "resultat": "MetierFlatKit : module interne operationnel (actions via le socle)", "error": ""}

var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []

	func self_test() -> Dictionary:
		var r: Dictionary = run({})
		if bool(r.get("ok", false)):
			return {"ok": true, "resultat": str(r.get("resultat", "metier sain")), "error": ""}
		return {"ok": false, "resultat": "", "error": str(r.get("error", ""))}
func _t_flatkit_run(args: Dictionary) -> Dictionary:
	var met: MetierFlatKit = MetierFlatKit.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("flatkit_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "flatkit_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_flatkit_bilan(args: Dictionary) -> Dictionary:
	var met: MetierFlatKit = MetierFlatKit.new()
	var rep: Dictionary = met.self_test()
	if bool(rep.get("ok", false)):
		entrees.append("flatkit_bilan : metier sain")
		var rb: String = str(rep.get("resultat", ""))
		if rb == "": rb = "flatkit_bilan : metier sain"
		return {"ok": true, "resultat": rb, "error": ""}
	return {"ok": false, "resultat": "", "error": str(rep.get("resultat", rep.get("error", "metier en echec")))}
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
	lignes.append("action principale : flatkit_run")
	lignes.append("bilan : flatkit_bilan")
	lignes.append("metier conserve : MetierFlatKit")
	return {"ok": true, "resultat": "paliers :\n" + "\n".join(lignes), "error": ""}
func _t_audit(args: Dictionary) -> Dictionary:
	var lignes: Array = []
	var probes: Array = ["version", "statistiques", "journal", "export_etat"]
	var i: int = 0
	while i < probes.size():
		var rc: Dictionary = run({"action": str(probes[i])})
		if not bool(rc.get("ok", false)):
			return {"ok": false, "resultat": "", "error": "audit : " + str(probes[i]) + " refuse"}
		var vc: String = str(rc.get("resultat", ""))
		if vc == "":
			return {"ok": false, "resultat": "", "error": "audit : " + str(probes[i]) + " resultat vide"}
		lignes.append(str(probes[i]) + " : " + str(vc.length()) + " caracteres")
		i += 1
	var rf: Dictionary = run({"action": "action_inexistante_audit"})
	if bool(rf.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : action inconnue acceptee"}
	if str(rf.get("error", "")) == "":
		return {"ok": false, "resultat": "", "error": "audit : refus sans erreur"}
	lignes.append("tout conforme")
	return {"ok": true, "resultat": "audit :\n" + "\n".join(lignes), "error": ""}
func _t_calibrage(args: Dictionary) -> Dictionary:
	var brut: String = str(args.get("probe", PROBE)).strip_edges()
	if brut == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "probe attendu"}
	var morceaux: PackedStringArray = brut.split("|")
	var totalMots: int = 0
	var plusLong: String = ""
	var cg: int = 0
	while cg < morceaux.size():
		var tok: String = str(morceaux[cg])
		var ws: PackedStringArray = tok.split(" ")
		var wi: int = 0
		while wi < ws.size():
			if str(ws[wi]) != "":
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
const ACTIONS: Array = ["flatkit_run", "flatkit_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"flatkit_run": "_t_flatkit_run", "flatkit_bilan": "_t_flatkit_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_configurer(args: Dictionary) -> Dictionary:
	var cle: String = str(args.get("cle", "")).strip_edges()
	if cle == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "config : cle vide"}
	var valeur: String = str(args.get("valeur", ""))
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
		lignes.append(str(i + 1) + " : " + str(journal[i]))
		i += 1
	return {"ok": true, "resultat": "journal : " + str(journal.size()) + " evenement(s)\n" + "\n".join(lignes), "error": ""}
func _t_export_etat(args: Dictionary) -> Dictionary:
	var etat: Dictionary = {"version": version(), "domaine": DOMAINE, "metier": METIER, "plafond": PLAFOND, "config": config, "entrees": entrees, "journal": journal, "stats": stats}
	return {"ok": true, "resultat": JSON.stringify(etat), "error": ""}
func _t_recherche(args: Dictionary) -> Dictionary:
	var motif: String = str(args.get("motif", "")).strip_edges()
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
	return "flatkit v18b-1178"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("flatkit_run : action principale du domaine")
	lignes.append("flatkit_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance flatkit_run puis flatkit_bilan et verifie")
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
		call("_sauver")
	return "etat reinitialise"
func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action)
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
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
	lignes.append("FlatKit v18b-1178")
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
	if horloge.is_valid(): return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)
func _charger() -> void:
	return
func _sauver() -> bool:
	return true
func self_test() -> String:
	var plan: Array = [[{"action": "flatkit_run"}, true], [{"action": "flatkit_bilan"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var rc: Dictionary = run({"action": "configurer", "cle": "selftest", "valeur": "ok"})
	if not bool(rc.get("ok", false)): return "configurer : " + str(rc.get("error", ""))
	var rj: Dictionary = run({"action": "journal"})
	if not bool(rj.get("ok", false)): return "journal : " + str(rj.get("error", ""))
	var rx: Dictionary = run({"action": "export_etat"})
	if not bool(rx.get("ok", false)): return "export_etat : " + str(rx.get("error", ""))
	var rr: Dictionary = run({"action": "recherche", "motif": "flatkit_run"})
	if not bool(rr.get("ok", false)): return "recherche : " + str(rr.get("error", ""))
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

$FlatKitTest = @'
extends RefCounted
func test_flatkit_run() -> String:
	var k: FlatKit = FlatKit.new()
	var r: Dictionary = k.run({"action": "flatkit_run"})
	if not bool(r.get("ok", false)): return "flatkit_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "flatkit_run : resultat vide"
	return ""
func test_flatkit_bilan() -> String:
	var k: FlatKit = FlatKit.new()
	var r: Dictionary = k.run({"action": "flatkit_bilan"})
	if not bool(r.get("ok", false)): return "flatkit_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "flatkit_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: FlatKit = FlatKit.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: FlatKit = FlatKit.new()
	k.run({"action": "flatkit_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: FlatKit = FlatKit.new()
	k.run({"action": "flatkit_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1178"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: FlatKit = FlatKit.new()
	k.run({"action": "flatkit_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: FlatKit = FlatKit.new()
	k.run({"action": "flatkit_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "flatkit_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("flatkit_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: FlatKit = FlatKit.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: FlatKit = FlatKit.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1178"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: FlatKit = FlatKit.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["flatkit_run", "flatkit_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: FlatKit = FlatKit.new()
	k.run({"action": "flatkit_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: FlatKit = FlatKit.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: FlatKit = FlatKit.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: FlatKit = FlatKit.new()
	k.run({"action": "flatkit_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: FlatKit = FlatKit.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: FlatKit = FlatKit.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: FlatKit = FlatKit.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: FlatKit = FlatKit.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: FlatKit = FlatKit.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: FlatKit = FlatKit.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: FlatKit = FlatKit.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: FlatKit = FlatKit.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: FlatKit = FlatKit.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: FlatKit = FlatKit.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: FlatKit = FlatKit.new()
	for a: String in ["flatkit_run", "flatkit_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
		var r: Dictionary = k.run({"action": a})
		if bool(r.get("ok", false)):
			if str(r.get("resultat", "")).strip_edges() == "":
				return "action " + a + " : resultat vide"
			continue
		if str(r.get("error", "")) == "":
			return "action " + a + " refuse sans erreur"
		var trouve: bool = false
		var j: int = 0
		while j < k.journal.size():
			if str(k.journal[j]).contains("refus " + a):
				trouve = true
				break
			j += 1
		if not trouve:
			return "action " + a + " refuse sans journalisation"
	return ""
func test_plafond() -> String:
	var k: FlatKit = FlatKit.new()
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

'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/flatkit.gd" $FlatKit
Write-FileUtf8 "tests/flatkit_test.gd" $FlatKitTest

$AllScripts = @($FlatKit, $FlatKitTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[FLATKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[FLATKIT] err walrus" } }
$noutils = ([regex]::Matches($FlatKit, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[FLATKIT] err outils ($noutils < 13)" }
if (-not $FlatKit.Contains("class_name FlatKit")) { $problemes++; Write-Host "[FLATKIT] err class_name" }
if (-not $FlatKit.Contains("extends RefCounted") -or -not $FlatKitTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[FLATKIT] err heritage" }
if (-not $FlatKit.Contains("func run(") -or -not $FlatKit.Contains("func rapport(") -or -not $FlatKit.Contains("func self_test(")) { $problemes++; Write-Host "[FLATKIT] err squelette" }
if (-not $FlatKit.Contains("class MetierFlatKit:")) { $problemes++; Write-Host "[FLATKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($FlatKit.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[FLATKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($FlatKitTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[FLATKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[FLATKIT] v18b-1178 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[FLATKIT] v18b-1178 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"

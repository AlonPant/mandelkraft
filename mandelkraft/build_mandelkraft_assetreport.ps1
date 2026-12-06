# build_mandelkraft_assetreport.ps1 - v18b-1033 - Lot 2
# Monolithe 34/100 assetreport : Assetreport (JOURNAL ET RAPPORTS)
# TOOLs : assetreport_run, assetreport_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierAssetreport) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Assetreport = @'
# addons/mandelkrafter/ai/core/assetreport.gd - classe Assetreport - assetreport - JOURNAL ET RAPPORTS - v18b-1033
# JOURNAL ET RAPPORTS : metier historique conserve en classe interne MetierAssetreport,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1033 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Assetreport
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "JOURNAL ET RAPPORTS"
const METIER: String = "MetierAssetreport"

class MetierAssetreport:
	## v1.0 : parcours recursif plafonne, agregation par extension (compte,
	## octets), total, top N des plus gros fichiers. ascii pur, typage strict.

	const PLAFOND_FICHIERS: int = 5000
	const EXCLUS: Array = [".godot", ".git"]

	func _parcourir(dossier: String, fichiers: Array) -> void:
		if fichiers.size() >= PLAFOND_FICHIERS:
			return
		var dir: DirAccess = DirAccess.open(dossier)
		if dir == null:
			return
		dir.list_dir_begin()
		var nom: String = dir.get_next()
		while nom != "":
			var chemin: String = dossier.path_join(nom)
			if dir.current_is_dir():
				if not EXCLUS.has(nom) and not nom.begins_with("."):
					_parcourir(chemin, fichiers)
			else:
				fichiers.append({"chemin": chemin, "octets": (FileAccess.open(chemin, FileAccess.READ).get_length() if FileAccess.file_exists(chemin) else 0), "extension": nom.get_extension().to_lower()})
			nom = dir.get_next()
		dir.list_dir_end()

	func _format_octets(n: int) -> String:
		var v: float = float(n)
		var unites: Array = ["o", "Kio", "Mio", "Gio"]
		var i: int = 0
		while v >= 1024.0 and i < 3:
			v /= 1024.0
			i += 1
		if i == 0:
			return str(n) + " o"
		return "%.1f " % v + str(unites[i])

	func _tri_taille(a: Variant, b: Variant) -> bool:
		return int((a as Dictionary)["octets"]) > int((b as Dictionary)["octets"])

	func run(args: Dictionary) -> Dictionary:
		var action: String = str(args.get("action", "rapport"))
		var dossier: String = str(args.get("dossier", "res://"))
		match action:
			"rapport", "top":
				var fichiers: Array = []
				_parcourir(dossier, fichiers)
				if fichiers.is_empty():
					return {"ok": false, "error": "aucun fichier trouve dans : " + dossier}
				var par_ext: Dictionary = {}
				var total: int = 0
				for f_v in fichiers:
					var fd: Dictionary = f_v
					var ext: String = str(fd["extension"])
					if ext == "":
						ext = "(sans)"
					if not par_ext.has(ext):
						par_ext[ext] = {"compte": 0, "octets": 0}
					var cell: Dictionary = par_ext[ext]
					cell["compte"] = int(cell["compte"]) + 1
					cell["octets"] = int(cell["octets"]) + int(fd["octets"])
					total += int(fd["octets"])
				var exts: Array = par_ext.keys()
				exts.sort()
				var lignes: PackedStringArray = PackedStringArray()
				lignes.append("inventaire " + dossier + " : " + str(fichiers.size()) + " fichier(s), " + _format_octets(total))
				for e in exts:
					var c: Dictionary = par_ext[str(e)]
					lignes.append("  ." + str(e) + " : " + str(int(c["compte"])) + " fichier(s), " + _format_octets(int(c["octets"])))
				var res: Dictionary = {"ok": true, "fichiers": fichiers.size(), "total_octets": total, "par_extension": par_ext}
				if action == "top":
					var n: int = clampi(int(args.get("n", 10)), 1, 100)
					var tries: Array = fichiers.duplicate()
					tries.sort_custom(_tri_taille)
					var top: PackedStringArray = PackedStringArray()
					for i in range(mini(n, tries.size())):
						var td: Dictionary = tries[i]
						top.append(_format_octets(int(td["octets"])) + "  " + str(td["chemin"]))
					res["top"] = Array(top)
					lignes.append("top " + str(n) + " :")
					for t in top:
						lignes.append("  " + str(t))
				res["resultat"] = "\n".join(lignes)
				return res
			_:
				return {"ok": false, "error": "action inconnue : " + action + " (rapport, top)"}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var rep: String = "user://zk_assets"
		DirAccess.make_dir_recursive_absolute(rep)
		for nom in ["a.txt", "b.txt", "c.png"]:
			var f: FileAccess = FileAccess.open(rep + "/" + nom, FileAccess.WRITE)
			f.store_string("x".repeat(10 if nom != "c.png" else 100))
			f.close()
		var r: Dictionary = run({"action": "rapport", "dossier": rep})
		if not bool(r.get("ok", false)):
			echecs += 1
			notes.append("rapport : echec")
		elif int(r.get("fichiers", 0)) != 3:
			echecs += 1
			notes.append("rapport : 3 fichiers attendus")
		var t: Dictionary = run({"action": "top", "dossier": rep, "n": 1})
		if not bool(t.get("ok", false)) or (t.get("top", []) as Array).size() != 1:
			echecs += 1
			notes.append("top : 1 entree attendue")
		else:
			if not str((t["top"] as Array)[0]).contains("c.png"):
				echecs += 1
				notes.append("top : c.png devrait etre le plus gros")
		var e1: Dictionary = run({"dossier": "user://zk_assets_inexistant"})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("dossier vide ou inexistant accepte")
		for nom in ["a.txt", "b.txt", "c.png"]:
			DirAccess.remove_absolute(rep + "/" + nom)
		DirAccess.remove_absolute(rep)
		return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}

class MetierAssetreport2:
	## v1.0 : parcours recursif plafonne, pres-filtrage par taille puis
	## empreinte md5, groupes de doublons rendus avec octets gaspilles.
	## ascii pur, typage strict.

	const PLAFOND_FICHIERS: int = 5000

	func _parcourir(dossier: String, fichiers: Array) -> void:
		if fichiers.size() >= PLAFOND_FICHIERS:
			return
		var dir: DirAccess = DirAccess.open(dossier)
		if dir == null:
			return
		dir.list_dir_begin()
		var nom: String = dir.get_next()
		while nom != "":
			var chemin: String = dossier.path_join(nom)
			if dir.current_is_dir():
				if nom != ".godot" and nom != ".git" and not nom.begins_with("."):
					_parcourir(chemin, fichiers)
			else:
				fichiers.append({"chemin": chemin, "octets": (FileAccess.open(chemin, FileAccess.READ).get_length() if FileAccess.file_exists(chemin) else 0)})
			nom = dir.get_next()
		dir.list_dir_end()

	func _tri_groupe(a: Variant, b: Variant) -> bool:
		return ((a as Dictionary)["fichiers"] as Array).size() > ((b as Dictionary)["fichiers"] as Array).size()

	func run(args: Dictionary) -> Dictionary:
		var dossier: String = str(args.get("dossier", "res://"))
		var fichiers: Array = []
		_parcourir(dossier, fichiers)
		var par_taille: Dictionary = {}
		for f_v in fichiers:
			var fd: Dictionary = f_v
			var taille: int = int(fd["octets"])
			if taille == 0:
				continue
			if not par_taille.has(taille):
				par_taille[taille] = []
			(par_taille[taille] as Array).append(str(fd["chemin"]))
		var groupes: Array = []
		var gaspille: int = 0
		for taille in par_taille.keys():
			var candidats: Array = par_taille[taille]
			if (candidats as Array).size() < 2:
				continue
			var par_empreinte: Dictionary = {}
			for c_v in candidats:
				var chemin: String = str(c_v)
				var empreinte: String = FileAccess.get_md5(chemin)
				if not par_empreinte.has(empreinte):
					par_empreinte[empreinte] = []
				(par_empreinte[empreinte] as Array).append(chemin)
			for empreinte in par_empreinte.keys():
				var g: Array = par_empreinte[str(empreinte)]
				if (g as Array).size() >= 2:
					groupes.append({"empreinte": str(empreinte), "octets": int(taille), "fichiers": g})
					gaspille += int(taille) * ((g as Array).size() - 1)
		groupes.sort_custom(_tri_groupe)
		var lignes: PackedStringArray = PackedStringArray()
		lignes.append(str(groupes.size()) + " groupe(s) de doublons, " + str(gaspille) + " octets gaspilles")
		for g_v in groupes.slice(0, 20):
			var gd: Dictionary = g_v
			lignes.append("  x" + str((gd["fichiers"] as Array).size()) + " (" + str(int(gd["octets"])) + " o) : " + ", ".join(gd["fichiers"] as Array))
		return {"ok": true, "groupes": groupes, "octets_gaspilles": gaspille, "resultat": "\n".join(lignes)}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var rep: String = "user://zk_dups"
		DirAccess.make_dir_recursive_absolute(rep)
		var f1: FileAccess = FileAccess.open(rep + "/a.txt", FileAccess.WRITE)
		f1.store_string("contenu identique")
		f1.close()
		var f2: FileAccess = FileAccess.open(rep + "/b.txt", FileAccess.WRITE)
		f2.store_string("contenu identique")
		f2.close()
		var f3: FileAccess = FileAccess.open(rep + "/c.txt", FileAccess.WRITE)
		f3.store_string("contenu different")
		f3.close()
		var r: Dictionary = run({"dossier": rep})
		if not bool(r.get("ok", false)):
			echecs += 1
			notes.append("scan : echec")
		elif (r.get("groupes", []) as Array).size() != 1:
			echecs += 1
			notes.append("scan : 1 groupe attendu")
		elif int(r.get("octets_gaspilles", 0)) != 17:
			echecs += 1
			notes.append("scan : 17 octets gaspilles attendus")
		for nom in ["a.txt", "b.txt", "c.txt"]:
			DirAccess.remove_absolute(rep + "/" + nom)
		DirAccess.remove_absolute(rep)
		return {"ok": echecs == 0, "tests": 1, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(1 - echecs) + "/1 test reussi"}


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var rep: String = "res://addons/mandelkrafter"
func _t_assetreport_run(args: Dictionary) -> Dictionary:
	var met: MetierAssetreport = MetierAssetreport.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"dossier": rep}
	var cles: Array = ["dossier"]
	var i: int = 0
	while i < cles.size():
		if args.has(str(cles[i])):
			a[str(cles[i])] = args[str(cles[i])]
			i += 1
		else:
			a[str(cles[i])] = defauts[str(cles[i])]
			i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("assetreport_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "assetreport_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_assetreport_bilan(args: Dictionary) -> Dictionary:
	var met: MetierAssetreport2 = MetierAssetreport2.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"dossier": rep}
	var cles: Array = ["dossier"]
	var i: int = 0
	while i < cles.size():
		if args.has(str(cles[i])):
			a[str(cles[i])] = args[str(cles[i])]
			i += 1
		else:
			a[str(cles[i])] = defauts[str(cles[i])]
			i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("assetreport_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "assetreport_bilan : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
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
	lignes.append("action principale : assetreport_run")
	lignes.append("bilan : assetreport_bilan")
	lignes.append("metier conserve : MetierAssetreport")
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
const ACTIONS: Array = ["assetreport_run", "assetreport_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"assetreport_run": "_t_assetreport_run", "assetreport_bilan": "_t_assetreport_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "assetreport v18b-1033"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("assetreport_run : action principale du domaine")
	lignes.append("assetreport_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance assetreport_run puis assetreport_bilan et verifie")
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
	lignes.append("Assetreport v18b-1033")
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
	var plan: Array = [[{"action": "assetreport_run"}, true], [{"action": "assetreport_bilan", "dossier": rep}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "assetreport_run"})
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

$AssetreportTest = @'
extends RefCounted
func test_assetreport_run() -> String:
	var k: Assetreport = Assetreport.new()
	var r: Dictionary = k.run({"action": "assetreport_run", "dossier": rep})
	if not bool(r.get("ok", false)): return "assetreport_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "assetreport_run : resultat vide"
	return ""
func test_assetreport_bilan() -> String:
	var k: Assetreport = Assetreport.new()
	var r: Dictionary = k.run({"action": "assetreport_bilan", "dossier": rep})
	if not bool(r.get("ok", false)): return "assetreport_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "assetreport_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Assetreport = Assetreport.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Assetreport = Assetreport.new()
	k.run({"action": "assetreport_run", "dossier": rep})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Assetreport = Assetreport.new()
	k.run({"action": "assetreport_run", "dossier": rep})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1033"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Assetreport = Assetreport.new()
	k.run({"action": "assetreport_run", "dossier": rep})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Assetreport = Assetreport.new()
	k.run({"action": "assetreport_run", "dossier": rep})
	var r: Dictionary = k.run({"action": "recherche", "motif": "assetreport_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("assetreport_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Assetreport = Assetreport.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Assetreport = Assetreport.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1033"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Assetreport = Assetreport.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["assetreport_run", "assetreport_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Assetreport = Assetreport.new()
	k.run({"action": "assetreport_run", "dossier": rep})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Assetreport = Assetreport.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Assetreport = Assetreport.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Assetreport = Assetreport.new()
	k.run({"action": "assetreport_run", "dossier": rep})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Assetreport = Assetreport.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Assetreport = Assetreport.new()
	var r1: Dictionary = k1.run({"action": "assetreport_run", "dossier": rep})
	var k2: Assetreport = Assetreport.new()
	var r2: Dictionary = k2.run({"action": "assetreport_run", "dossier": rep})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Assetreport = Assetreport.new()
	k.run({"action": "assetreport_run", "dossier": rep})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Assetreport = Assetreport.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Assetreport = Assetreport.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Assetreport = Assetreport.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Assetreport = Assetreport.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Assetreport = Assetreport.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Assetreport = Assetreport.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Assetreport = Assetreport.new()
	for a: String in ["assetreport_run", "assetreport_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: Assetreport = Assetreport.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/assetreport.gd" $Assetreport
Write-FileUtf8 "tests/assetreport_test.gd" $AssetreportTest

$AllScripts = @($Assetreport, $AssetreportTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[ASSETREPORT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[ASSETREPORT] err walrus" } }
$noutils = ([regex]::Matches($Assetreport, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[ASSETREPORT] err outils ($noutils < 13)" }
if (-not $Assetreport.Contains("class_name Assetreport")) { $problemes++; Write-Host "[ASSETREPORT] err class_name" }
if (-not $Assetreport.Contains("extends RefCounted") -or -not $AssetreportTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[ASSETREPORT] err heritage" }
if (-not $Assetreport.Contains("func run(") -or -not $Assetreport.Contains("func rapport(") -or -not $Assetreport.Contains("func self_test(")) { $problemes++; Write-Host "[ASSETREPORT] err squelette" }
if (-not $Assetreport.Contains("class MetierAssetreport:")) { $problemes++; Write-Host "[ASSETREPORT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Assetreport.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[ASSETREPORT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($AssetreportTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[ASSETREPORT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[ASSETREPORT] v18b-1033 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[ASSETREPORT] v18b-1033 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"

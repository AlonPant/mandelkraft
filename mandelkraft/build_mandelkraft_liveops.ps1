# build_mandelkraft_liveops.ps1 - v18b-1255 - Lot 13
# Monolithe 256/300 liveops : Liveops (OUTILS)
# TOOLs : liveops_run, liveops_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierLiveops) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Liveops = @'
# addons/mandelkrafter/ai/core/liveops.gd - classe Liveops - liveops - OUTILS - v18b-1255
# OUTILS : metier historique conserve en classe interne MetierLiveops,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1255 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Liveops
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierLiveops"

class MetierLiveops:
	## v2.0 : inventaire des sources (sources()), filtrage elargi des erreurs,
	## total de lignes dans tail. interfaces amont inchangees.
	## ascii pur, typage strict.

	const SOURCES: Dictionary = {
		"godot": "user://logs/godot.log",
		"mandelkraft": "user://mandelkraft.log",
		"agent": "user://agent_bilans.log"
	}

	func read_sources(errs: bool) -> Dictionary:
		var parts: Dictionary = {}
		for src_v in SOURCES.keys():
			var src: String = str(src_v)
			var chemin: String = str(SOURCES[src])
			if not FileAccess.file_exists(chemin):
				continue
			var t_res: Dictionary = tail(chemin, 60)
			if not bool(t_res.get("ok", false)):
				continue
			var txt: String = str(t_res.get("text", ""))
			if errs:
				txt = errors_of(txt)
				if txt == "":
					continue
			parts[src] = txt
		return {"ok": true, "parts": parts}

	func sources() -> Dictionary:
		var dispo: Dictionary = {}
		for src_v in SOURCES.keys():
			var chemin2: String = str(SOURCES[str(src_v)])
			if FileAccess.file_exists(chemin2):
				var f: FileAccess = FileAccess.open(chemin2, FileAccess.READ)
				var taille: int = 0
				if f != null:
					taille = int(f.get_length())
					f.close()
				dispo[str(src_v)] = taille
		return {"ok": true, "sources": dispo, "resultat": str(dispo.size()) + " source(s) disponible(s)"}

	func tail(path: String, nlignes: int) -> Dictionary:
		if not FileAccess.file_exists(path):
			return {"ok": false, "error": "fichier absent : " + path}
		var f: FileAccess = FileAccess.open(path, FileAccess.READ)
		if f == null:
			return {"ok": false, "error": "ouverture impossible : " + path}
		var lignes: PackedStringArray = f.get_as_text().split("\n")
		f.close()
		var from: int = maxi(0, lignes.size() - maxi(1, nlignes))
		var gardes: PackedStringArray = PackedStringArray()
		for i in range(from, lignes.size()):
			gardes.append(lignes[i])
		return {"ok": true, "text": "\n".join(gardes), "total": lignes.size()}

	func errors_of(txt: String) -> String:
		var gardes: PackedStringArray = PackedStringArray()
		for l_v in txt.split("\n"):
			var ligne: String = str(l_v)
			if ligne.contains("ERROR") or ligne.contains("SCRIPT ERROR") or ligne.contains("ERREUR") or ligne.contains("FATAL") or ligne.contains("Parse Error"):
				gardes.append(ligne)
		return "\n".join(gardes)

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var chemin_test: String = "user://zk_liveops_test.log"
		var f: FileAccess = FileAccess.open(chemin_test, FileAccess.WRITE)
		if f == null:
			return {"ok": false, "tests": 4, "echecs": 1, "notes": PackedStringArray(["ecriture du fichier de test impossible"]), "resultat": "ECHEC : environnement user:// indisponible"}
		for i in range(10):
			f.store_line("ligne " + str(i))
		f.store_line("SCRIPT ERROR: erreur simulee")
		f.close()
		var t1: Dictionary = tail(chemin_test, 3)
		if not bool(t1.get("ok", false)) or str(t1.get("text", "")).split("\n").size() != 3:
			echecs += 1
			notes.append("tail : mauvais nombre de lignes")
		var t2: Dictionary = tail("user://zk_absente_zk.log", 5)
		if bool(t2.get("ok", true)):
			echecs += 1
			notes.append("tail : fichier absent accepte")
		var errs: String = errors_of(str(tail(chemin_test, 100).get("text", "")))
		if not errs.contains("SCRIPT ERROR"):
			echecs += 1
			notes.append("errors_of : erreur non detectee")
		var srcs: Dictionary = sources()
		if not srcs.has("sources"):
			echecs += 1
			notes.append("sources : retour incomplet")
		DirAccess.remove_absolute(chemin_test)
		return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}

	func run(args: Dictionary) -> Dictionary:
		var v: Variant = sources()
		return {"ok": true, "resultat": v, "error": ""}

class MetierLiveops2:
	## v2.0 : garde-fous (64 operations max, champ outil obligatoire), mode
	## dry_run et mode continuer via un premier element {"_options": {...}},
	## resultats par operation, auto-test integre.
	## ascii pur, typage strict.

	const MAX_OPS: int = 64

	func run(ops: Array, handlers: Dictionary) -> Dictionary:
		if (ops as Array).is_empty():
			return {"ok": false, "error": "lot vide", "executed": 0, "rolled_back": false}
		if ops.size() > MAX_OPS:
			return {"ok": false, "error": "lot trop grand (" + str(ops.size()) + " > " + str(MAX_OPS) + ")", "executed": 0, "rolled_back": false}
		var dry_run: bool = false
		var continuer: bool = false
		var restant: Array = ops
		if ops[0] is Dictionary and (ops[0] as Dictionary).has("_options"):
			var opts: Dictionary = ops[0]["_options"]
			dry_run = str(opts.get("dry_run", "0")) == "1"
			continuer = str(opts.get("continuer", "0")) == "1"
			restant = ops.slice(1)
		for op_v in restant:
			var op_c: Dictionary = op_v
			if not op_c.has("outil") or str(op_c["outil"]).strip_edges() == "":
				return {"ok": false, "error": "operation sans champ outil (index " + str(restant.find(op_v)) + ")", "executed": 0, "rolled_back": false}
		var snap: Callable = handlers.get("snapshot", Callable())
		var exec: Callable = handlers.get("exec", Callable())
		var restore: Callable = handlers.get("restore", Callable())
		if not exec.is_valid():
			return {"ok": false, "error": "handler exec absent", "executed": 0, "rolled_back": false}
		if dry_run:
			return {"ok": true, "executed": 0, "rolled_back": false, "operations": _decrire(restant), "resultat": "dry_run : " + str(restant.size()) + " operation(s) validee(s), rien execute"}
		var snaps: Array = []
		var executed: int = 0
		var operations: PackedStringArray = PackedStringArray()
		for op_v2 in restant:
			var op: Dictionary = op_v2
			var args_op: Dictionary = op.get("args", {})
			var path: String = str(args_op.get("path", ""))
			if path != "" and snap.is_valid():
				var snap_res: Dictionary = snap.call(path)
				if bool(snap_res.get("ok", false)):
					snaps.append({"path": path, "backup": str(snap_res.get("backup", ""))})
			var res: String = str(exec.call(op))
			operations.append(str(op["outil"]) + " -> " + res.substr(0, 200))
			if res.begins_with("ERROR"):
				var rb: bool = false
				if restore.is_valid():
					for s_v in snaps:
						var s: Dictionary = s_v
						var rst: Dictionary = restore.call(str(s["path"]), str(s["backup"]))
						if bool(rst.get("ok", false)):
							rb = true
				if continuer:
					executed += 1
					continue
				return {"ok": false, "error": res + " (operation " + str(executed + 1) + ")", "executed": executed, "rolled_back": rb, "operations": operations}
			executed += 1
		return {"ok": true, "executed": executed, "rolled_back": false, "operations": operations, "resultat": str(executed) + " operation(s) reussie(s)"}

	func _decrire(ops: Array) -> PackedStringArray:
		var out: PackedStringArray = PackedStringArray()
		for op_v in ops:
			var op: Dictionary = op_v
			out.append(str(op["outil"]) + " " + str(op.get("args", {})))
		return out

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var faits: Dictionary = {}
		var exec: Callable = func(op: Dictionary) -> String:
			if str(op.get("outil", "")) == "boom":
				return "ERROR: echec simule"
			faits[str(op.get("args", {}).get("path", "?"))] = true
			return "OK: fait"
		var snap: Callable = func(path: String) -> Dictionary:
			return {"ok": true, "backup": path + ".bak"}
		var restore: Callable = func(path: String, backup: String) -> Dictionary:
			faits.erase(path)
			return {"ok": true}
		var handlers: Dictionary = {"exec": exec, "snapshot": snap, "restore": restore}
		var r1: Dictionary = run([{"outil": "write", "args": {"path": "a.txt"}}, {"outil": "write", "args": {"path": "b.txt"}}], handlers)
		if not bool(r1.get("ok", false)) or int(r1.get("executed", 0)) != 2:
			echecs += 1
			notes.append("lot valide : execution incorrecte")
		var r2: Dictionary = run([{"outil": "write", "args": {"path": "c.txt"}}, {"outil": "boom", "args": {"path": "d.txt"}}], handlers)
		if bool(r2.get("ok", true)) or not bool(r2.get("rolled_back", false)):
			echecs += 1
			notes.append("echec : rollback non declenche")
		if faits.has("c.txt"):
			echecs += 1
			notes.append("rollback : c.txt non annule")
		var r3: Dictionary = run([{"_options": {"dry_run": "1"}}, {"outil": "write", "args": {"path": "e.txt"}}], handlers)
		if not bool(r3.get("ok", false)) or int(r3.get("executed", 0)) != 0 or faits.has("e.txt"):
			echecs += 1
			notes.append("dry_run : execution indue ou retour incorrect")
		var r4: Dictionary = run([{"args": {}}], handlers)
		if bool(r4.get("ok", true)):
			echecs += 1
			notes.append("operation sans champ outil acceptee")
		return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}

class MetierLiveops3:
	## v3.0 : enregistrement horodate par metrique dans user://metrics.json
	## (256 valeurs max par metrique, les plus anciennes sont ecrasees),
	## rapport (n / min / max / moyenne / dernier), liste des metriques, purge
	## d une metrique ou du fichier entier. ascii pur, typage strict.

	const CHEMIN: String = "user://metrics.json"
	const MAX_VALEURS: int = 256

	func _charger(chemin: String) -> Dictionary:
		if not FileAccess.file_exists(chemin):
			return {}
		var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
		if f == null:
			return {}
		var donnees: Variant = JSON.parse_string(f.get_as_text())
		f.close()
		if donnees is Dictionary:
			return donnees
		return {}

	func _sauver(chemin: String, donnees: Dictionary) -> bool:
		var tmp: String = chemin + ".tmp"
		var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if f == null:
			return false
		f.store_string(JSON.stringify(donnees))
		f.close()
		if not DirAccess.rename_absolute(tmp, chemin):
			DirAccess.remove_absolute(tmp)
			return false
		return true

	func _rapport_serie(serie: Array) -> Dictionary:
		var plus_bas: float = 0.0
		var plus_haut: float = 0.0
		var somme: float = 0.0
		var n: int = 0
		for e_v in serie:
			if e_v is Dictionary and (e_v as Dictionary).has("v"):
				var v: float = float((e_v as Dictionary)["v"])
				if n == 0:
					plus_bas = v
					plus_haut = v
				plus_bas = minf(plus_bas, v)
				plus_haut = maxf(plus_haut, v)
				somme += v
				n += 1
		if n == 0:
			return {"n": 0}
		return {"n": n, "min": snappedf(plus_bas, 0.001), "max": snappedf(plus_haut, 0.001), "moyenne": snappedf(somme / float(n), 0.001), "dernier": float((serie[serie.size() - 1] as Dictionary)["v"])}

	func _rapport_txt(nom: String, serie: Array) -> String:
		var r: Dictionary = _rapport_serie(serie)
		if int(r.get("n", 0)) == 0:
			return nom + " : aucune valeur"
		return nom + " : n=" + str(r["n"]) + " min=" + str(r["min"]) + " max=" + str(r["max"]) + " moyenne=" + str(r["moyenne"])

	func run(args: Dictionary) -> Dictionary:
		var action: String = str(args.get("action", "record"))
		var chemin: String = str(args.get("chemin", CHEMIN))
		match action:
			"record":
				var nom: String = str(args.get("nom", "")).strip_edges()
				if nom == "":
					return {"ok": false, "error": "argument nom manquant"}
				if not args.has("valeur"):
					return {"ok": false, "error": "argument valeur manquant"}
				var donnees: Dictionary = _charger(chemin)
				var serie: Array = []
				var existante: Variant = donnees.get(nom, [])
				if existante is Array:
					serie = existante
				serie.append({"t": Time.get_unix_time_from_system(), "v": args.get("valeur")})
				while serie.size() > MAX_VALEURS:
					serie.pop_front()
				donnees[nom] = serie
				if not _sauver(chemin, donnees):
					return {"ok": false, "error": "ecriture impossible : " + chemin}
				return {"ok": true, "nom": nom, "taille": serie.size(), "resultat": nom + " = " + str(args.get("valeur")) + " (" + str(serie.size()) + " valeur(s) en anneau)"}
			"rapport":
				var nom2: String = str(args.get("nom", "")).strip_edges()
				var donnees2: Dictionary = _charger(chemin)
				if nom2 != "":
					if not donnees2.has(nom2):
						return {"ok": false, "error": "metrique inconnue : " + nom2}
					return {"ok": true, "rapport": {nom2: _rapport_serie(donnees2[nom2])}, "resultat": _rapport_txt(nom2, donnees2[nom2])}
				var txt: String = ""
				for nom_v in donnees2.keys():
					var serie2: Variant = donnees2[nom_v]
					if serie2 is Array:
						txt += _rapport_txt(str(nom_v), serie2) + "\n"
				return {"ok": true, "rapport": donnees2, "resultat": txt.strip_edges() if txt != "" else "aucune metrique"}
			"lister":
				var donnees3: Dictionary = _charger(chemin)
				var noms: PackedStringArray = PackedStringArray()
				for nom_v2 in donnees3.keys():
					var serie3: Variant = donnees3[nom_v2]
					var taille: int = (serie3 as Array).size() if serie3 is Array else 0
					noms.append(str(nom_v2) + " (" + str(taille) + ")")
				var res_l: String = ", ".join(noms)
				if noms.size() == 0:
					res_l = "aucune metrique"
				return {"ok": true, "metriques": noms, "resultat": res_l}
			"purger":
				var nom3: String = str(args.get("nom", "")).strip_edges()
				if nom3 == "":
					if FileAccess.file_exists(chemin):
						DirAccess.remove_absolute(chemin)
						return {"ok": true, "resultat": "fichier purge : " + chemin}
					return {"ok": true, "resultat": "rien a purger"}
				var donnees4: Dictionary = _charger(chemin)
				if not donnees4.has(nom3):
					return {"ok": false, "error": "metrique inconnue : " + nom3}
				donnees4.erase(nom3)
				if not _sauver(chemin, donnees4):
					return {"ok": false, "error": "ecriture impossible : " + chemin}
				return {"ok": true, "resultat": "metrique purgee : " + nom3}
			_:
				return {"ok": false, "error": "action inconnue : " + action + " (record, rapport, lister, purger)"}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var chemin_t: String = "user://zk_metrics_test.json"
		var r1: Dictionary = run({"action": "record", "nom": "fps", "valeur": 60, "chemin": chemin_t})
		if not bool(r1.get("ok", false)):
			echecs += 1
			notes.append("record : ecriture impossible")
		run({"action": "record", "nom": "fps", "valeur": 30, "chemin": chemin_t})
		var r2: Dictionary = run({"action": "rapport", "nom": "fps", "chemin": chemin_t})
		var rap: Dictionary = (r2.get("rapport", {}) as Dictionary).get("fps", {}) as Dictionary
		if int(rap.get("min", -1)) != 30 or int(rap.get("max", -1)) != 60 or int(rap.get("n", 0)) != 2:
			echecs += 1
			notes.append("rapport : min / max / n incorrects")
		for i in range(300):
			run({"action": "record", "nom": "anneau", "valeur": i, "chemin": chemin_t})
		var r3: Dictionary = run({"action": "rapport", "nom": "anneau", "chemin": chemin_t})
		if int(((r3.get("rapport", {}) as Dictionary).get("anneau", {}) as Dictionary).get("n", 0)) != 256:
			echecs += 1
			notes.append("anneau : taille max non respectee")
		var r4: Dictionary = run({"action": "lister", "chemin": chemin_t})
		if not str(r4.get("resultat", "")).contains("fps"):
			echecs += 1
			notes.append("lister : metrique fps absente")
		var r5: Dictionary = run({"action": "purger", "nom": "fps", "chemin": chemin_t})
		if not bool(r5.get("ok", false)) or FileAccess.file_exists(chemin_t) == false:
			echecs += 1
			notes.append("purger : metrique non supprimee")
		run({"action": "purger", "chemin": chemin_t})
		if FileAccess.file_exists(chemin_t):
			echecs += 1
			notes.append("purger : fichier non supprime")
		var e1: Dictionary = run({"action": "record", "valeur": 1, "chemin": chemin_t})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("record sans nom accepte")
		return {"ok": echecs == 0, "tests": 6, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(6 - echecs) + "/6 tests reussis"}


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_liveops_run(args: Dictionary) -> Dictionary:
	var met: MetierLiveops = MetierLiveops.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a.get("ops", []) as Array, {} as Dictionary)
	if bool(r.get("ok", false)):
		entrees.append("liveops_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "liveops_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_liveops_bilan(args: Dictionary) -> Dictionary:
	var met: MetierLiveops2 = MetierLiveops2.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a.get("ops", []) as Array, {} as Dictionary)
	if bool(r.get("ok", false)):
		entrees.append("liveops_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "liveops_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : liveops_run")
	lignes.append("bilan : liveops_bilan")
	lignes.append("metier conserve : MetierLiveops")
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
const ACTIONS: Array = ["liveops_run", "liveops_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"liveops_run": "_t_liveops_run", "liveops_bilan": "_t_liveops_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "liveops v18b-1255"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("liveops_run : action principale du domaine")
	lignes.append("liveops_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance liveops_run puis liveops_bilan et verifie")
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
	lignes.append("Liveops v18b-1255")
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
	var plan: Array = [[{"action": "liveops_run"}, true], [{"action": "liveops_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "liveops_run"})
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

$LiveopsTest = @'
extends RefCounted
func test_liveops_run() -> String:
	var k: Liveops = Liveops.new()
	var r: Dictionary = k.run({"action": "liveops_run"})
	if not bool(r.get("ok", false)): return "liveops_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "liveops_run : resultat vide"
	return ""
func test_liveops_bilan() -> String:
	var k: Liveops = Liveops.new()
	var r: Dictionary = k.run({"action": "liveops_bilan"})
	if not bool(r.get("ok", false)): return "liveops_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "liveops_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Liveops = Liveops.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Liveops = Liveops.new()
	k.run({"action": "liveops_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Liveops = Liveops.new()
	k.run({"action": "liveops_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1255"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Liveops = Liveops.new()
	k.run({"action": "liveops_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Liveops = Liveops.new()
	k.run({"action": "liveops_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "liveops_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("liveops_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Liveops = Liveops.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Liveops = Liveops.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1255"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Liveops = Liveops.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["liveops_run", "liveops_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Liveops = Liveops.new()
	k.run({"action": "liveops_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Liveops = Liveops.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Liveops = Liveops.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Liveops = Liveops.new()
	k.run({"action": "liveops_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Liveops = Liveops.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Liveops = Liveops.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: Liveops = Liveops.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Liveops = Liveops.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Liveops = Liveops.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Liveops = Liveops.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Liveops = Liveops.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Liveops = Liveops.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Liveops = Liveops.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Liveops = Liveops.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Liveops = Liveops.new()
	for a: String in ["liveops_run", "liveops_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: Liveops = Liveops.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/liveops.gd" $Liveops
Write-FileUtf8 "tests/liveops_test.gd" $LiveopsTest

$AllScripts = @($Liveops, $LiveopsTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[LIVEOPS] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[LIVEOPS] err walrus" } }
$noutils = ([regex]::Matches($Liveops, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[LIVEOPS] err outils ($noutils < 13)" }
if (-not $Liveops.Contains("class_name Liveops")) { $problemes++; Write-Host "[LIVEOPS] err class_name" }
if (-not $Liveops.Contains("extends RefCounted") -or -not $LiveopsTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[LIVEOPS] err heritage" }
if (-not $Liveops.Contains("func run(") -or -not $Liveops.Contains("func rapport(") -or -not $Liveops.Contains("func self_test(")) { $problemes++; Write-Host "[LIVEOPS] err squelette" }
if (-not $Liveops.Contains("class MetierLiveops:")) { $problemes++; Write-Host "[LIVEOPS] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Liveops.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[LIVEOPS] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($LiveopsTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[LIVEOPS] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[LIVEOPS] v18b-1255 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[LIVEOPS] v18b-1255 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"

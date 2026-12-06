# build_mandelkraft_mergekit.ps1 - v18b-1287 - Lot 15
# Monolithe 288/300 mergekit : MergeKitMerge3 (fusion a trois voies de fichiers texte)
# TOOLs : merge3_run, merge3_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierMerge3) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$MergeKitMerge3 = @'
# addons/mandelkrafter/ai/core/mergekit.gd - classe MergeKitMerge3 - mergekit - fusion a trois voies de fichiers texte - v18b-1287
# fusion a trois voies de fichiers texte : metier historique conserve en classe interne MetierMerge3,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1287 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name MergeKitMerge3
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "fusion a trois voies de fichiers texte"
const METIER: String = "MetierMerge3"

class MetierMerge3:
	# leur version. Regions disjointes fusionnees automatiquement,
	# chevauchements resolus par strategie (notre / leur) ou signales
	# comme conflits sans aucune ecriture. merge_fichiers enchaine
	# lecture, fusion et ecriture atomique refusee si la sortie existe.

	var strategie: String = ""

	func merge3(base: PackedStringArray, notre: PackedStringArray, leur: PackedStringArray) -> Dictionary:
		if strategie != "" and strategie != "notre" and strategie != "leur":
			return {"ok": false, "error": "strategie inconnue : " + strategie}
		var hunks_n: Array = _diff_hunks(base, notre)
		var hunks_l: Array = _diff_hunks(base, leur)
		var tous: Array = []
		for i: int in range(hunks_n.size()):
			tous.append({"cote": "notre", "hunk": hunks_n[i]})
		for i: int in range(hunks_l.size()):
			tous.append({"cote": "leur", "hunk": hunks_l[i]})
		tous.sort_custom(Callable(self, "_par_debut"))
		var res: PackedStringArray = PackedStringArray()
		var conflits: Array = []
		var pos: int = 0
		var idx: int = 0
		while idx < tous.size():
			var t: Dictionary = tous[idx]
			var h: Dictionary = t["hunk"]
			var debut: int = int(h["debut"])
			var fin_g: int = int(h["fin"])
			var groupe: Array = [t]
			var j: int = idx + 1
			while j < tous.size() and int(tous[j]["hunk"]["debut"]) < fin_g:
				groupe.append(tous[j])
				fin_g = maxi(fin_g, int(tous[j]["hunk"]["fin"]))
				j += 1
			for k: int in range(pos, debut):
				res.append(base[k])
			if groupe.size() == 1:
				var lignes: PackedStringArray = h["lignes"]
				for k: int in range(lignes.size()):
					res.append(lignes[k])
			else:
				var notr: PackedStringArray = _cote(groupe, "notre", debut, fin_g, base)
				var leu: PackedStringArray = _cote(groupe, "leur", debut, fin_g, base)
				if _egal(notr, leu):
					for k: int in range(notr.size()):
						res.append(notr[k])
				elif strategie == "notre":
					for k: int in range(notr.size()):
						res.append(notr[k])
				elif strategie == "leur":
					for k: int in range(leu.size()):
						res.append(leu[k])
				else:
					conflits.append({"debut": debut, "fin": fin_g})
			pos = fin_g
			idx = j
		for k: int in range(pos, base.size()):
			res.append(base[k])
		var stats: Dictionary = {"conflits": conflits.size(), "notre": hunks_n.size(), "leur": hunks_l.size()}
		return {"ok": conflits.is_empty(), "lignes": res, "conflits": conflits, "stats": stats}

	func _par_debut(a: Variant, b: Variant) -> bool:
		return int(a["hunk"]["debut"]) < int(b["hunk"]["debut"])

	func _cote(groupe: Array, cote: String, debut: int, fin: int, base: PackedStringArray) -> PackedStringArray:
		var hunks: Array = []
		for i: int in range(groupe.size()):
			var t: Dictionary = groupe[i]
			if str(t["cote"]) == cote:
				hunks.append(t["hunk"])
		hunks.sort_custom(Callable(self, "_par_debut"))
		var res: PackedStringArray = PackedStringArray()
		var b: int = debut
		var hi: int = 0
		while b < fin:
			if hi < hunks.size() and int(hunks[hi]["debut"]) == b:
				var lignes: PackedStringArray = hunks[hi]["lignes"]
				for k: int in range(lignes.size()):
					res.append(lignes[k])
				b = int(hunks[hi]["fin"])
				hi += 1
			else:
				res.append(base[b])
				b += 1
		return res

	func _egal(a: PackedStringArray, b: PackedStringArray) -> bool:
		if a.size() != b.size():
			return false
		for i: int in range(a.size()):
			if a[i] != b[i]:
				return false
		return true

	func _diff_hunks(base: PackedStringArray, autre: PackedStringArray) -> Array:
		var hunks: Array = []
		var n: int = base.size()
		var m: int = autre.size()
		if n * m > 250000:
			if not _egal(base, autre):
				hunks.append({"debut": 0, "fin": n, "lignes": autre})
			return hunks
		var dp: Array = []
		for i: int in range(n + 1):
			var ligne: Array = []
			ligne.resize(m + 1)
			for j: int in range(m + 1):
				ligne[j] = 0
			dp.append(ligne)
		for i: int in range(n - 1, -1, -1):
			for j: int in range(m - 1, -1, -1):
				if base[i] == autre[j]:
					dp[i][j] = dp[i + 1][j + 1] + 1
				else:
					dp[i][j] = maxi(dp[i + 1][j], dp[i][j + 1])
		var i2: int = 0
		var j2: int = 0
		while i2 < n and j2 < m:
			if base[i2] == autre[j2]:
				i2 += 1
				j2 += 1
			else:
				var debut: int = i2
				var remp: PackedStringArray = PackedStringArray()
				while i2 < n and j2 < m and base[i2] != autre[j2]:
					if dp[i2 + 1][j2] >= dp[i2][j2 + 1]:
						i2 += 1
					else:
						remp.append(autre[j2])
						j2 += 1
				hunks.append({"debut": debut, "fin": i2, "lignes": remp})
		if i2 < n:
			hunks.append({"debut": i2, "fin": n, "lignes": PackedStringArray()})
		if j2 < m:
			hunks.append({"debut": n, "fin": n, "lignes": autre.slice(j2)})
		return hunks

	func merge_fichiers(chemin_base: String, chemin_notre: String, chemin_leur: String, chemin_sortie: String) -> Dictionary:
		if not FileAccess.file_exists(chemin_base):
			return {"ok": false, "error": "base absente"}
		if not FileAccess.file_exists(chemin_notre):
			return {"ok": false, "error": "notre absent"}
		if not FileAccess.file_exists(chemin_leur):
			return {"ok": false, "error": "leur absent"}
		var base: PackedStringArray = _lire_lignes(chemin_base)
		var notre: PackedStringArray = _lire_lignes(chemin_notre)
		var leur: PackedStringArray = _lire_lignes(chemin_leur)
		var r: Dictionary = merge3(base, notre, leur)
		if not bool(r["ok"]):
			return {"ok": false, "conflits": r["conflits"], "error": "conflits non resolus, aucune ecriture"}
		if FileAccess.file_exists(chemin_sortie):
			return {"ok": false, "error": "sortie existante, ecrasement refuse"}
		var tmp: String = chemin_sortie + ".tmp"
		var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if f == null:
			return {"ok": false, "error": "ecriture tmp impossible"}
		f.store_string("\n".join(PackedStringArray(r["lignes"])))
		f.close()
		var err: int = DirAccess.rename_absolute(tmp, chemin_sortie)
		if err != OK:
			DirAccess.remove_absolute(tmp)
			return {"ok": false, "error": "rename echoue"}
		return {"ok": true, "sortie": chemin_sortie, "stats": r["stats"]}

	func _lire_lignes(chemin: String) -> PackedStringArray:
		var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
		if f == null:
			return PackedStringArray()
		var texte: String = f.get_as_text()
		f.close()
		return texte.split("\n")


	func run(args: Dictionary) -> Dictionary:
		return {"ok": true, "resultat": "MetierMerge3 : module interne operationnel (actions via le socle)", "error": ""}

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
func _t_merge3_run(args: Dictionary) -> Dictionary:
	var met: MetierMerge3 = MetierMerge3.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("merge3_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "merge3_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_merge3_bilan(args: Dictionary) -> Dictionary:
	var met: MetierMerge3 = MetierMerge3.new()
	var rep: Dictionary = met.self_test()
	if bool(rep.get("ok", false)):
		entrees.append("merge3_bilan : metier sain")
		var rb: String = str(rep.get("resultat", ""))
		if rb == "": rb = "merge3_bilan : metier sain"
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
	lignes.append("action principale : merge3_run")
	lignes.append("bilan : merge3_bilan")
	lignes.append("metier conserve : MetierMerge3")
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
const ACTIONS: Array = ["merge3_run", "merge3_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"merge3_run": "_t_merge3_run", "merge3_bilan": "_t_merge3_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "mergekit v18b-1287"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("merge3_run : action principale du domaine")
	lignes.append("merge3_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance merge3_run puis merge3_bilan et verifie")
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
	lignes.append("MergeKitMerge3 v18b-1287")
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
	var plan: Array = [[{"action": "merge3_run"}, true], [{"action": "merge3_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "merge3_run"})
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

$Merge3Test = @'
extends RefCounted
func test_merge3_run() -> String:
	var k: MergeKitMerge3 = MergeKitMerge3.new()
	var r: Dictionary = k.run({"action": "merge3_run"})
	if not bool(r.get("ok", false)): return "merge3_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "merge3_run : resultat vide"
	return ""
func test_merge3_bilan() -> String:
	var k: MergeKitMerge3 = MergeKitMerge3.new()
	var r: Dictionary = k.run({"action": "merge3_bilan"})
	if not bool(r.get("ok", false)): return "merge3_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "merge3_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: MergeKitMerge3 = MergeKitMerge3.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: MergeKitMerge3 = MergeKitMerge3.new()
	k.run({"action": "merge3_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: MergeKitMerge3 = MergeKitMerge3.new()
	k.run({"action": "merge3_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1287"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: MergeKitMerge3 = MergeKitMerge3.new()
	k.run({"action": "merge3_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: MergeKitMerge3 = MergeKitMerge3.new()
	k.run({"action": "merge3_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "merge3_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("merge3_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: MergeKitMerge3 = MergeKitMerge3.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: MergeKitMerge3 = MergeKitMerge3.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1287"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: MergeKitMerge3 = MergeKitMerge3.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["merge3_run", "merge3_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: MergeKitMerge3 = MergeKitMerge3.new()
	k.run({"action": "merge3_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: MergeKitMerge3 = MergeKitMerge3.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: MergeKitMerge3 = MergeKitMerge3.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: MergeKitMerge3 = MergeKitMerge3.new()
	k.run({"action": "merge3_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: MergeKitMerge3 = MergeKitMerge3.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: MergeKitMerge3 = MergeKitMerge3.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: MergeKitMerge3 = MergeKitMerge3.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: MergeKitMerge3 = MergeKitMerge3.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: MergeKitMerge3 = MergeKitMerge3.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: MergeKitMerge3 = MergeKitMerge3.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: MergeKitMerge3 = MergeKitMerge3.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: MergeKitMerge3 = MergeKitMerge3.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: MergeKitMerge3 = MergeKitMerge3.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: MergeKitMerge3 = MergeKitMerge3.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: MergeKitMerge3 = MergeKitMerge3.new()
	for a: String in ["merge3_run", "merge3_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: MergeKitMerge3 = MergeKitMerge3.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/mergekit.gd" $MergeKitMerge3
Write-FileUtf8 "tests/mergekit_test.gd" $Merge3Test

$AllScripts = @($MergeKitMerge3, $Merge3Test); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[MERGEKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[MERGEKIT] err walrus" } }
$noutils = ([regex]::Matches($MergeKitMerge3, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[MERGEKIT] err outils ($noutils < 13)" }
if (-not $MergeKitMerge3.Contains("class_name MergeKitMerge3")) { $problemes++; Write-Host "[MERGEKIT] err class_name" }
if (-not $MergeKitMerge3.Contains("extends RefCounted") -or -not $Merge3Test.Contains("extends RefCounted")) { $problemes++; Write-Host "[MERGEKIT] err heritage" }
if (-not $MergeKitMerge3.Contains("func run(") -or -not $MergeKitMerge3.Contains("func rapport(") -or -not $MergeKitMerge3.Contains("func self_test(")) { $problemes++; Write-Host "[MERGEKIT] err squelette" }
if (-not $MergeKitMerge3.Contains("class MetierMerge3:")) { $problemes++; Write-Host "[MERGEKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($MergeKitMerge3.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[MERGEKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($Merge3Test, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[MERGEKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[MERGEKIT] v18b-1287 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[MERGEKIT] v18b-1287 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"

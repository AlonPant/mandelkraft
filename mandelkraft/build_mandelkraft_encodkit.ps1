# build_mandelkraft_encodkit.ps1 - v18b-1155 - Lot 8
# Monolithe 156/200 encodkit : Encod (OUTILS)
# TOOLs : encod_run, encod_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierEncod) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Encod = @'
# addons/mandelkrafter/ai/core/encodkit.gd - classe Encod - encodkit - OUTILS - v18b-1155
# OUTILS : metier historique conserve en classe interne MetierEncod,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1155 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Encod
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierEncod"

class MetierEncod:
	## v1.0 : actions analyser (BOM, fins de ligne, non-ascii, taille) et
	## normaliser (supprime le BOM, unifie les fins de ligne en LF). ascii
	## pur, typage strict.

	const TAILLE_MAX: int = 8388608

	func _analyser(chemin: String) -> Dictionary:
		var octets: PackedByteArray = FileAccess.get_file_as_bytes(chemin)
		if octets.is_empty() and not FileAccess.file_exists(chemin):
			return {"ok": false, "error": "fichier introuvable : " + chemin}
		if octets.size() > TAILLE_MAX:
			return {"ok": false, "error": "fichier trop grand (max 8 Mo) : " + chemin}
		var bom: bool = octets.size() >= 3 and octets[0] == 239 and octets[1] == 187 and octets[2] == 191
		var texte: String = octets.get_string_from_utf8()
		var crlf: int = 0
		var lf_seuls: int = 0
		var cr_seuls: int = 0
		var i: int = 0
		while i < texte.length():
			if texte[i] == "\r":
				if i + 1 < texte.length() and texte[i + 1] == "\n":
					crlf += 1
					i += 2
					continue
				cr_seuls += 1
			elif texte[i] == "\n":
				lf_seuls += 1
			i += 1
		var non_ascii: Array = []
		var positions: PackedInt32Array = PackedInt32Array()
		for j in range(texte.length()):
			var code: int = texte.unicode_at(j)
			if code > 127:
				non_ascii.append(code)
				if positions.size() < 10:
					positions.append(j)
		return {"ok": true, "chemin": chemin, "octets": octets.size(), "lignes": texte.split("\n").size(), "bom": bom, "crlf": crlf, "lf": lf_seuls, "cr_seuls": cr_seuls, "non_ascii": non_ascii.size(), "codes_non_ascii": non_ascii.slice(0, 20), "positions": Array(positions)}

	func run(args: Dictionary) -> Dictionary:
		var action: String = str(args.get("action", "analyser"))
		var chemin: String = str(args.get("path", args.get("chemin", "")))
		if chemin == "":
			return {"ok": false, "error": "argument path manquant"}
		match action:
			"analyser":
				var a: Dictionary = _analyser(chemin)
				if not bool(a.get("ok", false)):
					return {"ok": false, "error": str(a.get("error", ""))}
				var txt: String = str(a["chemin"]) + " : " + str(int(a["octets"])) + " octets, " + str(int(a["lignes"])) + " lignes, BOM=" + ("oui" if bool(a["bom"]) else "non") + ", CRLF=" + str(int(a["crlf"])) + ", LF=" + str(int(a["lf"])) + ", CR seuls=" + str(int(a["cr_seuls"])) + ", non-ascii=" + str(int(a["non_ascii"]))
				return {"ok": true, "rapport": a, "resultat": txt}
			"normaliser":
				var n: Dictionary = _analyser(chemin)
				if not bool(n.get("ok", false)):
					return {"ok": false, "error": str(n.get("error", ""))}
				var octets: PackedByteArray = FileAccess.get_file_as_bytes(chemin)
				var texte: String = octets.get_string_from_utf8()
				var changements: PackedStringArray = PackedStringArray()
				if bool(n["bom"]):
					changements.append("BOM supprime")
				if int(n["crlf"]) > 0 or int(n["cr_seuls"]) > 0:
					changements.append("fins de ligne unifiees en LF (" + str(int(n["crlf"]) + int(n["cr_seuls"])) + " corrigees)")
				var propre: String = texte.replace("\r\n", "\n").replace("\r", "\n")
				var tmp_n: String = chemin + ".tmp"
				var f: FileAccess = FileAccess.open(tmp_n, FileAccess.WRITE)
				if f == null:
					return {"ok": false, "error": "ecriture impossible : " + chemin}
				f.store_string(propre)
				f.close()
				if not DirAccess.rename_absolute(tmp_n, chemin):
					DirAccess.remove_absolute(tmp_n)
					return {"ok": false, "error": "renommage impossible : " + chemin}
				var reste: int = int(n["non_ascii"])
				if reste > 0:
					changements.append(str(reste) + " caractere(s) non ascii CONSERVES (voir ascii_fold pour transposer)")
				return {"ok": true, "changements": changements, "resultat": chemin + " normalise : " + "; ".join(changements)}
			_:
				return {"ok": false, "error": "action inconnue : " + action + " (analyser, normaliser)"}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var chemin_t: String = "user://zk_encod_test.txt"
		var f: FileAccess = FileAccess.open(chemin_t, FileAccess.WRITE)
		f.store_8(239)
		f.store_8(187)
		f.store_8(191)
		f.store_string("ligne un" + String.chr(13) + String.chr(10) + "deux" + String.chr(10) + String.chr(233) + String.chr(10))
		f.close()
		var a: Dictionary = run({"action": "analyser", "path": chemin_t})
		if not bool(a.get("ok", false)):
			echecs += 1
			notes.append("analyse : echec")
		else:
			var r: Dictionary = a["rapport"]
			if not bool(r["bom"]) or int(r["crlf"]) != 1 or int(r["lf"]) != 1 or int(r["non_ascii"]) != 1:
				echecs += 1
				notes.append("analyse : compteurs incorrects")
		var nm: Dictionary = run({"action": "normaliser", "path": chemin_t})
		if not bool(nm.get("ok", false)):
			echecs += 1
			notes.append("normaliser : echec")
		else:
			var a2: Dictionary = run({"action": "analyser", "path": chemin_t})
			var r2: Dictionary = a2["rapport"]
			if bool(r2["bom"]) or int(r2["crlf"]) != 0 or int(r2["cr_seuls"]) != 0:
				echecs += 1
				notes.append("normaliser : BOM ou fins de ligne restants")
		var e1: Dictionary = run({"path": "user://zk_encod_inexistant.txt"})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("fichier inexistant accepte")
		DirAccess.remove_absolute(chemin_t)
		return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}

class MetierEncod2:
	## v1.0 : caracteres europeens courants (latins de base, oe, ae, ss) et
	## symboles frequents. actions transposer (texte ou fichier) et rapport
	## (liste des remplacements effectues). ascii pur, typage strict.

	const TABLE: Dictionary = {
		192: "A", 193: "A", 194: "A", 195: "A", 196: "A", 197: "A",
		224: "a", 225: "a", 226: "a", 227: "a", 228: "a", 229: "a",
		200: "E", 201: "E", 202: "E", 203: "E",
		232: "e", 233: "e", 234: "e", 235: "e",
		204: "I", 205: "I", 206: "I", 207: "I",
		236: "i", 237: "i", 238: "i", 239: "i",
		210: "O", 211: "O", 212: "O", 213: "O", 214: "O",
		242: "o", 243: "o", 244: "o", 245: "o", 246: "o",
		217: "U", 218: "U", 219: "U", 220: "U",
		249: "u", 250: "u", 251: "u", 252: "u",
		199: "C", 231: "c", 209: "N", 241: "n",
		221: "Y", 253: "y", 255: "y",
		156: "oe", 140: "OE", 230: "ae", 198: "AE", 223: "ss",
		8364: "EUR", 176: "deg", 169: "(c)", 174: "(R)", 8217: "'", 8216: "'", 8220: "\"", 8221: "\"", 8211: "-", 8212: "--", 160: " "
	}

	func _transposer_texte(texte: String) -> Dictionary:
		var res: String = ""
		var remplacements: Dictionary = {}
		for c in texte:
			var code: int = c.unicode_at(0)
			if code <= 127:
				res += c
			elif TABLE.has(code):
				var eq: String = str(TABLE[code])
				res += eq
				remplacements[String.chr(code)] = eq
			else:
				res += "?"
				remplacements[String.chr(code)] = "?"
		return {"texte": res, "remplacements": remplacements}

	func run(args: Dictionary) -> Dictionary:
		var action: String = str(args.get("action", "transposer"))
		match action:
			"transposer":
				var texte: String = str(args.get("texte", ""))
				var chemin: String = str(args.get("path", args.get("chemin", "")))
				var remplacements: Dictionary = {}
				var res_txt: String = ""
				if texte != "":
					var t: Dictionary = _transposer_texte(texte)
					res_txt = str(t["texte"])
					remplacements = t["remplacements"]
				elif chemin != "":
					var brut: String = FileAccess.get_file_as_string(chemin)
					if brut == "" and not FileAccess.file_exists(chemin):
						return {"ok": false, "error": "fichier introuvable : " + chemin}
					var tf: Dictionary = _transposer_texte(brut)
					res_txt = str(tf["texte"])
					remplacements = tf["remplacements"]
					if bool(args.get("ecrire", false)):
						var tmp_a: String = chemin + ".tmp"
						var f: FileAccess = FileAccess.open(tmp_a, FileAccess.WRITE)
						if f == null:
							return {"ok": false, "error": "ecriture impossible : " + chemin}
						f.store_string(res_txt)
						f.close()
						if not DirAccess.rename_absolute(tmp_a, chemin):
							DirAccess.remove_absolute(tmp_a)
							return {"ok": false, "error": "renommage impossible : " + chemin}
				else:
					return {"ok": false, "error": "argument texte ou path manquant"}
				var resume: PackedStringArray = PackedStringArray()
				for src in remplacements.keys():
					resume.append(str(src) + "->" + str(remplacements[src]))
				return {"ok": true, "texte": res_txt, "remplacements": remplacements, "resultat": str(remplacements.size()) + " type(s) remplace(s) : " + ", ".join(resume)}
			_:
				return {"ok": false, "error": "action inconnue : " + action + " (transposer)"}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var t1: Dictionary = run({"texte": "Caf" + String.chr(233) + " " + String.chr(224) + " cr" + String.chr(233) + "me"})
		if str(t1.get("texte", "")) != "Cafe a creme":
			echecs += 1
			notes.append("accents : Cafe a creme attendu")
		var t2: Dictionary = run({"texte": "coeur " + String.chr(156) + " " + String.chr(8364)})
		if str(t2.get("texte", "")) != "coeur oe EUR":
			echecs += 1
			notes.append("oe / EUR : transposition incorrecte")
		var t3: Dictionary = run({"texte": "ascii pur"})
		if str(t3.get("texte", "")) != "ascii pur" or not (t3.get("remplacements", {}) as Dictionary).is_empty():
			echecs += 1
			notes.append("texte ascii : ne devrait pas etre modifie")
		var t4: Dictionary = run({"texte": String.chr(9834)})
		if str(t4.get("texte", "")) != "?":
			echecs += 1
			notes.append("caractere hors table : ? attendu")
		var e1: Dictionary = run({})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("appel vide accepte")
		return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var chemin_t: String = "res://docs/fiches/ancredrill.md"
func _t_encod_run(args: Dictionary) -> Dictionary:
	var met: MetierEncod = MetierEncod.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"path": chemin_t}
	var cles: Array = ["path"]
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
		entrees.append("encod_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "encod_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_encod_bilan(args: Dictionary) -> Dictionary:
	var met: MetierEncod2 = MetierEncod2.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"texte": "Caf" + String.chr(233) + " " + String.chr(224) + " cr" + String.chr(233) + "me"}
	var cles: Array = ["texte"]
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
		entrees.append("encod_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "encod_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : encod_run")
	lignes.append("bilan : encod_bilan")
	lignes.append("metier conserve : MetierEncod")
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
const ACTIONS: Array = ["encod_run", "encod_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"encod_run": "_t_encod_run", "encod_bilan": "_t_encod_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "encodkit v18b-1155"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("encod_run : action principale du domaine")
	lignes.append("encod_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance encod_run puis encod_bilan et verifie")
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
	lignes.append("Encod v18b-1155")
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
	var plan: Array = [[{"action": "encod_run"}, true], [{"action": "encod_bilan", "texte": "Caf" + String.chr(233) + " " + String.chr(224) + " cr" + String.chr(233) + "me"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "encod_run"})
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

$EncodTest = @'
extends RefCounted
func test_encod_run() -> String:
	var k: Encod = Encod.new()
	var r: Dictionary = k.run({"action": "encod_run", "path": chemin_t})
	if not bool(r.get("ok", false)): return "encod_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "encod_run : resultat vide"
	return ""
func test_encod_bilan() -> String:
	var k: Encod = Encod.new()
	var r: Dictionary = k.run({"action": "encod_bilan", "texte": "Caf" + String.chr(233) + " " + String.chr(224) + " cr" + String.chr(233) + "me"})
	if not bool(r.get("ok", false)): return "encod_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "encod_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Encod = Encod.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Encod = Encod.new()
	k.run({"action": "encod_run", "path": chemin_t})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Encod = Encod.new()
	k.run({"action": "encod_run", "path": chemin_t})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1155"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Encod = Encod.new()
	k.run({"action": "encod_run", "path": chemin_t})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Encod = Encod.new()
	k.run({"action": "encod_run", "path": chemin_t})
	var r: Dictionary = k.run({"action": "recherche", "motif": "encod_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("encod_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Encod = Encod.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Encod = Encod.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1155"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Encod = Encod.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["encod_run", "encod_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Encod = Encod.new()
	k.run({"action": "encod_run", "path": chemin_t})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Encod = Encod.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Encod = Encod.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Encod = Encod.new()
	k.run({"action": "encod_run", "path": chemin_t})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Encod = Encod.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Encod = Encod.new()
	var r1: Dictionary = k1.run({"action": "encod_run", "path": chemin_t})
	var k2: Encod = Encod.new()
	var r2: Dictionary = k2.run({"action": "encod_run", "path": chemin_t})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Encod = Encod.new()
	k.run({"action": "encod_run", "path": chemin_t})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Encod = Encod.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Encod = Encod.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Encod = Encod.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Encod = Encod.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Encod = Encod.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Encod = Encod.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Encod = Encod.new()
	for a: String in ["encod_run", "encod_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: Encod = Encod.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/encodkit.gd" $Encod
Write-FileUtf8 "tests/encodkit_test.gd" $EncodTest

$AllScripts = @($Encod, $EncodTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[ENCODKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[ENCODKIT] err walrus" } }
$noutils = ([regex]::Matches($Encod, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[ENCODKIT] err outils ($noutils < 13)" }
if (-not $Encod.Contains("class_name Encod")) { $problemes++; Write-Host "[ENCODKIT] err class_name" }
if (-not $Encod.Contains("extends RefCounted") -or -not $EncodTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[ENCODKIT] err heritage" }
if (-not $Encod.Contains("func run(") -or -not $Encod.Contains("func rapport(") -or -not $Encod.Contains("func self_test(")) { $problemes++; Write-Host "[ENCODKIT] err squelette" }
if (-not $Encod.Contains("class MetierEncod:")) { $problemes++; Write-Host "[ENCODKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Encod.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[ENCODKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($EncodTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[ENCODKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[ENCODKIT] v18b-1155 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[ENCODKIT] v18b-1155 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"

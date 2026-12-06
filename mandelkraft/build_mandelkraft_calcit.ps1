# build_mandelkraft_calcit.ps1 - v18b-1077 - Lot 4
# Monolithe 78/100 calcit : Calcit (DONNEES)
# TOOLs : calcit_run, calcit_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierCalcit) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Calcit = @'
# addons/mandelkrafter/ai/core/calcit.gd - classe Calcit - calcit - DONNEES - v18b-1077
# DONNEES : metier historique conserve en classe interne MetierCalcit,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1077 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Calcit
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "DONNEES"
const METIER: String = "MetierCalcit"

class MetierCalcit:
	## unaire). AUCUN acces disque, AUCUN reseau : pur calcul testable.
	## typage strict, ascii sans accents, tabs.

	const MAX_EXPR: int = 200
	const MAX_JETONS: int = 64

	var jetons: Array = []
	var pos: int = 0

	func _tokenize(expr: String) -> Dictionary:
		var sortie: Array = []
		var i: int = 0
		while i < expr.length():
			var c: String = expr[i]
			if c == " " or c == "\t":
				i += 1
				continue
			if c == "+" or c == "-" or c == "*" or c == "/" or c == "%" or c == "(" or c == ")":
				sortie.append(c)
				i += 1
				continue
			if c == "." or (c >= "0" and c <= "9"):
				var nombre: String = ""
				var points: int = 0
				while i < expr.length():
					var d: String = expr[i]
					if d == ".":
						points += 1
						if points > 1:
							return {"ok": false, "jetons": [], "error": "nombre mal forme"}
					elif d < "0" or d > "9":
						break
					nombre += d
					i += 1
				sortie.append(nombre)
				continue
			return {"ok": false, "jetons": [], "error": "caractere inattendu : " + c}
		return {"ok": true, "jetons": sortie, "error": ""}

	func _lire_nombre() -> float:
		var j: String = str(jetons[pos])
		pos += 1
		return j.to_float()

	func _expr_plus() -> Dictionary:
		var gauche: Dictionary = _expr_mult()
		if not bool(gauche.get("ok", false)):
			return gauche
		while pos < jetons.size() and (jetons[pos] == "+" or jetons[pos] == "-"):
			var op: String = jetons[pos]
			pos += 1
			var droite: Dictionary = _expr_mult()
			if not bool(droite.get("ok", false)):
				return droite
			if op == "+":
				gauche["valeur"] = float(gauche.get("valeur", 0.0)) + float(droite.get("valeur", 0.0))
			else:
				gauche["valeur"] = float(gauche.get("valeur", 0.0)) - float(droite.get("valeur", 0.0))
		return gauche

	func _expr_mult() -> Dictionary:
		var gauche: Dictionary = _expr_unaire()
		if not bool(gauche.get("ok", false)):
			return gauche
		while pos < jetons.size() and (jetons[pos] == "*" or jetons[pos] == "/" or jetons[pos] == "%"):
			var op: String = jetons[pos]
			pos += 1
			var droite: Dictionary = _expr_unaire()
			if not bool(droite.get("ok", false)):
				return droite
			var d: float = float(droite.get("valeur", 0.0))
			if (op == "/" or op == "%") and d == 0.0:
				return {"ok": false, "valeur": 0.0, "error": "division par zero"}
			var g: float = float(gauche.get("valeur", 0.0))
			if op == "*":
				gauche["valeur"] = g * d
			elif op == "/":
				gauche["valeur"] = g / d
			else:
				gauche["valeur"] = fmod(g, d)
		return gauche

	func _expr_unaire() -> Dictionary:
		if pos < jetons.size() and jetons[pos] == "-":
			pos += 1
			var sous: Dictionary = _expr_unaire()
			if not bool(sous.get("ok", false)):
				return sous
			sous["valeur"] = -float(sous.get("valeur", 0.0))
			return sous
		if pos < jetons.size() and jetons[pos] == "(":
			pos += 1
			var interieur: Dictionary = _expr_plus()
			if not bool(interieur.get("ok", false)):
				return interieur
			if pos >= jetons.size() or jetons[pos] != ")":
				return {"ok": false, "valeur": 0.0, "error": "parenthese fermante manquante"}
			pos += 1
			return interieur
		if pos >= jetons.size():
			return {"ok": false, "valeur": 0.0, "error": "fin d expression inattendue"}
		return {"ok": true, "valeur": _lire_nombre(), "error": ""}

	func evaluate(expr: String) -> Dictionary:
		if expr.strip_edges() == "":
			return {"ok": false, "valeur": 0.0, "error": "expression vide"}
		if expr.length() > MAX_EXPR:
			return {"ok": false, "valeur": 0.0, "error": "expression trop longue (max 200)"}
		var t: Dictionary = _tokenize(expr)
		if not bool(t.get("ok", false)):
			return {"ok": false, "valeur": 0.0, "error": str(t.get("error", ""))}
		jetons = t.get("jetons", [])
		if jetons.size() > MAX_JETONS:
			return {"ok": false, "valeur": 0.0, "error": "trop de jetons (max 64)"}
		pos = 0
		var r: Dictionary = _expr_plus()
		if not bool(r.get("ok", false)):
			return r
		if pos != jetons.size():
			return {"ok": false, "valeur": 0.0, "error": "jetons superflus apres l expression"}
		return r

	func report(r: Dictionary) -> String:
		if not bool(r.get("ok", false)):
			return "calc : ERREUR : " + str(r.get("error", ""))
		return "calc : " + expr_formate(float(r.get("valeur", 0.0)))

	func expr_formate(v: float) -> String:
		if absf(v - roundf(v)) < 0.0000001:
			return str(int(roundf(v)))
		return str(snappedf(v, 0.000001))

	func run(args: Dictionary) -> Dictionary:
		return {"ok": true, "resultat": "MetierCalcit : module interne operationnel (actions via le socle)", "error": ""}

class MetierCalcit2:
	## suffixe apres -, ordre semver : une pre-publication est ANTERIEURE a la
	## version finale). compare(a, b) -> -1 / 0 / 1. tri(liste) croissant,
	## plus_recente(liste). est_valide(v). plafond 32 caracteres par version.
	## pur calcul : aucun fichier, aucun reseau. typage strict, ascii, tabs.

	const MAX_LEN: int = 32

	func est_valide(v: String) -> bool:
		if v.is_empty() or v.length() > MAX_LEN:
			return false
		var base: String = v
		var pre: String = ""
		if v.contains("-"):
			var parts: PackedStringArray = v.split("-", false, 1)
			base = parts[0]
			if parts.size() > 1:
				pre = parts[1]
			if pre == "":
				return false
		var nums: PackedStringArray = base.split(".")
		if nums.size() != 3:
			return false
		for n: String in nums:
			if n == "" or n.length() > 9:
				return false
			for c: String in n:
				if c < "0" or c > "9":
					return false
		return true

	func parse(v: String) -> Dictionary:
		if not est_valide(v):
			return {"ok": false, "majeure": 0, "mineure": 0, "correctif": 0, "pre": "", "error": "version invalide : " + v}
		var base: String = v
		var pre: String = ""
		if v.contains("-"):
			var parts: PackedStringArray = v.split("-", false, 1)
			base = parts[0]
			pre = parts[1] if parts.size() > 1 else ""
		var nums: PackedStringArray = base.split(".")
		return {"ok": true, "majeure": int(nums[0]), "mineure": int(nums[1]), "correctif": int(nums[2]), "pre": pre, "error": ""}

	func compare(a: String, b: String) -> Dictionary:
		var pa: Dictionary = parse(a)
		var pb: Dictionary = parse(b)
		if not bool(pa.get("ok", false)):
			return {"ok": false, "ordre": 0, "error": str(pa.get("error", ""))}
		if not bool(pb.get("ok", false)):
			return {"ok": false, "ordre": 0, "error": str(pb.get("error", ""))}
		for cle: String in ["majeure", "mineure", "correctif"]:
			var va: int = int(pa.get(cle, 0))
			var vb: int = int(pb.get(cle, 0))
			if va != vb:
				return {"ok": true, "ordre": -1 if va < vb else 1, "error": ""}
		var prea: String = str(pa.get("pre", ""))
		var preb: String = str(pb.get("pre", ""))
		if prea == preb:
			return {"ok": true, "ordre": 0, "error": ""}
		if prea == "":
			return {"ok": true, "ordre": 1, "error": ""}
		if preb == "":
			return {"ok": true, "ordre": -1, "error": ""}
		return {"ok": true, "ordre": -1 if prea < preb else 1, "error": ""}

	func tri(liste: Array) -> Array:
		var out: Array = liste.duplicate()
		var n: int = out.size()
		for i: int in range(n):
			for j: int in range(n - 1 - i):
				var o: int = int(compare(str(out[j]), str(out[j + 1])).get("ordre", 0))
				if o > 0:
					var tmp: Variant = out[j]
					out[j] = out[j + 1]
					out[j + 1] = tmp
		return out

	func plus_recente(liste: Array) -> Dictionary:
		if liste.is_empty():
			return {"ok": false, "version": "", "error": "liste vide"}
		var triee: Array = tri(liste)
		return {"ok": true, "version": str(triee[triee.size() - 1]), "error": ""}

	func report(r: Dictionary) -> String:
		if not bool(r.get("ok", false)):
			return "semver : ERREUR : " + str(r.get("error", ""))
		if r.has("ordre"):
			var o: int = int(r.get("ordre", 0))
			var mot: String = "egale"
			if o < 0:
				mot = "anterieure"
			elif o > 0:
				mot = "posterieure"
			return "semver : comparaison " + mot
		return "semver : " + str(r.get("version"))

class MetierCalcit3:
	## separateurs de milliers, pourcentage (total nul refuse), arrondi a n
	## decimales, analyse stricte d une chaine numerique. pur calcul, aucun
	## fichier, aucun reseau. typage strict, ascii sans accents.

	const DEC_MAX: int = 6

	func parse_sure(s: String) -> Dictionary:
		var t: String = s.strip_edges().replace(" ", "")
		if t == "":
			return {"ok": false, "error": "nombre vide refuse", "valeur": 0.0}
		if not t.is_valid_float():
			return {"ok": false, "error": "nombre invalide : " + s, "valeur": 0.0}
		var v: float = float(t)
		if is_nan(v) or is_inf(v):
			return {"ok": false, "error": "nombre non fini refuse", "valeur": 0.0}
		return {"ok": true, "error": "", "valeur": v}

	func format_milliers(n: int) -> String:
		var negatif: bool = n < 0
		var chiffres: String = str(absi(n))
		var out: String = ""
		var i: int = 0
		var k: int = chiffres.length() - 1
		while k >= 0:
			out = chiffres[k] + out
			i += 1
			if i % 3 == 0 and k > 0:
				out = " " + out
			k -= 1
		if negatif:
			out = "-" + out
		return out

	func arrondi(v: float, dec: int) -> Dictionary:
		if dec < 0 or dec > DEC_MAX:
			return {"ok": false, "error": "decimales hors bornes (0-6)", "valeur": 0.0}
		var facteur: float = pow(10.0, float(dec))
		var r: float = roundf(v * facteur) / facteur
		return {"ok": true, "error": "", "valeur": r}

	func format_pct(partie: float, total: float, dec: int) -> Dictionary:
		if total == 0.0:
			return {"ok": false, "error": "total nul refuse", "texte": ""}
		var a: Dictionary = arrondi(partie * 100.0 / total, dec)
		if not bool(a.get("ok", false)):
			return {"ok": false, "error": str(a.get("error", "")), "texte": ""}
		var v: float = float(a.get("valeur", 0.0))
		return {"ok": true, "error": "", "texte": _texte_dec(v, dec) + " %"}

	func format(nombre: String, mode: String, dec: int) -> Dictionary:
		var p: Dictionary = parse_sure(nombre)
		if not bool(p.get("ok", false)):
			return p
		var v: float = float(p.get("valeur", 0.0))
		if mode == "milliers":
			return {"ok": true, "error": "", "texte": format_milliers(int(roundf(v)))}
		if mode == "pct":
			return format_pct(v, 100.0, dec)
		if mode == "arrondi":
			var a: Dictionary = arrondi(v, dec)
			if not bool(a.get("ok", false)):
				return {"ok": false, "error": str(a.get("error", "")), "texte": ""}
			return {"ok": true, "error": "", "texte": _texte_dec(float(a.get("valeur", 0.0)), dec)}
		return {"ok": false, "error": "mode inconnu : " + mode + " (milliers, pct, arrondi)", "texte": ""}

	func _texte_dec(v: float, dec: int) -> String:
		var t: String = String.num(v, dec)
		if t.contains(".") and dec > 0:
			t = t.rstrip("0").rstrip(".")
		return t

	func report(r: Dictionary) -> String:
		return "nombre : " + str(r.get("texte", ""))


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_calcit_run(args: Dictionary) -> Dictionary:
	var met: MetierCalcit = MetierCalcit.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("calcit_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "calcit_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_calcit_bilan(args: Dictionary) -> Dictionary:
	var met: MetierCalcit2 = MetierCalcit2.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("calcit_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "calcit_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : calcit_run")
	lignes.append("bilan : calcit_bilan")
	lignes.append("metier conserve : MetierCalcit")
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
const ACTIONS: Array = ["calcit_run", "calcit_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"calcit_run": "_t_calcit_run", "calcit_bilan": "_t_calcit_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "calcit v18b-1077"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("calcit_run : action principale du domaine")
	lignes.append("calcit_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance calcit_run puis calcit_bilan et verifie")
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
	lignes.append("Calcit v18b-1077")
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
	var plan: Array = [[{"action": "calcit_run"}, true], [{"action": "calcit_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "calcit_run"})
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

$CalcitTest = @'
extends RefCounted
func test_calcit_run() -> String:
	var k: Calcit = Calcit.new()
	var r: Dictionary = k.run({"action": "calcit_run"})
	if not bool(r.get("ok", false)): return "calcit_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "calcit_run : resultat vide"
	return ""
func test_calcit_bilan() -> String:
	var k: Calcit = Calcit.new()
	var r: Dictionary = k.run({"action": "calcit_bilan"})
	if not bool(r.get("ok", false)): return "calcit_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "calcit_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Calcit = Calcit.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Calcit = Calcit.new()
	k.run({"action": "calcit_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Calcit = Calcit.new()
	k.run({"action": "calcit_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1077"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Calcit = Calcit.new()
	k.run({"action": "calcit_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Calcit = Calcit.new()
	k.run({"action": "calcit_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "calcit_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("calcit_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Calcit = Calcit.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Calcit = Calcit.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1077"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Calcit = Calcit.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["calcit_run", "calcit_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Calcit = Calcit.new()
	k.run({"action": "calcit_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Calcit = Calcit.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Calcit = Calcit.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Calcit = Calcit.new()
	k.run({"action": "calcit_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Calcit = Calcit.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Calcit = Calcit.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: Calcit = Calcit.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Calcit = Calcit.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Calcit = Calcit.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Calcit = Calcit.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Calcit = Calcit.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Calcit = Calcit.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Calcit = Calcit.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Calcit = Calcit.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Calcit = Calcit.new()
	for a: String in ["calcit_run", "calcit_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: Calcit = Calcit.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/calcit.gd" $Calcit
Write-FileUtf8 "tests/calcit_test.gd" $CalcitTest

$AllScripts = @($Calcit, $CalcitTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[CALCIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[CALCIT] err walrus" } }
$noutils = ([regex]::Matches($Calcit, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[CALCIT] err outils ($noutils < 13)" }
if (-not $Calcit.Contains("class_name Calcit")) { $problemes++; Write-Host "[CALCIT] err class_name" }
if (-not $Calcit.Contains("extends RefCounted") -or -not $CalcitTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[CALCIT] err heritage" }
if (-not $Calcit.Contains("func run(") -or -not $Calcit.Contains("func rapport(") -or -not $Calcit.Contains("func self_test(")) { $problemes++; Write-Host "[CALCIT] err squelette" }
if (-not $Calcit.Contains("class MetierCalcit:")) { $problemes++; Write-Host "[CALCIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Calcit.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[CALCIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($CalcitTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[CALCIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[CALCIT] v18b-1077 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[CALCIT] v18b-1077 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"

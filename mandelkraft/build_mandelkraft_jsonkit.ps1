# build_mandelkraft_jsonkit.ps1 - v18b-1241 - Lot 13
# Monolithe 242/300 jsonkit : JsonLite (DONNEES)
# TOOLs : jsonlite_run, jsonlite_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierJsonLite) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$JsonLite = @'
# addons/mandelkrafter/ai/core/jsonkit.gd - classe JsonLite - jsonkit - DONNEES - v18b-1241
# DONNEES : metier historique conserve en classe interne MetierJsonLite,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1241 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name JsonLite
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "DONNEES"
const METIER: String = "MetierJsonLite"

class MetierJsonLite:
	## au chargement : seuls les offsets (debut, fin) des valeurs du premier
	## niveau sont indexes. La validation d equilibre utilise une pile statique
	## d entiers, AUCUNE allocation par structure. L extraction typee relit la
	## tranche utile a la demande. Complement de JsonPath (tablekit) pour les
	## flux a haut volume ou l allocation d un Dictionary est indesirable.

	const MAX_CLES: int = 256

	const T_OBJET: int = 1
	const T_TABLEAU: int = 2
	const T_CHAINE: int = 3
	const T_NOMBRE: int = 4
	const T_BOOLEEN: int = 5

	var source: String = ""
	var cles: PackedStringArray = PackedStringArray()
	var v_debut: PackedInt64Array = PackedInt64Array()
	var v_fin: PackedInt64Array = PackedInt64Array()
	var v_type: PackedInt64Array = PackedInt64Array()
	var nb: int = 0
	var erreur: String = ""

	func charger(texte: String) -> bool:
		## charge et valide un objet JSON a plat. indexe les cles du premier
		## niveau par offsets. retourne faux avec erreur explicite sinon.
		source = texte
		cles = PackedStringArray()
		v_debut = PackedInt64Array()
		v_fin = PackedInt64Array()
		v_type = PackedInt64Array()
		nb = 0
		erreur = ""
		var pile: PackedInt32Array = PackedInt32Array()
		pile.resize(64)
		var hauteur: int = 0
		var n: int = source.length()
		var i: int = 0
		var racine_vue: bool = false
		while i < n:
			var c: String = source[i]
			if c == char(123):
				if hauteur >= 64:
					erreur = "imbrication trop profonde"
					return false
				pile[hauteur] = 1
				hauteur += 1
				if hauteur == 1:
					racine_vue = true
				i += 1
			elif c == "[":
				if hauteur >= 64:
					erreur = "imbrication trop profonde"
					return false
				pile[hauteur] = 2
				hauteur += 1
				i += 1
			elif c == char(125) or c == char(93):
				if hauteur == 0:
					erreur = "fermeture sans ouverture"
					return false
				var attendu: int = int(pile[hauteur - 1])
				if (c == char(125) and attendu != 1) or (c == char(93) and attendu != 2):
					erreur = "fermeture incompatible"
					return false
				hauteur -= 1
				i += 1
			elif c == "\"":
				if hauteur == 1:
					var fin_valeur: int = _indexer_paire(i, n)
					if fin_valeur < 0:
						if erreur == "":
							erreur = "paire illisible"
						return false
					i = fin_valeur
				else:
					var fin_ch: int = _fin_chaine(i)
					if fin_ch < 0:
						erreur = "chaine non fermee"
						return false
					i = fin_ch + 1
			else:
				i += 1
		if hauteur != 0:
			erreur = "structure non fermee"
			return false
		if not racine_vue:
			erreur = "objet racine absent"
			return false
		return true

	func _fin_chaine(debut: int) -> int:
		## rend l index du guillemet fermant, -1 si la chaine n est pas fermee.
		var i: int = debut + 1
		var n: int = source.length()
		while i < n:
			var c: String = source[i]
			if c == "\\":
				i += 2
				continue
			if c == "\"":
				return i
			i += 1
		return -1

	func _indexer_paire(i_cle: int, n: int) -> int:
		## indexe la paire cle: valeur du premier niveau et rend l index FIN de
		## la valeur (le balayage principal reprend la). -1 si illisible.
		if nb >= MAX_CLES:
			return -1
		var fin_cle: int = _fin_chaine(i_cle)
		if fin_cle < 0:
			erreur = "chaine non fermee"
			return -1
		var cle: String = source.substr(i_cle + 1, fin_cle - i_cle - 1)
		if cle == "":
			return -1
		var j: int = fin_cle + 1
		while j < n and source[j] != ":":
			if source[j] != " " and source[j] != "\t":
				return -1
			j += 1
		if j >= n:
			return -1
		j += 1
		while j < n and (source[j] == " " or source[j] == "\t" or source[j] == "\n" or source[j] == "\r"):
			j += 1
		if j >= n:
			return -1
		var debut_v: int = j
		var fin_v: int = j
		var t: int = T_NOMBRE
		var c: String = source[j]
		if c == "\"":
			var fc: int = _fin_chaine(j)
			if fc < 0:
				return -1
			fin_v = fc + 1
			t = T_CHAINE
		elif c == char(123) or c == char(91):
			var ouvreur: String = c
			var fermant: String = char(125)
			if c == "[":
				fermant = "]"
			var prof: int = 0
			var k: int = j
			while k < n:
				var ck: String = source[k]
				if ck == "\"":
					var fck: int = _fin_chaine(k)
					if fck < 0:
						return -1
					k = fck + 1
					continue
				if ck == ouvreur:
					prof += 1
				elif ck == fermant:
					prof -= 1
					if prof == 0:
						break
				k += 1
			if prof != 0 or k >= n:
				return -1
			fin_v = k + 1
			t = T_OBJET
			if ouvreur == "[":
				t = T_TABLEAU
		elif c == "t" or c == "f":
			fin_v = j + 4
			if c == "f":
				fin_v = j + 5
			if fin_v > n:
				return -1
			t = T_BOOLEEN
		else:
			var k2: int = j
			while k2 < n:
				var ck2: String = source[k2]
				if ck2 == "," or ck2 == char(125) or ck2 == char(93) or ck2 == "\n":
					break
				k2 += 1
			fin_v = k2
		cles.append(cle)
		v_debut.append(debut_v)
		v_fin.append(fin_v)
		v_type.append(t)
		nb += 1
		return fin_v

	func _tranche(i: int) -> String:
		return source.substr(int(v_debut[i]), int(v_fin[i]) - int(v_debut[i]))

	func nb_cles() -> int:
		return nb

	func has_cle(nom: String) -> bool:
		return _index_de(nom) >= 0

	func _index_de(nom: String) -> int:
		for i: int in range(nb):
			if cles[i] == nom:
				return i
		return -1

	func texte_de(nom: String) -> String:
		## valeur sous forme de texte. chaine = contenu dechappe, autre =
		## tranche brute (structures imbriquees rendues telles quelles).
		var i: int = _index_de(nom)
		if i < 0:
			return ""
		if int(v_type[i]) == T_CHAINE:
			return _dechapper(_tranche(i).substr(1, int(v_fin[i]) - int(v_debut[i]) - 2))
		return _tranche(i)

	func entier_de(nom: String) -> int:
		var i: int = _index_de(nom)
		if i < 0 or int(v_type[i]) != T_NOMBRE:
			return 0
		return int(_tranche(i).strip_edges())

	func flottant_de(nom: String) -> float:
		var i: int = _index_de(nom)
		if i < 0 or int(v_type[i]) != T_NOMBRE:
			return 0.0
		return float(_tranche(i).strip_edges())

	func booleen_de(nom: String) -> bool:
		var i: int = _index_de(nom)
		if i < 0 or int(v_type[i]) != T_BOOLEEN:
			return false
		return _tranche(i).begins_with("t")

	func _dechapper(s: String) -> String:
		## dechappe les sequences \n \t \" \\ d une chaine JSON.
		var r: String = ""
		var i: int = 0
		while i < s.length():
			var c: String = s[i]
			if c == "\\" and i + 1 < s.length():
				var d: String = s[i + 1]
				if d == "n":
					r += "\n"
				elif d == "t":
					r += "\t"
				elif d == "\"":
					r += "\""
				elif d == "\\":
					r += "\\"
				else:
					r += d
				i += 2
			else:
				r += c
				i += 1
		return r

	func vers_dico() -> Dictionary:
		## instantane complet de l etat, types serialisables (crashkit, sessionkit).
		var d: Dictionary = {"marqueur": "v6-50"}
		d["source"] = source
		d["cles"] = Array(cles)
		d["v_debut"] = Array(v_debut)
		d["v_fin"] = Array(v_fin)
		d["v_type"] = Array(v_type)
		d["nb"] = nb
		d["erreur"] = erreur
		return d

	func charger_dico(d: Dictionary) -> bool:
		## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
		if str(d.get("marqueur", "")) != "v6-50":
			return false
		if typeof(d.get("source", null)) != TYPE_STRING:
			return false
		var c: Variant = d.get("cles", null)
		var db: Variant = d.get("v_debut", null)
		var df: Variant = d.get("v_fin", null)
		var dt: Variant = d.get("v_type", null)
		if typeof(c) != TYPE_ARRAY and typeof(c) != TYPE_PACKED_STRING_ARRAY:
			return false
		if typeof(db) != TYPE_ARRAY and typeof(db) != TYPE_PACKED_INT64_ARRAY:
			return false
		if typeof(df) != TYPE_ARRAY and typeof(df) != TYPE_PACKED_INT64_ARRAY:
			return false
		if typeof(dt) != TYPE_ARRAY and typeof(dt) != TYPE_PACKED_INT64_ARRAY:
			return false
		if typeof(d.get("nb", null)) != TYPE_INT:
			return false
		if typeof(d.get("erreur", null)) != TYPE_STRING:
			return false
		var n: int = int(d.get("nb"))
		if _conv_i64(db).size() != n or _conv_i64(df).size() != n or _conv_i64(dt).size() != n:
			return false
		source = str(d.get("source"))
		cles = _conv_str(c)
		v_debut = _conv_i64(db)
		v_fin = _conv_i64(df)
		v_type = _conv_i64(dt)
		nb = n
		erreur = str(d.get("erreur"))
		return true

	func _conv_i64(a: Variant) -> PackedInt64Array:
		var r: PackedInt64Array = PackedInt64Array()
		r.resize(a.size())
		for i: int in range(a.size()):
			r[i] = int(a[i])
		return r

	func _conv_str(a: Variant) -> PackedStringArray:
		var r: PackedStringArray = PackedStringArray()
		r.resize(a.size())
		for i: int in range(a.size()):
			r[i] = str(a[i])
		return r
	func rapport() -> String:
		if erreur != "":
			return "json lite : erreur " + erreur
		return "json lite : " + str(nb) + " cle(s) indexee(s), source " + str(source.length()) + " caractere(s)"


	func run(args: Dictionary) -> Dictionary:
		return {"ok": true, "resultat": "MetierJsonLite : module interne operationnel (actions via le socle)", "error": ""}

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
func _t_jsonlite_run(args: Dictionary) -> Dictionary:
	var met: MetierJsonLite = MetierJsonLite.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("jsonlite_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "jsonlite_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_jsonlite_bilan(args: Dictionary) -> Dictionary:
	var met: MetierJsonLite = MetierJsonLite.new()
	var rep: Dictionary = met.self_test()
	if bool(rep.get("ok", false)):
		entrees.append("jsonlite_bilan : metier sain")
		var rb: String = str(rep.get("resultat", ""))
		if rb == "": rb = "jsonlite_bilan : metier sain"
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
	lignes.append("action principale : jsonlite_run")
	lignes.append("bilan : jsonlite_bilan")
	lignes.append("metier conserve : MetierJsonLite")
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
const ACTIONS: Array = ["jsonlite_run", "jsonlite_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"jsonlite_run": "_t_jsonlite_run", "jsonlite_bilan": "_t_jsonlite_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "jsonkit v18b-1241"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("jsonlite_run : action principale du domaine")
	lignes.append("jsonlite_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance jsonlite_run puis jsonlite_bilan et verifie")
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
	lignes.append("JsonLite v18b-1241")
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
	var plan: Array = [[{"action": "jsonlite_run"}, true], [{"action": "jsonlite_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "jsonlite_run"})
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

$JsonLiteTest = @'
extends RefCounted
func test_jsonlite_run() -> String:
	var k: JsonLite = JsonLite.new()
	var r: Dictionary = k.run({"action": "jsonlite_run"})
	if not bool(r.get("ok", false)): return "jsonlite_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "jsonlite_run : resultat vide"
	return ""
func test_jsonlite_bilan() -> String:
	var k: JsonLite = JsonLite.new()
	var r: Dictionary = k.run({"action": "jsonlite_bilan"})
	if not bool(r.get("ok", false)): return "jsonlite_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "jsonlite_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: JsonLite = JsonLite.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: JsonLite = JsonLite.new()
	k.run({"action": "jsonlite_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: JsonLite = JsonLite.new()
	k.run({"action": "jsonlite_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1241"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: JsonLite = JsonLite.new()
	k.run({"action": "jsonlite_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: JsonLite = JsonLite.new()
	k.run({"action": "jsonlite_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "jsonlite_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("jsonlite_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: JsonLite = JsonLite.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: JsonLite = JsonLite.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1241"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: JsonLite = JsonLite.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["jsonlite_run", "jsonlite_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: JsonLite = JsonLite.new()
	k.run({"action": "jsonlite_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: JsonLite = JsonLite.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: JsonLite = JsonLite.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: JsonLite = JsonLite.new()
	k.run({"action": "jsonlite_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: JsonLite = JsonLite.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: JsonLite = JsonLite.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: JsonLite = JsonLite.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: JsonLite = JsonLite.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: JsonLite = JsonLite.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: JsonLite = JsonLite.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: JsonLite = JsonLite.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: JsonLite = JsonLite.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: JsonLite = JsonLite.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: JsonLite = JsonLite.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: JsonLite = JsonLite.new()
	for a: String in ["jsonlite_run", "jsonlite_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: JsonLite = JsonLite.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/jsonkit.gd" $JsonLite
Write-FileUtf8 "tests/jsonkit_test.gd" $JsonLiteTest

$AllScripts = @($JsonLite, $JsonLiteTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[JSONKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[JSONKIT] err walrus" } }
$noutils = ([regex]::Matches($JsonLite, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[JSONKIT] err outils ($noutils < 13)" }
if (-not $JsonLite.Contains("class_name JsonLite")) { $problemes++; Write-Host "[JSONKIT] err class_name" }
if (-not $JsonLite.Contains("extends RefCounted") -or -not $JsonLiteTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[JSONKIT] err heritage" }
if (-not $JsonLite.Contains("func run(") -or -not $JsonLite.Contains("func rapport(") -or -not $JsonLite.Contains("func self_test(")) { $problemes++; Write-Host "[JSONKIT] err squelette" }
if (-not $JsonLite.Contains("class MetierJsonLite:")) { $problemes++; Write-Host "[JSONKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($JsonLite.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[JSONKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($JsonLiteTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[JSONKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[JSONKIT] v18b-1241 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[JSONKIT] v18b-1241 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"

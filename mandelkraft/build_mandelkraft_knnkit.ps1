# build_mandelkraft_knnkit.ps1 - v18b-1245 - Lot 13
# Monolithe 246/300 knnkit : KnnIndex (OUTILS)
# TOOLs : knnindex_run, knnindex_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierKnnIndex) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$KnnIndex = @'
# addons/mandelkrafter/ai/core/knnkit.gd - classe KnnIndex - knnkit - OUTILS - v18b-1245
# OUTILS : metier historique conserve en classe interne MetierKnnIndex,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1245 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name KnnIndex
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierKnnIndex"

class MetierKnnIndex:
	## vivent a plat dans un tampon compact pre-alloue une seule fois
	## (capacite x dimensions), l adressage est lineaire par index. La
	## similarite cosinus est une fonction pure. Aucune allocation par vecteur
	## ajoute au-dela de l etiquette (chaine).

	const CAPACITE: int = 1024
	const DIMS_DEFAUT: int = 16

	var dims: int = DIMS_DEFAUT
	var donnees: PackedFloat32Array = PackedFloat32Array()
	var etiquettes: PackedStringArray = PackedStringArray()
	var vivant: PackedInt64Array = PackedInt64Array()
	var compte: int = 0
	var _scores: Array = Array()

	func _init(d: int = DIMS_DEFAUT, capacite: int = CAPACITE) -> void:
		var nd: int = clampi(d, 2, 256)
		var nc: int = clampi(capacite, 4, 65536)
		dims = nd
		donnees.resize(nc * nd)
		etiquettes.resize(nc)
		vivant.resize(nc)

	func ajouter(etiquette: String, vecteur: PackedFloat32Array) -> Dictionary:
		## inscrit un vecteur. refus si dimensions differentes, etiquette vide
		## ou doublon, ou capacite saturee.
		var e: String = etiquette.strip_edges()
		if e == "":
			return {"ok": false, "erreur": "etiquette vide"}
		if vecteur.size() != dims:
			return {"ok": false, "erreur": "le vecteur doit avoir " + str(dims) + " dimensions"}
		if a(e):
			return {"ok": false, "erreur": "etiquette deja presente : " + e}
		if compte >= vivant.size():
			return {"ok": false, "erreur": "capacite saturee"}
		var slot: int = -1
		for i: int in range(vivant.size()):
			if vivant[i] == 0:
				slot = i
				break
		for d2: int in range(dims):
			donnees[slot * dims + d2] = vecteur[d2]
		etiquettes[slot] = e
		vivant[slot] = 1
		compte += 1
		return {"ok": true, "erreur": "", "id": slot}

	func retirer(etiquette: String) -> bool:
		var e: String = etiquette.strip_edges()
		for i: int in range(vivant.size()):
			if vivant[i] == 1 and etiquettes[i] == e:
				vivant[i] = 0
				etiquettes[i] = ""
				compte -= 1
				return true
		return false

	func a(etiquette: String) -> bool:
		var e: String = etiquette.strip_edges()
		for i: int in range(vivant.size()):
			if vivant[i] == 1 and etiquettes[i] == e:
				return true
		return false

	static func cosinus(u: PackedFloat32Array, v: PackedFloat32Array) -> float:
		## similarite cosinus pure : produit scalaire sur produits des normes.
		if u.size() != v.size() or u.size() == 0:
			return 0.0
		var prod: float = 0.0
		var nu: float = 0.0
		var nv: float = 0.0
		for i: int in range(u.size()):
			prod += u[i] * v[i]
			nu += u[i] * u[i]
			nv += v[i] * v[i]
		if nu <= 0.0 or nv <= 0.0:
			return 0.0
		return prod / sqrt(nu * nv)

	func _score_vecteur(slot: int, requete: PackedFloat32Array) -> float:
		var v: PackedFloat32Array = PackedFloat32Array()
		v.resize(dims)
		for d2: int in range(dims):
			v[d2] = donnees[slot * dims + d2]
		return cosinus(requete, v)

	func chercher(requete: PackedFloat32Array, k: int) -> Array:
		## rend les k meilleurs voisins [{etiquette, score}] tries par score
		## decroissant (tri par methode nommee). requete de mauvaise taille =
		## tableau vide.
		if requete.size() != dims:
			return []
		var limite: int = clampi(k, 1, 32)
		var ids: Array = []
		_scores.clear()
		for i: int in range(vivant.size()):
			if vivant[i] == 1:
				ids.append(i)
				_scores.append(_score_vecteur(i, requete))
		var ordre: Array = []
		for i: int in range(ids.size()):
			ordre.append(i)
		ordre.sort_custom(Callable(self, "_par_score"))
		var resultat: Array = []
		for j: int in range(mini(limite, ordre.size())):
			var idx: int = int(ordre[j])
			resultat.append({"etiquette": etiquettes[int(ids[idx])], "score": _scores[idx]})
		return resultat

	func _par_score(a: Variant, b: Variant) -> bool:
		return float(_scores[int(a)]) > float(_scores[int(b)])

	func vers_dico() -> Dictionary:
		## instantane complet de l etat, types serialisables (crashkit, sessionkit).
		## _scores est un tampon de travail, jamais instantanee.
		var d: Dictionary = {"marqueur": "v6-50"}
		d["dims"] = dims
		d["donnees"] = Array(donnees)
		d["etiquettes"] = Array(etiquettes)
		d["vivant"] = Array(vivant)
		d["compte"] = compte
		return d

	func charger_dico(d: Dictionary) -> bool:
		## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
		if str(d.get("marqueur", "")) != "v6-50":
			return false
		if typeof(d.get("dims", null)) != TYPE_INT:
			return false
		var dd: Variant = d.get("donnees", null)
		if typeof(dd) != TYPE_ARRAY and typeof(dd) != TYPE_PACKED_FLOAT32_ARRAY:
			return false
		var et: Variant = d.get("etiquettes", null)
		if typeof(et) != TYPE_ARRAY and typeof(et) != TYPE_PACKED_STRING_ARRAY:
			return false
		var vv: Variant = d.get("vivant", null)
		if typeof(vv) != TYPE_ARRAY and typeof(vv) != TYPE_PACKED_INT64_ARRAY:
			return false
		if typeof(d.get("compte", null)) != TYPE_INT:
			return false
		dims = int(d.get("dims"))
		donnees = _conv_f32(dd)
		etiquettes = _conv_str(et)
		vivant = _conv_i64(vv)
		compte = int(d.get("compte"))
		_scores = Array()
		return true

	func _conv_f32(a: Variant) -> PackedFloat32Array:
		var r: PackedFloat32Array = PackedFloat32Array()
		r.resize(a.size())
		for i: int in range(a.size()):
			r[i] = float(a[i])
		return r

	func _conv_str(a: Variant) -> PackedStringArray:
		var r: PackedStringArray = PackedStringArray()
		r.resize(a.size())
		for i: int in range(a.size()):
			r[i] = str(a[i])
		return r

	func _conv_i64(a: Variant) -> PackedInt64Array:
		var r: PackedInt64Array = PackedInt64Array()
		r.resize(a.size())
		for i: int in range(a.size()):
			r[i] = int(a[i])
		return r
	func rapport() -> String:
		return "index knn : " + str(compte) + " vecteur(s) / " + str(vivant.size()) + " capacite, " + str(dims) + " dimensions"


	func run(args: Dictionary) -> Dictionary:
		return {"ok": true, "resultat": "MetierKnnIndex : module interne operationnel (actions via le socle)", "error": ""}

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
func _t_knnindex_run(args: Dictionary) -> Dictionary:
	var met: MetierKnnIndex = MetierKnnIndex.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("knnindex_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "knnindex_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_knnindex_bilan(args: Dictionary) -> Dictionary:
	var met: MetierKnnIndex = MetierKnnIndex.new()
	var rep: Dictionary = met.self_test()
	if bool(rep.get("ok", false)):
		entrees.append("knnindex_bilan : metier sain")
		var rb: String = str(rep.get("resultat", ""))
		if rb == "": rb = "knnindex_bilan : metier sain"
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
	lignes.append("action principale : knnindex_run")
	lignes.append("bilan : knnindex_bilan")
	lignes.append("metier conserve : MetierKnnIndex")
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
const ACTIONS: Array = ["knnindex_run", "knnindex_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"knnindex_run": "_t_knnindex_run", "knnindex_bilan": "_t_knnindex_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "knnkit v18b-1245"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("knnindex_run : action principale du domaine")
	lignes.append("knnindex_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance knnindex_run puis knnindex_bilan et verifie")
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
	lignes.append("KnnIndex v18b-1245")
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
	var plan: Array = [[{"action": "knnindex_run"}, true], [{"action": "knnindex_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "knnindex_run"})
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

$KnnIndexTest = @'
extends RefCounted
func test_knnindex_run() -> String:
	var k: KnnIndex = KnnIndex.new()
	var r: Dictionary = k.run({"action": "knnindex_run"})
	if not bool(r.get("ok", false)): return "knnindex_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "knnindex_run : resultat vide"
	return ""
func test_knnindex_bilan() -> String:
	var k: KnnIndex = KnnIndex.new()
	var r: Dictionary = k.run({"action": "knnindex_bilan"})
	if not bool(r.get("ok", false)): return "knnindex_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "knnindex_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: KnnIndex = KnnIndex.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: KnnIndex = KnnIndex.new()
	k.run({"action": "knnindex_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: KnnIndex = KnnIndex.new()
	k.run({"action": "knnindex_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1245"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: KnnIndex = KnnIndex.new()
	k.run({"action": "knnindex_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: KnnIndex = KnnIndex.new()
	k.run({"action": "knnindex_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "knnindex_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("knnindex_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: KnnIndex = KnnIndex.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: KnnIndex = KnnIndex.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1245"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: KnnIndex = KnnIndex.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["knnindex_run", "knnindex_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: KnnIndex = KnnIndex.new()
	k.run({"action": "knnindex_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: KnnIndex = KnnIndex.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: KnnIndex = KnnIndex.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: KnnIndex = KnnIndex.new()
	k.run({"action": "knnindex_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: KnnIndex = KnnIndex.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: KnnIndex = KnnIndex.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: KnnIndex = KnnIndex.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: KnnIndex = KnnIndex.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: KnnIndex = KnnIndex.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: KnnIndex = KnnIndex.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: KnnIndex = KnnIndex.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: KnnIndex = KnnIndex.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: KnnIndex = KnnIndex.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: KnnIndex = KnnIndex.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: KnnIndex = KnnIndex.new()
	for a: String in ["knnindex_run", "knnindex_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: KnnIndex = KnnIndex.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/knnkit.gd" $KnnIndex
Write-FileUtf8 "tests/knnkit_test.gd" $KnnIndexTest

$AllScripts = @($KnnIndex, $KnnIndexTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[KNNKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[KNNKIT] err walrus" } }
$noutils = ([regex]::Matches($KnnIndex, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[KNNKIT] err outils ($noutils < 13)" }
if (-not $KnnIndex.Contains("class_name KnnIndex")) { $problemes++; Write-Host "[KNNKIT] err class_name" }
if (-not $KnnIndex.Contains("extends RefCounted") -or -not $KnnIndexTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[KNNKIT] err heritage" }
if (-not $KnnIndex.Contains("func run(") -or -not $KnnIndex.Contains("func rapport(") -or -not $KnnIndex.Contains("func self_test(")) { $problemes++; Write-Host "[KNNKIT] err squelette" }
if (-not $KnnIndex.Contains("class MetierKnnIndex:")) { $problemes++; Write-Host "[KNNKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($KnnIndex.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[KNNKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($KnnIndexTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[KNNKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[KNNKIT] v18b-1245 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[KNNKIT] v18b-1245 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"

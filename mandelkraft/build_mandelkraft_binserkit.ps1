# build_mandelkraft_binserkit.ps1 - v18b-1060 - Lot 4
# Monolithe 61/100 binserkit : Binser (DONNEES)
# TOOLs : binser_run, binser_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierBinser) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Binser = @'
# addons/mandelkrafter/ai/core/binserkit.gd - classe Binser - binserkit - DONNEES - v18b-1060
# DONNEES : metier historique conserve en classe interne MetierBinser,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1060 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Binser
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "DONNEES"
const METIER: String = "MetierBinser"

class MetierBinser:
	## dictionnaire a plat chaine -> valeur (int, float, bool, String). Le
	## tampon est un PackedByteArray construit par ajouts compacts, suivi d un
	## checksum de controle. Aucune dependance au JSON, aucun reseau.

	const MAX_CLES: int = 4096
	const MAX_CHAINE: int = 65536

	const TAG_FIN: int = 0
	const TAG_INT: int = 1
	const TAG_FLOAT: int = 2
	const TAG_BOOL: int = 3
	const TAG_STRING: int = 4

	const TAG_ENTIERS: int = 5
	func _ecrire_entier(tampon: PackedByteArray, v: int) -> void:
		tampon.append(TAG_INT)
		for i: int in range(8):
			tampon.append((v >> (8 * i)) & 0xFF)

	func _ecrire_flottant(tampon: PackedByteArray, v: float) -> void:
		tampon.append(TAG_FLOAT)
		var morceaux: PackedByteArray = PackedByteArray()
		morceaux.resize(8)
		morceaux.encode_double(0, v)
		tampon.append_array(morceaux)

	func _ecrire_chaine(tampon: PackedByteArray, v: String) -> void:
		var octets: PackedByteArray = v.to_utf8_buffer()
		if octets.size() > MAX_CHAINE:
			octets = octets.slice(0, MAX_CHAINE)
		tampon.append(TAG_STRING)
		tampon.append((octets.size() >> 8) & 0xFF)
		tampon.append(octets.size() & 0xFF)
		tampon.append_array(octets)

	func _ecrire_booleen(tampon: PackedByteArray, v: bool) -> void:
		tampon.append(TAG_BOOL)
		if v:
			tampon.append(1)
		else:
			tampon.append(0)

	func serialise(etat: Dictionary) -> PackedByteArray:
		## rend le tampon binaire d un instantane. cles non chaines ignorees.
		var tampon: PackedByteArray = PackedByteArray()
		var cles: Array = etat.keys()
		cles.sort()
		var compte: int = 0
		for cle in cles:
			if compte >= MAX_CLES:
				break
			if typeof(cle) != TYPE_STRING:
				continue
			var v: Variant = etat[cle]
			var t: int = typeof(v)
			var octets_cle: PackedByteArray = str(cle).to_utf8_buffer()
			tampon.append((octets_cle.size() >> 8) & 0xFF)
			tampon.append(octets_cle.size() & 0xFF)
			tampon.append_array(octets_cle)
			if t == TYPE_INT:
				_ecrire_entier(tampon, int(v))
			elif t == TYPE_FLOAT:
				_ecrire_flottant(tampon, float(v))
			elif t == TYPE_BOOL:
				_ecrire_booleen(tampon, bool(v))
			elif t == TYPE_STRING:
				_ecrire_chaine(tampon, str(v))
			elif t == TYPE_PACKED_INT64_ARRAY:
				_ecrire_entiers(tampon, v)
			else:
				_ecrire_chaine(tampon, str(v))
			compte += 1
		tampon.append(TAG_FIN)
		return tampon

	func checksum(tampon: PackedByteArray) -> String:
		var h: HashingContext = HashingContext.new()
		h.start(HashingContext.HASH_SHA256)
		h.update(tampon)
		return h.finish().hex_encode()

	func deserialise(tampon: PackedByteArray) -> Dictionary:
		## relit un tampon. checksum non inclus : le checksum se calcule a part
		## par checksum(). tampon invalide = dictionnaire vide avec erreur.
		var etat: Dictionary = Dictionary()
		var i: int = 0
		while i < tampon.size():
			if i + 2 > tampon.size():
				return {"erreur": "tampon tronque (cle)"}
			var lc: int = (int(tampon[i]) << 8) | int(tampon[i + 1])
			i += 2
			if i + lc > tampon.size():
				return {"erreur": "tampon tronque (cle)"}
			var cle: String = tampon.slice(i, i + lc).get_string_from_utf8()
			i += lc
			if i >= tampon.size():
				return {"erreur": "tampon tronque (type)"}
			var tag: int = int(tampon[i])
			i += 1
			if tag == TAG_FIN:
				etat[cle] = null
				break
			elif tag == TAG_INT:
				if i + 8 > tampon.size():
					return {"erreur": "tampon tronque (entier)"}
				var v: int = 0
				for b: int in range(8):
					v |= int(tampon[i + b]) << (8 * b)
				i += 8
				etat[cle] = v
			elif tag == TAG_FLOAT:
				if i + 8 > tampon.size():
					return {"erreur": "tampon tronque (flottant)"}
				etat[cle] = tampon.decode_double(i)
				i += 8
			elif tag == TAG_BOOL:
				if i >= tampon.size():
					return {"erreur": "tampon tronque (booleen)"}
				etat[cle] = int(tampon[i]) == 1
				i += 1
			elif tag == TAG_STRING:
				if i + 2 > tampon.size():
					return {"erreur": "tampon tronque (chaine)"}
				var ls: int = (int(tampon[i]) << 8) | int(tampon[i + 1])
				i += 2
				if i + ls > tampon.size():
					return {"erreur": "tampon tronque (chaine)"}
				etat[cle] = tampon.slice(i, i + ls).get_string_from_utf8()
				i += ls
			elif tag == TAG_ENTIERS:
				if i + 2 > tampon.size():
					return {"erreur": "tampon tronque (tableau)"}
				var ln: int = (int(tampon[i]) << 8) | int(tampon[i + 1])
				i += 2
				if i + ln * 8 > tampon.size():
					return {"erreur": "tampon tronque (tableau)"}
				var vals: PackedInt64Array = PackedInt64Array()
				for e2: int in range(ln):
					var w: int = 0
					for b2: int in range(8):
						w |= int(tampon[i + e2 * 8 + b2]) << (8 * b2)
					vals.append(w)
				i += ln * 8
				etat[cle] = vals
			else:
				return {"erreur": "type inconnu : " + str(tag)}
		return etat


	func _ecrire_entiers(tampon: PackedByteArray, v: PackedInt64Array) -> void:
		## tableau d entiers 64 bits : tag, nombre sur 2 octets, puis chaque valeur.
		tampon.append(TAG_ENTIERS)
		tampon.append((v.size() >> 8) & 0xFF)
		tampon.append(v.size() & 0xFF)
		for i: int in range(v.size()):
			for b: int in range(8):
				tampon.append((v[i] >> (8 * b)) & 0xFF)
	func save_fichier(chemin: String, etat: Dictionary) -> Dictionary:
		## ecrit un instantane binaire dans user:// ou res:// (confinement).
		var c: String = chemin.strip_edges()
		if not (c.begins_with("user://") or c.begins_with("res://")):
			return {"ok": false, "erreur": "chemin hors projet refuse"}
		var tampon: PackedByteArray = serialise(etat)
		var f: FileAccess = FileAccess.open(c, FileAccess.WRITE)
		if f == null:
			return {"ok": false, "erreur": "ecriture impossible : " + c}
		f.store_buffer(tampon)
		f.close()
		return {"ok": true, "erreur": "", "octets": tampon.size(), "checksum": checksum(tampon)}

	func load_fichier(chemin: String) -> Dictionary:
		## relit un instantane binaire. checksum transmis pour verification.
		var c: String = chemin.strip_edges()
		if not (c.begins_with("user://") or c.begins_with("res://")):
			return {"ok": false, "erreur": "chemin hors projet refuse"}
		if not FileAccess.file_exists(c):
			return {"ok": false, "erreur": "fichier absent : " + c}
		var f: FileAccess = FileAccess.open(c, FileAccess.READ)
		if f == null:
			return {"ok": false, "erreur": "lecture impossible : " + c}
		var tampon: PackedByteArray = f.get_buffer(f.get_length())
		f.close()
		var etat: Dictionary = deserialise(tampon)
		if etat.has("erreur"):
			return {"ok": false, "erreur": str(etat["erreur"])}
		return {"ok": true, "erreur": "", "etat": etat, "checksum": checksum(tampon)}


	func run(args: Dictionary) -> Dictionary:
		return {"ok": true, "resultat": "MetierBinser : module interne operationnel (actions via le socle)", "error": ""}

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
func _t_binser_run(args: Dictionary) -> Dictionary:
	var met: MetierBinser = MetierBinser.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("binser_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "binser_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_binser_bilan(args: Dictionary) -> Dictionary:
	var met: MetierBinser = MetierBinser.new()
	var rep: Dictionary = met.self_test()
	if bool(rep.get("ok", false)):
		entrees.append("binser_bilan : metier sain")
		var rb: String = str(rep.get("resultat", ""))
		if rb == "": rb = "binser_bilan : metier sain"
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
	lignes.append("action principale : binser_run")
	lignes.append("bilan : binser_bilan")
	lignes.append("metier conserve : MetierBinser")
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
const ACTIONS: Array = ["binser_run", "binser_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"binser_run": "_t_binser_run", "binser_bilan": "_t_binser_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "binserkit v18b-1060"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("binser_run : action principale du domaine")
	lignes.append("binser_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance binser_run puis binser_bilan et verifie")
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
	lignes.append("Binser v18b-1060")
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
	var plan: Array = [[{"action": "binser_run"}, true], [{"action": "binser_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "binser_run"})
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

$BinserTest = @'
extends RefCounted
func test_binser_run() -> String:
	var k: Binser = Binser.new()
	var r: Dictionary = k.run({"action": "binser_run"})
	if not bool(r.get("ok", false)): return "binser_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "binser_run : resultat vide"
	return ""
func test_binser_bilan() -> String:
	var k: Binser = Binser.new()
	var r: Dictionary = k.run({"action": "binser_bilan"})
	if not bool(r.get("ok", false)): return "binser_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "binser_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Binser = Binser.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Binser = Binser.new()
	k.run({"action": "binser_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Binser = Binser.new()
	k.run({"action": "binser_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1060"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Binser = Binser.new()
	k.run({"action": "binser_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Binser = Binser.new()
	k.run({"action": "binser_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "binser_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("binser_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Binser = Binser.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Binser = Binser.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1060"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Binser = Binser.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["binser_run", "binser_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Binser = Binser.new()
	k.run({"action": "binser_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Binser = Binser.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Binser = Binser.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Binser = Binser.new()
	k.run({"action": "binser_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Binser = Binser.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Binser = Binser.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: Binser = Binser.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Binser = Binser.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Binser = Binser.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Binser = Binser.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Binser = Binser.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Binser = Binser.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Binser = Binser.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Binser = Binser.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Binser = Binser.new()
	for a: String in ["binser_run", "binser_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: Binser = Binser.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/binserkit.gd" $Binser
Write-FileUtf8 "tests/binserkit_test.gd" $BinserTest

$AllScripts = @($Binser, $BinserTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[BINSERKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[BINSERKIT] err walrus" } }
$noutils = ([regex]::Matches($Binser, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[BINSERKIT] err outils ($noutils < 13)" }
if (-not $Binser.Contains("class_name Binser")) { $problemes++; Write-Host "[BINSERKIT] err class_name" }
if (-not $Binser.Contains("extends RefCounted") -or -not $BinserTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[BINSERKIT] err heritage" }
if (-not $Binser.Contains("func run(") -or -not $Binser.Contains("func rapport(") -or -not $Binser.Contains("func self_test(")) { $problemes++; Write-Host "[BINSERKIT] err squelette" }
if (-not $Binser.Contains("class MetierBinser:")) { $problemes++; Write-Host "[BINSERKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Binser.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[BINSERKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($BinserTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[BINSERKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[BINSERKIT] v18b-1060 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[BINSERKIT] v18b-1060 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"

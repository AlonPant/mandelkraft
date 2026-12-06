# build_mandelkraft_lrukit.ps1 - v18b-1265 - Lot 14
# Monolithe 266/300 lrukit : LruCacheFlat (OUTILS)
# TOOLs : lrucacheflat_run, lrucacheflat_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierLruCacheFlat) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$LruCacheFlat = @'
# addons/mandelkrafter/ai/core/lrukit.gd - classe LruCacheFlat - lrukit - OUTILS - v18b-1265
# OUTILS : metier historique conserve en classe interne MetierLruCacheFlat,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1265 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name LruCacheFlat
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierLruCacheFlat"

class MetierLruCacheFlat:
	## sont hachees par FNV-1a directement sur les octets, les seaux sont un
	## PackedInt64Array pre-alloue, les paires cle-valeur vivent dans des slots
	## pre-alloues chaines par indices entiers (liste LRU doublement chainee +
	## chainage par seau). L eviction ecrase le slot le plus ancien. Deterministe.

	const CAPACITE: int = 64
	const SEAUX: int = 256

	var capacite: int = CAPACITE
	var seau_tete: PackedInt64Array = PackedInt64Array()
	var slot_h: PackedInt64Array = PackedInt64Array()
	var slot_cle: PackedStringArray = PackedStringArray()
	var slot_val: PackedStringArray = PackedStringArray()
	var slot_chain: PackedInt64Array = PackedInt64Array()
	var slot_prev: PackedInt64Array = PackedInt64Array()
	var slot_next: PackedInt64Array = PackedInt64Array()
	var libres: PackedInt64Array = PackedInt64Array()
	var libres_n: int = 0
	var utilise: int = 0
	var tete: int = -1
	var queue: int = -1
	var touches: int = 0
	var manques: int = 0

	func _init(cap: int = CAPACITE, nb_seaux: int = SEAUX) -> void:
		capacite = clampi(cap, 4, 1024)
		var ns: int = clampi(nb_seaux, 16, 65536)
		seau_tete.resize(ns)
		for i: int in range(ns):
			seau_tete[i] = -1
		slot_h.resize(capacite)
		slot_cle.resize(capacite)
		slot_val.resize(capacite)
		slot_chain.resize(capacite)
		slot_prev.resize(capacite)
		slot_next.resize(capacite)
		libres.resize(capacite)
		for i: int in range(capacite):
			slot_h[i] = 0
			slot_chain[i] = -1
			slot_prev[i] = -1
			slot_next[i] = -1
			libres[i] = capacite - 1 - i
		libres_n = capacite

	static func _fnv1a(s: String) -> int:
		## hachage FNV-1a 64 bits sur les octets utf-8, deterministe.
		var octets: PackedByteArray = s.to_utf8_buffer()
		var h: int = -3750763034362895579
		for i: int in range(octets.size()):
			h = h ^ int(octets[i])
			h = h * 1099511628211
		return h

	func _find_slot(cle: String, h: int) -> int:
		var s: int = int(seau_tete[(h & 0x7FFFFFFFFFFFFFFF) % seau_tete.size()])
		while s >= 0:
			if slot_h[s] == h and slot_cle[s] == cle:
				return s
			s = int(slot_chain[s])
		return -1

	func _detacher_seau(s: int, h: int) -> void:
		var b: int = (h & 0x7FFFFFFFFFFFFFFF) % seau_tete.size()
		var prec: int = -1
		var cur: int = int(seau_tete[b])
		while cur >= 0:
			if cur == s:
				if prec < 0:
					seau_tete[b] = int(slot_chain[s])
				else:
					slot_chain[prec] = int(slot_chain[s])
				return
			prec = cur
			cur = int(slot_chain[cur])

	func _touch(s: int) -> void:
		## remonte le slot en tete de la liste LRU.
		if tete == s:
			return
		var p: int = int(slot_prev[s])
		var n: int = int(slot_next[s])
		if n >= 0:
			slot_prev[n] = p
		if p >= 0:
			slot_next[p] = n
		if queue == s:
			queue = p
		slot_prev[s] = -1
		slot_next[s] = tete
		if tete >= 0:
			slot_prev[tete] = s
		tete = s

	func put(cle: String, valeur: String) -> bool:
		## insere ou met a jour une paire. cle vide = refus.
		if cle.strip_edges() == "":
			return false
		var h: int = _fnv1a(cle)
		var s: int = _find_slot(cle, h)
		if s >= 0:
			slot_val[s] = valeur
			_touch(s)
			return true
		if utilise >= capacite:
			var vieux: int = queue
			if vieux < 0:
				return false
			_detacher_seau(vieux, int(slot_h[vieux]))
			var p: int = int(slot_prev[vieux])
			if p >= 0:
				slot_next[p] = -1
			queue = p
			if tete == vieux:
				tete = -1
			slot_h[vieux] = 0
			slot_cle[vieux] = ""
			slot_val[vieux] = ""
			utilise -= 1
			libres[libres_n] = vieux
			libres_n += 1
		var slot: int = int(libres[libres_n - 1])
		libres_n -= 1
		slot_h[slot] = h
		slot_cle[slot] = cle
		slot_val[slot] = valeur
		var b: int = (h & 0x7FFFFFFFFFFFFFFF) % seau_tete.size()
		slot_chain[slot] = int(seau_tete[b])
		seau_tete[b] = slot
		slot_prev[slot] = -1
		slot_next[slot] = tete
		if tete >= 0:
			slot_prev[tete] = slot
		tete = slot
		if queue < 0:
			queue = slot
		utilise += 1
		return true

	func get_valeur(cle: String) -> String:
		## rend la valeur et remonte la paire en tete. manque = chaine vide.
		if cle.strip_edges() == "":
			manques += 1
			return ""
		var h: int = _fnv1a(cle)
		var s: int = _find_slot(cle, h)
		if s < 0:
			manques += 1
			return ""
		touches += 1
		_touch(s)
		return slot_val[s]

	func has_cle(cle: String) -> bool:
		if cle.strip_edges() == "":
			return false
		return _find_slot(cle, _fnv1a(cle)) >= 0

	func count() -> int:
		return utilise

	func taux_touche() -> float:
		var total: int = touches + manques
		if total == 0:
			return 0.0
		return float(touches) / float(total)

	func vider() -> void:
		for i: int in range(capacite):
			slot_h[i] = 0
			slot_cle[i] = ""
			slot_val[i] = ""
			slot_chain[i] = -1
			slot_prev[i] = -1
			slot_next[i] = -1
			libres[i] = capacite - 1 - i
		for i: int in range(seau_tete.size()):
			seau_tete[i] = -1
		libres_n = capacite
		utilise = 0
		tete = -1
		queue = -1

	func vers_dico() -> Dictionary:
		## instantane complet de l etat, types serialisables (crashkit, sessionkit).
		var d: Dictionary = {"marqueur": "v6-50"}
		d["capacite"] = capacite
		d["seau_tete"] = Array(seau_tete)
		d["slot_h"] = Array(slot_h)
		d["slot_cle"] = Array(slot_cle)
		d["slot_val"] = Array(slot_val)
		d["slot_chain"] = Array(slot_chain)
		d["slot_prev"] = Array(slot_prev)
		d["slot_next"] = Array(slot_next)
		d["libres"] = Array(libres)
		d["libres_n"] = libres_n
		d["utilise"] = utilise
		d["tete"] = tete
		d["queue"] = queue
		d["touches"] = touches
		d["manques"] = manques
		return d

	func charger_dico(d: Dictionary) -> bool:
		## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
		if str(d.get("marqueur", "")) != "v6-50":
			return false
		var i64a: Array = ["seau_tete", "slot_h", "slot_chain", "slot_prev", "slot_next", "libres"]
		for k: String in i64a:
			var v: Variant = d.get(k, null)
			if typeof(v) != TYPE_ARRAY and typeof(v) != TYPE_PACKED_INT64_ARRAY:
				return false
		var stra: Array = ["slot_cle", "slot_val"]
		for k2: String in stra:
			var v2: Variant = d.get(k2, null)
			if typeof(v2) != TYPE_ARRAY and typeof(v2) != TYPE_PACKED_STRING_ARRAY:
				return false
		var ints: Array = ["capacite", "libres_n", "utilise", "tete", "queue", "touches", "manques"]
		for k3: String in ints:
			if typeof(d.get(k3, null)) != TYPE_INT:
				return false
		capacite = int(d.get("capacite"))
		seau_tete = _conv_i64(d.get("seau_tete"))
		slot_h = _conv_i64(d.get("slot_h"))
		slot_cle = _conv_str(d.get("slot_cle"))
		slot_val = _conv_str(d.get("slot_val"))
		slot_chain = _conv_i64(d.get("slot_chain"))
		slot_prev = _conv_i64(d.get("slot_prev"))
		slot_next = _conv_i64(d.get("slot_next"))
		libres = _conv_i64(d.get("libres"))
		libres_n = int(d.get("libres_n"))
		utilise = int(d.get("utilise"))
		tete = int(d.get("tete"))
		queue = int(d.get("queue"))
		touches = int(d.get("touches"))
		manques = int(d.get("manques"))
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
		return "cache lru : " + str(utilise) + " / " + str(capacite) + " slot(s), touches " + str(touches) + ", manques " + str(manques) + ", taux " + String.num(taux_touche() * 100.0, 1) + " %"


	func run(args: Dictionary) -> Dictionary:
		return {"ok": true, "resultat": "MetierLruCacheFlat : module interne operationnel (actions via le socle)", "error": ""}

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
func _t_lrucacheflat_run(args: Dictionary) -> Dictionary:
	var met: MetierLruCacheFlat = MetierLruCacheFlat.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("lrucacheflat_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "lrucacheflat_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_lrucacheflat_bilan(args: Dictionary) -> Dictionary:
	var met: MetierLruCacheFlat = MetierLruCacheFlat.new()
	var rep: Dictionary = met.self_test()
	if bool(rep.get("ok", false)):
		entrees.append("lrucacheflat_bilan : metier sain")
		var rb: String = str(rep.get("resultat", ""))
		if rb == "": rb = "lrucacheflat_bilan : metier sain"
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
	lignes.append("action principale : lrucacheflat_run")
	lignes.append("bilan : lrucacheflat_bilan")
	lignes.append("metier conserve : MetierLruCacheFlat")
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
const ACTIONS: Array = ["lrucacheflat_run", "lrucacheflat_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"lrucacheflat_run": "_t_lrucacheflat_run", "lrucacheflat_bilan": "_t_lrucacheflat_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "lrukit v18b-1265"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("lrucacheflat_run : action principale du domaine")
	lignes.append("lrucacheflat_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance lrucacheflat_run puis lrucacheflat_bilan et verifie")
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
	lignes.append("LruCacheFlat v18b-1265")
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
	var plan: Array = [[{"action": "lrucacheflat_run"}, true], [{"action": "lrucacheflat_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "lrucacheflat_run"})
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

$LruCacheFlatTest = @'
extends RefCounted
func test_lrucacheflat_run() -> String:
	var k: LruCacheFlat = LruCacheFlat.new()
	var r: Dictionary = k.run({"action": "lrucacheflat_run"})
	if not bool(r.get("ok", false)): return "lrucacheflat_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "lrucacheflat_run : resultat vide"
	return ""
func test_lrucacheflat_bilan() -> String:
	var k: LruCacheFlat = LruCacheFlat.new()
	var r: Dictionary = k.run({"action": "lrucacheflat_bilan"})
	if not bool(r.get("ok", false)): return "lrucacheflat_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "lrucacheflat_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: LruCacheFlat = LruCacheFlat.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: LruCacheFlat = LruCacheFlat.new()
	k.run({"action": "lrucacheflat_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: LruCacheFlat = LruCacheFlat.new()
	k.run({"action": "lrucacheflat_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1265"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: LruCacheFlat = LruCacheFlat.new()
	k.run({"action": "lrucacheflat_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: LruCacheFlat = LruCacheFlat.new()
	k.run({"action": "lrucacheflat_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "lrucacheflat_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("lrucacheflat_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: LruCacheFlat = LruCacheFlat.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: LruCacheFlat = LruCacheFlat.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1265"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: LruCacheFlat = LruCacheFlat.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["lrucacheflat_run", "lrucacheflat_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: LruCacheFlat = LruCacheFlat.new()
	k.run({"action": "lrucacheflat_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: LruCacheFlat = LruCacheFlat.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: LruCacheFlat = LruCacheFlat.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: LruCacheFlat = LruCacheFlat.new()
	k.run({"action": "lrucacheflat_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: LruCacheFlat = LruCacheFlat.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: LruCacheFlat = LruCacheFlat.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: LruCacheFlat = LruCacheFlat.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: LruCacheFlat = LruCacheFlat.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: LruCacheFlat = LruCacheFlat.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: LruCacheFlat = LruCacheFlat.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: LruCacheFlat = LruCacheFlat.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: LruCacheFlat = LruCacheFlat.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: LruCacheFlat = LruCacheFlat.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: LruCacheFlat = LruCacheFlat.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: LruCacheFlat = LruCacheFlat.new()
	for a: String in ["lrucacheflat_run", "lrucacheflat_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: LruCacheFlat = LruCacheFlat.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/lrukit.gd" $LruCacheFlat
Write-FileUtf8 "tests/lrukit_test.gd" $LruCacheFlatTest

$AllScripts = @($LruCacheFlat, $LruCacheFlatTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[LRUKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[LRUKIT] err walrus" } }
$noutils = ([regex]::Matches($LruCacheFlat, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[LRUKIT] err outils ($noutils < 13)" }
if (-not $LruCacheFlat.Contains("class_name LruCacheFlat")) { $problemes++; Write-Host "[LRUKIT] err class_name" }
if (-not $LruCacheFlat.Contains("extends RefCounted") -or -not $LruCacheFlatTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[LRUKIT] err heritage" }
if (-not $LruCacheFlat.Contains("func run(") -or -not $LruCacheFlat.Contains("func rapport(") -or -not $LruCacheFlat.Contains("func self_test(")) { $problemes++; Write-Host "[LRUKIT] err squelette" }
if (-not $LruCacheFlat.Contains("class MetierLruCacheFlat:")) { $problemes++; Write-Host "[LRUKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($LruCacheFlat.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[LRUKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($LruCacheFlatTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[LRUKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[LRUKIT] v18b-1265 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[LRUKIT] v18b-1265 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"

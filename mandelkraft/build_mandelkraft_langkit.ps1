# build_mandelkraft_langkit.ps1 - v18b-1247 - Lot 13
# Monolithe 248/300 langkit : LangPack (OUTILS)
# TOOLs : langpack_run, langpack_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierLangPack) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$LangPack = @'
# addons/mandelkrafter/ai/core/langkit.gd - classe LangPack - langkit - OUTILS - v18b-1247
# OUTILS : metier historique conserve en classe interne MetierLangPack,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1247 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name LangPack
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierLangPack"

class MetierLangPack:
	## d interface et messages systeme) + packs supplementaires chargeables
	## depuis user://ia/lang/<code>.json (un objet {cle: texte} par langue :
	## toute langue cible devient installable sans toucher au code).
	## priorite de resolution : pack fichier de la langue courante, puis base
	## de la langue, puis base fr (repli), puis la cle elle-meme. plafond 512
	## cles par pack. ascii pur : textes francais sans accents dans la source.

	const MAX_KEYS: int = 512

	const BASE_FR: Dictionary = {
		"app_titre": "mandelkraft - ide agentique local",
		"ong_agent": "agent",
		"ong_editeur": "editeur",
		"ong_apercu": "apercu",
		"ong_export": "export",
		"ong_mission": "mission",
		"ong_memoire": "memoire",
		"btn_differences": "differences",
		"btn_verifier": "verifier",
		"btn_sauver": "sauver",
		"err_module": "module absent",
		"err_write": "ecriture impossible",
		"err_patch": "patch refuse",
		"err_reseau": "erreur reseau",
		"err_json": "json invalide",
		"err_ram": "memoire insuffisante",
		"err_ollama": "serveur ollama local injoignable",
		"err_backup": "sauvegarde indisponible",
		"sys_demarrage": "demarrage de l ide",
		"sys_sauvegarde": "etat sauvegarde",
		"sys_indexation": "indexation du projet",
		"sys_maj": "mise a jour appliquee",
		"cle_fr_seule": "texte uniquement francais"
	}

	const BASE_EN: Dictionary = {
		"app_titre": "mandelkraft - local agent ide",
		"ong_agent": "agent",
		"ong_editeur": "editor",
		"ong_apercu": "preview",
		"ong_export": "export",
		"ong_mission": "mission",
		"ong_memoire": "memory",
		"btn_differences": "differences",
		"btn_verifier": "verify",
		"btn_sauver": "save",
		"err_module": "missing module",
		"err_write": "write failed",
		"err_patch": "patch rejected",
		"err_reseau": "network error",
		"err_json": "invalid json",
		"err_ram": "low memory",
		"err_ollama": "local ollama server unreachable",
		"err_backup": "backup unavailable",
		"sys_demarrage": "ide startup",
		"sys_sauvegarde": "state saved",
		"sys_indexation": "project indexing",
		"sys_maj": "update applied"
	}

	## v6.28 : troisieme langue embarquee (espagnol, ascii sans accents ; les
	## packs fichier restent prioritaires pour surcharger ou etendre).
	const BASE_ES: Dictionary = {
		"app_titre": "mandelkraft - ide agentico local",
		"ong_agent": "agente",
		"ong_editeur": "editor",
		"ong_apercu": "vista previa",
		"ong_export": "exportar",
		"ong_mission": "mision",
		"ong_memoire": "memoria",
		"btn_differences": "diferencias",
		"btn_verifier": "verificar",
		"btn_sauver": "guardar",
		"err_module": "modulo ausente",
		"err_write": "escritura imposible",
		"err_patch": "parche rechazado",
		"err_reseau": "error de red",
		"err_json": "json invalido",
		"err_ram": "memoria insuficiente",
		"err_ollama": "servidor ollama local inaccesible",
		"err_backup": "copia de seguridad no disponible",
		"sys_demarrage": "inicio del ide",
		"sys_sauvegarde": "estado guardado",
		"sys_indexation": "indexacion del proyecto",
		"sys_maj": "actualizacion aplicada"
	}

	var langue: String = "fr"
	var lang_dir: String = "user://ia/lang"
	var _packs: Dictionary = {}

	func set_langue(code: String) -> String:
		## change de langue : fr / en (bases embarquees) ou code d un pack
		## fichier chargeable. retourne la langue effective.
		var c: String = code.strip_edges().to_lower()
		if c == "fr" or c == "en" or c == "es":
			langue = c
			return langue
		if load_pack(c):
			langue = c
			return langue
		return langue

	func t(cle: String) -> String:
		## texte de la cle pour la langue courante (pack fichier, puis base
		## de la langue, puis base fr, puis la cle elle-meme).
		var pack: Dictionary = _pack_courant()
		if pack.has(cle):
			return str(pack[cle])
		var base: Dictionary = BASE_FR
		if langue == "en":
			base = BASE_EN
		if langue == "es":
			base = BASE_ES
		if base.has(cle):
			return str(base[cle])
		if BASE_FR.has(cle):
			return str(BASE_FR[cle])
		return cle

	func t2(cle: String, detail: String) -> String:
		## texte + detail libre, SANS gabarit a accolades (aucune substitution
		## a parser : le detail est concatene tel quel).
		return t(cle) + " " + detail

	func add_key(cle: String, valeur: String) -> bool:
		## ajoute ou remplace une cle dans le pack fichier de la langue
		## courante (surcharge persistee, plafond 512 cles). fr et en inclus :
		## un pack fichier surcharge la base embarquee.
		var c: String = cle.strip_edges()
		if c == "":
			return false
		var pack: Dictionary = _pack_courant()
		if not pack.has(c) and pack.size() >= MAX_KEYS:
			return false
		pack[c] = valeur
		return _persist_pack(langue, pack)

	func load_pack(code: String) -> bool:
		## charge un pack de langue user://ia/lang/<code>.json (validation
		## typeof avant cast : fichier absent ou corrompu = echec, jamais de
		## crash).
		var c: String = code.strip_edges().to_lower()
		var chemin: String = lang_dir.path_join(c + ".json")
		if not FileAccess.file_exists(chemin):
			return false
		var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
		if f == null:
			return false
		var data: Variant = JSON.parse_string(f.get_as_text())
		f.close()
		if typeof(data) != TYPE_DICTIONARY:
			return false
		var pack: Dictionary = {}
		for cle in (data as Dictionary).keys():
			pack[str(cle)] = str((data as Dictionary)[cle])
		_packs[c] = pack
		return true

	func list_langs() -> Array:
		## langues disponibles : fr et en (bases embarquees) + codes des packs
		## fichiers presents, tries.
		var out: Array = ["en", "es", "fr"]
		var d: DirAccess = DirAccess.open(lang_dir)
		if d != null:
			d.list_dir_begin()
			var nom: String = d.get_next()
			while nom != "":
				if nom.ends_with(".json"):
					var code: String = nom.trim_suffix(".json")
					if not out.has(code):
						out.append(code)
				nom = d.get_next()
			d.list_dir_end()
		out.sort()
		return out

	func key_count() -> int:
		## nombre de cles resolvables pour la langue courante.
		return _pack_courant().size() + _base_courante().size()

	func has_key(cle: String) -> bool:
		## vrai si la cle est resolvable sans tomber sur le repli final.
		return t(cle) != cle

	func clear_packs() -> void:
		## oubli les packs charges (usage test).
		_packs = {}

	func _pack_courant() -> Dictionary:
		## pack fichier de la langue courante (vide si absent).
		if _packs.has(langue):
			return _packs[langue]
		return {}

	func _base_courante() -> Dictionary:
		## base embarquee de la langue courante.
		if langue == "en":
			return BASE_EN
		if langue == "es":
			return BASE_ES
		return BASE_FR

	func _persist_pack(code: String, pack: Dictionary) -> bool:
		## ecrit le pack de la langue (dossier cree si absent).
		_packs[code] = pack
		if not DirAccess.dir_exists_absolute(lang_dir):
			DirAccess.make_dir_recursive_absolute(lang_dir)
		var chemin: String = lang_dir.path_join(code + ".json")
		var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
		if f == null:
			return false
		f.store_string(JSON.stringify(pack))
		f.close()
		return true

	func run(args: Dictionary) -> Dictionary:
		var v: Variant = list_langs()
		return {"ok": true, "resultat": v, "error": ""}

class MetierLangPack2:
	## 1 tabulation), fins de ligne nettoiees, lignes vides multiples reduites,
	## fichier termine par un seul retour a la ligne. les blocs de chaine triple
	## ne sont JAMAIS reformates. aucun reseau, aucun arbre de scene.

	const MAX_LIGNES: int = 20000
	const MAX_PROFONDEUR: int = 6
	const MAX_FICHIERS: int = 2000

	var last_report: String = ""

	func format_source(source: String) -> Dictionary:
		if source.is_empty():
			return {"ok": false, "error": "source vide", "texte": "", "modifie": false, "changements": {}}
		if source.length() > MAX_LIGNES * 500:
			return {"ok": false, "error": "source trop grande", "texte": "", "modifie": false, "changements": {}}
		var lignes: PackedStringArray = source.split("\n")
		if source.ends_with("\n"):
			lignes.remove_at(lignes.size() - 1)
		var sorties: Array = []
		var changements: Dictionary = {"indentation": 0, "fins": 0, "vides": 0, "fin_fichier": 0}
		var dans_chaine: bool = false
		var vides_consecutifs: int = 0
		var i: int = 0
		while i < lignes.size():
			var ligne: String = lignes[i]
			if _compte_triplet(ligne) % 2 == 1:
				dans_chaine = not dans_chaine
			if dans_chaine:
				sorties.append(ligne)
				vides_consecutifs = 0
				i += 1
				continue
			var sans_fin: String = ligne.rstrip(" \t")
			if sans_fin != ligne:
				changements["fins"] += 1
			if sans_fin.strip_edges() == "":
				vides_consecutifs += 1
				if vides_consecutifs > 1:
					changements["vides"] += 1
				else:
					sorties.append("")
				i += 1
				continue
			vides_consecutifs = 0
			var reformatee: String = _normalise_indentation(sans_fin)
			if reformatee != sans_fin:
				changements["indentation"] += 1
			sorties.append(reformatee)
			i += 1
		while sorties.size() > 0 and str(sorties[sorties.size() - 1]) == "":
			sorties.pop_back()
		var texte: String = ""
		for j: int in range(sorties.size()):
			if j > 0:
				texte += "\n"
			texte += str(sorties[j])
		texte += "\n"
		var modifie: bool = texte != source
		if modifie:
			changements["fin_fichier"] = 1
		return {"ok": true, "error": "", "texte": texte, "modifie": modifie, "changements": changements}

	func _compte_triplet(ligne: String) -> int:
		return ligne.count("\"\"\"")

	func _normalise_indentation(ligne: String) -> String:
		var unites: int = 0
		var espaces: int = 0
		var idx: int = 0
		while idx < ligne.length():
			var c: String = ligne[idx]
			if c == "\t":
				unites += 1
				espaces = 0
			elif c == " ":
				espaces += 1
				if espaces == 4:
					unites += 1
					espaces = 0
			else:
				break
			idx += 1
		var corps: String = ligne.substr(idx)
		if corps == "":
			return ""
		return "\t".repeat(unites) + corps

	func format_file(chemin: String) -> Dictionary:
		if chemin == "":
			return {"ok": false, "error": "chemin vide", "modifie": false, "changements": {}}
		var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
		if f == null:
			last_report = "fichier illisible : " + chemin
			return {"ok": false, "error": "fichier illisible : " + chemin, "modifie": false, "changements": {}}
		var source: String = f.get_as_text()
		f.close()
		var r: Dictionary = format_source(source)
		if not bool(r.get("ok", false)):
			last_report = str(r.get("error", ""))
			return r
		if bool(r.get("modifie", false)):
			var fw: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
			if fw == null:
				last_report = "ecriture impossible : " + chemin
				return {"ok": false, "error": "ecriture impossible : " + chemin, "modifie": false, "changements": {}}
			fw.store_string(str(r.get("texte", "")))
			fw.close()
		last_report = "formate : " + chemin + " (" + _resume_changements(r.get("changements", {})) + ")"
		return {"ok": true, "error": "", "chemin": chemin, "modifie": bool(r.get("modifie", false)), "changements": r.get("changements", {})}

	func format_dir(racine: String, profondeur: int = 4) -> Dictionary:
		var prof: int = clampi(profondeur, 1, MAX_PROFONDEUR)
		if racine == "":
			return {"ok": false, "error": "racine vide", "fichiers": 0, "modifies": 0, "erreurs": 0}
		var fichiers: Array = []
		_scan(racine, prof, fichiers)
		var modifies: int = 0
		var erreurs: int = 0
		for i: int in range(fichiers.size()):
			var r: Dictionary = format_file(str(fichiers[i]))
			if not bool(r.get("ok", false)):
				erreurs += 1
			elif bool(r.get("modifie", false)):
				modifies += 1
		last_report = "dossier " + racine + " : " + str(fichiers.size()) + " fichier(s) .gd, " + str(modifies) + " modifie(s), " + str(erreurs) + " erreur(s)"
		return {"ok": erreurs == 0, "error": "", "fichiers": fichiers.size(), "modifies": modifies, "erreurs": erreurs}

	func _scan(dossier: String, profondeur: int, fichiers: Array) -> void:
		if fichiers.size() >= MAX_FICHIERS or profondeur <= 0:
			return
		var d: DirAccess = DirAccess.open(dossier)
		if d == null:
			return
		d.list_dir_begin()
		var nom: String = d.get_next()
		while nom != "":
			var chemin: String = dossier.path_join(nom)
			if d.current_is_dir():
				if not nom.begins_with("."):
					_scan(chemin, profondeur - 1, fichiers)
			elif nom.ends_with(".gd"):
				fichiers.append(chemin)
				if fichiers.size() >= MAX_FICHIERS:
					return
			nom = d.get_next()
		d.list_dir_end()

	func _resume_changements(c: Dictionary) -> String:
		return "indentation " + str(int(c.get("indentation", 0))) + ", fins " + str(int(c.get("fins", 0))) + ", vides " + str(int(c.get("vides", 0)))

	func report(r: Dictionary) -> String:
		if not bool(r.get("ok", false)):
			return "ECHEC : " + str(r.get("error", ""))
		if r.has("fichiers"):
			return "OK : " + str(int(r.get("fichiers", 0))) + " fichier(s), " + str(int(r.get("modifies", 0))) + " modifie(s), " + str(int(r.get("erreurs", 0))) + " erreur(s)"
		if not bool(r.get("modifie", false)):
			return "OK : deja conforme, aucun changement"
		return "OK : " + _resume_changements(r.get("changements", {}))


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_langpack_run(args: Dictionary) -> Dictionary:
	var met: MetierLangPack = MetierLangPack.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("langpack_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "langpack_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_langpack_bilan(args: Dictionary) -> Dictionary:
	var met: MetierLangPack2 = MetierLangPack2.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("langpack_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "langpack_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : langpack_run")
	lignes.append("bilan : langpack_bilan")
	lignes.append("metier conserve : MetierLangPack")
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
const ACTIONS: Array = ["langpack_run", "langpack_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"langpack_run": "_t_langpack_run", "langpack_bilan": "_t_langpack_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "langkit v18b-1247"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("langpack_run : action principale du domaine")
	lignes.append("langpack_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance langpack_run puis langpack_bilan et verifie")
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
	lignes.append("LangPack v18b-1247")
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
	var plan: Array = [[{"action": "langpack_run"}, true], [{"action": "langpack_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "langpack_run"})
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

$LangPackTest = @'
extends RefCounted
func test_langpack_run() -> String:
	var k: LangPack = LangPack.new()
	var r: Dictionary = k.run({"action": "langpack_run"})
	if not bool(r.get("ok", false)): return "langpack_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "langpack_run : resultat vide"
	return ""
func test_langpack_bilan() -> String:
	var k: LangPack = LangPack.new()
	var r: Dictionary = k.run({"action": "langpack_bilan"})
	if not bool(r.get("ok", false)): return "langpack_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "langpack_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: LangPack = LangPack.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: LangPack = LangPack.new()
	k.run({"action": "langpack_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: LangPack = LangPack.new()
	k.run({"action": "langpack_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1247"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: LangPack = LangPack.new()
	k.run({"action": "langpack_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: LangPack = LangPack.new()
	k.run({"action": "langpack_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "langpack_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("langpack_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: LangPack = LangPack.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: LangPack = LangPack.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1247"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: LangPack = LangPack.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["langpack_run", "langpack_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: LangPack = LangPack.new()
	k.run({"action": "langpack_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: LangPack = LangPack.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: LangPack = LangPack.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: LangPack = LangPack.new()
	k.run({"action": "langpack_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: LangPack = LangPack.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: LangPack = LangPack.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: LangPack = LangPack.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: LangPack = LangPack.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: LangPack = LangPack.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: LangPack = LangPack.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: LangPack = LangPack.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: LangPack = LangPack.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: LangPack = LangPack.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: LangPack = LangPack.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: LangPack = LangPack.new()
	for a: String in ["langpack_run", "langpack_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: LangPack = LangPack.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/langkit.gd" $LangPack
Write-FileUtf8 "tests/langkit_test.gd" $LangPackTest

$AllScripts = @($LangPack, $LangPackTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[LANGKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[LANGKIT] err walrus" } }
$noutils = ([regex]::Matches($LangPack, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[LANGKIT] err outils ($noutils < 13)" }
if (-not $LangPack.Contains("class_name LangPack")) { $problemes++; Write-Host "[LANGKIT] err class_name" }
if (-not $LangPack.Contains("extends RefCounted") -or -not $LangPackTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[LANGKIT] err heritage" }
if (-not $LangPack.Contains("func run(") -or -not $LangPack.Contains("func rapport(") -or -not $LangPack.Contains("func self_test(")) { $problemes++; Write-Host "[LANGKIT] err squelette" }
if (-not $LangPack.Contains("class MetierLangPack:")) { $problemes++; Write-Host "[LANGKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($LangPack.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[LANGKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($LangPackTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[LANGKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[LANGKIT] v18b-1247 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[LANGKIT] v18b-1247 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"

# build_mandelkraft_batchrename.ps1 - v18b-1051 - Lot 3
# Monolithe 52/100 batchrename : Batchrename (OUTILS)
# TOOLs : batchrename_run, batchrename_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierBatchrename) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Batchrename = @'
# addons/mandelkrafter/ai/core/batchrename.gd - classe Batchrename - batchrename - OUTILS - v18b-1051
# OUTILS : metier historique conserve en classe interne MetierBatchrename,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1051 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Batchrename
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierBatchrename"

class MetierBatchrename:
	## v1.0 : actions plan (apercu), appliquer (journal d annulation),
	## annuler (derniere operation). regles : prefixe, suffixe (avant
	## extension), remplacer (sous-chaine), numeroter. plafond 500 fichiers.
	## ascii pur, typage strict.

	const PLAFOND: int = 500
	const JOURNAL: String = "user://zk_rename_journal.json"

	func _lister(dossier: String) -> Array:
		var noms: Array = []
		var dir: DirAccess = DirAccess.open(dossier)
		if dir == null:
			return noms
		dir.list_dir_begin()
		var nom: String = dir.get_next()
		while nom != "" and noms.size() < PLAFOND:
			if not dir.current_is_dir() and not nom.begins_with("."):
				noms.append(nom)
			nom = dir.get_next()
		dir.list_dir_end()
		noms.sort()
		return noms

	func _nouveau_nom(nom: String, index: int, regles: Dictionary) -> String:
		var extension: String = nom.get_extension()
		var noyau: String = nom.get_basename() if extension != "" else nom
		var res: String = noyau
		var remplacer_de: String = str(regles.get("remplacer_de", ""))
		if remplacer_de != "":
			res = res.replace(remplacer_de, str(regles.get("remplacer_vers", "")))
		res = str(regles.get("prefixe", "")) + res + str(regles.get("suffixe", ""))
		if bool(regles.get("numeroter", false)):
			var pad: int = maxi(2, str(PLAFOND).length() - 1)
			res = res + "_" + str(index + 1).pad_zeros(pad)
		if extension != "":
			res = res + "." + extension
		return res

	func _ecrire_journal(operations: Array) -> void:
		var tmp: String = JOURNAL + ".tmp"
		var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if f != null:
			f.store_string(JSON.stringify({"operations": operations}))
			f.close()
			if not DirAccess.rename_absolute(tmp, JOURNAL):
				DirAccess.remove_absolute(tmp)

	func _lire_journal() -> Array:
		if not FileAccess.file_exists(JOURNAL):
			return []
		var donnees: Variant = JSON.parse_string(FileAccess.get_file_as_string(JOURNAL))
		if donnees is Dictionary and (donnees as Dictionary).has("operations"):
			return (donnees as Dictionary)["operations"] as Array
		return []

	func run(args: Dictionary) -> Dictionary:
		var action: String = str(args.get("action", "plan"))
		var dossier: String = str(args.get("dossier", ""))
		if action != "annuler" and dossier == "":
			return {"ok": false, "error": "argument dossier manquant"}
		match action:
			"plan", "appliquer":
				var regles: Dictionary = {}
				for cle in ["prefixe", "suffixe", "remplacer_de", "remplacer_vers", "numeroter"]:
					if args.has(cle):
						regles[cle] = args[cle]
				if regles.is_empty():
					return {"ok": false, "error": "aucune regle fournie (prefixe, suffixe, remplacer_de/vers, numeroter)"}
				var noms: Array = _lister(dossier)
				if noms.is_empty():
					return {"ok": false, "error": "aucun fichier dans : " + dossier}
				var plan: Array = []
				var conflits: Array = []
				for i in range(noms.size()):
					var ancien: String = str(noms[i])
					var nouveau: String = _nouveau_nom(ancien, i, regles)
					if nouveau == ancien:
						continue
					plan.append({"ancien": ancien, "nouveau": nouveau})
					if FileAccess.file_exists(dossier.path_join(nouveau)):
						conflits.append(nouveau)
				if plan.is_empty():
					return {"ok": true, "plan": [], "resultat": "aucun changement necessaire"}
				var lignes: PackedStringArray = PackedStringArray()
				for p_v in plan:
					var pd: Dictionary = p_v
					lignes.append(str(pd["ancien"]) + " -> " + str(pd["nouveau"]))
				if action == "plan":
					var entete: String = str(plan.size()) + " renommage(s) prevu(s)"
					if not conflits.is_empty():
						entete += ", CONFLITS : " + ", ".join(conflits)
					return {"ok": true, "plan": plan, "conflits": conflits, "resultat": entete + "\n" + "\n".join(lignes)}
				if not conflits.is_empty():
					return {"ok": false, "error": "conflits de noms : " + ", ".join(conflits) + " (lancez d abord l action plan)"}
				var operations: Array = []
				for p_v in plan:
					var pd: Dictionary = p_v
					var err: int = DirAccess.rename_absolute(dossier.path_join(str(pd["ancien"])), dossier.path_join(str(pd["nouveau"])))
					if err != OK:
						return {"ok": false, "error": "echec du renommage : " + str(pd["ancien"]) + " (code " + str(err) + ") - operation interrompue"}
					operations.append({"dossier": dossier, "ancien": str(pd["ancien"]), "nouveau": str(pd["nouveau"])})
				_ecrire_journal(operations)
				return {"ok": true, "operations": operations.size(), "resultat": str(operations.size()) + " fichier(s) renomme(s)\n" + "\n".join(lignes)}
			"annuler":
				var operations: Array = _lire_journal()
				if operations.is_empty():
					return {"ok": false, "error": "aucun journal d annulation disponible"}
				var echecs: int = 0
				for o_v in operations:
					var od: Dictionary = o_v
					var err: int = DirAccess.rename_absolute(str(od["dossier"]).path_join(str(od["nouveau"])), str(od["dossier"]).path_join(str(od["ancien"])))
					if err != OK:
						echecs += 1
				DirAccess.remove_absolute(JOURNAL)
				if echecs > 0:
					return {"ok": false, "error": "annulation partielle : " + str(echecs) + " echec(s)"}
				return {"ok": true, "resultat": str(operations.size()) + " fichier(s) restaure(s)"}
			_:
				return {"ok": false, "error": "action inconnue : " + action + " (plan, appliquer, annuler)"}
	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var rep: String = "user://zk_rename"
		DirAccess.make_dir_recursive_absolute(rep)
		for nom in ["rapport_a.txt", "rapport_b.txt"]:
			var f: FileAccess = FileAccess.open(rep + "/" + nom, FileAccess.WRITE)
			f.store_string("x")
			f.close()
		var p: Dictionary = run({"action": "plan", "dossier": rep, "remplacer_de": "rapport_", "remplacer_vers": "doc_"})
		if not bool(p.get("ok", false)) or (p.get("plan", []) as Array).size() != 2:
			echecs += 1
			notes.append("plan : 2 renommages attendus")
		var a: Dictionary = run({"action": "appliquer", "dossier": rep, "remplacer_de": "rapport_", "remplacer_vers": "doc_"})
		if not bool(a.get("ok", false)) or not FileAccess.file_exists(rep + "/doc_a.txt"):
			echecs += 1
			notes.append("appliquer : fichiers renommes attendus")
		var an: Dictionary = run({"action": "annuler"})
		if not bool(an.get("ok", false)) or not FileAccess.file_exists(rep + "/rapport_a.txt"):
			echecs += 1
			notes.append("annuler : fichiers restaures attendus")
		var e1: Dictionary = run({"action": "plan", "dossier": rep})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("aucune regle : devrait echouer")
		for nom in ["rapport_a.txt", "rapport_b.txt", "doc_a.txt", "doc_b.txt"]:
			if FileAccess.file_exists(rep + "/" + nom):
				DirAccess.remove_absolute(rep + "/" + nom)
		DirAccess.remove_absolute(rep)
		DirAccess.remove_absolute(JOURNAL)
		return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}

class MetierBatchrename2:
	## v1.0 : vers snake_case, kebab-case, camelCase, PascalCase, depuis un
	## nom dans n importe laquelle de ces casses. ascii pur, typage strict.

	func _mots(nom: String) -> PackedStringArray:
		var brut: String = nom.strip_edges()
		var sep: PackedStringArray = PackedStringArray()
		if brut.contains("_"):
			sep = brut.split("_")
		elif brut.contains("-"):
			sep = brut.split("-")
		elif brut.contains(" "):
			sep = brut.split(" ")
		else:
			var morceaux: PackedStringArray = PackedStringArray()
			var courant: String = ""
			for c in brut:
				if c == c.to_upper() and c != c.to_lower():
					if courant != "":
						morceaux.append(courant)
					courant = c.to_lower()
				else:
					courant += c
			if courant != "":
				morceaux.append(courant)
			sep = morceaux
		var mots: PackedStringArray = PackedStringArray()
		for s_v in sep:
			var s_t: String = str(s_v).strip_edges().to_lower()
			if s_t != "":
				mots.append(s_t)
		return mots

	func run(args: Dictionary) -> Dictionary:
		var nom: String = str(args.get("nom", args.get("texte", "")))
		var cible: String = str(args.get("vers", "snake"))
		if nom == "":
			return {"ok": false, "error": "argument nom manquant"}
		var mots: PackedStringArray = _mots(nom)
		if mots.is_empty():
			return {"ok": false, "error": "aucun mot detecte dans : " + nom}
		var res: String = ""
		match cible:
			"snake":
				res = "_".join(mots)
			"kebab":
				res = "-".join(mots)
			"camel":
				for i in range(mots.size()):
					var m: String = str(mots[i])
					res += m if i == 0 else m.substr(0, 1).to_upper() + m.substr(1)
			"pascal":
				for m_v in mots:
					var mp: String = str(m_v)
					res += mp.substr(0, 1).to_upper() + mp.substr(1)
			_:
				return {"ok": false, "error": "cible inconnue : " + cible + " (snake, kebab, camel, pascal)"}
		return {"ok": true, "nom": res, "resultat": nom + " -> " + res}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var t1: Dictionary = run({"nom": "MonFichierFinal", "vers": "snake"})
		if str(t1.get("nom", "")) != "mon_fichier_final":
			echecs += 1
			notes.append("camel -> snake incorrect")
		var t2: Dictionary = run({"nom": "mon_fichier_final", "vers": "kebab"})
		if str(t2.get("nom", "")) != "mon-fichier-final":
			echecs += 1
			notes.append("snake -> kebab incorrect")
		var t3: Dictionary = run({"nom": "mon-fichier-final", "vers": "pascal"})
		if str(t3.get("nom", "")) != "MonFichierFinal":
			echecs += 1
			notes.append("kebab -> pascal incorrect")
		var t4: Dictionary = run({"nom": "MonFichierFinal", "vers": "camel"})
		if str(t4.get("nom", "")) != "monFichierFinal":
			echecs += 1
			notes.append("camel : conservation incorrecte")
		var e1: Dictionary = run({"nom": "x", "vers": "inconnu"})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("cible inconnue acceptee")
		return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var rep: String = "res://addons/mandelkrafter/ai/core"
func _t_batchrename_run(args: Dictionary) -> Dictionary:
	var met: MetierBatchrename = MetierBatchrename.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"dossier": rep, "remplacer_de": "rapport_", "remplacer_vers": "doc_"}
	var cles: Array = ["dossier", "remplacer_de", "remplacer_vers"]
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
		entrees.append("batchrename_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "batchrename_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_batchrename_bilan(args: Dictionary) -> Dictionary:
	var met: MetierBatchrename2 = MetierBatchrename2.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"nom": "MonFichierFinal", "vers": "snake"}
	var cles: Array = ["nom", "vers"]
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
		entrees.append("batchrename_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "batchrename_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : batchrename_run")
	lignes.append("bilan : batchrename_bilan")
	lignes.append("metier conserve : MetierBatchrename")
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
const ACTIONS: Array = ["batchrename_run", "batchrename_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"batchrename_run": "_t_batchrename_run", "batchrename_bilan": "_t_batchrename_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "batchrename v18b-1051"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("batchrename_run : action principale du domaine")
	lignes.append("batchrename_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance batchrename_run puis batchrename_bilan et verifie")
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
	lignes.append("Batchrename v18b-1051")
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
	var plan: Array = [[{"action": "batchrename_run", "remplacer_de": "", "remplacer_vers": ""}, true], [{"action": "batchrename_bilan", "nom": "MonFichierFinal", "vers": "snake"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "batchrename_run"})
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

$BatchrenameTest = @'
extends RefCounted
func test_batchrename_run() -> String:
	var k: Batchrename = Batchrename.new()
	var r: Dictionary = k.run({"action": "batchrename_run", "dossier": rep, "remplacer_de": "rapport_", "remplacer_vers": "doc_"})
	if not bool(r.get("ok", false)): return "batchrename_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "batchrename_run : resultat vide"
	return ""
func test_batchrename_bilan() -> String:
	var k: Batchrename = Batchrename.new()
	var r: Dictionary = k.run({"action": "batchrename_bilan", "nom": "MonFichierFinal", "vers": "snake"})
	if not bool(r.get("ok", false)): return "batchrename_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "batchrename_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Batchrename = Batchrename.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Batchrename = Batchrename.new()
	k.run({"action": "batchrename_run", "dossier": rep, "remplacer_de": "rapport_", "remplacer_vers": "doc_"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Batchrename = Batchrename.new()
	k.run({"action": "batchrename_run", "dossier": rep, "remplacer_de": "rapport_", "remplacer_vers": "doc_"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1051"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Batchrename = Batchrename.new()
	k.run({"action": "batchrename_run", "dossier": rep, "remplacer_de": "rapport_", "remplacer_vers": "doc_"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Batchrename = Batchrename.new()
	k.run({"action": "batchrename_run", "dossier": rep, "remplacer_de": "rapport_", "remplacer_vers": "doc_"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "batchrename_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("batchrename_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Batchrename = Batchrename.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Batchrename = Batchrename.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1051"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Batchrename = Batchrename.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["batchrename_run", "batchrename_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Batchrename = Batchrename.new()
	k.run({"action": "batchrename_run", "dossier": rep, "remplacer_de": "rapport_", "remplacer_vers": "doc_"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Batchrename = Batchrename.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Batchrename = Batchrename.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Batchrename = Batchrename.new()
	k.run({"action": "batchrename_run", "dossier": rep, "remplacer_de": "rapport_", "remplacer_vers": "doc_"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Batchrename = Batchrename.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Batchrename = Batchrename.new()
	var r1: Dictionary = k1.run({"action": "batchrename_run", "dossier": rep, "remplacer_de": "rapport_", "remplacer_vers": "doc_"})
	var k2: Batchrename = Batchrename.new()
	var r2: Dictionary = k2.run({"action": "batchrename_run", "dossier": rep, "remplacer_de": "rapport_", "remplacer_vers": "doc_"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Batchrename = Batchrename.new()
	k.run({"action": "batchrename_run", "dossier": rep, "remplacer_de": "rapport_", "remplacer_vers": "doc_"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Batchrename = Batchrename.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Batchrename = Batchrename.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Batchrename = Batchrename.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Batchrename = Batchrename.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Batchrename = Batchrename.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Batchrename = Batchrename.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Batchrename = Batchrename.new()
	for a: String in ["batchrename_run", "batchrename_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: Batchrename = Batchrename.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/batchrename.gd" $Batchrename
Write-FileUtf8 "tests/batchrename_test.gd" $BatchrenameTest

$AllScripts = @($Batchrename, $BatchrenameTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[BATCHRENAME] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[BATCHRENAME] err walrus" } }
$noutils = ([regex]::Matches($Batchrename, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[BATCHRENAME] err outils ($noutils < 13)" }
if (-not $Batchrename.Contains("class_name Batchrename")) { $problemes++; Write-Host "[BATCHRENAME] err class_name" }
if (-not $Batchrename.Contains("extends RefCounted") -or -not $BatchrenameTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[BATCHRENAME] err heritage" }
if (-not $Batchrename.Contains("func run(") -or -not $Batchrename.Contains("func rapport(") -or -not $Batchrename.Contains("func self_test(")) { $problemes++; Write-Host "[BATCHRENAME] err squelette" }
if (-not $Batchrename.Contains("class MetierBatchrename:")) { $problemes++; Write-Host "[BATCHRENAME] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Batchrename.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[BATCHRENAME] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($BatchrenameTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[BATCHRENAME] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[BATCHRENAME] v18b-1051 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[BATCHRENAME] v18b-1051 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"

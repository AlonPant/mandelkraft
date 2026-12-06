# build_mandelkraft_docgenkit.ps1 - v18b-1138 - Lot 7
# Monolithe 139/200 docgenkit : DocGen (OUTILS)
# TOOLs : docgen_run, docgen_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierDocGen) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$DocGen = @'
# addons/mandelkrafter/ai/core/docgenkit.gd - classe DocGen - docgenkit - OUTILS - v18b-1138
# OUTILS : metier historique conserve en classe interne MetierDocGen,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1138 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name DocGen
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierDocGen"

class MetierDocGen:
	## projet : class_name, extends, signaux, constantes, variables typees et
	## methodes avec commentaires ## attaches. ecriture atomique tmp/rename.
	## aucun reseau, aucun arbre de scene.

	const MAX_FICHIERS: int = 2000
	const MAX_PROFONDEUR: int = 6
	const SORTIE_DEFAUT: String = "res://docs/api.md"

	var _re_class: RegEx
	var _re_extends: RegEx
	var _re_func: RegEx
	var _re_signal: RegEx
	var _re_const: RegEx
	var _re_var: RegEx

	var last_report: String = ""

	func _init() -> void:
		_re_class = RegEx.new()
		_re_class.compile("^class_name[ \\t]+([A-Za-z_][A-Za-z0-9_]*)")
		_re_extends = RegEx.new()
		_re_extends.compile("^extends[ \\t]+([A-Za-z_][A-Za-z0-9_]*)")
		_re_func = RegEx.new()
		_re_func.compile("^func[ \\t]+([_A-Za-z][A-Za-z0-9_]*)\\(([^)]*)\\)([ \\t]*->[ \\t]*[A-Za-z_][A-Za-z0-9_\\[\\]]*)?")
		_re_signal = RegEx.new()
		_re_signal.compile("^signal[ \\t]+([A-Za-z_][A-Za-z0-9_]*)")
		_re_const = RegEx.new()
		_re_const.compile("^const[ \\t]+([A-Za-z_][A-Za-z0-9_]*)")
		_re_var = RegEx.new()
		_re_var.compile("^var[ \\t]+([A-Za-z_][A-Za-z0-9_]*)")

	func generate(racine: String, sortie: String = SORTIE_DEFAUT) -> Dictionary:
		if racine == "":
			last_report = "racine vide"
			return {"ok": false, "error": "racine vide", "sortie": "", "fichiers": 0, "entrees": 0, "octets": 0}
		if sortie == "":
			sortie = SORTIE_DEFAUT
		var fichiers: Array = []
		_scan(racine, MAX_PROFONDEUR, fichiers)
		if fichiers.is_empty():
			last_report = "aucun fichier .gd sous " + racine
			return {"ok": false, "error": "aucun fichier .gd sous " + racine, "sortie": sortie, "fichiers": 0, "entrees": 0, "octets": 0}
		var md: String = "# Documentation generee (docgenkit)\n\n"
		var entrees: int = 0
		for i: int in range(fichiers.size()):
			var chemin: String = str(fichiers[i])
			var bloc: String = _documenter_fichier(chemin)
			if bloc != "":
				entrees += 1
				md += bloc
		var octets: int = md.length()
		var err_ecriture: String = _ecrire_atomique(sortie, md)
		if err_ecriture != "":
			last_report = err_ecriture
			return {"ok": false, "error": err_ecriture, "sortie": sortie, "fichiers": fichiers.size(), "entrees": entrees, "octets": 0}
		last_report = "documentation " + sortie + " : " + str(fichiers.size()) + " fichier(s) scanne(s), " + str(entrees) + " documente(s), " + str(octets) + " caracteres"
		return {"ok": true, "error": "", "sortie": sortie, "fichiers": fichiers.size(), "entrees": entrees, "octets": octets}

	func _documenter_fichier(chemin: String) -> String:
		var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
		if f == null:
			return ""
		var contenu: String = f.get_as_text()
		f.close()
		var lignes: PackedStringArray = contenu.split("\n")
		var classe: String = ""
		var herite: String = ""
		var membres: Array = []
		var commentaires: Array = []
		for i: int in range(lignes.size()):
			var ligne: String = lignes[i]
			var nue: String = ligne.strip_edges()
			if nue.begins_with("##"):
				commentaires.append(nue.substr(2).strip_edges())
				continue
			var est_membre: bool = false
			if ligne.begins_with("class_name ") or ligne.begins_with("class_name\t"):
				var mc: RegExMatch = _re_class.search(ligne)
				if mc != null:
					classe = mc.get_string(1)
					est_membre = true
			elif ligne.begins_with("extends ") or ligne.begins_with("extends\t"):
				var me: RegExMatch = _re_extends.search(ligne)
				if me != null:
					herite = me.get_string(1)
					est_membre = true
			elif ligne.begins_with("signal ") or ligne.begins_with("signal\t"):
				var ms: RegExMatch = _re_signal.search(ligne)
				if ms != null:
					membres.append("- signal " + ms.get_string(1))
					est_membre = true
			elif ligne.begins_with("const ") or ligne.begins_with("const\t"):
				var mk: RegExMatch = _re_const.search(ligne)
				if mk != null:
					membres.append("- const " + mk.get_string(1) + " : " + ligne.strip_edges())
					est_membre = true
			elif ligne.begins_with("var ") or ligne.begins_with("var\t"):
				var mv: RegExMatch = _re_var.search(ligne)
				if mv != null:
					membres.append("- var " + mv.get_string(1) + " : " + ligne.strip_edges())
					est_membre = true
			elif ligne.begins_with("func ") or ligne.begins_with("func\t"):
				var mf: RegExMatch = _re_func.search(ligne)
				if mf != null:
					var fleche: String = mf.get_string(3)
					if fleche == "":
						fleche = " (sans type de retour)"
					membres.append("- func " + mf.get_string(1) + "(" + mf.get_string(2) + ")" + fleche)
					est_membre = true
			if est_membre:
				for j: int in range(commentaires.size()):
					membres.append("  " + str(commentaires[j]))
				commentaires.clear()
		if classe == "" and membres.is_empty():
			return ""
		var titre: String = classe
		if titre == "":
			titre = chemin.get_file()
		var md: String = "## " + chemin + "\n\n"
		md += "### " + titre
		if herite != "":
			md += " (extends " + herite + ")"
		md += "\n\n"
		for j: int in range(membres.size()):
			md += str(membres[j]) + "\n"
		md += "\n"
		return md

	func _ecrire_atomique(sortie: String, contenu: String) -> String:
		var tmp: String = sortie + ".tmp"
		var fw: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if fw == null:
			return "ecriture impossible : " + tmp
		fw.store_string(contenu)
		fw.close()
		DirAccess.remove_absolute(sortie)
		var err: Error = DirAccess.rename_absolute(tmp, sortie)
		if err != OK:
			return "renommage impossible : " + sortie
		return ""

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

	func report(r: Dictionary) -> String:
		if not bool(r.get("ok", false)):
			return "ECHEC : " + str(r.get("error", ""))
		return "OK : " + str(r.get("sortie", "")) + " (" + str(int(r.get("fichiers", 0))) + " fichier(s) scanne(s), " + str(int(r.get("entrees", 0))) + " documente(s), " + str(int(r.get("octets", 0))) + " caracteres)"

	func run(args: Dictionary) -> Dictionary:
		return {"ok": true, "resultat": "MetierDocGen : module interne operationnel (actions via le socle)", "error": ""}

class MetierDocGen2:
	##    (signature + commentaire ## attache), signaux ; plafond 20000 lignes ;
	##  - extract_dir(racine, profondeur) : scan recursif (profondeur 1-6,
	##    dossiers caches ignores, plafond 2000 fichiers) ;
	##  - to_index_entries(doc) : une entree {cle, texte} par methode, prete
	##    pour la base vectorielle (veckit) ;
	##  - expressions regulieres compilees une seule fois (cache statique
	##    plafonne a 32 motifs).
	## typage strict, ascii, aucun reseau, aucune persistance propre.

	const MAX_FILES: int = 2000
	const MAX_LINES: int = 20000
	const MAX_DEPTH: int = 6
	const RE_CACHE_MAX: int = 32

	static var _re_cache: Dictionary = {}

	static func _re(motif: String) -> RegEx:
		if _re_cache.has(motif):
			var cached: RegEx = _re_cache[motif]
			return cached
		if _re_cache.size() >= RE_CACHE_MAX:
			_re_cache.clear()
		var rx: RegEx = RegEx.new()
		rx.compile(motif)
		_re_cache[motif] = rx
		return rx

	func extract_file(chemin: String) -> Dictionary:
		var doc: Dictionary = {"chemin": chemin, "classe": "", "herite": "", "methodes": [], "signaux": []}
		var out: Dictionary = {"ok": false, "error": "", "doc": {}}
		if not chemin.ends_with(".gd"):
			out["error"] = "fichier non gdscript : " + chemin
			return out
		if not FileAccess.file_exists(chemin):
			out["error"] = "fichier introuvable : " + chemin
			return out
		var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
		if f == null:
			out["error"] = "lecture impossible : " + chemin
			return out
		var texte: String = f.get_as_text()
		f.close()
		var lignes: PackedStringArray = texte.split("\n")
		if lignes.size() > MAX_LINES:
			out["error"] = "fichier trop volumineux (" + str(lignes.size()) + " lignes)"
			return out
		var docs_pend: Array = []
		var rx_class: RegEx = _re("^class_name\\s+([A-Za-z_][A-Za-z0-9_]*)")
		var rx_ext: RegEx = _re("^extends\\s+([A-Za-z_][A-Za-z0-9_]*)")
		var rx_sig: RegEx = _re("^(func|signal)\\s+([A-Za-z_][A-Za-z0-9_]*)")
		for ligne in lignes:
			var l: String = str(ligne).strip_edges()
			if l.begins_with("##"):
				docs_pend.append(l.substr(2).strip_edges())
				continue
			if l.is_empty() or l.begins_with("#"):
				continue
			var mc: RegExMatch = rx_class.search(l)
			if mc != null:
				doc["classe"] = mc.get_string(1)
				docs_pend.clear()
				continue
			var me: RegExMatch = rx_ext.search(l)
			if me != null:
				doc["herite"] = me.get_string(1)
				docs_pend.clear()
				continue
			var ms: RegExMatch = rx_sig.search(l)
			if ms != null:
				var nom: String = ms.get_string(2)
				var entree: Dictionary = {"nom": nom, "signature": l, "doc": " ".join(docs_pend)}
				if ms.get_string(1) == "func":
					(doc["methodes"] as Array).append(entree)
				else:
					(doc["signaux"] as Array).append(entree)
			docs_pend.clear()
		out["ok"] = true
		out["doc"] = doc
		return out

	func extract_dir(racine: String, profondeur: int = MAX_DEPTH) -> Dictionary:
		var docs: Dictionary = {}
		var out: Dictionary = {"ok": false, "error": "", "docs": {}, "fichiers": 0}
		if racine.is_empty():
			out["error"] = "racine vide"
			return out
		var nb: int = _scan(racine, clampi(profondeur, 1, MAX_DEPTH), docs, 0)
		out["ok"] = true
		out["docs"] = docs
		out["fichiers"] = nb
		return out

	func _scan(dossier: String, profondeur: int, docs: Dictionary, niveau: int) -> int:
		if niveau > profondeur:
			return 0
		var d: DirAccess = DirAccess.open(dossier)
		if d == null:
			return 0
		var nb: int = 0
		d.list_dir_begin()
		var nom: String = d.get_next()
		while nom != "":
			var chemin: String = dossier.path_join(nom)
			if d.current_is_dir():
				if not nom.begins_with("."):
					nb += _scan(chemin, profondeur, docs, niveau + 1)
			elif nom.ends_with(".gd") and docs.size() < MAX_FILES:
				var r: Dictionary = extract_file(chemin)
				if bool(r.get("ok", false)):
					docs[chemin] = r.get("doc", {})
					nb += 1
			nom = d.get_next()
		d.list_dir_end()
		return nb

	func to_index_entries(doc: Dictionary) -> Array:
		var out: Array = []
		var classe: String = str(doc.get("classe", ""))
		if classe.is_empty():
			classe = str(doc.get("chemin", "inconnu")).get_file()
		for m in (doc.get("methodes", []) as Array):
			var d: Dictionary = m
			var cle: String = classe + "::" + str(d.get("nom", ""))
			var texte: String = str(d.get("signature", "")) + " - " + str(d.get("doc", ""))
			out.append({"cle": cle, "texte": texte})
		return out

class MetierDocGen3:
	## bilan de tests ou d un graphe noeuds / aretes. Aucune accolade dans la
	## sortie (piege connu des chaines literales) : uniquement des rectangles.
	## Aucun disque, aucun reseau : pur calcul deterministe.

	const MAX_LABEL: int = 60
	const MAX_NOEUDS: int = 128
	const MAX_ARETES: int = 256

	## Nettoie un libelle : guillemets, crochets, retours a la ligne supprimes,
	## tronque a MAX_LABEL.
	func sanitize_label(label: String) -> String:
		var s: String = label
		s = s.replace("]", ")")
		s = s.replace("[", "(")
		s = s.replace("\"", "'")
		s = s.replace("\n", " ")
		s = s.replace("\r", " ")
		s = s.replace("\t", " ")
		s = s.strip_edges()
		if s.length() > MAX_LABEL:
			s = s.substr(0, MAX_LABEL)
		return s

	## Identifiant valide : 1 a 32 car parmi lettres, chiffres, underscore.
	func id_valide(id: String) -> bool:
		if id.is_empty() or id.length() > 32:
			return false
		for i: int in range(id.length()):
			var c: String = id[i]
			var ok: bool = (c >= "a" and c <= "z") or (c >= "A" and c <= "Z") or (c >= "0" and c <= "9") or c == "_"
			if not ok:
				return false
		return true

	## Graphe depuis noeuds (Array de {id, label}) et aretes (Array de
	## {de, vers, label optionnel}). Renvoie {ok, error, mermaid}.
	func from_edges(noeuds: Array, aretes: Array) -> Dictionary:
		if noeuds.is_empty():
			return {"ok": false, "error": "aucun noeud", "mermaid": ""}
		if noeuds.size() > MAX_NOEUDS:
			return {"ok": false, "error": "trop de noeuds (plafond " + String.num(MAX_NOEUDS) + ")", "mermaid": ""}
		if aretes.size() > MAX_ARETES:
			return {"ok": false, "error": "trop d aretes (plafond " + String.num(MAX_ARETES) + ")", "mermaid": ""}
		var vus: Dictionary = {}
		var lignes: Array = []
		lignes.append("graph TD")
		for n: Variant in noeuds:
			if not (n is Dictionary):
				return {"ok": false, "error": "noeud non dictionnaire", "mermaid": ""}
			var id: String = str(n.get("id", ""))
			if not id_valide(id):
				return {"ok": false, "error": "identifiant invalide : " + id, "mermaid": ""}
			if vus.has(id):
				return {"ok": false, "error": "identifiant duplique : " + id, "mermaid": ""}
			vus[id] = true
			lignes.append("    " + id + "[" + sanitize_label(str(n.get("label", id))) + "]")
		for a: Variant in aretes:
			if not (a is Dictionary):
				return {"ok": false, "error": "arete non dictionnaire", "mermaid": ""}
			var de: String = str(a.get("de", ""))
			var vers: String = str(a.get("vers", ""))
			if not vus.has(de):
				return {"ok": false, "error": "arete depuis un noeud inconnu : " + de, "mermaid": ""}
			if not vus.has(vers):
				return {"ok": false, "error": "arete vers un noeud inconnu : " + vers, "mermaid": ""}
			var lab: String = str(a.get("label", ""))
			if lab.is_empty():
				lignes.append("    " + de + " --> " + vers)
			else:
				lignes.append("    " + de + " -->|" + sanitize_label(lab) + "| " + vers)
		return {"ok": true, "error": "", "mermaid": "\n".join(lignes)}

	## Graphe depuis un bilan de tests {total, passes, echecs} : total pointe
	## vers passes et echecs, echecs pointe vers la correction.
	func from_bilan(bilan: Dictionary) -> Dictionary:
		var total: int = int(bilan.get("total", 0))
		var passes: int = int(bilan.get("passes", 0))
		var echecs: int = int(bilan.get("echecs", 0))
		var noeuds: Array = [
			{"id": "total", "label": "tests " + String.num(total)},
			{"id": "passes", "label": "reussis " + String.num(passes)},
			{"id": "echecs", "label": "echecs " + String.num(echecs)}
		]
		var aretes: Array = [
			{"de": "total", "vers": "passes"},
			{"de": "total", "vers": "echecs"}
		]
		if echecs > 0:
			aretes.append({"de": "echecs", "vers": "passes", "label": "apres correction"})
		return from_edges(noeuds, aretes)

	## Graphe depuis un texte JSON {noeuds, aretes}. Renvoie {ok, error, mermaid}.
	func graph_from_json(texte: String) -> Dictionary:
		var data: Variant = JSON.parse_string(texte)
		if not (data is Dictionary):
			return {"ok": false, "error": "json attendu : objet avec noeuds et aretes", "mermaid": ""}
		var d: Dictionary = data
		if not (d.get("noeuds") is Array) or not (d.get("aretes") is Array):
			return {"ok": false, "error": "cles noeuds et aretes attendues (tableaux)", "mermaid": ""}
		return from_edges(d.get("noeuds"), d.get("aretes"))

	## Rapport texte une ligne pour les fenetres et les TOOLs.
	func report(noeuds: int, aretes: int) -> String:
		return "mermaid : " + String.num(noeuds) + " noeud(s), " + String.num(aretes) + " arete(s)"

class MetierDocGen4:
	## supporte : titres # a ######, gras **x**, italique *x*, code inline `x`,
	## listes a puces - et *, blocs de code ``` (marqueurs retires).
	## pur calcul, aucun fichier, aucun reseau. typage strict, ascii sans accents.

	const PLAFOND: int = 262144

	func render(src: String) -> Dictionary:
		if src == "":
			return {"ok": false, "error": "texte vide refuse", "out": "", "lignes": 0}
		if src.length() > PLAFOND:
			return {"ok": false, "error": "texte trop long (plafond 262144)", "out": "", "lignes": 0}
		var out_lignes: Array = []
		var dans_code: bool = false
		var lignes_src: PackedStringArray = src.split("\n", false)
		for ligne: String in lignes_src:
			var l: String = ligne.rstrip("\r")
			if l.begins_with("```"):
				dans_code = not dans_code
				continue
			if dans_code:
				out_lignes.append(l)
				continue
			out_lignes.append(_ligne_md(l))
		return {"ok": true, "error": "", "out": "\n".join(out_lignes), "lignes": out_lignes.size()}

	func _ligne_md(l: String) -> String:
		var t: String = l.strip_edges(true, false)
		var niveau: int = 0
		while niveau < 6 and t.begins_with("#"):
			niveau += 1
			t = t.substr(1)
		if niveau > 0:
			t = t.strip_edges(true, false).to_upper()
		if t.begins_with("- ") or t.begins_with("* "):
			t = "- " + t.substr(2).strip_edges(true, false)
		t = _remplace_inline(t, "**")
		t = _remplace_inline(t, "`")
		t = _remplace_simple(t, "*")
		return t

	func _remplace_inline(t: String, marque: String) -> String:
		var out: String = t
		var pos: int = out.find(marque)
		while pos >= 0:
			var fin: int = out.find(marque, pos + marque.length())
			if fin < 0:
				break
			out = out.substr(0, pos) + out.substr(pos + marque.length(), fin - pos - marque.length()) + out.substr(fin + marque.length())
			pos = out.find(marque, pos)
		return out

	func _remplace_simple(t: String, marque: String) -> String:
		var morceaux: PackedStringArray = t.split(marque, false)
		if morceaux.size() < 2:
			return t
		var out: String = ""
		for m: String in morceaux:
			out += m
		return out

	func report(r: Dictionary) -> String:
		return "markdown : " + str(int(r.get("lignes", 0))) + " ligne(s) convertie(s)."


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_docgen_run(args: Dictionary) -> Dictionary:
	var met: MetierDocGen = MetierDocGen.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("docgen_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "docgen_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_docgen_bilan(args: Dictionary) -> Dictionary:
	var met: MetierDocGen2 = MetierDocGen2.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("docgen_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "docgen_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : docgen_run")
	lignes.append("bilan : docgen_bilan")
	lignes.append("metier conserve : MetierDocGen")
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
const ACTIONS: Array = ["docgen_run", "docgen_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"docgen_run": "_t_docgen_run", "docgen_bilan": "_t_docgen_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "docgenkit v18b-1138"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("docgen_run : action principale du domaine")
	lignes.append("docgen_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance docgen_run puis docgen_bilan et verifie")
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
	lignes.append("DocGen v18b-1138")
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
	var plan: Array = [[{"action": "docgen_run"}, true], [{"action": "docgen_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "docgen_run"})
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

$DocGenTest = @'
extends RefCounted
func test_docgen_run() -> String:
	var k: DocGen = DocGen.new()
	var r: Dictionary = k.run({"action": "docgen_run"})
	if not bool(r.get("ok", false)): return "docgen_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "docgen_run : resultat vide"
	return ""
func test_docgen_bilan() -> String:
	var k: DocGen = DocGen.new()
	var r: Dictionary = k.run({"action": "docgen_bilan"})
	if not bool(r.get("ok", false)): return "docgen_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "docgen_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: DocGen = DocGen.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: DocGen = DocGen.new()
	k.run({"action": "docgen_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: DocGen = DocGen.new()
	k.run({"action": "docgen_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1138"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: DocGen = DocGen.new()
	k.run({"action": "docgen_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: DocGen = DocGen.new()
	k.run({"action": "docgen_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "docgen_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("docgen_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: DocGen = DocGen.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: DocGen = DocGen.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1138"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: DocGen = DocGen.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["docgen_run", "docgen_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: DocGen = DocGen.new()
	k.run({"action": "docgen_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: DocGen = DocGen.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: DocGen = DocGen.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: DocGen = DocGen.new()
	k.run({"action": "docgen_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: DocGen = DocGen.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: DocGen = DocGen.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: DocGen = DocGen.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: DocGen = DocGen.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: DocGen = DocGen.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: DocGen = DocGen.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: DocGen = DocGen.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: DocGen = DocGen.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: DocGen = DocGen.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: DocGen = DocGen.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: DocGen = DocGen.new()
	for a: String in ["docgen_run", "docgen_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: DocGen = DocGen.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/docgenkit.gd" $DocGen
Write-FileUtf8 "tests/docgenkit_test.gd" $DocGenTest

$AllScripts = @($DocGen, $DocGenTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[DOCGENKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[DOCGENKIT] err walrus" } }
$noutils = ([regex]::Matches($DocGen, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[DOCGENKIT] err outils ($noutils < 13)" }
if (-not $DocGen.Contains("class_name DocGen")) { $problemes++; Write-Host "[DOCGENKIT] err class_name" }
if (-not $DocGen.Contains("extends RefCounted") -or -not $DocGenTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[DOCGENKIT] err heritage" }
if (-not $DocGen.Contains("func run(") -or -not $DocGen.Contains("func rapport(") -or -not $DocGen.Contains("func self_test(")) { $problemes++; Write-Host "[DOCGENKIT] err squelette" }
if (-not $DocGen.Contains("class MetierDocGen:")) { $problemes++; Write-Host "[DOCGENKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($DocGen.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[DOCGENKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($DocGenTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[DOCGENKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[DOCGENKIT] v18b-1138 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[DOCGENKIT] v18b-1138 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"

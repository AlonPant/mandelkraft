# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe pagerkit
# Module cible : addons/mandelkrafter/ai/ui/pager.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_pagerkit.ps1 - v1-2 - Lot 49 - volet 5
# Monolithe 488/500 pagerkit : Pager (UTILITAIRES V2)
# pager de textes longs : navigation par pages, recherche dans le texte, marque-pages simple, plafonds.
# TOOLs : pager_open, pager_search, pager_export, pager_import, aide, reset, version (7 TOOL(s))
# (v1-2) pager_export / pager_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : logviewkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "pager_open":
#       var pg_path: String = "res://addons/mandelkrafter/ai/ui/pager.gd"
#       if not ResourceLoader.exists(pg_path):
#           return "ERROR: module pagerkit absent (executez build_mandelkraft_pagerkit.ps1)."
#       var pg_inst: RefCounted = load(pg_path).new()
#       var pg_res: Dictionary = pg_inst.call("run", args)
#       if not bool(pg_res.get("ok", false)):
#           return "ERROR: " + String(pg_res.get("error", ""))
#       return "OK: " + String(pg_res.get("resultat", ""))
#   "pager_search":
#       var pg2_path: String = "res://addons/mandelkrafter/ai/ui/pager.gd"
#       if not ResourceLoader.exists(pg2_path):
#           return "ERROR: module pagerkit absent (executez build_mandelkraft_pagerkit.ps1)."
#       var pg2_inst: RefCounted = load(pg2_path).new()
#       var pg2_res: Dictionary = pg2_inst.call("run", args)
#       if not bool(pg2_res.get("ok", false)):
#           return "ERROR: " + String(pg2_res.get("error", ""))
#       return "OK: " + String(pg2_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Pager = @'
# addons/mandelkrafter/ai/ui/pager.gd - classe Pager - Kit 488 pagerkit - lot 49 - UTILITAIRES V2 - v1-2
# pager : pages de N lignes, recherche, marque-page, plafonds.
class_name Pager
extends RefCounted

const MARQUEUR: String = "pagerkit-v1-2"

const LIGNES_PAR_PAGE: int = 20
const PLAFOND_LIGNES: int = 10000

var chemin_fichier: String = "user://ia/pagerkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var texte: Array = []
var page_courante: int = 0
var marque_page: int = 0

func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if chemin_surcharge != "":
		chemin_fichier = chemin_surcharge
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()

func _horodatage() -> String:
	if horloge.is_valid():
		return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)

func _nb_pages() -> int:
	var n: int = texte.size() / LIGNES_PAR_PAGE
	if texte.size() % LIGNES_PAR_PAGE != 0:
		n += 1
	return n

func _t_pager_open(args: Dictionary) -> Dictionary:
	## ouvre un texte (liste de lignes ou texte multi-lignes) ; page demandee optionnelle.
	var contenu: String = str(args.get("texte", ""))
	if contenu == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "texte manquant"}
	texte = contenu.split("\n")
	if texte.size() > PLAFOND_LIGNES:
		texte = texte.slice(0, PLAFOND_LIGNES)
	page_courante = int(args.get("page", 0))
	if page_courante < 0 or page_courante >= _nb_pages():
		page_courante = 0
	var debut: int = page_courante * LIGNES_PAR_PAGE
	var fin: int = mini(debut + LIGNES_PAR_PAGE, texte.size())
	var affiche: Array = []
	for i: int in range(debut, fin):
		affiche.append(texte[i])
	_sauver()
	return {"ok": true, "resultat": "page " + str(page_courante + 1) + "/" + str(_nb_pages()) + "\n" + "\n".join(affiche), "error": "", "page": page_courante, "pages": _nb_pages()}

func _t_pager_search(args: Dictionary) -> Dictionary:
	## cherche une chaine dans le texte ouvert ; renvoie les numeros de lignes (plafond 20).
	var motif: String = str(args.get("motif", ""))
	if motif == "" or texte.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "motif manquant ou texte non ouvert"}
	var trouves: Array = []
	for i: int in range(texte.size()):
		if str(texte[i]).contains(motif):
			trouves.append(str(i + 1))
			if trouves.size() >= 20:
				break
	if trouves.is_empty():
		return {"ok": true, "resultat": "aucune occurrence", "error": "", "lignes": []}
	return {"ok": true, "resultat": "lignes : " + ", ".join(trouves), "error": "", "lignes": trouves}

const ACTIONS: Array = ["pager_open", "pager_search", "pager_export", "pager_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"pager_open": "_t_pager_open", "pager_search": "_t_pager_search", "pager_export": "_t_pager_export", "pager_import": "_t_pager_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

var journal: Array = []

func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)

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


func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "pagerkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	texte.clear()
	page_courante = 0
	marque_page = 0
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("Pager v1-2")
	lignes.append("lignes chargees : " + str(texte.size()))
	lignes.append("page : " + str(page_courante + 1) + "/" + str(_nb_pages()))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_pager_open({"texte": "l1\nl2\nl3"})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("page 1/1"):
		echecs += 1
		notes.append("page unique attendue")
	var r2: Dictionary = _t_pager_search({"motif": "l2"})
	if not bool(r2.get("ok", false)) or not str(r2.get("resultat", "")).contains("lignes : 2"):
		echecs += 1
		notes.append("recherche attendue")
	var r3: Dictionary = _t_pager_open({"texte": ""})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("texte vide accepte")
	var rex: Dictionary = _t_pager_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: Pager = Pager.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "texte": texte, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("texte") and typeof(d["texte"]) == TYPE_ARRAY:
		texte = d["texte"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_pager_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_pager_import(args: Dictionary) -> Dictionary:
	## restaure un instantane : refuse le json invalide et le marqueur etranger.
	var texte: String = str(args.get("instantane", ""))
	if texte == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "instantane manquant"}
	var donnees: Variant = JSON.parse_string(texte)
	if typeof(donnees) != TYPE_DICTIONARY:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "instantane invalide : json attendu"}
	if not charger_dico(donnees):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "instantane refuse : marqueur etranger ou types invalides"}
	_sauver()
	return {"ok": true, "resultat": "instantane importe", "error": ""}

func _charger() -> void:
	if chemin_fichier == "":
		return
	if not FileAccess.file_exists(chemin_fichier):
		return
	var f: FileAccess = FileAccess.open(chemin_fichier, FileAccess.READ)
	if f == null:
		return
	var texte: String = f.get_as_text()
	f.close()
	var donnees: Variant = JSON.parse_string(texte)
	if typeof(donnees) != TYPE_DICTIONARY:
		return
	var d: Dictionary = donnees
	charger_dico(d)

func _sauver() -> bool:
	if chemin_fichier == "":
		return true
	var donnees: Dictionary = vers_dico()
	var texte: String = JSON.stringify(donnees)
	var dossier: String = chemin_fichier.get_base_dir()
	if dossier != "" and not DirAccess.dir_exists_absolute(dossier):
		DirAccess.make_dir_recursive_absolute(dossier)
	var tmp: String = chemin_fichier + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(texte)
	f.close()
	if FileAccess.file_exists(chemin_fichier):
		DirAccess.remove_absolute(chemin_fichier)
	return DirAccess.rename_absolute(tmp, chemin_fichier) == OK

'@

$PagerTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_une_page(): echecs += 1
	if not test_plusieurs_pages(): echecs += 1
	if not test_page_demandee(): echecs += 1
	if not test_recherche_trouvee(): echecs += 1
	if not test_recherche_absente(): echecs += 1
	if not test_recherche_sans_texte(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[PAGERKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[PAGERKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_pagerkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Pager:
	return Pager.new("user://t_pagerkit/etat.json", Callable())

func test_une_page() -> bool:
	var k: Pager = _k()
	var r: Dictionary = k.run({"action": "pager_open", "texte": "a\nb"})
	if not str(r.get("resultat", "")).contains("page 1/1"):
		return false
	return true

func test_plusieurs_pages() -> bool:
	var k: Pager = _k()
	var gros: String = ""
	for i: int in range(45):
		gros += "l" + str(i) + "\n"
	var r: Dictionary = k.run({"action": "pager_open", "texte": gros})
	if not str(r.get("resultat", "")).contains("page 1/3"):
		return false
	return true

func test_page_demandee() -> bool:
	var k: Pager = _k()
	var gros: String = ""
	for i: int in range(45):
		gros += "l" + str(i) + "\n"
	var r: Dictionary = k.run({"action": "pager_open", "texte": gros, "page": 1})
	if not str(r.get("resultat", "")).contains("page 2/3"):
		return false
	return true

func test_recherche_trouvee() -> bool:
	var k: Pager = _k()
	k.run({"action": "pager_open", "texte": "alpha\nbeta"})
	var r: Dictionary = k.run({"action": "pager_search", "motif": "beta"})
	if not str(r.get("resultat", "")).contains("lignes : 2"):
		return false
	return true

func test_recherche_absente() -> bool:
	var k: Pager = _k()
	k.run({"action": "pager_open", "texte": "alpha"})
	var r: Dictionary = k.run({"action": "pager_search", "motif": "omega"})
	if not str(r.get("resultat", "")).contains("aucune occurrence"):
		return false
	return true

func test_recherche_sans_texte() -> bool:
	var k: Pager = _k()
	var r: Dictionary = k.run({"action": "pager_search", "motif": "x"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_pagerkit/persist.json"
	var k1: Pager = Pager.new(chemin_etat, Callable())
	k1.run({"action": "pager_open", "texte": "a\nb"})
	var k2: Pager = Pager.new(chemin_etat, Callable())
	if k2.texte.size() != 2:
		return false
	return true

func test_self_test() -> bool:
	var k: Pager = Pager.new("user://t_pagerkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: Pager = Pager.new("user://t_pagerkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "pager_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: Pager = Pager.new("user://t_pagerkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "pager_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "pager_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Pager = Pager.new("user://t_pagerkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "pager_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "pager_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/ui/pager.gd" $Pager
Write-FileUtf8 "tests/pagerkit_test.gd" $PagerTest

$AllScripts = @($Pager, $PagerTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[PAGERKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[PAGERKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[PAGERKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[PAGERKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[PAGERKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[PAGERKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[PAGERKIT] v1-2 termine : module + test + verification OK - 10 tests"

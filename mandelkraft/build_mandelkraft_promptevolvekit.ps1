# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe promptevolvekit
# Module cible : addons/mandelkrafter/ai/tools/prompt_evolve.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_promptevolvekit.ps1 - v1-2 - Lot 43 - volet 5
# Monolithe 421/500 promptevolvekit : PromptEvolve (IA V5 - AMELIORATION CONTINUE LOCALE)
# evolution guidee des prompts : mutations controlees declarees (reformulation, reorder des sections), test par scores, adoption seulement si gain mesure et valide, historique plafonne.
# TOOLs : promptevolve_propose, promptevolve_test, promptevolve_adopt, promptevolve_export, promptevolve_import, aide, reset, version (8 TOOL(s))
# (v1-2) promptevolve_export / promptevolve_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : evalsuitekit, promptabkit, humanloopkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "promptevolve_test":
#       var pe_path: String = "res://addons/mandelkrafter/ai/tools/prompt_evolve.gd"
#       if not ResourceLoader.exists(pe_path):
#           return "ERROR: module promptevolvekit absent (executez build_mandelkraft_promptevolvekit.ps1)."
#       var pe_inst: RefCounted = load(pe_path).new()
#       var pe_res: Dictionary = pe_inst.call("run", args)
#       if not bool(pe_res.get("ok", false)):
#           return "ERROR: " + String(pe_res.get("error", ""))
#       return "OK: " + String(pe_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$PromptEvolve = @'
# addons/mandelkrafter/ai/tools/prompt_evolve.gd - classe PromptEvolve - Kit 421 promptevolvekit - lot 43 - IA V5 - v1-2
# prompts candidats : mutation declaree, scores compares, adoption conditionnee au gain valide.
class_name PromptEvolve
extends RefCounted

const MARQUEUR: String = "promptevolvekit-v1-2"

const PLAFOND_CANDIDATS: int = 64
const PLAFOND_HISTORIQUE: int = 64

var chemin_fichier: String = "user://ia/promptevolvekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var prompt_base: String = ""
var mutations: Dictionary = {"reformulation": true, "reorder": true}
var candidats: Dictionary = {}
var historique: Array = []
var compteur: int = 0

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

func _t_promptevolve_propose(args: Dictionary) -> Dictionary:
	## cree un prompt candidat : prompt de base + mutation declaree (reformulation ou reorder).
	var prompt: String = str(args.get("prompt", "")).strip_edges()
	var mutation: String = str(args.get("mutation", "")).strip_edges()
	if prompt != "":
		prompt_base = prompt
	if prompt_base == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "prompt de base manquant"}
	if not mutations.has(mutation):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "mutation inconnue : " + mutation + " (declarees : " + ", ".join(mutations.keys()) + ")"}
	if candidats.size() >= PLAFOND_CANDIDATS:
		return {"ok": false, "resultat": "", "error": "plafond candidats atteint"}
	var texte: String = prompt_base
	if mutation == "reformulation":
		texte = "REFORMULE: " + prompt_base
	else:
		var lignes: PackedStringArray = prompt_base.split("\n")
		lignes.reverse()
		texte = "\n".join(lignes)
	compteur += 1
	var cid: String = "c" + str(compteur)
	candidats[cid] = {"texte": texte, "mutation": mutation, "etat": "candidat", "score_base": 0, "score_variante": 0, "valide": false}
	_sauver()
	return {"ok": true, "resultat": "candidat " + cid + " cree (" + mutation + ")", "error": "", "id": cid}

func _t_promptevolve_test(args: Dictionary) -> Dictionary:
	## enregistre les scores mesures : gagnant seulement si gain et validation humaine.
	var cid: String = str(args.get("id", "")).strip_edges()
	var score_base: int = int(args.get("score_base", 0))
	var score_variante: int = int(args.get("score_variante", 0))
	var valide: bool = bool(args.get("valide", false))
	if cid == "" or not candidats.has(cid):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "id inconnu : " + cid}
	var c: Dictionary = candidats[cid] as Dictionary
	c["score_base"] = score_base
	c["score_variante"] = score_variante
	c["valide"] = valide
	var gagnant: bool = score_variante > score_base and valide
	c["etat"] = "gagnant" if gagnant else "ecarte"
	candidats[cid] = c
	if historique.size() >= PLAFOND_HISTORIQUE:
		historique.pop_front()
	historique.append({"id": cid, "gagnant": gagnant, "horodatage": _horodatage()})
	_sauver()
	var texte: String = "candidat " + cid + " : " + str(c["etat"]) + " (base " + str(score_base) + ", variante " + str(score_variante) + ")"
	return {"ok": true, "resultat": texte, "error": "", "etat": str(c["etat"])}

func _t_promptevolve_adopt(args: Dictionary) -> Dictionary:
	## adopte un candidat gagnant : le prompt de base est remplace.
	var cid: String = str(args.get("id", "")).strip_edges()
	if cid == "" or not candidats.has(cid):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "id inconnu : " + cid}
	var c: Dictionary = candidats[cid] as Dictionary
	if str(c.get("etat", "")) != "gagnant":
		return {"ok": false, "resultat": "", "error": "adoption refusee : candidat " + cid + " n est pas gagnant"}
	c["etat"] = "adopte"
	candidats[cid] = c
	prompt_base = str(c.get("texte", ""))
	_sauver()
	return {"ok": true, "resultat": "candidat " + cid + " adopte", "error": ""}

const ACTIONS: Array = ["promptevolve_propose", "promptevolve_test", "promptevolve_adopt", "promptevolve_export", "promptevolve_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"promptevolve_propose": "_t_promptevolve_propose", "promptevolve_test": "_t_promptevolve_test", "promptevolve_adopt": "_t_promptevolve_adopt", "promptevolve_export": "_t_promptevolve_export", "promptevolve_import": "_t_promptevolve_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "promptevolvekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	prompt_base = ""
	candidats.clear()
	historique.clear()
	compteur = 0
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("PromptEvolve v1-2")
	lignes.append("candidats : " + str(candidats.size()) + "/" + str(PLAFOND_CANDIDATS))
	lignes.append("prompt de base : " + str(prompt_base.length()) + " caractere(s)")
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_promptevolve_propose({"prompt": "a\nb", "mutation": "reformulation"})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("propose en echec")
	var r2: Dictionary = _t_promptevolve_propose({"mutation": "inconnue"})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("mutation inconnue acceptee")
	var r3: Dictionary = _t_promptevolve_test({"id": "c1", "score_base": 1, "score_variante": 2, "valide": true})
	if not bool(r3.get("ok", false)) or str(r3.get("etat", "")) != "gagnant":
		echecs += 1
		notes.append("gagnant attendu")
	var rex: Dictionary = _t_promptevolve_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: PromptEvolve = PromptEvolve.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "mutations": mutations, "candidats": candidats, "historique": historique, "compteur": compteur, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("mutations") and typeof(d["mutations"]) == TYPE_DICTIONARY:
		mutations = d["mutations"]
	if d.has("candidats") and typeof(d["candidats"]) == TYPE_DICTIONARY:
		candidats = d["candidats"]
	if d.has("historique") and typeof(d["historique"]) == TYPE_ARRAY:
		historique = d["historique"]
	if d.has("compteur") and typeof(d["compteur"]) == TYPE_INT:
		compteur = int(d["compteur"])
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_promptevolve_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_promptevolve_import(args: Dictionary) -> Dictionary:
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

$PromptEvolveTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_propose_reformulation(): echecs += 1
	if not test_propose_reorder(): echecs += 1
	if not test_mutation_inconnue(): echecs += 1
	if not test_gagnant_conditionne(): echecs += 1
	if not test_adopt_ecarte_refuse(): echecs += 1
	if not test_adopt_gagnant(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[PROMPTEVOLVEKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[PROMPTEVOLVEKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_promptevolvekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> PromptEvolve:
	return PromptEvolve.new("user://t_promptevolvekit/etat.json", Callable())

func test_propose_reformulation() -> bool:
	var k: PromptEvolve = _k()
	var r: Dictionary = k.run({"action": "promptevolve_propose", "prompt": "ligne1\nligne2", "mutation": "reformulation"})
	var c: Dictionary = k.candidats[str(r.get("id", ""))] as Dictionary
	if not str(c.get("texte", "")).begins_with("REFORMULE:"):
		return false
	return true

func test_propose_reorder() -> bool:
	var k: PromptEvolve = _k()
	var r: Dictionary = k.run({"action": "promptevolve_propose", "prompt": "a\nb\nc", "mutation": "reorder"})
	var c: Dictionary = k.candidats[str(r.get("id", ""))] as Dictionary
	if str(c.get("texte", "")) != "c\nb\na":
		return false
	return true

func test_mutation_inconnue() -> bool:
	var k: PromptEvolve = _k()
	var r: Dictionary = k.run({"action": "promptevolve_propose", "prompt": "x", "mutation": "magie"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_prompt_manquant() -> bool:
	var k: PromptEvolve = _k()
	var r: Dictionary = k.run({"action": "promptevolve_propose", "mutation": "reformulation"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_gagnant_conditionne() -> bool:
	var k: PromptEvolve = _k()
	k.run({"action": "promptevolve_propose", "prompt": "p", "mutation": "reformulation"})
	var r1: Dictionary = k.run({"action": "promptevolve_test", "id": "c1", "score_base": 3, "score_variante": 5, "valide": false})
	if str(r1.get("etat", "")) != "ecarte":
		return false
	var r2: Dictionary = k.run({"action": "promptevolve_test", "id": "c1", "score_base": 3, "score_variante": 3, "valide": true})
	if str(r2.get("etat", "")) != "ecarte":
		return false
	var r3: Dictionary = k.run({"action": "promptevolve_test", "id": "c1", "score_base": 3, "score_variante": 5, "valide": true})
	if str(r3.get("etat", "")) != "gagnant":
		return false
	return true

func test_adopt_ecarte_refuse() -> bool:
	var k: PromptEvolve = _k()
	k.run({"action": "promptevolve_propose", "prompt": "p", "mutation": "reformulation"})
	k.run({"action": "promptevolve_test", "id": "c1", "score_base": 5, "score_variante": 1, "valide": true})
	var r: Dictionary = k.run({"action": "promptevolve_adopt", "id": "c1"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_adopt_gagnant() -> bool:
	var k: PromptEvolve = _k()
	k.run({"action": "promptevolve_propose", "prompt": "base\nsections", "mutation": "reorder"})
	k.run({"action": "promptevolve_test", "id": "c1", "score_base": 1, "score_variante": 4, "valide": true})
	var r: Dictionary = k.run({"action": "promptevolve_adopt", "id": "c1"})
	if not bool(r.get("ok", false)):
		return false
	if k.prompt_base != "sections\nbase":
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_promptevolvekit/persist.json"
	var k1: PromptEvolve = PromptEvolve.new(chemin_etat, Callable())
	k1.run({"action": "promptevolve_propose", "prompt": "p", "mutation": "reformulation"})
	var k2: PromptEvolve = PromptEvolve.new(chemin_etat, Callable())
	if not k2.candidats.has("c1"):
		return false
	return true

func test_self_test() -> bool:
	var k: PromptEvolve = PromptEvolve.new("user://t_promptevolvekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: PromptEvolve = PromptEvolve.new("user://t_promptevolvekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "promptevolve_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: PromptEvolve = PromptEvolve.new("user://t_promptevolvekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "promptevolve_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "promptevolve_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: PromptEvolve = PromptEvolve.new("user://t_promptevolvekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "promptevolve_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "promptevolve_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/prompt_evolve.gd" $PromptEvolve
Write-FileUtf8 "tests/promptevolvekit_test.gd" $PromptEvolveTest

$AllScripts = @($PromptEvolve, $PromptEvolveTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[PROMPTEVOLVEKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[PROMPTEVOLVEKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[PROMPTEVOLVEKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[PROMPTEVOLVEKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[PROMPTEVOLVEKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[PROMPTEVOLVEKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[PROMPTEVOLVEKIT] v1-2 termine : module + test + verification OK - 10 tests"

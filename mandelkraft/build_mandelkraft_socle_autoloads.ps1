# build_mandelkraft_socle_autoloads.ps1 - v2.0 - Lot 0
# Socle : implementations reelles des 8 autoloads declares dans project.godot.
# Remplace definitivement les stubs minimaux du correctif v2.0 (ecriture forcee sans -Forcer
# car un stub vide n a aucune valeur a conserver). Execute par _install_mandelkraft.ps1.
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$Racine = $PSScriptRoot
if ([string]::IsNullOrEmpty($Racine)) { $Racine = (Get-Location).Path }
$Racine = Join-Path $Racine "mandelkraft"
if (-not (Test-Path -LiteralPath $Racine)) { New-Item -ItemType Directory -Path $Racine -Force | Out-Null }
Set-Location -LiteralPath $Racine
[Environment]::CurrentDirectory = $Racine

function Write-FileUtf8Force {
	param([string]$Chemin, [string]$Contenu)
	if ([string]::IsNullOrEmpty($Contenu)) { throw "garde D1 : fichier vide refuse ($Chemin)" }
	if (-not $Contenu.EndsWith("`n")) { $Contenu = $Contenu + "`n" }
	$Utf8 = New-Object System.Text.UTF8Encoding($false)
	$Plein = [System.IO.Path]::GetFullPath($Chemin)
	$Dossier = [System.IO.Path]::GetDirectoryName($Plein)
	if (-not [System.IO.Directory]::Exists($Dossier)) { [System.IO.Directory]::CreateDirectory($Dossier) | Out-Null }
	[System.IO.File]::WriteAllText($Plein, $Contenu, $Utf8)
	$Relu = [System.IO.File]::ReadAllText($Plein, $Utf8)
	if ($Relu -ne $Contenu) { throw "garde D1 : relecture divergente ($Chemin)" }
}

$GdAIDebogger = @'
# addons/mandelkrafter/ai/core/ai_debogger.gd - autoload AIDebogger (socle v2.1)
extends Node
const VERSION: String = "2.1"
const PLAFOND: int = 200
signal message_emis(canal: String, texte: String)
var _journal: Array[String] = []
var _erreurs: int = 0
func _empiler(canal: String, texte: String) -> void:
	_journal.append(canal + " : " + texte)
	if _journal.size() > PLAFOND:
		_journal.remove_at(0)
	message_emis.emit(canal, texte)
func log_info(texte: String) -> void:
	_empiler("info", texte)
func log_erreur(texte: String) -> void:
	_erreurs += 1
	_empiler("erreur", texte)
func log_error(texte: String) -> void:
	log_erreur(texte)
func log_project(texte: String) -> void:
	_empiler("projet", texte)
func bilan() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _journal.size(), "erreurs": _erreurs}, "error": ""}
func dump() -> String:
	return "\n".join(_journal)
'@

$GdAIMemoryStore = @'
# servers/agent/ai_memory_store.gd - autoload AIMemoryStore (socle v3.0)
extends Node
const VERSION: String = "3.0"
const PLAFOND: int = 1000
const CHEMIN_STORE: String = "user://ia/memoire.json"
const CLE_CONTEXTE: String = "contexte_permanent"
var _memoire: Dictionary = {}
func _ready() -> void:
	charger()
func ecrire(cle: String, valeur: String) -> bool:
	if cle.is_empty():
		return false
	_memoire[cle] = valeur
	if _memoire.size() > PLAFOND:
		var premiere: String = str(_memoire.keys()[0])
		_memoire.erase(premiere)
	return true
func lire(cle: String) -> String:
	if _memoire.has(cle):
		return str(_memoire[cle])
	return ""
func get_permanent_context() -> String:
	return lire(CLE_CONTEXTE)
func set_permanent_context(texte: String) -> bool:
	var ok: bool = ecrire(CLE_CONTEXTE, texte)
	sauver()
	return ok
func list_memories() -> PackedStringArray:
	var cles: PackedStringArray = PackedStringArray()
	for cle: String in _memoire.keys():
		cles.append(str(cle))
	cles.sort()
	return cles
func load_memory(cle: String) -> Dictionary:
	if _memoire.has(cle):
		return {"cle": cle, "texte": str(_memoire[cle])}
	return {}
func save_memory(cle: String, donnees: Dictionary) -> bool:
	return ecrire(cle, str(donnees.get("texte", "")))
func delete_memory(cle: String) -> bool:
	if not _memoire.has(cle):
		return false
	_memoire.erase(cle)
	return sauver()
func taille() -> int:
	return _memoire.size()
func sauver() -> bool:
	var fichier: FileAccess = FileAccess.open(CHEMIN_STORE, FileAccess.WRITE)
	if fichier == null:
		return false
	fichier.store_string(JSON.stringify(_memoire))
	fichier.close()
	return true
func charger() -> bool:
	if not FileAccess.file_exists(CHEMIN_STORE):
		return false
	var fichier: FileAccess = FileAccess.open(CHEMIN_STORE, FileAccess.READ)
	if fichier == null:
		return false
	var donnees: Variant = JSON.parse_string(fichier.get_as_text())
	fichier.close()
	if donnees is Dictionary:
		_memoire = donnees
		return true
	return false
func bilan() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _memoire.size()}, "error": ""}
'@

$GdOllamaClient = @'
# servers/ollama/ollama_client.gd - autoload OllamaClient (socle v2.0)
extends Node
const VERSION: String = "2.0"
const URL_DEFAUT: String = "http://127.0.0.1:11434"
signal etat_change(en_ligne: bool)
var url_base: String = URL_DEFAUT
var modele: String = "llama3.2"
var en_ligne: bool = false
func definir_url(url: String) -> void:
	if url.begins_with("http://") or url.begins_with("https://"):
		url_base = url
func definir_modele(nom: String) -> void:
	if not nom.is_empty():
		modele = nom
func marquer_etat(etat: bool) -> void:
	if en_ligne != etat:
		en_ligne = etat
		etat_change.emit(etat)
func verifier() -> bool:
	var requete: HTTPRequest = HTTPRequest.new()
	add_child(requete)
	var reponse: Array = await requete.request(url_base + "/api/tags", ["GET"], 5)
	requete.queue_free()
	return _interpreter(reponse)
func _interpreter(reponse: Array) -> bool:
	var resultat: Dictionary = reponse[0] as Dictionary
	marquer_etat(int(resultat.get("result", 0)) >= 200 and int(resultat.get("result", 0)) < 300)
	return en_ligne
func generer(prompt: String) -> Dictionary:
	if not en_ligne:
		return {"ok": false, "resultat": "", "error": "ollama hors ligne"}
	var corps: String = JSON.stringify({"model": modele, "prompt": prompt, "stream": false})
	var requete: HTTPRequest = HTTPRequest.new()
	add_child(requete)
	var erreur: Error = requete.request(url_base + "/api/generate", ["Content-Type: application/json"], HTTPClient.METHOD_POST, corps)
	if erreur != OK:
		requete.queue_free()
		return {"ok": false, "resultat": "", "error": "requete impossible"}
	var reponse: Array = await requete.request_completed
	requete.queue_free()
	var donnees: Variant = JSON.parse_string(str((reponse[3] as PackedByteArray).get_string_from_utf8()))
	if donnees is Dictionary and donnees.has("response"):
		return {"ok": true, "resultat": str(donnees["response"]), "error": ""}
	return {"ok": false, "resultat": "", "error": "reponse ollama illisible"}
func bilan() -> Dictionary:
	return {"ok": true, "resultat": {"en_ligne": en_ligne, "modele": modele, "url": url_base}, "error": ""}
'@

$GdSagaClient = @'
# servers/llm/saga_client.gd - autoload SagaClient (socle v2.0)
extends Node
const VERSION: String = "2.0"
var _cle: String = ""
var _modele: String = "gemini-2.0-flash"
func definir_cle(cle: String) -> void:
	_cle = cle.strip_edges()
func definir_modele(modele: String) -> void:
	if not modele.is_empty():
		_modele = modele
func est_configure() -> bool:
	return not _cle.is_empty()
func modele_courant() -> String:
	return _modele
func cle_masquee() -> String:
	if _cle.is_empty():
		return "aucune"
	return _cle.substr(0, 4) + "..."
func bilan() -> Dictionary:
	return {"ok": true, "resultat": {"configure": est_configure(), "modele": _modele}, "error": ""}
'@

$GdTTSService = @'
# servers/tts/tts_service.gd - autoload TTSService (socle v2.0)
extends Node
const VERSION: String = "2.0"
const PLAFOND: int = 64
signal parole_enfilee(texte: String)
var _file: Array[String] = []
var actif: bool = true
func parler(texte: String) -> void:
	if not actif or texte.strip_edges().is_empty():
		return
	if _file.size() >= PLAFOND:
		_file.remove_at(0)
	_file.append(texte)
	parole_enfilee.emit(texte)
func suivant() -> String:
	if _file.is_empty():
		return ""
	var texte: String = _file[0]
	_file.remove_at(0)
	return texte
func vider() -> void:
	_file.clear()
func en_attente() -> int:
	return _file.size()
func bilan() -> Dictionary:
	return {"ok": true, "resultat": {"file": _file.size(), "actif": actif}, "error": ""}
'@

$GdExportManager = @'
# servers/export/export_manager.gd - autoload ExportManager (socle v3.0)
extends Node
const VERSION: String = "3.0"
const DOSSIER_EXPORTS: String = "res://export_builds"
const PRESETS_NOMS: Dictionary = {"windows": "Windows Desktop", "linux": "Linux/X11", "web": "Web", "macos": "macOS"}
const PRESETS_CHEMINS: Dictionary = {"windows": "windows/Mandelkraft.exe", "linux": "linux/Mandelkraft.x86_64", "web": "web/index.html", "macos": "macos/Mandelkraft.dmg"}
signal export_finished(preset: String, ok: bool, sortie: String)
var _exports: Dictionary = {}
func enregistrer(nom: String, chemin: String) -> bool:
	if nom.is_empty() or chemin.is_empty():
		return false
	_exports[nom] = chemin
	return true
func liste() -> Array:
	return _exports.keys()
func chemin_de(nom: String) -> String:
	if _exports.has(nom):
		return str(_exports[nom])
	return ""
func compter() -> int:
	return _exports.size()
func export_by_slug(slug: String) -> String:
	var preset: String = slug.strip_edges().to_lower()
	if preset == "project":
		return exporter_projet_zip()
	if not PRESETS_NOMS.has(preset):
		export_finished.emit(preset, false, "preset inconnu : " + preset)
		return "ERREUR preset inconnu : " + preset
	var chemin: String = DOSSIER_EXPORTS.path_join(str(PRESETS_CHEMINS[preset]))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(chemin.get_base_dir()))
	var binaire: String = OS.get_executable_path()
	var args: PackedStringArray = PackedStringArray(["--headless", "--export-release", str(PRESETS_NOMS[preset]), ProjectSettings.globalize_path(chemin)])
	var sortie: Array = []
	var code: int = OS.execute(binaire, args, sortie, true)
	var ok: bool = code == 0
	var message: String = "export " + preset + " : code " + str(code)
	export_finished.emit(preset, ok, message)
	if ok:
		enregistrer(preset, chemin)
		return "OK " + chemin
	return "ERREUR " + message
func exporter_projet_zip() -> String:
	var chemin: String = DOSSIER_EXPORTS.path_join("projet_sources.zip")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER_EXPORTS))
	var zip: ZIPPacker = ZIPPacker.new()
	var err: Error = zip.open(ProjectSettings.globalize_path(chemin))
	if err != OK:
		export_finished.emit("project", false, "zip impossible : " + str(err))
		return "ERREUR zip impossible : " + str(err)
	_empaqueter_dossier("res://", zip)
	zip.close()
	enregistrer("project", chemin)
	export_finished.emit("project", true, chemin)
	return "OK " + chemin
func _empaqueter_dossier(dossier: String, zip: ZIPPacker) -> void:
	var dir: DirAccess = DirAccess.open(dossier)
	if dir == null:
		return
	dir.list_dir_begin()
	var nom: String = dir.get_next()
	while nom != "":
		if nom == "." or nom == ".." or nom == ".godot":
			nom = dir.get_next()
			continue
		var chemin: String = dossier.path_join(nom)
		if dir.current_is_dir():
			_empaqueter_dossier(chemin, zip)
		else:
			zip.start_file(chemin.trim_prefix("res://"))
			zip.write_file(FileAccess.get_file_as_string(chemin).to_utf8_buffer())
			zip.close_file()
		nom = dir.get_next()
	dir.list_dir_end()
func bilan() -> Dictionary:
	return {"ok": true, "resultat": {"exports": _exports.size(), "dossier": DOSSIER_EXPORTS}, "error": ""}
'@

$GdAIAgentManager = @'
# servers/agent/ai_agent_manager.gd - autoload AIAgentManager (socle v3.0)
extends Node
const VERSION: String = "3.0"
const PLAFOND_AGENTS: int = 32
const TOURS_DEFAUT: int = 60
const TOURS_PLAFOND: int = 15250
signal agent_declare(nom: String)
signal task_started(id: String)
signal task_step_updated(id: String, tour: int, message: String)
signal tool_executed(id: String, outil: String, resultat: String)
signal task_finished(id: String, resultat: String)
var model: String = ""
var _agents: Dictionary = {}
var _tours_max: int = TOURS_DEFAUT
var _tache_active: String = ""
func declarer(nom: String, role: String) -> bool:
	if nom.is_empty() or _agents.size() >= PLAFOND_AGENTS:
		return false
	_agents[nom] = {"role": role, "tours": 0}
	agent_declare.emit(nom)
	return true
func agent(nom: String) -> Dictionary:
	if _agents.has(nom):
		return _agents[nom]
	return {}
func incr_tours(nom: String) -> void:
	if _agents.has(nom):
		var fiche: Dictionary = _agents[nom]
		fiche["tours"] = int(fiche["tours"]) + 1
func compter() -> int:
	return _agents.size()
func set_max_turns(n: int) -> void:
	if n < 1:
		n = 1
	if n > TOURS_PLAFOND:
		n = TOURS_PLAFOND
	_tours_max = n
func max_turns() -> int:
	return _tours_max
func demarrer_tache(id: String) -> bool:
	if id.is_empty() or _tache_active != "":
		return false
	_tache_active = id
	task_started.emit(id)
	return true
func etape_tache(id: String, tour: int, message: String) -> void:
	task_step_updated.emit(id, tour, message)
func outil_tache(id: String, outil: String, resultat: String) -> void:
	tool_executed.emit(id, outil, resultat)
func finir_tache(id: String, resultat: String) -> void:
	if _tache_active == id:
		_tache_active = ""
	task_finished.emit(id, resultat)
func stop() -> void:
	if _tache_active != "":
		task_finished.emit(_tache_active, "stop demande")
		_tache_active = ""
func bilan() -> Dictionary:
	return {"ok": true, "resultat": {"agents": _agents.size(), "tours_max": _tours_max, "model": model}, "error": ""}
'@

$GdMissionControl = @'
# servers/agent/mission_control.gd - autoload MissionControl (socle v3.0)
extends Node
const VERSION: String = "3.0"
signal mission_changee(objectif: String)
signal mission_started(objectif: String)
signal worker_update(nom: String, message: String)
signal worker_finished(nom: String, ok: bool)
signal mission_finished(objectif: String, ok: bool)
const ETAT_INACTIF: String = "inactif"
const ETAT_EN_COURS: String = "en cours"
const ETAT_TERMINEE: String = "terminee"
var _objectif: String = ""
var _etat: String = ETAT_INACTIF
var _journal: Array[String] = []
func demarrer(objectif: String) -> bool:
	if objectif.strip_edges().is_empty():
		return false
	_objectif = objectif
	_etat = ETAT_EN_COURS
	_journal.append("demarrage : " + objectif)
	mission_changee.emit(objectif)
	mission_started.emit(objectif)
	return true
func launch_mission(objectif: String) -> String:
	if not demarrer(objectif):
		return "mission refusee : objectif vide"
	return "mission lancee : " + objectif
func stop_mission() -> void:
	if _etat == ETAT_EN_COURS:
		_etat = ETAT_TERMINEE
		_journal.append("interrompue : " + _objectif)
		mission_finished.emit(_objectif, false)
func terminer() -> void:
	if _etat == ETAT_EN_COURS:
		_etat = ETAT_TERMINEE
		_journal.append("terminee : " + _objectif)
		mission_finished.emit(_objectif, true)
func etat() -> String:
	return _etat
func objectif() -> String:
	return _objectif
func journal() -> Array:
	return _journal
func bilan() -> Dictionary:
	return {"ok": true, "resultat": {"etat": _etat, "objectif": _objectif}, "error": ""}
'@

$Cibles = @(
	@("addons/mandelkrafter/ai/core/ai_debogger.gd", $GdAIDebogger),
	@("servers/agent/ai_memory_store.gd", $GdAIMemoryStore),
	@("servers/ollama/ollama_client.gd", $GdOllamaClient),
	@("servers/llm/saga_client.gd", $GdSagaClient),
	@("servers/tts/tts_service.gd", $GdTTSService),
	@("servers/export/export_manager.gd", $GdExportManager),
	@("servers/agent/ai_agent_manager.gd", $GdAIAgentManager),
	@("servers/agent/mission_control.gd", $GdMissionControl)
)

$Total = 0
foreach ($p in $Cibles) {
	# v3.0 : conserve une implementation reelle (ni stub VERSION_STUB,
	# ni version anterieure du socle) ; remplace les stubs et les versions
	# anterieures du socle.
	$Existant = ""
	if (Test-Path -LiteralPath $p[0]) { $Existant = [System.IO.File]::ReadAllText($p[0]) }
	if ($Existant -eq "" -or $Existant.Contains("VERSION_STUB") -or $Existant.Contains("socle v2.0") -or $Existant.Contains("socle v2.1") -or $Existant.Contains("socle v3.0")) {
		Write-FileUtf8Force $p[0] $p[1]
	} else {
		Write-Host "deja present (implementation reelle conservee) : $($p[0])"
	}
	$Total++
	if (-not (Test-Path -LiteralPath $p[0])) { Write-Host "[SOCLE-AUTOLOADS] echec : $($p[0]) absent"; exit 1 }
}
foreach ($p in $Cibles) {
	$Contenu = [System.IO.File]::ReadAllText($p[0])
	$Ouvertes = ([regex]::Matches($Contenu, '\{')).Count
	$Fermantes = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouvertes -ne $Fermantes) { Write-Host "[SOCLE-AUTOLOADS] accolades divergentes : $($p[0])"; exit 1 }
	if ($Contenu -match ':=') { Write-Host "[SOCLE-AUTOLOADS] walrus interdit : $($p[0])"; exit 1 }
	foreach ($c in $Contenu.ToCharArray()) { if ([int]$c -gt 127) { Write-Host "[SOCLE-AUTOLOADS] ascii pur requis : $($p[0])"; exit 1 } }
}
Write-Host "[SOCLE-AUTOLOADS] $Total autoloads reels ecrits et verifies (remplacent les stubs du socle)"
exit 0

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
# addons/mandelkrafter/ai/core/ai_debogger.gd - autoload AIDebogger (socle v2.0)
extends Node
const VERSION: String = "2.0"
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
func bilan() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _journal.size(), "erreurs": _erreurs}, "error": ""}
func dump() -> String:
	return "\n".join(_journal)
'@

$GdAIMemoryStore = @'
# servers/agent/ai_memory_store.gd - autoload AIMemoryStore (socle v2.0)
extends Node
const VERSION: String = "2.0"
const PLAFOND: int = 1000
const CHEMIN_STORE: String = "user://ia/memoire.json"
var _memoire: Dictionary = {}
func ecrire(cle: String, valeur: String) -> bool:
	if cle.is_empty():
		return false
	_memoire[cle] = valeur
	if _memoire.size() > PLAFOND:
		var premiere: String = String(_memoire.keys()[0])
		_memoire.erase(premiere)
	return true
func lire(cle: String) -> String:
	if _memoire.has(cle):
		return String(_memoire[cle])
	return ""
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
	var donnees: Variant = JSON.parse_string(String((reponse[3] as PackedByteArray).get_string_from_utf8()))
	if donnees is Dictionary and donnees.has("response"):
		return {"ok": true, "resultat": String(donnees["response"]), "error": ""}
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
# servers/export/export_manager.gd - autoload ExportManager (socle v2.0)
extends Node
const VERSION: String = "2.0"
const DOSSIER_EXPORTS: String = "res://export_builds"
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
		return String(_exports[nom])
	return ""
func compter() -> int:
	return _exports.size()
func bilan() -> Dictionary:
	return {"ok": true, "resultat": {"exports": _exports.size(), "dossier": DOSSIER_EXPORTS}, "error": ""}
'@

$GdAIAgentManager = @'
# servers/agent/ai_agent_manager.gd - autoload AIAgentManager (socle v2.0)
extends Node
const VERSION: String = "2.0"
const PLAFOND_AGENTS: int = 32
signal agent_declare(nom: String)
var _agents: Dictionary = {}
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
func bilan() -> Dictionary:
	return {"ok": true, "resultat": {"agents": _agents.size()}, "error": ""}
'@

$GdMissionControl = @'
# servers/agent/mission_control.gd - autoload MissionControl (socle v2.0)
extends Node
const VERSION: String = "2.0"
signal mission_changee(objectif: String)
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
	return true
func terminer() -> void:
	if _etat == ETAT_EN_COURS:
		_etat = ETAT_TERMINEE
		_journal.append("terminee : " + _objectif)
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
	Write-FileUtf8Force $p[0] $p[1]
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

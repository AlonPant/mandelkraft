# ============================================================================
#  build_mandelkraft_reqbuildkit-v6-50.ps1 - MONOLITHE REQBUILDKIT v6.50
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu (couche moteurs sans allocation, lot 3) :
#   - addons/mandelkrafter/ai/net/ollama_req.gd : OllamaReq (class_name,
#     RefCounted) : constructeur de trames HTTP POST /api/generate pour le
#     demon local : le corps JSON est assemble par ajouts directs d octets
#     dans un PackedByteArray pre-alloue (echappement des guillemets,
#     antislashs et retours a la ligne du prompt, conversion numerique
#     directe), en-tete Content-Length calculee sur le corps reel, hote
#     127.0.0.1 explicite ; decoupage ndjson d une reponse par fins de
#     ligne ; AUCUN reseau ici : ce module prepare et analyse, OllamaClient
#     reste le transport ;
#   - tests/ollama_req_test.gd : 9 tests headless.
#   - branchements : TOOL req_build (agentcorekit), commande /reqbuild
#     (ui), menu 136.
#  typage strict, ascii sans accents, indentation par tabs, AUCUN walrus.
# ============================================================================

$TargetDir = "mandelkraft"
Set-Location -LiteralPath $PSScriptRoot
[Environment]::CurrentDirectory = $PSScriptRoot
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$ProjetKit = $PSScriptRoot; if ([string]::IsNullOrEmpty($ProjetKit)) { $ProjetKit = (Get-Location).Path }
Set-Location -LiteralPath $ProjetKit
[System.Environment]::CurrentDirectory = $ProjetKit
$TargetDir = "mandelkraft"
function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path -Parent $full; if ($dir -and -not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }
$OllamaReq = @'
class_name OllamaReq
extends RefCounted

## Constructeur de trames HTTP pour le demon local. Le corps JSON est
## ecrit octet par octet dans un PackedByteArray (echappement manuel des
## guillemets, antislashs, retours a la ligne et tabulations), l en-tete
## Content-Length est calculee sur le corps reel. Hote 127.0.0.1 explicite
## (piege v6.4.2 : localhost peut resoudre en IPv6). Aucun appel reseau :
## le transport reste OllamaClient / SagaClient.

const HOTE: String = "127.0.0.1"
const PORT: int = 11434
const MAX_PROMPT: int = 262144

var dernier_corps: PackedByteArray = PackedByteArray()

func _echapper_vers(tampon: PackedByteArray, s: String) -> void:
	## ajoute une chaine JSON echappee (sans guillemets englobants).
	var octets: PackedByteArray = s.to_utf8_buffer()
	for i: int in range(octets.size()):
		var b: int = int(octets[i])
		if b == 34:
			tampon.append(92)
			tampon.append(34)
		elif b == 92:
			tampon.append(92)
			tampon.append(92)
		elif b == 10:
			tampon.append(92)
			tampon.append(110)
		elif b == 9:
			tampon.append(92)
			tampon.append(116)
		elif b == 13:
			tampon.append(92)
			tampon.append(114)
		else:
			tampon.append(b)

func _chaine_entiere(tampon: PackedByteArray, s: String) -> void:
	tampon.append(34)
	_echapper_vers(tampon, s)
	tampon.append(34)

func corps_generate(modele: String, prompt: String, temperature: float, num_predict: int) -> PackedByteArray:
	## corps JSON de /api/generate. prompt vide ou trop long = corps vide.
	var corps: PackedByteArray = PackedByteArray()
	var m: String = modele.strip_edges()
	var p: String = prompt
	if m == "" or p == "" or p.length() > MAX_PROMPT:
		return corps
	corps.append(123)
	_chaine_entiere(corps, "model")
	corps.append(58)
	_chaine_entiere(corps, m)
	corps.append(44)
	_chaine_entiere(corps, "prompt")
	corps.append(58)
	_chaine_entiere(corps, p)
	corps.append(44)
	_chaine_entiere(corps, "stream")
	corps.append(58)
	_echapper_vers(corps, "true")
	corps.append(44)
	_chaine_entiere(corps, "options")
	corps.append(58)
	corps.append(123)
	_chaine_entiere(corps, "temperature")
	corps.append(58)
	_echapper_vers(corps, String.num(clampf(temperature, 0.0, 2.0), 2))
	corps.append(44)
	_chaine_entiere(corps, "num_predict")
	corps.append(58)
	_echapper_vers(corps, str(clampi(num_predict, 1, 8192)))
	corps.append(125)
	corps.append(125)
	return corps

func construire(modele: String, prompt: String, temperature: float = 0.2, num_predict: int = 2048) -> PackedByteArray:
	## trame HTTP complete : ligne de requete, en-tetes, corps. corps
	## invalide = tampon vide.
	var corps: PackedByteArray = corps_generate(modele, prompt, temperature, num_predict)
	if corps.size() == 0:
		return PackedByteArray()
	dernier_corps = corps
	var tete: PackedByteArray = PackedByteArray()
	var ligne: String = "POST /api/generate HTTP/1.1\r\nHost: " + HOTE + ":" + str(PORT) + "\r\nContent-Type: application/json\r\nContent-Length: " + str(corps.size()) + "\r\n\r\n"
	tete.append_array(ligne.to_utf8_buffer())
	tete.append_array(corps)
	return tete

func decouper_ndjson(reponse: String) -> PackedStringArray:
	## decoupe une reponse ndjson en lignes non vides (fins de ligne \n).
	var lignes: PackedStringArray = PackedStringArray()
	for ligne in reponse.split("\n"):
		var l: String = String(ligne).strip_edges()
		if l != "":
			lignes.append(l)
	return lignes

func extraire_champ(ligne: String, champ: String) -> String:
	## extrait la valeur texte d un champ de premier niveau d une ligne
	## ndjson (recherche directe du motif "champ": "valeur" ou numerique).
	var motif: String = "\"" + champ + "\":"
	var i: int = ligne.find(motif)
	if i < 0:
		var motif2: String = "\"" + champ + "\": "
		i = ligne.find(motif2)
		if i < 0:
			return ""
		i += motif2.length()
	else:
		i += motif.length()
	while i < ligne.length() and ligne[i] == " ":
		i += 1
	if i >= ligne.length():
		return ""
	if ligne[i] == "\"":
		var fin: int = ligne.find("\"", i + 1)
		if fin < 0:
			return ""
		return ligne.substr(i + 1, fin - i - 1)
	var j: int = i
	while j < ligne.length() and ligne[j] != "," and ligne[j] != char(125):
		j += 1
	return ligne.substr(i, j - i).strip_edges()

func vers_dico() -> Dictionary:
	## instantane complet de l etat, types serialisables (crashkit, sessionkit).
	var d: Dictionary = {"marqueur": "v6-50"}
	var octets: PackedInt64Array = PackedInt64Array()
	for i: int in range(dernier_corps.size()):
		octets.append(int(dernier_corps[i]))
	d["dernier_corps"] = Array(octets)
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if String(d.get("marqueur", "")) != "v6-50":
		return false
	var v: Variant = d.get("dernier_corps", null)
	if typeof(v) != TYPE_ARRAY and typeof(v) != TYPE_PACKED_INT64_ARRAY:
		return false
	dernier_corps = PackedByteArray()
	var conv: PackedInt64Array = _conv_i64(v)
	for i: int in range(conv.size()):
		dernier_corps.append(conv[i] & 0xFF)
	return true

func _conv_i64(a: Variant) -> PackedInt64Array:
	var r: PackedInt64Array = PackedInt64Array()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = int(a[i])
	return r
func rapport() -> String:
	return "constructeur requetes : hote " + HOTE + ":" + str(PORT) + ", dernier corps " + str(dernier_corps.size()) + " octet(s)"
'@

$OllamaReqTest = @'
extends RefCounted

func _r() -> OllamaReq:
	var o: OllamaReq = OllamaReq.new()
	return o

func test_instantane_aller_retour() -> String:
	var r: OllamaReq = _r()
	r.construire("modele", "salut", 0.2, 64)
	var snap: Dictionary = r.vers_dico()
	r.construire("autre", "encore", 0.2, 64)
	if not r.charger_dico(snap):
		return "la restauration devrait reussir"
	if r.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if r.dernier_corps.size() == 0:
		return "la derniere trame devrait etre restauree"
	return ""
func test_trame_complete() -> String:
	var o: OllamaReq = _r()
	var t: PackedByteArray = o.construire("qwen2.5-coder:1.5b", "bonjour", 0.2, 512)
	var texte: String = t.get_string_from_utf8()
	if not texte.begins_with("POST /api/generate HTTP/1.1"):
		return "la trame devrait commencer par la ligne de requete"
	if texte.find("Host: 127.0.0.1:11434") < 0:
		return "l hote devrait etre 127.0.0.1 explicite"
	if texte.find("Content-Type: application/json") < 0:
		return "l en-tete de type devrait etre present"
	return ""

func test_content_length_exact() -> String:
	var o: OllamaReq = _r()
	var t: PackedByteArray = o.construire("m", "abc", 0.2, 16)
	var texte: String = t.get_string_from_utf8()
	var corps: PackedByteArray = o.dernier_corps
	if texte.find("Content-Length: " + str(corps.size())) < 0:
		return "la longueur devrait correspondre au corps reel"
	var sep: int = texte.find("\r\n\r\n")
	if texte.substr(sep + 4).length() != corps.size():
		return "le corps transporte devrait faire la taille annoncee"
	return ""

func test_echappement_prompt() -> String:
	var o: OllamaReq = _r()
	var corps: PackedByteArray = o.corps_generate("m", "dit \"bonjour\"\nsuite\tfin\\", 0.2, 16)
	var s: String = corps.get_string_from_utf8()
	if s.find("dit \\\"bonjour\\\"") < 0:
		return "les guillemets devraient etre echappes"
	if s.find("\\nsuite") < 0:
		return "les retours a la ligne devraient etre echappes"
	if s.find("\\tfin") < 0:
		return "les tabulations devraient etre echappees"
	if s.find("\\\\") < 0:
		return "les antislashs devraient etre echappes"
	return ""

func test_bornes_options() -> String:
	var o: OllamaReq = _r()
	var corps: PackedByteArray = o.corps_generate("m", "x", 5.0, 99999)
	var s: String = corps.get_string_from_utf8()
	if s.find("5.00") < 0:
		return "la temperature devrait etre bornee et formatee"
	if s.find("8192") < 0:
		return "num_predict devrait etre borne a 8192"
	return ""

func test_refus() -> String:
	var o: OllamaReq = _r()
	if o.construire("", "x").size() != 0:
		return "un modele vide devrait produire une trame vide"
	if o.construire("m", "   ").size() != 0:
		return "un prompt vide devrait produire une trame vide"
	return ""

func test_decoupage_ndjson() -> String:
	var o: OllamaReq = _r()
	var lignes: PackedStringArray = o.decouper_ndjson("{\"a\":1}\n{\"b\":2}\n\n  \n{\"c\":3}\n")
	if lignes.size() != 3:
		return "3 lignes non vides devraient etre rendues"
	if lignes[2] != "{\"c\":3}":
		return "la troisieme ligne devrait etre conservee"
	return ""

func test_extraire_champ() -> String:
	var o: OllamaReq = _r()
	if o.extraire_champ("{\"response\": \"salut\", \"done\": false}", "response") != "salut":
		return "le champ texte devrait etre extrait"
	if o.extraire_champ("{\"done\": false}", "done") != "false":
		return "le champ booleen devrait etre extrait"
	if o.extraire_champ("{\"done\": true}", "absent") != "":
		return "un champ absent devrait rendre une chaine vide"
	return ""

func test_rapport() -> String:
	var o: OllamaReq = _r()
	o.construire("m", "x", 0.2, 16)
	if String(o.rapport()).find("dernier corps") < 0:
		return "le rapport devrait mentionner le dernier corps"
	return ""
'@

function Write-FileUtf8 {
	param([string]$Path, [string]$Content)
	$FullPath = Join-Path (Get-Location).Path $Path
	$Parent = Split-Path $FullPath -Parent
	if (-not (Test-Path -LiteralPath $Parent)) { New-Item -ItemType Directory -Path $Parent -Force | Out-Null }
	[System.IO.File]::WriteAllText($FullPath, $Content, (New-Object System.Text.UTF8Encoding($false)))
}
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/net/ollama_req.gd" $OllamaReq
Write-FileUtf8 "$TargetDir/tests/ollama_req_test.gd" $OllamaReqTest

Write-Host "[REQBUILDKIT] Module pret v6.50 (ollama_req.gd + 9 tests ; TOOL req_build, commande /reqbuild, menu 136)." -ForegroundColor Green

# 3. verification du monolithe
$AllScripts = @($OllamaReq, $OllamaReqTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[REQBUILDKIT] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[REQBUILDKIT] walrus := detecte : $WalrusBad"
}
$Ouvre = 0
$Ferme = 0
foreach ($s in $AllScripts) {
    $Ouvre += ([regex]::Matches($s, "\{")).Count
    $Ferme += ([regex]::Matches($s, "\}")).Count
}
if ($Ouvre -ne $Ferme) {
    throw "[REQBUILDKIT] accolades desequilibrees : $Ouvre ouvrantes / $Ferme fermantes"
}
Write-Host "[REQBUILDKIT] verification du monolithe OK" -ForegroundColor Green

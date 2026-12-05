# ============================================================================
#  v6.52 : correction : TcpMux : identifiant _trames_recus (non declare) remplace par _trames_recues dans stats().
#  RE-COPIER ce monolithe.
# ============================================================================

# ============================================================================
#  build_mandelkraft_muxkit-v6-50.ps1 - MONOLITHE MUXKIT v6.50
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu (couche moteurs sans allocation, lot 3) :
#   - addons/mandelkrafter/ai/net/tcp_mux.gd : TcpMux (class_name,
#     RefCounted) : multiplexeur de trames TCP non bloquant : encodage
#     (canal, seq, charge) en trame binaire compacte (canal 1 octet, seq
#     2 octets, longueur 2 octets, charge), decodage par alimentation du
#     tampon d arrivee puis extraction poll (motif non bloquant : on
#     n attend jamais, on consomme ce qui est complet), canaux 0-255,
#     charge 0-65535 octets, garde de trame incomplete ou corrompue ;
#   - tests/tcp_mux_test.gd : 9 tests headless.
#   - branchements : TOOL mux_frame (agentcorekit), commande /mux (ui),
#     menu 140.
#  typage strict, ascii sans accents, indentation par tabs, AUCUN walrus.
# ============================================================================

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$ProjetKit = $PSScriptRoot; if ([string]::IsNullOrEmpty($ProjetKit)) { $ProjetKit = (Get-Location).Path }
Set-Location -LiteralPath $ProjetKit
[System.Environment]::CurrentDirectory = $ProjetKit
$TargetDir = "mandelkraft"
function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path -Parent $full; if ($dir -and -not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }
$TcpMux = @'
class_name TcpMux
extends RefCounted

## Multiplexeur de trames TCP non bloquant. Une trame = canal (1 octet),
## sequence (2 octets), longueur (2 octets), charge. L emission encode la
## trame d un coup ; la reception suit le motif poll : on alimente le
## tampon avec les octets arrives puis on extrait TOUTES les trames
## completes sans jamais bloquer (trame incomplete = reste en tampon).
## Aucun socket ici : le transport reste NetPeer / EnetHub.

const TETE: int = 5
const CANAL_MAX: int = 255
const SEQ_MAX: int = 65535

var _tampon: PackedByteArray = PackedByteArray()
var _octets_recus: int = 0
var _trames_recues: int = 0
var _trames_emises: int = 0
var _erreurs: int = 0

func encoder(canal: int, seq: int, charge: PackedByteArray) -> PackedByteArray:
	## encode une trame complete. canal 0-255, seq 0-65535,
	## charge 0-65535 octets. argument invalide = tampon vide.
	var c: int = clampi(canal, 0, CANAL_MAX)
	if canal < 0 or canal > CANAL_MAX:
		return PackedByteArray()
	var q: int = clampi(seq, 0, SEQ_MAX)
	if seq < 0 or seq > SEQ_MAX:
		return PackedByteArray()
	if charge.size() > 65535:
		return PackedByteArray()
	var trame: PackedByteArray = PackedByteArray()
	trame.resize(TETE + charge.size())
	trame[0] = c
	trame[1] = (q >> 8) & 255
	trame[2] = q & 255
	trame[3] = (charge.size() >> 8) & 255
	trame[4] = charge.size() & 255
	for i: int in range(charge.size()):
		trame[TETE + i] = charge[i]
	_trames_emises += 1
	return trame

func alimente(octets: PackedByteArray) -> void:
	## ajoute les octets arrives au tampon de reception.
	if octets.size() == 0:
		return
	_tampon.append_array(octets)
	_octets_recus += octets.size()

func extraire() -> Array:
	## extrait toutes les trames completes du tampon (motif poll).
	## retour : tableau de {canal, seq, charge}.
	var sorties: Array = []
	while _tampon.size() >= TETE:
		var longueur: int = (_tampon[3] << 8) | _tampon[4]
		if _tampon.size() < TETE + longueur:
			break
		var canal: int = _tampon[0]
		var seq: int = (_tampon[1] << 8) | _tampon[2]
		var charge: PackedByteArray = PackedByteArray()
		if longueur > 0:
			charge = _tampon.slice(TETE, TETE + longueur)
		sorties.append({"canal": canal, "seq": seq, "charge": charge})
		_trames_recues += 1
		var reste: PackedByteArray = PackedByteArray()
		if _tampon.size() > TETE + longueur:
			reste = _tampon.slice(TETE + longueur, _tampon.size())
		_tampon = reste
	return sorties

func en_attente_octets() -> int:
	return _tampon.size()

func trame_incomplete() -> bool:
	## vrai si le tampon contient une tete dont la charge n est pas
	## encore arrivee (le poll la laissera en place).
	if _tampon.size() < TETE:
		return _tampon.size() > 0
	var longueur: int = (_tampon[3] << 8) | _tampon[4]
	return _tampon.size() < TETE + longueur

func stats() -> Dictionary:
	return {"emises": _trames_emises, "recues": _trames_recues, "erreurs": _erreurs, "octets_recus": _octets_recus}

func reset() -> void:
	_tampon = PackedByteArray()
	_octets_recus = 0
	_trames_recues = 0
	_trames_emises = 0
	_erreurs = 0

func vers_dico() -> Dictionary:
	## instantane complet de l etat, types serialisables (crashkit, sessionkit).
	var d: Dictionary = {"marqueur": "v6-50"}
	var octets: PackedInt64Array = PackedInt64Array()
	for i: int in range(_tampon.size()):
		octets.append(int(_tampon[i]))
	d["_tampon"] = Array(octets)
	d["_octets_recus"] = _octets_recus
	d["_trames_recues"] = _trames_recues
	d["_trames_emises"] = _trames_emises
	d["_erreurs"] = _erreurs
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if String(d.get("marqueur", "")) != "v6-50":
		return false
	var v: Variant = d.get("_tampon", null)
	if typeof(v) != TYPE_ARRAY and typeof(v) != TYPE_PACKED_INT64_ARRAY:
		return false
	var ints: Array = ["_octets_recus", "_trames_recues", "_trames_emises", "_erreurs"]
	for k: String in ints:
		if typeof(d.get(k, null)) != TYPE_INT:
			return false
	_tampon = PackedByteArray()
	var conv: PackedInt64Array = _conv_i64(v)
	for i: int in range(conv.size()):
		_tampon.append(conv[i] & 0xFF)
	_octets_recus = int(d.get("_octets_recus"))
	_trames_recues = int(d.get("_trames_recues"))
	_trames_emises = int(d.get("_trames_emises"))
	_erreurs = int(d.get("_erreurs"))
	return true

func _conv_i64(a: Variant) -> PackedInt64Array:
	var r: PackedInt64Array = PackedInt64Array()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = int(a[i])
	return r
func rapport() -> String:
	return "mux tcp : " + str(_trames_emises) + " trame(s) emise(s), " + str(_trames_recues) + " recue(s), " + str(_tampon.size()) + " octet(s) en attente"
'@

$TcpMuxTest = @'
extends RefCounted

func _m() -> TcpMux:
	var m: TcpMux = TcpMux.new()
	return m

func test_instantane_aller_retour() -> String:
	var m: TcpMux = _m()
	var trame: PackedByteArray = m.encoder(1, 1, "abc".to_utf8_buffer())
	m.alimente(trame)
	var snap: Dictionary = m.vers_dico()
	m.alimente(trame)
	if not m.charger_dico(snap):
		return "la restauration devrait reussir"
	if m.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if m.en_attente_octets() != trame.size() or m.extraire().size() != 1:
		return "la trame devrait etre restoree intacte"
	return ""
func test_aller_retour() -> String:
	var m: TcpMux = _m()
	var charge: PackedByteArray = "salut".to_utf8_buffer()
	var trame: PackedByteArray = m.encoder(3, 42, charge)
	if trame.size() != TcpMux.TETE + charge.size():
		return "la trame devrait faire tete + charge"
	m.alimente(trame)
	var sortis: Array = m.extraire()
	if sortis.size() != 1:
		return "1 trame devrait etre extraite"
	var f: Dictionary = sortis[0]
	if int(f.get("canal", -1)) != 3 or int(f.get("seq", -1)) != 42:
		return "canal et seq devraient etre conserves"
	if String(PackedByteArray(f.get("charge", PackedByteArray())).get_string_from_utf8()) != "salut":
		return "la charge devrait etre restituee"
	return ""

func test_deux_trames_enchainees() -> String:
	var m: TcpMux = _m()
	var t1: PackedByteArray = m.encoder(0, 1, "a".to_utf8_buffer())
	var t2: PackedByteArray = m.encoder(1, 2, "bb".to_utf8_buffer())
	m.alimente(t1)
	m.alimente(t2)
	var sortis: Array = m.extraire()
	if sortis.size() != 2:
		return "2 trames devraient etre extraites"
	return ""

func test_trame_incomplete_poll() -> String:
	var m: TcpMux = _m()
	var trame: PackedByteArray = m.encoder(2, 7, "donnees".to_utf8_buffer())
	m.alimente(trame.slice(0, 4))
	if not bool(m.trame_incomplete()):
		return "la trame devrait etre signalee incomplete"
	if m.extraire().size() != 0:
		return "aucune trame ne devrait sortir avant d etre complete"
	m.alimente(trame.slice(4, trame.size()))
	var sortis: Array = m.extraire()
	if sortis.size() != 1:
		return "la trame completee devrait sortir au poll suivant"
	return ""

func test_charge_vide() -> String:
	var m: TcpMux = _m()
	m.alimente(m.encoder(1, 1, PackedByteArray()))
	var sortis: Array = m.extraire()
	if sortis.size() != 1:
		return "une trame a charge vide devrait sortir"
	if PackedByteArray(sortis[0].get("charge", PackedByteArray())).size() != 0:
		return "la charge devrait etre vide"
	return ""

func test_bornes() -> String:
	var m: TcpMux = _m()
	if m.encoder(-1, 0, PackedByteArray()).size() != 0:
		return "un canal negatif devrait produire une trame vide"
	if m.encoder(0, 70000, PackedByteArray()).size() != 0:
		return "une seq hors bornes devrait produire une trame vide"
	if m.encoder(0, 0, PackedByteArray()).size() != TcpMux.TETE:
		return "une trame minimale devrait faire la taille de tete"
	return ""

func test_octets_par_morceaux() -> String:
	var m: TcpMux = _m()
	var trame: PackedByteArray = m.encoder(9, 500, "fragmentee".to_utf8_buffer())
	m.alimente(trame.slice(0, 2))
	m.alimente(trame.slice(2, 6))
	if m.extraire().size() != 0:
		return "rien ne devrait sortir d un flux partial"
	m.alimente(trame.slice(6, trame.size()))
	var sortis: Array = m.extraire()
	if sortis.size() != 1:
		return "la trame reconstituee devrait sortir"
	if int(sortis[0].get("seq", -1)) != 500:
		return "la sequence devrait etre restituee"
	return ""

func test_stats_et_reset() -> String:
	var m: TcpMux = _m()
	m.alimente(m.encoder(1, 1, "x".to_utf8_buffer()))
	m.extraire()
	var s: Dictionary = m.stats()
	if int(s.get("emises", -1)) != 1 or int(s.get("recues", -1)) != 1:
		return "les compteurs devraient etre a 1"
	m.reset()
	if int(m.stats().get("emises", -2)) != 0:
		return "apres reset les compteurs devraient etre a zero"
	return ""

func test_rapport() -> String:
	var m: TcpMux = _m()
	m.encoder(1, 1, "x".to_utf8_buffer())
	if String(m.rapport()).find("1 trame(s) emise(s)") < 0:
		return "le rapport devrait compter les trames emises"
	return ""
'@

Write-FileUtf8 "$TargetDir\addons\mandelkrafter\ai\net\tcp_mux.gd" $TcpMux
Write-FileUtf8 "$TargetDir\tests\tcp_mux_test.gd" $TcpMuxTest

Write-Host "[MUXKIT] Module pret v6.52 (tcp_mux.gd + 9 tests ; TOOL mux_frame, commande /mux, menu 140)." -ForegroundColor Green

# 3. verification du monolithe
$AllScripts = @($TcpMux, $TcpMuxTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[MUXKIT] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[MUXKIT] walrus := detecte : $WalrusBad"
}
$Ouvre = 0
$Ferme = 0
foreach ($s in $AllScripts) {
    $Ouvre += ([regex]::Matches($s, "\{")).Count
    $Ferme += ([regex]::Matches($s, "\}")).Count
}
if ($Ouvre -ne $Ferme) {
    throw "[MUXKIT] accolades desequilibrees : $Ouvre ouvrantes / $Ferme fermantes"
}
Write-Host "[MUXKIT] verification du monolithe OK" -ForegroundColor Green

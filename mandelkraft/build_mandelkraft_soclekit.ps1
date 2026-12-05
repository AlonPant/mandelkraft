# ============================================================================
#  v6.56 : NOUVEAU monolithe : socle zero-allocation, lot 2 (specs
#  aspirantes restantes du savoir projet) :
#   - fsm_flat.gd : machine a etats finie en table plate PackedInt32Array
#     (transitions[etat * nb_events + event] = cible, -1 = interdite),
#     plafonds 256 etats / 64 events ;
#   - delta_ser.gd : encodage binaire delta par XOR d entiers 64 bits
#     (entete 4 octets, valeurs repetees = octets nuls), plafond 4096 ;
#   - knn_flat.gd : k plus proches voisins par similarite cosinus sur
#     embeddings PackedFloat32Array, plafonds 1024 dimensions / 4096
#     vecteurs.
#  Pur calcul GDScript : aucun fichier, aucun reseau, aucun thread.
#  Tests headless inclus (21 tests). A executer APRES build_mandelkraft_base.ps1.
#  RE-COPIER ce monolithe.
# ============================================================================

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
Set-Location -LiteralPath $PSScriptRoot
[Environment]::CurrentDirectory = $PSScriptRoot
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

Write-Host "[SOCLEKIT] installation du socle zero-allocation lot 2 v6.56..." -ForegroundColor Cyan

function Write-FileUtf8([string]$Path, [string]$Content) {
    if (Test-Path -LiteralPath $Path) {
        Write-Host "deja present, conserve : $Path" -ForegroundColor DarkGray
        return
    }
    $Parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $Parent)) {
        New-Item -ItemType Directory -Path $Parent -Force | Out-Null
    }
    $__DirE = Split-Path -Parent $Path; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Path, $Content, $Utf8NoBom)
    Write-Host "installe : $Path" -ForegroundColor Green
}

# ---------------------------------------------------------------------------
# 1. fsm_flat.gd : machine a etats en table plate (class_name FsmFlat)
# ---------------------------------------------------------------------------
$FsmFlat = @'
class_name FsmFlat
extends RefCounted
## FsmFlat : machine a etats finie en table plate PackedInt32Array.
## transitions[etat * nb_events + event] = cible, -1 = transition
## interdite. aucune allocation apres construit(). plafonds 256 etats
## et 64 events.

const MAX_ETATS: int = 256
const MAX_EVENTS: int = 64

var _table: PackedInt32Array = PackedInt32Array()
var _nb_etats: int = 0
var _nb_events: int = 0

func construit(nb_etats: int, nb_events: int, transitions: Array) -> Dictionary:
	if nb_etats <= 0 or nb_etats > MAX_ETATS or nb_events <= 0 or nb_events > MAX_EVENTS:
		return {"ok": false, "error": "dimensions invalides (max 256 etats, 64 events)"}
	_nb_etats = nb_etats
	_nb_events = nb_events
	_table = PackedInt32Array()
	_table.resize(nb_etats * nb_events)
	for i: int in _table.size():
		_table[i] = -1
	for t: Variant in transitions:
		var tr: Array = t as Array
		if tr == null or tr.size() != 3:
			_nb_etats = 0
			return {"ok": false, "error": "transition mal formee (etat, event, cible)"}
		var e: int = int(tr[0])
		var v: int = int(tr[1])
		var c: int = int(tr[2])
		if e < 0 or e >= nb_etats or v < 0 or v >= nb_events or c < 0 or c >= nb_etats:
			_nb_etats = 0
			return {"ok": false, "error": "transition hors bornes"}
		_table[e * nb_events + v] = c
	return {"ok": true, "error": ""}

func avance(etat: int, event: int) -> Dictionary:
	if _nb_etats == 0:
		return {"ok": false, "etat": -1, "error": "machine non construite"}
	if etat < 0 or etat >= _nb_etats or event < 0 or event >= _nb_events:
		return {"ok": false, "etat": -1, "error": "etat ou event hors bornes"}
	var c: int = _table[etat * _nb_events + event]
	if c < 0:
		return {"ok": false, "etat": -1, "error": "transition interdite"}
	return {"ok": true, "etat": c, "error": ""}

func nb_etats() -> int:
	return _nb_etats

func nb_events() -> int:
	return _nb_events
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/fsm_flat.gd" $FsmFlat

# ---------------------------------------------------------------------------
# 2. fsm_flat_test.gd : 7 tests headless
# ---------------------------------------------------------------------------
$FsmFlatTest = @'
extends RefCounted
## tests de FsmFlat : construction, transitions valides et interdites,
## hors bornes, machine non construite, transitions mal formees, plafonds.

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/core/fsm_flat.gd")
	g.reload()
	return g.new()

func test_construit_et_avance() -> String:
	var f: RefCounted = _fresh()
	var r: Dictionary = f.call("construit", 2, 2, [[0, 0, 1], [1, 1, 0]])
	if not bool(r.get("ok", false)):
		return "la construction devrait reussir : " + str(r)
	var a: Dictionary = f.call("avance", 0, 0)
	if not bool(a.get("ok", false)) or int(a.get("etat", -1)) != 1:
		return "la transition 0 -event 0 devrait mener a 1 : " + str(a)
	var b: Dictionary = f.call("avance", 1, 1)
	if int(b.get("etat", -1)) != 0:
		return "la transition 1 -event 1 devrait mener a 0 : " + str(b)
	return ""

func test_transition_interdite() -> String:
	var f: RefCounted = _fresh()
	f.call("construit", 2, 2, [[0, 0, 1]])
	var a: Dictionary = f.call("avance", 0, 1)
	if bool(a.get("ok", false)):
		return "une transition non declaree devrait etre interdite"
	if String(a.get("error", "")) != "transition interdite":
		return "l erreur devrait nommer la transition interdite : " + str(a)
	return ""

func test_hors_bornes() -> String:
	var f: RefCounted = _fresh()
	f.call("construit", 2, 2, [[0, 0, 1]])
	if bool(f.call("avance", 2, 0).get("ok", false)):
		return "un etat hors bornes devrait echouer"
	if bool(f.call("avance", 0, 5).get("ok", false)):
		return "un event hors bornes devrait echouer"
	if bool(f.call("avance", -1, 0).get("ok", false)):
		return "un etat negatif devrait echouer"
	return ""

func test_machine_non_construite() -> String:
	var f: RefCounted = _fresh()
	var a: Dictionary = f.call("avance", 0, 0)
	if bool(a.get("ok", false)):
		return "avance sur machine non construite devrait echouer"
	if String(a.get("error", "")) != "machine non construite":
		return "l erreur devrait nommer la machine non construite : " + str(a)
	return ""

func test_transition_mal_formee() -> String:
	var f: RefCounted = _fresh()
	if bool(f.call("construit", 2, 2, [[0, 0]]).get("ok", false)):
		return "une transition a 2 elements devrait etre refusee"
	if bool(f.call("construit", 2, 2, [[0, 0, 9]]).get("ok", false)):
		return "une cible hors bornes devrait etre refusee"
	if int(f.call("nb_etats")) != 0:
		return "un echec de construction devrait laisser la machine vide"
	return ""

func test_plafonds() -> String:
	var f: RefCounted = _fresh()
	if bool(f.call("construit", 257, 2, []).get("ok", false)):
		return "257 etats devraient etre refuses"
	if bool(f.call("construit", 2, 65, []).get("ok", false)):
		return "65 events devraient etre refuses"
	if bool(f.call("construit", 0, 2, []).get("ok", false)):
		return "zero etat devrait etre refuse"
	return ""

func test_reconstruction() -> String:
	var f: RefCounted = _fresh()
	f.call("construit", 2, 2, [[0, 0, 1]])
	f.call("construit", 3, 2, [[0, 0, 2]])
	if int(f.call("nb_etats")) != 3:
		return "la reconstruction devrait remplacer la machine"
	if int(f.call("avance", 0, 0).get("etat", -1)) != 2:
		return "la nouvelle table devrait faire foi"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/fsm_flat_test.gd" $FsmFlatTest

# ---------------------------------------------------------------------------
# 3. delta_ser.gd : encodage delta XOR (class_name DeltaSer)
# ---------------------------------------------------------------------------
$DeltaSer = @'
class_name DeltaSer
extends RefCounted
## DeltaSer : encodage binaire delta par XOR d un tableau d entiers 64
## bits. format : 4 octets (nombre d elements) puis 8 octets par element
## (XOR avec la valeur precedente, premiere valeur brute). valeurs
## repetees = octets nuls. plafond 4096 elements.

const MAX_ELEMENTS: int = 4096

func encode(valeurs: PackedInt64Array) -> PackedByteArray:
	var n: int = valeurs.size()
	if n > MAX_ELEMENTS:
		return PackedByteArray()
	var octets: PackedByteArray = PackedByteArray()
	octets.resize(4 + n * 8)
	octets.encode_s32(0, n)
	var precedent: int = 0
	for i: int in n:
		var v: int = valeurs[i]
		octets.encode_s64(4 + i * 8, v ^ precedent)
		precedent = v
	return octets

func decode(octets: PackedByteArray) -> Dictionary:
	if octets.size() < 4:
		return {"ok": false, "valeurs": PackedInt64Array(), "error": "entete absent"}
	var n: int = octets.decode_s32(0)
	if n < 0 or n > MAX_ELEMENTS:
		return {"ok": false, "valeurs": PackedInt64Array(), "error": "nombre d elements invalide"}
	if octets.size() < 4 + n * 8:
		return {"ok": false, "valeurs": PackedInt64Array(), "error": "donnees tronquees"}
	var sortie: PackedInt64Array = PackedInt64Array()
	var precedent: int = 0
	for i: int in n:
		var v: int = octets.decode_s64(4 + i * 8) ^ precedent
		sortie.append(v)
		precedent = v
	return {"ok": true, "valeurs": sortie, "error": ""}
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/delta_ser.gd" $DeltaSer

# ---------------------------------------------------------------------------
# 4. delta_ser_test.gd : 7 tests headless
# ---------------------------------------------------------------------------
$DeltaSerTest = @'
extends RefCounted
## tests de DeltaSer : aller-retour, valeurs repetees, negatifs, vide,
## troncature, entete invalide, plafond.

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/core/delta_ser.gd")
	g.reload()
	return g.new()

func test_aller_retour() -> String:
	var d: RefCounted = _fresh()
	var valeurs: PackedInt64Array = PackedInt64Array([10, 14, 14, 9, 1000])
	var r: Dictionary = d.call("decode", d.call("encode", valeurs))
	if not bool(r.get("ok", false)):
		return "le decode devrait reussir : " + str(r)
	if (r.get("valeurs", null) as PackedInt64Array) != valeurs:
		return "le decode devrait restituer les valeurs : " + str(r)
	return ""

func test_valeurs_repetees() -> String:
	var d: RefCounted = _fresh()
	var valeurs: PackedInt64Array = PackedInt64Array([7, 7, 7, 7])
	var octets: PackedByteArray = d.call("encode", valeurs)
	for i: int in 3:
		if octets.decode_s64(4 + (i + 1) * 8) != 0:
			return "les valeurs repetees devraient encoder en XOR nul"
	return ""

func test_negatifs() -> String:
	var d: RefCounted = _fresh()
	var valeurs: PackedInt64Array = PackedInt64Array([-1, -5, 3])
	var r: Dictionary = d.call("decode", d.call("encode", valeurs))
	if (r.get("valeurs", null) as PackedInt64Array) != valeurs:
		return "les valeurs negatives devraient traverser l encodage : " + str(r)
	return ""

func test_vide() -> String:
	var d: RefCounted = _fresh()
	var r: Dictionary = d.call("decode", d.call("encode", PackedInt64Array()))
	if not bool(r.get("ok", false)) or (r.get("valeurs", null) as PackedInt64Array).size() != 0:
		return "un tableau vide devrait encoder et decoder : " + str(r)
	return ""

func test_tronque() -> String:
	var d: RefCounted = _fresh()
	var octets: PackedByteArray = d.call("encode", PackedInt64Array([1, 2, 3]))
	var coupe: PackedByteArray = octets.slice(0, octets.size() - 4)
	if bool(d.call("decode", coupe).get("ok", false)):
		return "des donnees tronquees devraient etre refusees"
	return ""

func test_entete_invalide() -> String:
	var d: RefCounted = _fresh()
	if bool(d.call("decode", PackedByteArray()).get("ok", false)):
		return "un flux vide devrait etre refuse (entete absent)"
	var faux: PackedByteArray = PackedByteArray()
	faux.resize(12)
	faux.encode_s32(0, 999999)
	if bool(d.call("decode", faux).get("ok", false)):
		return "un nombre d elements invalide devrait etre refuse"
	return ""

func test_plafond() -> String:
	var d: RefCounted = _fresh()
	var trop: PackedInt64Array = PackedInt64Array()
	trop.resize(4097)
	if (d.call("encode", trop) as PackedByteArray).size() != 0:
		return "un encodage de 4097 elements devrait renvoyer vide (max 4096)"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/delta_ser_test.gd" $DeltaSerTest

# ---------------------------------------------------------------------------
# 5. knn_flat.gd : k plus proches voisins cosinus (class_name KnnFlat)
# ---------------------------------------------------------------------------
$KnnFlat = @'
class_name KnnFlat
extends RefCounted
## KnnFlat : recherche des k plus proches voisins par similarite cosinus
## sur des embeddings PackedFloat32Array. pur calcul, plafonds 1024
## dimensions et 4096 vecteurs. resultats tries par score decroissant.

const MAX_DIM: int = 1024
const MAX_VECTEURS: int = 4096

func score(requete: PackedFloat32Array, vecteur: PackedFloat32Array) -> Dictionary:
	if requete.size() == 0 or requete.size() > MAX_DIM:
		return {"ok": false, "score": 0.0, "error": "dimension de requete invalide"}
	if vecteur.size() != requete.size():
		return {"ok": false, "score": 0.0, "error": "dimensions incompatibles"}
	var produit: float = 0.0
	var norme_q: float = 0.0
	var norme_v: float = 0.0
	for i: int in requete.size():
		produit += requete[i] * vecteur[i]
		norme_q += requete[i] * requete[i]
		norme_v += vecteur[i] * vecteur[i]
	if norme_q <= 0.0 or norme_v <= 0.0:
		return {"ok": false, "score": 0.0, "error": "vecteur nul"}
	return {"ok": true, "score": produit / sqrt(norme_q * norme_v), "error": ""}

func recherche(requete: PackedFloat32Array, index: Array, k: int) -> Dictionary:
	if requete.size() == 0 or requete.size() > MAX_DIM:
		return {"ok": false, "resultats": [], "error": "dimension de requete invalide"}
	if index.size() == 0 or index.size() > MAX_VECTEURS:
		return {"ok": false, "resultats": [], "error": "index vide ou trop grand"}
	if k <= 0:
		return {"ok": false, "resultats": [], "error": "k invalide"}
	var resultats: Array = []
	for idx: int in index.size():
		var v: PackedFloat32Array = index[idx] as PackedFloat32Array
		var s: Dictionary = score(requete, v)
		if not bool(s.get("ok", false)):
			return {"ok": false, "resultats": [], "error": String(s.get("error", "")) + " (vecteur " + str(idx) + ")"}
		resultats.append({"index": idx, "score": float(s.get("score", 0.0))})
	resultats.sort_custom(_tri_score_desc)
	var limite: int = k
	if limite > resultats.size():
		limite = resultats.size()
	return {"ok": true, "resultats": resultats.slice(0, limite), "error": ""}

func _tri_score_desc(a: Dictionary, b: Dictionary) -> bool:
	return float(a.get("score", 0.0)) > float(b.get("score", 0.0))
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/knn_flat.gd" $KnnFlat

# ---------------------------------------------------------------------------
# 6. knn_flat_test.gd : 7 tests headless
# ---------------------------------------------------------------------------
$KnnFlatTest = @'
extends RefCounted
## tests de KnnFlat : meilleur match en tete, ordre decroissant, k borne,
## parametres invalides, orthogonalite, dimensions incompatibles.

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/tools/knn_flat.gd")
	g.reload()
	return g.new()

func test_meilleur_en_tete() -> String:
	var k: RefCounted = _fresh()
	var requete: PackedFloat32Array = PackedFloat32Array([1.0, 0.0])
	var index: Array = [PackedFloat32Array([0.9, 0.1]), PackedFloat32Array([1.0, 0.0]), PackedFloat32Array([0.5, 0.5])]
	var r: Dictionary = k.call("recherche", requete, index, 3)
	if not bool(r.get("ok", false)):
		return "la recherche devrait reussir : " + str(r)
	var res: Array = r.get("resultats", []) as Array
	if int((res[0] as Dictionary).get("index", -1)) != 1:
		return "le vecteur identique devrait etre premier : " + str(res)
	return ""

func test_ordre_decroissant() -> String:
	var k: RefCounted = _fresh()
	var requete: PackedFloat32Array = PackedFloat32Array([1.0, 0.0])
	var index: Array = [PackedFloat32Array([0.7, 0.7]), PackedFloat32Array([1.0, 0.0]), PackedFloat32Array([0.1, 0.9])]
	var r: Dictionary = k.call("recherche", requete, index, 3)
	var res: Array = r.get("resultats", []) as Array
	for i: int in 2:
		if float((res[i] as Dictionary).get("score", 0.0)) < float((res[i + 1] as Dictionary).get("score", 0.0)) - 0.000001:
			return "les resultats devraient etre tries par score decroissant : " + str(res)
	return ""

func test_k_borne() -> String:
	var k: RefCounted = _fresh()
	var requete: PackedFloat32Array = PackedFloat32Array([1.0, 0.0])
	var index: Array = [PackedFloat32Array([1.0, 0.0]), PackedFloat32Array([0.0, 1.0])]
	var r: Dictionary = k.call("recherche", requete, index, 10)
	if ((r.get("resultats", null) as Array).size()) != 2:
		return "k superieur a la taille de l index devrait renvoyer tout l index"
	if bool(k.call("recherche", requete, index, 0).get("ok", false)):
		return "k = 0 devrait etre refuse"
	if bool(k.call("recherche", requete, index, -3).get("ok", false)):
		return "k negatif devrait etre refuse"
	return ""

func test_orthogonal() -> String:
	var k: RefCounted = _fresh()
	var s: Dictionary = k.call("score", PackedFloat32Array([1.0, 0.0]), PackedFloat32Array([0.0, 2.0]))
	if abs(float(s.get("score", 1.0))) > 0.000001:
		return "des vecteurs orthogonaux devraient avoir un score nul : " + str(s)
	return ""

func test_vecteur_nul() -> String:
	var k: RefCounted = _fresh()
	if bool(k.call("score", PackedFloat32Array([0.0, 0.0]), PackedFloat32Array([1.0, 0.0])).get("ok", false)):
		return "une requete nulle devrait etre refusee"
	if bool(k.call("score", PackedFloat32Array([1.0, 0.0]), PackedFloat32Array([0.0, 0.0])).get("ok", false)):
		return "un vecteur nul devrait etre refuse"
	return ""

func test_dimensions_incompatibles() -> String:
	var k: RefCounted = _fresh()
	var r: Dictionary = k.call("recherche", PackedFloat32Array([1.0, 0.0]), [PackedFloat32Array([1.0, 0.0, 0.0])], 1)
	if bool(r.get("ok", false)):
		return "une dimension incompatible devrait etre refusee"
	if String(r.get("error", "")).find("vecteur 0") < 0:
		return "l erreur devrait nommer le vecteur fautif : " + str(r)
	return ""

func test_parametres_invalides() -> String:
	var k: RefCounted = _fresh()
	if bool(k.call("recherche", PackedFloat32Array(), [PackedFloat32Array([1.0])], 1).get("ok", false)):
		return "une requete vide devrait etre refusee"
	if bool(k.call("recherche", PackedFloat32Array([1.0]), [], 1).get("ok", false)):
		return "un index vide devrait etre refuse"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/knn_flat_test.gd" $KnnFlatTest

# ---------------------------------------------------------------------------
# 7. verification du monolithe
# ---------------------------------------------------------------------------
$AllScripts = @($FsmFlat, $FsmFlatTest, $DeltaSer, $DeltaSerTest, $KnnFlat, $KnnFlatTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    Write-Host "ERREUR : $AsciiBad caractere(s) non ascii dans les scripts." -ForegroundColor Red
    exit 1
}
foreach ($s in $AllScripts) {
    if ($s -match ':=') {
        Write-Host "ERREUR : operateur walrus detecte (interdit, typage strict)." -ForegroundColor Red
        exit 1
    }
}
$Open = 0
$Close = 0
foreach ($s in $AllScripts) {
    $Open += ([regex]::Matches($s, "\{")).Count
    $Close += ([regex]::Matches($s, "\}")).Count
}
if ($Open -ne $Close) {
    Write-Host "ERREUR : accolades desequilibrees ($Open ouvrantes / $Close fermantes)." -ForegroundColor Red
    exit 1
}
Write-Host "[SOCLEKIT] socle zero-allocation lot 2 v6.56 installe et verifie (ascii, walrus, accolades)." -ForegroundColor Green
Write-Host "[SOCLEKIT] branchements : TOOLs fsm_set, fsm_step, delta_pack, knn_search a brancher (dispatch servers/protocolkit)." -ForegroundColor Green

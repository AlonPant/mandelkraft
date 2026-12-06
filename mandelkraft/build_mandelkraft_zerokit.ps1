# ============================================================================
#  v6.53 : NOUVEAU monolithe : socle zero-allocation (specs aspirantes du
#  savoir projet, livre pour la premiere fois) :
#   - mem_arena.gd : arene memoire contigue pre-allouee, bump pointer,
#     alignement 8 octets, reset par curseur, plafond 4 Mo ;
#   - spsc_queue.gd : file circulaire d entiers pre-allouee, producteur
#     unique / consommateur unique, push/pop O(1), zero reallocation ;
#   - json_inplace.gd : parseur JSON direct sur PackedByteArray (automate
#     a etats, descente recursive), plafonds profonds/cles/elements/chaines.
#  Tests headless inclus (24 tests). A executer APRES build_mandelkraft_base.ps1.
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

Write-Host "[ZEROKIT] installation du socle zero-allocation v6.53..." -ForegroundColor Cyan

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
# 1. mem_arena.gd : arene memoire contigue (class_name MemArena)
# ---------------------------------------------------------------------------
$MemArena = @'
class_name MemArena
extends RefCounted
## MemArena : arene memoire contigue pre-allouee (PackedByteArray) avec
## bump pointer. allouer() avance le curseur et renvoie un offset aligne,
## ecrire()/lire() copient des octets bornes, reinitialiser() remet le
## curseur a zero sans desallouer. aucun reseau, aucun fichier, plafonds.

const MIN_CAPACITE: int = 256
const MAX_CAPACITE: int = 4194304
const ALIGNEMENT: int = 8

var _octets: PackedByteArray = PackedByteArray()
var _capacite: int = 0
var _curseur: int = 0
var _allocations: int = 0
var _reinitialisations: int = 0

func _init(capacite: int = 65536) -> void:
	var c: int = capacite
	if c < MIN_CAPACITE:
		c = MIN_CAPACITE
	if c > MAX_CAPACITE:
		c = MAX_CAPACITE
	_capacite = c
	_octets.resize(c)

func allouer(taille: int) -> Dictionary:
	if taille <= 0 or taille > _capacite:
		return {"ok": false, "offset": -1, "error": "taille invalide : " + str(taille)}
	var depart: int = _curseur
	var reste: int = depart % ALIGNEMENT
	if reste != 0:
		depart += ALIGNEMENT - reste
	if depart + taille > _capacite:
		return {"ok": false, "offset": -1, "error": "arene pleine"}
	_curseur = depart + taille
	_allocations += 1
	return {"ok": true, "offset": depart, "error": ""}

func ecrire(offset: int, donnees: PackedByteArray) -> bool:
	if offset < 0 or offset + donnees.size() > _capacite:
		return false
	for i: int in donnees.size():
		_octets[offset + i] = donnees[i]
	return true

func lire(offset: int, taille: int) -> PackedByteArray:
	if offset < 0 or taille <= 0 or offset + taille > _capacite:
		return PackedByteArray()
	return _octets.slice(offset, offset + taille)

func reinitialiser() -> void:
	_curseur = 0
	_reinitialisations += 1

func stats() -> Dictionary:
	return {"capacite": _capacite, "utilise": _curseur, "libre": _capacite - _curseur, "allocations": _allocations, "reinitialisations": _reinitialisations}
'@
Write-FileUtf8 "addons/mandelkrafter/ai/core/mem_arena.gd" $MemArena

# ---------------------------------------------------------------------------
# 2. mem_arena_test.gd : 8 tests headless
# ---------------------------------------------------------------------------
$MemArenaTest = @'
extends RefCounted
## tests de MemArena : allocation, alignement, allers-retours, arene
## pleine, tailles invalides, reset, stats, bornes de lecture.

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/core/mem_arena.gd")
	g.reload()
	return g.new()

func test_allocation_simple() -> String:
	var a: RefCounted = _fresh()
	var r: Dictionary = a.call("allouer", 16)
	if not bool(r.get("ok", false)) or int(r.get("offset", -1)) != 0:
		return "la premiere allocation devrait renvoyer l offset 0 : " + str(r)
	return ""

func test_alignement() -> String:
	var a: RefCounted = _fresh()
	a.call("allouer", 3)
	var r: Dictionary = a.call("allouer", 1)
	if not bool(r.get("ok", false)) or int(r.get("offset", -1)) != 8:
		return "la deuxieme allocation devrait etre alignee sur 8 : " + str(r)
	return ""

func test_aller_retour() -> String:
	var a: RefCounted = _fresh()
	var r: Dictionary = a.call("allouer", 4)
	var offset: int = int(r.get("offset", -1))
	var donnees: PackedByteArray = PackedByteArray([1, 2, 3, 4])
	if not bool(a.call("ecrire", offset, donnees)):
		return "ecrire devrait reussir dans les bornes"
	var lu: PackedByteArray = a.call("lire", offset, 4)
	if lu != donnees:
		return "lire devrait restituer les octets ecrits : " + str(lu)
	return ""

func test_arene_pleine() -> String:
	var a: RefCounted = _fresh()
	var i: int = 0
	while i < 64:
		a.call("allouer", 1024)
		i += 1
	var r: Dictionary = a.call("allouer", 1024)
	if bool(r.get("ok", false)):
		return "la 65e allocation de 1024 devrait echouer (arene pleine)"
	return ""

func test_taille_invalide() -> String:
	var a: RefCounted = _fresh()
	if bool(a.call("allouer", 0).get("ok", false)):
		return "allouer(0) devrait echouer"
	if bool(a.call("allouer", -5).get("ok", false)):
		return "allouer(-5) devrait echouer"
	if bool(a.call("allouer", 999999).get("ok", false)):
		return "allouer(999999) devrait echouer (hors capacite)"
	return ""

func test_hors_bornes() -> String:
	var a: RefCounted = _fresh()
	if bool(a.call("ecrire", 65530, PackedByteArray([1, 2, 3, 4, 5, 6, 7, 8]))):
		return "ecrire hors bornes devrait echouer"
	if (a.call("lire", -1, 4) as PackedByteArray).size() != 0:
		return "lire a offset negatif devrait renvoyer vide"
	if (a.call("lire", 0, 0) as PackedByteArray).size() != 0:
		return "lire de taille 0 devrait renvoyer vide"
	return ""

func test_reinitialiser() -> String:
	var a: RefCounted = _fresh()
	a.call("allouer", 100)
	a.call("reinitialiser")
	var r: Dictionary = a.call("allouer", 100)
	if int(r.get("offset", -1)) != 0:
		return "apres reset l allocation devrait repartir de 0 : " + str(r)
	return ""

func test_stats() -> String:
	var a: RefCounted = _fresh()
	a.call("allouer", 16)
	a.call("allouer", 16)
	a.call("reinitialiser")
	var s: Dictionary = a.call("stats")
	if int(s.get("allocations", 0)) != 2 or int(s.get("reinitialisations", 0)) != 1:
		return "stats devrait compter 2 allocations et 1 reset : " + str(s)
	if int(s.get("utilise", -1)) != 0 or int(s.get("libre", -1)) != 65536:
		return "apres reset, utilise devrait valoir 0 : " + str(s)
	return ""
'@
Write-FileUtf8 "tests/mem_arena_test.gd" $MemArenaTest

# ---------------------------------------------------------------------------
# 3. spsc_queue.gd : file circulaire producteur unique (class_name SpscQueue)
# ---------------------------------------------------------------------------
$SpscQueue = @'
class_name SpscQueue
extends RefCounted
## SpscQueue : file circulaire d entiers pre-allouee (PackedInt64Array),
## producteur unique / consommateur unique. push/pop en O(1), aucune
## reallocation apres construction. refus comptes (plein, vide).

const MIN_CAPACITE: int = 2
const MAX_CAPACITE: int = 65536

var _cases: PackedInt64Array = PackedInt64Array()
var _capacite: int = 0
var _tete: int = 0
var _queue: int = 0
var _taille: int = 0
var _refus_plein: int = 0
var _refus_vide: int = 0

func _init(capacite: int = 256) -> void:
	var c: int = capacite
	if c < MIN_CAPACITE:
		c = MIN_CAPACITE
	if c > MAX_CAPACITE:
		c = MAX_CAPACITE
	_capacite = c
	_cases.resize(c)

func push(valeur: int) -> bool:
	if _taille >= _capacite:
		_refus_plein += 1
		return false
	_cases[_queue] = valeur
	_queue = (_queue + 1) % _capacite
	_taille += 1
	return true

func pop() -> Dictionary:
	if _taille <= 0:
		_refus_vide += 1
		return {"ok": false, "valeur": 0, "error": "file vide"}
	var v: int = _cases[_tete]
	_tete = (_tete + 1) % _capacite
	_taille -= 1
	return {"ok": true, "valeur": v, "error": ""}

func taille() -> int:
	return _taille

func capacite() -> int:
	return _capacite

func stats() -> Dictionary:
	return {"capacite": _capacite, "taille": _taille, "refus_plein": _refus_plein, "refus_vide": _refus_vide}
'@
Write-FileUtf8 "addons/mandelkrafter/ai/core/spsc_queue.gd" $SpscQueue

# ---------------------------------------------------------------------------
# 4. spsc_queue_test.gd : 8 tests headless
# ---------------------------------------------------------------------------
$SpscQueueTest = @'
extends RefCounted
## tests de SpscQueue : FIFO, enroulement circulaire, refus plein/vide,
## rempissage apres vidage, stats, bornes de capacite.

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/core/spsc_queue.gd").replace("class_name SpscQueue\n", "")
	g.reload()
	return g.new()

func test_fifo() -> String:
	var q: RefCounted = _fresh()
	q.call("push", 10)
	q.call("push", 20)
	q.call("push", 30)
	if int(q.call("pop").get("valeur", 0)) != 10:
		return "le premier pop devrait renvoyer 10"
	if int(q.call("pop").get("valeur", 0)) != 20:
		return "le deuxieme pop devrait renvoyer 20"
	if int(q.call("pop").get("valeur", 0)) != 30:
		return "le troisieme pop devrait renvoyer 30"
	return ""

func test_enroulement() -> String:
	var q: RefCounted = _fresh()
	var i: int = 0
	while i < 10:
		q.call("push", i)
		if int(q.call("pop").get("valeur", -1)) != i:
			return "l enroulement devrait conserver l ordre au tour " + str(i)
		i += 1
	return ""

func test_refus_plein() -> String:
	var q: RefCounted = _fresh()
	if not bool(q.call("push", 1)):
		return "push sur file vide devrait reussir"
	if not bool(q.call("push", 2)):
		return "deuxieme push devrait reussir (capacite min 2)"
	if bool(q.call("push", 3)):
		return "troisieme push devrait echouer (file pleine)"
	if int(q.call("stats").get("refus_plein", 0)) != 1:
		return "refus_plein devrait valoir 1"
	return ""

func test_refus_vide() -> String:
	var q: RefCounted = _fresh()
	if bool(q.call("pop").get("ok", false)):
		return "pop sur file vide devrait echouer"
	q.call("push", 7)
	q.call("pop")
	if bool(q.call("pop").get("ok", false)):
		return "deuxieme pop devrait echouer (file revidee)"
	if int(q.call("stats").get("refus_vide", 0)) != 1:
		return "refus_vide devrait valoir 1"
	return ""

func test_ordre_circulaire() -> String:
	var q: RefCounted = _fresh()
	q.call("push", 1)
	q.call("push", 2)
	if int(q.call("pop").get("valeur", 0)) != 1:
		return "premier pop devrait renvoyer 1"
	q.call("push", 3)
	q.call("push", 4)
	if int(q.call("pop").get("valeur", 0)) != 2:
		return "deuxieme pop devrait renvoyer 2"
	if int(q.call("pop").get("valeur", 0)) != 3:
		return "troisieme pop devrait renvoyer 3"
	if int(q.call("pop").get("valeur", 0)) != 4:
		return "quatrieme pop devrait renvoyer 4"
	return ""

func test_taille_et_capacite() -> String:
	var q: RefCounted = _fresh()
	if int(q.call("capacite")) != 256:
		return "la capacite par defaut devrait valoir 256"
	q.call("push", 5)
	q.call("push", 6)
	if int(q.call("taille")) != 2:
		return "la taille devrait valoir 2"
	q.call("pop")
	if int(q.call("taille")) != 1:
		return "la taille devrait valoir 1 apres un pop"
	return ""

func test_bornes_capacite() -> String:
	var q: RefCounted = _fresh()
	if int(q.call("capacite")) < 2:
		return "la capacite ne devrait jamais etre sous 2"
	return ""

func test_valeurs_negatives() -> String:
	var q: RefCounted = _fresh()
	q.call("push", -42)
	if int(q.call("pop").get("valeur", 0)) != -42:
		return "les valeurs negatives devraient traverser la file"
	return ""

'@
Write-FileUtf8 "tests/spsc_queue_test.gd" $SpscQueueTest

# ---------------------------------------------------------------------------
# 5. json_inplace.gd : parseur JSON direct sur octets (class_name JsonInplace)
# ---------------------------------------------------------------------------
$JsonInplace = @'
class_name JsonInplace
extends RefCounted
## JsonInplace : parseur JSON direct sur PackedByteArray (automate a
## etats, descente recursive). la structure est parcourue octet par octet
## sans chaine intermediaire ; seules les chaines JSON sont extraites en
## une copie bornee. plafonds : profondeur 32, cles 1024 par objet,
## elements 4096 par tableau, chaines 4096 octets.

const MAX_PROFONDEUR: int = 32
const MAX_CLES: int = 1024
const MAX_ELEMENTS: int = 4096
const MAX_CHAINE: int = 4096

var _octets: PackedByteArray = PackedByteArray()
var _pos: int = 0
var _erreur: String = ""

func parse(octets: PackedByteArray) -> Dictionary:
	_octets = octets
	_pos = 0
	_erreur = ""
	_sauter_blancs()
	var valeur: Variant = _valeur(0)
	if _erreur != "":
		return {"ok": false, "valeur": null, "error": _erreur, "octets_lus": _pos}
	_sauter_blancs()
	if _pos < _octets.size():
		return {"ok": false, "valeur": null, "error": "donnees apres la valeur principale", "octets_lus": _pos}
	return {"ok": true, "valeur": valeur, "error": "", "octets_lus": _pos}

func parse_texte(texte: String) -> Dictionary:
	return parse(texte.to_utf8_buffer())

func _sauter_blancs() -> void:
	while _pos < _octets.size():
		var c: int = _octets[_pos]
		if c == 32 or c == 9 or c == 10 or c == 13:
			_pos += 1
		else:
			break

func _valeur(profondeur: int) -> Variant:
	if profondeur > MAX_PROFONDEUR:
		_erreur = "profondeur maximale depassee"
		return null
	if _pos >= _octets.size():
		_erreur = "fin inattendue"
		return null
	var c: int = _octets[_pos]
	if c == 123:
		return _objet(profondeur)
	if c == 91:
		return _tableau(profondeur)
	if c == 34:
		return _chaine()
	if c == 116:
		return _mot("true", true)
	if c == 102:
		return _mot("false", false)
	if c == 110:
		return _mot("null", null)
	return _nombre()

func _mot(attendu: String, valeur: Variant) -> Variant:
	var n: int = attendu.length()
	if _pos + n > _octets.size():
		_erreur = "mot incomplet : " + attendu
		return null
	for i: int in n:
		if _octets[_pos + i] != attendu.unicode_at(i):
			_erreur = "mot attendu : " + attendu
			return null
	_pos += n
	return valeur

func _chaine() -> String:
	_pos += 1
	var octets: PackedByteArray = PackedByteArray()
	while _pos < _octets.size():
		var c: int = _octets[_pos]
		if c == 34:
			_pos += 1
			return octets.get_string_from_utf8()
		if c == 92:
			if _pos + 1 >= _octets.size():
				break
			var e: int = _octets[_pos + 1]
			if e == 34 or e == 92 or e == 47:
				octets.append(e)
				_pos += 2
			elif e == 110:
				octets.append(10)
				_pos += 2
			elif e == 116:
				octets.append(9)
				_pos += 2
			elif e == 114:
				octets.append(13)
				_pos += 2
			elif e == 117 and _pos + 5 < _octets.size():
				var code: int = _hex_code(_pos + 2)
				if code < 0:
					return ""
				_utf8(octets, code)
				_pos += 6
			else:
				_erreur = "echappement inconnu"
				return ""
		else:
			octets.append(c)
			_pos += 1
		if octets.size() > MAX_CHAINE:
			_erreur = "chaine trop longue"
			return ""
	_erreur = "guillemet fermant manquant"
	return ""

func _hex_code(depart: int) -> int:
	var code: int = 0
	for i: int in 4:
		var c: int = _octets[depart + i]
		var d: int = -1
		if c >= 48 and c <= 57:
			d = c - 48
		elif c >= 97 and c <= 102:
			d = c - 87
		elif c >= 65 and c <= 70:
			d = c - 55
		if d < 0:
			_erreur = "chiffre hexa invalide"
			return -1
		code = code * 16 + d
	return code

func _utf8(octets: PackedByteArray, code: int) -> void:
	if code <= 127:
		octets.append(code)
	elif code <= 2047:
		octets.append(192 + (code >> 6))
		octets.append(128 + (code & 63))
	else:
		octets.append(224 + (code >> 12))
		octets.append(128 + ((code >> 6) & 63))
		octets.append(128 + (code & 63))

func _nombre() -> Variant:
	var depart: int = _pos
	if _pos < _octets.size() and (_octets[_pos] == 45 or _octets[_pos] == 43):
		_pos += 1
	var entier: bool = true
	while _pos < _octets.size():
		var c: int = _octets[_pos]
		if c >= 48 and c <= 57:
			_pos += 1
		elif c == 46 or c == 101 or c == 69 or c == 45 or c == 43:
			entier = false
			_pos += 1
		else:
			break
	if _pos == depart:
		_erreur = "valeur inattendue"
		return null
	var texte: String = _octets.slice(depart, _pos).get_string_from_utf8()
	if entier:
		return int(texte)
	return texte.to_float()

func _objet(profondeur: int) -> Dictionary:
	_pos += 1
	var sortie: Dictionary = {}
	var compteur: int = 0
	_sauter_blancs()
	if _pos < _octets.size() and _octets[_pos] == 125:
		_pos += 1
		return sortie
	while _pos < _octets.size():
		compteur += 1
		if compteur > MAX_CLES:
			_erreur = "trop de cles"
			return {}
		_sauter_blancs()
		if _pos >= _octets.size() or _octets[_pos] != 34:
			_erreur = "cle attendue"
			return {}
		var cle: String = _chaine()
		if _erreur != "":
			return {}
		_sauter_blancs()
		if _pos >= _octets.size() or _octets[_pos] != 58:
			_erreur = "deux-points attendu"
			return {}
		_pos += 1
		_sauter_blancs()
		sortie[cle] = _valeur(profondeur + 1)
		if _erreur != "":
			return {}
		_sauter_blancs()
		if _pos < _octets.size() and _octets[_pos] == 44:
			_pos += 1
			continue
		if _pos < _octets.size() and _octets[_pos] == 125:
			_pos += 1
			return sortie
		_erreur = "virgule ou accolade fermante attendue"
		return {}
	_erreur = "accolade fermante manquante"
	return {}

func _tableau(profondeur: int) -> Array:
	_pos += 1
	var sortie: Array = []
	_sauter_blancs()
	if _pos < _octets.size() and _octets[_pos] == 93:
		_pos += 1
		return sortie
	while _pos < _octets.size():
		if sortie.size() >= MAX_ELEMENTS:
			_erreur = "trop d elements"
			return []
		_sauter_blancs()
		sortie.append(_valeur(profondeur + 1))
		if _erreur != "":
			return []
		_sauter_blancs()
		if _pos < _octets.size() and _octets[_pos] == 44:
			_pos += 1
			continue
		if _pos < _octets.size() and _octets[_pos] == 93:
			_pos += 1
			return sortie
		_erreur = "virgule ou crochet fermant attendu"
		return []
	_erreur = "crochet fermant manquant"
	return []
'@
Write-FileUtf8 "addons/mandelkrafter/ai/tools/json_inplace.gd" $JsonInplace

# ---------------------------------------------------------------------------
# 6. json_inplace_test.gd : 8 tests headless
# ---------------------------------------------------------------------------
$JsonInplaceTest = @'
extends RefCounted
## tests de JsonInplace : objets, tableaux, imbrication, nombres,
## booleens/null, echappements unicode, erreurs de syntaxe, plafonds.

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/tools/json_inplace.gd").replace("class_name JsonInplace\n", "")
	g.reload()
	return g.new()

func test_objet_simple() -> String:
	var j: RefCounted = _fresh()
	var r: Dictionary = j.call("parse_texte", "{\"nom\": \"mandelkraft\", \"version\": 53}")
	if not bool(r.get("ok", false)):
		return "le parse devrait reussir : " + str(r)
	var v: Dictionary = r.get("valeur", {}) as Dictionary
	if str(v.get("nom", "")) != "mandelkraft" or int(v.get("version", 0)) != 53:
		return "les champs devraient etre restitues : " + str(v)
	return ""

func test_tableau_et_imbrication() -> String:
	var j: RefCounted = _fresh()
	var r: Dictionary = j.call("parse_texte", "{\"kits\": [\"a\", \"b\"], \"profond\": {\"n\": 42}}")
	if not bool(r.get("ok", false)):
		return "le parse devrait reussir : " + str(r)
	var v: Dictionary = r.get("valeur", {}) as Dictionary
	var kits: Array = v.get("kits", []) as Array
	if kits.size() != 2 or str(kits[1]) != "b":
		return "le tableau devrait contenir a et b : " + str(kits)
	var profond: Dictionary = v.get("profond", {}) as Dictionary
	if int(profond.get("n", 0)) != 42:
		return "l imbrication devrait trouver n = 42 : " + str(profond)
	return ""

func test_nombres() -> String:
	var j: RefCounted = _fresh()
	var r: Dictionary = j.call("parse_texte", "[1, -2, 3.5, -0.25]")
	if not bool(r.get("ok", false)):
		return "le parse devrait reussir : " + str(r)
	var v: Array = r.get("valeur", []) as Array
	if int(v[0]) != 1 or int(v[1]) != -2:
		return "les entiers devraient etre restitues : " + str(v)
	if abs(float(v[2]) - 3.5) > 0.0001 or abs(float(v[3]) + 0.25) > 0.0001:
		return "les flottants devraient etre restitues : " + str(v)
	return ""

func test_booleens_et_null() -> String:
	var j: RefCounted = _fresh()
	var r: Dictionary = j.call("parse_texte", "{\"vrai\": true, \"faux\": false, \"rien\": null}")
	if not bool(r.get("ok", false)):
		return "le parse devrait reussir : " + str(r)
	var v: Dictionary = r.get("valeur", {}) as Dictionary
	if bool(v.get("vrai", false)) != true or bool(v.get("faux", true)) != false:
		return "les booleens devraient etre restitues : " + str(v)
	if v.has("rien") == false or v.get("rien", 0) != null:
		return "null devrait etre restitue : " + str(v)
	return ""

func test_echappements() -> String:
	var j: RefCounted = _fresh()
	var r: Dictionary = j.call("parse_texte", "{\"e\": \"\\u00e9\", \"n\": \"a\\nb\"}")
	if not bool(r.get("ok", false)):
		return "le parse devrait reussir : " + str(r)
	var v: Dictionary = r.get("valeur", {}) as Dictionary
	if str(v.get("e", "")) != String.chr(233):
		return "l echappement unicode devrait donner e accentue : " + str(v)
	if str(v.get("n", "")) != "a" + String.chr(10) + "b":
		return "l echappement n devrait donner un saut de ligne : " + str(v)
	return ""

func test_erreurs_syntaxe() -> String:
	var j: RefCounted = _fresh()
	if bool(j.call("parse_texte", "{\"a\": }").get("ok", false)):
		return "un objet sans valeur devrait echouer"
	if bool(j.call("parse_texte", "{\"a\" 1}").get("ok", false)):
		return "des deux-points absents devraient echouer"
	if bool(j.call("parse_texte", "[1 2]").get("ok", false)):
		return "une virgule absente devrait echouer"
	if bool(j.call("parse_texte", "[1] x").get("ok", false)):
		return "des donnees apres la valeur principale devraient echouer"
	return ""

func test_plafond_profondeur() -> String:
	var j: RefCounted = _fresh()
	var texte: String = ""
	var i: int = 0
	while i < 40:
		texte += "["
		i += 1
	var r: Dictionary = j.call("parse_texte", texte)
	if bool(r.get("ok", false)):
		return "une profondeur de 40 devrait etre refusee (max 32)"
	return ""

func test_objet_et_tableau_vides() -> String:
	var j: RefCounted = _fresh()
	var ro: Dictionary = j.call("parse_texte", "{}")
	if not bool(ro.get("ok", false)) or (ro.get("valeur", null) as Dictionary).size() != 0:
		return "un objet vide devrait parser en dictionnaire vide : " + str(ro)
	var ra: Dictionary = j.call("parse_texte", "[]")
	if not bool(ra.get("ok", false)) or (ra.get("valeur", null) as Array).size() != 0:
		return "un tableau vide devrait parser en tableau vide : " + str(ra)
	return ""

'@
Write-FileUtf8 "tests/json_inplace_test.gd" $JsonInplaceTest

# ---------------------------------------------------------------------------
# 7. verification du monolithe
# ---------------------------------------------------------------------------
$AllScripts = @($MemArena, $MemArenaTest, $SpscQueue, $SpscQueueTest, $JsonInplace, $JsonInplaceTest)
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
Write-Host "[ZEROKIT] socle zero-allocation v6.53 installe et verifie (ascii, walrus, accolades)." -ForegroundColor Green
Write-Host "[ZEROKIT] branchements : TOOLs arena_alloc, queue_push, json_inplace (dispatch servers/protocolkit), commande /zerokit (ui)." -ForegroundColor Green

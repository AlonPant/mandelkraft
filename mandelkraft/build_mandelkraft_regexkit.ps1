# ========================================
# Mandelkraft - volet 1 - kit 83/100 - lot 9
# build_mandelkraft_regexkit.ps1 - socle v6.0 - genere, ne pas editer a la main
# Classe : RegexMini - fichier : addons/mandelkrafter/ai/tools/regex_mini.gd
# ========================================
param(
	[switch]$Forcer,
	[switch]$Liste,
	[switch]$Purge,
	[switch]$Verifie,
	[string]$Repertoire = 'mandelkraft'
)
$ErrorActionPreference = 'Stop'
$RacineSocleV6 = $PSScriptRoot
Set-Location -LiteralPath $RacineSocleV6
[System.IO.Directory]::SetCurrentDirectory($RacineSocleV6)
$NomMono = 'build_mandelkraft_regexkit'
$NomFichierGD = 'regex_mini.gd'
$CheminGD = Join-Path $Repertoire 'addons/mandelkrafter/ai/tools'
$CheminCompletGD = Join-Path $CheminGD $NomFichierGD
$CheminDoc = Join-Path (Join-Path $Repertoire 'docs') ('regex_mini.md')
$CheminLogs = Join-Path $Repertoire 'logs'
$CheminJournal = Join-Path $CheminLogs ($NomMono + '.log')
$CheminManifeste = Join-Path $CheminLogs ('manifest_' + $NomMono + '.txt')
if ($PSVersionTable.PSVersion.Major -lt 5) { Write-Error 'preflight : PowerShell 5 ou superieur requis'; exit 1 }
if ([string]::IsNullOrWhiteSpace($Repertoire) -or $Repertoire.Contains('..')) { Write-Error 'preflight : repertoire invalide'; exit 1 }
function Write-Log {
	param([string]$Message)
	$Horodatage = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
	Add-Content -Path $CheminJournal -Value ('[' + $Horodatage + '] ' + $Message) -Encoding UTF8
	$Journal = Get-Content -LiteralPath $CheminJournal -ErrorAction SilentlyContinue
	if ($Journal.Count -gt 500) { $Journal | Select-Object -Last 200 | Set-Content -LiteralPath $CheminJournal -Encoding UTF8 }
}
foreach ($D in @($CheminGD, $CheminLogs, (Join-Path $Repertoire 'docs'))) { New-Item -ItemType Directory -Path $D -Force | Out-Null }
$Chrono = [System.Diagnostics.Stopwatch]::StartNew()
$FichiersEcrits = 0
if ($Liste) {
	Write-Host ('version socle : 6.0')
	Write-Host ('fichier gd : ' + $NomFichierGD)
	Write-Host ('outils : regexmini_match')
	exit 0
}
Write-Log ('debut ' + $NomMono + ' v6.0')
if ($Forcer) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force; Write-Log ('forcer : supprime ' + $Cible) } }
}
if ($Purge) {
	foreach ($Cible in @($CheminCompletGD, $CheminDoc, $CheminJournal, $CheminManifeste)) { if (Test-Path -LiteralPath $Cible) { Remove-Item -LiteralPath $Cible -Force } }
	Write-Host ('[REGEXKIT] purge terminee') -ForegroundColor Yellow
	exit 0
}
if ($Verifie) {
	if (-not (Test-Path -LiteralPath $CheminCompletGD)) { Write-Error 'verifie : fichier gd absent'; exit 1 }
	$TexteVerifie = [System.IO.File]::ReadAllText($CheminCompletGD)
	if ($TexteVerifie -match '[^\x00-\x7F]' -or $TexteVerifie -match ':=' -or ([regex]::Matches($TexteVerifie, '\{')).Count -ne ([regex]::Matches($TexteVerifie, '\}')).Count -or -not $TexteVerifie.Contains('func self_test')) { Write-Host ('[REGEXKIT] verifie : ECHEC') -ForegroundColor Red; exit 1 }
	Write-Host ('[REGEXKIT] verifie : OK') -ForegroundColor Green
	exit 0
}
$ContenuGD = @'
class_name RegexMini
extends RefCounted
# Mandelkraft v6.0 - kit 83/100 (volet 1, lot 9) - mini-moteur regex ascii
signal change(kind: String, cle: String)
const VERSION: String = "6.0"
const MOTIF_MAX: int = 256
const PROGRAMME_MAX: int = 4096
const PROFONDEUR_MAX: int = 16
const REPETITION_MAX: int = 64
const OUTILS: Array = [{"nom": "regexmini_match", "genre": "process"}]
var _motif: String = ""
var _pos: int = 0
var _prof: int = 0
var _erreur: String = ""
var _prog: Array = []
var _compilations: int = 0
func _voir() -> int:
	if _pos >= _motif.length(): return -1
	return _motif.unicode_at(_pos)
func _alteration() -> Dictionary:
	var branches: Array = []
	var premiere: Dictionary = _concatene()
	if _erreur != "": return {}
	branches.append(premiere)
	while _voir() == 124:
		_pos = _pos + 1
		var suivante: Dictionary = _concatene()
		if _erreur != "": return {}
		branches.append(suivante)
	if branches.size() == 1: return branches[0]
	return {"t": "alt", "n": branches}
func _concatene() -> Dictionary:
	var noeuds: Array = []
	while true:
		var c: int = _voir()
		if c == -1 or c == 124 or c == 41: break
		var atome: Dictionary = _atome()
		if _erreur != "": return {}
		var repete: Dictionary = _quantificateur(atome)
		if _erreur != "": return {}
		noeuds.append(repete)
	if noeuds.is_empty(): return {"t": "vide"}
	if noeuds.size() == 1: return noeuds[0]
	return {"t": "cat", "n": noeuds}
func _atome() -> Dictionary:
	var c: int = _voir()
	if c == 40:
		_prof = _prof + 1
		if _prof > PROFONDEUR_MAX:
			_erreur = "trop de groupes imbriques"
			return {}
		_pos = _pos + 1
		var interne: Dictionary = _alteration()
		if _erreur != "": return {}
		if _voir() != 41:
			_erreur = "parenthese non fermee"
			return {}
		_pos = _pos + 1
		_prof = _prof - 1
		return interne
	if c == 91: return _classe()
	if c == 46:
		_pos = _pos + 1
		return {"t": "any"}
	if c == 94:
		_pos = _pos + 1
		return {"t": "deb"}
	if c == 36:
		_pos = _pos + 1
		return {"t": "fin"}
	if c == 42 or c == 43 or c == 63:
		_erreur = "quantificateur sans atome"
		return {}
	if c == 92:
		_pos = _pos + 1
		if _pos >= _motif.length():
			_erreur = "echappement incomplet"
			return {}
		var e: int = _motif.unicode_at(_pos)
		_pos = _pos + 1
		return {"t": "char", "c": e}
	_pos = _pos + 1
	return {"t": "char", "c": c}
func _classe() -> Dictionary:
	_pos = _pos + 1
	var neg: bool = false
	if _voir() == 94:
		neg = true
		_pos = _pos + 1
	var ensemble: Dictionary = {}
	var premier: bool = true
	while true:
		var c: int = _voir()
		if c == -1:
			_erreur = "classe non fermee"
			return {}
		if c == 93 and not premier:
			_pos = _pos + 1
			break
		premier = false
		var debut: int = c
		_pos = _pos + 1
		if debut == 92:
			if _pos >= _motif.length():
				_erreur = "echappement incomplet"
				return {}
			debut = _motif.unicode_at(_pos)
			_pos = _pos + 1
			ensemble[debut] = true
			continue
		if _voir() == 45 and _pos + 1 < _motif.length() and _motif.unicode_at(_pos + 1) != 93:
			_pos = _pos + 1
			var fin: int = _motif.unicode_at(_pos)
			_pos = _pos + 1
			if fin < debut:
				_erreur = "plage de classe invalide"
				return {}
			var k: int = debut
			while k <= fin:
				ensemble[k] = true
				k = k + 1
			continue
		ensemble[debut] = true
	return {"t": "classe", "s": ensemble, "n": neg}
func _quantificateur(atome: Dictionary) -> Dictionary:
	var c: int = _voir()
	if c == 42:
		_pos = _pos + 1
		return {"t": "rep", "n": atome, "min": 0, "max": -1}
	if c == 43:
		_pos = _pos + 1
		return {"t": "rep", "n": atome, "min": 1, "max": -1}
	if c == 63:
		_pos = _pos + 1
		return {"t": "rep", "n": atome, "min": 0, "max": 1}
	if c == 123:
		var sauve: int = _pos
		_pos = _pos + 1
		var m: int = 0
		var lu: bool = false
		while _voir() >= 48 and _voir() <= 57:
			m = m * 10 + (_voir() - 48)
			_pos = _pos + 1
			lu = true
		if not lu:
			_pos = sauve
			return atome
		var n: int = m
		var infini: bool = true
		if _voir() == 44:
			_pos = _pos + 1
			if _voir() >= 48 and _voir() <= 57:
				n = 0
				while _voir() >= 48 and _voir() <= 57:
					n = n * 10 + (_voir() - 48)
					_pos = _pos + 1
				infini = false
		if _voir() != 125:
			_pos = sauve
			return atome
		_pos = _pos + 1
		if m > REPETITION_MAX or n > REPETITION_MAX:
			_erreur = "repetition trop grande"
			return {}
		if not infini and n < m:
			_erreur = "plage de repetition invalide"
			return {}
		var borne: int = n
		if infini: borne = -1
		return {"t": "rep", "n": atome, "min": m, "max": borne}
	return atome
func _emit(inst: Array) -> int:
	if _prog.size() >= PROGRAMME_MAX:
		_erreur = "programme trop grand"
		return -1
	_prog.append(inst)
	return _prog.size() - 1
func _compile_noeud(noeud: Dictionary) -> bool:
	var t: String = String(noeud["t"])
	if t == "vide": return true
	if t == "char":
		return _emit(["char", int(noeud["c"])]) >= 0
	if t == "any":
		return _emit(["any"]) >= 0
	if t == "classe":
		return _emit(["classe", noeud["s"], noeud["n"]]) >= 0
	if t == "deb":
		return _emit(["deb"]) >= 0
	if t == "fin":
		return _emit(["fin"]) >= 0
	if t == "cat":
		for enfant in noeud["n"]:
			if not _compile_noeud(enfant): return false
		return true
	if t == "alt":
		var branches: Array = noeud["n"]
		var sauts: Array = []
		var nb: int = branches.size()
		for i in range(nb):
			if i < nb - 1:
				var s: int = _emit(["split", -1, -1])
				if s < 0: return false
				var corps: int = _prog.size()
				if not _compile_noeud(branches[i]): return false
				var j: int = _emit(["jmp", -1])
				if j < 0: return false
				sauts.append(j)
				_prog[s][1] = corps
				_prog[s][2] = _prog.size()
			else:
				if not _compile_noeud(branches[i]): return false
		for cible in sauts:
			_prog[cible][1] = _prog.size()
		return true
	if t == "rep":
		var enfant: Dictionary = noeud["n"]
		var mini: int = int(noeud["min"])
		var maxi: int = int(noeud["max"])
		for i in range(mini):
			if not _compile_noeud(enfant): return false
		if maxi == -1:
			var l1: int = _emit(["split", -1, -1])
			if l1 < 0: return false
			var corps: int = _prog.size()
			if not _compile_noeud(enfant): return false
			var retour: int = _emit(["jmp", l1])
			if retour < 0: return false
			_prog[l1][1] = corps
			_prog[l1][2] = _prog.size()
		else:
			for i in range(maxi - mini):
				var s: int = _emit(["split", -1, -1])
				if s < 0: return false
				var corps2: int = _prog.size()
				if not _compile_noeud(enfant): return false
				_prog[s][1] = corps2
				_prog[s][2] = _prog.size()
		return true
	_erreur = "noeud inconnu"
	return false
func compile(motif: String) -> Dictionary:
	_erreur = ""
	_motif = motif
	_pos = 0
	_prof = 0
	_prog = []
	if motif.length() > MOTIF_MAX:
		_erreur = "motif trop long"
		return {"ok": false, "error": _erreur}
	var ast: Dictionary = _alteration()
	if _erreur != "":
		return {"ok": false, "error": _erreur}
	if _pos < _motif.length():
		_erreur = "parenthese fermee inattendue"
		return {"ok": false, "error": _erreur}
	if not _compile_noeud(ast):
		return {"ok": false, "error": _erreur}
	if _emit(["fin_match"]) < 0:
		return {"ok": false, "error": _erreur}
	_compilations = _compilations + 1
	emit_signal("change", "compile", str(motif.length()))
	return {"ok": true, "instructions": _prog.size()}
func _ajoute_etat(pc: int, etats: Dictionary, longueur: int, pos: int) -> void:
	if etats.has(pc): return
	var inst: Array = _prog[pc]
	var op: String = String(inst[0])
	if op == "jmp":
		_ajoute_etat(int(inst[1]), etats, longueur, pos)
		return
	if op == "split":
		_ajoute_etat(int(inst[1]), etats, longueur, pos)
		_ajoute_etat(int(inst[2]), etats, longueur, pos)
		return
	if op == "deb":
		if pos == 0: _ajoute_etat(pc + 1, etats, longueur, pos)
		return
	if op == "fin":
		if pos == longueur: _ajoute_etat(pc + 1, etats, longueur, pos)
		return
	etats[pc] = true
func _avance(etats: Dictionary, caractere: int, longueur: int, pos: int) -> Dictionary:
	var suivants: Dictionary = {}
	for e in etats.keys():
		var inst: Array = _prog[int(e)]
		var op: String = String(inst[0])
		if op == "char":
			if int(inst[1]) == caractere: _ajoute_etat(int(e) + 1, suivants, longueur, pos)
		elif op == "any":
			_ajoute_etat(int(e) + 1, suivants, longueur, pos)
		elif op == "classe":
			var dedans: bool = bool((inst[1] as Dictionary).has(caractere))
			if bool(inst[2]): dedans = not dedans
			if dedans: _ajoute_etat(int(e) + 1, suivants, longueur, pos)
	return suivants
func cherche(motif: String, texte: String) -> Dictionary:
	var compilation: Dictionary = compile(motif)
	if not bool(compilation["ok"]): return compilation
	var fin_match: int = _prog.size() - 1
	var longueur: int = texte.length()
	var debut: int = 0
	while debut <= longueur:
		var etats: Dictionary = {}
		_ajoute_etat(0, etats, longueur, debut)
		var trouve: int = -1
		if etats.has(fin_match): trouve = debut
		var pos: int = debut
		while not etats.is_empty() and pos < longueur:
			etats = _avance(etats, texte.unicode_at(pos), longueur, pos + 1)
			pos = pos + 1
			if etats.has(fin_match): trouve = pos
		if trouve >= debut:
			emit_signal("change", "match", str(debut))
			return {"ok": true, "trouve": true, "match": texte.substr(debut, trouve - debut), "debut": debut, "fin": trouve}
		debut = debut + 1
	return {"ok": true, "trouve": false, "match": "", "debut": -1, "fin": -1}
func stats() -> Dictionary:
	return {"compilations": _compilations, "motif_max": MOTIF_MAX, "programme_max": PROGRAMME_MAX, "version": VERSION}
func regexmini_match(arguments: Dictionary) -> Dictionary:
	var motif: String = String(arguments.get("motif", ""))
	var texte: String = String(arguments.get("texte", ""))
	return cherche(motif, texte)
func aide() -> Array:
	var entrees_aide: Array = [
		{"nom": "regexmini_match", "genre": "process", "usage": "outil regexmini_match : motif, texte"}
	]
	return entrees_aide
func version() -> String: return VERSION
func actions_disponibles() -> Array:
	var noms: Array = ["compile", "cherche", "stats", "aide", "version", "self_test"]
	for outil in OUTILS:
		noms.append(String(outil["nom"]))
	return noms
func run(action: String, args: Dictionary = {}):
	var simples: Dictionary = {"stats": stats, "aide": aide, "version": version, "self_test": self_test}
	if simples.has(action): return simples[action].call()
	if action == "compile": return compile(String(args.get("motif", "")))
	if action == "cherche": return cherche(String(args.get("motif", "")), String(args.get("texte", "")))
	return _dispatch_outil(action, args)
func _dispatch_outil(action: String, args: Dictionary):
	match action:
		"regexmini_match":
			return regexmini_match(args)
		_:
			return null
func self_test() -> bool:
	var ok: bool = true
	for essai in ["test_litteral", "test_classes", "test_quantificateurs", "test_ancres", "test_alternation", "test_groupes", "test_plafond", "test_erreurs", "test_run"]:
		ok = ok and call(essai)
	return ok
func _est_ok(resultat: Dictionary, attendu: String) -> bool:
	return bool(resultat["ok"]) and bool(resultat["trouve"]) and String(resultat["match"]) == attendu
func test_litteral() -> bool:
	var frache = get_script().new()
	var r: Dictionary = frache.cherche("abc", "xxabcyy")
	var vide: Dictionary = frache.cherche("abc", "xxx")
	var echappe: Dictionary = frache.cherche("a\\.c", "xa.c y")
	return _est_ok(r, "abc") and int(r["debut"]) == 2 and not bool(vide["trouve"]) and _est_ok(echappe, "a.c")
func test_classes() -> bool:
	var frache = get_script().new()
	var simple: Dictionary = frache.cherche("[bdc]at", "le chat et le bat")
	var negue: Dictionary = frache.cherche("[^a-z]x", "ab 9x cd")
	var plage: Dictionary = frache.cherche("[a-c]{3}", "zzabcde")
	return _est_ok(simple, "chat") and int(simple["debut"]) == 3 and _est_ok(negue, "9x") and _est_ok(plage, "abc")
func test_quantificateurs() -> bool:
	var frache = get_script().new()
	var etoile: Dictionary = frache.cherche("a*b", "caaab")
	var plus: Dictionary = frache.cherche("ba+", "xxbaaa y")
	var optionnel: Dictionary = frache.cherche("couloeurs?", "les couloeurs")
	var bornes: Dictionary = frache.cherche("a{2,3}", "aaaa")
	var exact: Dictionary = frache.cherche("a{3}", "aa")
	return _est_ok(etoile, "aaab") and _est_ok(plus, "baaa") and _est_ok(optionnel, "couloeurs") and _est_ok(bornes, "aaa") and not bool(exact["trouve"])
func test_ancres() -> bool:
	var frache = get_script().new()
	var deb: Dictionary = frache.cherche("^abc", "abcde")
	var refus: Dictionary = frache.cherche("^abc", "xabc")
	var fin: Dictionary = frache.cherche("de$", "abcde")
	var seul: Dictionary = frache.cherche("^$", "")
	return _est_ok(deb, "abc") and not bool(refus["trouve"]) and _est_ok(fin, "de") and _est_ok(seul, "")
func test_alternation() -> bool:
	var frache = get_script().new()
	var r: Dictionary = frache.cherche("chat|chien", "un chien noir")
	var premier: Dictionary = frache.cherche("ab|abc", "zzabc")
	var imbriquee: Dictionary = frache.cherche("(a|b)+c", "xxabbac y")
	return _est_ok(r, "chien") and _est_ok(premier, "abc") and _est_ok(imbriquee, "abbac")
func test_groupes() -> bool:
	var frache = get_script().new()
	var g: Dictionary = frache.cherche("(ab)+", "zabababt")
	var precedent: Dictionary = frache.cherche("a(bcde|b)f", "xxabcdef")
	var vide: Dictionary = frache.cherche("x(abc)?y", "zxyt")
	return _est_ok(g, "ababab") and _est_ok(precedent, "abcdef") and _est_ok(vide, "xy")
func test_plafond() -> bool:
	var frache = get_script().new()
	var gros: String = "a"
	for i in range(MOTIF_MAX): gros = gros + "a"
	var r: Dictionary = frache.cherche(gros, "aaa")
	var bonne: Dictionary = frache.cherche("a{64}", "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa")
	return not bool(r["ok"]) and bool(bonne["ok"]) and bool(bonne["trouve"])
func test_erreurs() -> bool:
	var frache = get_script().new()
	var parenthese: Dictionary = frache.cherche("(abc", "abc")
	var quantifieur: Dictionary = frache.cherche("*abc", "abc")
	var classe: Dictionary = frache.cherche("[abc", "abc")
	var plage: Dictionary = frache.cherche("[z-a]", "abc")
	var echap: Dictionary = frache.cherche("a\\", "abc")
	var ok: bool = not bool(parenthese["ok"]) and not bool(quantifieur["ok"]) and not bool(classe["ok"]) and not bool(plage["ok"]) and not bool(echap["ok"])
	return ok
func test_run() -> bool:
	var frache = get_script().new()
	var r: Dictionary = frache.run("regexmini_match", {"motif": "b+", "texte": "abbb"})
	var ok: bool = bool(r["ok"]) and bool(r["trouve"]) and String(r["match"]) == "bbb"
	var c: Dictionary = frache.run("compile", {"motif": "a?"})
	ok = ok and bool(c["ok"]) and int(c["instructions"]) > 0 and frache.run("version", {}) == "6.0"
	return ok and frache.actions_disponibles().has("regexmini_match") and not frache.aide().is_empty() and frache.run("inconnu", {}) == null
'@
$DocMd = @'
# RegexMini (regexkit) - kit 83/100, volet 1 lot 9, socle v6.0. Resume : mini-moteur regex ascii compile vers NFA
- classes [abc] [^a-z], quantificateurs * + ? avec plafond 64, groupes, ancres ^ $, alternation, motif max 256
- semantique : debut le plus a gauche, fin la plus longue ; outil regexmini_match ; tests self_test (9 points)
'@
$ContenuGD = $ContenuGD.Replace("`r`n", "`n").Replace("`n", "`r`n")
$DocMd = $DocMd.Replace("`r`n", "`n").Replace("`n", "`r`n")
$Encodage = New-Object System.Text.UTF8Encoding($false)
try {
	[System.IO.File]::WriteAllText($CheminCompletGD, $ContenuGD.TrimEnd("`r", "`n") + "`n", $Encodage)
	$FichiersEcrits = $FichiersEcrits + 1
	$__DirE = Split-Path -Parent $CheminDoc; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($DocMd -and -not $DocMd.EndsWith("`n")) { $DocMd = $DocMd + "`n" }; [System.IO.File]::WriteAllText($CheminDoc, $DocMd, $Encodage)
	$FichiersEcrits = $FichiersEcrits + 1
	if (-not (Test-Path -LiteralPath $CheminCompletGD)) { throw 'verification v11.00 : fichier manquant' }
	$Taille = (Get-Item -LiteralPath $CheminCompletGD).Length
	$Octets = [System.IO.File]::ReadAllBytes($CheminCompletGD)
	if ($Taille -eq 0 -or $Octets[$Octets.Length - 1] -ne 10) { throw 'verification v11.00 : fichier vide ou sans fin de ligne' }
	$TexteGD = [System.IO.File]::ReadAllText($CheminCompletGD)
	if ($TexteGD -match '[^\x00-\x7F]' -or $TexteGD -match ':=' -or $TexteGD -match '(?m)^ ') { throw 'verification v11.00 : ascii, walrus ou indentation' }
	if (-not $TexteGD.Contains('class_name') -or -not $TexteGD.Contains('extends ') -or -not $TexteGD.Contains('signal change') -or -not $TexteGD.Contains('func self_test')) { throw 'verification v11.00 : contenu gd incomplet' }
	if (([regex]::Matches($TexteGD, '\{')).Count -ne ([regex]::Matches($TexteGD, '\}')).Count) { throw 'verification v11.00 : accolades desequilibrees' }
	if ((Get-Item -LiteralPath $CheminDoc).Length -eq 0) { throw 'verification v11.00 : doc vide' }
	$HashGD = (Get-FileHash -LiteralPath $CheminCompletGD -Algorithm SHA256).Hash
	$LignesManifeste = @(
		('date : ' + (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'))
		'version : 6.0'
		('outils : regexmini_match')
		('fichier gd : ' + $NomFichierGD + ' (' + $Taille + ' octets)')
		('hash gd : ' + $HashGD.Substring(0, 16))
		('fichiers ecrits : ' + $FichiersEcrits + ' - duree ms : ' + $Chrono.ElapsedMilliseconds)
	)
	$__DirE = Split-Path -Parent $CheminManifeste; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; [System.IO.File]::WriteAllLines($CheminManifeste, $LignesManifeste, $Encodage)
} catch {
	Write-Log ('erreur : ' + $_.Exception.Message)
	Write-Host ('[REGEXKIT] erreur : ' + $_.Exception.Message) -ForegroundColor Red
	exit 1
}
$Chrono.Stop()
Write-Log ('[REGEXKIT] termine : verification OK v11.00 (' + $Taille + ' octets)')
Write-Host ('[REGEXKIT] termine : verification OK v11.00 (' + $Taille + ' octets)') -ForegroundColor Cyan
exit 0

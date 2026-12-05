# ============================================================================
#  build_mandelkraft_passkit.ps1 - MONOLITHE MOTS DE PASSE v3.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v3.0 : installe en plus l outil compagnon secret_audit (TOOL pass_audit)
#  : score sur 100 d un secret, detection de motifs faibles (sequences,
#  repetitions, mots courants, annees), recommandations. rien n est stocke.
#  v2.0 : modes alea / phrase (liste de mots integree) / pin, estimation
#  d entropie en bits et qualificatif de force, crypto locale uniquement,
#  auto-test integre self_test().
#  v1.0 : creation initiale (alea seul).
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "pass_gen":
#        var pg_path: String = "res://addons/mandelkrafter/ai/tools/pass_gen.gd"
#        if not ResourceLoader.exists(pg_path):
#            return "ERROR: module passkit absent (executez build_mandelkraft_passkit.ps1)."
#        var pg: RefCounted = load(pg_path).new()
#        var pg_res: Dictionary = pg.call("run", args)
#        if not bool(pg_res.get("ok", false)):
#            return "ERROR: " + String(pg_res.get("error", ""))
#        return "OK: " + String(pg_res.get("resultat", ""))
#    "pass_audit": (même pattern avec addons/mandelkrafter/ai/tools/secret_audit.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_passkit-v3-0"
# title: "build_mandelkraft_passkit.ps1 (v3.0)"
# type: "code"
# language: "powershell"

param([switch]$Forcer)
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
Set-Location -LiteralPath $PSScriptRoot
[Environment]::CurrentDirectory = $PSScriptRoot
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

Write-Host "[PASSKIT] installation du module mots de passe v3.0..." -ForegroundColor Cyan

function Write-FileUtf8([string]$Path, [string]$Content) {
    if (Test-Path -LiteralPath $Path) {
        if (-not $Forcer) {
            Write-Host "deja present, conserve : $Path (utilisez -Forcer pour remplacer)" -ForegroundColor DarkGray
            return
        }
        Write-Host "remplace : $Path" -ForegroundColor Yellow
    }
    $Parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $Parent)) {
        New-Item -ItemType Directory -Path $Parent -Force | Out-Null
    }
    $__DirE = Split-Path -Parent $Path; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Path, $Content, $Utf8NoBom)
    Write-Host "installe : $Path" -ForegroundColor Green
}

# 1. pass_gen.gd : TOOL pass_gen
# ---------------------------------------------------------------------------
$PassGen = @'
extends RefCounted
## pass_gen : generation locale de mots de passe (module passkit).
## v2.0 : modes alea, phrase, pin. tout est genere sur place via Crypto,
## rien n est envoye sur le reseau. ascii pur, typage strict.

const MINUSCULES: String = "abcdefghijklmnopqrstuvwxyz"
const MAJUSCULES: String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
const CHIFFRES: String = "0123456789"
const SYMBOLES: String = "!@#$%&*()-_=+[]{}<>?,.;:"
const AMBIGUS: String = "Il1O0o|'\""
const MOTS: String = "abricot,baleine,cerise,dragon,eclair,faucon,guitare,harpe,iguane,jaguar,koala,lampe,mangue,navire,ocean,panda,quartz,raquette,soleil,tigre,usine,velo,wagon,yak,zebre,ancre,boussole,cactus,dolmen,ecume,fjord,gazelle,horizon,ile,jasmin,kayak,lichen,meteorite,nenuphar,orchidee,prairie,quai,rivage,sable,toundra,vallon,verveine,yucca,zephyr,amande,bambou,citron,dahlia,enclave,fuchsia,glycine,hibiscus,iris,jonquille,kiwi,lilas,magnolia,noyau,olivier,pivoine,quinoa,romarin,sauge,tulipe"

func _force(bits: float) -> String:
	if bits < 45.0:
		return "faible"
	if bits < 60.0:
		return "moyenne"
	if bits < 80.0:
		return "forte"
	return "tres forte"

func run(args: Dictionary) -> Dictionary:
	var mode: String = String(args.get("mode", "alea"))
	var crypto: Crypto = Crypto.new()
	match mode:
		"pin":
			var lp: int = clampi(int(args.get("longueur", 6)), 4, 16)
			var pin: String = ""
			for _i in range(lp):
				pin += CHIFFRES[crypto.generate_random_bytes(1)[0] % 10]
			var bits_p: float = float(lp) * (log(10.0) / log(2.0))
			return {"ok": true, "mot_de_passe": pin, "entropie_bits": snappedf(bits_p, 0.1), "resultat": pin + " (pin " + str(lp) + " chiffres, " + _force(bits_p) + ")"}
		"phrase":
			var n_mots: int = clampi(int(args.get("mots", 4)), 3, 12)
			var separateur: String = String(args.get("separateur", "-"))
			var liste: PackedStringArray = MOTS.split(",")
			var chois: PackedStringArray = PackedStringArray()
			for _i in range(n_mots):
				chois.append(liste[crypto.generate_random_bytes(2).decode_u16(0) % liste.size()])
			var phrase: String = separateur.join(chois)
			var bits_f: float = float(n_mots) * (log(float(liste.size())) / log(2.0))
			return {"ok": true, "mot_de_passe": phrase, "entropie_bits": snappedf(bits_f, 0.1), "resultat": phrase + " (" + str(n_mots) + " mots, " + _force(bits_f) + ")"}
		"alea":
			var longueur: int = clampi(int(args.get("longueur", args.get("n", 16))), 8, 128)
			var avec_maj: bool = String(args.get("maj", "1")) != "0"
			var avec_chiffres: bool = String(args.get("chiffres", "1")) != "0"
			var avec_symboles: bool = String(args.get("symboles", "1")) != "0"
			var sans_ambigus: bool = String(args.get("sans_ambigus", "0")) == "1"
			var classes: Array = [MINUSCULES]
			if avec_maj:
				classes.append(MAJUSCULES)
			if avec_chiffres:
				classes.append(CHIFFRES)
			if avec_symboles:
				classes.append(SYMBOLES)
			var jeux: Array = []
			for j_v in classes:
				var jeu: String = String(j_v)
				if sans_ambigus:
					var filtre: String = ""
					for c in jeu:
						if not AMBIGUS.contains(c):
							filtre += c
					jeu = filtre
				if jeu == "":
					return {"ok": false, "error": "jeu de caracteres vide apres filtrage"}
				jeux.append(jeu)
			var tous: String = ""
			for j2_v in jeux:
				tous += String(j2_v)
			var mot: String = ""
			for j3_v in jeux:
				var jeu_k: String = String(j3_v)
				mot += jeu_k[crypto.generate_random_bytes(1)[0] % jeu_k.length()]
			while mot.length() < longueur:
				mot += tous[crypto.generate_random_bytes(1)[0] % tous.length()]
			var lettres: PackedStringArray = PackedStringArray()
			for c2 in mot:
				lettres.append(c2)
			for i in range(lettres.size() - 1, 0, -1):
				var j4: int = crypto.generate_random_bytes(2).decode_u16(0) % (i + 1)
				var tmp: String = lettres[i]
				lettres[i] = lettres[j4]
				lettres[j4] = tmp
			var final: String = "".join(lettres)
			var bits_a: float = float(longueur) * (log(float(tous.length())) / log(2.0))
			return {"ok": true, "mot_de_passe": final, "entropie_bits": snappedf(bits_a, 0.1), "resultat": final + " (" + str(longueur) + " caracteres, " + _force(bits_a) + ")"}
		_:
			return {"ok": false, "error": "mode inconnu : " + mode + " (alea, phrase, pin)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var a1: Dictionary = run({"longueur": 24})
	if String(a1.get("mot_de_passe", "")).length() != 24:
		echecs += 1
		notes.append("alea : longueur non respectee")
	var p1: Dictionary = run({"mode": "pin", "longueur": 8})
	var pin: String = String(p1.get("mot_de_passe", ""))
	if pin.length() != 8:
		echecs += 1
		notes.append("pin : longueur non respectee")
	for ch in pin:
		if not CHIFFRES.contains(ch):
			echecs += 1
			notes.append("pin : caractere non chiffre")
			break
	var ph1: Dictionary = run({"mode": "phrase", "mots": 5})
	if String(ph1.get("mot_de_passe", "")).split("-").size() != 5:
		echecs += 1
		notes.append("phrase : mauvais nombre de mots")
	var s1: Dictionary = run({"longueur": 32, "sans_ambigus": "1"})
	var mot_s: String = String(s1.get("mot_de_passe", ""))
	for c_s in mot_s:
		if AMBIGUS.contains(c_s):
			echecs += 1
			notes.append("sans_ambigus : caractere ambigu present")
			break
	if float(a1.get("entropie_bits", 0.0)) <= 0.0 or String(a1.get("resultat", "")) == "":
		echecs += 1
		notes.append("entropie ou resultat manquant")
	var mauvais: Dictionary = run({"mode": "inconnu"})
	if bool(mauvais.get("ok", true)):
		echecs += 1
		notes.append("mode inconnu accepte")
	return {"ok": echecs == 0, "tests": 6, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(6 - echecs) + "/6 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/pass_gen.gd" $PassGen

# 2. secret_audit.gd : TOOL pass_audit (compagnon v3.0)
# ---------------------------------------------------------------------------
$SecretAudit = @'
extends RefCounted
## secret_audit : audit local d un secret (module passkit).
## v3.0 : score sur 100, detection de motifs faibles (sequences, repetitions,
## mots courants, annees), estimation d entropie, recommandations.
## rien n est stocke ni envoye sur le reseau. ascii pur, typage strict.

const MOTS_FAIBLES: String = "password,motdepasse,azerty,qwerty,123456,admin,root,login,secret,dragon,iloveyou,bienvenue,welcome,hello,test"
const SEQUENCES: Array = ["012", "123", "234", "345", "456", "567", "678", "789", "abc", "bcd", "cde", "def", "efg", "qwe", "wer", "aze", "zer", "erty"]

func _classes(secret: String) -> Dictionary:
	var minuscule: bool = false
	var majuscule: bool = false
	var chiffre: bool = false
	var symbole: bool = false
	for c in secret:
		var code: int = c.unicode_at(0)
		if code >= 97 and code <= 122:
			minuscule = true
		elif code >= 65 and code <= 90:
			majuscule = true
		elif code >= 48 and code <= 57:
			chiffre = true
		else:
			symbole = true
	return {"minuscule": minuscule, "majuscule": majuscule, "chiffre": chiffre, "symbole": symbole}

func _charset(classes: Dictionary) -> int:
	var n: int = 26
	if bool(classes.get("majuscule", false)):
		n += 26
	if bool(classes.get("chiffre", false)):
		n += 10
	if bool(classes.get("symbole", false)):
		n += 32
	return n

func run(args: Dictionary) -> Dictionary:
	var secret: String = String(args.get("secret", args.get("mot_de_passe", "")))
	if secret == "":
		return {"ok": false, "error": "argument secret manquant (rien n est stocke ni transmis)"}
	var classes: Dictionary = _classes(secret)
	var longueur: int = secret.length()
	var nb_classes: int = 0
	for c_v in classes.values():
		if bool(c_v):
			nb_classes += 1
	var entropie: float = float(longueur) * (log(float(_charset(classes))) / log(2.0))
	var score: float = 100.0
	var problemes: Array = []
	var recommandations: Array = []
	if longueur < 8:
		score -= 40.0
		problemes.append("trop court (" + str(longueur) + " < 8)")
		recommandations.append("utilisez au moins 12 caracteres")
	elif longueur < 12:
		score -= 20.0
		problemes.append("longueur limitee (" + str(longueur) + ")")
		recommandations.append("visez 16 caracteres ou plus")
	elif longueur < 16:
		score -= 10.0
		recommandations.append("16 caracteres ou plus pour un secret durable")
	if nb_classes < 4:
		score -= 10.0 * float(4 - nb_classes)
		var manquants: PackedStringArray = PackedStringArray()
		if not bool(classes["majuscule"]):
			manquants.append("majuscule")
		if not bool(classes["chiffre"]):
			manquants.append("chiffre")
		if not bool(classes["symbole"]):
			manquants.append("symbole")
		if manquants.size() > 0:
			problemes.append("classes absentes : " + ", ".join(manquants))
			recommandations.append("melangez majuscules, chiffres et symboles")
	var bas: String = secret.to_lower()
	for mot_v in MOTS_FAIBLES.split(","):
		if bas.contains(String(mot_v)):
			score -= 15.0
			problemes.append("mot courant present : " + String(mot_v))
			recommandations.append("evitez les mots courants et previsions")
			break
	for seq_v in SEQUENCES:
		if bas.contains(String(seq_v)):
			score -= 15.0
			problemes.append("sequence previsible : " + String(seq_v))
			recommandations.append("evitez les suites de touches ou de caracteres")
			break
	var reg_rep: RegEx = RegEx.create_from_string("(.)\\1\\1")
	if reg_rep.search(secret) != null:
		score -= 15.0
		problemes.append("caractere repete 3 fois ou plus")
		recommandations.append("evitez les repetitions de caractere")
	var reg_an: RegEx = RegEx.create_from_string("(19|20)[0-9]{2}")
	if reg_an.search(secret) != null:
		score -= 10.0
		problemes.append("annee probable (19xx / 20xx)")
		recommandations.append("evitez les annees et dates")
	if entropie < 45.0:
		score -= 15.0
		problemes.append("entropie faible (%.0f bits)" % entropie)
	elif entropie < 60.0:
		score -= 5.0
	score = clampf(score, 0.0, 100.0)
	var force: String = "tres faible"
	if score >= 80.0:
		force = "forte"
	elif score >= 60.0:
		force = "moyenne"
	elif score >= 40.0:
		force = "faible"
	if problemes.is_empty():
		recommandations.append("aucun probleme detecte : conservez ce secret dans un gestionnaire dedie")
	return {"ok": true, "score": int(round(score)), "force": force, "entropie_bits": snappedf(entropie, 0.1), "problemes": problemes, "recommandations": recommandations, "resultat": "score " + str(int(round(score))) + "/100 (" + force + ")"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var f1: Dictionary = run({"secret": "Azerty1234"})
	if not bool(f1.get("ok", false)) or int(f1.get("score", 100)) >= 60 or (f1.get("problemes", []) as Array).is_empty():
		echecs += 1
		notes.append("Azerty1234 : score trop eleve ou problemes absents")
	var f2: Dictionary = run({"secret": "K7#mQx9!vL2$pRw@"})
	if int(f2.get("score", 0)) < 80 or String(f2.get("force", "")) != "forte":
		echecs += 1
		notes.append("secret fort : score insuffisant")
	var f3: Dictionary = run({"secret": "aaaaaaaaaa"})
	var rep_ok: bool = false
	for p_v in f3.get("problemes", []):
		if String(p_v).contains("repete"):
			rep_ok = true
	if not rep_ok:
		echecs += 1
		notes.append("repetition : motif non detecte")
	var f4: Dictionary = run({"secret": "MonMotDePasse2024"})
	var an_ok: bool = false
	for p4_v in f4.get("problemes", []):
		if String(p4_v).contains("mot courant") or String(p4_v).contains("annee"):
			an_ok = true
	if not an_ok:
		echecs += 1
		notes.append("mot faible ou annee : non detecte")
	var e1: Dictionary = run({})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("secret vide accepte")
	var f5: Dictionary = run({"secret": "abc"})
	if int(f5.get("score", -1)) < 0 or int(f5.get("score", -1)) > 100:
		echecs += 1
		notes.append("score hors intervalle 0-100")
	return {"ok": echecs == 0, "tests": 6, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(6 - echecs) + "/6 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/secret_audit.gd" $SecretAudit

Write-Host "[PASSKIT] termine." -ForegroundColor Cyan

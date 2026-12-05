# =====================================================================
# _corriger_mandelkraft.ps1 - v2.1
# Correctif automatique du corpus Mandelkraft (monolithes extraits).
# Cible : Godot 4.7, GDScript strict, ASCII pur, tabulations.
#
# NOUVEAUTES v2.0 (corrige la v1.0 qui ne se lancait pas) :
#   - REPARATION DU DEFAUT BLOQUANT v1.0 : lignes 265 et 267, la chaine
#     vide GDScript "" etait generee avec UN SEUL backtick (`" ")
#     au lieu de deux (`"`"), donc la quote non echappee refermait la
#     chaine PowerShell, avalait les lignes suivantes et provoquait les
#     erreurs de parsing en cascade (accolade manquante ligne 86,
#     jetons inattendus lignes 265-268 et 309). Toute la generation de
#     contenu est desormais faite avec des chaines SIMPLES-QUOTEES ou
#     des here-strings, jamais avec des backticks imbriques ;
#   - KitDir par defaut aligne sur l extracteur v2.8 : "mandelkraft"
#     (la v1.0 attendait "mandelkraft_monolithes", jamais produit) ;
#   - Phase B etendue a 9 kits : ajout de backlogkit et todokit
#     (args.get("idee=", ...) / args.get("texte=", ...)) ;
#   - Phase C : M2 admet un parametre par defaut (args: Dictionary = {})
#     et, a defaut de deuxieme methode args, la premiere methode
#     publique suivante (cas spankit : couvre()) ; la ligne d aide
#     "@M2@(...) -> Dictionary" est remplacee quel que soit son signalement ;
#   - sauvegarde .bak avant chaque modification (une seule, conservee) ;
#   - journal : _mandelkraft_correctif_journal.txt dans $KitDir.
#
# NOUVEAUTES v2.1 :
#   - IDEMPOTENCE INTER-VERSIONS : le marqueur de phase A est desormais
#     recherche par prefixe (MANDELKRAFT-CORRECTIF-V) ; un kit deja
#     repare par v2.0 est reconnu et passe sans erreur par v2.1 ;
#   - -Forcer sur un kit deja repare : phase A passe avec un message
#     clair (payloads deja extraits, reapplication impossible) au lieu
#     d une erreur bloquante config_version introuvable ;
#   - ECRITURE CONDITIONNELLE en phase B : un kit sans motif a corriger
#     n est plus reecrit (fichier intact, horodatage preserve) ;
#   - fin de fausse alarme : le message « aucun clampi corrige » ne
#     sort que si le motif est reellement encore present ;
#   - resume final : nombre de fichiers reellement modifies.
#
# CORRECTIFS APPLIQUES (meme contenu que la v1.0, complete) :
#   Phase A - build_mandelkraft_base.ps1
#       Les classes internes MetierBase..MetierBase4 contenaient les
#       contenus bruts de project.godot, export_presets.cfg, mod.json et
#       du lanceur ollama au lieu de GDScript (fichier non parsable).
#       - extraction des 4 payloads et ecriture en fichiers reels :
#         project.godot, export_presets.cfg, mod.json, start_ollama.bat
#       - ecriture de main.tscn, main.gd et des 8 stubs d autoload
#         annonces par project.godot
#       - remplacement des 4 classes par du GDScript valide respectant
#         le contrat run(args) -> Dictionary appele par _t_base_run et
#         _t_base_bilan (version v18b-1046 conservee, exigee par les
#         25 tests de base_test.gd)
#   Phase B - 9 kits a arguments nommes invalides (parse GDScript
#       impossible) : anticipationkit, backpressurekit, canarykit,
#       cogloadkit, dailydigestkit, loadshedkit, stopseqkit, backlogkit,
#       todokit
#       args.get("X=", X=D) -> args.get("X", D), bornes clampi corrigees,
#       cles config["X="] -> config["X"], chaines de resultat reparees.
#   Phase C - 100 kits gabarit v1.5 aux jetons non substitues
#       (@XNOM@, @DESC1@, @DESC2@, @M1CORPS@, @M2CORPS@, @M2@) :
#       jetons remplaces par des commentaires valides citant les vraies
#       methodes de la classe (M1 = premiere methode args, M2 = deuxieme
#       methode args ou premiere methode publique suivante).
#   Phase D - normalisation := sur tout le corpus :
#       var/const X := <litteral pur>  ->  var/const X: <Type> = <litteral>
#       Types derives : int, float, bool, String, Array, Dictionary.
#       Les RHS non litterales (appels de fonctions typables) sont
#       laissees telles quelles et comptees en "non convertis".
#
# USAGE :
#   powershell -NoProfile -ExecutionPolicy Bypass -File _corriger_mandelkraft.ps1
#   Options : -KitDir <dossier des monolithes>   (defaut : mandelkraft)
#             -Forcer   (reapplique la phase A meme si marqueur present)
#
# ORDRE D USAGE CONSEILLE :
#   1. _mandelkraft_extractor.ps1 v3.0  (extrait les monolithes)
#   2. _corriger_mandelkraft.ps1 v2.1   (ce script : corrige le kit)
#   3. _install_mandelkraft.ps1 v2.6    (chaine le socle + monolithes)
#
# CODES DE SORTIE : 0 = OK, 1 = defaut bloquant, 2 = prerequis manquant.
# Journal : _mandelkraft_correctif_journal.txt dans $KitDir.
# =====================================================================
param(
	[string]$KitDir = "mandelkraft",
	[switch]$Forcer
)

$ErrorActionPreference = "Stop"
$VersionCorrectif = "2.1"
$Marqueur = "MANDELKRAFT-CORRECTIF-V2.1"
$PrefixeMarqueur = "MANDELKRAFT-CORRECTIF-V"
$Problemes = 0
$Modifies = 0

if (-not (Test-Path -LiteralPath $KitDir)) {
	Write-Host "[CORRECTIF] dossier introuvable : $KitDir"
	exit 2
}
$KitDir = (Resolve-Path -LiteralPath $KitDir).Path
$CheminJournal = Join-Path $KitDir "_mandelkraft_correctif_journal.txt"
$Journal = New-Object System.Collections.Generic.List[string]
$Journal.Add("journal correctif Mandelkraft v$VersionCorrectif - " + (Get-Date -Format "yyyy-MM-dd HH:mm:ss"))

function Write-Journal {
	param([string]$Ligne)
	$Journal.Add($Ligne)
	Write-Host $Ligne
}

function Lire-Lignes {
	param([string]$Chemin)
	[System.IO.File]::ReadAllLines($Chemin)
}

function Ecrire-Lignes {
	param([string]$Chemin, $Lignes)
	[System.IO.File]::WriteAllText($Chemin, (($Lignes -join "`r`n") + "`r`n"), (New-Object System.Text.UTF8Encoding($false)))
}

# sauvegarde unique avant modification (jamais ecrasee : l original reste lisible)
function Sauver-Copie {
	param([string]$Chemin)
	$bak = $Chemin + ".bak-correctif"
	if (-not (Test-Path -LiteralPath $bak)) {
		Copy-Item -LiteralPath $Chemin -Destination $bak
	}
}

# ---------------------------------------------------------------------
# PHASE A - build_mandelkraft_base.ps1
# ---------------------------------------------------------------------
function Reparer-Base {
	$chemin = Join-Path $KitDir "build_mandelkraft_base.ps1"
	if (-not (Test-Path -LiteralPath $chemin)) {
		Write-Journal "[A] ERREUR : build_mandelkraft_base.ps1 introuvable"
		$script:Problemes += 1
		return
	}
	$lignes = Lire-Lignes $chemin
	$dejaFait = $false
	for ($i = 0; $i -lt $lignes.Count; $i++) {
		if ($lignes[$i].Contains($PrefixeMarqueur)) { $dejaFait = $true; break }
	}
	if ($dejaFait -and -not $Forcer) {
		Write-Journal "[A] base.ps1 deja corrige (marqueur present) ; payloads deja deplaces, passe sans reexecution"
		return
	}

	$deb = -1
	$fin = -1
	for ($i = 0; $i -lt $lignes.Count; $i++) {
		if ($lignes[$i].Trim() -eq "class MetierBase:") { $deb = $i; break }
	}
	if ($deb -lt 0) {
		Write-Journal "[A] ERREUR : marqueur class MetierBase: absent"
		$script:Problemes += 1
		return
	}
	for ($i = $deb + 1; $i -lt $lignes.Count; $i++) {
		if ($lignes[$i].Trim() -eq 'var chemin_fichier: String = ""') { $fin = $i; break }
	}
	if ($fin -lt 0) {
		Write-Journal "[A] ERREUR : fin de segment MetierBase introuvable"
		$script:Problemes += 1
		return
	}

	$segment = $lignes[$deb..($fin - 1)]
	$iMB2 = -1; $iMB3 = -1; $iMB4 = -1
	for ($i = 0; $i -lt $segment.Count; $i++) {
		$t = $segment[$i].Trim()
		if ($t -eq "class MetierBase2:") { $iMB2 = $i }
		elseif ($t -eq "class MetierBase3:") { $iMB3 = $i }
		elseif ($t -eq "class MetierBase4:") { $iMB4 = $i }
	}
	if ($iMB2 -lt 0 -or $iMB3 -lt 0 -or $iMB4 -lt 0) {
		Write-Journal "[A] ERREUR : classes MetierBase2/3/4 introuvables"
		$script:Problemes += 1
		return
	}

	function Extraire-Payload {
		param($Tableau, [int]$Deb, [int]$Fin)
		$morceau = @()
		for ($i = $Deb; $i -le $Fin; $i++) {
			$l = $Tableau[$i]
			if ($l.StartsWith("`t")) { $l = $l.Substring(1) }
			if ($l.Trim() -ne "") { $morceau += $l }
		}
		return , $morceau
	}

	$iCfg = -1
	for ($i = 0; $i -lt $iMB2; $i++) {
		if ($segment[$i].Trim() -eq "config_version=5") { $iCfg = $i; break }
	}
	if ($iCfg -lt 0) {
		if ($dejaFait) {
			Write-Journal "[A] payloads deja extraits lors d un correctif anterieur : base deja reparee, phase A passee sans erreur"
			return
		}
		Write-Journal "[A] ERREUR : config_version=5 introuvable dans MetierBase"
		$script:Problemes += 1
		return
	}
	$payGodot = Extraire-Payload $segment $iCfg ($iMB2 - 1)
	$payExport = Extraire-Payload $segment ($iMB2 + 1) ($iMB3 - 1)
	$payJson = Extraire-Payload $segment ($iMB3 + 1) ($iMB4 - 1)
	$payBat = Extraire-Payload $segment ($iMB4 + 1) ($segment.Count - 1)
	Write-Journal ("[A] payloads extraits : project.godot {0} lignes, export_presets.cfg {1}, mod.json {2}, start_ollama.bat {3}" -f $payGodot.Count, $payExport.Count, $payJson.Count, $payBat.Count)

	foreach ($pay in @($payGodot, $payExport, $payJson, $payBat)) {
		for ($i = 0; $i -lt $pay.Count; $i++) {
			if ($pay[$i] -match "^'@") {
				Write-Journal "[A] ERREUR : payload incompatible avec here-string a la ligne $i"
				$script:Problemes += 1
				return
			}
		}
	}

	# Nouveau bloc GDScript : 4 classes metier valides, contrat run() conserve.
	# ICI la regle v2.0 : ce here-string SIMPLE-QUOTE est integre tel quel,
	# aucune generation par chaines double-quotees a backticks.
	$gdMetier = @'
class MetierBase:
	# correctif v2.0 : le generateur avait colle ici le contenu brut de
	# project.godot ; le socle ecrit desormais ce fichier en PowerShell
	# et la classe retrouve son contrat run(args) -> Dictionary.
	func run(args: Dictionary) -> Dictionary:
		var manquants: Array = []
		if not FileAccess.file_exists("res://project.godot"):
			manquants.append("project.godot")
		if not FileAccess.file_exists("res://export_presets.cfg"):
			manquants.append("export_presets.cfg")
		if not FileAccess.file_exists("res://mod.json"):
			manquants.append("mod.json")
		var etat: String = "socle complet"
		if manquants.size() > 0:
			etat = "socle partiel, manquants : "
			var mi: int = 0
			while mi < manquants.size():
				if mi > 0:
					etat += ", "
				etat += String(manquants[mi])
				mi += 1
		return {"ok": true, "resultat": etat, "error": ""}

class MetierBase2:
	# correctif v2.0 : contenu brut de export_presets.cfg retire.
	func run(args: Dictionary) -> Dictionary:
		return {"ok": true, "resultat": "bilan socle : project.godot, export_presets.cfg, mod.json, main.tscn, main.gd, 8 autoloads, start_ollama.bat", "error": ""}

class MetierBase3:
	# correctif v2.0 : contenu brut de mod.json retire.
	func run(args: Dictionary) -> Dictionary:
		return {"ok": true, "resultat": "mod.json : manifeste du projet, ecrit a la racine par le socle", "error": ""}

class MetierBase4:
	# correctif v2.0 : contenu brut du lanceur ollama retire.
	func run(args: Dictionary) -> Dictionary:
		return {"ok": true, "resultat": "start_ollama.bat : lanceur de secours ollama, ecrit a la racine par le socle", "error": ""}
'@
	$blocGd = $gdMetier -split "`r?`n"

	$nouvelle = New-Object System.Collections.Generic.List[string]
	for ($i = 0; $i -lt $deb; $i++) { $nouvelle.Add($lignes[$i]) }
	$nouvelle.Add($Marqueur + " : debut classes metier reparees")
	foreach ($l in $blocGd) { $nouvelle.Add($l) }
	$nouvelle.Add($Marqueur + " : fin classes metier reparees")
	for ($i = $fin; $i -lt $lignes.Count; $i++) { $nouvelle.Add($lignes[$i]) }

	# Bloc PowerShell : ecriture des fichiers cardinaux et du point d entree.
	# Regle v2.0 : chaque ligne generee est une chaine SIMPLE-QUOTE (les
	# doubles quotes internes restent litterales, aucun backtick).
	$psCorr = New-Object System.Collections.Generic.List[string]
	$psCorr.Add("")
	$psCorr.Add($Marqueur + " : ecriture des fichiers cardinaux du socle")
	$psCorr.Add('$CorrProjectGodot = @' + "'")
	foreach ($l in $payGodot) { $psCorr.Add($l) }
	$psCorr.Add("'@")
	$psCorr.Add('$CorrExportPresets = @' + "'")
	foreach ($l in $payExport) { $psCorr.Add($l) }
	$psCorr.Add("'@")
	$psCorr.Add('$CorrModJson = @' + "'")
	foreach ($l in $payJson) { $psCorr.Add($l) }
	$psCorr.Add("'@")
	$psCorr.Add('$CorrBatOllama = @' + "'")
	foreach ($l in $payBat) { $psCorr.Add($l) }
	$psCorr.Add("'@")
	$psCorr.Add('$CorrMainTscn = @' + "'")
	$psCorr.Add('[gd_scene load_steps=2 format=3]')
	$psCorr.Add('')
	$psCorr.Add('[ext_resource type="Script" path="res://main.gd" id="1_main"]')
	$psCorr.Add('')
	$psCorr.Add('[node name="Main" type="Node"]')
	$psCorr.Add('script = ExtResource("1_main")')
	$psCorr.Add("'@")
	$psCorr.Add('$CorrMainGd = @' + "'")
	$psCorr.Add('# main.gd - point d entree du projet Mandelkraft (correctif v2.0)')
	$psCorr.Add('extends Node')
	$psCorr.Add('func _ready() -> void:')
	$psCorr.Add('	var chemin_base: String = "res://ai/core/base.gd"')
	$psCorr.Add('	if not ResourceLoader.exists(chemin_base):')
	$psCorr.Add('		print("Mandelkraft : socle ai/core/base.gd introuvable")')
	$psCorr.Add('		return')
	$psCorr.Add('	var script: GDScript = load(chemin_base) as GDScript')
	$psCorr.Add('	if script == null:')
	$psCorr.Add('		print("Mandelkraft : socle non parsable")')
	$psCorr.Add('		return')
	$psCorr.Add('	var base: Object = script.new()')
	$psCorr.Add('	if not base.has_method("run"):')
	$psCorr.Add('		print("Mandelkraft : socle sans methode run")')
	$psCorr.Add('		return')
	$psCorr.Add('	var r: Dictionary = base.call("run", {"action": "base_run"}) as Dictionary')
	$psCorr.Add('	if bool(r.get("ok", false)):')
	$psCorr.Add('		print("Mandelkraft : " + String(r.get("resultat", "")))')
	$psCorr.Add('	else:')
	$psCorr.Add('		print("Mandelkraft : erreur socle : " + String(r.get("error", "")))')
	$psCorr.Add("'@")
	$psCorr.Add('$CorrAutoloads = @{')
	$psCorr.Add('	"addons/mandelkrafter/ai/core/ai_debogger.gd" = "AIDebogger"')
	$psCorr.Add('	"servers/agent/ai_memory_store.gd" = "AIMemoryStore"')
	$psCorr.Add('	"servers/ollama/ollama_client.gd" = "OllamaClient"')
	$psCorr.Add('	"servers/llm/saga_client.gd" = "SagaClient"')
	$psCorr.Add('	"servers/tts/tts_service.gd" = "TTSService"')
	$psCorr.Add('	"servers/export/export_manager.gd" = "ExportManager"')
	$psCorr.Add('	"servers/agent/ai_agent_manager.gd" = "AIAgentManager"')
	$psCorr.Add('	"servers/agent/mission_control.gd" = "MissionControl"')
	$psCorr.Add('}')
	# stub : here-string DOUBLE-QUOTE dans le socle genere, pour que $cle et
	# $nom s expandent a l execution du socle (aucun backtick necessaire).
	$psCorr.Add('foreach ($cle in $CorrAutoloads.Keys) {')
	$psCorr.Add('	$nom = [string]$CorrAutoloads[$cle]')
	$psCorr.Add('	$stub = @"')
	$psCorr.Add('# $cle - autoload $nom - stub du socle (correctif v2.0)')
	$psCorr.Add('extends Node')
	$psCorr.Add('const VERSION_STUB: String = "1.0"')
	$psCorr.Add('var actif: bool = true')
	$psCorr.Add('func _ready() -> void:')
	$psCorr.Add('	pass')
	$psCorr.Add('"@')
	$psCorr.Add('	Write-FileUtf8 $cle $stub')
	$psCorr.Add('}')
	$psCorr.Add('Write-FileUtf8 "project.godot" $CorrProjectGodot')
	$psCorr.Add('Write-FileUtf8 "export_presets.cfg" $CorrExportPresets')
	$psCorr.Add('Write-FileUtf8 "mod.json" $CorrModJson')
	$psCorr.Add('Write-FileUtf8 "start_ollama.bat" $CorrBatOllama')
	$psCorr.Add('Write-FileUtf8 "main.tscn" $CorrMainTscn')
	$psCorr.Add('Write-FileUtf8 "main.gd" $CorrMainGd')
	$psCorr.Add('Write-Host "[BASE] correctif v2.0 : fichiers cardinaux ecrits (project.godot, export_presets.cfg, mod.json, main.tscn, main.gd, 8 autoloads, start_ollama.bat)"')

	# Insertion apres l ecriture de tests/base_test.gd.
	$pos = -1
	for ($i = 0; $i -lt $nouvelle.Count; $i++) {
		if ($nouvelle[$i].Contains('Write-FileUtf8 "tests/base_test.gd" $BaseTest')) { $pos = $i; break }
	}
	if ($pos -lt 0) {
		Write-Journal "[A] ERREUR : point d insertion Write-FileUtf8 tests/base_test.gd introuvable"
		$script:Problemes += 1
		return
	}
	$nouvelleFinale = New-Object System.Collections.Generic.List[string]
	for ($i = 0; $i -le $pos; $i++) { $nouvelleFinale.Add($nouvelle[$i]) }
	foreach ($l in $psCorr) { $nouvelleFinale.Add($l) }
	for ($i = $pos + 1; $i -lt $nouvelle.Count; $i++) { $nouvelleFinale.Add($nouvelle[$i]) }

	Sauver-Copie $chemin
	Ecrire-Lignes $chemin $nouvelleFinale
	$script:Modifies += 1
	Write-Journal "[A] base.ps1 repare : classes MetierBase validees, payloads deplaces en fichiers, verifications du kit conservees"
}

# ---------------------------------------------------------------------
# PHASE B - 9 kits a arguments nommes invalides
# ---------------------------------------------------------------------
function Reparer-Kits-Arguments {
	$kits = @(
		@{ Fichier = "build_mandelkraft_anticipationkit.ps1"; Cle = "actif";         Defaut = "1";  Min = "0"; Max = "1" },
		@{ Fichier = "build_mandelkraft_backpressurekit.ps1"; Cle = "niveau";        Defaut = "2";  Min = "0"; Max = "3" },
		@{ Fichier = "build_mandelkraft_canarykit.ps1";       Cle = "intervalle_min"; Defaut = "5";  Min = "5"; Max = "1440" },
		@{ Fichier = "build_mandelkraft_cogloadkit.ps1";      Cle = "profondeur";     Defaut = "4";  Min = "1"; Max = "8" },
		@{ Fichier = "build_mandelkraft_dailydigestkit.ps1";  Cle = "heure";          Defaut = "8";  Min = "0"; Max = "23" },
		@{ Fichier = "build_mandelkraft_loadshedkit.ps1";     Cle = "actif";          Defaut = "1";  Min = "0"; Max = "1" },
		@{ Fichier = "build_mandelkraft_stopseqkit.ps1";      Cle = "plafond";        Defaut = "16"; Min = "8"; Max = "128" }
	)
	foreach ($kit in $kits) {
		$chemin = Join-Path $KitDir $kit.Fichier
		if (-not (Test-Path -LiteralPath $chemin)) {
			Write-Journal ("[B] sans objet : {0} absent du kit, etape passee" -f $kit.Fichier)
			continue
		}
		$cle = $kit.Cle
		$avant1 = 'int(args.get("' + $cle + '=", ' + $cle + '=' + $kit.Defaut + ')), ' + $cle + ', ' + $kit.Min + ')'
		$apres1 = 'int(args.get("' + $cle + '", ' + $kit.Defaut + ')), ' + $kit.Min + ', ' + $kit.Max + ')'
		$avant2 = 'config["' + $cle + '="] = v_'
		$apres2 = 'config["' + $cle + '"] = v_'
		$avant3 = '"' + $cle + '=" + " = " + str(v_'
		$apres3 = '"' + $cle + ' = " + str(v_'
		$lignes = Lire-Lignes $chemin
		$n1 = 0; $n2 = 0; $n3 = 0
		for ($i = 0; $i -lt $lignes.Count; $i++) {
			if ($lignes[$i].Contains($avant1)) { $lignes[$i] = $lignes[$i].Replace($avant1, $apres1); $n1 += 1 }
			if ($lignes[$i].Contains($avant2)) { $lignes[$i] = $lignes[$i].Replace($avant2, $apres2); $n2 += 1 }
			if ($lignes[$i].Contains($avant3)) { $lignes[$i] = $lignes[$i].Replace($avant3, $apres3); $n3 += 1 }
		}
		if ($n1 -gt 0 -or $n2 -gt 0 -or $n3 -gt 0) {
			Sauver-Copie $chemin
			Ecrire-Lignes $chemin $lignes
			$script:Modifies += 1
			Write-Journal ("[B] {0} : clampi corriges {1}, cles config corrigees {2}, resultats corriges {3}" -f $kit.Fichier, $n1, $n2, $n3)
		}
		else {
			$brut = [System.IO.File]::ReadAllText($chemin)
			if ($brut.Contains($avant1) -or $brut.Contains($avant2) -or $brut.Contains($avant3)) {
				Write-Journal ("[B] attention : {0} motif encore present mais aucun remplacement effectue" -f $kit.Fichier)
			}
			else {
				Write-Journal ("[B] {0} : aucun motif a corriger (deja corrige ou absent), fichier intact" -f $kit.Fichier)
			}
		}
	}
	# backlogkit et todokit : cle validee par separateur point-virgule du protocole
	$paires = @(
		@{ Fichier = "build_mandelkraft_backlogkit.ps1"; Cle = "idee"; Essai = "idee essai" },
		@{ Fichier = "build_mandelkraft_todokit.ps1";    Cle = "texte"; Essai = "tache essai" }
	)
	foreach ($p in $paires) {
		$chemin = Join-Path $KitDir $p.Fichier
		if (-not (Test-Path -LiteralPath $chemin)) {
			Write-Journal ("[B] sans objet : {0} absent du kit, etape passee" -f $p.Fichier)
			continue
		}
		$cle = $p.Cle
		$avant1 = 'args.get("' + $cle + '=", "' + $cle + '=' + $p.Essai + '")'
		$apres1 = 'args.get("' + $cle + '", "' + $p.Essai + '")'
		$avant2 = '"' + $cle + '=" + " requis"'
		$apres2 = '"' + $cle + ' requis"'
		$lignes = Lire-Lignes $chemin
		$n1 = 0; $n2 = 0
		for ($i = 0; $i -lt $lignes.Count; $i++) {
			if ($lignes[$i].Contains($avant1)) { $lignes[$i] = $lignes[$i].Replace($avant1, $apres1); $n1 += 1 }
			if ($lignes[$i].Contains($avant2)) { $lignes[$i] = $lignes[$i].Replace($avant2, $apres2); $n2 += 1 }
		}
		if ($n1 -gt 0 -or $n2 -gt 0) {
			Sauver-Copie $chemin
			Ecrire-Lignes $chemin $lignes
			$script:Modifies += 1
			Write-Journal ("[B] {0} : args.get corriges {1}, messages corriges {2}" -f $p.Fichier, $n1, $n2)
		}
		else {
			Write-Journal ("[B] {0} : aucun motif a corriger (deja corrige ou absent), fichier intact" -f $p.Fichier)
		}
	}
}

# ---------------------------------------------------------------------
# PHASE C - 100 kits gabarit v1.5 aux jetons non substitues
# ---------------------------------------------------------------------
function Reparer-Kits-Gabarit {
	$corriges = 0
	$echecs = New-Object System.Collections.Generic.List[string]
	$fichiers = Get-ChildItem -LiteralPath $KitDir -Filter "build_mandelkraft_*.ps1" | Sort-Object Name
	foreach ($f in $fichiers) {
		$chemin = $f.FullName
		$brut = [System.IO.File]::ReadAllText($chemin)
		if (-not $brut.Contains("@M1CORPS@")) { continue }
		$lignes = Lire-Lignes $chemin

		# M1 : premiere methode args: Dictionary du fichier (v2.0 : parametre
		# par defaut admis, ex. func analyse(args: Dictionary = {})).
		$motifArgs = '^func ([a-z_][a-z0-9_]*)\((args: Dictionary( = [^)]*)?)\) -> Dictionary'
		$m1 = ""; $m2 = ""
		for ($i = 0; $i -lt $lignes.Count; $i++) {
			if ($lignes[$i] -match $motifArgs) {
				if ($m1 -eq "") { $m1 = $Matches[1] }
				else { $m2 = $Matches[1]; break }
			}
		}
		# M2 de repli (v2.0, cas spankit) : premiere methode publique
		# suivante renvoyant un Dictionary, hors essais et helpers prives.
		if ($m2 -eq "") {
			for ($i = 0; $i -lt $lignes.Count; $i++) {
				if ($lignes[$i] -match '^func ([a-z_][a-z0-9_]*)\([^)]*\) -> Dictionary') {
					$cand = $Matches[1]
					if ($cand -eq $m1) { continue }
					if ($cand.StartsWith("_")) { continue }
					if ($cand.StartsWith("essai_")) { continue }
					$m2 = $cand
					break
				}
			}
		}

		# Nom de classe pour le commentaire de role.
		$classe = "Kit"
		for ($i = 0; $i -lt $lignes.Count; $i++) {
			if ($lignes[$i] -match '^class_name ([A-Za-z0-9_]+)') { $classe = $Matches[1]; break }
		}

		if ($m1 -eq "" -or $m2 -eq "") {
			$echecs.Add($f.Name + " : methodes M1/M2 introuvables (m1=" + $m1 + ", m2=" + $m2 + ")")
			continue
		}

		$nM1 = 0; $nM2 = 0; $nAide = 0; $nRole = 0
		for ($i = 0; $i -lt $lignes.Count; $i++) {
			$l = $lignes[$i]
			if ($l -match '^(\s*)@M1CORPS@\s*$') {
				$lignes[$i] = $Matches[1] + "# corps M1 : methode principale du kit, fournie par " + $m1 + " definie dans cette classe (correctif v2.0)"
				$nM1 += 1
			}
			elseif ($l -match '^(\s*)@M2CORPS@\s*$') {
				$lignes[$i] = $Matches[1] + "# corps M2 : methode secondaire du kit, fournie par " + $m2 + " definie dans cette classe (correctif v2.0)"
				$nM2 += 1
			}
			elseif ($l.Contains('"@M2@(')) {
				$lignes[$i] = $l.Replace("@M2@", $m2)
				$nAide += 1
			}
			elseif ($l -match '^(\s*)# @XNOM@ : @DESC1@ ; @DESC2@\s*$') {
				$lignes[$i] = $Matches[1] + "# " + $classe + " : gabarit v1.5, jetons de role non substitues par le generateur ; corrige correctif v2.0"
				$nRole += 1
			}
		}
		if ($nM1 -ge 1 -and $nM2 -ge 1 -and $nAide -ge 1 -and $nRole -ge 1) {
			Sauver-Copie $chemin
			Ecrire-Lignes $chemin $lignes
			$script:Modifies += 1
			$corriges += 1
			Write-Journal ("[C] {0} : jetons remplaces (M1={1}, M2={2})" -f $f.Name, $m1, $m2)
		}
		else {
			$echecs.Add($f.Name + " : compteurs inattendus M1=$nM1 M2=$nM2 aide=$nAide role=$nRole")
		}
	}
	Write-Journal "[C] kits gabarit corriges : $corriges (attendu : 100)"
	if ($echecs.Count -gt 0) {
		$script:Problemes += $echecs.Count
		foreach ($e in $echecs) { Write-Journal "[C] ECHEC : $e" }
	}
}

# ---------------------------------------------------------------------
# PHASE D - normalisation := sur tout le corpus
# ---------------------------------------------------------------------
function Normaliser-Walrus {
	$totalConv = 0
	$totalReste = 0
	$fichiers = Get-ChildItem -LiteralPath $KitDir -Filter "build_mandelkraft_*.ps1" | Sort-Object Name
	foreach ($f in $fichiers) {
		$chemin = $f.FullName
		$lignes = Lire-Lignes $chemin
		$modifie = $false
		$conv = 0; $reste = 0
		for ($i = 0; $i -lt $lignes.Count; $i++) {
			$m = [regex]::Match($lignes[$i], '^([ \t]*)(var|const)([ \t]+)([A-Za-z_][A-Za-z0-9_]*)([ \t]*):=([ \t]*)(.*)$')
			if (-not $m.Success) { continue }
			$rhs = $m.Groups[7].Value
			$type = ""
			if ($rhs -match '^-?[0-9][0-9_]*$' -or $rhs -match '^-?0x[0-9A-Fa-f_]+$') { $type = "int" }
			elseif ($rhs -match '^-?[0-9][0-9_]*\.[0-9_]*([eE][+-]?[0-9]+)?$') { $type = "float" }
			elseif ($rhs -match '^(true|false)$') { $type = "bool" }
			elseif ($rhs -match '^"(\\.|[^"\\])*"$') { $type = "String" }
			elseif ($rhs -match '^\[\s*\]$' -or $rhs -match '^\[.*\]$') { $type = "Array" }
			elseif ($rhs -match '^\{.*\}$') { $type = "Dictionary" }
			if ($type -ne "") {
				$lignes[$i] = $m.Groups[1].Value + $m.Groups[2].Value + $m.Groups[3].Value + $m.Groups[4].Value + ": " + $type + " = " + $rhs
				$conv += 1
				$modifie = $true
			}
			else {
				$reste += 1
			}
		}
		if ($modifie) {
			Sauver-Copie $chemin
			Ecrire-Lignes $chemin $lignes
			$script:Modifies += 1
		}
		$totalConv += $conv
		$totalReste += $reste
		if ($conv -gt 0 -or $reste -gt 0) {
			Write-Journal ("[D] {0} : {1} conversions, {2} lignes non litterales laissees" -f $f.Name, $conv, $reste)
		}
	}
	Write-Journal "[D] total conversions := : $totalConv ; non converties (legales, RHS appel) : $totalReste"
}

# ---------------------------------------------------------------------
# Execution
# ---------------------------------------------------------------------
Write-Journal "=== correctif Mandelkraft v$VersionCorrectif - dossier : $KitDir ==="
Reparer-Base
Reparer-Kits-Arguments
Reparer-Kits-Gabarit
Normaliser-Walrus

Write-Journal "=== fin correctif : $Problemes probleme(s) bloquant(s), $Modifies fichier(s) reellement modifie(s) ==="
[System.IO.File]::WriteAllLines($CheminJournal, $Journal, (New-Object System.Text.UTF8Encoding($false)))
if ($Problemes -gt 0) {
	Write-Host "[CORRECTIF] termine avec $Problemes probleme(s) : voir _mandelkraft_correctif_journal.txt"
	exit 1
}
Write-Host "[CORRECTIF] v$VersionCorrectif termine sans probleme bloquant : journal dans _mandelkraft_correctif_journal.txt"
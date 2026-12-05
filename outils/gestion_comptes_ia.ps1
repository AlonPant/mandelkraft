# ============================================================================
#  outils/gestion_comptes_ia.ps1 - GESTIONNAIRE MULTI-COMPTES IA v1.1
#
#  Permet d ajouter autant de comptes d agents IA en ligne que l on souhaite
#  (GitHub Copilot, OpenAI, Anthropic, Mistral, Gemini, endpoint personnalise)
#  et de repartir les executions en respectant les LIMITES de chaque compte
#  (requetes/minute et requetes/jour).
#
#  Principes :
#    - AUCUN secret stocke : le registre garde uniquement le NOM de la
#      variable d environnement qui contient le jeton de chaque compte ;
#    - registre persistant : outils/comptes_ia.json ;
#    - etat d usage persistant : outils/_etat_comptes_ia.json ;
#    - selection round-robin : choisir rend le compte actif suivant dont les
#      deux fenetres (minute, jour) ne sont pas saturees ;
#    - ascii pur, compatible PowerShell 5.1 et PowerShell 7, sans dependance.
#
#  Usage :
#    powershell -NoProfile -ExecutionPolicy Bypass -File outils/gestion_comptes_ia.ps1 <commande> [arguments]
#
#  Commandes :
#    ajouter -Nom <nom> -Fournisseur <github|openai|anthropic|mistral|gemini|autre>
#            -VarJeton <NOM_DE_VAR_ENV> [-Rpm <N>] [-Rpd <N>] [-Notes <texte>]
#    lister
#    supprimer -Nom <nom>
#    activer -Nom <nom> | desactiver -Nom <nom>
#    definir-limites -Nom <nom> [-Rpm <N>] [-Rpd <N>]
#    choisir                    rend le compte eligible suivant (round-robin)
#    enregistrer-usage -Nom <nom>   compte une requete pour ce compte
#    etat                       tableau des usages et limites
#    verifier [-Nom <nom>]      verifie la presence des variables d environnement
#    exporter [-Chemin <fichier>]  rapport CSV des comptes et de leur usage
#    reinitialiser [-Nom <nom>] remet les compteurs a zero (tous ou un compte)
#    aide
#
#  Codes de sortie : 0 = succes ; 1 = erreur ; 2 = aucun compte disponible.
# ============================================================================

param(
    [Parameter(Position = 0)]
    [string]$Commande = "aide",
    [string]$Nom = "",
    [string]$Fournisseur = "",
    [string]$VarJeton = "",
    [int]$Rpm = 0,
    [int]$Rpd = 0,
    [string]$Notes = "",
    [string]$Chemin = "",
    [string]$DossierDonnees = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$Racine = $(if ($PSScriptRoot) { Split-Path $PSScriptRoot -Parent } else { "." })
if ($DossierDonnees -eq "") { $DossierDonnees = $PSScriptRoot }
$CheminRegistre = Join-Path $DossierDonnees "comptes_ia.json"
$CheminEtat = Join-Path $DossierDonnees "_etat_comptes_ia.json"
$CheminDernier = Join-Path $DossierDonnees "_dernier_compte_ia.txt"
$Utf8 = New-Object System.Text.UTF8Encoding $false

function Echec([string]$Message, [int]$Code = 1) {
    Write-Host "[ERREUR] $Message" -ForegroundColor Red
    exit $Code
}
function Info([string]$Message) { Write-Host $Message -ForegroundColor Gray }
function Ok([string]$Message) { Write-Host "[OK] $Message" -ForegroundColor Green }

# --- registre ---------------------------------------------------------------
function Lire-Registre {
    if (Test-Path -LiteralPath $CheminRegistre) {
        return @(Get-Content -LiteralPath $CheminRegistre -Raw -Encoding UTF8 | ConvertFrom-Json)
    }
    return @()
}
function Ecrire-Registre($Comptes) {
    ConvertTo-Json -InputObject @($Comptes) -Depth 5 | Set-Content -LiteralPath $CheminRegistre -Encoding UTF8
}
function Trouver-Compte($Comptes, [string]$NomCompte) {
    foreach ($c in $Comptes) { if ($c.nom -eq $NomCompte) { return $c } }
    return $null
}
$FournisseursAutorises = @("github", "openai", "anthropic", "mistral", "gemini", "autre")
function Champ-Csv($Valeur) {
    $texte = [string]$Valeur
    if ($texte -match '[";,\r\n]') { return '"' + $texte.Replace('"', '""') + '"' }
    return $texte
}

# --- etat d usage ------------------------------------------------------------
function Nouvel-Etat([string]$NomCompte) {
    return [pscustomobject]@{
        nom = $NomCompte
        fenetre_minute = [pscustomobject]@{ debut = ""; compteur = 0 }
        jour = [pscustomobject]@{ date = ""; compteur = 0 }
        total = 0
        actif = $true
    }
}
function Lire-Etat {
    $Carte = @{}
    if (Test-Path -LiteralPath $CheminEtat) {
        foreach ($e in @(Get-Content -LiteralPath $CheminEtat -Raw -Encoding UTF8 | ConvertFrom-Json)) {
            $Carte[$e.nom] = $e
        }
    }
    return $Carte
}
function Ecrire-Etat($Carte) {
    ConvertTo-Json -InputObject @($Carte.Values) -Depth 5 | Set-Content -LiteralPath $CheminEtat -Encoding UTF8
}
function Etat-De($Carte, [string]$NomCompte) {
    if (-not $Carte.ContainsKey($NomCompte)) {
        $e = Nouvel-Etat $NomCompte
        $Carte[$NomCompte] = $e
    }
    return $Carte[$NomCompte]
}

# --- fenetres de limites ------------------------------------------------------
function Fenetre-Minute-Courante {
    $t = Get-Date
    return [pscustomobject]@{ cle = $t.ToString("yyyy-MM-dd HH:mm"); debut = $t }
}
function Usage-Compte($EtatCompte, $Compte) {
    $maintenant = Get-Date
    $fm = Fenetre-Minute-Courante
    $enMinute = 0
    if ($EtatCompte.fenetre_minute.debut -eq $fm.cle) { $enMinute = [int]$EtatCompte.fenetre_minute.compteur }
    $enJour = 0
    if ($EtatCompte.jour.date -eq $maintenant.ToString("yyyy-MM-dd")) { $enJour = [int]$EtatCompte.jour.compteur }
    return [pscustomobject]@{ minute = $enMinute ; jour = $enJour ; total = [int]$EtatCompte.total }
}
function Compte-Eligible($Compte, $EtatCompte) {
    if (-not $EtatCompte.actif) { return $false }
    if ($Compte.rpm -gt 0 -or $Compte.rpd -gt 0) {
        $u = Usage-Compte $EtatCompte $Compte
        if ($Compte.rpm -gt 0 -and $u.minute -ge $Compte.rpm) { return $false }
        if ($Compte.rpd -gt 0 -and $u.jour -ge $Compte.rpd) { return $false }
    }
    return $true
}

# --- commandes ----------------------------------------------------------------
switch ($Commande.ToLower()) {

    "aide" {
        Write-Host "gestion_comptes_ia - registre multi-comptes IA avec limites par compte"
        Write-Host "Commandes : ajouter, lister, supprimer, activer, desactiver, definir-limites,"
        Write-Host "            choisir, enregistrer-usage, etat, verifier, exporter, reinitialiser, aide"
        Write-Host "Exemples :"
        Write-Host "  .\outils\gestion_comptes_ia.ps1 ajouter -Nom copilot1 -Fournisseur github -VarJeton MISTRAL_COPILOT_1_JETON -Rpm 50 -Rpd 2000"
        Write-Host "  .\outils\gestion_comptes_ia.ps1 choisir"
        Write-Host "  .\outils\gestion_comptes_ia.ps1 enregistrer-usage -Nom copilot1"
        Write-Host "  .\outils\gestion_comptes_ia.ps1 verifier"
        Write-Host "  .\outils\gestion_comptes_ia.ps1 exporter -Chemin rapport.csv"
        Write-Host "choisir ne compte pas l usage : appelez enregistrer-usage apres chaque requete effectuee."
        Write-Host "verifier rend le code 1 si au moins une variable d environnement manque (utilisable en pre-vol)."
    }

    "ajouter" {
        if ($Nom -eq "") { Echec "ajouter : -Nom obligatoire" }
        if ($Fournisseur -eq "") { Echec "ajouter : -Fournisseur obligatoire (github, openai, anthropic, mistral, gemini, autre)" }
        $fournisseurBasse = $Fournisseur.ToLower()
        if ($FournisseursAutorises -notcontains $fournisseurBasse) {
            Echec ("ajouter : fournisseur inconnu '{0}' (autorises : {1})" -f $Fournisseur, ($FournisseursAutorises -join ", "))
        }
        if ($VarJeton -eq "") { Echec "ajouter : -VarJeton obligatoire (nom de la variable d environnement du jeton, jamais le jeton lui-meme)" }
        $Comptes = @(Lire-Registre)
        if ($null -ne (Trouver-Compte $Comptes $Nom)) { Echec "compte deja present : $Nom" }
        $rpmFinale = $(if ($Rpm -gt 0) { $Rpm } else { 0 })
        $rpdFinale = $(if ($Rpd -gt 0) { $Rpd } else { 0 })
        $Comptes += [pscustomobject]@{
            nom = $Nom ; fournisseur = $fournisseurBasse ; var_jeton = $VarJeton
            rpm = $rpmFinale ; rpd = $rpdFinale ; notes = $Notes
        }
        Ecrire-Registre $Comptes
        $Carte = Lire-Etat
        [void](Etat-De $Carte $Nom)
        Ecrire-Etat $Carte
        Ok "compte ajoute : $Nom ($Fournisseur), limites : $rpmFinale/min, $rpdFinale/jour"
    }

    "lister" {
        $Comptes = @(Lire-Registre)
        if ($Comptes.Count -eq 0) { Info "registre vide (utilisez ajouter)" ; exit 0 }
        foreach ($c in $Comptes) {
            $jetonPresent = $(if ([Environment]::GetEnvironmentVariable($c.var_jeton)) { "oui" } else { "NON" })
            Info ("{0}  {1}  jeton:{2}({3})  limites:{4}/min {5}/jour  {6}" -f $c.nom, $c.fournisseur, $c.var_jeton, $jetonPresent, $c.rpm, $c.rpd, $c.notes)
        }
    }

    "supprimer" {
        $Comptes = @(Lire-Registre)
        $Restants = @($Comptes | Where-Object { $_.nom -ne $Nom })
        if ($Restants.Count -eq $Comptes.Count) { Echec "compte inconnu : $Nom" }
        Ecrire-Registre $Restants
        $Carte = Lire-Etat
        if ($Carte.ContainsKey($Nom)) { $Carte.Remove($Nom) | Out-Null ; Ecrire-Etat $Carte }
        Ok "compte supprime : $Nom"
    }

    "activer" {
        $Carte = Lire-Etat
        $e = Etat-De $Carte $Nom
        $e.actif = $true
        Ecrire-Etat $Carte
        Ok "compte active : $Nom"
    }

    "desactiver" {
        $Carte = Lire-Etat
        $e = Etat-De $Carte $Nom
        $e.actif = $false
        Ecrire-Etat $Carte
        Ok "compte desactive : $Nom"
    }

    "definir-limites" {
        $Comptes = @(Lire-Registre)
        $c = Trouver-Compte $Comptes $Nom
        if ($null -eq $c) { Echec "compte inconnu : $Nom" }
        if ($Rpm -ge 0) { $c.rpm = $Rpm }
        if ($Rpd -ge 0) { $c.rpd = $Rpd }
        Ecrire-Registre $Comptes
        Ok "limites de $Nom : $($c.rpm)/min, $($c.rpd)/jour"
    }

    "choisir" {
        $Comptes = @(Lire-Registre)
        if ($Comptes.Count -eq 0) { Echec "registre vide (utilisez ajouter)" ; exit 2 }
        $Carte = Lire-Etat
        $Eligibles = @()
        foreach ($c in $Comptes) {
            $e = Etat-De $Carte $c.nom
            if (Compte-Eligible $c $e) { $Eligibles += $c }
        }
        if ($Eligibles.Count -eq 0) {
            Write-Host "[LIMITE] aucun compte disponible : toutes les fenetres sont saturees ou tous les comptes desactives" -ForegroundColor Yellow
            exit 2
        }
        $Dernier = ""
        if (Test-Path -LiteralPath $CheminDernier) { $Dernier = (Get-Content -LiteralPath $CheminDernier -Raw).Trim() }
        $Index = -1
        for ($i = 0; $i -lt $Eligibles.Count; $i++) {
            if ($Eligibles[$i].nom -eq $Dernier) { $Index = $i ; break }
        }
        $Choisi = $Eligibles[($Index + 1) % $Eligibles.Count]
        Set-Content -LiteralPath $CheminDernier -Value $Choisi.nom -Encoding ASCII
        Ecrire-Etat $Carte
        $u = Usage-Compte (Etat-De $Carte $Choisi.nom) $Choisi
        Write-Host ("COMPTE={0} FOURNISSEUR={1} VAR_JETON={2} usage:{3}/{4}min {5}/{6}jour" -f $Choisi.nom, $Choisi.fournisseur, $Choisi.var_jeton, $u.minute, $Choisi.rpm, $u.jour, $Choisi.rpd)
        exit 0
    }

    "enregistrer-usage" {
        $Comptes = @(Lire-Registre)
        $c = Trouver-Compte $Comptes $Nom
        if ($null -eq $c) { Echec "compte inconnu : $Nom" }
        $Carte = Lire-Etat
        $e = Etat-De $Carte $Nom
        $fm = Fenetre-Minute-Courante
        if ($e.fenetre_minute.debut -ne $fm.cle) { $e.fenetre_minute.debut = $fm.cle ; $e.fenetre_minute.compteur = 0 }
        $e.fenetre_minute.compteur = [int]$e.fenetre_minute.compteur + 1
        $aujourdhui = (Get-Date).ToString("yyyy-MM-dd")
        if ($e.jour.date -ne $aujourdhui) { $e.jour.date = $aujourdhui ; $e.jour.compteur = 0 }
        $e.jour.compteur = [int]$e.jour.compteur + 1
        $e.total = [int]$e.total + 1
        Ecrire-Etat $Carte
        Ok ("usage de {0} : {1} cette minute, {2} aujourd hui, {3} au total" -f $Nom, $e.fenetre_minute.compteur, $e.jour.compteur, $e.total)
    }

    "etat" {
        $Comptes = @(Lire-Registre)
        if ($Comptes.Count -eq 0) { Info "registre vide" ; exit 0 }
        $Carte = Lire-Etat
        foreach ($c in $Comptes) {
            $e = Etat-De $Carte $c.nom
            $u = Usage-Compte $e $c
            $statut = $(if ($e.actif) { "actif" } else { "desactive" })
            $vueMinute = $(if ($c.rpm -gt 0) { "$($u.minute)/$($c.rpm)" } else { "$($u.minute)/-" })
            $vueJour = $(if ($c.rpd -gt 0) { "$($u.jour)/$($c.rpd)" } else { "$($u.jour)/-" })
            Info ("{0}  [{1}]  minute:{2}  jour:{3}  total:{4}" -f $c.nom, $statut, $vueMinute, $vueJour, $u.total)
        }
    }

    "verifier" {
        $Comptes = @(Lire-Registre)
        if ($Comptes.Count -eq 0) { Info "registre vide (utilisez ajouter)" ; exit 0 }
        $Cibles = $Comptes
        if ($Nom -ne "") {
            $c = Trouver-Compte $Comptes $Nom
            if ($null -eq $c) { Echec "compte inconnu : $Nom" }
            $Cibles = @($c)
        }
        $Manquants = 0
        foreach ($c in $Cibles) {
            $present = [bool][Environment]::GetEnvironmentVariable($c.var_jeton)
            if ($present) {
                Ok ("{0} : variable {1} presente" -f $c.nom, $c.var_jeton)
            } else {
                Write-Host ("[MANQUE] {0} : variable {1} absente de l environnement" -f $c.nom, $c.var_jeton) -ForegroundColor Yellow
                $Manquants = $Manquants + 1
            }
        }
        if ($Manquants -gt 0) { Echec "$Manquants variable(s) d environnement manquante(s)" }
        Ok "toutes les variables d environnement sont presentes"
    }

    "exporter" {
        $Comptes = @(Lire-Registre)
        if ($Comptes.Count -eq 0) { Info "registre vide (utilisez ajouter)" ; exit 0 }
        $CheminRapport = $Chemin
        if ($CheminRapport -eq "") { $CheminRapport = Join-Path $DossierDonnees "_rapport_comptes_ia.csv" }
        $Carte = Lire-Etat
        $Lignes = @("nom,fournisseur,var_jeton,jeton_present,rpm,rpd,usage_minute,usage_jour,total,actif")
        foreach ($c in $Comptes) {
            $e = Etat-De $Carte $c.nom
            $u = Usage-Compte $e $c
            $jetonPresent = $(if ([Environment]::GetEnvironmentVariable($c.var_jeton)) { "oui" } else { "non" })
            $statut = $(if ($e.actif) { "oui" } else { "non" })
            $Lignes += ((Champ-Csv $c.nom) + "," + (Champ-Csv $c.fournisseur) + "," + (Champ-Csv $c.var_jeton) + "," +
                $jetonPresent + "," + $c.rpm + "," + $c.rpd + "," + $u.minute + "," + $u.jour + "," + $u.total + "," + $statut)
        }
        [System.IO.File]::WriteAllLines($CheminRapport, $Lignes, $Utf8)
        Ok ("rapport exporte : $CheminRapport ($($Comptes.Count) compte(s))")
    }

    "reinitialiser" {
        $Carte = Lire-Etat
        if ($Nom -eq "") {
            foreach ($k in @($Carte.Keys)) {
                $actifAvant = $Carte[$k].actif
                $Carte[$k] = Nouvel-Etat $k
                $Carte[$k].actif = $actifAvant
            }
            Ecrire-Etat $Carte
            Ok "compteurs reinitialises pour tous les comptes"
        } else {
            $e = Nouvel-Etat $Nom
            $Carte[$Nom] = $e
            Ecrire-Etat $Carte
            Ok "compteurs reinitialises pour $Nom"
        }
    }

    default {
        Echec "commande inconnue : $Commande (voir aide)"
    }
}

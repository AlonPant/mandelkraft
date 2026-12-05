# Mandelkraft_GodotBridge.ps1 (v2)
# Pont HTTP local entre l IDE et Godot : ecoute sur 127.0.0.1 et localhost
# uniquement (jamais d adresse externe, regle du depot).
# Routes : /health (statut + version + compteur + horodatage UTC), /ping
# (pong), /stop (arret propre), 404 sinon.
# v2 : demarrage en echec (port occupe) arrete proprement avec exit 1 au lieu
#      d une pile brute, requetes malformees repondent 400 sans compter comme
#      un echec consecutif, prefixe localhost ajoute (repli automatique sur
#      127.0.0.1 seul si la reservation manque), JSON ecrit directement, et
#      version exposee dans /health. Revue : rapports_agents/revue_godot_bridge.md
param(
    [int]$Port = 8765,
    [int]$MaxConsecutiveFailures = 10
)
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$RequestCount = 0
$ConsecutiveFailures = 0
$Actif = $true
$Version = "v2"

$Listener = [System.Net.HttpListener]::new()
$Listener.Prefixes.Add("http://127.0.0.1:$Port/")
try {
    $Listener.Prefixes.Add("http://localhost:$Port/")
    $Listener.Start()
} catch {
    # le prefixe localhost peut manquer de reservation : retenter avec
    # 127.0.0.1 seul avant d abandonner
    $Listener.Close()
    $Listener = [System.Net.HttpListener]::new()
    $Listener.Prefixes.Add("http://127.0.0.1:$Port/")
    try {
        $Listener.Start()
        Write-Host "[PONT] localhost indisponible : pont limite a 127.0.0.1." -ForegroundColor Yellow
    } catch {
        Write-Host "[PONT] demarrage impossible : $($_.Exception.Message)" -ForegroundColor Red
        Write-Host "[PONT] le port $Port est peut-etre deja occupe : arret." -ForegroundColor Red
        try { $Listener.Close() } catch { }
        exit 1
    }
}
Write-Host "[PONT] mandelkraft godot bridge $Version en ecoute sur 127.0.0.1:$Port" -ForegroundColor Green

try {
    while ($Actif) {
        try {
            $Ctx = $Listener.GetContext()
            $Url = $Ctx.Request.Url
            if ($null -eq $Url) {
                $Ctx.Response.StatusCode = 400
                $Ctx.Response.ContentLength64 = 0
                $Ctx.Response.OutputStream.Close()
                continue
            }
            $RequestCount++
            $Route = $Url.AbsolutePath
            $Corps = ""
            $Code = 200
            if ($Route -eq "/health") {
                $Horodatage = [DateTime]::UtcNow.ToString("o")
                $Corps = '{"status":"ok","service":"mandelkraft_bridge","version":"' + $Version + '","requests":' + $RequestCount + ',"utc":"' + $Horodatage + '"}'
            } elseif ($Route -eq "/ping") {
                $Corps = '{"reponse":"pong"}'
            } elseif ($Route -eq "/stop") {
                $Corps = '{"reponse":"arret"}'
                $Actif = $false
            } else {
                $Code = 404
                $Corps = '{"erreur":"route inconnue"}'
            }
            $Octets = [System.Text.Encoding]::UTF8.GetBytes($Corps)
            $Ctx.Response.StatusCode = $Code
            $Ctx.Response.ContentType = "application/json; charset=utf-8"
            $Ctx.Response.ContentLength64 = $Octets.Length
            $Ctx.Response.OutputStream.Write($Octets, 0, $Octets.Length)
            $Ctx.Response.OutputStream.Close()
            $ConsecutiveFailures = 0
        } catch {
            $ConsecutiveFailures++
            Write-Host "[PONT] erreur ($ConsecutiveFailures/$MaxConsecutiveFailures) : $($_.Exception.Message)" -ForegroundColor Yellow
            if ($ConsecutiveFailures -ge $MaxConsecutiveFailures) {
                Write-Host "[PONT] $ConsecutiveFailures echecs consecutifs : arret du pont." -ForegroundColor Red
                $Actif = $false
            }
            Start-Sleep -Milliseconds 200
        }
    }
} finally {
    if ($Listener -ne $null) {
        try { $Listener.Stop() } catch { }
    }
    Write-Host "[PONT] pont arrete ($RequestCount requete(s))." -ForegroundColor Cyan
}

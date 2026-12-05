param(
    [int]$Port = 8765,
    [int]$MaxConsecutiveFailures = 10
)
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$Ob = [char]123
$Cb = [char]125
$Listener = $null
$RequestCount = 0
$ConsecutiveFailures = 0
$Actif = $true

try {
    $Listener = [System.Net.HttpListener]::new()
    $Listener.Prefixes.Add("http://127.0.0.1:$Port/")
    $Listener.Start()
    Write-Host "[PONT] mandelkraft godot bridge en ecoute sur 127.0.0.1:$Port" -ForegroundColor Green
    while ($Actif) {
        try {
            $Ctx = $Listener.GetContext()
            $RequestCount++
            $Route = $Ctx.Request.Url.AbsolutePath
            $Corps = ""
            $Code = 200
            if ($Route -eq "/health") {
                $Horodatage = [DateTime]::UtcNow.ToString("o")
                $Corps = $Ob + '"status":"ok","service":"mandelkraft_bridge","requests":' + $RequestCount + ',"utc":"' + $Horodatage + '"' + $Cb
            } elseif ($Route -eq "/ping") {
                $Corps = $Ob + '"reponse":"pong"' + $Cb
            } elseif ($Route -eq "/stop") {
                $Corps = $Ob + '"reponse":"arret"' + $Cb
                $Actif = $false
            } else {
                $Code = 404
                $Corps = $Ob + '"erreur":"route inconnue"' + $Cb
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
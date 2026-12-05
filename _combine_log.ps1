# _combine_log.ps1 (v2) : combine tous les .log du dossier courant en
# corpus_combine.txt, avec index JSON des plages de lignes a la fin.
# v2 : n'avale plus la sortie de _combine_txt.ps1, garde-fou si aucun
# fichier .log trouve, ascii pur.
$outputFilename = "corpus_combine.txt"

$indexData = [ordered]@{}
$currentLine = 0 # Nombre total de lignes ecrites dans le fichier combine

$outputPath = Join-Path (Get-Location) $outputFilename
$utf8NoBOM = [System.Text.UTF8Encoding]::new($false)

# Utilisation d'un StreamWriter pour l'ecriture performante en UTF-8 sans BOM
$writer = [System.IO.StreamWriter]::new($outputPath, $false, $utf8NoBOM)

try {
    # Parcourir tous les fichiers .log du dossier courant (tries par ordre alphabetique)
    # On s'assure d'exclure le fichier de sortie s'il existe deja
    $sortiesCombine = @("corpus_combine.txt", "corpus_combine_txt.txt")
    $txtFiles = Get-ChildItem -Filter "*.log" | Where-Object { $sortiesCombine -notcontains $_.Name } | Sort-Object Name

    foreach ($file in $txtFiles) {
        $filename = $file.Name

        try {
            # Lecture de toutes les lignes proprement sans les pieges du -split
            $lines = [System.IO.File]::ReadAllLines($file.FullName, $utf8NoBOM)
        } catch {
            Write-Host "Erreur de lecture pour ${filename}: $_" -ForegroundColor Red
            continue
        }

        $numLines = $lines.Length

        # 1. Ecriture de la balise de debut (<NOM/START>)
        $startTag = "<${filename}/START>"
        $writer.WriteLine($startTag)
        $currentLine++ # 1 ligne pour le start tag

        # Definition de la ligne de debut du contenu
        $startLineNum = $currentLine + 1
        $endLineNum = if ($numLines -gt 0) { $startLineNum + $numLines - 1 } else { $startLineNum - 1 }

        # 2. Ecriture du contenu ligne par ligne
        foreach ($line in $lines) {
            $writer.WriteLine($line)
            $currentLine++
        }

        # 3. Ecriture de la balise de fin (<END/NOM>)
        $endTag = "<END/${filename}>"
        $writer.WriteLine($endTag)
        $currentLine++ # 1 ligne pour le end tag

        # Enregistrement dans l'index
        $indexData[$filename] = [ordered]@{
            "start_line" = $startLineNum
            "end_line"   = $endLineNum
        }

        Write-Host "Traite : $filename (Lignes $startLineNum a $endLineNum)" -ForegroundColor Green
    }

    if ($indexData.Count -eq 0) {
        Write-Host "Aucun fichier *.log traite : le fichier combine ne contiendra qu'un index vide." -ForegroundColor Yellow
    }

    # 4. Integration de l'index JSON a la fin du fichier combine
    $writer.WriteLine("<INDEX/START>")
    $currentLine++

    $jsonOutput = $indexData | ConvertTo-Json -Depth 10
    foreach ($jsonLine in ($jsonOutput -split "`r?`n")) {
        $writer.WriteLine($jsonLine)
        $currentLine++
    }

    $writer.WriteLine("<INDEX/END>")
    $currentLine++

    Write-Host "Index integre avec succes dans le fichier !" -ForegroundColor Cyan
}
finally {
    $writer.Close()
}

Write-Host "`nFusion et indexation terminees avec succes ! ($($indexData.Count) fichier(s) combine(s))" -ForegroundColor Cyan
Write-Host "Fichier unique genere : $outputFilename"
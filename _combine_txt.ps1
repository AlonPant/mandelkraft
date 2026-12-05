$outputFilename = "corpus_combine_txt.txt"

$indexData = [ordered]@{}
$currentLine = 0 # Nombre total de lignes écrites dans le fichier combiné

$outputPath = Join-Path (Get-Location) $outputFilename
$utf8NoBOM = [System.Text.UTF8Encoding]::new($false)

# Utilisation d'un StreamWriter pour l'écriture performante en UTF-8 sans BOM
$writer = [System.IO.StreamWriter]::new($outputPath, $false, $utf8NoBOM)

try {
    # Parcourir tous les fichiers .log du dossier courant (triés par ordre alphabétique)
    # On s'assure d'exclure le fichier de sortie s'il existe déjà
    $txtFiles = Get-ChildItem -Filter "*.txt" | Where-Object { $_.FullName -ne $outputPath -and $_.Name -notlike "*index_global*" } | Sort-Object Name

    foreach ($file in $txtFiles) {
        $filename = $file.Name

        try {
            # Lecture de toutes les lignes proprement sans les pièges du -split
            $lines = [System.IO.File]::ReadAllLines($file.FullName, $utf8NoBOM)
        } catch {
            Write-Host "Erreur de lecture pour ${filename}: $_" -ForegroundColor Red
            continue
        }

        $numLines = $lines.Length

        # 1. Écriture de la balise de début (<NOM/START>)
        $startTag = "<${filename}/START>"
        $writer.WriteLine($startTag)
        $currentLine++ # 1 ligne pour le start tag

        # Définition de la ligne de début du contenu
        $startLineNum = $currentLine + 1
        $endLineNum = if ($numLines -gt 0) { $startLineNum + $numLines - 1 } else { $startLineNum - 1 }

        # 2. Écriture du contenu ligne par ligne
        foreach ($line in $lines) {
            $writer.WriteLine($line)
            $currentLine++
        }

        # 3. Écriture de la balise de fin (<END/NOM>)
        $endTag = "<END/${filename}>"
        $writer.WriteLine($endTag)
        $currentLine++ # 1 ligne pour le end tag

        # Enregistrement dans l'index
        $indexData[$filename] = [ordered]@{
            "start_line" = $startLineNum
            "end_line"   = $endLineNum
        }

        Write-Host "Traité : $filename (Lignes $startLineNum à $endLineNum)" -ForegroundColor Green
    }

    # 4. Intégration de l'index JSON à la fin du fichier combiné
    $writer.WriteLine("<INDEX/START>")
    $currentLine++

    $jsonOutput = $indexData | ConvertTo-Json -Depth 10
    foreach ($jsonLine in ($jsonOutput -split "`r?`n")) {
        $writer.WriteLine($jsonLine)
        $currentLine++
    }

    $writer.WriteLine("<INDEX/END>")
    $currentLine++

    Write-Host "Index intégré avec succès dans le fichier !" -ForegroundColor Cyan
}
finally {
    $writer.Close()
}

Write-Host "`nFusion et indexation terminées avec succès !" -ForegroundColor Cyan
Write-Host "Fichier unique généré : $outputFilename"
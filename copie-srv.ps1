# Chemin du fichier texte contenant les préfixes (un par ligne)
$txtFilePath = 'C:\Users\Desktop\prefixes.txt'

# Chemin parent des dossiers source sur le serveur A
$basePathSource = '\\SRV\Chemin\source\'

# Chemin réseau du serveur B pour la destination
$destinationRoot = '\\SRV\Chemin\de\destination\'

# Lire tous les préfixes depuis le fichier texte
$prefixes = Get-Content -Path $txtFilePath | Where-Object { $_.Trim() -ne '' }

# Boucle pour chaque préfixe
foreach ($prefix in $prefixes) {
    $trimPrefix = $prefix.Trim()
    # Recherche les dossiers qui commencent par le préfixe
    $matchedFolders = Get-ChildItem -Path $basePathSource -Directory -Filter ($trimPrefix + '*')

    # Traite chaque dossier correspondant
    foreach ($folder in $matchedFolders) {
        $sourceFolder = $folder.FullName
        $destFolder = Join-Path $destinationRoot $folder.Name

        Write-Host "Copie de $sourceFolder vers $destFolder"
        robocopy $sourceFolder $destFolder /MIR /Z /R:3 /W:5

        $srcSize = (Get-ChildItem $sourceFolder -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
        $destSize = (Get-ChildItem $destFolder -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum

        Write-Host ("Taille source : {0:N2} Go - Taille destination : {1:N2} Go" -f ($srcSize/1GB), ($destSize/1GB))

        if ($srcSize -eq $destSize -and $srcSize -ne $null) {
            Write-Host "Suppression du dossier source $sourceFolder"
            Remove-Item $sourceFolder -Recurse -Force
        } else {
            Write-Host "Erreur de copie, dossier source conservé"
        }
    }
}

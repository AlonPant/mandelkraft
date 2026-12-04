# Agent 2 — Réparation des 100 monolithes « gabarit v1.7 » (défaut `_T_` / `Convert-GdMarque`)

> Mission : corriger le défaut racine bloquant des 100 monolithes de la famille
> « gabarit v1.7 » (première ligne `# Copyright (c) 2026 chris.0 - Projet Mandelkrafter`).

## 1. Le défaut (confirmé par inspection)

Ces 100 monolithes contiennent la fonction :

```powershell
function Convert-GdMarque([string]$brut) {
	$Nettoye = $brut.Trim("`r", "`n")
	return $Nettoye.Replace("_T_", [char]9)
}
```

Deux effets destructeurs (documentés dans le README, rubrique « Défaut racine des 300
monolithes 1201-1500 », cause des 475 échecs du 2026-11-20) :

1. les here-strings `$GD_ENTETE_SOURCE` / `$GD_BLOCS_SOURCE` / `$GD_QUEUE_SOURCE` /
   `$GD_TESTGD_SOURCE` ont TOUTES leurs lignes préfixées `_T_` (dont `class_name`, `const`,
   `enum`, `func`, commentaires) ; après `.Replace("_T_", [char]9)`, tout le GDScript se
   retrouve indenté d'une tabulation → `parse error class body` sous Godot ;
2. le `.Trim` supprime le saut de ligne final de chaque section et la concaténation
   `$GD_Complet = (Convert-GdMarque $GD_ENTETE_SOURCE) + (Convert-GdMarque $GD_BLOCS_SOURCE)
   + (Convert-GdMarque $GD_QUEUE_SOURCE)` fusionne les lignes de jonction.

Exemple vérifié dans `mandelkraft/build_mandelkraft_a11ydrillkit.ps1` : 494 occurrences `_T_`,
lignes 56-62 (`_T_# ====...`, `_T_# ai/tools/a11y_drill.gd ...`).

## 2. La correction officielle (niveau gabarit, déjà validée en volet 13)

Remplacer la fonction par la version 5 lignes :

```powershell
function Convert-GdMarque([string]$brut) {
	$Nettoye = $brut.Trim("`r", "`n")
	$Nettoye = $Nettoye -replace "(?m)^_T_", ""
	return $Nettoye.Replace("_T_", [char]9) + "`n"
}
```

- le `-replace "(?m)^_T_"` retire UN SEUL marqueur `_T_` de tête par ligne
  (les tabulations internes codées `_T_` restent converties en tab réel par le `.Replace`) ;
- le `+ "`n"` restaure la fin de ligne avalée par le `Trim` et évite la fusion des jonctions.

## 3. Liste des 100 fichiers concernés

Tous dans `mandelkraft/`, tous reconnaissables à la première ligne
`# Copyright (c) 2026 chris.0 - Projet Mandelkrafter. Licence` :

a11ydrillkit, a11yprofilekit, agentdrillkit, agentpausekit, agentplankit, agentscratchkit,
agenttracekit, alertboardkit, alloclivekit, apexkit, assistaimkit, auditcyclekit,
autopausekit, backtrackkit, biomedrawkit, charterevkit, councilkit, counterregkit,
dampingfieldkit, datefmtkit, demoprojectkit, drawbatchkit, escapevelkit, eventcorrelkit,
fieldblendkit, fontsubsetkit, gctracekit, gravdrillkit, gravitywellkit, gravpaintkit,
guardiankit, healthboardkit, highcontrastkit, hotspotkit, initwizardkit, ioprofilekit,
leveldrillkit, levelgridkit, leveltestkit, levelversionkit, locadrillkit, locafmtkit,
locqauditkit, logquerykit, longevitekit, masseditkit, metricdashkit, narratorkit,
navmeshkit, netprofilekit, obsdrillkit, onehandkit, openroadkit, orbitstabkit,
perfboardkit, perfdrillkit, photosenskit, plugapikit, plugconflictkit, plugdrillkit,
plugguidekit, pluginloaderkit, plugpermkit, plugregistrykit, plugsandboxkit,
plugtemplatekit, plugversionkit, pluralrulekit, profmarkkit, projtemplatekit,
propplacerkit, pseudolockit, rtlguardkit, samplebankkit, scaffoldkit, spawnmarkerkit,
starterdocskit, starterpackkit, stepguardkit, stepverifkit, stewardkit, subgoalkit,
subtitlekit, successionkit, syncpointkit, templatelibkit, termbasekit, terrainsculptkit,
threadparkkit, thrustmodelkit, tidalforcekit, tilemapkit, toolseqkit, touchtargetkit,
tpldrillkit, tplversionkit, traceflowkit, translmemkit, trustcenterkit, usageboardkit
(préfixe `build_mandelkraft_`, suffixe `.ps1`).

Méthode fiable pour les lister : `grep -l "Copyright (c) 2026 chris.0" mandelkraft/*.ps1`.
Contrôle attendu : exactement 100 fichiers, et `grep -l "Convert-GdMarque"` retourne les mêmes.

## 4. Instructions pas à pas

1. Sauvegarder la liste (les .bak individuels sont inutiles : git historise).
2. Appliquer la substitution de la fonction (section 2) aux 100 fichiers, SANS rien changer
   d'autre. Un script Python/PowerShell de remplacement textuel exact suffit ; interdire tout
   autre diff (vérifier par `git diff --stat` que chaque fichier ne gagne/supprime que les
   lignes de la fonction).
3. Vérifier après patch, pour chacun des 100 fichiers :
   - `grep -c 'Nettoye -replace "(?m)\^_T_"'` == 1 ;
   - plus AUCUNE ligne de here-string commençant littéralement par `_T_` hors gabarit
     (les occurrences `_T_` restantes ne doivent exister que dans la fonction elle-même) ;
   - équilibre des here-strings (`^\$[A-Za-z0-9_]+ = @'$` vs `^'@$`) inchangé ;
   - le fichier reste ASCII pur, CRLF (fins de ligne d'origine conservées).
4. Test d'exécution (Windows/PowerShell requis) : exécuter au moins 3 monolithes patchés
   dans un bac à sable et vérifier que le `.gd` produit :
   - ne contient aucune tabulation parasite en tête des lignes `class_name` / `extends` /
     `func` (elles doivent être en colonne 0) ;
   - ne contient aucune ligne fusionnée à la jonction ENTETE/BLOCS/QUEUE
     (chercher `class X extends` collé à une fin de méthode, ou `const` collé à `}`) ;
   - se termine par un unique `\n`.
5. Idéalement, valider le GDScript produit avec un check Godot headless
   (`godot --headless --check-only` ou import du projet de test), au moins sur 1 échantillon.

## 5. Critères d'acceptation

- 100/100 fichiers patchés, `grep -l "Copyright (c) 2026 chris.0" | xargs grep -L
  'Nettoye -replace "(?m)\^_T_"'` vide.
- Zéro modification hors de la fonction dans le diff.
- Échantillon exécuté produit un GDScript parsable (validation Godot headless ou équivalent).

## 6. Ne pas faire

- Ne pas « réindenter » le GDScript à la main ni toucher aux here-strings.
- Ne pas confondre avec la famille « socle v6.0 volet 14 » (inline, sans Convert-GdMarque,
  sans marqueur `_T_`) : l'audit du gabarit v1.7 produit des FAUX POSITIFS sur cette famille
  (self_test absent, harnais absent, 2 occurrences `:=` de self-check PowerShell) — ne pas
  « corriger » sur sa foi (avertissement du README).
- Ne pas toucher aux chemins d'écriture (Agent 3) ni aux collisions de classes (Agent 4).

## 7. Coordination

- Agent 1 : ces 100 fichiers restent dans le corpus (ils sont indexés) ; seule la fonction
  change.
- Agent 6 : mettre à jour `_corriger_mandelkraft.ps1` pour intégrer ce correctif comme
  « Phase E » automatisable (idempotent, marqueur présent → sauter).

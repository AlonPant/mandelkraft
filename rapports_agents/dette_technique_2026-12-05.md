# Dette technique et etat des pull requests - 2026-12-05

Statut : rapport d'analyse, non valide par les auteurs des PR.
Sources : metadonnees GitHub de la branche main (commit 4c7927b, 2026-12-05 15:31 UTC), corps et diffs des PR #30, #39 et #40, sorties de validateurs citees dans les PR, messages de commit.
Convention du depot : texte ASCII pur, sans accents, conforme au modele de PR.

## 1. Etat du depot

- main contient 110 parties `projet_mandelkraft_part_N.txt` (environ 0,44 Go au total) et un index global (1,6 Mo), versionnes a la racine.
- 20 191 monolithes dans le dossier `mandelkraft/` (chiffre donne par le validateur dans la PR #30).
- 11 scripts a la racine (9 `.ps1`, 2 `.bat`). `_mandelkraft_fusion.ps1` et `_renamer_mandelkraft.ps1` d'apres le suivi, n'ont pas bouge sur main depuis la v2.9 ; leurs versions v3.4 et v4 sont en brouillon (PR #36 et #37, agent 6).
- CI (`.github/workflows/ci.yml`) : job "Coherence parts / index / monolithes" (garde de corpus et balayage des secrets) et job "Banc de tests Godot 4.7 headless" (import et 153 tests).
- Pull requests : 18 fusionnees entre 13:06 et 15:31 UTC ; 12 ouvertes, dont 6 brouillons (#31, #32, #34, #36, #37, #41) et 6 pretes (#30, #33, #35, #38, #39, #40).
- Issues ouvertes : aucune. Rien n'est donc a assigner au Coding Agent.

## 2. Revue des PR ouvertes

| PR | Objet | Etat | CI | Avis |
| --- | --- | --- | --- | --- |
| #30 | Validateur : -KitDir relatif | prete, fusion propre | verte | Fusionner. Verifier qu'une copie du validateur dans le kit n'a pas besoin du meme correctif (DT-05). |
| #39 | StrictMode : 1 242 monolithes | prete, fusion propre | verte | Fusionner en priorite : elle bloque l'installation. 1 307 fichiers modifies, donc la fusionner tot limite les conflits avec les volets. |
| #40 | Validateur round-trip parts / kit | prete | verte | Corriger avant fusion (voir 2.2). |
| #38 | README : chaine d'outils | prete | non verifiee | Conflit probable avec #40 sur README.md : fusionner l'une, puis mettre l'autre a jour. |
| #33 | LIVRAISON : document de livraison | prete | non verifiee | Non relue. A relier a une checklist de deploiement avant tout tag. |
| #35 | Correcteur v2.1 | prete | non verifiee | Non relue. |
| #31, #34, #41 | Volets 256 a 258 | brouillons | non verifiee | Attendre la fusion de #39, puis mettre les branches a jour. #34 est empilee sur la branche de #31. |
| #32 | Resume de la part 1 et validateur v1.2 | brouillon | non verifiee | Non relue. |
| #36, #37 | Fusionneur v3.4, Renommeur v4 | brouillons | non verifiees | Chantiers de l'agent 6 : ne pas y toucher. Relire quand ils sortent du brouillon. |

### 2.1 PR #30 (validateur, -KitDir relatif)

Correctif juste : `Resolve-Path` est appele avec `-ErrorAction SilentlyContinue`, la nullite est testee, un message clair est affiche et le script sort avec le code 2. Le chemin est ensuite converti avec `ProviderPath`. Le corps de la PR donne une execution complete (0 erreur, 55 s). Point a verifier : le depot contient des copies racine et kit des scripts (commit "copies racine et kit resynchronisees", PR #25), alors que la PR ne modifie que la copie racine.

### 2.2 PR #40 (validateur round-trip) : corrections demandees

1. Couverture silencieuse. `chemin_kit` ne resout que les noms contenant `/` ou correspondant a `build_mandelkraft_*.ps1`. Tout autre bloc `[START/x]` est ignore sans erreur ni compteur, alors que la docstring annonce que chaque bloc correspondant a un monolithe est verifie. Proposition : compter et afficher les blocs non resolus (par exemple "blocs non resolus : N"), ou restreindre la docstring. A trancher sur le corpus reel.
2. Code mort : `RE_END` est defini mais jamais utilise (la fermeture est comparee a la chaine exacte).
3. Double erreur : si `lire_texte` echoue (fichier non UTF-8), l'erreur est signalee, puis "contenu divergent" est aussi leve. Un `continue` apres l'echec evite ce bruit.
4. Temps d'execution : le validateur lit environ 0,44 Go a chaque PR. Non mesure ; a surveiller.
5. Conflit probable sur README.md avec la PR #38.

### 2.3 PR #39 (StrictMode)

Diagnostic exact : sous `Set-StrictMode -Version Latest`, `Verifier-MonoKraft` renvoie `$null` pour un tableau de defauts vide (deroulage PowerShell), et `$DefautsMono.Count` leve une erreur. Le correctif `@($DefautsMono).Count` est l'idiome standard. Le corps de la PR documente la verification : corpus coherent, 6 221 monolithes identiques octet pour octet a leur bloc de partie, parse PowerShell 6 221 / 6 221, execution d'un echantillon multi-familles en code 0.
Limites : aucune verification StrictMode n'est faite en CI (DT-03). L'extracteur reecrit deja le site d'appel avec `@()` : les deux correctifs coexistent sans conflit, ce qui merite d'etre documente.

## 3. Dette technique (par priorite)

| ID | Niveau | Constat | Risque | Action proposee | Decision requise |
| --- | --- | --- | --- | --- | --- |
| DT-01 | Critique | Corpus duplique : 110 parties (environ 0,44 Go) reconstruites a partir de 20 191 monolithes. Un correctif de monolithe oblige a resynchroniser des parties ; #39 touche 1 307 fichiers. | Revues impossibles, conflits en chaine, depot de plus en plus lourd. | Definir `mandelkraft/` comme seule source de verite. Generer les parties en CI (artefact) ou les sortir du depot (Git LFS si elles doivent rester). | Oui : choix d'architecture |
| DT-02 | Critique | Gabarit duplique : le meme defaut (garde `.Count`) touchait 1 242 monolithes. | Un correctif = des centaines de fichiers ; divergence entre copies. | Un gabarit unique et un generateur versionne. Les monolithes deviennent des sorties. | Oui |
| DT-03 | Elevee | Aucun test PowerShell en CI : le bug StrictMode a ete trouve par une reinstallation manuelle. | Regressions silencieuses. | Job CI `pwsh` qui lance `_valider_mandelkraft.ps1 -SansImportGodot` (environ 55 s) sous `Set-StrictMode -Version Latest`, plus un echantillon de kits. | Non |
| DT-04 | Elevee | Validateur round-trip : couverture partielle et silencieuse (voir 2.2). | Fausse impression de couverture. | Compter les blocs non resolus ; etendre le mapping ou le documenter. | Non |
| DT-05 | Moyenne | Scripts en double (racine et kit). | Divergence silencieuse. | Une seule source, copie generee. | Non |
| DT-06 | Moyenne | Versions dans les noms de fichiers (`_valider_...`, `_renamer_mandelkraft.ps1` en v4 en brouillon, etc.). | Confusion sur la version en vigueur. | Fichier VERSION ou dossier `outils/` ; noms stables. | Non |
| DT-07 | Moyenne | La CI telecharge Godot 4.7.2-stable a chaque execution (message du commit f442c99). Verification de somme non confirmee. | Duree de CI, dependance a un telechargement externe. | Cache et verification SHA256 (a verifier dans ci.yml). | Non |
| DT-08 | Moyenne | `ci.yml` modifie en parallele par plusieurs agents (conflits a 14:59 et 15:18 UTC, voir le post-mortem). | Regressions sur la CI. | Un seul proprietaire du workflow ; PR courtes ; lint du workflow (actionlint). | Non |
| DT-09 | Moyenne | Backlog : 12 PR ouvertes dont 6 brouillons ; #34 est empilee sur #31. | Conflits, travail perime. | Limiter le travail en cours, fusionner par lots, mettre les branches a jour. | Non |
| DT-10 | Faible (securite) | Une adresse e-mail personnelle apparait dans l'historique des commits de l'auteur du depot. Le compte a un depot public, donc ce depot est probablement public. | Exposition de donnees personnelles. | Verifier la visibilite. Reglage GitHub de confidentialite de l'e-mail pour les futurs commits. Ne pas reecrire l'historique sans decision. | Oui |
| DT-11 | Faible | Le skill godot-4-7-dev cible 4.7.1 stable (verifie au 2026-11-20), alors que la CI epingle 4.7.2-stable. | Skill desynchronise. | Verifier la version stable officielle, puis mettre a jour la version cible et la section de compatibilite du skill. | Non |

## 4. Plan d'action propose (ordre)

1. Fusionner #30 puis #39 (pretes, CI verte).
2. Corriger #40 (points 1 a 3 de 2.2), la fusionner ; fusionner #38 et mettre a jour #40 (ou l'inverse).
3. Mettre a jour #31, #34 et #41 sur main apres #39 (conflits attendus sur les parties).
4. Trancher DT-01 et DT-02 : bloquant pour la suite des volets.
5. Ajouter le job CI StrictMode (DT-03).
6. Relire #33 et #35 ; relier #33 a une checklist de deploiement avant tag.
7. Laisser l'agent 6 finir #36 et #37 ; relecture a la sortie du brouillon.

## 5. Limites de ce rapport

- Le contenu des fichiers n'est pas lisible via l'API GitHub dans cet environnement (erreur "malformed Git blob SHA"). L'analyse s'appuie sur les diffs de PR, les messages de commit et les listings.
- Les ecritures GitHub sont refusees (403) pour le connecteur utilise : aucune PR, revue ou fusion n'a ete faite depuis cet environnement.
- Aucune execution locale (ni Godot ni pwsh dans le conteneur) : les chiffres de tests viennent des PR et de la CI.

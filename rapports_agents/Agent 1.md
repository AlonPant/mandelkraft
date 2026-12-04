# Agent 1 — Purge des orphelins, doublons et intégrité du corpus

> Mission : nettoyer le dépôt de tout artefact orphelin ou obsolète, vérifier l'intégrité
> index ↔ disque ↔ sources, sans toucher au contenu des monolithes (périmètres des Agents 2 à 6).

## 1. Contexte projet

Mandelkrafter (« Mandelkraft ») est un IDE Godot 4 autonome (clone d'Antigravity) construit par
des « monolithes » PowerShell `build_mandelkraft_*.ps1` qui installent du GDScript dans le
répertoire cible `mandelkraft/`. Le dépôt contient :

- `mandelkraft/` : 18 925 fichiers `.ps1` extraits + 2 `.md` ;
- `projet_mandelkraft_part_1.txt` … `part_100.txt` : les sources compactées au format
  `[START/nom_fichier] … [nom_fichier/END]` ;
- `projet_mandelkraft_index_global.txt` : index (18 924 entrées, parties 1 à 100) ;
- 8 scripts d'outillage PowerShell à la racine.

L'extraction (voir `_mandelkraft_extractor_log.txt`, « simulation extracteur v2.8 ») a produit
18 925 fichiers, 0 doublon, 0 bloc non fermé : la continuité des sources est BONNE.

## 2. Constats (preuves vérifiées)

### 2.1 Orphelin critique : `build_mandelkraft_base - Copie.ps1`
- Fichier présent dans `mandelkraft/` et dans les sources, mais ABSENT de l'index global.
- C'est une copie Windows (« - Copie ») de `build_mandelkraft_base.ps1` correspondant à la
  version AVANT correctif v2.0 : ses classes internes contiennent les payloads bruts de
  `project.godot`, `export_presets.cfg`, `mod.json` et du lanceur ollama (GDScript non
  parsable), alors que `build_mandelkraft_base.ps1` contient le correctif
  `MANDELKRAFT-CORRECTIF-V2.0`.
- **Gravité maximale** : `Write-FileUtf8` n'écrase jamais un fichier existant, et
  `_install_mandelkraft.ps1` v2.4 exécute « TOUS les build_mandelkraft_*.ps1 par ordre
  alphabétique ». Or `build_mandelkraft_base - Copie.ps1` trie AVANT
  `build_mandelkraft_base.ps1` (l'espace précède le point) : la copie CORROMPUE serait
  installée la première et bloquerait définitivement le socle corrigé.

### 2.2 Fichiers .md de `mandelkraft/`
- `mandelkraft/last_instruction.md` : fichier VIDE (1 octet). Créé par le commit
  « Create last_instruction.md ». Orphelin sans contenu : à supprimer ou à remplir.
- `mandelkraft/apprentissage_mandelkraft.md` : copie byte-à-byte du `README.md` racine
  (même empreinte MD5 `86a9fbfc1615abb191f66debcf52adb7`, 87 663 octets). Doublon de
  documentation : à supprimer, ou à remplacer par un vrai contenu d'apprentissage.

### 2.3 Intégrité index ↔ disque ↔ sources (état sain, à re-vérifier après corrections)
- Index : 18 924 entrées, parties 1 à 100, correspondance exacte avec les blocs des
  `part_*.txt` (0 écart) et avec les 18 924 `.ps1` hors Copie.
- Les 3 blocs d'en-tête par partie (`PROJECT_CONTEXT`, `INDEX_SUMMARY`, `AI_STRATEGY`,
  100 × 3 = 300) sont normaux : l'extracteur doit les ignorer.
- Anomalie bénigne connue : l'extracteur v2.8 lit aussi `projet_mandelkraft_index_global.txt`
  comme s'il était compacté et journalise « ATTENTION : aucun bloc .ps1 ferme »
  (voir `_mandelkraft_extractor_log.txt`). Détail d'outillage traité par l'Agent 6.

### 2.4 Doublon bénin à documenter (ne PAS supprimer)
- `addons/mandelkrafter/scnegen/host_refcounted.gd` est écrit par les 10 monolithes
  `build_mandelkraft_scnegen1kit.ps1` … `scnegen10kit.ps1` avec un contenu IDENTIQUE
  (hash MD5 du here-string : `671fa151f7` pour les 10). C'est un hôte universel voulu par
  conception ; le « premier arrivé gagne » est inoffensif ici. Le documenter dans le README
  plutôt que « corriger ».

### 2.5 Pollution « version »
- 101 numéros de version distincts en première ligne des monolithes (v18b-1046, v9-826,
  v6-63, 11108, etc.). Ne pas tenter d'unifier à la main ; juste inventorier dans le rapport
  final (les versions par famille sont décrites dans les fichiers des Agents 2, 3 et 5).

## 3. Instructions pas à pas

1. Supprimer `mandelkraft/build_mandelkraft_base - Copie.ps1` (git rm). Vérifier avant que
   `build_mandelkraft_base.ps1` contient bien le marqueur `MANDELKRAFT-CORRECTIF-V2.0`
   (il le contient à ce jour).
2. Supprimer `mandelkraft/last_instruction.md` (vide) — ou le remplir si l'utilisateur
   préfère le conserver ; dans tous les cas ne pas laisser un fichier vide committé.
3. Supprimer `mandelkraft/apprentissage_mandelkraft.md` (copie du README) — ou le remplacer
   par un contenu distinct après validation de l'utilisateur.
4. Re-vérifier l'intégrité après suppression :
   - nombre de `.ps1` dans `mandelkraft/` == 18 924 ;
   - chaque `.ps1` présent dans `projet_mandelkraft_index_global.txt` et réciproquement ;
   - aucun bloc `[START/...]` des `part_*.txt` orphelin.
5. Ne PAS modifier les sources `projet_mandelkraft_part_*.txt` ni l'index (ils sont la
   source de vérité historique). Si l'utilisateur veut des sources purgées, le proposer
   séparément (la Copie existe dans les sources aussi — bloc
   `[START/build_mandelkraft_base - Copie.ps1]`).
6. Documenter dans le README la liste des artefacts supprimés et la règle
   « le premier monolithe exécuté gagne, aucun écrasement ».

## 4. Critères d'acceptation

- `ls mandelkraft/*.ps1 | wc -l` == 18 924.
- Aucun fichier avec « - Copie » dans le nom, aucun fichier vide.
- Script de vérification (Python ou PowerShell) confirmant index == disque == blocs des parts.
- Le README mentionne les suppressions et la règle first-wins.

## 5. Ne pas faire

- Ne pas toucher au contenu des monolithes (Agents 2 à 5).
- Ne pas modifier `_install_mandelkraft.ps1` ni l'extracteur (Agent 6).
- Ne pas supprimer les 10 `scnegen*kit` ni `host_refcounted.gd` (doublon voulu).

## 6. Coordination

- Agent 6 exclura par sécurité tout nom contenant « - Copie » du chaînage ; la suppression
  physique reste ta responsabilité (Agent 1).
- Agent 4 s'appuie sur ta purge : la collision `ai/core/base.gd` disparaît avec la Copie.

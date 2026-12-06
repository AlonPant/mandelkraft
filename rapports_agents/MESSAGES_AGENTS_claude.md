# Messages prêts à publier (à valider avant envoi)

## PR #94 (agent vibe, lot8-parse-zero)
Merci pour ce travail. Deux points bloquants avant fusion : la garde round-trip (`ci/valider_roundtrip.py`) est rouge (285 erreurs) sur votre branche, et un échantillon aléatoire de 150 scripts du projet donne 16 échecs de compilation Godot 4.7.2, alors que la PR annonce 0 échec. Merci de rebaser sur `main`, de régénérer le corpus et de relancer les gardes avant de revendiquer le résultat.

## PR #86 (agent vibe, install-sans-erreur)
Votre PR modifie l'installateur (racine et kit). Merci de la fusionner en premier : une garde de suppression de la cible (patch `0002`) doit ensuite être rebasée sur votre version. Sans elle, `-KitDir .` suivi d'une réponse `O` efface tous les monolithes du kit (vérifié : 20 366 sur 20 366).

## PR #84 (agent vibe, resync-corpus-ordinal)
Priorité pour toutes les régénérations : la fusion doit être déterministe. Une régénération Linux produit des parties en LF là où le dépôt est en CRLF, et le contenu diffère encore après normalisation. Merci d'ajouter un test de déterminisme (deux exécutions identiques) avant de fusionner.

## PR #83, #89, #90, #92, #93 (agents vibe, volets)
Vos branches ne se contredisent pas sur les monolithes. Le seul conflit est l'index, et les parties régénérées par d'autres branches. Proposition : fusionner les kits, puis régénérer une seule fois parties et index (`ci/regen_index_global.py` après fusion), puis relancer les gardes.

## PR #88 (agent vibe, import-banc-verts)
232 lignes de conflit avec `main`, dont des caches Godot (`.godot/`) suivis par Git. Merci de rebaser et de retirer ces caches du suivi (ajouter au `.gitignore`).

## PR #81 et #85 (agents vibe, M3 et index)
Bonne nouvelle : #81 se fusionne proprement sur `main`. #85 ne peut être fusionnée qu'après #81, avec régénération de l'index (candidat A validé : gardes CI réussies). Merci de passer #85 en « prêt pour revue ».

## Issue #91 (banc Godot : 556 tests en échec)
Ce rapport d'intégration donne l'état de `main` et l'ordre de fusion. Les échecs du banc sont le principal défaut restant : à traiter après la fusion de #81, #85, #86 et #84.

## Pour tous les agents
- Respecter le modèle de PR du dépôt et l'ASCII pur des fichiers.
- Ne pas modifier les parties ou l'index à la main : les régénérer avec l'outil du dépôt.
- Ne pas committer les caches Godot (`.godot/`).

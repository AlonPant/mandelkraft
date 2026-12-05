# Politique de securite

## Versions supportees

Le projet est livre en une seule branche (`main`) ; seule la derniere version
de `main` est supportee. Les elements sensibles du socle :

| Composant | Version | Support |
| --- | --- | --- |
| Fusionneur / renommeur du corpus (`_mandelkraft_fusion.ps1`, `_renamer_mandelkraft.ps1`) | v3.4 / v4 | oui |
| Extracteur (`_mandelkraft_extractor.ps1`) | v3.0 | oui |
| Correcteur (`_corriger_mandelkraft.ps1`) | v2.1 | oui |
| Installateur (`_install_mandelkraft.ps1`) | v3.0 | oui |
| Validateur (`_valider_mandelkraft.ps1`) | v1.2 | oui |
| Gestion multi-comptes IA (`outils/gestion_comptes_ia.ps1`) | v1.1+ | oui |
| Runtime cible (Godot) | 4.7 | oui |
| PowerShell hote | 5.1 et 7.x | oui |

## Signaler une vulnerabilite

Utilisez les rapports de securite prives de GitHub
(Security > Report a vulnerability) plutot qu'une issue ou une pull request
publique. Merci d'inclure : le fichier ou l'outil concerne, les etapes de
reproduction, l'impact reel (secret expose, corruption de corpus, execution
non souhaitee) et, si possible, un correctif propose.

## Regles de secrets du depot

- Aucun jeton, cle d'API, cookie ou cle privee ne doit etre committe. Le
  gestionnaire multi-comptes IA (`outils/gestion_comptes_ia.ps1`) applique
  cette regle par conception : le registre `outils/comptes_ia.json` ne garde
  que le NOM des variables d'environnement, jamais leur valeur ; les fichiers
  locaux (`comptes_ia.json`, `_etat_comptes_ia.json`, `_dernier_compte_ia.txt`,
  `_rapport_comptes_ia.csv`) sont hors depot (`.gitignore`).
- Le CI balaie chaque push et pull request avec `ci/balayer_secrets.py`
  (motifs ghp_/github_pat_/gho_, sk-, sk-ant-, AKIA, AIza, xox, cles privees).
  Un balayage positif bloque la fusion jusqu'a purge.
- Si un secret a ete compromis : revoquez-le immediatement chez le fournisseur
  AVANT toute autre action, puis purgez l'historique si necessaire.

## Integrite du corpus

Le corpus miroir (`projet_mandelkraft_part_1..111.txt` + index global) est
garde par `ci/valider_corpus.py` (coherence parts / index / monolithes ligne a
ligne). Toute modification des parts ou de l'index doit passer par la chaine
d'outils (fusionneur, renommeur, correcteur) et non par edition manuelle, et
faire l'objet d'une pull request verte (corpus coherent + balayage secrets).

## Deploiements et execution IA en ligne

- Les commandes d'agents IA en ligne s'executent avec les jetons de
  l'environnement local uniquement ; `verifier` (gestion multi-comptes) doit
  passer avant une session d'execution.
- Respectez les limites de chaque compte (rpm/rpd) : `choisir` rend un compte
  eligible, `enregistrer-usage` comptabilise chaque requete effectuee.
- Aucun processus du projet ne doit exposer de port au-dela de la machine
  locale ; le pont Godot/Orchestrator communique en local.

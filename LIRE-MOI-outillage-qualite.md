# Garde de qualite statique du projet Godot

Ce que c'est : un controle Python (stdlib seule) complementaire de ci/valider_projet.py (PR 69). Il detecte des defauts que la garde existante ne voit pas, car elle verifie seulement que les fichiers existent.

Constats (categories Q1 a Q6) :
- Q1 : stubs du socle (marqueur "stub du socle" sur un autoload) et petits fichiers de service (moins de 300 octets sous servers/ ou addons/).
- Q2 : caracteres non ASCII dans un .gd (AGENTS.md, regle 2).
- Q3 : indentation par espaces (le projet utilise des tabulations).
- Q4 : operateur := dans un .gd (regle du projet, meme dans une chaine).
- Q5 : retour chariot isole (CR sans LF), que Godot rejette.
- Q6 : fichier .gd vide (AGENTS.md, regle 6).

Usage :
```
python3 ci/valider_qualite_projet.py --racine .
python3 ci/valider_qualite_projet.py --racine . --strict
cd ci && python3 -m unittest tests_valider_qualite_projet
```
Mode souple par defaut (code 0), mode strict (code 1), projet absent (code 2).

Branchement CI, a faire APRES la fusion de la PR 69 (ci.yml est modifie par cette PR, d'ou l'absence de modification ici). Ajouter ce bloc dans le job coherence, juste apres l'etape « Garde statique du projet Godot (mode souple) » :

```yaml
      - name: Garde qualite statique du projet Godot (mode souple)
        run: python3 ci/valider_qualite_projet.py --racine .
```

Passage en bloquant : quand les constats connus sont soldes, remplacer la ligne de commande par `python3 ci/valider_qualite_projet.py --racine . --strict`.

Limites connues : les seuils (300 octets, marqueur) sont des heuristiques ; un petit fichier legitime peut etre signale. Le controle ne lit pas les monolithes : les corrections se font toujours dans le monolithe source, jamais dans le fichier genere.

Verification faite : 12 tests unitaires OK ; ASCII pur ; demonstration sur arborescence synthetique (demo-sortie.txt) ; git am reussi sur une base de test vide.

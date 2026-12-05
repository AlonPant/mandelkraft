# Livraison Mandelkraft 19101-25100

Projet finalise : clone d'Antigravity sous Godot 4.7, genere integralement par des
monolithes PowerShell a partir des fiches sources des volets 192-251 (6000 kits).

## Contenu livre

| Element | Valeur |
| --- | --- |
| Monolithes generateurs (`mandelkraft/build_mandelkraft_*.ps1`) | 20 366 |
| Miroir round-trip (`projet_mandelkraft_part_1..111.txt` + index global) | 111 parts |
| Volets sources (`volets/`, `sources/fiches_192_251.txt`) | 60 volets (192 a 251) |
| Classes GDScript suivies dans le depot | 1 088 (`class_name` uniques ; les scripts generes a l installation s y ajoutent) |
| Scripts du projet suivis dans le depot | 12 616 `.gd` (les `scripts_generated` produits a l installation s y ajoutent) |
| Scenes auto-generees (`scenes_generated/`) | 1 `.tscn` par script, produites a l installation (hors depot) |
| Tests du projet (`tests/*_test.gd`) | 1 087 |
| Standard | r3 : 25 tests par monolithe, garde D1 triple, GDScript ascii pur |

## Etat des validations

- Installateur (`mandelkraft/_install_mandelkraft.ps1 -Auto`) : fin de banniere
  attendue `INSTALL TERMINEE : N reussi(s) / N execute(s), 0 echec, 0 saute(s)`.
- Harnais de validation (`_valider_mandelkraft.ps1 -KitDir mandelkraft`) :
  `VALIDATION REUSSIE : 0 erreur, 0 avertissement(s)` (7 familles de controles,
  dont la coherence des scenes generees).
- CI GitHub Actions (`Validation corpus`) a chaque push et pull request :
  coherence parts / index / monolithes (Python), balayage des secrets,
  import headless Godot 4.7 et banc de tests `res://tests`.

## Prise en main

```powershell
# installer le projet Godot 4 dans mandelkraft/mandelkraft/
pwsh -NoProfile -ExecutionPolicy Bypass -File mandelkraft/_install_mandelkraft.ps1 -KitDir mandelkraft -Auto

# valider le corpus et le projet installe
pwsh -NoProfile -ExecutionPolicy Bypass -File _valider_mandelkraft.ps1 -KitDir mandelkraft
```

Puis ouvrir `mandelkraft/mandelkraft` dans Godot 4.7 (gl_compatibility) et lancer
`main.tscn` (F5). Ollama est optionnel (l'ide le lance seul si absent).
Export preset : `export_builds/project/mandelkraft_project.zip`.

Voir le README pour l'architecture complete, les conventions du corpus (standard r3)
et l'outil de gestion multi-comptes IA (`outils/gestion_comptes_ia.ps1`).

# Mandelkraft IDE v6

IDE agentique local : godot 4 + ollama (cloud saga en option), sans java, 100 pourcent gratuit.

## Demarrage
1. Ouvrir le dossier du projet dans godot 4.7 et lancer la scene principale (f5).
2. Le statut doit passer a : ollama en ligne (le serveur est lance automatiquement s il ne repond pas).
3. Secours manuel : servers/ollama/start_ollama.bat.

## Onglets
- agent : console de l agent principal, flux du modele en direct (limite par tour a 500 caracteres).
- editeur : arborescence res://, editeur gdscript colore, verification headless, differences cote a cote.
- apercu : shader canvas_item en direct.
- export : windows, linux, web, macos, projet source (.zip independant ouvrable dans godot).
- mission : orchestration multi-agents (architecte decoupe, codeurs en parallele, testeur valide), tree des agents en temps reel.
- memoire : souvenirs durables, contexte permanent injecte dans chaque tache, bilans archives.

## Commandes (barre du haut)
- /export <windows|linux|web|macos|project>
- /stop : interrompt la tache en cours
- /model <nom> : modele actif (gemini-... pour le cloud)
- /turns <n> : plafond de tours de l agent
- /files : onglet editeur + relecture de l arborescence
- /ollama : recharge la liste des modeles locaux
- /mission <objectif> : lance une mission multi-agents
- /missionstop : interrompt la mission
- /mem : liste des souvenirs durables
- /saga <cle> : enregistre la cle d api cloud (ou variable d environnement SAGA_API_KEY)
- /tests : execute le banc de tests headless (res://tests/, fichiers *_test.gd)
- /ws <nom> ou /ws off : workspace isole pour l agent (workspace/subproject_lab/)
- /symbols <chemin> : symboles d un fichier gdscript
- /deps : carte des dependances du projet
- /rename <ancien> <nouveau> : renommage global d un symbole
- /graph : fenetre du graphe de raisonnement des bilans (noeuds deplaces a la souris)
- /perf <eco|equilibre|performance|auto> : mode de ressources (tours de l agent, parallelisme ollama, garde des modeles ; auto surveille la ram)
- /img type=noise|gradient|damier|halo size=256 seed=7 palette=neon|foret|feu|sable|gris : image procedurale png (apercu, res://ai_works/images/)
- /diffview <ancien> <nouveau> : fenetre de differences colorees cote a cote (vert = ajout, orange = suppression, numeros reels de chaque cote, appui sur DiffEngine)
- /debug : fenetre de diagnostic (audit statique des .gd du projet : ascii, walrus, indentation ; memoire, fps, pid)
- /spell <fichier> : orthographe des commentaires d un .gd ou d un .md (dictionnaire francais integre, suggestions) ; /spell add <mot> enrichit le dictionnaire personnel ; /spell dico affiche son etat
- /prefs : panneau de preferences (taille de police, plafond de tours, mode de ressources, synthese vocale) persistees dans user://ia/preferences.cfg
- /patchvis <fichier> <patch> : previsualisation coloree cote a cote d un patch unifie standard @@ (aucune ecriture ; TOOL apply_unified pour appliquer, sauvegarde prealable + refus integral si le contexte differe)
- /plan : fenetre du plan de taches persistant (artefact de confiance depose par l agent via TOOL plan_set) ; /plan add <texte>, /plan done <n>, /plan clear (purge des taches terminees)
- /snip : bibliotheque de snippets reutilisables (fenetre de liste, tags et tailles) ; /snip <nom> affiche le code d un fragment ; /snip search <mot> recherche par nom ou tag (l agent alimente le coffre via TOOL snip_add)
- /hist : historique persistant des commandes (fleches haut/bas pour naviguer depuis la ligne de commande, Tab pour completer) ; /hist clear vide l historique
- /store : etat global (CoreStore, autoload mandelkraft) ; /undo / redo : piles d annulation / retablissement globales ; /watch : surveillance des .gd (debounce, verification toutes les 2 s, /watch off pour arreter) ; /detach : console detachable dans une fenetre native (fermez pour rattacher)
- barre de menus (haut de fenetre) : Outils (tests, graphe, perf, image, diagnostic, orthographe, preferences) et Aide (documentation embarquee)
- barre d etat (bas de fenetre) : progression de la tache en cours + estimation de duree min / max / moyenne des dernieres taches
- bouton differences (editeur) : compte exact ajouts/suppressions + patch unifie affiche

## Tests
Chaque module ajoute ses fichiers *_test.gd dans res://tests/ ; chaque methode test_ renvoie une chaine vide si elle passe. TOOL run_tests les execute tous et les echecs reinjectent dans la boucle de correction de l agent.

## Diagnostics
- final_log.txt (racine du projet en edition) : journal de session complet.
- project_final_log.txt : vie du projet (serveur, taches, missions).
- user://ia/souvenirs/ : memoire persistante (contexte permanent, bilans).

## Exports
Les presets reels (windows, linux, web, macos) compilent via godot --headless ; le preset project empaquette le projet source en zip. Aucune plateforme fictive dans export_presets.cfg.
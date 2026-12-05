# Mandelkraft AI Context (v6)

## Moteur et autonomie
- Agent principal : plan -> execution d outils -> verification, 60 tours par defaut (plafond 15250, reglable par /turns).
- Missions multi-agents : architecte (decoupage) -> codeurs en parallele -> testeur (validation). Onglet mission ou /mission <objectif>.
- Backend local : ollama (http://localhost:11434, lance automatiquement si absent).
- Backend cloud : api google gemini quand le modele actif commence par "gemini" (/saga <cle> puis /model gemini-2.0-flash). /models liste le catalogue Gemini connu (gemini-2.0, 2.5, 3.8, 4... ; societe et modeles = Gemini, Saga = connecteur).

## Protocole d outils (une ligne par appel)
- TOOL read_file path=res://...
- TOOL list_files path=res://dossier
- TOOL list_tree path=res://dossier
- TOOL delete_file path=res://chemin
- TOOL check_script path=res://chemin (validation headless)
- TOOL write_file path=res://chemin puis bloc ==DEBUT== ... ==FIN== (fichier integral)
- TOOL apply_patch path=res://chemin puis bloc ==DEBUT== ... ==FIN== contenant un ou plusieurs segments :
  --ANCIEN-- (bloc exact a remplacer) / --NOUVEAU-- (bloc de remplacement) / --FINPATCH--
- TOOL run_tests (banc de tests headless de res://tests/)
- TOOL list_symbols path=res://chemin (classe, fonctions, signaux, variables, constantes)
- TOOL map_deps (carte des dependances gdscript du projet)
- TOOL rename_symbol ancien=X nouveau=Y (renommage global, identifiants alphanumeriques _ uniquement)
- TOOL workspace_set name=nom puis TOOL workspace_list (isole les chemins res:// dans workspace/subproject_lab/<nom>)
- TOOL mem_note cle=nom puis bloc ==DEBUT== ... ==FIN== (souvenir durable dans user://ia/souvenirs/)
- TOOL mem_search requete=mots limite=5 (recherche dans les souvenirs indexes, mots de 3 lettres minimum, resultats classes par score)
- TOOL gen_image path=res://ai_works/images/tex.png type=noise|gradient|damier|halo width=256 height=256 seed=42 palette=neon|foret|feu|sable|gris (image procedurale png, bornes 16 a 1024)
- TOOL export_godot_project source=res://dossier dest=res://export_builds/projet_sources.zip (empaquette un projet godot NON compile en zip de sources, dossier .godot ignore, reimportable dans le gestionnaire de projets)
- TOOL self_apply path=res://addons/mandelkrafter/mandelkrafter.gd puis bloc ==DEBUT== ... ==FIN== avec segments --ANCIEN-- / --NOUVEAU-- (auto-modification de l IDE : sauvegarde horodatee AVANT ecriture, restauration automatique si le patch est refuse)
- TOOL debug_info (audit statique des .gd du projet : caracteres non ascii, walrus, indentation ; rapport memoire / fps / pid)
- TOOL spell_check path=res://fichier.gd (orthographe des commentaires d un .gd ou du contenu d un .md ; dictionnaire francais integre + dictionnaire personnel)
- TOOL apply_unified path=res://fichier puis bloc ==DEBUT== ... ==FIN== contenant le patch unifie standard @@ (contexte de chaque hunk verifie, refus integral sans ecriture si le contexte differe, sauvegarde prealable si SelfMod est present)
- TOOL plan_set objectif=... puis bloc ==DEBUT== ... ==FIN== (une sous-tache par ligne : depose le plan d implementation persistant visible par l utilisateur) ; TOOL plan_list (etat [ ] / [x]) ; TOOL plan_done index=n fait=1|0
- TOOL snip_add nom=... tags=a,b puis bloc ==DEBUT== ... ==FIN== (enregistre ou met a jour un fragment de code reutilisable) ; TOOL snip_get nom=... ; TOOL snip_list ; TOOL snip_search requete=... (nom ou tag, insensible a la casse)
- console : fleches haut/bas = historique des commandes (persistant, user://ia/historique.txt), Tab = completion des commandes internes et de l historique ; /hist (fenetre), /hist clear
- TOOL export preset=windows|linux|web|macos|project (le preset project genere un zip du projet source)
- TOOL fin ou [FIN] : fin de tache (refusee si aucun outil n a reussi ; la verification suit)

## Tests
- Un fichier *_test.gd par module dans res://tests/ ; methodes test_ qui renvoient une chaine vide si le test passe.
- Harnais headless : godot --headless --path <projet> -s res://servers/testing/test_harness.gd
- Les echecs sont reinjectes automatiquement dans la boucle de verification de l agent.

## Memoire persistante
- user://ia/souvenirs/ : souvenirs durables, contexte permanent (injecte dans chaque tache et mission), bilans de taches archives.
- Onglet memoire de l ide pour lire, ecrire, supprimer et regler le contexte permanent.

## Regles de code (obligatoires)
- GDScript strictement type : jamais d inference walrus sur une valeur non typee (Dictionary.get, JSON, Variant, indexations non typees).
- Ascii pur dans le code, indentation par tabs, jamais de class_name sur un autoload.
- Les workspaces isolent les ecritures de l agent : en mission, ses chemins res:// sont reroutes vers le dossier de la mission.

## Autoloads (ordre d initialisation)
- AIDebogger (journalisation, final_log.txt + project_final_log.txt)
- AIMemoryStore (memoire persistante)
- OllamaClient (ia locale, streaming ndjson, liaison processus)
- SagaClient (cloud, memes signaux qu ollamaclient)
- TTSService (synthese vocale systeme)
- ExportManager (exports headless + zip projet)
- AIAgentManager (moteur agentique multi-tours)
- MissionControl (orchestration multi-agents)

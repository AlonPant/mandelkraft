# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 266 (26501 a 26600)

Volet 266 : 100 monolithes numerotes de 26501 a 26600, dependances et noms verifies mecaniquement contre les volets 1 a 265 (volets 1 a 265), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 265, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 26600.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 265 issus des canvases livres, ranges de 2650 a 2660 avec rappel des volets 1 a 265 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

taille|Tailles de haie  
taillis|Taillis de gibier  
taloche|Taloches de macon  
talus|Taluss de remblai  
tambour|Tambours de regiment  
tamis|Tamiss de farine  
tampon|Tampons de cachet  
tangage|Tangages de tillac  
tannerie|Tanneries de chagrin  
tapecul|Tapeculs de remise

## Lot 2650 (Tailles de haie) (monolithes 26501 a 26510) —

### 26501 taillesealkit

- Role : Tailles de haie : registre canonique signe pour la famille taille, acteur direct du volet 266.
- D : learningkit, soulierplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taille gagne un mode differentiel avec signature locale.

### 26502 taillegatekit

- Role : Tailles de haie : porte d acces avec erreurs explicites et reprise a la barre pour la famille taille, acteur direct du volet 266.
- D : taillesealkit, soulierplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taille gagne un mode differentiel avec permissions explicites.

### 26503 taillelogkit

- Role : Tailles de haie : journal avec rotation et lecture rejouable pour la famille taille, acteur direct du volet 266.
- D : taillegatekit, soulierplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taille gagne un mode differentiel avec retention parametree.

### 26504 taillepickkit

- Role : Tailles de haie : echantillonneur selectif pondere pour la famille taille, acteur direct du volet 266.
- D : taillelogkit, soulierplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taille gagne un mode differentiel avec poids ajustables.

### 26505 taillefoldkit

- Role : Tailles de haie : pliage de cas identiques avec consommation pour la famille taille, acteur direct du volet 266.
- D : taillepickkit, soulierplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taille gagne un mode differentiel avec prises finies.

### 26506 taillemarkkit

- Role : Tailles de haie : marqueur et recherche rapide par empreinte pour la famille taille, acteur direct du volet 266.
- D : taillefoldkit, soulierplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taille gagne un mode differentiel avec empreintes stables.

### 26507 tailleguardkit

- Role : Tailles de haie : sentinelle a seuils avec reprise mesuree pour la famille taille, acteur direct du volet 266.
- D : taillemarkkit, soulierplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taille gagne un mode differentiel avec escalation encadree.

### 26508 tailleledgerkit

- Role : Tailles de haie : etat des evenements horodate pour la famille taille, acteur direct du volet 266.
- D : tailleguardkit, soulierplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taille gagne un mode differentiel avec export nettoye.

### 26509 tailledrillkit

- Role : Tailles de haie : exercice complet de bout en bout avec rapport pour la famille taille, acteur direct du volet 266.
- D : tailleledgerkit, soulierplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille taille gagne un mode differentiel avec scenarios tournes.

### 26510 tailleplankkit

- Role : Tailles de haie : cadre de resultats planifies et revus pour la famille taille, acteur direct du volet 266.
- D : tailledrillkit, soulierplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taille gagne un mode differentiel avec jalons coches.

## Lot 2651 (Taillis de gibier) (monolithes 26511 a 26520) —

### 26511 taillisgatekit

- Role : Taillis de gibier : porte d acces avec erreurs explicites et reprise a la barre pour la famille taillis, acteur direct du volet 266.
- D : learningkit, stalactitesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taillis gagne un mode differentiel avec permissions explicites.

### 26512 taillislogkit

- Role : Taillis de gibier : journal avec rotation et lecture rejouable pour la famille taillis, acteur direct du volet 266.
- D : taillisgatekit, stalactitesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taillis gagne un mode differentiel avec retention parametree.

### 26513 taillispickkit

- Role : Taillis de gibier : echantillonneur selectif pondere pour la famille taillis, acteur direct du volet 266.
- D : taillislogkit, stalactitesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taillis gagne un mode differentiel avec poids ajustables.

### 26514 taillisfoldkit

- Role : Taillis de gibier : pliage de cas identiques avec consommation pour la famille taillis, acteur direct du volet 266.
- D : taillispickkit, stalactitesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taillis gagne un mode differentiel avec prises finies.

### 26515 taillismarkkit

- Role : Taillis de gibier : marqueur et recherche rapide par empreinte pour la famille taillis, acteur direct du volet 266.
- D : taillisfoldkit, stalactitesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taillis gagne un mode differentiel avec empreintes stables.

### 26516 taillisguardkit

- Role : Taillis de gibier : sentinelle a seuils avec reprise mesuree pour la famille taillis, acteur direct du volet 266.
- D : taillismarkkit, stalactitesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taillis gagne un mode differentiel avec escalation encadree.

### 26517 taillisledgerkit

- Role : Taillis de gibier : etat des evenements horodate pour la famille taillis, acteur direct du volet 266.
- D : taillisguardkit, stalactitesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taillis gagne un mode differentiel avec export nettoye.

### 26518 taillisdrillkit

- Role : Taillis de gibier : exercice complet de bout en bout avec rapport pour la famille taillis, acteur direct du volet 266.
- D : taillisledgerkit, stalactitesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille taillis gagne un mode differentiel avec scenarios tournes.

### 26519 taillisplankkit

- Role : Taillis de gibier : cadre de resultats planifies et revus pour la famille taillis, acteur direct du volet 266.
- D : taillisdrillkit, stalactitesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taillis gagne un mode differentiel avec jalons coches.

### 26520 taillissealkit

- Role : Taillis de gibier : registre canonique signe pour la famille taillis, acteur direct du volet 266.
- D : taillisplankkit, stalactitesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taillis gagne un mode differentiel avec signature locale.

## Lot 2652 (Taloches de macon) (monolithes 26521 a 26530) —

### 26521 talochelogkit

- Role : Taloches de macon : journal avec rotation et lecture rejouable pour la famille taloche, acteur direct du volet 266.
- D : learningkit, stallegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taloche gagne un mode differentiel avec retention parametree.

### 26522 talochepickkit

- Role : Taloches de macon : echantillonneur selectif pondere pour la famille taloche, acteur direct du volet 266.
- D : talochelogkit, stallegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taloche gagne un mode differentiel avec poids ajustables.

### 26523 talochefoldkit

- Role : Taloches de macon : pliage de cas identiques avec consommation pour la famille taloche, acteur direct du volet 266.
- D : talochepickkit, stallegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taloche gagne un mode differentiel avec prises finies.

### 26524 talochemarkkit

- Role : Taloches de macon : marqueur et recherche rapide par empreinte pour la famille taloche, acteur direct du volet 266.
- D : talochefoldkit, stallegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taloche gagne un mode differentiel avec empreintes stables.

### 26525 talocheguardkit

- Role : Taloches de macon : sentinelle a seuils avec reprise mesuree pour la famille taloche, acteur direct du volet 266.
- D : talochemarkkit, stallegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taloche gagne un mode differentiel avec escalation encadree.

### 26526 talocheledgerkit

- Role : Taloches de macon : etat des evenements horodate pour la famille taloche, acteur direct du volet 266.
- D : talocheguardkit, stallegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taloche gagne un mode differentiel avec export nettoye.

### 26527 talochedrillkit

- Role : Taloches de macon : exercice complet de bout en bout avec rapport pour la famille taloche, acteur direct du volet 266.
- D : talocheledgerkit, stallegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille taloche gagne un mode differentiel avec scenarios tournes.

### 26528 talocheplankkit

- Role : Taloches de macon : cadre de resultats planifies et revus pour la famille taloche, acteur direct du volet 266.
- D : talochedrillkit, stallegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taloche gagne un mode differentiel avec jalons coches.

### 26529 talochesealkit

- Role : Taloches de macon : registre canonique signe pour la famille taloche, acteur direct du volet 266.
- D : talocheplankkit, stallegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taloche gagne un mode differentiel avec signature locale.

### 26530 talochegatekit

- Role : Taloches de macon : porte d acces avec erreurs explicites et reprise a la barre pour la famille taloche, acteur direct du volet 266.
- D : talochesealkit, stallegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille taloche gagne un mode differentiel avec permissions explicites.

## Lot 2653 (Taluss de remblai) (monolithes 26531 a 26540) —

### 26531 taluspickkit

- Role : Taluss de remblai : echantillonneur selectif pondere pour la famille talus, acteur direct du volet 266.
- D : learningkit, studiologkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille talus gagne un mode differentiel avec poids ajustables.

### 26532 talusfoldkit

- Role : Taluss de remblai : pliage de cas identiques avec consommation pour la famille talus, acteur direct du volet 266.
- D : taluspickkit, studiologkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille talus gagne un mode differentiel avec prises finies.

### 26533 talusmarkkit

- Role : Taluss de remblai : marqueur et recherche rapide par empreinte pour la famille talus, acteur direct du volet 266.
- D : talusfoldkit, studiologkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille talus gagne un mode differentiel avec empreintes stables.

### 26534 talusguardkit

- Role : Taluss de remblai : sentinelle a seuils avec reprise mesuree pour la famille talus, acteur direct du volet 266.
- D : talusmarkkit, studiologkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille talus gagne un mode differentiel avec escalation encadree.

### 26535 talusledgerkit

- Role : Taluss de remblai : etat des evenements horodate pour la famille talus, acteur direct du volet 266.
- D : talusguardkit, studiologkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille talus gagne un mode differentiel avec export nettoye.

### 26536 talusdrillkit

- Role : Taluss de remblai : exercice complet de bout en bout avec rapport pour la famille talus, acteur direct du volet 266.
- D : talusledgerkit, studiologkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille talus gagne un mode differentiel avec scenarios tournes.

### 26537 talusplankkit

- Role : Taluss de remblai : cadre de resultats planifies et revus pour la famille talus, acteur direct du volet 266.
- D : talusdrillkit, studiologkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille talus gagne un mode differentiel avec jalons coches.

### 26538 talussealkit

- Role : Taluss de remblai : registre canonique signe pour la famille talus, acteur direct du volet 266.
- D : talusplankkit, studiologkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille talus gagne un mode differentiel avec signature locale.

### 26539 talusgatekit

- Role : Taluss de remblai : porte d acces avec erreurs explicites et reprise a la barre pour la famille talus, acteur direct du volet 266.
- D : talussealkit, studiologkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille talus gagne un mode differentiel avec permissions explicites.

### 26540 taluslogkit

- Role : Taluss de remblai : journal avec rotation et lecture rejouable pour la famille talus, acteur direct du volet 266.
- D : talusgatekit, studiologkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille talus gagne un mode differentiel avec retention parametree.

## Lot 2654 (Tambours de regiment) (monolithes 26541 a 26550) —

### 26541 tambourfoldkit

- Role : Tambours de regiment : pliage de cas identiques avec consommation pour la famille tambour, acteur direct du volet 266.
- D : learningkit, sucrepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tambour gagne un mode differentiel avec prises finies.

### 26542 tambourmarkkit

- Role : Tambours de regiment : marqueur et recherche rapide par empreinte pour la famille tambour, acteur direct du volet 266.
- D : tambourfoldkit, sucrepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tambour gagne un mode differentiel avec empreintes stables.

### 26543 tambourguardkit

- Role : Tambours de regiment : sentinelle a seuils avec reprise mesuree pour la famille tambour, acteur direct du volet 266.
- D : tambourmarkkit, sucrepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tambour gagne un mode differentiel avec escalation encadree.

### 26544 tambourledgerkit

- Role : Tambours de regiment : etat des evenements horodate pour la famille tambour, acteur direct du volet 266.
- D : tambourguardkit, sucrepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tambour gagne un mode differentiel avec export nettoye.

### 26545 tambourdrillkit

- Role : Tambours de regiment : exercice complet de bout en bout avec rapport pour la famille tambour, acteur direct du volet 266.
- D : tambourledgerkit, sucrepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille tambour gagne un mode differentiel avec scenarios tournes.

### 26546 tambourplankkit

- Role : Tambours de regiment : cadre de resultats planifies et revus pour la famille tambour, acteur direct du volet 266.
- D : tambourdrillkit, sucrepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tambour gagne un mode differentiel avec jalons coches.

### 26547 tamboursealkit

- Role : Tambours de regiment : registre canonique signe pour la famille tambour, acteur direct du volet 266.
- D : tambourplankkit, sucrepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tambour gagne un mode differentiel avec signature locale.

### 26548 tambourgatekit

- Role : Tambours de regiment : porte d acces avec erreurs explicites et reprise a la barre pour la famille tambour, acteur direct du volet 266.
- D : tamboursealkit, sucrepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tambour gagne un mode differentiel avec permissions explicites.

### 26549 tambourlogkit

- Role : Tambours de regiment : journal avec rotation et lecture rejouable pour la famille tambour, acteur direct du volet 266.
- D : tambourgatekit, sucrepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tambour gagne un mode differentiel avec retention parametree.

### 26550 tambourpickkit

- Role : Tambours de regiment : echantillonneur selectif pondere pour la famille tambour, acteur direct du volet 266.
- D : tambourlogkit, sucrepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tambour gagne un mode differentiel avec poids ajustables.

## Lot 2655 (Tamiss de farine) (monolithes 26551 a 26560) —

### 26551 tamismarkkit

- Role : Tamiss de farine : marqueur et recherche rapide par empreinte pour la famille tamis, acteur direct du volet 266.
- D : learningkit, sucrierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tamis gagne un mode differentiel avec empreintes stables.

### 26552 tamisguardkit

- Role : Tamiss de farine : sentinelle a seuils avec reprise mesuree pour la famille tamis, acteur direct du volet 266.
- D : tamismarkkit, sucrierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tamis gagne un mode differentiel avec escalation encadree.

### 26553 tamisledgerkit

- Role : Tamiss de farine : etat des evenements horodate pour la famille tamis, acteur direct du volet 266.
- D : tamisguardkit, sucrierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tamis gagne un mode differentiel avec export nettoye.

### 26554 tamisdrillkit

- Role : Tamiss de farine : exercice complet de bout en bout avec rapport pour la famille tamis, acteur direct du volet 266.
- D : tamisledgerkit, sucrierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille tamis gagne un mode differentiel avec scenarios tournes.

### 26555 tamisplankkit

- Role : Tamiss de farine : cadre de resultats planifies et revus pour la famille tamis, acteur direct du volet 266.
- D : tamisdrillkit, sucrierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tamis gagne un mode differentiel avec jalons coches.

### 26556 tamissealkit

- Role : Tamiss de farine : registre canonique signe pour la famille tamis, acteur direct du volet 266.
- D : tamisplankkit, sucrierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tamis gagne un mode differentiel avec signature locale.

### 26557 tamisgatekit

- Role : Tamiss de farine : porte d acces avec erreurs explicites et reprise a la barre pour la famille tamis, acteur direct du volet 266.
- D : tamissealkit, sucrierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tamis gagne un mode differentiel avec permissions explicites.

### 26558 tamislogkit

- Role : Tamiss de farine : journal avec rotation et lecture rejouable pour la famille tamis, acteur direct du volet 266.
- D : tamisgatekit, sucrierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tamis gagne un mode differentiel avec retention parametree.

### 26559 tamispickkit

- Role : Tamiss de farine : echantillonneur selectif pondere pour la famille tamis, acteur direct du volet 266.
- D : tamislogkit, sucrierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tamis gagne un mode differentiel avec poids ajustables.

### 26560 tamisfoldkit

- Role : Tamiss de farine : pliage de cas identiques avec consommation pour la famille tamis, acteur direct du volet 266.
- D : tamispickkit, sucrierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tamis gagne un mode differentiel avec prises finies.

## Lot 2656 (Tampons de cachet) (monolithes 26561 a 26570) —

### 26561 tamponguardkit

- Role : Tampons de cachet : sentinelle a seuils avec reprise mesuree pour la famille tampon, acteur direct du volet 266.
- D : learningkit, tabacmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tampon gagne un mode differentiel avec escalation encadree.

### 26562 tamponledgerkit

- Role : Tampons de cachet : etat des evenements horodate pour la famille tampon, acteur direct du volet 266.
- D : tamponguardkit, tabacmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tampon gagne un mode differentiel avec export nettoye.

### 26563 tampondrillkit

- Role : Tampons de cachet : exercice complet de bout en bout avec rapport pour la famille tampon, acteur direct du volet 266.
- D : tamponledgerkit, tabacmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille tampon gagne un mode differentiel avec scenarios tournes.

### 26564 tamponplankkit

- Role : Tampons de cachet : cadre de resultats planifies et revus pour la famille tampon, acteur direct du volet 266.
- D : tampondrillkit, tabacmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tampon gagne un mode differentiel avec jalons coches.

### 26565 tamponsealkit

- Role : Tampons de cachet : registre canonique signe pour la famille tampon, acteur direct du volet 266.
- D : tamponplankkit, tabacmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tampon gagne un mode differentiel avec signature locale.

### 26566 tampongatekit

- Role : Tampons de cachet : porte d acces avec erreurs explicites et reprise a la barre pour la famille tampon, acteur direct du volet 266.
- D : tamponsealkit, tabacmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tampon gagne un mode differentiel avec permissions explicites.

### 26567 tamponlogkit

- Role : Tampons de cachet : journal avec rotation et lecture rejouable pour la famille tampon, acteur direct du volet 266.
- D : tampongatekit, tabacmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tampon gagne un mode differentiel avec retention parametree.

### 26568 tamponpickkit

- Role : Tampons de cachet : echantillonneur selectif pondere pour la famille tampon, acteur direct du volet 266.
- D : tamponlogkit, tabacmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tampon gagne un mode differentiel avec poids ajustables.

### 26569 tamponfoldkit

- Role : Tampons de cachet : pliage de cas identiques avec consommation pour la famille tampon, acteur direct du volet 266.
- D : tamponpickkit, tabacmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tampon gagne un mode differentiel avec prises finies.

### 26570 tamponmarkkit

- Role : Tampons de cachet : marqueur et recherche rapide par empreinte pour la famille tampon, acteur direct du volet 266.
- D : tamponfoldkit, tabacmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tampon gagne un mode differentiel avec empreintes stables.

## Lot 2657 (Tangages de tillac) (monolithes 26571 a 26580) —

### 26571 tangageledgerkit

- Role : Tangages de tillac : etat des evenements horodate pour la famille tangage, acteur direct du volet 266.
- D : learningkit, tableauguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tangage gagne un mode differentiel avec export nettoye.

### 26572 tangagedrillkit

- Role : Tangages de tillac : exercice complet de bout en bout avec rapport pour la famille tangage, acteur direct du volet 266.
- D : tangageledgerkit, tableauguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille tangage gagne un mode differentiel avec scenarios tournes.

### 26573 tangageplankkit

- Role : Tangages de tillac : cadre de resultats planifies et revus pour la famille tangage, acteur direct du volet 266.
- D : tangagedrillkit, tableauguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tangage gagne un mode differentiel avec jalons coches.

### 26574 tangagesealkit

- Role : Tangages de tillac : registre canonique signe pour la famille tangage, acteur direct du volet 266.
- D : tangageplankkit, tableauguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tangage gagne un mode differentiel avec signature locale.

### 26575 tangagegatekit

- Role : Tangages de tillac : porte d acces avec erreurs explicites et reprise a la barre pour la famille tangage, acteur direct du volet 266.
- D : tangagesealkit, tableauguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tangage gagne un mode differentiel avec permissions explicites.

### 26576 tangagelogkit

- Role : Tangages de tillac : journal avec rotation et lecture rejouable pour la famille tangage, acteur direct du volet 266.
- D : tangagegatekit, tableauguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tangage gagne un mode differentiel avec retention parametree.

### 26577 tangagepickkit

- Role : Tangages de tillac : echantillonneur selectif pondere pour la famille tangage, acteur direct du volet 266.
- D : tangagelogkit, tableauguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tangage gagne un mode differentiel avec poids ajustables.

### 26578 tangagefoldkit

- Role : Tangages de tillac : pliage de cas identiques avec consommation pour la famille tangage, acteur direct du volet 266.
- D : tangagepickkit, tableauguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tangage gagne un mode differentiel avec prises finies.

### 26579 tangagemarkkit

- Role : Tangages de tillac : marqueur et recherche rapide par empreinte pour la famille tangage, acteur direct du volet 266.
- D : tangagefoldkit, tableauguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tangage gagne un mode differentiel avec empreintes stables.

### 26580 tangageguardkit

- Role : Tangages de tillac : sentinelle a seuils avec reprise mesuree pour la famille tangage, acteur direct du volet 266.
- D : tangagemarkkit, tableauguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tangage gagne un mode differentiel avec escalation encadree.

## Lot 2658 (Tanneries de chagrin) (monolithes 26581 a 26590) —

### 26581 tanneriedrillkit

- Role : Tanneries de chagrin : exercice complet de bout en bout avec rapport pour la famille tannerie, acteur direct du volet 266.
- D : learningkit, tablierledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille tannerie gagne un mode differentiel avec scenarios tournes.

### 26582 tannerieplankkit

- Role : Tanneries de chagrin : cadre de resultats planifies et revus pour la famille tannerie, acteur direct du volet 266.
- D : tanneriedrillkit, tablierledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tannerie gagne un mode differentiel avec jalons coches.

### 26583 tanneriesealkit

- Role : Tanneries de chagrin : registre canonique signe pour la famille tannerie, acteur direct du volet 266.
- D : tannerieplankkit, tablierledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tannerie gagne un mode differentiel avec signature locale.

### 26584 tanneriegatekit

- Role : Tanneries de chagrin : porte d acces avec erreurs explicites et reprise a la barre pour la famille tannerie, acteur direct du volet 266.
- D : tanneriesealkit, tablierledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tannerie gagne un mode differentiel avec permissions explicites.

### 26585 tannerielogkit

- Role : Tanneries de chagrin : journal avec rotation et lecture rejouable pour la famille tannerie, acteur direct du volet 266.
- D : tanneriegatekit, tablierledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tannerie gagne un mode differentiel avec retention parametree.

### 26586 tanneriepickkit

- Role : Tanneries de chagrin : echantillonneur selectif pondere pour la famille tannerie, acteur direct du volet 266.
- D : tannerielogkit, tablierledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tannerie gagne un mode differentiel avec poids ajustables.

### 26587 tanneriefoldkit

- Role : Tanneries de chagrin : pliage de cas identiques avec consommation pour la famille tannerie, acteur direct du volet 266.
- D : tanneriepickkit, tablierledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tannerie gagne un mode differentiel avec prises finies.

### 26588 tanneriemarkkit

- Role : Tanneries de chagrin : marqueur et recherche rapide par empreinte pour la famille tannerie, acteur direct du volet 266.
- D : tanneriefoldkit, tablierledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tannerie gagne un mode differentiel avec empreintes stables.

### 26589 tannerieguardkit

- Role : Tanneries de chagrin : sentinelle a seuils avec reprise mesuree pour la famille tannerie, acteur direct du volet 266.
- D : tanneriemarkkit, tablierledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tannerie gagne un mode differentiel avec escalation encadree.

### 26590 tannerieledgerkit

- Role : Tanneries de chagrin : etat des evenements horodate pour la famille tannerie, acteur direct du volet 266.
- D : tannerieguardkit, tablierledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tannerie gagne un mode differentiel avec export nettoye.

## Lot 2659 (Tapeculs de remise) (monolithes 26591 a 26600) —

### 26591 tapeculplankkit

- Role : Tapeculs de remise : cadre de resultats planifies et revus pour la famille tapecul, acteur direct du volet 266.
- D : learningkit, taigadrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tapecul gagne un mode differentiel avec jalons coches.

### 26592 tapeculsealkit

- Role : Tapeculs de remise : registre canonique signe pour la famille tapecul, acteur direct du volet 266.
- D : tapeculplankkit, taigadrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tapecul gagne un mode differentiel avec signature locale.

### 26593 tapeculgatekit

- Role : Tapeculs de remise : porte d acces avec erreurs explicites et reprise a la barre pour la famille tapecul, acteur direct du volet 266.
- D : tapeculsealkit, taigadrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tapecul gagne un mode differentiel avec permissions explicites.

### 26594 tapecullogkit

- Role : Tapeculs de remise : journal avec rotation et lecture rejouable pour la famille tapecul, acteur direct du volet 266.
- D : tapeculgatekit, taigadrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tapecul gagne un mode differentiel avec retention parametree.

### 26595 tapeculpickkit

- Role : Tapeculs de remise : echantillonneur selectif pondere pour la famille tapecul, acteur direct du volet 266.
- D : tapecullogkit, taigadrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tapecul gagne un mode differentiel avec poids ajustables.

### 26596 tapeculfoldkit

- Role : Tapeculs de remise : pliage de cas identiques avec consommation pour la famille tapecul, acteur direct du volet 266.
- D : tapeculpickkit, taigadrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tapecul gagne un mode differentiel avec prises finies.

### 26597 tapeculmarkkit

- Role : Tapeculs de remise : marqueur et recherche rapide par empreinte pour la famille tapecul, acteur direct du volet 266.
- D : tapeculfoldkit, taigadrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tapecul gagne un mode differentiel avec empreintes stables.

### 26598 tapeculguardkit

- Role : Tapeculs de remise : sentinelle a seuils avec reprise mesuree pour la famille tapecul, acteur direct du volet 266.
- D : tapeculmarkkit, taigadrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tapecul gagne un mode differentiel avec escalation encadree.

### 26599 tapeculledgerkit

- Role : Tapeculs de remise : etat des evenements horodate pour la famille tapecul, acteur direct du volet 266.
- D : tapeculguardkit, taigadrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tapecul gagne un mode differentiel avec export nettoye.

### 26600 tapeculdrillkit

- Role : Tapeculs de remise : exercice complet de bout en bout avec rapport pour la famille tapecul, acteur direct du volet 266.
- D : tapeculledgerkit, taigadrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille tapecul gagne un mode differentiel avec scenarios tournes.  
Fin du volet 266 (26501 a 26600).
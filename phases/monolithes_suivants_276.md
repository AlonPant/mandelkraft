# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 276 (27501 a 27600)

Volet 276 : 100 monolithes numerotes de 27501 a 27600, dependances et noms verifies mecaniquement contre les volets 1 a 275 (volets 1 a 275), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 275, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 27600.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 275 issus des canvases livres, ranges de 2750 a 2760 avec rappel des volets 1 a 275 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

xylene|Xylenes de solvant  
xylophone|Xylophones de fanfare  
yacht|Yachts de regate  
yaourt|Yaourts de bergerie  
yeti|Yetis de sommet  
yod|Yods de calligraphie  
yole|Yoles de fjord  
yourte|Yourtes de steppe  
youyou|Youyous de canot  
yucca|Yuccas de mesa

## Lot 2750 (Xylenes de solvant) (monolithes 27501 a 27510) —

### 27501 xylenesealkit

- Role : Xylenes de solvant : registre canonique signe pour la famille xylene, acteur direct du volet 276.
- D : learningkit, wagonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylene gagne un mode differentiel avec signature locale.

### 27502 xylenegatekit

- Role : Xylenes de solvant : porte d acces avec erreurs explicites et reprise a la barre pour la famille xylene, acteur direct du volet 276.
- D : xylenesealkit, wagonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylene gagne un mode differentiel avec permissions explicites.

### 27503 xylenelogkit

- Role : Xylenes de solvant : journal avec rotation et lecture rejouable pour la famille xylene, acteur direct du volet 276.
- D : xylenegatekit, wagonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylene gagne un mode differentiel avec retention parametree.

### 27504 xylenepickkit

- Role : Xylenes de solvant : echantillonneur selectif pondere pour la famille xylene, acteur direct du volet 276.
- D : xylenelogkit, wagonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylene gagne un mode differentiel avec poids ajustables.

### 27505 xylenefoldkit

- Role : Xylenes de solvant : pliage de cas identiques avec consommation pour la famille xylene, acteur direct du volet 276.
- D : xylenepickkit, wagonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylene gagne un mode differentiel avec prises finies.

### 27506 xylenemarkkit

- Role : Xylenes de solvant : marqueur et recherche rapide par empreinte pour la famille xylene, acteur direct du volet 276.
- D : xylenefoldkit, wagonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylene gagne un mode differentiel avec empreintes stables.

### 27507 xyleneguardkit

- Role : Xylenes de solvant : sentinelle a seuils avec reprise mesuree pour la famille xylene, acteur direct du volet 276.
- D : xylenemarkkit, wagonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylene gagne un mode differentiel avec escalation encadree.

### 27508 xyleneledgerkit

- Role : Xylenes de solvant : etat des evenements horodate pour la famille xylene, acteur direct du volet 276.
- D : xyleneguardkit, wagonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylene gagne un mode differentiel avec export nettoye.

### 27509 xylenedrillkit

- Role : Xylenes de solvant : exercice complet de bout en bout avec rapport pour la famille xylene, acteur direct du volet 276.
- D : xyleneledgerkit, wagonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, yeti, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylene gagne un mode differentiel avec scenarios tournes.

### 27510 xyleneplankkit

- Role : Xylenes de solvant : cadre de resultats planifies et revus pour la famille xylene, acteur direct du volet 276.
- D : xylenedrillkit, wagonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylene gagne un mode differentiel avec jalons coches.

## Lot 2751 (Xylophones de fanfare) (monolithes 27511 a 27520) —

### 27511 xylophonegatekit

- Role : Xylophones de fanfare : porte d acces avec erreurs explicites et reprise a la barre pour la famille xylophone, acteur direct du volet 276.
- D : learningkit, wagonnetsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylophone gagne un mode differentiel avec permissions explicites.

### 27512 xylophonelogkit

- Role : Xylophones de fanfare : journal avec rotation et lecture rejouable pour la famille xylophone, acteur direct du volet 276.
- D : xylophonegatekit, wagonnetsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylophone gagne un mode differentiel avec retention parametree.

### 27513 xylophonepickkit

- Role : Xylophones de fanfare : echantillonneur selectif pondere pour la famille xylophone, acteur direct du volet 276.
- D : xylophonelogkit, wagonnetsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylophone gagne un mode differentiel avec poids ajustables.

### 27514 xylophonefoldkit

- Role : Xylophones de fanfare : pliage de cas identiques avec consommation pour la famille xylophone, acteur direct du volet 276.
- D : xylophonepickkit, wagonnetsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylophone gagne un mode differentiel avec prises finies.

### 27515 xylophonemarkkit

- Role : Xylophones de fanfare : marqueur et recherche rapide par empreinte pour la famille xylophone, acteur direct du volet 276.
- D : xylophonefoldkit, wagonnetsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylophone gagne un mode differentiel avec empreintes stables.

### 27516 xylophoneguardkit

- Role : Xylophones de fanfare : sentinelle a seuils avec reprise mesuree pour la famille xylophone, acteur direct du volet 276.
- D : xylophonemarkkit, wagonnetsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylophone gagne un mode differentiel avec escalation encadree.

### 27517 xylophoneledgerkit

- Role : Xylophones de fanfare : etat des evenements horodate pour la famille xylophone, acteur direct du volet 276.
- D : xylophoneguardkit, wagonnetsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylophone gagne un mode differentiel avec export nettoye.

### 27518 xylophonedrillkit

- Role : Xylophones de fanfare : exercice complet de bout en bout avec rapport pour la famille xylophone, acteur direct du volet 276.
- D : xylophoneledgerkit, wagonnetsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, yeti, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylophone gagne un mode differentiel avec scenarios tournes.

### 27519 xylophoneplankkit

- Role : Xylophones de fanfare : cadre de resultats planifies et revus pour la famille xylophone, acteur direct du volet 276.
- D : xylophonedrillkit, wagonnetsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylophone gagne un mode differentiel avec jalons coches.

### 27520 xylophonesealkit

- Role : Xylophones de fanfare : registre canonique signe pour la famille xylophone, acteur direct du volet 276.
- D : xylophoneplankkit, wagonnetsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xylophone gagne un mode differentiel avec signature locale.

## Lot 2752 (Yachts de regate) (monolithes 27521 a 27530) —

### 27521 yachtlogkit

- Role : Yachts de regate : journal avec rotation et lecture rejouable pour la famille yacht, acteur direct du volet 276.
- D : learningkit, weekendgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yacht gagne un mode differentiel avec retention parametree.

### 27522 yachtpickkit

- Role : Yachts de regate : echantillonneur selectif pondere pour la famille yacht, acteur direct du volet 276.
- D : yachtlogkit, weekendgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yacht gagne un mode differentiel avec poids ajustables.

### 27523 yachtfoldkit

- Role : Yachts de regate : pliage de cas identiques avec consommation pour la famille yacht, acteur direct du volet 276.
- D : yachtpickkit, weekendgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yacht gagne un mode differentiel avec prises finies.

### 27524 yachtmarkkit

- Role : Yachts de regate : marqueur et recherche rapide par empreinte pour la famille yacht, acteur direct du volet 276.
- D : yachtfoldkit, weekendgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yacht gagne un mode differentiel avec empreintes stables.

### 27525 yachtguardkit

- Role : Yachts de regate : sentinelle a seuils avec reprise mesuree pour la famille yacht, acteur direct du volet 276.
- D : yachtmarkkit, weekendgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yacht gagne un mode differentiel avec escalation encadree.

### 27526 yachtledgerkit

- Role : Yachts de regate : etat des evenements horodate pour la famille yacht, acteur direct du volet 276.
- D : yachtguardkit, weekendgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yacht gagne un mode differentiel avec export nettoye.

### 27527 yachtdrillkit

- Role : Yachts de regate : exercice complet de bout en bout avec rapport pour la famille yacht, acteur direct du volet 276.
- D : yachtledgerkit, weekendgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, yeti, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille yacht gagne un mode differentiel avec scenarios tournes.

### 27528 yachtplankkit

- Role : Yachts de regate : cadre de resultats planifies et revus pour la famille yacht, acteur direct du volet 276.
- D : yachtdrillkit, weekendgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yacht gagne un mode differentiel avec jalons coches.

### 27529 yachtsealkit

- Role : Yachts de regate : registre canonique signe pour la famille yacht, acteur direct du volet 276.
- D : yachtplankkit, weekendgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yacht gagne un mode differentiel avec signature locale.

### 27530 yachtgatekit

- Role : Yachts de regate : porte d acces avec erreurs explicites et reprise a la barre pour la famille yacht, acteur direct du volet 276.
- D : yachtsealkit, weekendgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yacht gagne un mode differentiel avec permissions explicites.

## Lot 2753 (Yaourts de bergerie) (monolithes 27531 a 27540) —

### 27531 yaourtpickkit

- Role : Yaourts de bergerie : echantillonneur selectif pondere pour la famille yaourt, acteur direct du volet 276.
- D : learningkit, westernlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yaourt gagne un mode differentiel avec poids ajustables.

### 27532 yaourtfoldkit

- Role : Yaourts de bergerie : pliage de cas identiques avec consommation pour la famille yaourt, acteur direct du volet 276.
- D : yaourtpickkit, westernlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yaourt gagne un mode differentiel avec prises finies.

### 27533 yaourtmarkkit

- Role : Yaourts de bergerie : marqueur et recherche rapide par empreinte pour la famille yaourt, acteur direct du volet 276.
- D : yaourtfoldkit, westernlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yaourt gagne un mode differentiel avec empreintes stables.

### 27534 yaourtguardkit

- Role : Yaourts de bergerie : sentinelle a seuils avec reprise mesuree pour la famille yaourt, acteur direct du volet 276.
- D : yaourtmarkkit, westernlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yaourt gagne un mode differentiel avec escalation encadree.

### 27535 yaourtledgerkit

- Role : Yaourts de bergerie : etat des evenements horodate pour la famille yaourt, acteur direct du volet 276.
- D : yaourtguardkit, westernlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yaourt gagne un mode differentiel avec export nettoye.

### 27536 yaourtdrillkit

- Role : Yaourts de bergerie : exercice complet de bout en bout avec rapport pour la famille yaourt, acteur direct du volet 276.
- D : yaourtledgerkit, westernlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, yeti, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille yaourt gagne un mode differentiel avec scenarios tournes.

### 27537 yaourtplankkit

- Role : Yaourts de bergerie : cadre de resultats planifies et revus pour la famille yaourt, acteur direct du volet 276.
- D : yaourtdrillkit, westernlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yaourt gagne un mode differentiel avec jalons coches.

### 27538 yaourtsealkit

- Role : Yaourts de bergerie : registre canonique signe pour la famille yaourt, acteur direct du volet 276.
- D : yaourtplankkit, westernlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yaourt gagne un mode differentiel avec signature locale.

### 27539 yaourtgatekit

- Role : Yaourts de bergerie : porte d acces avec erreurs explicites et reprise a la barre pour la famille yaourt, acteur direct du volet 276.
- D : yaourtsealkit, westernlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yaourt gagne un mode differentiel avec permissions explicites.

### 27540 yaourtlogkit

- Role : Yaourts de bergerie : journal avec rotation et lecture rejouable pour la famille yaourt, acteur direct du volet 276.
- D : yaourtgatekit, westernlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yaourt gagne un mode differentiel avec retention parametree.

## Lot 2754 (Yetis de sommet) (monolithes 27541 a 27550) —

### 27541 yetifoldkit

- Role : Yetis de sommet : pliage de cas identiques avec consommation pour la famille yeti, acteur direct du volet 276.
- D : learningkit, wharfpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yeti gagne un mode differentiel avec prises finies.

### 27542 yetimarkkit

- Role : Yetis de sommet : marqueur et recherche rapide par empreinte pour la famille yeti, acteur direct du volet 276.
- D : yetifoldkit, wharfpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yeti gagne un mode differentiel avec empreintes stables.

### 27543 yetiguardkit

- Role : Yetis de sommet : sentinelle a seuils avec reprise mesuree pour la famille yeti, acteur direct du volet 276.
- D : yetimarkkit, wharfpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yeti gagne un mode differentiel avec escalation encadree.

### 27544 yetiledgerkit

- Role : Yetis de sommet : etat des evenements horodate pour la famille yeti, acteur direct du volet 276.
- D : yetiguardkit, wharfpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yeti gagne un mode differentiel avec export nettoye.

### 27545 yetidrillkit

- Role : Yetis de sommet : exercice complet de bout en bout avec rapport pour la famille yeti, acteur direct du volet 276.
- D : yetiledgerkit, wharfpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, yeti, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille yeti gagne un mode differentiel avec scenarios tournes.

### 27546 yetiplankkit

- Role : Yetis de sommet : cadre de resultats planifies et revus pour la famille yeti, acteur direct du volet 276.
- D : yetidrillkit, wharfpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yeti gagne un mode differentiel avec jalons coches.

### 27547 yetisealkit

- Role : Yetis de sommet : registre canonique signe pour la famille yeti, acteur direct du volet 276.
- D : yetiplankkit, wharfpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yeti gagne un mode differentiel avec signature locale.

### 27548 yetigatekit

- Role : Yetis de sommet : porte d acces avec erreurs explicites et reprise a la barre pour la famille yeti, acteur direct du volet 276.
- D : yetisealkit, wharfpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yeti gagne un mode differentiel avec permissions explicites.

### 27549 yetilogkit

- Role : Yetis de sommet : journal avec rotation et lecture rejouable pour la famille yeti, acteur direct du volet 276.
- D : yetigatekit, wharfpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yeti gagne un mode differentiel avec retention parametree.

### 27550 yetipickkit

- Role : Yetis de sommet : echantillonneur selectif pondere pour la famille yeti, acteur direct du volet 276.
- D : yetilogkit, wharfpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yeti gagne un mode differentiel avec poids ajustables.

## Lot 2755 (Yods de calligraphie) (monolithes 27551 a 27560) —

### 27551 yodmarkkit

- Role : Yods de calligraphie : marqueur et recherche rapide par empreinte pour la famille yod, acteur direct du volet 276.
- D : learningkit, whiskyfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yod gagne un mode differentiel avec empreintes stables.

### 27552 yodguardkit

- Role : Yods de calligraphie : sentinelle a seuils avec reprise mesuree pour la famille yod, acteur direct du volet 276.
- D : yodmarkkit, whiskyfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yod gagne un mode differentiel avec escalation encadree.

### 27553 yodledgerkit

- Role : Yods de calligraphie : etat des evenements horodate pour la famille yod, acteur direct du volet 276.
- D : yodguardkit, whiskyfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yod gagne un mode differentiel avec export nettoye.

### 27554 yoddrillkit

- Role : Yods de calligraphie : exercice complet de bout en bout avec rapport pour la famille yod, acteur direct du volet 276.
- D : yodledgerkit, whiskyfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, yeti, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille yod gagne un mode differentiel avec scenarios tournes.

### 27555 yodplankkit

- Role : Yods de calligraphie : cadre de resultats planifies et revus pour la famille yod, acteur direct du volet 276.
- D : yoddrillkit, whiskyfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yod gagne un mode differentiel avec jalons coches.

### 27556 yodsealkit

- Role : Yods de calligraphie : registre canonique signe pour la famille yod, acteur direct du volet 276.
- D : yodplankkit, whiskyfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yod gagne un mode differentiel avec signature locale.

### 27557 yodgatekit

- Role : Yods de calligraphie : porte d acces avec erreurs explicites et reprise a la barre pour la famille yod, acteur direct du volet 276.
- D : yodsealkit, whiskyfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yod gagne un mode differentiel avec permissions explicites.

### 27558 yodlogkit

- Role : Yods de calligraphie : journal avec rotation et lecture rejouable pour la famille yod, acteur direct du volet 276.
- D : yodgatekit, whiskyfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yod gagne un mode differentiel avec retention parametree.

### 27559 yodpickkit

- Role : Yods de calligraphie : echantillonneur selectif pondere pour la famille yod, acteur direct du volet 276.
- D : yodlogkit, whiskyfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yod gagne un mode differentiel avec poids ajustables.

### 27560 yodfoldkit

- Role : Yods de calligraphie : pliage de cas identiques avec consommation pour la famille yod, acteur direct du volet 276.
- D : yodpickkit, whiskyfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yod gagne un mode differentiel avec prises finies.

## Lot 2756 (Yoles de fjord) (monolithes 27561 a 27570) —

### 27561 yoleguardkit

- Role : Yoles de fjord : sentinelle a seuils avec reprise mesuree pour la famille yole, acteur direct du volet 276.
- D : learningkit, winchmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yole gagne un mode differentiel avec escalation encadree.

### 27562 yoleledgerkit

- Role : Yoles de fjord : etat des evenements horodate pour la famille yole, acteur direct du volet 276.
- D : yoleguardkit, winchmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yole gagne un mode differentiel avec export nettoye.

### 27563 yoledrillkit

- Role : Yoles de fjord : exercice complet de bout en bout avec rapport pour la famille yole, acteur direct du volet 276.
- D : yoleledgerkit, winchmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, yeti, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille yole gagne un mode differentiel avec scenarios tournes.

### 27564 yoleplankkit

- Role : Yoles de fjord : cadre de resultats planifies et revus pour la famille yole, acteur direct du volet 276.
- D : yoledrillkit, winchmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yole gagne un mode differentiel avec jalons coches.

### 27565 yolesealkit

- Role : Yoles de fjord : registre canonique signe pour la famille yole, acteur direct du volet 276.
- D : yoleplankkit, winchmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yole gagne un mode differentiel avec signature locale.

### 27566 yolegatekit

- Role : Yoles de fjord : porte d acces avec erreurs explicites et reprise a la barre pour la famille yole, acteur direct du volet 276.
- D : yolesealkit, winchmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yole gagne un mode differentiel avec permissions explicites.

### 27567 yolelogkit

- Role : Yoles de fjord : journal avec rotation et lecture rejouable pour la famille yole, acteur direct du volet 276.
- D : yolegatekit, winchmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yole gagne un mode differentiel avec retention parametree.

### 27568 yolepickkit

- Role : Yoles de fjord : echantillonneur selectif pondere pour la famille yole, acteur direct du volet 276.
- D : yolelogkit, winchmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yole gagne un mode differentiel avec poids ajustables.

### 27569 yolefoldkit

- Role : Yoles de fjord : pliage de cas identiques avec consommation pour la famille yole, acteur direct du volet 276.
- D : yolepickkit, winchmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yole gagne un mode differentiel avec prises finies.

### 27570 yolemarkkit

- Role : Yoles de fjord : marqueur et recherche rapide par empreinte pour la famille yole, acteur direct du volet 276.
- D : yolefoldkit, winchmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yole gagne un mode differentiel avec empreintes stables.

## Lot 2757 (Yourtes de steppe) (monolithes 27571 a 27580) —

### 27571 yourteledgerkit

- Role : Yourtes de steppe : etat des evenements horodate pour la famille yourte, acteur direct du volet 276.
- D : learningkit, xebecguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yourte gagne un mode differentiel avec export nettoye.

### 27572 yourtedrillkit

- Role : Yourtes de steppe : exercice complet de bout en bout avec rapport pour la famille yourte, acteur direct du volet 276.
- D : yourteledgerkit, xebecguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, yeti, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille yourte gagne un mode differentiel avec scenarios tournes.

### 27573 yourteplankkit

- Role : Yourtes de steppe : cadre de resultats planifies et revus pour la famille yourte, acteur direct du volet 276.
- D : yourtedrillkit, xebecguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yourte gagne un mode differentiel avec jalons coches.

### 27574 yourtesealkit

- Role : Yourtes de steppe : registre canonique signe pour la famille yourte, acteur direct du volet 276.
- D : yourteplankkit, xebecguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yourte gagne un mode differentiel avec signature locale.

### 27575 yourtegatekit

- Role : Yourtes de steppe : porte d acces avec erreurs explicites et reprise a la barre pour la famille yourte, acteur direct du volet 276.
- D : yourtesealkit, xebecguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yourte gagne un mode differentiel avec permissions explicites.

### 27576 yourtelogkit

- Role : Yourtes de steppe : journal avec rotation et lecture rejouable pour la famille yourte, acteur direct du volet 276.
- D : yourtegatekit, xebecguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yourte gagne un mode differentiel avec retention parametree.

### 27577 yourtepickkit

- Role : Yourtes de steppe : echantillonneur selectif pondere pour la famille yourte, acteur direct du volet 276.
- D : yourtelogkit, xebecguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yourte gagne un mode differentiel avec poids ajustables.

### 27578 yourtefoldkit

- Role : Yourtes de steppe : pliage de cas identiques avec consommation pour la famille yourte, acteur direct du volet 276.
- D : yourtepickkit, xebecguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yourte gagne un mode differentiel avec prises finies.

### 27579 yourtemarkkit

- Role : Yourtes de steppe : marqueur et recherche rapide par empreinte pour la famille yourte, acteur direct du volet 276.
- D : yourtefoldkit, xebecguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yourte gagne un mode differentiel avec empreintes stables.

### 27580 yourteguardkit

- Role : Yourtes de steppe : sentinelle a seuils avec reprise mesuree pour la famille yourte, acteur direct du volet 276.
- D : yourtemarkkit, xebecguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yourte gagne un mode differentiel avec escalation encadree.

## Lot 2758 (Youyous de canot) (monolithes 27581 a 27590) —

### 27581 youyoudrillkit

- Role : Youyous de canot : exercice complet de bout en bout avec rapport pour la famille youyou, acteur direct du volet 276.
- D : learningkit, xenonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, yeti, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille youyou gagne un mode differentiel avec scenarios tournes.

### 27582 youyouplankkit

- Role : Youyous de canot : cadre de resultats planifies et revus pour la famille youyou, acteur direct du volet 276.
- D : youyoudrillkit, xenonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille youyou gagne un mode differentiel avec jalons coches.

### 27583 youyousealkit

- Role : Youyous de canot : registre canonique signe pour la famille youyou, acteur direct du volet 276.
- D : youyouplankkit, xenonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille youyou gagne un mode differentiel avec signature locale.

### 27584 youyougatekit

- Role : Youyous de canot : porte d acces avec erreurs explicites et reprise a la barre pour la famille youyou, acteur direct du volet 276.
- D : youyousealkit, xenonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille youyou gagne un mode differentiel avec permissions explicites.

### 27585 youyoulogkit

- Role : Youyous de canot : journal avec rotation et lecture rejouable pour la famille youyou, acteur direct du volet 276.
- D : youyougatekit, xenonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille youyou gagne un mode differentiel avec retention parametree.

### 27586 youyoupickkit

- Role : Youyous de canot : echantillonneur selectif pondere pour la famille youyou, acteur direct du volet 276.
- D : youyoulogkit, xenonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille youyou gagne un mode differentiel avec poids ajustables.

### 27587 youyoufoldkit

- Role : Youyous de canot : pliage de cas identiques avec consommation pour la famille youyou, acteur direct du volet 276.
- D : youyoupickkit, xenonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille youyou gagne un mode differentiel avec prises finies.

### 27588 youyoumarkkit

- Role : Youyous de canot : marqueur et recherche rapide par empreinte pour la famille youyou, acteur direct du volet 276.
- D : youyoufoldkit, xenonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille youyou gagne un mode differentiel avec empreintes stables.

### 27589 youyouguardkit

- Role : Youyous de canot : sentinelle a seuils avec reprise mesuree pour la famille youyou, acteur direct du volet 276.
- D : youyoumarkkit, xenonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille youyou gagne un mode differentiel avec escalation encadree.

### 27590 youyouledgerkit

- Role : Youyous de canot : etat des evenements horodate pour la famille youyou, acteur direct du volet 276.
- D : youyouguardkit, xenonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille youyou gagne un mode differentiel avec export nettoye.

## Lot 2759 (Yuccas de mesa) (monolithes 27591 a 27600) —

### 27591 yuccaplankkit

- Role : Yuccas de mesa : cadre de resultats planifies et revus pour la famille yucca, acteur direct du volet 276.
- D : learningkit, xerusdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yucca gagne un mode differentiel avec jalons coches.

### 27592 yuccasealkit

- Role : Yuccas de mesa : registre canonique signe pour la famille yucca, acteur direct du volet 276.
- D : yuccaplankkit, xerusdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yucca gagne un mode differentiel avec signature locale.

### 27593 yuccagatekit

- Role : Yuccas de mesa : porte d acces avec erreurs explicites et reprise a la barre pour la famille yucca, acteur direct du volet 276.
- D : yuccasealkit, xerusdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yucca gagne un mode differentiel avec permissions explicites.

### 27594 yuccalogkit

- Role : Yuccas de mesa : journal avec rotation et lecture rejouable pour la famille yucca, acteur direct du volet 276.
- D : yuccagatekit, xerusdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yucca gagne un mode differentiel avec retention parametree.

### 27595 yuccapickkit

- Role : Yuccas de mesa : echantillonneur selectif pondere pour la famille yucca, acteur direct du volet 276.
- D : yuccalogkit, xerusdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yucca gagne un mode differentiel avec poids ajustables.

### 27596 yuccafoldkit

- Role : Yuccas de mesa : pliage de cas identiques avec consommation pour la famille yucca, acteur direct du volet 276.
- D : yuccapickkit, xerusdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yucca gagne un mode differentiel avec prises finies.

### 27597 yuccamarkkit

- Role : Yuccas de mesa : marqueur et recherche rapide par empreinte pour la famille yucca, acteur direct du volet 276.
- D : yuccafoldkit, xerusdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yucca gagne un mode differentiel avec empreintes stables.

### 27598 yuccaguardkit

- Role : Yuccas de mesa : sentinelle a seuils avec reprise mesuree pour la famille yucca, acteur direct du volet 276.
- D : yuccamarkkit, xerusdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yucca gagne un mode differentiel avec escalation encadree.

### 27599 yuccaledgerkit

- Role : Yuccas de mesa : etat des evenements horodate pour la famille yucca, acteur direct du volet 276.
- D : yuccaguardkit, xerusdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, yeti, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille yucca gagne un mode differentiel avec export nettoye.

### 27600 yuccadrillkit

- Role : Yuccas de mesa : exercice complet de bout en bout avec rapport pour la famille yucca, acteur direct du volet 276.
- D : yuccaledgerkit, xerusdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, yeti, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille yucca gagne un mode differentiel avec scenarios tournes.  
Fin du volet 276 (27501 a 27600).
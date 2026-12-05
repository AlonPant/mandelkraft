# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 157 (15601 a 15700)

Volet 157 : 100 monolithes numerotes de 15601 a 15700, dependances et noms verifies mecaniquement contre les volets 1 a V-1 (volets 1 a V-1), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a V-1, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 15700.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a V-1 issus des canvases livres, ranges de 1561 a 1570 avec rappel des volets 1 a V-1 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

gymnote|Gymnotes de fouillis  
liard|Liards de tranchet  
macaron|Macarons de guinguette  
martinet|Martinets de forge  
miton|Mitons de lavoir  
morion|Morions de lansquenet  
murex|Murex de teinture  
paradis|Paradis de canard  
piston|Pistons de cylindre  
plastron|Plastrons de tournoi

## Lot 1561 (Gymnotes de fouillis) (monolithes 15601 a 15610) —

### 15601 gymnotesealkit

- Role : Gymnotes de fouillis : registre canonique signe pour la famille gymnote, acteur direct du volet 157.
- D : learningkit, feutreplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gymnote gagne un mode differentiel avec signature locale.

### 15602 gymnotegatekit

- Role : Gymnotes de fouillis : porte d acces avec erreurs explicites et reprise a la barre pour la famille gymnote, acteur direct du volet 157.
- D : gymnotesealkit, feutreplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gymnote gagne un mode differentiel avec permissions explicites.

### 15603 gymnotelogkit

- Role : Gymnotes de fouillis : journal avec rotation et lecture rejouable pour la famille gymnote, acteur direct du volet 157.
- D : gymnotegatekit, feutreplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gymnote gagne un mode differentiel avec retention parametree.

### 15604 gymnotepickkit

- Role : Gymnotes de fouillis : echantillonneur selectif pondere pour la famille gymnote, acteur direct du volet 157.
- D : gymnotelogkit, feutreplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gymnote gagne un mode differentiel avec poids ajustables.

### 15605 gymnotefoldkit

- Role : Gymnotes de fouillis : pliage de cas identiques avec consommation pour la famille gymnote, acteur direct du volet 157.
- D : gymnotepickkit, feutreplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gymnote gagne un mode differentiel avec prises finies.

### 15606 gymnotemarkkit

- Role : Gymnotes de fouillis : marqueur et recherche rapide par empreinte pour la famille gymnote, acteur direct du volet 157.
- D : gymnotefoldkit, feutreplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gymnote gagne un mode differentiel avec empreintes stables.

### 15607 gymnoteguardkit

- Role : Gymnotes de fouillis : sentinelle a seuils avec reprise mesuree pour la famille gymnote, acteur direct du volet 157.
- D : gymnotemarkkit, feutreplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gymnote gagne un mode differentiel avec escalation encadree.

### 15608 gymnoteledgerkit

- Role : Gymnotes de fouillis : etat des evenements horodate pour la famille gymnote, acteur direct du volet 157.
- D : gymnoteguardkit, feutreplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gymnote gagne un mode differentiel avec export nettoye.

### 15609 gymnotedrillkit

- Role : Gymnotes de fouillis : exercice complet de bout en bout avec rapport pour la famille gymnote, acteur direct du volet 157.
- D : gymnoteledgerkit, feutreplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille gymnote gagne un mode differentiel avec scenarios tournes.

### 15610 gymnoteplankkit

- Role : Gymnotes de fouillis : cadre de resultats planifies et revus pour la famille gymnote, acteur direct du volet 157.
- D : gymnotedrillkit, feutreplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gymnote gagne un mode differentiel avec jalons coches.

## Lot 1562 (Liards de tranchet) (monolithes 15611 a 15620) —

### 15611 liardgatekit

- Role : Liards de tranchet : porte d acces avec erreurs explicites et reprise a la barre pour la famille liard, acteur direct du volet 157.
- D : learningkit, flamantsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liard gagne un mode differentiel avec permissions explicites.

### 15612 liardlogkit

- Role : Liards de tranchet : journal avec rotation et lecture rejouable pour la famille liard, acteur direct du volet 157.
- D : liardgatekit, flamantsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liard gagne un mode differentiel avec retention parametree.

### 15613 liardpickkit

- Role : Liards de tranchet : echantillonneur selectif pondere pour la famille liard, acteur direct du volet 157.
- D : liardlogkit, flamantsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liard gagne un mode differentiel avec poids ajustables.

### 15614 liardfoldkit

- Role : Liards de tranchet : pliage de cas identiques avec consommation pour la famille liard, acteur direct du volet 157.
- D : liardpickkit, flamantsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liard gagne un mode differentiel avec prises finies.

### 15615 liardmarkkit

- Role : Liards de tranchet : marqueur et recherche rapide par empreinte pour la famille liard, acteur direct du volet 157.
- D : liardfoldkit, flamantsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liard gagne un mode differentiel avec empreintes stables.

### 15616 liardguardkit

- Role : Liards de tranchet : sentinelle a seuils avec reprise mesuree pour la famille liard, acteur direct du volet 157.
- D : liardmarkkit, flamantsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liard gagne un mode differentiel avec escalation encadree.

### 15617 liardledgerkit

- Role : Liards de tranchet : etat des evenements horodate pour la famille liard, acteur direct du volet 157.
- D : liardguardkit, flamantsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liard gagne un mode differentiel avec export nettoye.

### 15618 liarddrillkit

- Role : Liards de tranchet : exercice complet de bout en bout avec rapport pour la famille liard, acteur direct du volet 157.
- D : liardledgerkit, flamantsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille liard gagne un mode differentiel avec scenarios tournes.

### 15619 liardplankkit

- Role : Liards de tranchet : cadre de resultats planifies et revus pour la famille liard, acteur direct du volet 157.
- D : liarddrillkit, flamantsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liard gagne un mode differentiel avec jalons coches.

### 15620 liardsealkit

- Role : Liards de tranchet : registre canonique signe pour la famille liard, acteur direct du volet 157.
- D : liardplankkit, flamantsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liard gagne un mode differentiel avec signature locale.

## Lot 1563 (Macarons de guinguette) (monolithes 15621 a 15630) —

### 15621 macaronlogkit

- Role : Macarons de guinguette : journal avec rotation et lecture rejouable pour la famille macaron, acteur direct du volet 157.
- D : learningkit, forbangatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille macaron gagne un mode differentiel avec retention parametree.

### 15622 macaronpickkit

- Role : Macarons de guinguette : echantillonneur selectif pondere pour la famille macaron, acteur direct du volet 157.
- D : macaronlogkit, forbangatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille macaron gagne un mode differentiel avec poids ajustables.

### 15623 macaronfoldkit

- Role : Macarons de guinguette : pliage de cas identiques avec consommation pour la famille macaron, acteur direct du volet 157.
- D : macaronpickkit, forbangatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille macaron gagne un mode differentiel avec prises finies.

### 15624 macaronmarkkit

- Role : Macarons de guinguette : marqueur et recherche rapide par empreinte pour la famille macaron, acteur direct du volet 157.
- D : macaronfoldkit, forbangatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille macaron gagne un mode differentiel avec empreintes stables.

### 15625 macaronguardkit

- Role : Macarons de guinguette : sentinelle a seuils avec reprise mesuree pour la famille macaron, acteur direct du volet 157.
- D : macaronmarkkit, forbangatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille macaron gagne un mode differentiel avec escalation encadree.

### 15626 macaronledgerkit

- Role : Macarons de guinguette : etat des evenements horodate pour la famille macaron, acteur direct du volet 157.
- D : macaronguardkit, forbangatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille macaron gagne un mode differentiel avec export nettoye.

### 15627 macarondrillkit

- Role : Macarons de guinguette : exercice complet de bout en bout avec rapport pour la famille macaron, acteur direct du volet 157.
- D : macaronledgerkit, forbangatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille macaron gagne un mode differentiel avec scenarios tournes.

### 15628 macaronplankkit

- Role : Macarons de guinguette : cadre de resultats planifies et revus pour la famille macaron, acteur direct du volet 157.
- D : macarondrillkit, forbangatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille macaron gagne un mode differentiel avec jalons coches.

### 15629 macaronsealkit

- Role : Macarons de guinguette : registre canonique signe pour la famille macaron, acteur direct du volet 157.
- D : macaronplankkit, forbangatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille macaron gagne un mode differentiel avec signature locale.

### 15630 macarongatekit

- Role : Macarons de guinguette : porte d acces avec erreurs explicites et reprise a la barre pour la famille macaron, acteur direct du volet 157.
- D : macaronsealkit, forbangatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille macaron gagne un mode differentiel avec permissions explicites.

## Lot 1564 (Martinets de forge) (monolithes 15631 a 15640) —

### 15631 martinetpickkit

- Role : Martinets de forge : echantillonneur selectif pondere pour la famille martinet, acteur direct du volet 157.
- D : learningkit, gabarelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille martinet gagne un mode differentiel avec poids ajustables.

### 15632 martinetfoldkit

- Role : Martinets de forge : pliage de cas identiques avec consommation pour la famille martinet, acteur direct du volet 157.
- D : martinetpickkit, gabarelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille martinet gagne un mode differentiel avec prises finies.

### 15633 martinetmarkkit

- Role : Martinets de forge : marqueur et recherche rapide par empreinte pour la famille martinet, acteur direct du volet 157.
- D : martinetfoldkit, gabarelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille martinet gagne un mode differentiel avec empreintes stables.

### 15634 martinetguardkit

- Role : Martinets de forge : sentinelle a seuils avec reprise mesuree pour la famille martinet, acteur direct du volet 157.
- D : martinetmarkkit, gabarelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille martinet gagne un mode differentiel avec escalation encadree.

### 15635 martinetledgerkit

- Role : Martinets de forge : etat des evenements horodate pour la famille martinet, acteur direct du volet 157.
- D : martinetguardkit, gabarelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille martinet gagne un mode differentiel avec export nettoye.

### 15636 martinetdrillkit

- Role : Martinets de forge : exercice complet de bout en bout avec rapport pour la famille martinet, acteur direct du volet 157.
- D : martinetledgerkit, gabarelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille martinet gagne un mode differentiel avec scenarios tournes.

### 15637 martinetplankkit

- Role : Martinets de forge : cadre de resultats planifies et revus pour la famille martinet, acteur direct du volet 157.
- D : martinetdrillkit, gabarelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille martinet gagne un mode differentiel avec jalons coches.

### 15638 martinetsealkit

- Role : Martinets de forge : registre canonique signe pour la famille martinet, acteur direct du volet 157.
- D : martinetplankkit, gabarelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille martinet gagne un mode differentiel avec signature locale.

### 15639 martinetgatekit

- Role : Martinets de forge : porte d acces avec erreurs explicites et reprise a la barre pour la famille martinet, acteur direct du volet 157.
- D : martinetsealkit, gabarelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille martinet gagne un mode differentiel avec permissions explicites.

### 15640 martinetlogkit

- Role : Martinets de forge : journal avec rotation et lecture rejouable pour la famille martinet, acteur direct du volet 157.
- D : martinetgatekit, gabarelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille martinet gagne un mode differentiel avec retention parametree.

## Lot 1565 (Mitons de lavoir) (monolithes 15641 a 15650) —

### 15641 mitonfoldkit

- Role : Mitons de lavoir : pliage de cas identiques avec consommation pour la famille miton, acteur direct du volet 157.
- D : learningkit, goupilpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille miton gagne un mode differentiel avec prises finies.

### 15642 mitonmarkkit

- Role : Mitons de lavoir : marqueur et recherche rapide par empreinte pour la famille miton, acteur direct du volet 157.
- D : mitonfoldkit, goupilpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille miton gagne un mode differentiel avec empreintes stables.

### 15643 mitonguardkit

- Role : Mitons de lavoir : sentinelle a seuils avec reprise mesuree pour la famille miton, acteur direct du volet 157.
- D : mitonmarkkit, goupilpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille miton gagne un mode differentiel avec escalation encadree.

### 15644 mitonledgerkit

- Role : Mitons de lavoir : etat des evenements horodate pour la famille miton, acteur direct du volet 157.
- D : mitonguardkit, goupilpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille miton gagne un mode differentiel avec export nettoye.

### 15645 mitondrillkit

- Role : Mitons de lavoir : exercice complet de bout en bout avec rapport pour la famille miton, acteur direct du volet 157.
- D : mitonledgerkit, goupilpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille miton gagne un mode differentiel avec scenarios tournes.

### 15646 mitonplankkit

- Role : Mitons de lavoir : cadre de resultats planifies et revus pour la famille miton, acteur direct du volet 157.
- D : mitondrillkit, goupilpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille miton gagne un mode differentiel avec jalons coches.

### 15647 mitonsealkit

- Role : Mitons de lavoir : registre canonique signe pour la famille miton, acteur direct du volet 157.
- D : mitonplankkit, goupilpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille miton gagne un mode differentiel avec signature locale.

### 15648 mitongatekit

- Role : Mitons de lavoir : porte d acces avec erreurs explicites et reprise a la barre pour la famille miton, acteur direct du volet 157.
- D : mitonsealkit, goupilpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille miton gagne un mode differentiel avec permissions explicites.

### 15649 mitonlogkit

- Role : Mitons de lavoir : journal avec rotation et lecture rejouable pour la famille miton, acteur direct du volet 157.
- D : mitongatekit, goupilpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille miton gagne un mode differentiel avec retention parametree.

### 15650 mitonpickkit

- Role : Mitons de lavoir : echantillonneur selectif pondere pour la famille miton, acteur direct du volet 157.
- D : mitonlogkit, goupilpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille miton gagne un mode differentiel avec poids ajustables.

## Lot 1566 (Morions de lansquenet) (monolithes 15651 a 15660) —

### 15651 morionmarkkit

- Role : Morions de lansquenet : marqueur et recherche rapide par empreinte pour la famille morion, acteur direct du volet 157.
- D : learningkit, goussetfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille morion gagne un mode differentiel avec empreintes stables.

### 15652 morionguardkit

- Role : Morions de lansquenet : sentinelle a seuils avec reprise mesuree pour la famille morion, acteur direct du volet 157.
- D : morionmarkkit, goussetfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille morion gagne un mode differentiel avec escalation encadree.

### 15653 morionledgerkit

- Role : Morions de lansquenet : etat des evenements horodate pour la famille morion, acteur direct du volet 157.
- D : morionguardkit, goussetfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille morion gagne un mode differentiel avec export nettoye.

### 15654 moriondrillkit

- Role : Morions de lansquenet : exercice complet de bout en bout avec rapport pour la famille morion, acteur direct du volet 157.
- D : morionledgerkit, goussetfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille morion gagne un mode differentiel avec scenarios tournes.

### 15655 morionplankkit

- Role : Morions de lansquenet : cadre de resultats planifies et revus pour la famille morion, acteur direct du volet 157.
- D : moriondrillkit, goussetfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille morion gagne un mode differentiel avec jalons coches.

### 15656 morionsealkit

- Role : Morions de lansquenet : registre canonique signe pour la famille morion, acteur direct du volet 157.
- D : morionplankkit, goussetfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille morion gagne un mode differentiel avec signature locale.

### 15657 moriongatekit

- Role : Morions de lansquenet : porte d acces avec erreurs explicites et reprise a la barre pour la famille morion, acteur direct du volet 157.
- D : morionsealkit, goussetfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille morion gagne un mode differentiel avec permissions explicites.

### 15658 morionlogkit

- Role : Morions de lansquenet : journal avec rotation et lecture rejouable pour la famille morion, acteur direct du volet 157.
- D : moriongatekit, goussetfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille morion gagne un mode differentiel avec retention parametree.

### 15659 morionpickkit

- Role : Morions de lansquenet : echantillonneur selectif pondere pour la famille morion, acteur direct du volet 157.
- D : morionlogkit, goussetfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille morion gagne un mode differentiel avec poids ajustables.

### 15660 morionfoldkit

- Role : Morions de lansquenet : pliage de cas identiques avec consommation pour la famille morion, acteur direct du volet 157.
- D : morionpickkit, goussetfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille morion gagne un mode differentiel avec prises finies.

## Lot 1567 (Murex de teinture) (monolithes 15661 a 15670) —

### 15661 murexguardkit

- Role : Murex de teinture : sentinelle a seuils avec reprise mesuree pour la famille murex, acteur direct du volet 157.
- D : learningkit, grappinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille murex gagne un mode differentiel avec escalation encadree.

### 15662 murexledgerkit

- Role : Murex de teinture : etat des evenements horodate pour la famille murex, acteur direct du volet 157.
- D : murexguardkit, grappinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille murex gagne un mode differentiel avec export nettoye.

### 15663 murexdrillkit

- Role : Murex de teinture : exercice complet de bout en bout avec rapport pour la famille murex, acteur direct du volet 157.
- D : murexledgerkit, grappinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille murex gagne un mode differentiel avec scenarios tournes.

### 15664 murexplankkit

- Role : Murex de teinture : cadre de resultats planifies et revus pour la famille murex, acteur direct du volet 157.
- D : murexdrillkit, grappinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille murex gagne un mode differentiel avec jalons coches.

### 15665 murexsealkit

- Role : Murex de teinture : registre canonique signe pour la famille murex, acteur direct du volet 157.
- D : murexplankkit, grappinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille murex gagne un mode differentiel avec signature locale.

### 15666 murexgatekit

- Role : Murex de teinture : porte d acces avec erreurs explicites et reprise a la barre pour la famille murex, acteur direct du volet 157.
- D : murexsealkit, grappinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille murex gagne un mode differentiel avec permissions explicites.

### 15667 murexlogkit

- Role : Murex de teinture : journal avec rotation et lecture rejouable pour la famille murex, acteur direct du volet 157.
- D : murexgatekit, grappinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille murex gagne un mode differentiel avec retention parametree.

### 15668 murexpickkit

- Role : Murex de teinture : echantillonneur selectif pondere pour la famille murex, acteur direct du volet 157.
- D : murexlogkit, grappinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille murex gagne un mode differentiel avec poids ajustables.

### 15669 murexfoldkit

- Role : Murex de teinture : pliage de cas identiques avec consommation pour la famille murex, acteur direct du volet 157.
- D : murexpickkit, grappinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille murex gagne un mode differentiel avec prises finies.

### 15670 murexmarkkit

- Role : Murex de teinture : marqueur et recherche rapide par empreinte pour la famille murex, acteur direct du volet 157.
- D : murexfoldkit, grappinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille murex gagne un mode differentiel avec empreintes stables.

## Lot 1568 (Paradis de canard) (monolithes 15671 a 15680) —

### 15671 paradisledgerkit

- Role : Paradis de canard : etat des evenements horodate pour la famille paradis, acteur direct du volet 157.
- D : learningkit, gravillonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille paradis gagne un mode differentiel avec export nettoye.

### 15672 paradisdrillkit

- Role : Paradis de canard : exercice complet de bout en bout avec rapport pour la famille paradis, acteur direct du volet 157.
- D : paradisledgerkit, gravillonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille paradis gagne un mode differentiel avec scenarios tournes.

### 15673 paradisplankkit

- Role : Paradis de canard : cadre de resultats planifies et revus pour la famille paradis, acteur direct du volet 157.
- D : paradisdrillkit, gravillonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille paradis gagne un mode differentiel avec jalons coches.

### 15674 paradissealkit

- Role : Paradis de canard : registre canonique signe pour la famille paradis, acteur direct du volet 157.
- D : paradisplankkit, gravillonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille paradis gagne un mode differentiel avec signature locale.

### 15675 paradisgatekit

- Role : Paradis de canard : porte d acces avec erreurs explicites et reprise a la barre pour la famille paradis, acteur direct du volet 157.
- D : paradissealkit, gravillonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille paradis gagne un mode differentiel avec permissions explicites.

### 15676 paradislogkit

- Role : Paradis de canard : journal avec rotation et lecture rejouable pour la famille paradis, acteur direct du volet 157.
- D : paradisgatekit, gravillonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille paradis gagne un mode differentiel avec retention parametree.

### 15677 paradispickkit

- Role : Paradis de canard : echantillonneur selectif pondere pour la famille paradis, acteur direct du volet 157.
- D : paradislogkit, gravillonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille paradis gagne un mode differentiel avec poids ajustables.

### 15678 paradisfoldkit

- Role : Paradis de canard : pliage de cas identiques avec consommation pour la famille paradis, acteur direct du volet 157.
- D : paradispickkit, gravillonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille paradis gagne un mode differentiel avec prises finies.

### 15679 paradismarkkit

- Role : Paradis de canard : marqueur et recherche rapide par empreinte pour la famille paradis, acteur direct du volet 157.
- D : paradisfoldkit, gravillonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille paradis gagne un mode differentiel avec empreintes stables.

### 15680 paradisguardkit

- Role : Paradis de canard : sentinelle a seuils avec reprise mesuree pour la famille paradis, acteur direct du volet 157.
- D : paradismarkkit, gravillonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille paradis gagne un mode differentiel avec escalation encadree.

## Lot 1569 (Pistons de cylindre) (monolithes 15681 a 15690) —

### 15681 pistondrillkit

- Role : Pistons de cylindre : exercice complet de bout en bout avec rapport pour la famille piston, acteur direct du volet 157.
- D : learningkit, guanoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille piston gagne un mode differentiel avec scenarios tournes.

### 15682 pistonplankkit

- Role : Pistons de cylindre : cadre de resultats planifies et revus pour la famille piston, acteur direct du volet 157.
- D : pistondrillkit, guanoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piston gagne un mode differentiel avec jalons coches.

### 15683 pistonsealkit

- Role : Pistons de cylindre : registre canonique signe pour la famille piston, acteur direct du volet 157.
- D : pistonplankkit, guanoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piston gagne un mode differentiel avec signature locale.

### 15684 pistongatekit

- Role : Pistons de cylindre : porte d acces avec erreurs explicites et reprise a la barre pour la famille piston, acteur direct du volet 157.
- D : pistonsealkit, guanoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piston gagne un mode differentiel avec permissions explicites.

### 15685 pistonlogkit

- Role : Pistons de cylindre : journal avec rotation et lecture rejouable pour la famille piston, acteur direct du volet 157.
- D : pistongatekit, guanoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piston gagne un mode differentiel avec retention parametree.

### 15686 pistonpickkit

- Role : Pistons de cylindre : echantillonneur selectif pondere pour la famille piston, acteur direct du volet 157.
- D : pistonlogkit, guanoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piston gagne un mode differentiel avec poids ajustables.

### 15687 pistonfoldkit

- Role : Pistons de cylindre : pliage de cas identiques avec consommation pour la famille piston, acteur direct du volet 157.
- D : pistonpickkit, guanoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piston gagne un mode differentiel avec prises finies.

### 15688 pistonmarkkit

- Role : Pistons de cylindre : marqueur et recherche rapide par empreinte pour la famille piston, acteur direct du volet 157.
- D : pistonfoldkit, guanoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piston gagne un mode differentiel avec empreintes stables.

### 15689 pistonguardkit

- Role : Pistons de cylindre : sentinelle a seuils avec reprise mesuree pour la famille piston, acteur direct du volet 157.
- D : pistonmarkkit, guanoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piston gagne un mode differentiel avec escalation encadree.

### 15690 pistonledgerkit

- Role : Pistons de cylindre : etat des evenements horodate pour la famille piston, acteur direct du volet 157.
- D : pistonguardkit, guanoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piston gagne un mode differentiel avec export nettoye.

## Lot 1570 (gouvernance bilan des 15700) (monolithes 15691 a 15700) —

### 15691 plastronplankkit

- Role : gouvernance bilan des 15700 : cadre de resultats planifies et revus pour la famille plastron, acteur direct du volet 157.
- D : learningkit, gymkhanadrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille plastron gagne un mode differentiel avec jalons coches.

### 15692 plastronsealkit

- Role : gouvernance bilan des 15700 : registre canonique signe pour la famille plastron, acteur direct du volet 157.
- D : plastronplankkit, gymkhanadrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille plastron gagne un mode differentiel avec signature locale.

### 15693 plastrongatekit

- Role : gouvernance bilan des 15700 : porte d acces avec erreurs explicites et reprise a la barre pour la famille plastron, acteur direct du volet 157.
- D : plastronsealkit, gymkhanadrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille plastron gagne un mode differentiel avec permissions explicites.

### 15694 plastronlogkit

- Role : gouvernance bilan des 15700 : journal avec rotation et lecture rejouable pour la famille plastron, acteur direct du volet 157.
- D : plastrongatekit, gymkhanadrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille plastron gagne un mode differentiel avec retention parametree.

### 15695 plastronpickkit

- Role : gouvernance bilan des 15700 : echantillonneur selectif pondere pour la famille plastron, acteur direct du volet 157.
- D : plastronlogkit, gymkhanadrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille plastron gagne un mode differentiel avec poids ajustables.

### 15696 plastronfoldkit

- Role : gouvernance bilan des 15700 : pliage de cas identiques avec consommation pour la famille plastron, acteur direct du volet 157.
- D : plastronpickkit, gymkhanadrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille plastron gagne un mode differentiel avec prises finies.

### 15697 plastronmarkkit

- Role : gouvernance bilan des 15700 : marqueur et recherche rapide par empreinte pour la famille plastron, acteur direct du volet 157.
- D : plastronfoldkit, gymkhanadrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille plastron gagne un mode differentiel avec empreintes stables.

### 15698 plastronguardkit

- Role : gouvernance bilan des 15700 : sentinelle a seuils avec reprise mesuree pour la famille plastron, acteur direct du volet 157.
- D : plastronmarkkit, gymkhanadrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille plastron gagne un mode differentiel avec escalation encadree.

### 15699 plastronledgerkit

- Role : gouvernance bilan des 15700 : etat des evenements horodate pour la famille plastron, acteur direct du volet 157.
- D : plastronguardkit, gymkhanadrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille plastron gagne un mode differentiel avec export nettoye.

### 15700 plastrondrillkit

- Role : gouvernance bilan des 15700 : exercice complet de bout en bout avec rapport pour la famille plastron, acteur direct du volet 157.
- D : plastronledgerkit, gymkhanadrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille plastron gagne un mode differentiel avec scenarios tournes.  
Fin du volet 157 (15601 a 15700).
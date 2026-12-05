# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 275 (27401 a 27500)

Volet 275 : 100 monolithes numerotes de 27401 a 27500, dependances et noms verifies mecaniquement contre les volets 1 a 274 (volets 1 a 274), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 274, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 27500.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 274 issus des canvases livres, ranges de 2740 a 2750 avec rappel des volets 1 a 274 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

wagon|Wagons de fret  
wagonnet|Wagonnets de mine  
weekend|Weekends de chalet  
western|Westerns de prairie  
wharf|Wharfs de dock  
whisky|Whiskys de fut  
winch|Winchs de grue  
xebec|Xebecs de corsaire  
xenon|Xenons de projecteur  
xerus|Xerus de savane

## Lot 2740 (Wagons de fret) (monolithes 27401 a 27410) —

### 27401 wagonsealkit

- Role : Wagons de fret : registre canonique signe pour la famille wagon, acteur direct du volet 275.
- D : learningkit, visonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wagon gagne un mode differentiel avec signature locale.

### 27402 wagongatekit

- Role : Wagons de fret : porte d acces avec erreurs explicites et reprise a la barre pour la famille wagon, acteur direct du volet 275.
- D : wagonsealkit, visonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wagon gagne un mode differentiel avec permissions explicites.

### 27403 wagonlogkit

- Role : Wagons de fret : journal avec rotation et lecture rejouable pour la famille wagon, acteur direct du volet 275.
- D : wagongatekit, visonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wagon gagne un mode differentiel avec retention parametree.

### 27404 wagonpickkit

- Role : Wagons de fret : echantillonneur selectif pondere pour la famille wagon, acteur direct du volet 275.
- D : wagonlogkit, visonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wagon gagne un mode differentiel avec poids ajustables.

### 27405 wagonfoldkit

- Role : Wagons de fret : pliage de cas identiques avec consommation pour la famille wagon, acteur direct du volet 275.
- D : wagonpickkit, visonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wagon gagne un mode differentiel avec prises finies.

### 27406 wagonmarkkit

- Role : Wagons de fret : marqueur et recherche rapide par empreinte pour la famille wagon, acteur direct du volet 275.
- D : wagonfoldkit, visonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wagon gagne un mode differentiel avec empreintes stables.

### 27407 wagonguardkit

- Role : Wagons de fret : sentinelle a seuils avec reprise mesuree pour la famille wagon, acteur direct du volet 275.
- D : wagonmarkkit, visonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wagon gagne un mode differentiel avec escalation encadree.

### 27408 wagonledgerkit

- Role : Wagons de fret : etat des evenements horodate pour la famille wagon, acteur direct du volet 275.
- D : wagonguardkit, visonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wagon gagne un mode differentiel avec export nettoye.

### 27409 wagondrillkit

- Role : Wagons de fret : exercice complet de bout en bout avec rapport pour la famille wagon, acteur direct du volet 275.
- D : wagonledgerkit, visonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, wharf, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille wagon gagne un mode differentiel avec scenarios tournes.

### 27410 wagonplankkit

- Role : Wagons de fret : cadre de resultats planifies et revus pour la famille wagon, acteur direct du volet 275.
- D : wagondrillkit, visonplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wagon gagne un mode differentiel avec jalons coches.

## Lot 2741 (Wagonnets de mine) (monolithes 27411 a 27420) —

### 27411 wagonnetgatekit

- Role : Wagonnets de mine : porte d acces avec erreurs explicites et reprise a la barre pour la famille wagonnet, acteur direct du volet 275.
- D : learningkit, vistasealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wagonnet gagne un mode differentiel avec permissions explicites.

### 27412 wagonnetlogkit

- Role : Wagonnets de mine : journal avec rotation et lecture rejouable pour la famille wagonnet, acteur direct du volet 275.
- D : wagonnetgatekit, vistasealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wagonnet gagne un mode differentiel avec retention parametree.

### 27413 wagonnetpickkit

- Role : Wagonnets de mine : echantillonneur selectif pondere pour la famille wagonnet, acteur direct du volet 275.
- D : wagonnetlogkit, vistasealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wagonnet gagne un mode differentiel avec poids ajustables.

### 27414 wagonnetfoldkit

- Role : Wagonnets de mine : pliage de cas identiques avec consommation pour la famille wagonnet, acteur direct du volet 275.
- D : wagonnetpickkit, vistasealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wagonnet gagne un mode differentiel avec prises finies.

### 27415 wagonnetmarkkit

- Role : Wagonnets de mine : marqueur et recherche rapide par empreinte pour la famille wagonnet, acteur direct du volet 275.
- D : wagonnetfoldkit, vistasealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wagonnet gagne un mode differentiel avec empreintes stables.

### 27416 wagonnetguardkit

- Role : Wagonnets de mine : sentinelle a seuils avec reprise mesuree pour la famille wagonnet, acteur direct du volet 275.
- D : wagonnetmarkkit, vistasealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wagonnet gagne un mode differentiel avec escalation encadree.

### 27417 wagonnetledgerkit

- Role : Wagonnets de mine : etat des evenements horodate pour la famille wagonnet, acteur direct du volet 275.
- D : wagonnetguardkit, vistasealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wagonnet gagne un mode differentiel avec export nettoye.

### 27418 wagonnetdrillkit

- Role : Wagonnets de mine : exercice complet de bout en bout avec rapport pour la famille wagonnet, acteur direct du volet 275.
- D : wagonnetledgerkit, vistasealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, wharf, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille wagonnet gagne un mode differentiel avec scenarios tournes.

### 27419 wagonnetplankkit

- Role : Wagonnets de mine : cadre de resultats planifies et revus pour la famille wagonnet, acteur direct du volet 275.
- D : wagonnetdrillkit, vistasealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wagonnet gagne un mode differentiel avec jalons coches.

### 27420 wagonnetsealkit

- Role : Wagonnets de mine : registre canonique signe pour la famille wagonnet, acteur direct du volet 275.
- D : wagonnetplankkit, vistasealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wagonnet gagne un mode differentiel avec signature locale.

## Lot 2742 (Weekends de chalet) (monolithes 27421 a 27430) —

### 27421 weekendlogkit

- Role : Weekends de chalet : journal avec rotation et lecture rejouable pour la famille weekend, acteur direct du volet 275.
- D : learningkit, vivacegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille weekend gagne un mode differentiel avec retention parametree.

### 27422 weekendpickkit

- Role : Weekends de chalet : echantillonneur selectif pondere pour la famille weekend, acteur direct du volet 275.
- D : weekendlogkit, vivacegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille weekend gagne un mode differentiel avec poids ajustables.

### 27423 weekendfoldkit

- Role : Weekends de chalet : pliage de cas identiques avec consommation pour la famille weekend, acteur direct du volet 275.
- D : weekendpickkit, vivacegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille weekend gagne un mode differentiel avec prises finies.

### 27424 weekendmarkkit

- Role : Weekends de chalet : marqueur et recherche rapide par empreinte pour la famille weekend, acteur direct du volet 275.
- D : weekendfoldkit, vivacegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille weekend gagne un mode differentiel avec empreintes stables.

### 27425 weekendguardkit

- Role : Weekends de chalet : sentinelle a seuils avec reprise mesuree pour la famille weekend, acteur direct du volet 275.
- D : weekendmarkkit, vivacegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille weekend gagne un mode differentiel avec escalation encadree.

### 27426 weekendledgerkit

- Role : Weekends de chalet : etat des evenements horodate pour la famille weekend, acteur direct du volet 275.
- D : weekendguardkit, vivacegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille weekend gagne un mode differentiel avec export nettoye.

### 27427 weekenddrillkit

- Role : Weekends de chalet : exercice complet de bout en bout avec rapport pour la famille weekend, acteur direct du volet 275.
- D : weekendledgerkit, vivacegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, wharf, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille weekend gagne un mode differentiel avec scenarios tournes.

### 27428 weekendplankkit

- Role : Weekends de chalet : cadre de resultats planifies et revus pour la famille weekend, acteur direct du volet 275.
- D : weekenddrillkit, vivacegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille weekend gagne un mode differentiel avec jalons coches.

### 27429 weekendsealkit

- Role : Weekends de chalet : registre canonique signe pour la famille weekend, acteur direct du volet 275.
- D : weekendplankkit, vivacegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille weekend gagne un mode differentiel avec signature locale.

### 27430 weekendgatekit

- Role : Weekends de chalet : porte d acces avec erreurs explicites et reprise a la barre pour la famille weekend, acteur direct du volet 275.
- D : weekendsealkit, vivacegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille weekend gagne un mode differentiel avec permissions explicites.

## Lot 2743 (Westerns de prairie) (monolithes 27431 a 27440) —

### 27431 westernpickkit

- Role : Westerns de prairie : echantillonneur selectif pondere pour la famille western, acteur direct du volet 275.
- D : learningkit, vivantlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille western gagne un mode differentiel avec poids ajustables.

### 27432 westernfoldkit

- Role : Westerns de prairie : pliage de cas identiques avec consommation pour la famille western, acteur direct du volet 275.
- D : westernpickkit, vivantlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille western gagne un mode differentiel avec prises finies.

### 27433 westernmarkkit

- Role : Westerns de prairie : marqueur et recherche rapide par empreinte pour la famille western, acteur direct du volet 275.
- D : westernfoldkit, vivantlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille western gagne un mode differentiel avec empreintes stables.

### 27434 westernguardkit

- Role : Westerns de prairie : sentinelle a seuils avec reprise mesuree pour la famille western, acteur direct du volet 275.
- D : westernmarkkit, vivantlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille western gagne un mode differentiel avec escalation encadree.

### 27435 westernledgerkit

- Role : Westerns de prairie : etat des evenements horodate pour la famille western, acteur direct du volet 275.
- D : westernguardkit, vivantlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille western gagne un mode differentiel avec export nettoye.

### 27436 westerndrillkit

- Role : Westerns de prairie : exercice complet de bout en bout avec rapport pour la famille western, acteur direct du volet 275.
- D : westernledgerkit, vivantlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, wharf, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille western gagne un mode differentiel avec scenarios tournes.

### 27437 westernplankkit

- Role : Westerns de prairie : cadre de resultats planifies et revus pour la famille western, acteur direct du volet 275.
- D : westerndrillkit, vivantlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille western gagne un mode differentiel avec jalons coches.

### 27438 westernsealkit

- Role : Westerns de prairie : registre canonique signe pour la famille western, acteur direct du volet 275.
- D : westernplankkit, vivantlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille western gagne un mode differentiel avec signature locale.

### 27439 westerngatekit

- Role : Westerns de prairie : porte d acces avec erreurs explicites et reprise a la barre pour la famille western, acteur direct du volet 275.
- D : westernsealkit, vivantlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille western gagne un mode differentiel avec permissions explicites.

### 27440 westernlogkit

- Role : Westerns de prairie : journal avec rotation et lecture rejouable pour la famille western, acteur direct du volet 275.
- D : westerngatekit, vivantlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille western gagne un mode differentiel avec retention parametree.

## Lot 2744 (Wharfs de dock) (monolithes 27441 a 27450) —

### 27441 wharffoldkit

- Role : Wharfs de dock : pliage de cas identiques avec consommation pour la famille wharf, acteur direct du volet 275.
- D : learningkit, vivepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wharf gagne un mode differentiel avec prises finies.

### 27442 wharfmarkkit

- Role : Wharfs de dock : marqueur et recherche rapide par empreinte pour la famille wharf, acteur direct du volet 275.
- D : wharffoldkit, vivepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wharf gagne un mode differentiel avec empreintes stables.

### 27443 wharfguardkit

- Role : Wharfs de dock : sentinelle a seuils avec reprise mesuree pour la famille wharf, acteur direct du volet 275.
- D : wharfmarkkit, vivepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wharf gagne un mode differentiel avec escalation encadree.

### 27444 wharfledgerkit

- Role : Wharfs de dock : etat des evenements horodate pour la famille wharf, acteur direct du volet 275.
- D : wharfguardkit, vivepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wharf gagne un mode differentiel avec export nettoye.

### 27445 wharfdrillkit

- Role : Wharfs de dock : exercice complet de bout en bout avec rapport pour la famille wharf, acteur direct du volet 275.
- D : wharfledgerkit, vivepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, wharf, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille wharf gagne un mode differentiel avec scenarios tournes.

### 27446 wharfplankkit

- Role : Wharfs de dock : cadre de resultats planifies et revus pour la famille wharf, acteur direct du volet 275.
- D : wharfdrillkit, vivepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wharf gagne un mode differentiel avec jalons coches.

### 27447 wharfsealkit

- Role : Wharfs de dock : registre canonique signe pour la famille wharf, acteur direct du volet 275.
- D : wharfplankkit, vivepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wharf gagne un mode differentiel avec signature locale.

### 27448 wharfgatekit

- Role : Wharfs de dock : porte d acces avec erreurs explicites et reprise a la barre pour la famille wharf, acteur direct du volet 275.
- D : wharfsealkit, vivepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wharf gagne un mode differentiel avec permissions explicites.

### 27449 wharflogkit

- Role : Wharfs de dock : journal avec rotation et lecture rejouable pour la famille wharf, acteur direct du volet 275.
- D : wharfgatekit, vivepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wharf gagne un mode differentiel avec retention parametree.

### 27450 wharfpickkit

- Role : Wharfs de dock : echantillonneur selectif pondere pour la famille wharf, acteur direct du volet 275.
- D : wharflogkit, vivepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille wharf gagne un mode differentiel avec poids ajustables.

## Lot 2745 (Whiskys de fut) (monolithes 27451 a 27460) —

### 27451 whiskymarkkit

- Role : Whiskys de fut : marqueur et recherche rapide par empreinte pour la famille whisky, acteur direct du volet 275.
- D : learningkit, vivierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille whisky gagne un mode differentiel avec empreintes stables.

### 27452 whiskyguardkit

- Role : Whiskys de fut : sentinelle a seuils avec reprise mesuree pour la famille whisky, acteur direct du volet 275.
- D : whiskymarkkit, vivierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille whisky gagne un mode differentiel avec escalation encadree.

### 27453 whiskyledgerkit

- Role : Whiskys de fut : etat des evenements horodate pour la famille whisky, acteur direct du volet 275.
- D : whiskyguardkit, vivierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille whisky gagne un mode differentiel avec export nettoye.

### 27454 whiskydrillkit

- Role : Whiskys de fut : exercice complet de bout en bout avec rapport pour la famille whisky, acteur direct du volet 275.
- D : whiskyledgerkit, vivierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, wharf, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille whisky gagne un mode differentiel avec scenarios tournes.

### 27455 whiskyplankkit

- Role : Whiskys de fut : cadre de resultats planifies et revus pour la famille whisky, acteur direct du volet 275.
- D : whiskydrillkit, vivierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille whisky gagne un mode differentiel avec jalons coches.

### 27456 whiskysealkit

- Role : Whiskys de fut : registre canonique signe pour la famille whisky, acteur direct du volet 275.
- D : whiskyplankkit, vivierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille whisky gagne un mode differentiel avec signature locale.

### 27457 whiskygatekit

- Role : Whiskys de fut : porte d acces avec erreurs explicites et reprise a la barre pour la famille whisky, acteur direct du volet 275.
- D : whiskysealkit, vivierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille whisky gagne un mode differentiel avec permissions explicites.

### 27458 whiskylogkit

- Role : Whiskys de fut : journal avec rotation et lecture rejouable pour la famille whisky, acteur direct du volet 275.
- D : whiskygatekit, vivierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille whisky gagne un mode differentiel avec retention parametree.

### 27459 whiskypickkit

- Role : Whiskys de fut : echantillonneur selectif pondere pour la famille whisky, acteur direct du volet 275.
- D : whiskylogkit, vivierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille whisky gagne un mode differentiel avec poids ajustables.

### 27460 whiskyfoldkit

- Role : Whiskys de fut : pliage de cas identiques avec consommation pour la famille whisky, acteur direct du volet 275.
- D : whiskypickkit, vivierfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille whisky gagne un mode differentiel avec prises finies.

## Lot 2746 (Winchs de grue) (monolithes 27461 a 27470) —

### 27461 winchguardkit

- Role : Winchs de grue : sentinelle a seuils avec reprise mesuree pour la famille winch, acteur direct du volet 275.
- D : learningkit, vociferationmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille winch gagne un mode differentiel avec escalation encadree.

### 27462 winchledgerkit

- Role : Winchs de grue : etat des evenements horodate pour la famille winch, acteur direct du volet 275.
- D : winchguardkit, vociferationmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille winch gagne un mode differentiel avec export nettoye.

### 27463 winchdrillkit

- Role : Winchs de grue : exercice complet de bout en bout avec rapport pour la famille winch, acteur direct du volet 275.
- D : winchledgerkit, vociferationmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, wharf, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille winch gagne un mode differentiel avec scenarios tournes.

### 27464 winchplankkit

- Role : Winchs de grue : cadre de resultats planifies et revus pour la famille winch, acteur direct du volet 275.
- D : winchdrillkit, vociferationmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille winch gagne un mode differentiel avec jalons coches.

### 27465 winchsealkit

- Role : Winchs de grue : registre canonique signe pour la famille winch, acteur direct du volet 275.
- D : winchplankkit, vociferationmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille winch gagne un mode differentiel avec signature locale.

### 27466 winchgatekit

- Role : Winchs de grue : porte d acces avec erreurs explicites et reprise a la barre pour la famille winch, acteur direct du volet 275.
- D : winchsealkit, vociferationmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille winch gagne un mode differentiel avec permissions explicites.

### 27467 winchlogkit

- Role : Winchs de grue : journal avec rotation et lecture rejouable pour la famille winch, acteur direct du volet 275.
- D : winchgatekit, vociferationmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille winch gagne un mode differentiel avec retention parametree.

### 27468 winchpickkit

- Role : Winchs de grue : echantillonneur selectif pondere pour la famille winch, acteur direct du volet 275.
- D : winchlogkit, vociferationmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille winch gagne un mode differentiel avec poids ajustables.

### 27469 winchfoldkit

- Role : Winchs de grue : pliage de cas identiques avec consommation pour la famille winch, acteur direct du volet 275.
- D : winchpickkit, vociferationmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille winch gagne un mode differentiel avec prises finies.

### 27470 winchmarkkit

- Role : Winchs de grue : marqueur et recherche rapide par empreinte pour la famille winch, acteur direct du volet 275.
- D : winchfoldkit, vociferationmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille winch gagne un mode differentiel avec empreintes stables.

## Lot 2747 (Xebecs de corsaire) (monolithes 27471 a 27480) —

### 27471 xebecledgerkit

- Role : Xebecs de corsaire : etat des evenements horodate pour la famille xebec, acteur direct du volet 275.
- D : learningkit, voyelleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xebec gagne un mode differentiel avec export nettoye.

### 27472 xebecdrillkit

- Role : Xebecs de corsaire : exercice complet de bout en bout avec rapport pour la famille xebec, acteur direct du volet 275.
- D : xebecledgerkit, voyelleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, wharf, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille xebec gagne un mode differentiel avec scenarios tournes.

### 27473 xebecplankkit

- Role : Xebecs de corsaire : cadre de resultats planifies et revus pour la famille xebec, acteur direct du volet 275.
- D : xebecdrillkit, voyelleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xebec gagne un mode differentiel avec jalons coches.

### 27474 xebecsealkit

- Role : Xebecs de corsaire : registre canonique signe pour la famille xebec, acteur direct du volet 275.
- D : xebecplankkit, voyelleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xebec gagne un mode differentiel avec signature locale.

### 27475 xebecgatekit

- Role : Xebecs de corsaire : porte d acces avec erreurs explicites et reprise a la barre pour la famille xebec, acteur direct du volet 275.
- D : xebecsealkit, voyelleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xebec gagne un mode differentiel avec permissions explicites.

### 27476 xebeclogkit

- Role : Xebecs de corsaire : journal avec rotation et lecture rejouable pour la famille xebec, acteur direct du volet 275.
- D : xebecgatekit, voyelleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xebec gagne un mode differentiel avec retention parametree.

### 27477 xebecpickkit

- Role : Xebecs de corsaire : echantillonneur selectif pondere pour la famille xebec, acteur direct du volet 275.
- D : xebeclogkit, voyelleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xebec gagne un mode differentiel avec poids ajustables.

### 27478 xebecfoldkit

- Role : Xebecs de corsaire : pliage de cas identiques avec consommation pour la famille xebec, acteur direct du volet 275.
- D : xebecpickkit, voyelleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xebec gagne un mode differentiel avec prises finies.

### 27479 xebecmarkkit

- Role : Xebecs de corsaire : marqueur et recherche rapide par empreinte pour la famille xebec, acteur direct du volet 275.
- D : xebecfoldkit, voyelleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xebec gagne un mode differentiel avec empreintes stables.

### 27480 xebecguardkit

- Role : Xebecs de corsaire : sentinelle a seuils avec reprise mesuree pour la famille xebec, acteur direct du volet 275.
- D : xebecmarkkit, voyelleguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xebec gagne un mode differentiel avec escalation encadree.

## Lot 2748 (Xenons de projecteur) (monolithes 27481 a 27490) —

### 27481 xenondrillkit

- Role : Xenons de projecteur : exercice complet de bout en bout avec rapport pour la famille xenon, acteur direct du volet 275.
- D : learningkit, vracledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, wharf, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille xenon gagne un mode differentiel avec scenarios tournes.

### 27482 xenonplankkit

- Role : Xenons de projecteur : cadre de resultats planifies et revus pour la famille xenon, acteur direct du volet 275.
- D : xenondrillkit, vracledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xenon gagne un mode differentiel avec jalons coches.

### 27483 xenonsealkit

- Role : Xenons de projecteur : registre canonique signe pour la famille xenon, acteur direct du volet 275.
- D : xenonplankkit, vracledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xenon gagne un mode differentiel avec signature locale.

### 27484 xenongatekit

- Role : Xenons de projecteur : porte d acces avec erreurs explicites et reprise a la barre pour la famille xenon, acteur direct du volet 275.
- D : xenonsealkit, vracledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xenon gagne un mode differentiel avec permissions explicites.

### 27485 xenonlogkit

- Role : Xenons de projecteur : journal avec rotation et lecture rejouable pour la famille xenon, acteur direct du volet 275.
- D : xenongatekit, vracledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xenon gagne un mode differentiel avec retention parametree.

### 27486 xenonpickkit

- Role : Xenons de projecteur : echantillonneur selectif pondere pour la famille xenon, acteur direct du volet 275.
- D : xenonlogkit, vracledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xenon gagne un mode differentiel avec poids ajustables.

### 27487 xenonfoldkit

- Role : Xenons de projecteur : pliage de cas identiques avec consommation pour la famille xenon, acteur direct du volet 275.
- D : xenonpickkit, vracledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xenon gagne un mode differentiel avec prises finies.

### 27488 xenonmarkkit

- Role : Xenons de projecteur : marqueur et recherche rapide par empreinte pour la famille xenon, acteur direct du volet 275.
- D : xenonfoldkit, vracledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xenon gagne un mode differentiel avec empreintes stables.

### 27489 xenonguardkit

- Role : Xenons de projecteur : sentinelle a seuils avec reprise mesuree pour la famille xenon, acteur direct du volet 275.
- D : xenonmarkkit, vracledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xenon gagne un mode differentiel avec escalation encadree.

### 27490 xenonledgerkit

- Role : Xenons de projecteur : etat des evenements horodate pour la famille xenon, acteur direct du volet 275.
- D : xenonguardkit, vracledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xenon gagne un mode differentiel avec export nettoye.

## Lot 2749 (Xerus de savane) (monolithes 27491 a 27500) —

### 27491 xerusplankkit

- Role : Xerus de savane : cadre de resultats planifies et revus pour la famille xerus, acteur direct du volet 275.
- D : learningkit, vrilledrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xerus gagne un mode differentiel avec jalons coches.

### 27492 xerussealkit

- Role : Xerus de savane : registre canonique signe pour la famille xerus, acteur direct du volet 275.
- D : xerusplankkit, vrilledrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xerus gagne un mode differentiel avec signature locale.

### 27493 xerusgatekit

- Role : Xerus de savane : porte d acces avec erreurs explicites et reprise a la barre pour la famille xerus, acteur direct du volet 275.
- D : xerussealkit, vrilledrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xerus gagne un mode differentiel avec permissions explicites.

### 27494 xeruslogkit

- Role : Xerus de savane : journal avec rotation et lecture rejouable pour la famille xerus, acteur direct du volet 275.
- D : xerusgatekit, vrilledrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xerus gagne un mode differentiel avec retention parametree.

### 27495 xeruspickkit

- Role : Xerus de savane : echantillonneur selectif pondere pour la famille xerus, acteur direct du volet 275.
- D : xeruslogkit, vrilledrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xerus gagne un mode differentiel avec poids ajustables.

### 27496 xerusfoldkit

- Role : Xerus de savane : pliage de cas identiques avec consommation pour la famille xerus, acteur direct du volet 275.
- D : xeruspickkit, vrilledrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xerus gagne un mode differentiel avec prises finies.

### 27497 xerusmarkkit

- Role : Xerus de savane : marqueur et recherche rapide par empreinte pour la famille xerus, acteur direct du volet 275.
- D : xerusfoldkit, vrilledrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xerus gagne un mode differentiel avec empreintes stables.

### 27498 xerusguardkit

- Role : Xerus de savane : sentinelle a seuils avec reprise mesuree pour la famille xerus, acteur direct du volet 275.
- D : xerusmarkkit, vrilledrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xerus gagne un mode differentiel avec escalation encadree.

### 27499 xerusledgerkit

- Role : Xerus de savane : etat des evenements horodate pour la famille xerus, acteur direct du volet 275.
- D : xerusguardkit, vrilledrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, wharf, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille xerus gagne un mode differentiel avec export nettoye.

### 27500 xerusdrillkit

- Role : Xerus de savane : exercice complet de bout en bout avec rapport pour la famille xerus, acteur direct du volet 275.
- D : xerusledgerkit, vrilledrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, wharf, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille xerus gagne un mode differentiel avec scenarios tournes.  
Fin du volet 275 (27401 a 27500).
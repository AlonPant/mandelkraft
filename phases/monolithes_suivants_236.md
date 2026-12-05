# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 236 (23501 a 23600)

Volet 236 : 100 monolithes numerotes de 23501 a 23600, dependances et noms verifies mecaniquement contre les volets 1 a 235 (volets 1 a 235), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 235, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 23600.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 235 issus des canvases livres, ranges de 2351 a 2360 avec rappel des volets 1 a 235 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

mesure|Mesures de toise  
metayer|Metayers de moitie  
metier|Metiers de boutique  
meuble|Meubles de merisier  
meule|Meules de foin  
meute|Meutes de chenil  
migrations|Migrations de transit  
mijotage|Mijotages de cocotte  
miroir|Miroirs de veneur  
modelage|Modelages de poterie

## Lot 2351 (Mesures de toise) (monolithes 23501 a 23510) —

### 23501 mesuresealkit

- Role : Mesures de toise : registre canonique signe pour la famille mesure, acteur direct du volet 236.
- D : learningkit, mecanicienplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mesure gagne un mode differentiel avec signature locale.

### 23502 mesuregatekit

- Role : Mesures de toise : porte d acces avec erreurs explicites et reprise a la barre pour la famille mesure, acteur direct du volet 236.
- D : mesuresealkit, mecanicienplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mesure gagne un mode differentiel avec permissions explicites.

### 23503 mesurelogkit

- Role : Mesures de toise : journal avec rotation et lecture rejouable pour la famille mesure, acteur direct du volet 236.
- D : mesuregatekit, mecanicienplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mesure gagne un mode differentiel avec retention parametree.

### 23504 mesurepickkit

- Role : Mesures de toise : echantillonneur selectif pondere pour la famille mesure, acteur direct du volet 236.
- D : mesurelogkit, mecanicienplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mesure gagne un mode differentiel avec poids ajustables.

### 23505 mesurefoldkit

- Role : Mesures de toise : pliage de cas identiques avec consommation pour la famille mesure, acteur direct du volet 236.
- D : mesurepickkit, mecanicienplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mesure gagne un mode differentiel avec prises finies.

### 23506 mesuremarkkit

- Role : Mesures de toise : marqueur et recherche rapide par empreinte pour la famille mesure, acteur direct du volet 236.
- D : mesurefoldkit, mecanicienplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mesure gagne un mode differentiel avec empreintes stables.

### 23507 mesureguardkit

- Role : Mesures de toise : sentinelle a seuils avec reprise mesuree pour la famille mesure, acteur direct du volet 236.
- D : mesuremarkkit, mecanicienplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mesure gagne un mode differentiel avec escalation encadree.

### 23508 mesureledgerkit

- Role : Mesures de toise : etat des evenements horodate pour la famille mesure, acteur direct du volet 236.
- D : mesureguardkit, mecanicienplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mesure gagne un mode differentiel avec export nettoye.

### 23509 mesuredrillkit

- Role : Mesures de toise : exercice complet de bout en bout avec rapport pour la famille mesure, acteur direct du volet 236.
- D : mesureledgerkit, mecanicienplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille mesure gagne un mode differentiel avec scenarios tournes.

### 23510 mesureplankkit

- Role : Mesures de toise : cadre de resultats planifies et revus pour la famille mesure, acteur direct du volet 236.
- D : mesuredrillkit, mecanicienplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mesure gagne un mode differentiel avec jalons coches.

## Lot 2352 (Metayers de moitie) (monolithes 23511 a 23520) —

### 23511 metayergatekit

- Role : Metayers de moitie : porte d acces avec erreurs explicites et reprise a la barre pour la famille metayer, acteur direct du volet 236.
- D : learningkit, mechesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille metayer gagne un mode differentiel avec permissions explicites.

### 23512 metayerlogkit

- Role : Metayers de moitie : journal avec rotation et lecture rejouable pour la famille metayer, acteur direct du volet 236.
- D : metayergatekit, mechesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille metayer gagne un mode differentiel avec retention parametree.

### 23513 metayerpickkit

- Role : Metayers de moitie : echantillonneur selectif pondere pour la famille metayer, acteur direct du volet 236.
- D : metayerlogkit, mechesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille metayer gagne un mode differentiel avec poids ajustables.

### 23514 metayerfoldkit

- Role : Metayers de moitie : pliage de cas identiques avec consommation pour la famille metayer, acteur direct du volet 236.
- D : metayerpickkit, mechesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille metayer gagne un mode differentiel avec prises finies.

### 23515 metayermarkkit

- Role : Metayers de moitie : marqueur et recherche rapide par empreinte pour la famille metayer, acteur direct du volet 236.
- D : metayerfoldkit, mechesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille metayer gagne un mode differentiel avec empreintes stables.

### 23516 metayerguardkit

- Role : Metayers de moitie : sentinelle a seuils avec reprise mesuree pour la famille metayer, acteur direct du volet 236.
- D : metayermarkkit, mechesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille metayer gagne un mode differentiel avec escalation encadree.

### 23517 metayerledgerkit

- Role : Metayers de moitie : etat des evenements horodate pour la famille metayer, acteur direct du volet 236.
- D : metayerguardkit, mechesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille metayer gagne un mode differentiel avec export nettoye.

### 23518 metayerdrillkit

- Role : Metayers de moitie : exercice complet de bout en bout avec rapport pour la famille metayer, acteur direct du volet 236.
- D : metayerledgerkit, mechesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille metayer gagne un mode differentiel avec scenarios tournes.

### 23519 metayerplankkit

- Role : Metayers de moitie : cadre de resultats planifies et revus pour la famille metayer, acteur direct du volet 236.
- D : metayerdrillkit, mechesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille metayer gagne un mode differentiel avec jalons coches.

### 23520 metayersealkit

- Role : Metayers de moitie : registre canonique signe pour la famille metayer, acteur direct du volet 236.
- D : metayerplankkit, mechesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille metayer gagne un mode differentiel avec signature locale.

## Lot 2353 (Metiers de boutique) (monolithes 23521 a 23530) —

### 23521 metierlogkit

- Role : Metiers de boutique : journal avec rotation et lecture rejouable pour la famille metier, acteur direct du volet 236.
- D : learningkit, melongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille metier gagne un mode differentiel avec retention parametree.

### 23522 metierpickkit

- Role : Metiers de boutique : echantillonneur selectif pondere pour la famille metier, acteur direct du volet 236.
- D : metierlogkit, melongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille metier gagne un mode differentiel avec poids ajustables.

### 23523 metierfoldkit

- Role : Metiers de boutique : pliage de cas identiques avec consommation pour la famille metier, acteur direct du volet 236.
- D : metierpickkit, melongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille metier gagne un mode differentiel avec prises finies.

### 23524 metiermarkkit

- Role : Metiers de boutique : marqueur et recherche rapide par empreinte pour la famille metier, acteur direct du volet 236.
- D : metierfoldkit, melongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille metier gagne un mode differentiel avec empreintes stables.

### 23525 metierguardkit

- Role : Metiers de boutique : sentinelle a seuils avec reprise mesuree pour la famille metier, acteur direct du volet 236.
- D : metiermarkkit, melongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille metier gagne un mode differentiel avec escalation encadree.

### 23526 metierledgerkit

- Role : Metiers de boutique : etat des evenements horodate pour la famille metier, acteur direct du volet 236.
- D : metierguardkit, melongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille metier gagne un mode differentiel avec export nettoye.

### 23527 metierdrillkit

- Role : Metiers de boutique : exercice complet de bout en bout avec rapport pour la famille metier, acteur direct du volet 236.
- D : metierledgerkit, melongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille metier gagne un mode differentiel avec scenarios tournes.

### 23528 metierplankkit

- Role : Metiers de boutique : cadre de resultats planifies et revus pour la famille metier, acteur direct du volet 236.
- D : metierdrillkit, melongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille metier gagne un mode differentiel avec jalons coches.

### 23529 metiersealkit

- Role : Metiers de boutique : registre canonique signe pour la famille metier, acteur direct du volet 236.
- D : metierplankkit, melongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille metier gagne un mode differentiel avec signature locale.

### 23530 metiergatekit

- Role : Metiers de boutique : porte d acces avec erreurs explicites et reprise a la barre pour la famille metier, acteur direct du volet 236.
- D : metiersealkit, melongatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille metier gagne un mode differentiel avec permissions explicites.

## Lot 2354 (Meubles de merisier) (monolithes 23531 a 23540) —

### 23531 meublepickkit

- Role : Meubles de merisier : echantillonneur selectif pondere pour la famille meuble, acteur direct du volet 236.
- D : learningkit, memoirelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meuble gagne un mode differentiel avec poids ajustables.

### 23532 meublefoldkit

- Role : Meubles de merisier : pliage de cas identiques avec consommation pour la famille meuble, acteur direct du volet 236.
- D : meublepickkit, memoirelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meuble gagne un mode differentiel avec prises finies.

### 23533 meublemarkkit

- Role : Meubles de merisier : marqueur et recherche rapide par empreinte pour la famille meuble, acteur direct du volet 236.
- D : meublefoldkit, memoirelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meuble gagne un mode differentiel avec empreintes stables.

### 23534 meubleguardkit

- Role : Meubles de merisier : sentinelle a seuils avec reprise mesuree pour la famille meuble, acteur direct du volet 236.
- D : meublemarkkit, memoirelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meuble gagne un mode differentiel avec escalation encadree.

### 23535 meubleledgerkit

- Role : Meubles de merisier : etat des evenements horodate pour la famille meuble, acteur direct du volet 236.
- D : meubleguardkit, memoirelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meuble gagne un mode differentiel avec export nettoye.

### 23536 meubledrillkit

- Role : Meubles de merisier : exercice complet de bout en bout avec rapport pour la famille meuble, acteur direct du volet 236.
- D : meubleledgerkit, memoirelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille meuble gagne un mode differentiel avec scenarios tournes.

### 23537 meubleplankkit

- Role : Meubles de merisier : cadre de resultats planifies et revus pour la famille meuble, acteur direct du volet 236.
- D : meubledrillkit, memoirelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meuble gagne un mode differentiel avec jalons coches.

### 23538 meublesealkit

- Role : Meubles de merisier : registre canonique signe pour la famille meuble, acteur direct du volet 236.
- D : meubleplankkit, memoirelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meuble gagne un mode differentiel avec signature locale.

### 23539 meublegatekit

- Role : Meubles de merisier : porte d acces avec erreurs explicites et reprise a la barre pour la famille meuble, acteur direct du volet 236.
- D : meublesealkit, memoirelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meuble gagne un mode differentiel avec permissions explicites.

### 23540 meublelogkit

- Role : Meubles de merisier : journal avec rotation et lecture rejouable pour la famille meuble, acteur direct du volet 236.
- D : meublegatekit, memoirelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meuble gagne un mode differentiel avec retention parametree.

## Lot 2355 (Meules de foin) (monolithes 23541 a 23550) —

### 23541 meulefoldkit

- Role : Meules de foin : pliage de cas identiques avec consommation pour la famille meule, acteur direct du volet 236.
- D : learningkit, menagerepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meule gagne un mode differentiel avec prises finies.

### 23542 meulemarkkit

- Role : Meules de foin : marqueur et recherche rapide par empreinte pour la famille meule, acteur direct du volet 236.
- D : meulefoldkit, menagerepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meule gagne un mode differentiel avec empreintes stables.

### 23543 meuleguardkit

- Role : Meules de foin : sentinelle a seuils avec reprise mesuree pour la famille meule, acteur direct du volet 236.
- D : meulemarkkit, menagerepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meule gagne un mode differentiel avec escalation encadree.

### 23544 meuleledgerkit

- Role : Meules de foin : etat des evenements horodate pour la famille meule, acteur direct du volet 236.
- D : meuleguardkit, menagerepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meule gagne un mode differentiel avec export nettoye.

### 23545 meuledrillkit

- Role : Meules de foin : exercice complet de bout en bout avec rapport pour la famille meule, acteur direct du volet 236.
- D : meuleledgerkit, menagerepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille meule gagne un mode differentiel avec scenarios tournes.

### 23546 meuleplankkit

- Role : Meules de foin : cadre de resultats planifies et revus pour la famille meule, acteur direct du volet 236.
- D : meuledrillkit, menagerepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meule gagne un mode differentiel avec jalons coches.

### 23547 meulesealkit

- Role : Meules de foin : registre canonique signe pour la famille meule, acteur direct du volet 236.
- D : meuleplankkit, menagerepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meule gagne un mode differentiel avec signature locale.

### 23548 meulegatekit

- Role : Meules de foin : porte d acces avec erreurs explicites et reprise a la barre pour la famille meule, acteur direct du volet 236.
- D : meulesealkit, menagerepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meule gagne un mode differentiel avec permissions explicites.

### 23549 meulelogkit

- Role : Meules de foin : journal avec rotation et lecture rejouable pour la famille meule, acteur direct du volet 236.
- D : meulegatekit, menagerepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meule gagne un mode differentiel avec retention parametree.

### 23550 meulepickkit

- Role : Meules de foin : echantillonneur selectif pondere pour la famille meule, acteur direct du volet 236.
- D : meulelogkit, menagerepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meule gagne un mode differentiel avec poids ajustables.

## Lot 2356 (Meutes de chenil) (monolithes 23551 a 23560) —

### 23551 meutemarkkit

- Role : Meutes de chenil : marqueur et recherche rapide par empreinte pour la famille meute, acteur direct du volet 236.
- D : learningkit, meneaufoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meute gagne un mode differentiel avec empreintes stables.

### 23552 meuteguardkit

- Role : Meutes de chenil : sentinelle a seuils avec reprise mesuree pour la famille meute, acteur direct du volet 236.
- D : meutemarkkit, meneaufoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meute gagne un mode differentiel avec escalation encadree.

### 23553 meuteledgerkit

- Role : Meutes de chenil : etat des evenements horodate pour la famille meute, acteur direct du volet 236.
- D : meuteguardkit, meneaufoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meute gagne un mode differentiel avec export nettoye.

### 23554 meutedrillkit

- Role : Meutes de chenil : exercice complet de bout en bout avec rapport pour la famille meute, acteur direct du volet 236.
- D : meuteledgerkit, meneaufoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille meute gagne un mode differentiel avec scenarios tournes.

### 23555 meuteplankkit

- Role : Meutes de chenil : cadre de resultats planifies et revus pour la famille meute, acteur direct du volet 236.
- D : meutedrillkit, meneaufoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meute gagne un mode differentiel avec jalons coches.

### 23556 meutesealkit

- Role : Meutes de chenil : registre canonique signe pour la famille meute, acteur direct du volet 236.
- D : meuteplankkit, meneaufoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meute gagne un mode differentiel avec signature locale.

### 23557 meutegatekit

- Role : Meutes de chenil : porte d acces avec erreurs explicites et reprise a la barre pour la famille meute, acteur direct du volet 236.
- D : meutesealkit, meneaufoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meute gagne un mode differentiel avec permissions explicites.

### 23558 meutelogkit

- Role : Meutes de chenil : journal avec rotation et lecture rejouable pour la famille meute, acteur direct du volet 236.
- D : meutegatekit, meneaufoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meute gagne un mode differentiel avec retention parametree.

### 23559 meutepickkit

- Role : Meutes de chenil : echantillonneur selectif pondere pour la famille meute, acteur direct du volet 236.
- D : meutelogkit, meneaufoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meute gagne un mode differentiel avec poids ajustables.

### 23560 meutefoldkit

- Role : Meutes de chenil : pliage de cas identiques avec consommation pour la famille meute, acteur direct du volet 236.
- D : meutepickkit, meneaufoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meute gagne un mode differentiel avec prises finies.

## Lot 2357 (Migrations de transit) (monolithes 23561 a 23570) —

### 23561 migrationsguardkit

- Role : Migrations de transit : sentinelle a seuils avec reprise mesuree pour la famille migrations, acteur direct du volet 236.
- D : learningkit, menestrelmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille migrations gagne un mode differentiel avec escalation encadree.

### 23562 migrationsledgerkit

- Role : Migrations de transit : etat des evenements horodate pour la famille migrations, acteur direct du volet 236.
- D : migrationsguardkit, menestrelmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille migrations gagne un mode differentiel avec export nettoye.

### 23563 migrationsdrillkit

- Role : Migrations de transit : exercice complet de bout en bout avec rapport pour la famille migrations, acteur direct du volet 236.
- D : migrationsledgerkit, menestrelmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille migrations gagne un mode differentiel avec scenarios tournes.

### 23564 migrationsplankkit

- Role : Migrations de transit : cadre de resultats planifies et revus pour la famille migrations, acteur direct du volet 236.
- D : migrationsdrillkit, menestrelmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille migrations gagne un mode differentiel avec jalons coches.

### 23565 migrationssealkit

- Role : Migrations de transit : registre canonique signe pour la famille migrations, acteur direct du volet 236.
- D : migrationsplankkit, menestrelmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille migrations gagne un mode differentiel avec signature locale.

### 23566 migrationsgatekit

- Role : Migrations de transit : porte d acces avec erreurs explicites et reprise a la barre pour la famille migrations, acteur direct du volet 236.
- D : migrationssealkit, menestrelmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille migrations gagne un mode differentiel avec permissions explicites.

### 23567 migrationslogkit

- Role : Migrations de transit : journal avec rotation et lecture rejouable pour la famille migrations, acteur direct du volet 236.
- D : migrationsgatekit, menestrelmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille migrations gagne un mode differentiel avec retention parametree.

### 23568 migrationspickkit

- Role : Migrations de transit : echantillonneur selectif pondere pour la famille migrations, acteur direct du volet 236.
- D : migrationslogkit, menestrelmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille migrations gagne un mode differentiel avec poids ajustables.

### 23569 migrationsfoldkit

- Role : Migrations de transit : pliage de cas identiques avec consommation pour la famille migrations, acteur direct du volet 236.
- D : migrationspickkit, menestrelmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille migrations gagne un mode differentiel avec prises finies.

### 23570 migrationsmarkkit

- Role : Migrations de transit : marqueur et recherche rapide par empreinte pour la famille migrations, acteur direct du volet 236.
- D : migrationsfoldkit, menestrelmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille migrations gagne un mode differentiel avec empreintes stables.

## Lot 2358 (Mijotages de cocotte) (monolithes 23571 a 23580) —

### 23571 mijotageledgerkit

- Role : Mijotages de cocotte : etat des evenements horodate pour la famille mijotage, acteur direct du volet 236.
- D : learningkit, mercenaireguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mijotage gagne un mode differentiel avec export nettoye.

### 23572 mijotagedrillkit

- Role : Mijotages de cocotte : exercice complet de bout en bout avec rapport pour la famille mijotage, acteur direct du volet 236.
- D : mijotageledgerkit, mercenaireguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille mijotage gagne un mode differentiel avec scenarios tournes.

### 23573 mijotageplankkit

- Role : Mijotages de cocotte : cadre de resultats planifies et revus pour la famille mijotage, acteur direct du volet 236.
- D : mijotagedrillkit, mercenaireguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mijotage gagne un mode differentiel avec jalons coches.

### 23574 mijotagesealkit

- Role : Mijotages de cocotte : registre canonique signe pour la famille mijotage, acteur direct du volet 236.
- D : mijotageplankkit, mercenaireguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mijotage gagne un mode differentiel avec signature locale.

### 23575 mijotagegatekit

- Role : Mijotages de cocotte : porte d acces avec erreurs explicites et reprise a la barre pour la famille mijotage, acteur direct du volet 236.
- D : mijotagesealkit, mercenaireguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mijotage gagne un mode differentiel avec permissions explicites.

### 23576 mijotagelogkit

- Role : Mijotages de cocotte : journal avec rotation et lecture rejouable pour la famille mijotage, acteur direct du volet 236.
- D : mijotagegatekit, mercenaireguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mijotage gagne un mode differentiel avec retention parametree.

### 23577 mijotagepickkit

- Role : Mijotages de cocotte : echantillonneur selectif pondere pour la famille mijotage, acteur direct du volet 236.
- D : mijotagelogkit, mercenaireguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mijotage gagne un mode differentiel avec poids ajustables.

### 23578 mijotagefoldkit

- Role : Mijotages de cocotte : pliage de cas identiques avec consommation pour la famille mijotage, acteur direct du volet 236.
- D : mijotagepickkit, mercenaireguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mijotage gagne un mode differentiel avec prises finies.

### 23579 mijotagemarkkit

- Role : Mijotages de cocotte : marqueur et recherche rapide par empreinte pour la famille mijotage, acteur direct du volet 236.
- D : mijotagefoldkit, mercenaireguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mijotage gagne un mode differentiel avec empreintes stables.

### 23580 mijotageguardkit

- Role : Mijotages de cocotte : sentinelle a seuils avec reprise mesuree pour la famille mijotage, acteur direct du volet 236.
- D : mijotagemarkkit, mercenaireguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille mijotage gagne un mode differentiel avec escalation encadree.

## Lot 2359 (Miroirs de veneur) (monolithes 23581 a 23590) —

### 23581 miroirdrillkit

- Role : Miroirs de veneur : exercice complet de bout en bout avec rapport pour la famille miroir, acteur direct du volet 236.
- D : learningkit, meridienledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille miroir gagne un mode differentiel avec scenarios tournes.

### 23582 miroirplankkit

- Role : Miroirs de veneur : cadre de resultats planifies et revus pour la famille miroir, acteur direct du volet 236.
- D : miroirdrillkit, meridienledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille miroir gagne un mode differentiel avec jalons coches.

### 23583 miroirsealkit

- Role : Miroirs de veneur : registre canonique signe pour la famille miroir, acteur direct du volet 236.
- D : miroirplankkit, meridienledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille miroir gagne un mode differentiel avec signature locale.

### 23584 miroirgatekit

- Role : Miroirs de veneur : porte d acces avec erreurs explicites et reprise a la barre pour la famille miroir, acteur direct du volet 236.
- D : miroirsealkit, meridienledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille miroir gagne un mode differentiel avec permissions explicites.

### 23585 miroirlogkit

- Role : Miroirs de veneur : journal avec rotation et lecture rejouable pour la famille miroir, acteur direct du volet 236.
- D : miroirgatekit, meridienledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille miroir gagne un mode differentiel avec retention parametree.

### 23586 miroirpickkit

- Role : Miroirs de veneur : echantillonneur selectif pondere pour la famille miroir, acteur direct du volet 236.
- D : miroirlogkit, meridienledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille miroir gagne un mode differentiel avec poids ajustables.

### 23587 miroirfoldkit

- Role : Miroirs de veneur : pliage de cas identiques avec consommation pour la famille miroir, acteur direct du volet 236.
- D : miroirpickkit, meridienledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille miroir gagne un mode differentiel avec prises finies.

### 23588 miroirmarkkit

- Role : Miroirs de veneur : marqueur et recherche rapide par empreinte pour la famille miroir, acteur direct du volet 236.
- D : miroirfoldkit, meridienledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille miroir gagne un mode differentiel avec empreintes stables.

### 23589 miroirguardkit

- Role : Miroirs de veneur : sentinelle a seuils avec reprise mesuree pour la famille miroir, acteur direct du volet 236.
- D : miroirmarkkit, meridienledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille miroir gagne un mode differentiel avec escalation encadree.

### 23590 miroirledgerkit

- Role : Miroirs de veneur : etat des evenements horodate pour la famille miroir, acteur direct du volet 236.
- D : miroirguardkit, meridienledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille miroir gagne un mode differentiel avec export nettoye.

## Lot 2360 (Modelages de poterie) (monolithes 23591 a 23600) —

### 23591 modelageplankkit

- Role : Modelages de poterie : cadre de resultats planifies et revus pour la famille modelage, acteur direct du volet 236.
- D : learningkit, meslindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille modelage gagne un mode differentiel avec jalons coches.

### 23592 modelagesealkit

- Role : Modelages de poterie : registre canonique signe pour la famille modelage, acteur direct du volet 236.
- D : modelageplankkit, meslindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille modelage gagne un mode differentiel avec signature locale.

### 23593 modelagegatekit

- Role : Modelages de poterie : porte d acces avec erreurs explicites et reprise a la barre pour la famille modelage, acteur direct du volet 236.
- D : modelagesealkit, meslindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille modelage gagne un mode differentiel avec permissions explicites.

### 23594 modelagelogkit

- Role : Modelages de poterie : journal avec rotation et lecture rejouable pour la famille modelage, acteur direct du volet 236.
- D : modelagegatekit, meslindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille modelage gagne un mode differentiel avec retention parametree.

### 23595 modelagepickkit

- Role : Modelages de poterie : echantillonneur selectif pondere pour la famille modelage, acteur direct du volet 236.
- D : modelagelogkit, meslindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille modelage gagne un mode differentiel avec poids ajustables.

### 23596 modelagefoldkit

- Role : Modelages de poterie : pliage de cas identiques avec consommation pour la famille modelage, acteur direct du volet 236.
- D : modelagepickkit, meslindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille modelage gagne un mode differentiel avec prises finies.

### 23597 modelagemarkkit

- Role : Modelages de poterie : marqueur et recherche rapide par empreinte pour la famille modelage, acteur direct du volet 236.
- D : modelagefoldkit, meslindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille modelage gagne un mode differentiel avec empreintes stables.

### 23598 modelageguardkit

- Role : Modelages de poterie : sentinelle a seuils avec reprise mesuree pour la famille modelage, acteur direct du volet 236.
- D : modelagemarkkit, meslindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille modelage gagne un mode differentiel avec escalation encadree.

### 23599 modelageledgerkit

- Role : Modelages de poterie : etat des evenements horodate pour la famille modelage, acteur direct du volet 236.
- D : modelageguardkit, meslindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille modelage gagne un mode differentiel avec export nettoye.

### 23600 modelagedrillkit

- Role : Modelages de poterie : exercice complet de bout en bout avec rapport pour la famille modelage, acteur direct du volet 236.
- D : modelageledgerkit, meslindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille modelage gagne un mode differentiel avec scenarios tournes.  
Fin du volet 236 (23501 a 23600).
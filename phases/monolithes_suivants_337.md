# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 337 (33601 a 33700)

Volet 337 : 100 monolithes numerotes de 33601 a 33700, dependances et noms verifies mecaniquement contre les volets 1 a 336 (volets 1 a 336), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 336, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 33700.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 336 issus des canvases livres, ranges de 3360 a 3370 avec rappel des volets 1 a 336 et des precints dump.  

## Createur de familles de themes (prefixe|theme) —

draisine|Draisines de rive de delta  
drame|Drames de silo de ferme  
dresser|Dressers de tour de guet  
dromadaire|Dromadaires de usine de verre  
druide|Druides de vallee de source  
dryade|Dryades de wharf de peche  
dubitate|Dubitates de xystes de villa  
duelle|Duelles de yard de gare  
dunaire|Dunaires de zocalo de plaza  
dune|Dunes de annexe de mairie  

## Lot 3360 (Draisines de rive de delta) (monolithes 33601 a 33610) —

### 33601 draisinesealkit

- Role : Draisines de rive de delta : registre canonique signe pour la famille draisine, acteur direct du volet 337.
- D : learningkit, dopamineplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille draisine gagne un mode differentiel avec signature locale.

### 33602 draisinegatekit

- Role : Draisines de rive de delta : porte d acces avec erreurs explicites et reprise a la barre pour la famille draisine, acteur direct du volet 337.
- D : draisinesealkit, dopamineplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille draisine gagne un mode differentiel avec permissions explicites.

### 33603 draisinelogkit

- Role : Draisines de rive de delta : journal avec rotation et lecture rejouable pour la famille draisine, acteur direct du volet 337.
- D : draisinegatekit, dopamineplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille draisine gagne un mode differentiel avec retention parametree.

### 33604 draisinepickkit

- Role : Draisines de rive de delta : echantillonneur selectif pondere pour la famille draisine, acteur direct du volet 337.
- D : draisinelogkit, dopamineplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille draisine gagne un mode differentiel avec poids ajustables.

### 33605 draisinefoldkit

- Role : Draisines de rive de delta : pliage de cas identiques avec consommation pour la famille draisine, acteur direct du volet 337.
- D : draisinepickkit, dopamineplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille draisine gagne un mode differentiel avec prises finies.

### 33606 draisinemarkkit

- Role : Draisines de rive de delta : marqueur et recherche rapide par empreinte pour la famille draisine, acteur direct du volet 337.
- D : draisinefoldkit, dopamineplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille draisine gagne un mode differentiel avec empreintes stables.

### 33607 draisineguardkit

- Role : Draisines de rive de delta : sentinelle a seuils avec reprise mesuree pour la famille draisine, acteur direct du volet 337.
- D : draisinemarkkit, dopamineplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille draisine gagne un mode differentiel avec escalation encadree.

### 33608 draisineledgerkit

- Role : Draisines de rive de delta : etat des evenements horodate pour la famille draisine, acteur direct du volet 337.
- D : draisineguardkit, dopamineplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille draisine gagne un mode differentiel avec export nettoye.

### 33609 draisinedrillkit

- Role : Draisines de rive de delta : exercice complet de bout en bout avec rapport pour la famille draisine, acteur direct du volet 337.
- D : draisineledgerkit, dopamineplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, druide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille draisine gagne un mode differentiel avec scenarios tournes.

### 33610 draisineplankkit

- Role : Draisines de rive de delta : cadre de resultats planifies et revus pour la famille draisine, acteur direct du volet 337.
- D : draisinedrillkit, dopamineplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille draisine gagne un mode differentiel avec jalons coches.

## Lot 3361 (Drames de silo de ferme) (monolithes 33611 a 33620) —

### 33611 dramegatekit

- Role : Drames de silo de ferme : porte d acces avec erreurs explicites et reprise a la barre pour la famille drame, acteur direct du volet 337.
- D : learningkit, dossiersealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille drame gagne un mode differentiel avec permissions explicites.

### 33612 dramelogkit

- Role : Drames de silo de ferme : journal avec rotation et lecture rejouable pour la famille drame, acteur direct du volet 337.
- D : dramegatekit, dossiersealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille drame gagne un mode differentiel avec retention parametree.

### 33613 dramepickkit

- Role : Drames de silo de ferme : echantillonneur selectif pondere pour la famille drame, acteur direct du volet 337.
- D : dramelogkit, dossiersealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille drame gagne un mode differentiel avec poids ajustables.

### 33614 dramefoldkit

- Role : Drames de silo de ferme : pliage de cas identiques avec consommation pour la famille drame, acteur direct du volet 337.
- D : dramepickkit, dossiersealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille drame gagne un mode differentiel avec prises finies.

### 33615 dramemarkkit

- Role : Drames de silo de ferme : marqueur et recherche rapide par empreinte pour la famille drame, acteur direct du volet 337.
- D : dramefoldkit, dossiersealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille drame gagne un mode differentiel avec empreintes stables.

### 33616 drameguardkit

- Role : Drames de silo de ferme : sentinelle a seuils avec reprise mesuree pour la famille drame, acteur direct du volet 337.
- D : dramemarkkit, dossiersealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille drame gagne un mode differentiel avec escalation encadree.

### 33617 drameledgerkit

- Role : Drames de silo de ferme : etat des evenements horodate pour la famille drame, acteur direct du volet 337.
- D : drameguardkit, dossiersealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille drame gagne un mode differentiel avec export nettoye.

### 33618 dramedrillkit

- Role : Drames de silo de ferme : exercice complet de bout en bout avec rapport pour la famille drame, acteur direct du volet 337.
- D : drameledgerkit, dossiersealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, druide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille drame gagne un mode differentiel avec scenarios tournes.

### 33619 drameplankkit

- Role : Drames de silo de ferme : cadre de resultats planifies et revus pour la famille drame, acteur direct du volet 337.
- D : dramedrillkit, dossiersealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille drame gagne un mode differentiel avec jalons coches.

### 33620 dramesealkit

- Role : Drames de silo de ferme : registre canonique signe pour la famille drame, acteur direct du volet 337.
- D : drameplankkit, dossiersealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille drame gagne un mode differentiel avec signature locale.

## Lot 3362 (Dressers de tour de guet) (monolithes 33621 a 33630) —

### 33621 dresserlogkit

- Role : Dressers de tour de guet : journal avec rotation et lecture rejouable pour la famille dresser, acteur direct du volet 337.
- D : learningkit, dotergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dresser gagne un mode differentiel avec retention parametree.

### 33622 dresserpickkit

- Role : Dressers de tour de guet : echantillonneur selectif pondere pour la famille dresser, acteur direct du volet 337.
- D : dresserlogkit, dotergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dresser gagne un mode differentiel avec poids ajustables.

### 33623 dresserfoldkit

- Role : Dressers de tour de guet : pliage de cas identiques avec consommation pour la famille dresser, acteur direct du volet 337.
- D : dresserpickkit, dotergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dresser gagne un mode differentiel avec prises finies.

### 33624 dressermarkkit

- Role : Dressers de tour de guet : marqueur et recherche rapide par empreinte pour la famille dresser, acteur direct du volet 337.
- D : dresserfoldkit, dotergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dresser gagne un mode differentiel avec empreintes stables.

### 33625 dresserguardkit

- Role : Dressers de tour de guet : sentinelle a seuils avec reprise mesuree pour la famille dresser, acteur direct du volet 337.
- D : dressermarkkit, dotergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dresser gagne un mode differentiel avec escalation encadree.

### 33626 dresserledgerkit

- Role : Dressers de tour de guet : etat des evenements horodate pour la famille dresser, acteur direct du volet 337.
- D : dresserguardkit, dotergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dresser gagne un mode differentiel avec export nettoye.

### 33627 dresserdrillkit

- Role : Dressers de tour de guet : exercice complet de bout en bout avec rapport pour la famille dresser, acteur direct du volet 337.
- D : dresserledgerkit, dotergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, druide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille dresser gagne un mode differentiel avec scenarios tournes.

### 33628 dresserplankkit

- Role : Dressers de tour de guet : cadre de resultats planifies et revus pour la famille dresser, acteur direct du volet 337.
- D : dresserdrillkit, dotergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dresser gagne un mode differentiel avec jalons coches.

### 33629 dressersealkit

- Role : Dressers de tour de guet : registre canonique signe pour la famille dresser, acteur direct du volet 337.
- D : dresserplankkit, dotergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dresser gagne un mode differentiel avec signature locale.

### 33630 dressergatekit

- Role : Dressers de tour de guet : porte d acces avec erreurs explicites et reprise a la barre pour la famille dresser, acteur direct du volet 337.
- D : dressersealkit, dotergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dresser gagne un mode differentiel avec permissions explicites.

## Lot 3363 (Dromadaires de usine de verre) (monolithes 33631 a 33640) —

### 33631 dromadairepickkit

- Role : Dromadaires de usine de verre : echantillonneur selectif pondere pour la famille dromadaire, acteur direct du volet 337.
- D : learningkit, doublurelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dromadaire gagne un mode differentiel avec poids ajustables.

### 33632 dromadairefoldkit

- Role : Dromadaires de usine de verre : pliage de cas identiques avec consommation pour la famille dromadaire, acteur direct du volet 337.
- D : dromadairepickkit, doublurelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dromadaire gagne un mode differentiel avec prises finies.

### 33633 dromadairemarkkit

- Role : Dromadaires de usine de verre : marqueur et recherche rapide par empreinte pour la famille dromadaire, acteur direct du volet 337.
- D : dromadairefoldkit, doublurelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dromadaire gagne un mode differentiel avec empreintes stables.

### 33634 dromadaireguardkit

- Role : Dromadaires de usine de verre : sentinelle a seuils avec reprise mesuree pour la famille dromadaire, acteur direct du volet 337.
- D : dromadairemarkkit, doublurelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dromadaire gagne un mode differentiel avec escalation encadree.

### 33635 dromadaireledgerkit

- Role : Dromadaires de usine de verre : etat des evenements horodate pour la famille dromadaire, acteur direct du volet 337.
- D : dromadaireguardkit, doublurelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dromadaire gagne un mode differentiel avec export nettoye.

### 33636 dromadairedrillkit

- Role : Dromadaires de usine de verre : exercice complet de bout en bout avec rapport pour la famille dromadaire, acteur direct du volet 337.
- D : dromadaireledgerkit, doublurelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, druide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille dromadaire gagne un mode differentiel avec scenarios tournes.

### 33637 dromadaireplankkit

- Role : Dromadaires de usine de verre : cadre de resultats planifies et revus pour la famille dromadaire, acteur direct du volet 337.
- D : dromadairedrillkit, doublurelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dromadaire gagne un mode differentiel avec jalons coches.

### 33638 dromadairesealkit

- Role : Dromadaires de usine de verre : registre canonique signe pour la famille dromadaire, acteur direct du volet 337.
- D : dromadaireplankkit, doublurelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dromadaire gagne un mode differentiel avec signature locale.

### 33639 dromadairegatekit

- Role : Dromadaires de usine de verre : porte d acces avec erreurs explicites et reprise a la barre pour la famille dromadaire, acteur direct du volet 337.
- D : dromadairesealkit, doublurelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dromadaire gagne un mode differentiel avec permissions explicites.

### 33640 dromadairelogkit

- Role : Dromadaires de usine de verre : journal avec rotation et lecture rejouable pour la famille dromadaire, acteur direct du volet 337.
- D : dromadairegatekit, doublurelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dromadaire gagne un mode differentiel avec retention parametree.

## Lot 3364 (Druides de vallee de source) (monolithes 33641 a 33650) —

### 33641 druidefoldkit

- Role : Druides de vallee de source : pliage de cas identiques avec consommation pour la famille druide, acteur direct du volet 337.
- D : learningkit, douzainepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille druide gagne un mode differentiel avec prises finies.

### 33642 druidemarkkit

- Role : Druides de vallee de source : marqueur et recherche rapide par empreinte pour la famille druide, acteur direct du volet 337.
- D : druidefoldkit, douzainepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille druide gagne un mode differentiel avec empreintes stables.

### 33643 druideguardkit

- Role : Druides de vallee de source : sentinelle a seuils avec reprise mesuree pour la famille druide, acteur direct du volet 337.
- D : druidemarkkit, douzainepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille druide gagne un mode differentiel avec escalation encadree.

### 33644 druideledgerkit

- Role : Druides de vallee de source : etat des evenements horodate pour la famille druide, acteur direct du volet 337.
- D : druideguardkit, douzainepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille druide gagne un mode differentiel avec export nettoye.

### 33645 druidedrillkit

- Role : Druides de vallee de source : exercice complet de bout en bout avec rapport pour la famille druide, acteur direct du volet 337.
- D : druideledgerkit, douzainepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, druide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille druide gagne un mode differentiel avec scenarios tournes.

### 33646 druideplankkit

- Role : Druides de vallee de source : cadre de resultats planifies et revus pour la famille druide, acteur direct du volet 337.
- D : druidedrillkit, douzainepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille druide gagne un mode differentiel avec jalons coches.

### 33647 druidesealkit

- Role : Druides de vallee de source : registre canonique signe pour la famille druide, acteur direct du volet 337.
- D : druideplankkit, douzainepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille druide gagne un mode differentiel avec signature locale.

### 33648 druidegatekit

- Role : Druides de vallee de source : porte d acces avec erreurs explicites et reprise a la barre pour la famille druide, acteur direct du volet 337.
- D : druidesealkit, douzainepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille druide gagne un mode differentiel avec permissions explicites.

### 33649 druidelogkit

- Role : Druides de vallee de source : journal avec rotation et lecture rejouable pour la famille druide, acteur direct du volet 337.
- D : druidegatekit, douzainepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille druide gagne un mode differentiel avec retention parametree.

### 33650 druidepickkit

- Role : Druides de vallee de source : echantillonneur selectif pondere pour la famille druide, acteur direct du volet 337.
- D : druidelogkit, douzainepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille druide gagne un mode differentiel avec poids ajustables.

## Lot 3365 (Dryades de wharf de peche) (monolithes 33651 a 33660) —

### 33651 dryademarkkit

- Role : Dryades de wharf de peche : marqueur et recherche rapide par empreinte pour la famille dryade, acteur direct du volet 337.
- D : learningkit, dovecotefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dryade gagne un mode differentiel avec empreintes stables.

### 33652 dryadeguardkit

- Role : Dryades de wharf de peche : sentinelle a seuils avec reprise mesuree pour la famille dryade, acteur direct du volet 337.
- D : dryademarkkit, dovecotefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dryade gagne un mode differentiel avec escalation encadree.

### 33653 dryadeledgerkit

- Role : Dryades de wharf de peche : etat des evenements horodate pour la famille dryade, acteur direct du volet 337.
- D : dryadeguardkit, dovecotefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dryade gagne un mode differentiel avec export nettoye.

### 33654 dryadedrillkit

- Role : Dryades de wharf de peche : exercice complet de bout en bout avec rapport pour la famille dryade, acteur direct du volet 337.
- D : dryadeledgerkit, dovecotefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, druide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille dryade gagne un mode differentiel avec scenarios tournes.

### 33655 dryadeplankkit

- Role : Dryades de wharf de peche : cadre de resultats planifies et revus pour la famille dryade, acteur direct du volet 337.
- D : dryadedrillkit, dovecotefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dryade gagne un mode differentiel avec jalons coches.

### 33656 dryadesealkit

- Role : Dryades de wharf de peche : registre canonique signe pour la famille dryade, acteur direct du volet 337.
- D : dryadeplankkit, dovecotefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dryade gagne un mode differentiel avec signature locale.

### 33657 dryadegatekit

- Role : Dryades de wharf de peche : porte d acces avec erreurs explicites et reprise a la barre pour la famille dryade, acteur direct du volet 337.
- D : dryadesealkit, dovecotefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dryade gagne un mode differentiel avec permissions explicites.

### 33658 dryadelogkit

- Role : Dryades de wharf de peche : journal avec rotation et lecture rejouable pour la famille dryade, acteur direct du volet 337.
- D : dryadegatekit, dovecotefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dryade gagne un mode differentiel avec retention parametree.

### 33659 dryadepickkit

- Role : Dryades de wharf de peche : echantillonneur selectif pondere pour la famille dryade, acteur direct du volet 337.
- D : dryadelogkit, dovecotefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dryade gagne un mode differentiel avec poids ajustables.

### 33660 dryadefoldkit

- Role : Dryades de wharf de peche : pliage de cas identiques avec consommation pour la famille dryade, acteur direct du volet 337.
- D : dryadepickkit, dovecotefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dryade gagne un mode differentiel avec prises finies.

## Lot 3366 (Dubitates de xystes de villa) (monolithes 33661 a 33670) —

### 33661 dubitateguardkit

- Role : Dubitates de xystes de villa : sentinelle a seuils avec reprise mesuree pour la famille dubitate, acteur direct du volet 337.
- D : learningkit, drachmemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dubitate gagne un mode differentiel avec escalation encadree.

### 33662 dubitateledgerkit

- Role : Dubitates de xystes de villa : etat des evenements horodate pour la famille dubitate, acteur direct du volet 337.
- D : dubitateguardkit, drachmemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dubitate gagne un mode differentiel avec export nettoye.

### 33663 dubitatedrillkit

- Role : Dubitates de xystes de villa : exercice complet de bout en bout avec rapport pour la famille dubitate, acteur direct du volet 337.
- D : dubitateledgerkit, drachmemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, druide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille dubitate gagne un mode differentiel avec scenarios tournes.

### 33664 dubitateplankkit

- Role : Dubitates de xystes de villa : cadre de resultats planifies et revus pour la famille dubitate, acteur direct du volet 337.
- D : dubitatedrillkit, drachmemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dubitate gagne un mode differentiel avec jalons coches.

### 33665 dubitatesealkit

- Role : Dubitates de xystes de villa : registre canonique signe pour la famille dubitate, acteur direct du volet 337.
- D : dubitateplankkit, drachmemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dubitate gagne un mode differentiel avec signature locale.

### 33666 dubitategatekit

- Role : Dubitates de xystes de villa : porte d acces avec erreurs explicites et reprise a la barre pour la famille dubitate, acteur direct du volet 337.
- D : dubitatesealkit, drachmemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dubitate gagne un mode differentiel avec permissions explicites.

### 33667 dubitatelogkit

- Role : Dubitates de xystes de villa : journal avec rotation et lecture rejouable pour la famille dubitate, acteur direct du volet 337.
- D : dubitategatekit, drachmemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dubitate gagne un mode differentiel avec retention parametree.

### 33668 dubitatepickkit

- Role : Dubitates de xystes de villa : echantillonneur selectif pondere pour la famille dubitate, acteur direct du volet 337.
- D : dubitatelogkit, drachmemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dubitate gagne un mode differentiel avec poids ajustables.

### 33669 dubitatefoldkit

- Role : Dubitates de xystes de villa : pliage de cas identiques avec consommation pour la famille dubitate, acteur direct du volet 337.
- D : dubitatepickkit, drachmemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dubitate gagne un mode differentiel avec prises finies.

### 33670 dubitatemarkkit

- Role : Dubitates de xystes de villa : marqueur et recherche rapide par empreinte pour la famille dubitate, acteur direct du volet 337.
- D : dubitatefoldkit, drachmemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dubitate gagne un mode differentiel avec empreintes stables.

## Lot 3367 (Duelles de yard de gare) (monolithes 33671 a 33680) —

### 33671 duelleledgerkit

- Role : Duelles de yard de gare : etat des evenements horodate pour la famille duelle, acteur direct du volet 337.
- D : learningkit, drageoirguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille duelle gagne un mode differentiel avec export nettoye.

### 33672 duelledrillkit

- Role : Duelles de yard de gare : exercice complet de bout en bout avec rapport pour la famille duelle, acteur direct du volet 337.
- D : duelleledgerkit, drageoirguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, druide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille duelle gagne un mode differentiel avec scenarios tournes.

### 33673 duelleplankkit

- Role : Duelles de yard de gare : cadre de resultats planifies et revus pour la famille duelle, acteur direct du volet 337.
- D : duelledrillkit, drageoirguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille duelle gagne un mode differentiel avec jalons coches.

### 33674 duellesealkit

- Role : Duelles de yard de gare : registre canonique signe pour la famille duelle, acteur direct du volet 337.
- D : duelleplankkit, drageoirguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille duelle gagne un mode differentiel avec signature locale.

### 33675 duellegatekit

- Role : Duelles de yard de gare : porte d acces avec erreurs explicites et reprise a la barre pour la famille duelle, acteur direct du volet 337.
- D : duellesealkit, drageoirguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille duelle gagne un mode differentiel avec permissions explicites.

### 33676 duellelogkit

- Role : Duelles de yard de gare : journal avec rotation et lecture rejouable pour la famille duelle, acteur direct du volet 337.
- D : duellegatekit, drageoirguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille duelle gagne un mode differentiel avec retention parametree.

### 33677 duellepickkit

- Role : Duelles de yard de gare : echantillonneur selectif pondere pour la famille duelle, acteur direct du volet 337.
- D : duellelogkit, drageoirguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille duelle gagne un mode differentiel avec poids ajustables.

### 33678 duellefoldkit

- Role : Duelles de yard de gare : pliage de cas identiques avec consommation pour la famille duelle, acteur direct du volet 337.
- D : duellepickkit, drageoirguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille duelle gagne un mode differentiel avec prises finies.

### 33679 duellemarkkit

- Role : Duelles de yard de gare : marqueur et recherche rapide par empreinte pour la famille duelle, acteur direct du volet 337.
- D : duellefoldkit, drageoirguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille duelle gagne un mode differentiel avec empreintes stables.

### 33680 duelleguardkit

- Role : Duelles de yard de gare : sentinelle a seuils avec reprise mesuree pour la famille duelle, acteur direct du volet 337.
- D : duellemarkkit, drageoirguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille duelle gagne un mode differentiel avec escalation encadree.

## Lot 3368 (Dunaires de zocalo de plaza) (monolithes 33681 a 33690) —

### 33681 dunairedrillkit

- Role : Dunaires de zocalo de plaza : exercice complet de bout en bout avec rapport pour la famille dunaire, acteur direct du volet 337.
- D : learningkit, dragonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, druide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunaire gagne un mode differentiel avec scenarios tournes.

### 33682 dunaireplankkit

- Role : Dunaires de zocalo de plaza : cadre de resultats planifies et revus pour la famille dunaire, acteur direct du volet 337.
- D : dunairedrillkit, dragonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunaire gagne un mode differentiel avec jalons coches.

### 33683 dunairesealkit

- Role : Dunaires de zocalo de plaza : registre canonique signe pour la famille dunaire, acteur direct du volet 337.
- D : dunaireplankkit, dragonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunaire gagne un mode differentiel avec signature locale.

### 33684 dunairegatekit

- Role : Dunaires de zocalo de plaza : porte d acces avec erreurs explicites et reprise a la barre pour la famille dunaire, acteur direct du volet 337.
- D : dunairesealkit, dragonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunaire gagne un mode differentiel avec permissions explicites.

### 33685 dunairelogkit

- Role : Dunaires de zocalo de plaza : journal avec rotation et lecture rejouable pour la famille dunaire, acteur direct du volet 337.
- D : dunairegatekit, dragonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunaire gagne un mode differentiel avec retention parametree.

### 33686 dunairepickkit

- Role : Dunaires de zocalo de plaza : echantillonneur selectif pondere pour la famille dunaire, acteur direct du volet 337.
- D : dunairelogkit, dragonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunaire gagne un mode differentiel avec poids ajustables.

### 33687 dunairefoldkit

- Role : Dunaires de zocalo de plaza : pliage de cas identiques avec consommation pour la famille dunaire, acteur direct du volet 337.
- D : dunairepickkit, dragonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunaire gagne un mode differentiel avec prises finies.

### 33688 dunairemarkkit

- Role : Dunaires de zocalo de plaza : marqueur et recherche rapide par empreinte pour la famille dunaire, acteur direct du volet 337.
- D : dunairefoldkit, dragonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunaire gagne un mode differentiel avec empreintes stables.

### 33689 dunaireguardkit

- Role : Dunaires de zocalo de plaza : sentinelle a seuils avec reprise mesuree pour la famille dunaire, acteur direct du volet 337.
- D : dunairemarkkit, dragonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunaire gagne un mode differentiel avec escalation encadree.

### 33690 dunaireledgerkit

- Role : Dunaires de zocalo de plaza : etat des evenements horodate pour la famille dunaire, acteur direct du volet 337.
- D : dunaireguardkit, dragonledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunaire gagne un mode differentiel avec export nettoye.

## Lot 3369 (Dunes de annexe de mairie) (monolithes 33691 a 33700) —

### 33691 duneplankkit

- Role : Dunes de annexe de mairie : cadre de resultats planifies et revus pour la famille dune, acteur direct du volet 337.
- D : learningkit, draindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dune gagne un mode differentiel avec jalons coches.

### 33692 dunesealkit

- Role : Dunes de annexe de mairie : registre canonique signe pour la famille dune, acteur direct du volet 337.
- D : duneplankkit, draindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dune gagne un mode differentiel avec signature locale.

### 33693 dunegatekit

- Role : Dunes de annexe de mairie : porte d acces avec erreurs explicites et reprise a la barre pour la famille dune, acteur direct du volet 337.
- D : dunesealkit, draindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dune gagne un mode differentiel avec permissions explicites.

### 33694 dunelogkit

- Role : Dunes de annexe de mairie : journal avec rotation et lecture rejouable pour la famille dune, acteur direct du volet 337.
- D : dunegatekit, draindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dune gagne un mode differentiel avec retention parametree.

### 33695 dunepickkit

- Role : Dunes de annexe de mairie : echantillonneur selectif pondere pour la famille dune, acteur direct du volet 337.
- D : dunelogkit, draindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dune gagne un mode differentiel avec poids ajustables.

### 33696 dunefoldkit

- Role : Dunes de annexe de mairie : pliage de cas identiques avec consommation pour la famille dune, acteur direct du volet 337.
- D : dunepickkit, draindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dune gagne un mode differentiel avec prises finies.

### 33697 dunemarkkit

- Role : Dunes de annexe de mairie : marqueur et recherche rapide par empreinte pour la famille dune, acteur direct du volet 337.
- D : dunefoldkit, draindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dune gagne un mode differentiel avec empreintes stables.

### 33698 duneguardkit

- Role : Dunes de annexe de mairie : sentinelle a seuils avec reprise mesuree pour la famille dune, acteur direct du volet 337.
- D : dunemarkkit, draindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dune gagne un mode differentiel avec escalation encadree.

### 33699 duneledgerkit

- Role : Dunes de annexe de mairie : etat des evenements horodate pour la famille dune, acteur direct du volet 337.
- D : duneguardkit, draindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, druide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dune gagne un mode differentiel avec export nettoye.

### 33700 dunedrillkit

- Role : Dunes de annexe de mairie : exercice complet de bout en bout avec rapport pour la famille dune, acteur direct du volet 337.
- D : duneledgerkit, draindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, druide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille dune gagne un mode differentiel avec scenarios tournes.  
Fin du volet 337 (33601 a 33700).

# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 115 (11401 a 11500)

Volet 115 : 100 monolithes numerotes de 11401 a 11500, dependances et noms verifies mecaniquement contre les volets 1 a V-1 (volets 1 a V-1), les precints dump et learningkit.
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.
Regles : la completion du volet exige la completion totale des volets 1 a V-1, volet par volet, lot par lot, kit par kit.
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.
Regles : la completion du volet exige la completion totale avant bilan des 11500.
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a V-1 issus des canvases livres, ranges de 1141 a 1150 avec rappel des volets 1 a V-1 et des precints dump.

## Createur de familles de themes (prefixe|theme) —
cairn|Cairns de galere
caisson|Caissons de caraque
calfat|Calfats de felouque
camail|Camails de tartane
canif|Canifs de brigantin
cantine|Cantines de lorcha
carafe|Carafes de vergue
cardeur|Cardeurs de hunier
carene|Carenes de gabie
carpette|Carpettes de baupres

## Lot 1141 (Cairns de galere) (monolithes 11401 a 11410) —
### 11401 cairnsealkit
- Role : Cairns de galere : registre canonique signe pour la famille cairn, acteur direct du volet 115.
- D : learningkit, bocageplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cairn gagne un mode differentiel avec signature locale.
### 11402 cairngatekit
- Role : Cairns de galere : porte d acces avec erreurs explicites et reprise a la barre pour la famille cairn, acteur direct du volet 115.
- D : cairnsealkit, bocageplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cairn gagne un mode differentiel avec permissions explicites.
### 11403 cairnlogkit
- Role : Cairns de galere : journal avec rotation et lecture rejouable pour la famille cairn, acteur direct du volet 115.
- D : cairngatekit, bocageplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cairn gagne un mode differentiel avec retention parametree.
### 11404 cairnpickkit
- Role : Cairns de galere : echantillonneur selectif pondere pour la famille cairn, acteur direct du volet 115.
- D : cairnlogkit, bocageplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cairn gagne un mode differentiel avec poids ajustables.
### 11405 cairnfoldkit
- Role : Cairns de galere : pliage de cas identiques avec consommation pour la famille cairn, acteur direct du volet 115.
- D : cairnpickkit, bocageplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cairn gagne un mode differentiel avec prises finies.
### 11406 cairnmarkkit
- Role : Cairns de galere : marqueur et recherche rapide par empreinte pour la famille cairn, acteur direct du volet 115.
- D : cairnfoldkit, bocageplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cairn gagne un mode differentiel avec empreintes stables.
### 11407 cairnguardkit
- Role : Cairns de galere : sentinelle a seuils avec reprise mesuree pour la famille cairn, acteur direct du volet 115.
- D : cairnmarkkit, bocageplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cairn gagne un mode differentiel avec escalation encadree.
### 11408 cairnledgerkit
- Role : Cairns de galere : etat des evenements horodate pour la famille cairn, acteur direct du volet 115.
- D : cairnguardkit, bocageplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cairn gagne un mode differentiel avec export nettoye.
### 11409 cairndrillkit
- Role : Cairns de galere : exercice complet de bout en bout avec rapport pour la famille cairn, acteur direct du volet 115.
- D : cairnledgerkit, bocageplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille cairn gagne un mode differentiel avec scenarios tournes.
### 11410 cairnplankkit
- Role : Cairns de galere : cadre de resultats planifies et revus pour la famille cairn, acteur direct du volet 115.
- D : cairndrillkit, bocageplankkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cairn gagne un mode differentiel avec jalons coches.
## Lot 1142 (Caissons de caraque) (monolithes 11411 a 11420) —
### 11411 caissongatekit
- Role : Caissons de caraque : porte d acces avec erreurs explicites et reprise a la barre pour la famille caisson, acteur direct du volet 115.
- D : learningkit, bondonsealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille caisson gagne un mode differentiel avec permissions explicites.
### 11412 caissonlogkit
- Role : Caissons de caraque : journal avec rotation et lecture rejouable pour la famille caisson, acteur direct du volet 115.
- D : caissongatekit, bondonsealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille caisson gagne un mode differentiel avec retention parametree.
### 11413 caissonpickkit
- Role : Caissons de caraque : echantillonneur selectif pondere pour la famille caisson, acteur direct du volet 115.
- D : caissonlogkit, bondonsealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille caisson gagne un mode differentiel avec poids ajustables.
### 11414 caissonfoldkit
- Role : Caissons de caraque : pliage de cas identiques avec consommation pour la famille caisson, acteur direct du volet 115.
- D : caissonpickkit, bondonsealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille caisson gagne un mode differentiel avec prises finies.
### 11415 caissonmarkkit
- Role : Caissons de caraque : marqueur et recherche rapide par empreinte pour la famille caisson, acteur direct du volet 115.
- D : caissonfoldkit, bondonsealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille caisson gagne un mode differentiel avec empreintes stables.
### 11416 caissonguardkit
- Role : Caissons de caraque : sentinelle a seuils avec reprise mesuree pour la famille caisson, acteur direct du volet 115.
- D : caissonmarkkit, bondonsealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille caisson gagne un mode differentiel avec escalation encadree.
### 11417 caissonledgerkit
- Role : Caissons de caraque : etat des evenements horodate pour la famille caisson, acteur direct du volet 115.
- D : caissonguardkit, bondonsealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille caisson gagne un mode differentiel avec export nettoye.
### 11418 caissondrillkit
- Role : Caissons de caraque : exercice complet de bout en bout avec rapport pour la famille caisson, acteur direct du volet 115.
- D : caissonledgerkit, bondonsealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille caisson gagne un mode differentiel avec scenarios tournes.
### 11419 caissonplankkit
- Role : Caissons de caraque : cadre de resultats planifies et revus pour la famille caisson, acteur direct du volet 115.
- D : caissondrillkit, bondonsealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille caisson gagne un mode differentiel avec jalons coches.
### 11420 caissonsealkit
- Role : Caissons de caraque : registre canonique signe pour la famille caisson, acteur direct du volet 115.
- D : caissonplankkit, bondonsealkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille caisson gagne un mode differentiel avec signature locale.
## Lot 1143 (Calfats de felouque) (monolithes 11421 a 11430) —
### 11421 calfatlogkit
- Role : Calfats de felouque : journal avec rotation et lecture rejouable pour la famille calfat, acteur direct du volet 115.
- D : learningkit, bosalgatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille calfat gagne un mode differentiel avec retention parametree.
### 11422 calfatpickkit
- Role : Calfats de felouque : echantillonneur selectif pondere pour la famille calfat, acteur direct du volet 115.
- D : calfatlogkit, bosalgatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille calfat gagne un mode differentiel avec poids ajustables.
### 11423 calfatfoldkit
- Role : Calfats de felouque : pliage de cas identiques avec consommation pour la famille calfat, acteur direct du volet 115.
- D : calfatpickkit, bosalgatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille calfat gagne un mode differentiel avec prises finies.
### 11424 calfatmarkkit
- Role : Calfats de felouque : marqueur et recherche rapide par empreinte pour la famille calfat, acteur direct du volet 115.
- D : calfatfoldkit, bosalgatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille calfat gagne un mode differentiel avec empreintes stables.
### 11425 calfatguardkit
- Role : Calfats de felouque : sentinelle a seuils avec reprise mesuree pour la famille calfat, acteur direct du volet 115.
- D : calfatmarkkit, bosalgatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille calfat gagne un mode differentiel avec escalation encadree.
### 11426 calfatledgerkit
- Role : Calfats de felouque : etat des evenements horodate pour la famille calfat, acteur direct du volet 115.
- D : calfatguardkit, bosalgatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille calfat gagne un mode differentiel avec export nettoye.
### 11427 calfatdrillkit
- Role : Calfats de felouque : exercice complet de bout en bout avec rapport pour la famille calfat, acteur direct du volet 115.
- D : calfatledgerkit, bosalgatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille calfat gagne un mode differentiel avec scenarios tournes.
### 11428 calfatplankkit
- Role : Calfats de felouque : cadre de resultats planifies et revus pour la famille calfat, acteur direct du volet 115.
- D : calfatdrillkit, bosalgatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille calfat gagne un mode differentiel avec jalons coches.
### 11429 calfatsealkit
- Role : Calfats de felouque : registre canonique signe pour la famille calfat, acteur direct du volet 115.
- D : calfatplankkit, bosalgatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille calfat gagne un mode differentiel avec signature locale.
### 11430 calfatgatekit
- Role : Calfats de felouque : porte d acces avec erreurs explicites et reprise a la barre pour la famille calfat, acteur direct du volet 115.
- D : calfatsealkit, bosalgatekit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille calfat gagne un mode differentiel avec permissions explicites.
## Lot 1144 (Camails de tartane) (monolithes 11431 a 11440) —
### 11431 camailpickkit
- Role : Camails de tartane : echantillonneur selectif pondere pour la famille camail, acteur direct du volet 115.
- D : learningkit, brigandinelogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille camail gagne un mode differentiel avec poids ajustables.
### 11432 camailfoldkit
- Role : Camails de tartane : pliage de cas identiques avec consommation pour la famille camail, acteur direct du volet 115.
- D : camailpickkit, brigandinelogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille camail gagne un mode differentiel avec prises finies.
### 11433 camailmarkkit
- Role : Camails de tartane : marqueur et recherche rapide par empreinte pour la famille camail, acteur direct du volet 115.
- D : camailfoldkit, brigandinelogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille camail gagne un mode differentiel avec empreintes stables.
### 11434 camailguardkit
- Role : Camails de tartane : sentinelle a seuils avec reprise mesuree pour la famille camail, acteur direct du volet 115.
- D : camailmarkkit, brigandinelogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille camail gagne un mode differentiel avec escalation encadree.
### 11435 camailledgerkit
- Role : Camails de tartane : etat des evenements horodate pour la famille camail, acteur direct du volet 115.
- D : camailguardkit, brigandinelogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille camail gagne un mode differentiel avec export nettoye.
### 11436 camaildrillkit
- Role : Camails de tartane : exercice complet de bout en bout avec rapport pour la famille camail, acteur direct du volet 115.
- D : camailledgerkit, brigandinelogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille camail gagne un mode differentiel avec scenarios tournes.
### 11437 camailplankkit
- Role : Camails de tartane : cadre de resultats planifies et revus pour la famille camail, acteur direct du volet 115.
- D : camaildrillkit, brigandinelogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille camail gagne un mode differentiel avec jalons coches.
### 11438 camailsealkit
- Role : Camails de tartane : registre canonique signe pour la famille camail, acteur direct du volet 115.
- D : camailplankkit, brigandinelogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille camail gagne un mode differentiel avec signature locale.
### 11439 camailgatekit
- Role : Camails de tartane : porte d acces avec erreurs explicites et reprise a la barre pour la famille camail, acteur direct du volet 115.
- D : camailsealkit, brigandinelogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille camail gagne un mode differentiel avec permissions explicites.
### 11440 camaillogkit
- Role : Camails de tartane : journal avec rotation et lecture rejouable pour la famille camail, acteur direct du volet 115.
- D : camailgatekit, brigandinelogkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille camail gagne un mode differentiel avec retention parametree.
## Lot 1145 (Canifs de brigantin) (monolithes 11441 a 11450) —
### 11441 caniffoldkit
- Role : Canifs de brigantin : pliage de cas identiques avec consommation pour la famille canif, acteur direct du volet 115.
- D : learningkit, brumairepickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille canif gagne un mode differentiel avec prises finies.
### 11442 canifmarkkit
- Role : Canifs de brigantin : marqueur et recherche rapide par empreinte pour la famille canif, acteur direct du volet 115.
- D : caniffoldkit, brumairepickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille canif gagne un mode differentiel avec empreintes stables.
### 11443 canifguardkit
- Role : Canifs de brigantin : sentinelle a seuils avec reprise mesuree pour la famille canif, acteur direct du volet 115.
- D : canifmarkkit, brumairepickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille canif gagne un mode differentiel avec escalation encadree.
### 11444 canifledgerkit
- Role : Canifs de brigantin : etat des evenements horodate pour la famille canif, acteur direct du volet 115.
- D : canifguardkit, brumairepickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille canif gagne un mode differentiel avec export nettoye.
### 11445 canifdrillkit
- Role : Canifs de brigantin : exercice complet de bout en bout avec rapport pour la famille canif, acteur direct du volet 115.
- D : canifledgerkit, brumairepickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille canif gagne un mode differentiel avec scenarios tournes.
### 11446 canifplankkit
- Role : Canifs de brigantin : cadre de resultats planifies et revus pour la famille canif, acteur direct du volet 115.
- D : canifdrillkit, brumairepickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille canif gagne un mode differentiel avec jalons coches.
### 11447 canifsealkit
- Role : Canifs de brigantin : registre canonique signe pour la famille canif, acteur direct du volet 115.
- D : canifplankkit, brumairepickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille canif gagne un mode differentiel avec signature locale.
### 11448 canifgatekit
- Role : Canifs de brigantin : porte d acces avec erreurs explicites et reprise a la barre pour la famille canif, acteur direct du volet 115.
- D : canifsealkit, brumairepickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille canif gagne un mode differentiel avec permissions explicites.
### 11449 caniflogkit
- Role : Canifs de brigantin : journal avec rotation et lecture rejouable pour la famille canif, acteur direct du volet 115.
- D : canifgatekit, brumairepickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille canif gagne un mode differentiel avec retention parametree.
### 11450 canifpickkit
- Role : Canifs de brigantin : echantillonneur selectif pondere pour la famille canif, acteur direct du volet 115.
- D : caniflogkit, brumairepickkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille canif gagne un mode differentiel avec poids ajustables.
## Lot 1146 (Cantines de lorcha) (monolithes 11451 a 11460) —
### 11451 cantinemarkkit
- Role : Cantines de lorcha : marqueur et recherche rapide par empreinte pour la famille cantine, acteur direct du volet 115.
- D : learningkit, buglefoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cantine gagne un mode differentiel avec empreintes stables.
### 11452 cantineguardkit
- Role : Cantines de lorcha : sentinelle a seuils avec reprise mesuree pour la famille cantine, acteur direct du volet 115.
- D : cantinemarkkit, buglefoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cantine gagne un mode differentiel avec escalation encadree.
### 11453 cantineledgerkit
- Role : Cantines de lorcha : etat des evenements horodate pour la famille cantine, acteur direct du volet 115.
- D : cantineguardkit, buglefoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cantine gagne un mode differentiel avec export nettoye.
### 11454 cantinedrillkit
- Role : Cantines de lorcha : exercice complet de bout en bout avec rapport pour la famille cantine, acteur direct du volet 115.
- D : cantineledgerkit, buglefoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille cantine gagne un mode differentiel avec scenarios tournes.
### 11455 cantineplankkit
- Role : Cantines de lorcha : cadre de resultats planifies et revus pour la famille cantine, acteur direct du volet 115.
- D : cantinedrillkit, buglefoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cantine gagne un mode differentiel avec jalons coches.
### 11456 cantinesealkit
- Role : Cantines de lorcha : registre canonique signe pour la famille cantine, acteur direct du volet 115.
- D : cantineplankkit, buglefoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cantine gagne un mode differentiel avec signature locale.
### 11457 cantinegatekit
- Role : Cantines de lorcha : porte d acces avec erreurs explicites et reprise a la barre pour la famille cantine, acteur direct du volet 115.
- D : cantinesealkit, buglefoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cantine gagne un mode differentiel avec permissions explicites.
### 11458 cantinelogkit
- Role : Cantines de lorcha : journal avec rotation et lecture rejouable pour la famille cantine, acteur direct du volet 115.
- D : cantinegatekit, buglefoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cantine gagne un mode differentiel avec retention parametree.
### 11459 cantinepickkit
- Role : Cantines de lorcha : echantillonneur selectif pondere pour la famille cantine, acteur direct du volet 115.
- D : cantinelogkit, buglefoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cantine gagne un mode differentiel avec poids ajustables.
### 11460 cantinefoldkit
- Role : Cantines de lorcha : pliage de cas identiques avec consommation pour la famille cantine, acteur direct du volet 115.
- D : cantinepickkit, buglefoldkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cantine gagne un mode differentiel avec prises finies.
## Lot 1147 (Carafes de vergue) (monolithes 11461 a 11470) —
### 11461 carafeguardkit
- Role : Carafes de vergue : sentinelle a seuils avec reprise mesuree pour la famille carafe, acteur direct du volet 115.
- D : learningkit, buiremarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carafe gagne un mode differentiel avec escalation encadree.
### 11462 carafeledgerkit
- Role : Carafes de vergue : etat des evenements horodate pour la famille carafe, acteur direct du volet 115.
- D : carafeguardkit, buiremarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carafe gagne un mode differentiel avec export nettoye.
### 11463 carafedrillkit
- Role : Carafes de vergue : exercice complet de bout en bout avec rapport pour la famille carafe, acteur direct du volet 115.
- D : carafeledgerkit, buiremarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille carafe gagne un mode differentiel avec scenarios tournes.
### 11464 carafeplankkit
- Role : Carafes de vergue : cadre de resultats planifies et revus pour la famille carafe, acteur direct du volet 115.
- D : carafedrillkit, buiremarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carafe gagne un mode differentiel avec jalons coches.
### 11465 carafesealkit
- Role : Carafes de vergue : registre canonique signe pour la famille carafe, acteur direct du volet 115.
- D : carafeplankkit, buiremarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carafe gagne un mode differentiel avec signature locale.
### 11466 carafegatekit
- Role : Carafes de vergue : porte d acces avec erreurs explicites et reprise a la barre pour la famille carafe, acteur direct du volet 115.
- D : carafesealkit, buiremarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carafe gagne un mode differentiel avec permissions explicites.
### 11467 carafelogkit
- Role : Carafes de vergue : journal avec rotation et lecture rejouable pour la famille carafe, acteur direct du volet 115.
- D : carafegatekit, buiremarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carafe gagne un mode differentiel avec retention parametree.
### 11468 carafepickkit
- Role : Carafes de vergue : echantillonneur selectif pondere pour la famille carafe, acteur direct du volet 115.
- D : carafelogkit, buiremarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carafe gagne un mode differentiel avec poids ajustables.
### 11469 carafefoldkit
- Role : Carafes de vergue : pliage de cas identiques avec consommation pour la famille carafe, acteur direct du volet 115.
- D : carafepickkit, buiremarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carafe gagne un mode differentiel avec prises finies.
### 11470 carafemarkkit
- Role : Carafes de vergue : marqueur et recherche rapide par empreinte pour la famille carafe, acteur direct du volet 115.
- D : carafefoldkit, buiremarkkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carafe gagne un mode differentiel avec empreintes stables.
## Lot 1148 (Cardeurs de hunier) (monolithes 11471 a 11480) —
### 11471 cardeurledgerkit
- Role : Cardeurs de hunier : etat des evenements horodate pour la famille cardeur, acteur direct du volet 115.
- D : learningkit, buringuardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cardeur gagne un mode differentiel avec export nettoye.
### 11472 cardeurdrillkit
- Role : Cardeurs de hunier : exercice complet de bout en bout avec rapport pour la famille cardeur, acteur direct du volet 115.
- D : cardeurledgerkit, buringuardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille cardeur gagne un mode differentiel avec scenarios tournes.
### 11473 cardeurplankkit
- Role : Cardeurs de hunier : cadre de resultats planifies et revus pour la famille cardeur, acteur direct du volet 115.
- D : cardeurdrillkit, buringuardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cardeur gagne un mode differentiel avec jalons coches.
### 11474 cardeursealkit
- Role : Cardeurs de hunier : registre canonique signe pour la famille cardeur, acteur direct du volet 115.
- D : cardeurplankkit, buringuardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cardeur gagne un mode differentiel avec signature locale.
### 11475 cardeurgatekit
- Role : Cardeurs de hunier : porte d acces avec erreurs explicites et reprise a la barre pour la famille cardeur, acteur direct du volet 115.
- D : cardeursealkit, buringuardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cardeur gagne un mode differentiel avec permissions explicites.
### 11476 cardeurlogkit
- Role : Cardeurs de hunier : journal avec rotation et lecture rejouable pour la famille cardeur, acteur direct du volet 115.
- D : cardeurgatekit, buringuardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cardeur gagne un mode differentiel avec retention parametree.
### 11477 cardeurpickkit
- Role : Cardeurs de hunier : echantillonneur selectif pondere pour la famille cardeur, acteur direct du volet 115.
- D : cardeurlogkit, buringuardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cardeur gagne un mode differentiel avec poids ajustables.
### 11478 cardeurfoldkit
- Role : Cardeurs de hunier : pliage de cas identiques avec consommation pour la famille cardeur, acteur direct du volet 115.
- D : cardeurpickkit, buringuardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cardeur gagne un mode differentiel avec prises finies.
### 11479 cardeurmarkkit
- Role : Cardeurs de hunier : marqueur et recherche rapide par empreinte pour la famille cardeur, acteur direct du volet 115.
- D : cardeurfoldkit, buringuardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cardeur gagne un mode differentiel avec empreintes stables.
### 11480 cardeurguardkit
- Role : Cardeurs de hunier : sentinelle a seuils avec reprise mesuree pour la famille cardeur, acteur direct du volet 115.
- D : cardeurmarkkit, buringuardkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cardeur gagne un mode differentiel avec escalation encadree.
## Lot 1149 (Carenes de gabie) (monolithes 11481 a 11490) —
### 11481 carenedrillkit
- Role : Carenes de gabie : exercice complet de bout en bout avec rapport pour la famille carene, acteur direct du volet 115.
- D : learningkit, bustierledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille carene gagne un mode differentiel avec scenarios tournes.
### 11482 careneplankkit
- Role : Carenes de gabie : cadre de resultats planifies et revus pour la famille carene, acteur direct du volet 115.
- D : carenedrillkit, bustierledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carene gagne un mode differentiel avec jalons coches.
### 11483 carenesealkit
- Role : Carenes de gabie : registre canonique signe pour la famille carene, acteur direct du volet 115.
- D : careneplankkit, bustierledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carene gagne un mode differentiel avec signature locale.
### 11484 carenegatekit
- Role : Carenes de gabie : porte d acces avec erreurs explicites et reprise a la barre pour la famille carene, acteur direct du volet 115.
- D : carenesealkit, bustierledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carene gagne un mode differentiel avec permissions explicites.
### 11485 carenelogkit
- Role : Carenes de gabie : journal avec rotation et lecture rejouable pour la famille carene, acteur direct du volet 115.
- D : carenegatekit, bustierledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carene gagne un mode differentiel avec retention parametree.
### 11486 carenepickkit
- Role : Carenes de gabie : echantillonneur selectif pondere pour la famille carene, acteur direct du volet 115.
- D : carenelogkit, bustierledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carene gagne un mode differentiel avec poids ajustables.
### 11487 carenefoldkit
- Role : Carenes de gabie : pliage de cas identiques avec consommation pour la famille carene, acteur direct du volet 115.
- D : carenepickkit, bustierledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carene gagne un mode differentiel avec prises finies.
### 11488 carenemarkkit
- Role : Carenes de gabie : marqueur et recherche rapide par empreinte pour la famille carene, acteur direct du volet 115.
- D : carenefoldkit, bustierledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carene gagne un mode differentiel avec empreintes stables.
### 11489 careneguardkit
- Role : Carenes de gabie : sentinelle a seuils avec reprise mesuree pour la famille carene, acteur direct du volet 115.
- D : carenemarkkit, bustierledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carene gagne un mode differentiel avec escalation encadree.
### 11490 careneledgerkit
- Role : Carenes de gabie : etat des evenements horodate pour la famille carene, acteur direct du volet 115.
- D : careneguardkit, bustierledgerkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carene gagne un mode differentiel avec export nettoye.
## Lot 1150 (gouvernance bilan des 11500) (monolithes 11491 a 11500) —
### 11491 carpetteplankkit
- Role : Carpettes de baupres : cadre de resultats planifies et revus pour la famille carpette, acteur direct du volet 115.
- D : learningkit, cachalotdrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carpette gagne un mode differentiel avec jalons coches.
### 11492 carpettesealkit
- Role : Carpettes de baupres : registre canonique signe pour la famille carpette, acteur direct du volet 115.
- D : carpetteplankkit, cachalotdrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carpette gagne un mode differentiel avec signature locale.
### 11493 carpettegatekit
- Role : Carpettes de baupres : porte d acces avec erreurs explicites et reprise a la barre pour la famille carpette, acteur direct du volet 115.
- D : carpettesealkit, cachalotdrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carpette gagne un mode differentiel avec permissions explicites.
### 11494 carpettelogkit
- Role : Carpettes de baupres : journal avec rotation et lecture rejouable pour la famille carpette, acteur direct du volet 115.
- D : carpettegatekit, cachalotdrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carpette gagne un mode differentiel avec retention parametree.
### 11495 carpettepickkit
- Role : Carpettes de baupres : echantillonneur selectif pondere pour la famille carpette, acteur direct du volet 115.
- D : carpettelogkit, cachalotdrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carpette gagne un mode differentiel avec poids ajustables.
### 11496 carpettefoldkit
- Role : Carpettes de baupres : pliage de cas identiques avec consommation pour la famille carpette, acteur direct du volet 115.
- D : carpettepickkit, cachalotdrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carpette gagne un mode differentiel avec prises finies.
### 11497 carpettemarkkit
- Role : Carpettes de baupres : marqueur et recherche rapide par empreinte pour la famille carpette, acteur direct du volet 115.
- D : carpettefoldkit, cachalotdrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carpette gagne un mode differentiel avec empreintes stables.
### 11498 carpetteguardkit
- Role : Carpettes de baupres : sentinelle a seuils avec reprise mesuree pour la famille carpette, acteur direct du volet 115.
- D : carpettemarkkit, cachalotdrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carpette gagne un mode differentiel avec escalation encadree.
### 11499 carpetteledgerkit
- Role : Carpettes de baupres : etat des evenements horodate pour la famille carpette, acteur direct du volet 115.
- D : carpetteguardkit, cachalotdrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille carpette gagne un mode differentiel avec export nettoye.
### 11500 carpettedrillkit
- Role : Carpettes de baupres : exercice complet de bout en bout avec rapport pour la famille carpette, acteur direct du volet 115.
- D : carpetteledgerkit, cachalotdrillkit
- Sortie : snippet socle commun du volet : run(entree) -> sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille carpette gagne un mode differentiel avec scenarios tournes.
Fin du volet 115 (11401 a 11500).
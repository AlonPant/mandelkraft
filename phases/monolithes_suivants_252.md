# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 252 (25101 a 25200)

Volet 252 : 100 monolithes numerotes de 25101 a 25200, dependances et noms verifies mecaniquement contre les volets 1 a 251 (volets 1 a 251), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 251, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 25200.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 251 issus des canvases livres, ranges de 2510 a 2520 avec rappel des volets 1 a 251 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

ancre|Ancres de mouillage  
atelier|Ateliers de forge  
baril|Barils de poudre  
barre|Barres de rive  
bassin|Bassins de batelier  
beffroi|Beffrois de halle  
brique|Briques de chanvre  
brise|Brises de mer  
broche|Broches de rotisseur  
brouet|Brouets de couvent

## Lot 2510 (Ancres de mouillage) (monolithes 25101 a 25110) —

### 25101 ancresealkit

- Role : Ancres de mouillage : registre canonique signe pour la famille ancre, acteur direct du volet 252.
- D : learningkit, poidsplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ancre gagne un mode differentiel avec signature locale.

### 25102 ancregatekit

- Role : Ancres de mouillage : porte d acces avec erreurs explicites et reprise a la barre pour la famille ancre, acteur direct du volet 252.
- D : ancresealkit, poidsplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ancre gagne un mode differentiel avec permissions explicites.

### 25103 ancrelogkit

- Role : Ancres de mouillage : journal avec rotation et lecture rejouable pour la famille ancre, acteur direct du volet 252.
- D : ancregatekit, poidsplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ancre gagne un mode differentiel avec retention parametree.

### 25104 ancrepickkit

- Role : Ancres de mouillage : echantillonneur selectif pondere pour la famille ancre, acteur direct du volet 252.
- D : ancrelogkit, poidsplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ancre gagne un mode differentiel avec poids ajustables.

### 25105 ancrefoldkit

- Role : Ancres de mouillage : pliage de cas identiques avec consommation pour la famille ancre, acteur direct du volet 252.
- D : ancrepickkit, poidsplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ancre gagne un mode differentiel avec prises finies.

### 25106 ancremarkkit

- Role : Ancres de mouillage : marqueur et recherche rapide par empreinte pour la famille ancre, acteur direct du volet 252.
- D : ancrefoldkit, poidsplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ancre gagne un mode differentiel avec empreintes stables.

### 25107 ancreguardkit

- Role : Ancres de mouillage : sentinelle a seuils avec reprise mesuree pour la famille ancre, acteur direct du volet 252.
- D : ancremarkkit, poidsplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ancre gagne un mode differentiel avec escalation encadree.

### 25108 ancreledgerkit

- Role : Ancres de mouillage : etat des evenements horodate pour la famille ancre, acteur direct du volet 252.
- D : ancreguardkit, poidsplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ancre gagne un mode differentiel avec export nettoye.

### 25109 ancredrillkit

- Role : Ancres de mouillage : exercice complet de bout en bout avec rapport pour la famille ancre, acteur direct du volet 252.
- D : ancreledgerkit, poidsplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille ancre gagne un mode differentiel avec scenarios tournes.

### 25110 ancreplankkit

- Role : Ancres de mouillage : cadre de resultats planifies et revus pour la famille ancre, acteur direct du volet 252.
- D : ancredrillkit, poidsplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ancre gagne un mode differentiel avec jalons coches.

## Lot 2511 (Ateliers de forge) (monolithes 25111 a 25120) —

### 25111 ateliergatekit

- Role : Ateliers de forge : porte d acces avec erreurs explicites et reprise a la barre pour la famille atelier, acteur direct du volet 252.
- D : learningkit, poinconsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille atelier gagne un mode differentiel avec permissions explicites.

### 25112 atelierlogkit

- Role : Ateliers de forge : journal avec rotation et lecture rejouable pour la famille atelier, acteur direct du volet 252.
- D : ateliergatekit, poinconsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille atelier gagne un mode differentiel avec retention parametree.

### 25113 atelierpickkit

- Role : Ateliers de forge : echantillonneur selectif pondere pour la famille atelier, acteur direct du volet 252.
- D : atelierlogkit, poinconsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille atelier gagne un mode differentiel avec poids ajustables.

### 25114 atelierfoldkit

- Role : Ateliers de forge : pliage de cas identiques avec consommation pour la famille atelier, acteur direct du volet 252.
- D : atelierpickkit, poinconsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille atelier gagne un mode differentiel avec prises finies.

### 25115 ateliermarkkit

- Role : Ateliers de forge : marqueur et recherche rapide par empreinte pour la famille atelier, acteur direct du volet 252.
- D : atelierfoldkit, poinconsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille atelier gagne un mode differentiel avec empreintes stables.

### 25116 atelierguardkit

- Role : Ateliers de forge : sentinelle a seuils avec reprise mesuree pour la famille atelier, acteur direct du volet 252.
- D : ateliermarkkit, poinconsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille atelier gagne un mode differentiel avec escalation encadree.

### 25117 atelierledgerkit

- Role : Ateliers de forge : etat des evenements horodate pour la famille atelier, acteur direct du volet 252.
- D : atelierguardkit, poinconsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille atelier gagne un mode differentiel avec export nettoye.

### 25118 atelierdrillkit

- Role : Ateliers de forge : exercice complet de bout en bout avec rapport pour la famille atelier, acteur direct du volet 252.
- D : atelierledgerkit, poinconsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille atelier gagne un mode differentiel avec scenarios tournes.

### 25119 atelierplankkit

- Role : Ateliers de forge : cadre de resultats planifies et revus pour la famille atelier, acteur direct du volet 252.
- D : atelierdrillkit, poinconsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille atelier gagne un mode differentiel avec jalons coches.

### 25120 ateliersealkit

- Role : Ateliers de forge : registre canonique signe pour la famille atelier, acteur direct du volet 252.
- D : atelierplankkit, poinconsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille atelier gagne un mode differentiel avec signature locale.

## Lot 2512 (Barils de poudre) (monolithes 25121 a 25130) —

### 25121 barillogkit

- Role : Barils de poudre : journal avec rotation et lecture rejouable pour la famille baril, acteur direct du volet 252.
- D : learningkit, poiregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille baril gagne un mode differentiel avec retention parametree.

### 25122 barilpickkit

- Role : Barils de poudre : echantillonneur selectif pondere pour la famille baril, acteur direct du volet 252.
- D : barillogkit, poiregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille baril gagne un mode differentiel avec poids ajustables.

### 25123 barilfoldkit

- Role : Barils de poudre : pliage de cas identiques avec consommation pour la famille baril, acteur direct du volet 252.
- D : barilpickkit, poiregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille baril gagne un mode differentiel avec prises finies.

### 25124 barilmarkkit

- Role : Barils de poudre : marqueur et recherche rapide par empreinte pour la famille baril, acteur direct du volet 252.
- D : barilfoldkit, poiregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille baril gagne un mode differentiel avec empreintes stables.

### 25125 barilguardkit

- Role : Barils de poudre : sentinelle a seuils avec reprise mesuree pour la famille baril, acteur direct du volet 252.
- D : barilmarkkit, poiregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille baril gagne un mode differentiel avec escalation encadree.

### 25126 barilledgerkit

- Role : Barils de poudre : etat des evenements horodate pour la famille baril, acteur direct du volet 252.
- D : barilguardkit, poiregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille baril gagne un mode differentiel avec export nettoye.

### 25127 barildrillkit

- Role : Barils de poudre : exercice complet de bout en bout avec rapport pour la famille baril, acteur direct du volet 252.
- D : barilledgerkit, poiregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille baril gagne un mode differentiel avec scenarios tournes.

### 25128 barilplankkit

- Role : Barils de poudre : cadre de resultats planifies et revus pour la famille baril, acteur direct du volet 252.
- D : barildrillkit, poiregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille baril gagne un mode differentiel avec jalons coches.

### 25129 barilsealkit

- Role : Barils de poudre : registre canonique signe pour la famille baril, acteur direct du volet 252.
- D : barilplankkit, poiregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille baril gagne un mode differentiel avec signature locale.

### 25130 barilgatekit

- Role : Barils de poudre : porte d acces avec erreurs explicites et reprise a la barre pour la famille baril, acteur direct du volet 252.
- D : barilsealkit, poiregatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille baril gagne un mode differentiel avec permissions explicites.

## Lot 2513 (Barres de rive) (monolithes 25131 a 25140) —

### 25131 barrepickkit

- Role : Barres de rive : echantillonneur selectif pondere pour la famille barre, acteur direct du volet 252.
- D : learningkit, pommeaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barre gagne un mode differentiel avec poids ajustables.

### 25132 barrefoldkit

- Role : Barres de rive : pliage de cas identiques avec consommation pour la famille barre, acteur direct du volet 252.
- D : barrepickkit, pommeaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barre gagne un mode differentiel avec prises finies.

### 25133 barremarkkit

- Role : Barres de rive : marqueur et recherche rapide par empreinte pour la famille barre, acteur direct du volet 252.
- D : barrefoldkit, pommeaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barre gagne un mode differentiel avec empreintes stables.

### 25134 barreguardkit

- Role : Barres de rive : sentinelle a seuils avec reprise mesuree pour la famille barre, acteur direct du volet 252.
- D : barremarkkit, pommeaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barre gagne un mode differentiel avec escalation encadree.

### 25135 barreledgerkit

- Role : Barres de rive : etat des evenements horodate pour la famille barre, acteur direct du volet 252.
- D : barreguardkit, pommeaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barre gagne un mode differentiel avec export nettoye.

### 25136 barredrillkit

- Role : Barres de rive : exercice complet de bout en bout avec rapport pour la famille barre, acteur direct du volet 252.
- D : barreledgerkit, pommeaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille barre gagne un mode differentiel avec scenarios tournes.

### 25137 barreplankkit

- Role : Barres de rive : cadre de resultats planifies et revus pour la famille barre, acteur direct du volet 252.
- D : barredrillkit, pommeaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barre gagne un mode differentiel avec jalons coches.

### 25138 barresealkit

- Role : Barres de rive : registre canonique signe pour la famille barre, acteur direct du volet 252.
- D : barreplankkit, pommeaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barre gagne un mode differentiel avec signature locale.

### 25139 barregatekit

- Role : Barres de rive : porte d acces avec erreurs explicites et reprise a la barre pour la famille barre, acteur direct du volet 252.
- D : barresealkit, pommeaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barre gagne un mode differentiel avec permissions explicites.

### 25140 barrelogkit

- Role : Barres de rive : journal avec rotation et lecture rejouable pour la famille barre, acteur direct du volet 252.
- D : barregatekit, pommeaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barre gagne un mode differentiel avec retention parametree.

## Lot 2514 (Bassins de batelier) (monolithes 25141 a 25150) —

### 25141 bassinfoldkit

- Role : Bassins de batelier : pliage de cas identiques avec consommation pour la famille bassin, acteur direct du volet 252.
- D : learningkit, poncagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bassin gagne un mode differentiel avec prises finies.

### 25142 bassinmarkkit

- Role : Bassins de batelier : marqueur et recherche rapide par empreinte pour la famille bassin, acteur direct du volet 252.
- D : bassinfoldkit, poncagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bassin gagne un mode differentiel avec empreintes stables.

### 25143 bassinguardkit

- Role : Bassins de batelier : sentinelle a seuils avec reprise mesuree pour la famille bassin, acteur direct du volet 252.
- D : bassinmarkkit, poncagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bassin gagne un mode differentiel avec escalation encadree.

### 25144 bassinledgerkit

- Role : Bassins de batelier : etat des evenements horodate pour la famille bassin, acteur direct du volet 252.
- D : bassinguardkit, poncagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bassin gagne un mode differentiel avec export nettoye.

### 25145 bassindrillkit

- Role : Bassins de batelier : exercice complet de bout en bout avec rapport pour la famille bassin, acteur direct du volet 252.
- D : bassinledgerkit, poncagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille bassin gagne un mode differentiel avec scenarios tournes.

### 25146 bassinplankkit

- Role : Bassins de batelier : cadre de resultats planifies et revus pour la famille bassin, acteur direct du volet 252.
- D : bassindrillkit, poncagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bassin gagne un mode differentiel avec jalons coches.

### 25147 bassinsealkit

- Role : Bassins de batelier : registre canonique signe pour la famille bassin, acteur direct du volet 252.
- D : bassinplankkit, poncagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bassin gagne un mode differentiel avec signature locale.

### 25148 bassingatekit

- Role : Bassins de batelier : porte d acces avec erreurs explicites et reprise a la barre pour la famille bassin, acteur direct du volet 252.
- D : bassinsealkit, poncagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bassin gagne un mode differentiel avec permissions explicites.

### 25149 bassinlogkit

- Role : Bassins de batelier : journal avec rotation et lecture rejouable pour la famille bassin, acteur direct du volet 252.
- D : bassingatekit, poncagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bassin gagne un mode differentiel avec retention parametree.

### 25150 bassinpickkit

- Role : Bassins de batelier : echantillonneur selectif pondere pour la famille bassin, acteur direct du volet 252.
- D : bassinlogkit, poncagepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bassin gagne un mode differentiel avec poids ajustables.

## Lot 2515 (Beffrois de halle) (monolithes 25151 a 25160) —

### 25151 beffroimarkkit

- Role : Beffrois de halle : marqueur et recherche rapide par empreinte pour la famille beffroi, acteur direct du volet 252.
- D : learningkit, pontefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beffroi gagne un mode differentiel avec empreintes stables.

### 25152 beffroiguardkit

- Role : Beffrois de halle : sentinelle a seuils avec reprise mesuree pour la famille beffroi, acteur direct du volet 252.
- D : beffroimarkkit, pontefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beffroi gagne un mode differentiel avec escalation encadree.

### 25153 beffroiledgerkit

- Role : Beffrois de halle : etat des evenements horodate pour la famille beffroi, acteur direct du volet 252.
- D : beffroiguardkit, pontefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beffroi gagne un mode differentiel avec export nettoye.

### 25154 beffroidrillkit

- Role : Beffrois de halle : exercice complet de bout en bout avec rapport pour la famille beffroi, acteur direct du volet 252.
- D : beffroiledgerkit, pontefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille beffroi gagne un mode differentiel avec scenarios tournes.

### 25155 beffroiplankkit

- Role : Beffrois de halle : cadre de resultats planifies et revus pour la famille beffroi, acteur direct du volet 252.
- D : beffroidrillkit, pontefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beffroi gagne un mode differentiel avec jalons coches.

### 25156 beffroisealkit

- Role : Beffrois de halle : registre canonique signe pour la famille beffroi, acteur direct du volet 252.
- D : beffroiplankkit, pontefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beffroi gagne un mode differentiel avec signature locale.

### 25157 beffroigatekit

- Role : Beffrois de halle : porte d acces avec erreurs explicites et reprise a la barre pour la famille beffroi, acteur direct du volet 252.
- D : beffroisealkit, pontefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beffroi gagne un mode differentiel avec permissions explicites.

### 25158 beffroilogkit

- Role : Beffrois de halle : journal avec rotation et lecture rejouable pour la famille beffroi, acteur direct du volet 252.
- D : beffroigatekit, pontefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beffroi gagne un mode differentiel avec retention parametree.

### 25159 beffroipickkit

- Role : Beffrois de halle : echantillonneur selectif pondere pour la famille beffroi, acteur direct du volet 252.
- D : beffroilogkit, pontefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beffroi gagne un mode differentiel avec poids ajustables.

### 25160 beffroifoldkit

- Role : Beffrois de halle : pliage de cas identiques avec consommation pour la famille beffroi, acteur direct du volet 252.
- D : beffroipickkit, pontefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beffroi gagne un mode differentiel avec prises finies.

## Lot 2516 (Briques de chanvre) (monolithes 25161 a 25170) —

### 25161 briqueguardkit

- Role : Briques de chanvre : sentinelle a seuils avec reprise mesuree pour la famille brique, acteur direct du volet 252.
- D : learningkit, pontonmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brique gagne un mode differentiel avec escalation encadree.

### 25162 briqueledgerkit

- Role : Briques de chanvre : etat des evenements horodate pour la famille brique, acteur direct du volet 252.
- D : briqueguardkit, pontonmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brique gagne un mode differentiel avec export nettoye.

### 25163 briquedrillkit

- Role : Briques de chanvre : exercice complet de bout en bout avec rapport pour la famille brique, acteur direct du volet 252.
- D : briqueledgerkit, pontonmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille brique gagne un mode differentiel avec scenarios tournes.

### 25164 briqueplankkit

- Role : Briques de chanvre : cadre de resultats planifies et revus pour la famille brique, acteur direct du volet 252.
- D : briquedrillkit, pontonmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brique gagne un mode differentiel avec jalons coches.

### 25165 briquesealkit

- Role : Briques de chanvre : registre canonique signe pour la famille brique, acteur direct du volet 252.
- D : briqueplankkit, pontonmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brique gagne un mode differentiel avec signature locale.

### 25166 briquegatekit

- Role : Briques de chanvre : porte d acces avec erreurs explicites et reprise a la barre pour la famille brique, acteur direct du volet 252.
- D : briquesealkit, pontonmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brique gagne un mode differentiel avec permissions explicites.

### 25167 briquelogkit

- Role : Briques de chanvre : journal avec rotation et lecture rejouable pour la famille brique, acteur direct du volet 252.
- D : briquegatekit, pontonmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brique gagne un mode differentiel avec retention parametree.

### 25168 briquepickkit

- Role : Briques de chanvre : echantillonneur selectif pondere pour la famille brique, acteur direct du volet 252.
- D : briquelogkit, pontonmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brique gagne un mode differentiel avec poids ajustables.

### 25169 briquefoldkit

- Role : Briques de chanvre : pliage de cas identiques avec consommation pour la famille brique, acteur direct du volet 252.
- D : briquepickkit, pontonmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brique gagne un mode differentiel avec prises finies.

### 25170 briquemarkkit

- Role : Briques de chanvre : marqueur et recherche rapide par empreinte pour la famille brique, acteur direct du volet 252.
- D : briquefoldkit, pontonmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brique gagne un mode differentiel avec empreintes stables.

## Lot 2517 (Brises de mer) (monolithes 25171 a 25180) —

### 25171 briseledgerkit

- Role : Brises de mer : etat des evenements horodate pour la famille brise, acteur direct du volet 252.
- D : learningkit, pontsguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brise gagne un mode differentiel avec export nettoye.

### 25172 brisedrillkit

- Role : Brises de mer : exercice complet de bout en bout avec rapport pour la famille brise, acteur direct du volet 252.
- D : briseledgerkit, pontsguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille brise gagne un mode differentiel avec scenarios tournes.

### 25173 briseplankkit

- Role : Brises de mer : cadre de resultats planifies et revus pour la famille brise, acteur direct du volet 252.
- D : brisedrillkit, pontsguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brise gagne un mode differentiel avec jalons coches.

### 25174 brisesealkit

- Role : Brises de mer : registre canonique signe pour la famille brise, acteur direct du volet 252.
- D : briseplankkit, pontsguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brise gagne un mode differentiel avec signature locale.

### 25175 brisegatekit

- Role : Brises de mer : porte d acces avec erreurs explicites et reprise a la barre pour la famille brise, acteur direct du volet 252.
- D : brisesealkit, pontsguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brise gagne un mode differentiel avec permissions explicites.

### 25176 briselogkit

- Role : Brises de mer : journal avec rotation et lecture rejouable pour la famille brise, acteur direct du volet 252.
- D : brisegatekit, pontsguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brise gagne un mode differentiel avec retention parametree.

### 25177 brisepickkit

- Role : Brises de mer : echantillonneur selectif pondere pour la famille brise, acteur direct du volet 252.
- D : briselogkit, pontsguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brise gagne un mode differentiel avec poids ajustables.

### 25178 brisefoldkit

- Role : Brises de mer : pliage de cas identiques avec consommation pour la famille brise, acteur direct du volet 252.
- D : brisepickkit, pontsguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brise gagne un mode differentiel avec prises finies.

### 25179 brisemarkkit

- Role : Brises de mer : marqueur et recherche rapide par empreinte pour la famille brise, acteur direct du volet 252.
- D : brisefoldkit, pontsguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brise gagne un mode differentiel avec empreintes stables.

### 25180 briseguardkit

- Role : Brises de mer : sentinelle a seuils avec reprise mesuree pour la famille brise, acteur direct du volet 252.
- D : brisemarkkit, pontsguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brise gagne un mode differentiel avec escalation encadree.

## Lot 2518 (Broches de rotisseur) (monolithes 25181 a 25190) —

### 25181 brochedrillkit

- Role : Broches de rotisseur : exercice complet de bout en bout avec rapport pour la famille broche, acteur direct du volet 252.
- D : learningkit, poolishledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille broche gagne un mode differentiel avec scenarios tournes.

### 25182 brocheplankkit

- Role : Broches de rotisseur : cadre de resultats planifies et revus pour la famille broche, acteur direct du volet 252.
- D : brochedrillkit, poolishledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille broche gagne un mode differentiel avec jalons coches.

### 25183 brochesealkit

- Role : Broches de rotisseur : registre canonique signe pour la famille broche, acteur direct du volet 252.
- D : brocheplankkit, poolishledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille broche gagne un mode differentiel avec signature locale.

### 25184 brochegatekit

- Role : Broches de rotisseur : porte d acces avec erreurs explicites et reprise a la barre pour la famille broche, acteur direct du volet 252.
- D : brochesealkit, poolishledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille broche gagne un mode differentiel avec permissions explicites.

### 25185 brochelogkit

- Role : Broches de rotisseur : journal avec rotation et lecture rejouable pour la famille broche, acteur direct du volet 252.
- D : brochegatekit, poolishledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille broche gagne un mode differentiel avec retention parametree.

### 25186 brochepickkit

- Role : Broches de rotisseur : echantillonneur selectif pondere pour la famille broche, acteur direct du volet 252.
- D : brochelogkit, poolishledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille broche gagne un mode differentiel avec poids ajustables.

### 25187 brochefoldkit

- Role : Broches de rotisseur : pliage de cas identiques avec consommation pour la famille broche, acteur direct du volet 252.
- D : brochepickkit, poolishledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille broche gagne un mode differentiel avec prises finies.

### 25188 brochemarkkit

- Role : Broches de rotisseur : marqueur et recherche rapide par empreinte pour la famille broche, acteur direct du volet 252.
- D : brochefoldkit, poolishledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille broche gagne un mode differentiel avec empreintes stables.

### 25189 brocheguardkit

- Role : Broches de rotisseur : sentinelle a seuils avec reprise mesuree pour la famille broche, acteur direct du volet 252.
- D : brochemarkkit, poolishledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille broche gagne un mode differentiel avec escalation encadree.

### 25190 brocheledgerkit

- Role : Broches de rotisseur : etat des evenements horodate pour la famille broche, acteur direct du volet 252.
- D : brocheguardkit, poolishledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille broche gagne un mode differentiel avec export nettoye.

## Lot 2519 (Brouets de couvent) (monolithes 25191 a 25200) —

### 25191 brouetplankkit

- Role : Brouets de couvent : cadre de resultats planifies et revus pour la famille brouet, acteur direct du volet 252.
- D : learningkit, porcelainedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brouet gagne un mode differentiel avec jalons coches.

### 25192 brouetsealkit

- Role : Brouets de couvent : registre canonique signe pour la famille brouet, acteur direct du volet 252.
- D : brouetplankkit, porcelainedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brouet gagne un mode differentiel avec signature locale.

### 25193 brouetgatekit

- Role : Brouets de couvent : porte d acces avec erreurs explicites et reprise a la barre pour la famille brouet, acteur direct du volet 252.
- D : brouetsealkit, porcelainedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brouet gagne un mode differentiel avec permissions explicites.

### 25194 brouetlogkit

- Role : Brouets de couvent : journal avec rotation et lecture rejouable pour la famille brouet, acteur direct du volet 252.
- D : brouetgatekit, porcelainedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brouet gagne un mode differentiel avec retention parametree.

### 25195 brouetpickkit

- Role : Brouets de couvent : echantillonneur selectif pondere pour la famille brouet, acteur direct du volet 252.
- D : brouetlogkit, porcelainedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brouet gagne un mode differentiel avec poids ajustables.

### 25196 brouetfoldkit

- Role : Brouets de couvent : pliage de cas identiques avec consommation pour la famille brouet, acteur direct du volet 252.
- D : brouetpickkit, porcelainedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brouet gagne un mode differentiel avec prises finies.

### 25197 brouetmarkkit

- Role : Brouets de couvent : marqueur et recherche rapide par empreinte pour la famille brouet, acteur direct du volet 252.
- D : brouetfoldkit, porcelainedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brouet gagne un mode differentiel avec empreintes stables.

### 25198 brouetguardkit

- Role : Brouets de couvent : sentinelle a seuils avec reprise mesuree pour la famille brouet, acteur direct du volet 252.
- D : brouetmarkkit, porcelainedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brouet gagne un mode differentiel avec escalation encadree.

### 25199 brouetledgerkit

- Role : Brouets de couvent : etat des evenements horodate pour la famille brouet, acteur direct du volet 252.
- D : brouetguardkit, porcelainedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille brouet gagne un mode differentiel avec export nettoye.

### 25200 brouetdrillkit

- Role : Brouets de couvent : exercice complet de bout en bout avec rapport pour la famille brouet, acteur direct du volet 252.
- D : brouetledgerkit, porcelainedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille brouet gagne un mode differentiel avec scenarios tournes.  
Fin du volet 252 (25101 a 25200).
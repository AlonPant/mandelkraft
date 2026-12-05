# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 304 (30301 a 30400)

Volet 304 : 100 monolithes numerotes de 30301 a 30400, dependances et noms verifies mecaniquement contre les volets 1 a 303 (volets 1 a 303), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 303, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 30400.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 303 issus des canvases livres, ranges de 3030 a 3040 avec rappel des volets 1 a 303 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

zarzuela|Zarzuelas de scene de cafe concert  
zazou|Zazous de cave de jazz  
zellige|Zelliges de pan de patio  
zeppelin|Zeppelins de hangar de aerostation  
zibeline|Orangers de zibelineie  
ziggourat|Ziggourats de terrasse de temple  
zinzin|Zinzins de manege de foire  
zircone|Zircones de creuset de four a chalumeau  
zither|Zithers de table de menestrel  
zombi|Zombis de veillee de tambour

## Lot 3030 (Zarzuelas de scene de cafe concert) (monolithes 30301 a 30310) —

### 30301 zarzuelasealkit

- Role : Zarzuelas de scene de cafe concert : registre canonique signe pour la famille zarzuela, acteur direct du volet 304.
- D : learningkit, yackplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zarzuela gagne un mode differentiel avec signature locale.

### 30302 zarzuelagatekit

- Role : Zarzuelas de scene de cafe concert : porte d acces avec erreurs explicites et reprise a la barre pour la famille zarzuela, acteur direct du volet 304.
- D : zarzuelasealkit, yackplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zarzuela gagne un mode differentiel avec permissions explicites.

### 30303 zarzuelalogkit

- Role : Zarzuelas de scene de cafe concert : journal avec rotation et lecture rejouable pour la famille zarzuela, acteur direct du volet 304.
- D : zarzuelagatekit, yackplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zarzuela gagne un mode differentiel avec retention parametree.

### 30304 zarzuelapickkit

- Role : Zarzuelas de scene de cafe concert : echantillonneur selectif pondere pour la famille zarzuela, acteur direct du volet 304.
- D : zarzuelalogkit, yackplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zarzuela gagne un mode differentiel avec poids ajustables.

### 30305 zarzuelafoldkit

- Role : Zarzuelas de scene de cafe concert : pliage de cas identiques avec consommation pour la famille zarzuela, acteur direct du volet 304.
- D : zarzuelapickkit, yackplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zarzuela gagne un mode differentiel avec prises finies.

### 30306 zarzuelamarkkit

- Role : Zarzuelas de scene de cafe concert : marqueur et recherche rapide par empreinte pour la famille zarzuela, acteur direct du volet 304.
- D : zarzuelafoldkit, yackplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zarzuela gagne un mode differentiel avec empreintes stables.

### 30307 zarzuelaguardkit

- Role : Zarzuelas de scene de cafe concert : sentinelle a seuils avec reprise mesuree pour la famille zarzuela, acteur direct du volet 304.
- D : zarzuelamarkkit, yackplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zarzuela gagne un mode differentiel avec escalation encadree.

### 30308 zarzuelaledgerkit

- Role : Zarzuelas de scene de cafe concert : etat des evenements horodate pour la famille zarzuela, acteur direct du volet 304.
- D : zarzuelaguardkit, yackplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zarzuela gagne un mode differentiel avec export nettoye.

### 30309 zarzueladrillkit

- Role : Zarzuelas de scene de cafe concert : exercice complet de bout en bout avec rapport pour la famille zarzuela, acteur direct du volet 304.
- D : zarzuelaledgerkit, yackplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, zibeline, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille zarzuela gagne un mode differentiel avec scenarios tournes.

### 30310 zarzuelaplankkit

- Role : Zarzuelas de scene de cafe concert : cadre de resultats planifies et revus pour la famille zarzuela, acteur direct du volet 304.
- D : zarzueladrillkit, yackplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zarzuela gagne un mode differentiel avec jalons coches.

## Lot 3031 (Zazous de cave de jazz) (monolithes 30311 a 30320) —

### 30311 zazougatekit

- Role : Zazous de cave de jazz : porte d acces avec erreurs explicites et reprise a la barre pour la famille zazou, acteur direct du volet 304.
- D : learningkit, yamsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zazou gagne un mode differentiel avec permissions explicites.

### 30312 zazoulogkit

- Role : Zazous de cave de jazz : journal avec rotation et lecture rejouable pour la famille zazou, acteur direct du volet 304.
- D : zazougatekit, yamsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zazou gagne un mode differentiel avec retention parametree.

### 30313 zazoupickkit

- Role : Zazous de cave de jazz : echantillonneur selectif pondere pour la famille zazou, acteur direct du volet 304.
- D : zazoulogkit, yamsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zazou gagne un mode differentiel avec poids ajustables.

### 30314 zazoufoldkit

- Role : Zazous de cave de jazz : pliage de cas identiques avec consommation pour la famille zazou, acteur direct du volet 304.
- D : zazoupickkit, yamsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zazou gagne un mode differentiel avec prises finies.

### 30315 zazoumarkkit

- Role : Zazous de cave de jazz : marqueur et recherche rapide par empreinte pour la famille zazou, acteur direct du volet 304.
- D : zazoufoldkit, yamsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zazou gagne un mode differentiel avec empreintes stables.

### 30316 zazouguardkit

- Role : Zazous de cave de jazz : sentinelle a seuils avec reprise mesuree pour la famille zazou, acteur direct du volet 304.
- D : zazoumarkkit, yamsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zazou gagne un mode differentiel avec escalation encadree.

### 30317 zazouledgerkit

- Role : Zazous de cave de jazz : etat des evenements horodate pour la famille zazou, acteur direct du volet 304.
- D : zazouguardkit, yamsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zazou gagne un mode differentiel avec export nettoye.

### 30318 zazoudrillkit

- Role : Zazous de cave de jazz : exercice complet de bout en bout avec rapport pour la famille zazou, acteur direct du volet 304.
- D : zazouledgerkit, yamsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, zibeline, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille zazou gagne un mode differentiel avec scenarios tournes.

### 30319 zazouplankkit

- Role : Zazous de cave de jazz : cadre de resultats planifies et revus pour la famille zazou, acteur direct du volet 304.
- D : zazoudrillkit, yamsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zazou gagne un mode differentiel avec jalons coches.

### 30320 zazousealkit

- Role : Zazous de cave de jazz : registre canonique signe pour la famille zazou, acteur direct du volet 304.
- D : zazouplankkit, yamsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zazou gagne un mode differentiel avec signature locale.

## Lot 3032 (Zelliges de pan de patio) (monolithes 30321 a 30330) —

### 30321 zelligelogkit

- Role : Zelliges de pan de patio : journal avec rotation et lecture rejouable pour la famille zellige, acteur direct du volet 304.
- D : learningkit, yapokgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zellige gagne un mode differentiel avec retention parametree.

### 30322 zelligepickkit

- Role : Zelliges de pan de patio : echantillonneur selectif pondere pour la famille zellige, acteur direct du volet 304.
- D : zelligelogkit, yapokgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zellige gagne un mode differentiel avec poids ajustables.

### 30323 zelligefoldkit

- Role : Zelliges de pan de patio : pliage de cas identiques avec consommation pour la famille zellige, acteur direct du volet 304.
- D : zelligepickkit, yapokgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zellige gagne un mode differentiel avec prises finies.

### 30324 zelligemarkkit

- Role : Zelliges de pan de patio : marqueur et recherche rapide par empreinte pour la famille zellige, acteur direct du volet 304.
- D : zelligefoldkit, yapokgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zellige gagne un mode differentiel avec empreintes stables.

### 30325 zelligeguardkit

- Role : Zelliges de pan de patio : sentinelle a seuils avec reprise mesuree pour la famille zellige, acteur direct du volet 304.
- D : zelligemarkkit, yapokgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zellige gagne un mode differentiel avec escalation encadree.

### 30326 zelligeledgerkit

- Role : Zelliges de pan de patio : etat des evenements horodate pour la famille zellige, acteur direct du volet 304.
- D : zelligeguardkit, yapokgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zellige gagne un mode differentiel avec export nettoye.

### 30327 zelligedrillkit

- Role : Zelliges de pan de patio : exercice complet de bout en bout avec rapport pour la famille zellige, acteur direct du volet 304.
- D : zelligeledgerkit, yapokgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, zibeline, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille zellige gagne un mode differentiel avec scenarios tournes.

### 30328 zelligeplankkit

- Role : Zelliges de pan de patio : cadre de resultats planifies et revus pour la famille zellige, acteur direct du volet 304.
- D : zelligedrillkit, yapokgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zellige gagne un mode differentiel avec jalons coches.

### 30329 zelligesealkit

- Role : Zelliges de pan de patio : registre canonique signe pour la famille zellige, acteur direct du volet 304.
- D : zelligeplankkit, yapokgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zellige gagne un mode differentiel avec signature locale.

### 30330 zelligegatekit

- Role : Zelliges de pan de patio : porte d acces avec erreurs explicites et reprise a la barre pour la famille zellige, acteur direct du volet 304.
- D : zelligesealkit, yapokgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zellige gagne un mode differentiel avec permissions explicites.

## Lot 3033 (Zeppelins de hangar de aerostation) (monolithes 30331 a 30340) —

### 30331 zeppelinpickkit

- Role : Zeppelins de hangar de aerostation : echantillonneur selectif pondere pour la famille zeppelin, acteur direct du volet 304.
- D : learningkit, yardlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zeppelin gagne un mode differentiel avec poids ajustables.

### 30332 zeppelinfoldkit

- Role : Zeppelins de hangar de aerostation : pliage de cas identiques avec consommation pour la famille zeppelin, acteur direct du volet 304.
- D : zeppelinpickkit, yardlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zeppelin gagne un mode differentiel avec prises finies.

### 30333 zeppelinmarkkit

- Role : Zeppelins de hangar de aerostation : marqueur et recherche rapide par empreinte pour la famille zeppelin, acteur direct du volet 304.
- D : zeppelinfoldkit, yardlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zeppelin gagne un mode differentiel avec empreintes stables.

### 30334 zeppelinguardkit

- Role : Zeppelins de hangar de aerostation : sentinelle a seuils avec reprise mesuree pour la famille zeppelin, acteur direct du volet 304.
- D : zeppelinmarkkit, yardlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zeppelin gagne un mode differentiel avec escalation encadree.

### 30335 zeppelinledgerkit

- Role : Zeppelins de hangar de aerostation : etat des evenements horodate pour la famille zeppelin, acteur direct du volet 304.
- D : zeppelinguardkit, yardlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zeppelin gagne un mode differentiel avec export nettoye.

### 30336 zeppelindrillkit

- Role : Zeppelins de hangar de aerostation : exercice complet de bout en bout avec rapport pour la famille zeppelin, acteur direct du volet 304.
- D : zeppelinledgerkit, yardlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, zibeline, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille zeppelin gagne un mode differentiel avec scenarios tournes.

### 30337 zeppelinplankkit

- Role : Zeppelins de hangar de aerostation : cadre de resultats planifies et revus pour la famille zeppelin, acteur direct du volet 304.
- D : zeppelindrillkit, yardlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zeppelin gagne un mode differentiel avec jalons coches.

### 30338 zeppelinsealkit

- Role : Zeppelins de hangar de aerostation : registre canonique signe pour la famille zeppelin, acteur direct du volet 304.
- D : zeppelinplankkit, yardlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zeppelin gagne un mode differentiel avec signature locale.

### 30339 zeppelingatekit

- Role : Zeppelins de hangar de aerostation : porte d acces avec erreurs explicites et reprise a la barre pour la famille zeppelin, acteur direct du volet 304.
- D : zeppelinsealkit, yardlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zeppelin gagne un mode differentiel avec permissions explicites.

### 30340 zeppelinlogkit

- Role : Zeppelins de hangar de aerostation : journal avec rotation et lecture rejouable pour la famille zeppelin, acteur direct du volet 304.
- D : zeppelingatekit, yardlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zeppelin gagne un mode differentiel avec retention parametree.

## Lot 3034 (Orangers de zibelineie) (monolithes 30341 a 30350) —

### 30341 zibelinefoldkit

- Role : Orangers de zibelineie : pliage de cas identiques avec consommation pour la famille zibeline, acteur direct du volet 304.
- D : learningkit, yataganpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zibeline gagne un mode differentiel avec prises finies.

### 30342 zibelinemarkkit

- Role : Orangers de zibelineie : marqueur et recherche rapide par empreinte pour la famille zibeline, acteur direct du volet 304.
- D : zibelinefoldkit, yataganpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zibeline gagne un mode differentiel avec empreintes stables.

### 30343 zibelineguardkit

- Role : Orangers de zibelineie : sentinelle a seuils avec reprise mesuree pour la famille zibeline, acteur direct du volet 304.
- D : zibelinemarkkit, yataganpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zibeline gagne un mode differentiel avec escalation encadree.

### 30344 zibelineledgerkit

- Role : Orangers de zibelineie : etat des evenements horodate pour la famille zibeline, acteur direct du volet 304.
- D : zibelineguardkit, yataganpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zibeline gagne un mode differentiel avec export nettoye.

### 30345 zibelinedrillkit

- Role : Orangers de zibelineie : exercice complet de bout en bout avec rapport pour la famille zibeline, acteur direct du volet 304.
- D : zibelineledgerkit, yataganpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, zibeline, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille zibeline gagne un mode differentiel avec scenarios tournes.

### 30346 zibelineplankkit

- Role : Orangers de zibelineie : cadre de resultats planifies et revus pour la famille zibeline, acteur direct du volet 304.
- D : zibelinedrillkit, yataganpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zibeline gagne un mode differentiel avec jalons coches.

### 30347 zibelinesealkit

- Role : Orangers de zibelineie : registre canonique signe pour la famille zibeline, acteur direct du volet 304.
- D : zibelineplankkit, yataganpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zibeline gagne un mode differentiel avec signature locale.

### 30348 zibelinegatekit

- Role : Orangers de zibelineie : porte d acces avec erreurs explicites et reprise a la barre pour la famille zibeline, acteur direct du volet 304.
- D : zibelinesealkit, yataganpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zibeline gagne un mode differentiel avec permissions explicites.

### 30349 zibelinelogkit

- Role : Orangers de zibelineie : journal avec rotation et lecture rejouable pour la famille zibeline, acteur direct du volet 304.
- D : zibelinegatekit, yataganpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zibeline gagne un mode differentiel avec retention parametree.

### 30350 zibelinepickkit

- Role : Orangers de zibelineie : echantillonneur selectif pondere pour la famille zibeline, acteur direct du volet 304.
- D : zibelinelogkit, yataganpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zibeline gagne un mode differentiel avec poids ajustables.

## Lot 3035 (Ziggourats de terrasse de temple) (monolithes 30351 a 30360) —

### 30351 ziggouratmarkkit

- Role : Ziggourats de terrasse de temple : marqueur et recherche rapide par empreinte pour la famille ziggourat, acteur direct du volet 304.
- D : learningkit, yeomanfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ziggourat gagne un mode differentiel avec empreintes stables.

### 30352 ziggouratguardkit

- Role : Ziggourats de terrasse de temple : sentinelle a seuils avec reprise mesuree pour la famille ziggourat, acteur direct du volet 304.
- D : ziggouratmarkkit, yeomanfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ziggourat gagne un mode differentiel avec escalation encadree.

### 30353 ziggouratledgerkit

- Role : Ziggourats de terrasse de temple : etat des evenements horodate pour la famille ziggourat, acteur direct du volet 304.
- D : ziggouratguardkit, yeomanfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ziggourat gagne un mode differentiel avec export nettoye.

### 30354 ziggouratdrillkit

- Role : Ziggourats de terrasse de temple : exercice complet de bout en bout avec rapport pour la famille ziggourat, acteur direct du volet 304.
- D : ziggouratledgerkit, yeomanfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, zibeline, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille ziggourat gagne un mode differentiel avec scenarios tournes.

### 30355 ziggouratplankkit

- Role : Ziggourats de terrasse de temple : cadre de resultats planifies et revus pour la famille ziggourat, acteur direct du volet 304.
- D : ziggouratdrillkit, yeomanfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ziggourat gagne un mode differentiel avec jalons coches.

### 30356 ziggouratsealkit

- Role : Ziggourats de terrasse de temple : registre canonique signe pour la famille ziggourat, acteur direct du volet 304.
- D : ziggouratplankkit, yeomanfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ziggourat gagne un mode differentiel avec signature locale.

### 30357 ziggouratgatekit

- Role : Ziggourats de terrasse de temple : porte d acces avec erreurs explicites et reprise a la barre pour la famille ziggourat, acteur direct du volet 304.
- D : ziggouratsealkit, yeomanfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ziggourat gagne un mode differentiel avec permissions explicites.

### 30358 ziggouratlogkit

- Role : Ziggourats de terrasse de temple : journal avec rotation et lecture rejouable pour la famille ziggourat, acteur direct du volet 304.
- D : ziggouratgatekit, yeomanfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ziggourat gagne un mode differentiel avec retention parametree.

### 30359 ziggouratpickkit

- Role : Ziggourats de terrasse de temple : echantillonneur selectif pondere pour la famille ziggourat, acteur direct du volet 304.
- D : ziggouratlogkit, yeomanfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ziggourat gagne un mode differentiel avec poids ajustables.

### 30360 ziggouratfoldkit

- Role : Ziggourats de terrasse de temple : pliage de cas identiques avec consommation pour la famille ziggourat, acteur direct du volet 304.
- D : ziggouratpickkit, yeomanfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ziggourat gagne un mode differentiel avec prises finies.

## Lot 3036 (Zinzins de manege de foire) (monolithes 30361 a 30370) —

### 30361 zinzinguardkit

- Role : Zinzins de manege de foire : sentinelle a seuils avec reprise mesuree pour la famille zinzin, acteur direct du volet 304.
- D : learningkit, yogamarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zinzin gagne un mode differentiel avec escalation encadree.

### 30362 zinzinledgerkit

- Role : Zinzins de manege de foire : etat des evenements horodate pour la famille zinzin, acteur direct du volet 304.
- D : zinzinguardkit, yogamarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zinzin gagne un mode differentiel avec export nettoye.

### 30363 zinzindrillkit

- Role : Zinzins de manege de foire : exercice complet de bout en bout avec rapport pour la famille zinzin, acteur direct du volet 304.
- D : zinzinledgerkit, yogamarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, zibeline, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille zinzin gagne un mode differentiel avec scenarios tournes.

### 30364 zinzinplankkit

- Role : Zinzins de manege de foire : cadre de resultats planifies et revus pour la famille zinzin, acteur direct du volet 304.
- D : zinzindrillkit, yogamarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zinzin gagne un mode differentiel avec jalons coches.

### 30365 zinzinsealkit

- Role : Zinzins de manege de foire : registre canonique signe pour la famille zinzin, acteur direct du volet 304.
- D : zinzinplankkit, yogamarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zinzin gagne un mode differentiel avec signature locale.

### 30366 zinzingatekit

- Role : Zinzins de manege de foire : porte d acces avec erreurs explicites et reprise a la barre pour la famille zinzin, acteur direct du volet 304.
- D : zinzinsealkit, yogamarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zinzin gagne un mode differentiel avec permissions explicites.

### 30367 zinzinlogkit

- Role : Zinzins de manege de foire : journal avec rotation et lecture rejouable pour la famille zinzin, acteur direct du volet 304.
- D : zinzingatekit, yogamarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zinzin gagne un mode differentiel avec retention parametree.

### 30368 zinzinpickkit

- Role : Zinzins de manege de foire : echantillonneur selectif pondere pour la famille zinzin, acteur direct du volet 304.
- D : zinzinlogkit, yogamarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zinzin gagne un mode differentiel avec poids ajustables.

### 30369 zinzinfoldkit

- Role : Zinzins de manege de foire : pliage de cas identiques avec consommation pour la famille zinzin, acteur direct du volet 304.
- D : zinzinpickkit, yogamarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zinzin gagne un mode differentiel avec prises finies.

### 30370 zinzinmarkkit

- Role : Zinzins de manege de foire : marqueur et recherche rapide par empreinte pour la famille zinzin, acteur direct du volet 304.
- D : zinzinfoldkit, yogamarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zinzin gagne un mode differentiel avec empreintes stables.

## Lot 3037 (Zircones de creuset de four a chalumeau) (monolithes 30371 a 30380) —

### 30371 zirconeledgerkit

- Role : Zircones de creuset de four a chalumeau : etat des evenements horodate pour la famille zircone, acteur direct du volet 304.
- D : learningkit, yogiguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zircone gagne un mode differentiel avec export nettoye.

### 30372 zirconedrillkit

- Role : Zircones de creuset de four a chalumeau : exercice complet de bout en bout avec rapport pour la famille zircone, acteur direct du volet 304.
- D : zirconeledgerkit, yogiguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, zibeline, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille zircone gagne un mode differentiel avec scenarios tournes.

### 30373 zirconeplankkit

- Role : Zircones de creuset de four a chalumeau : cadre de resultats planifies et revus pour la famille zircone, acteur direct du volet 304.
- D : zirconedrillkit, yogiguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zircone gagne un mode differentiel avec jalons coches.

### 30374 zirconesealkit

- Role : Zircones de creuset de four a chalumeau : registre canonique signe pour la famille zircone, acteur direct du volet 304.
- D : zirconeplankkit, yogiguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zircone gagne un mode differentiel avec signature locale.

### 30375 zirconegatekit

- Role : Zircones de creuset de four a chalumeau : porte d acces avec erreurs explicites et reprise a la barre pour la famille zircone, acteur direct du volet 304.
- D : zirconesealkit, yogiguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zircone gagne un mode differentiel avec permissions explicites.

### 30376 zirconelogkit

- Role : Zircones de creuset de four a chalumeau : journal avec rotation et lecture rejouable pour la famille zircone, acteur direct du volet 304.
- D : zirconegatekit, yogiguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zircone gagne un mode differentiel avec retention parametree.

### 30377 zirconepickkit

- Role : Zircones de creuset de four a chalumeau : echantillonneur selectif pondere pour la famille zircone, acteur direct du volet 304.
- D : zirconelogkit, yogiguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zircone gagne un mode differentiel avec poids ajustables.

### 30378 zirconefoldkit

- Role : Zircones de creuset de four a chalumeau : pliage de cas identiques avec consommation pour la famille zircone, acteur direct du volet 304.
- D : zirconepickkit, yogiguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zircone gagne un mode differentiel avec prises finies.

### 30379 zirconemarkkit

- Role : Zircones de creuset de four a chalumeau : marqueur et recherche rapide par empreinte pour la famille zircone, acteur direct du volet 304.
- D : zirconefoldkit, yogiguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zircone gagne un mode differentiel avec empreintes stables.

### 30380 zirconeguardkit

- Role : Zircones de creuset de four a chalumeau : sentinelle a seuils avec reprise mesuree pour la famille zircone, acteur direct du volet 304.
- D : zirconemarkkit, yogiguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zircone gagne un mode differentiel avec escalation encadree.

## Lot 3038 (Zithers de table de menestrel) (monolithes 30381 a 30390) —

### 30381 zitherdrillkit

- Role : Zithers de table de menestrel : exercice complet de bout en bout avec rapport pour la famille zither, acteur direct du volet 304.
- D : learningkit, yottaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, zibeline, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille zither gagne un mode differentiel avec scenarios tournes.

### 30382 zitherplankkit

- Role : Zithers de table de menestrel : cadre de resultats planifies et revus pour la famille zither, acteur direct du volet 304.
- D : zitherdrillkit, yottaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zither gagne un mode differentiel avec jalons coches.

### 30383 zithersealkit

- Role : Zithers de table de menestrel : registre canonique signe pour la famille zither, acteur direct du volet 304.
- D : zitherplankkit, yottaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zither gagne un mode differentiel avec signature locale.

### 30384 zithergatekit

- Role : Zithers de table de menestrel : porte d acces avec erreurs explicites et reprise a la barre pour la famille zither, acteur direct du volet 304.
- D : zithersealkit, yottaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zither gagne un mode differentiel avec permissions explicites.

### 30385 zitherlogkit

- Role : Zithers de table de menestrel : journal avec rotation et lecture rejouable pour la famille zither, acteur direct du volet 304.
- D : zithergatekit, yottaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zither gagne un mode differentiel avec retention parametree.

### 30386 zitherpickkit

- Role : Zithers de table de menestrel : echantillonneur selectif pondere pour la famille zither, acteur direct du volet 304.
- D : zitherlogkit, yottaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zither gagne un mode differentiel avec poids ajustables.

### 30387 zitherfoldkit

- Role : Zithers de table de menestrel : pliage de cas identiques avec consommation pour la famille zither, acteur direct du volet 304.
- D : zitherpickkit, yottaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zither gagne un mode differentiel avec prises finies.

### 30388 zithermarkkit

- Role : Zithers de table de menestrel : marqueur et recherche rapide par empreinte pour la famille zither, acteur direct du volet 304.
- D : zitherfoldkit, yottaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zither gagne un mode differentiel avec empreintes stables.

### 30389 zitherguardkit

- Role : Zithers de table de menestrel : sentinelle a seuils avec reprise mesuree pour la famille zither, acteur direct du volet 304.
- D : zithermarkkit, yottaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zither gagne un mode differentiel avec escalation encadree.

### 30390 zitherledgerkit

- Role : Zithers de table de menestrel : etat des evenements horodate pour la famille zither, acteur direct du volet 304.
- D : zitherguardkit, yottaledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zither gagne un mode differentiel avec export nettoye.

## Lot 3039 (Zombis de veillee de tambour) (monolithes 30391 a 30400) —

### 30391 zombiplankkit

- Role : Zombis de veillee de tambour : cadre de resultats planifies et revus pour la famille zombi, acteur direct du volet 304.
- D : learningkit, ypsilondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zombi gagne un mode differentiel avec jalons coches.

### 30392 zombisealkit

- Role : Zombis de veillee de tambour : registre canonique signe pour la famille zombi, acteur direct du volet 304.
- D : zombiplankkit, ypsilondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zombi gagne un mode differentiel avec signature locale.

### 30393 zombigatekit

- Role : Zombis de veillee de tambour : porte d acces avec erreurs explicites et reprise a la barre pour la famille zombi, acteur direct du volet 304.
- D : zombisealkit, ypsilondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zombi gagne un mode differentiel avec permissions explicites.

### 30394 zombilogkit

- Role : Zombis de veillee de tambour : journal avec rotation et lecture rejouable pour la famille zombi, acteur direct du volet 304.
- D : zombigatekit, ypsilondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zombi gagne un mode differentiel avec retention parametree.

### 30395 zombipickkit

- Role : Zombis de veillee de tambour : echantillonneur selectif pondere pour la famille zombi, acteur direct du volet 304.
- D : zombilogkit, ypsilondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zombi gagne un mode differentiel avec poids ajustables.

### 30396 zombifoldkit

- Role : Zombis de veillee de tambour : pliage de cas identiques avec consommation pour la famille zombi, acteur direct du volet 304.
- D : zombipickkit, ypsilondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zombi gagne un mode differentiel avec prises finies.

### 30397 zombimarkkit

- Role : Zombis de veillee de tambour : marqueur et recherche rapide par empreinte pour la famille zombi, acteur direct du volet 304.
- D : zombifoldkit, ypsilondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zombi gagne un mode differentiel avec empreintes stables.

### 30398 zombiguardkit

- Role : Zombis de veillee de tambour : sentinelle a seuils avec reprise mesuree pour la famille zombi, acteur direct du volet 304.
- D : zombimarkkit, ypsilondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zombi gagne un mode differentiel avec escalation encadree.

### 30399 zombiledgerkit

- Role : Zombis de veillee de tambour : etat des evenements horodate pour la famille zombi, acteur direct du volet 304.
- D : zombiguardkit, ypsilondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, zibeline, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille zombi gagne un mode differentiel avec export nettoye.

### 30400 zombidrillkit

- Role : Zombis de veillee de tambour : exercice complet de bout en bout avec rapport pour la famille zombi, acteur direct du volet 304.
- D : zombiledgerkit, ypsilondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, zibeline, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille zombi gagne un mode differentiel avec scenarios tournes.  
Fin du volet 304 (30301 a 30400).
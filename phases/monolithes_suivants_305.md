# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 305 (30401 a 30500)

Volet 305 : 100 monolithes numerotes de 30401 a 30500, dependances et noms verifies mecaniquement contre les volets 1 a 304 (volets 1 a 304), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 304, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 30500.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 304 issus des canvases livres, ranges de 3040 a 3050 avec rappel des volets 1 a 304 et des precints dump.  

## Createur de familles de themes (prefixe|theme) —

aboyer|Aboyers de atelier de quartier  
accolie|Accolies de garde de phare  
acetate|Acetates de voute de crypte  
achille|Achilles de cartable d ecole  
acolyte|Acolytes de bastingage de navire  
acoria|Acorias de chariot de mine  
acreage|Acreages de dome de observatoire  
actinium|Actiniums de ecluse de canal  
adagio|Adagios de four a chaux  
adjudant|Adjudants de grotte de cristal  

## Lot 3040 (Aboyers de atelier de quartier) (monolithes 30401 a 30410) —

### 30401 aboyersealkit

- Role : Aboyers de atelier de quartier : registre canonique signe pour la famille aboyer, acteur direct du volet 305.
- D : learningkit, zarzuelaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aboyer gagne un mode differentiel avec signature locale.

### 30402 aboyergatekit

- Role : Aboyers de atelier de quartier : porte d acces avec erreurs explicites et reprise a la barre pour la famille aboyer, acteur direct du volet 305.
- D : aboyersealkit, zarzuelaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aboyer gagne un mode differentiel avec permissions explicites.

### 30403 aboyerlogkit

- Role : Aboyers de atelier de quartier : journal avec rotation et lecture rejouable pour la famille aboyer, acteur direct du volet 305.
- D : aboyergatekit, zarzuelaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aboyer gagne un mode differentiel avec retention parametree.

### 30404 aboyerpickkit

- Role : Aboyers de atelier de quartier : echantillonneur selectif pondere pour la famille aboyer, acteur direct du volet 305.
- D : aboyerlogkit, zarzuelaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aboyer gagne un mode differentiel avec poids ajustables.

### 30405 aboyerfoldkit

- Role : Aboyers de atelier de quartier : pliage de cas identiques avec consommation pour la famille aboyer, acteur direct du volet 305.
- D : aboyerpickkit, zarzuelaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aboyer gagne un mode differentiel avec prises finies.

### 30406 aboyermarkkit

- Role : Aboyers de atelier de quartier : marqueur et recherche rapide par empreinte pour la famille aboyer, acteur direct du volet 305.
- D : aboyerfoldkit, zarzuelaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aboyer gagne un mode differentiel avec empreintes stables.

### 30407 aboyerguardkit

- Role : Aboyers de atelier de quartier : sentinelle a seuils avec reprise mesuree pour la famille aboyer, acteur direct du volet 305.
- D : aboyermarkkit, zarzuelaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aboyer gagne un mode differentiel avec escalation encadree.

### 30408 aboyerledgerkit

- Role : Aboyers de atelier de quartier : etat des evenements horodate pour la famille aboyer, acteur direct du volet 305.
- D : aboyerguardkit, zarzuelaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aboyer gagne un mode differentiel avec export nettoye.

### 30409 aboyerdrillkit

- Role : Aboyers de atelier de quartier : exercice complet de bout en bout avec rapport pour la famille aboyer, acteur direct du volet 305.
- D : aboyerledgerkit, zarzuelaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, acolyte, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille aboyer gagne un mode differentiel avec scenarios tournes.

### 30410 aboyerplankkit

- Role : Aboyers de atelier de quartier : cadre de resultats planifies et revus pour la famille aboyer, acteur direct du volet 305.
- D : aboyerdrillkit, zarzuelaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aboyer gagne un mode differentiel avec jalons coches.

## Lot 3041 (Accolies de garde de phare) (monolithes 30411 a 30420) —

### 30411 accoliegatekit

- Role : Accolies de garde de phare : porte d acces avec erreurs explicites et reprise a la barre pour la famille accolie, acteur direct du volet 305.
- D : learningkit, zazousealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille accolie gagne un mode differentiel avec permissions explicites.

### 30412 accolielogkit

- Role : Accolies de garde de phare : journal avec rotation et lecture rejouable pour la famille accolie, acteur direct du volet 305.
- D : accoliegatekit, zazousealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille accolie gagne un mode differentiel avec retention parametree.

### 30413 accoliepickkit

- Role : Accolies de garde de phare : echantillonneur selectif pondere pour la famille accolie, acteur direct du volet 305.
- D : accolielogkit, zazousealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille accolie gagne un mode differentiel avec poids ajustables.

### 30414 accoliefoldkit

- Role : Accolies de garde de phare : pliage de cas identiques avec consommation pour la famille accolie, acteur direct du volet 305.
- D : accoliepickkit, zazousealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille accolie gagne un mode differentiel avec prises finies.

### 30415 accoliemarkkit

- Role : Accolies de garde de phare : marqueur et recherche rapide par empreinte pour la famille accolie, acteur direct du volet 305.
- D : accoliefoldkit, zazousealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille accolie gagne un mode differentiel avec empreintes stables.

### 30416 accolieguardkit

- Role : Accolies de garde de phare : sentinelle a seuils avec reprise mesuree pour la famille accolie, acteur direct du volet 305.
- D : accoliemarkkit, zazousealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille accolie gagne un mode differentiel avec escalation encadree.

### 30417 accolieledgerkit

- Role : Accolies de garde de phare : etat des evenements horodate pour la famille accolie, acteur direct du volet 305.
- D : accolieguardkit, zazousealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille accolie gagne un mode differentiel avec export nettoye.

### 30418 accoliedrillkit

- Role : Accolies de garde de phare : exercice complet de bout en bout avec rapport pour la famille accolie, acteur direct du volet 305.
- D : accolieledgerkit, zazousealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, acolyte, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille accolie gagne un mode differentiel avec scenarios tournes.

### 30419 accolieplankkit

- Role : Accolies de garde de phare : cadre de resultats planifies et revus pour la famille accolie, acteur direct du volet 305.
- D : accoliedrillkit, zazousealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille accolie gagne un mode differentiel avec jalons coches.

### 30420 accoliesealkit

- Role : Accolies de garde de phare : registre canonique signe pour la famille accolie, acteur direct du volet 305.
- D : accolieplankkit, zazousealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille accolie gagne un mode differentiel avec signature locale.

## Lot 3042 (Acetates de voute de crypte) (monolithes 30421 a 30430) —

### 30421 acetatelogkit

- Role : Acetates de voute de crypte : journal avec rotation et lecture rejouable pour la famille acetate, acteur direct du volet 305.
- D : learningkit, zelligegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acetate gagne un mode differentiel avec retention parametree.

### 30422 acetatepickkit

- Role : Acetates de voute de crypte : echantillonneur selectif pondere pour la famille acetate, acteur direct du volet 305.
- D : acetatelogkit, zelligegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acetate gagne un mode differentiel avec poids ajustables.

### 30423 acetatefoldkit

- Role : Acetates de voute de crypte : pliage de cas identiques avec consommation pour la famille acetate, acteur direct du volet 305.
- D : acetatepickkit, zelligegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acetate gagne un mode differentiel avec prises finies.

### 30424 acetatemarkkit

- Role : Acetates de voute de crypte : marqueur et recherche rapide par empreinte pour la famille acetate, acteur direct du volet 305.
- D : acetatefoldkit, zelligegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acetate gagne un mode differentiel avec empreintes stables.

### 30425 acetateguardkit

- Role : Acetates de voute de crypte : sentinelle a seuils avec reprise mesuree pour la famille acetate, acteur direct du volet 305.
- D : acetatemarkkit, zelligegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acetate gagne un mode differentiel avec escalation encadree.

### 30426 acetateledgerkit

- Role : Acetates de voute de crypte : etat des evenements horodate pour la famille acetate, acteur direct du volet 305.
- D : acetateguardkit, zelligegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acetate gagne un mode differentiel avec export nettoye.

### 30427 acetatedrillkit

- Role : Acetates de voute de crypte : exercice complet de bout en bout avec rapport pour la famille acetate, acteur direct du volet 305.
- D : acetateledgerkit, zelligegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, acolyte, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille acetate gagne un mode differentiel avec scenarios tournes.

### 30428 acetateplankkit

- Role : Acetates de voute de crypte : cadre de resultats planifies et revus pour la famille acetate, acteur direct du volet 305.
- D : acetatedrillkit, zelligegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acetate gagne un mode differentiel avec jalons coches.

### 30429 acetatesealkit

- Role : Acetates de voute de crypte : registre canonique signe pour la famille acetate, acteur direct du volet 305.
- D : acetateplankkit, zelligegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acetate gagne un mode differentiel avec signature locale.

### 30430 acetategatekit

- Role : Acetates de voute de crypte : porte d acces avec erreurs explicites et reprise a la barre pour la famille acetate, acteur direct du volet 305.
- D : acetatesealkit, zelligegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acetate gagne un mode differentiel avec permissions explicites.

## Lot 3043 (Achilles de cartable d ecole) (monolithes 30431 a 30440) —

### 30431 achillepickkit

- Role : Achilles de cartable d ecole : echantillonneur selectif pondere pour la famille achille, acteur direct du volet 305.
- D : learningkit, zeppelinlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille achille gagne un mode differentiel avec poids ajustables.

### 30432 achillefoldkit

- Role : Achilles de cartable d ecole : pliage de cas identiques avec consommation pour la famille achille, acteur direct du volet 305.
- D : achillepickkit, zeppelinlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille achille gagne un mode differentiel avec prises finies.

### 30433 achillemarkkit

- Role : Achilles de cartable d ecole : marqueur et recherche rapide par empreinte pour la famille achille, acteur direct du volet 305.
- D : achillefoldkit, zeppelinlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille achille gagne un mode differentiel avec empreintes stables.

### 30434 achilleguardkit

- Role : Achilles de cartable d ecole : sentinelle a seuils avec reprise mesuree pour la famille achille, acteur direct du volet 305.
- D : achillemarkkit, zeppelinlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille achille gagne un mode differentiel avec escalation encadree.

### 30435 achilleledgerkit

- Role : Achilles de cartable d ecole : etat des evenements horodate pour la famille achille, acteur direct du volet 305.
- D : achilleguardkit, zeppelinlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille achille gagne un mode differentiel avec export nettoye.

### 30436 achilledrillkit

- Role : Achilles de cartable d ecole : exercice complet de bout en bout avec rapport pour la famille achille, acteur direct du volet 305.
- D : achilleledgerkit, zeppelinlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, acolyte, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille achille gagne un mode differentiel avec scenarios tournes.

### 30437 achilleplankkit

- Role : Achilles de cartable d ecole : cadre de resultats planifies et revus pour la famille achille, acteur direct du volet 305.
- D : achilledrillkit, zeppelinlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille achille gagne un mode differentiel avec jalons coches.

### 30438 achillesealkit

- Role : Achilles de cartable d ecole : registre canonique signe pour la famille achille, acteur direct du volet 305.
- D : achilleplankkit, zeppelinlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille achille gagne un mode differentiel avec signature locale.

### 30439 achillegatekit

- Role : Achilles de cartable d ecole : porte d acces avec erreurs explicites et reprise a la barre pour la famille achille, acteur direct du volet 305.
- D : achillesealkit, zeppelinlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille achille gagne un mode differentiel avec permissions explicites.

### 30440 achillelogkit

- Role : Achilles de cartable d ecole : journal avec rotation et lecture rejouable pour la famille achille, acteur direct du volet 305.
- D : achillegatekit, zeppelinlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille achille gagne un mode differentiel avec retention parametree.

## Lot 3044 (Acolytes de bastingage de navire) (monolithes 30441 a 30450) —

### 30441 acolytefoldkit

- Role : Acolytes de bastingage de navire : pliage de cas identiques avec consommation pour la famille acolyte, acteur direct du volet 305.
- D : learningkit, zibelinepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acolyte gagne un mode differentiel avec prises finies.

### 30442 acolytemarkkit

- Role : Acolytes de bastingage de navire : marqueur et recherche rapide par empreinte pour la famille acolyte, acteur direct du volet 305.
- D : acolytefoldkit, zibelinepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acolyte gagne un mode differentiel avec empreintes stables.

### 30443 acolyteguardkit

- Role : Acolytes de bastingage de navire : sentinelle a seuils avec reprise mesuree pour la famille acolyte, acteur direct du volet 305.
- D : acolytemarkkit, zibelinepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acolyte gagne un mode differentiel avec escalation encadree.

### 30444 acolyteledgerkit

- Role : Acolytes de bastingage de navire : etat des evenements horodate pour la famille acolyte, acteur direct du volet 305.
- D : acolyteguardkit, zibelinepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acolyte gagne un mode differentiel avec export nettoye.

### 30445 acolytedrillkit

- Role : Acolytes de bastingage de navire : exercice complet de bout en bout avec rapport pour la famille acolyte, acteur direct du volet 305.
- D : acolyteledgerkit, zibelinepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, acolyte, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille acolyte gagne un mode differentiel avec scenarios tournes.

### 30446 acolyteplankkit

- Role : Acolytes de bastingage de navire : cadre de resultats planifies et revus pour la famille acolyte, acteur direct du volet 305.
- D : acolytedrillkit, zibelinepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acolyte gagne un mode differentiel avec jalons coches.

### 30447 acolytesealkit

- Role : Acolytes de bastingage de navire : registre canonique signe pour la famille acolyte, acteur direct du volet 305.
- D : acolyteplankkit, zibelinepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acolyte gagne un mode differentiel avec signature locale.

### 30448 acolytegatekit

- Role : Acolytes de bastingage de navire : porte d acces avec erreurs explicites et reprise a la barre pour la famille acolyte, acteur direct du volet 305.
- D : acolytesealkit, zibelinepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acolyte gagne un mode differentiel avec permissions explicites.

### 30449 acolytelogkit

- Role : Acolytes de bastingage de navire : journal avec rotation et lecture rejouable pour la famille acolyte, acteur direct du volet 305.
- D : acolytegatekit, zibelinepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acolyte gagne un mode differentiel avec retention parametree.

### 30450 acolytepickkit

- Role : Acolytes de bastingage de navire : echantillonneur selectif pondere pour la famille acolyte, acteur direct du volet 305.
- D : acolytelogkit, zibelinepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acolyte gagne un mode differentiel avec poids ajustables.

## Lot 3045 (Acorias de chariot de mine) (monolithes 30451 a 30460) —

### 30451 acoriamarkkit

- Role : Acorias de chariot de mine : marqueur et recherche rapide par empreinte pour la famille acoria, acteur direct du volet 305.
- D : learningkit, ziggouratfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acoria gagne un mode differentiel avec empreintes stables.

### 30452 acoriaguardkit

- Role : Acorias de chariot de mine : sentinelle a seuils avec reprise mesuree pour la famille acoria, acteur direct du volet 305.
- D : acoriamarkkit, ziggouratfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acoria gagne un mode differentiel avec escalation encadree.

### 30453 acorialedgerkit

- Role : Acorias de chariot de mine : etat des evenements horodate pour la famille acoria, acteur direct du volet 305.
- D : acoriaguardkit, ziggouratfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acoria gagne un mode differentiel avec export nettoye.

### 30454 acoriadrillkit

- Role : Acorias de chariot de mine : exercice complet de bout en bout avec rapport pour la famille acoria, acteur direct du volet 305.
- D : acorialedgerkit, ziggouratfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, acolyte, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille acoria gagne un mode differentiel avec scenarios tournes.

### 30455 acoriaplankkit

- Role : Acorias de chariot de mine : cadre de resultats planifies et revus pour la famille acoria, acteur direct du volet 305.
- D : acoriadrillkit, ziggouratfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acoria gagne un mode differentiel avec jalons coches.

### 30456 acoriasealkit

- Role : Acorias de chariot de mine : registre canonique signe pour la famille acoria, acteur direct du volet 305.
- D : acoriaplankkit, ziggouratfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acoria gagne un mode differentiel avec signature locale.

### 30457 acoriagatekit

- Role : Acorias de chariot de mine : porte d acces avec erreurs explicites et reprise a la barre pour la famille acoria, acteur direct du volet 305.
- D : acoriasealkit, ziggouratfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acoria gagne un mode differentiel avec permissions explicites.

### 30458 acorialogkit

- Role : Acorias de chariot de mine : journal avec rotation et lecture rejouable pour la famille acoria, acteur direct du volet 305.
- D : acoriagatekit, ziggouratfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acoria gagne un mode differentiel avec retention parametree.

### 30459 acoriapickkit

- Role : Acorias de chariot de mine : echantillonneur selectif pondere pour la famille acoria, acteur direct du volet 305.
- D : acorialogkit, ziggouratfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acoria gagne un mode differentiel avec poids ajustables.

### 30460 acoriafoldkit

- Role : Acorias de chariot de mine : pliage de cas identiques avec consommation pour la famille acoria, acteur direct du volet 305.
- D : acoriapickkit, ziggouratfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acoria gagne un mode differentiel avec prises finies.

## Lot 3046 (Acreages de dome de observatoire) (monolithes 30461 a 30470) —

### 30461 acreageguardkit

- Role : Acreages de dome de observatoire : sentinelle a seuils avec reprise mesuree pour la famille acreage, acteur direct du volet 305.
- D : learningkit, zinzinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acreage gagne un mode differentiel avec escalation encadree.

### 30462 acreageledgerkit

- Role : Acreages de dome de observatoire : etat des evenements horodate pour la famille acreage, acteur direct du volet 305.
- D : acreageguardkit, zinzinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acreage gagne un mode differentiel avec export nettoye.

### 30463 acreagedrillkit

- Role : Acreages de dome de observatoire : exercice complet de bout en bout avec rapport pour la famille acreage, acteur direct du volet 305.
- D : acreageledgerkit, zinzinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, acolyte, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille acreage gagne un mode differentiel avec scenarios tournes.

### 30464 acreageplankkit

- Role : Acreages de dome de observatoire : cadre de resultats planifies et revus pour la famille acreage, acteur direct du volet 305.
- D : acreagedrillkit, zinzinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acreage gagne un mode differentiel avec jalons coches.

### 30465 acreagesealkit

- Role : Acreages de dome de observatoire : registre canonique signe pour la famille acreage, acteur direct du volet 305.
- D : acreageplankkit, zinzinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acreage gagne un mode differentiel avec signature locale.

### 30466 acreagegatekit

- Role : Acreages de dome de observatoire : porte d acces avec erreurs explicites et reprise a la barre pour la famille acreage, acteur direct du volet 305.
- D : acreagesealkit, zinzinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acreage gagne un mode differentiel avec permissions explicites.

### 30467 acreagelogkit

- Role : Acreages de dome de observatoire : journal avec rotation et lecture rejouable pour la famille acreage, acteur direct du volet 305.
- D : acreagegatekit, zinzinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acreage gagne un mode differentiel avec retention parametree.

### 30468 acreagepickkit

- Role : Acreages de dome de observatoire : echantillonneur selectif pondere pour la famille acreage, acteur direct du volet 305.
- D : acreagelogkit, zinzinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acreage gagne un mode differentiel avec poids ajustables.

### 30469 acreagefoldkit

- Role : Acreages de dome de observatoire : pliage de cas identiques avec consommation pour la famille acreage, acteur direct du volet 305.
- D : acreagepickkit, zinzinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acreage gagne un mode differentiel avec prises finies.

### 30470 acreagemarkkit

- Role : Acreages de dome de observatoire : marqueur et recherche rapide par empreinte pour la famille acreage, acteur direct du volet 305.
- D : acreagefoldkit, zinzinmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille acreage gagne un mode differentiel avec empreintes stables.

## Lot 3047 (Actiniums de ecluse de canal) (monolithes 30471 a 30480) —

### 30471 actiniumledgerkit

- Role : Actiniums de ecluse de canal : etat des evenements horodate pour la famille actinium, acteur direct du volet 305.
- D : learningkit, zirconeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille actinium gagne un mode differentiel avec export nettoye.

### 30472 actiniumdrillkit

- Role : Actiniums de ecluse de canal : exercice complet de bout en bout avec rapport pour la famille actinium, acteur direct du volet 305.
- D : actiniumledgerkit, zirconeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, acolyte, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille actinium gagne un mode differentiel avec scenarios tournes.

### 30473 actiniumplankkit

- Role : Actiniums de ecluse de canal : cadre de resultats planifies et revus pour la famille actinium, acteur direct du volet 305.
- D : actiniumdrillkit, zirconeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille actinium gagne un mode differentiel avec jalons coches.

### 30474 actiniumsealkit

- Role : Actiniums de ecluse de canal : registre canonique signe pour la famille actinium, acteur direct du volet 305.
- D : actiniumplankkit, zirconeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille actinium gagne un mode differentiel avec signature locale.

### 30475 actiniumgatekit

- Role : Actiniums de ecluse de canal : porte d acces avec erreurs explicites et reprise a la barre pour la famille actinium, acteur direct du volet 305.
- D : actiniumsealkit, zirconeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille actinium gagne un mode differentiel avec permissions explicites.

### 30476 actiniumlogkit

- Role : Actiniums de ecluse de canal : journal avec rotation et lecture rejouable pour la famille actinium, acteur direct du volet 305.
- D : actiniumgatekit, zirconeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille actinium gagne un mode differentiel avec retention parametree.

### 30477 actiniumpickkit

- Role : Actiniums de ecluse de canal : echantillonneur selectif pondere pour la famille actinium, acteur direct du volet 305.
- D : actiniumlogkit, zirconeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille actinium gagne un mode differentiel avec poids ajustables.

### 30478 actiniumfoldkit

- Role : Actiniums de ecluse de canal : pliage de cas identiques avec consommation pour la famille actinium, acteur direct du volet 305.
- D : actiniumpickkit, zirconeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille actinium gagne un mode differentiel avec prises finies.

### 30479 actiniummarkkit

- Role : Actiniums de ecluse de canal : marqueur et recherche rapide par empreinte pour la famille actinium, acteur direct du volet 305.
- D : actiniumfoldkit, zirconeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille actinium gagne un mode differentiel avec empreintes stables.

### 30480 actiniumguardkit

- Role : Actiniums de ecluse de canal : sentinelle a seuils avec reprise mesuree pour la famille actinium, acteur direct du volet 305.
- D : actiniummarkkit, zirconeguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille actinium gagne un mode differentiel avec escalation encadree.

## Lot 3048 (Adagios de four a chaux) (monolithes 30481 a 30490) —

### 30481 adagiodrillkit

- Role : Adagios de four a chaux : exercice complet de bout en bout avec rapport pour la famille adagio, acteur direct du volet 305.
- D : learningkit, zitherledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, acolyte, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille adagio gagne un mode differentiel avec scenarios tournes.

### 30482 adagioplankkit

- Role : Adagios de four a chaux : cadre de resultats planifies et revus pour la famille adagio, acteur direct du volet 305.
- D : adagiodrillkit, zitherledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adagio gagne un mode differentiel avec jalons coches.

### 30483 adagiosealkit

- Role : Adagios de four a chaux : registre canonique signe pour la famille adagio, acteur direct du volet 305.
- D : adagioplankkit, zitherledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adagio gagne un mode differentiel avec signature locale.

### 30484 adagiogatekit

- Role : Adagios de four a chaux : porte d acces avec erreurs explicites et reprise a la barre pour la famille adagio, acteur direct du volet 305.
- D : adagiosealkit, zitherledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adagio gagne un mode differentiel avec permissions explicites.

### 30485 adagiologkit

- Role : Adagios de four a chaux : journal avec rotation et lecture rejouable pour la famille adagio, acteur direct du volet 305.
- D : adagiogatekit, zitherledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adagio gagne un mode differentiel avec retention parametree.

### 30486 adagiopickkit

- Role : Adagios de four a chaux : echantillonneur selectif pondere pour la famille adagio, acteur direct du volet 305.
- D : adagiologkit, zitherledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adagio gagne un mode differentiel avec poids ajustables.

### 30487 adagiofoldkit

- Role : Adagios de four a chaux : pliage de cas identiques avec consommation pour la famille adagio, acteur direct du volet 305.
- D : adagiopickkit, zitherledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adagio gagne un mode differentiel avec prises finies.

### 30488 adagiomarkkit

- Role : Adagios de four a chaux : marqueur et recherche rapide par empreinte pour la famille adagio, acteur direct du volet 305.
- D : adagiofoldkit, zitherledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adagio gagne un mode differentiel avec empreintes stables.

### 30489 adagioguardkit

- Role : Adagios de four a chaux : sentinelle a seuils avec reprise mesuree pour la famille adagio, acteur direct du volet 305.
- D : adagiomarkkit, zitherledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adagio gagne un mode differentiel avec escalation encadree.

### 30490 adagioledgerkit

- Role : Adagios de four a chaux : etat des evenements horodate pour la famille adagio, acteur direct du volet 305.
- D : adagioguardkit, zitherledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adagio gagne un mode differentiel avec export nettoye.

## Lot 3049 (Adjudants de grotte de cristal) (monolithes 30491 a 30500) —

### 30491 adjudantplankkit

- Role : Adjudants de grotte de cristal : cadre de resultats planifies et revus pour la famille adjudant, acteur direct du volet 305.
- D : learningkit, zombidrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adjudant gagne un mode differentiel avec jalons coches.

### 30492 adjudantsealkit

- Role : Adjudants de grotte de cristal : registre canonique signe pour la famille adjudant, acteur direct du volet 305.
- D : adjudantplankkit, zombidrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adjudant gagne un mode differentiel avec signature locale.

### 30493 adjudantgatekit

- Role : Adjudants de grotte de cristal : porte d acces avec erreurs explicites et reprise a la barre pour la famille adjudant, acteur direct du volet 305.
- D : adjudantsealkit, zombidrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adjudant gagne un mode differentiel avec permissions explicites.

### 30494 adjudantlogkit

- Role : Adjudants de grotte de cristal : journal avec rotation et lecture rejouable pour la famille adjudant, acteur direct du volet 305.
- D : adjudantgatekit, zombidrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adjudant gagne un mode differentiel avec retention parametree.

### 30495 adjudantpickkit

- Role : Adjudants de grotte de cristal : echantillonneur selectif pondere pour la famille adjudant, acteur direct du volet 305.
- D : adjudantlogkit, zombidrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adjudant gagne un mode differentiel avec poids ajustables.

### 30496 adjudantfoldkit

- Role : Adjudants de grotte de cristal : pliage de cas identiques avec consommation pour la famille adjudant, acteur direct du volet 305.
- D : adjudantpickkit, zombidrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adjudant gagne un mode differentiel avec prises finies.

### 30497 adjudantmarkkit

- Role : Adjudants de grotte de cristal : marqueur et recherche rapide par empreinte pour la famille adjudant, acteur direct du volet 305.
- D : adjudantfoldkit, zombidrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adjudant gagne un mode differentiel avec empreintes stables.

### 30498 adjudantguardkit

- Role : Adjudants de grotte de cristal : sentinelle a seuils avec reprise mesuree pour la famille adjudant, acteur direct du volet 305.
- D : adjudantmarkkit, zombidrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adjudant gagne un mode differentiel avec escalation encadree.

### 30499 adjudantledgerkit

- Role : Adjudants de grotte de cristal : etat des evenements horodate pour la famille adjudant, acteur direct du volet 305.
- D : adjudantguardkit, zombidrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, acolyte, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adjudant gagne un mode differentiel avec export nettoye.

### 30500 adjudantdrillkit

- Role : Adjudants de grotte de cristal : exercice complet de bout en bout avec rapport pour la famille adjudant, acteur direct du volet 305.
- D : adjudantledgerkit, zombidrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, acolyte, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille adjudant gagne un mode differentiel avec scenarios tournes.  
Fin du volet 305 (30401 a 30500).

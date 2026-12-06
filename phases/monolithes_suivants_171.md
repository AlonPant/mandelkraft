# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 171 (17001 a 17100)

Volet 171 : 100 monolithes numerotes de 17001 a 17100, dependances et noms verifies mecaniquement contre les volets 1 a 170 (volets 1 a 170), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 170, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 17100.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 170 issus des canvases livres, ranges de 1701 a 1710 avec rappel des volets 1 a 170 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

choucas|Choucas de cloches  
ciment|Ciments de concasseur  
cimier|Cimiers de heaume  
circuit|Circuits de commutateur  
citrouille|Citrouilles de compotier  
cloison|Cloisons de colombage  
coqueret|Coquerets de papillon  
corde|Cordes de cabestan  
corolle|Corolles de nectar  
corral|Corrals de cactus

## Lot 1701 (Choucas de cloches) (monolithes 17001 a 17010) —

### 17001 choucassealkit

- Role : Choucas de cloches : registre canonique signe pour la famille choucas, acteur direct du volet 171.
- D : learningkit, cassonadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille choucas gagne un mode differentiel avec signature locale.

### 17002 choucasgatekit

- Role : Choucas de cloches : porte d acces avec erreurs explicites et reprise a la barre pour la famille choucas, acteur direct du volet 171.
- D : choucassealkit, cassonadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille choucas gagne un mode differentiel avec permissions explicites.

### 17003 choucaslogkit

- Role : Choucas de cloches : journal avec rotation et lecture rejouable pour la famille choucas, acteur direct du volet 171.
- D : choucasgatekit, cassonadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille choucas gagne un mode differentiel avec retention parametree.

### 17004 choucaspickkit

- Role : Choucas de cloches : echantillonneur selectif pondere pour la famille choucas, acteur direct du volet 171.
- D : choucaslogkit, cassonadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille choucas gagne un mode differentiel avec poids ajustables.

### 17005 choucasfoldkit

- Role : Choucas de cloches : pliage de cas identiques avec consommation pour la famille choucas, acteur direct du volet 171.
- D : choucaspickkit, cassonadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille choucas gagne un mode differentiel avec prises finies.

### 17006 choucasmarkkit

- Role : Choucas de cloches : marqueur et recherche rapide par empreinte pour la famille choucas, acteur direct du volet 171.
- D : choucasfoldkit, cassonadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille choucas gagne un mode differentiel avec empreintes stables.

### 17007 choucasguardkit

- Role : Choucas de cloches : sentinelle a seuils avec reprise mesuree pour la famille choucas, acteur direct du volet 171.
- D : choucasmarkkit, cassonadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille choucas gagne un mode differentiel avec escalation encadree.

### 17008 choucasledgerkit

- Role : Choucas de cloches : etat des evenements horodate pour la famille choucas, acteur direct du volet 171.
- D : choucasguardkit, cassonadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille choucas gagne un mode differentiel avec export nettoye.

### 17009 choucasdrillkit

- Role : Choucas de cloches : exercice complet de bout en bout avec rapport pour la famille choucas, acteur direct du volet 171.
- D : choucasledgerkit, cassonadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille choucas gagne un mode differentiel avec scenarios tournes.

### 17010 choucasplankkit

- Role : Choucas de cloches : cadre de resultats planifies et revus pour la famille choucas, acteur direct du volet 171.
- D : choucasdrillkit, cassonadeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille choucas gagne un mode differentiel avec jalons coches.

## Lot 1702 (Ciments de concasseur) (monolithes 17011 a 17020) —

### 17011 cimentgatekit

- Role : Ciments de concasseur : porte d acces avec erreurs explicites et reprise a la barre pour la famille ciment, acteur direct du volet 171.
- D : learningkit, castorsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ciment gagne un mode differentiel avec permissions explicites.

### 17012 cimentlogkit

- Role : Ciments de concasseur : journal avec rotation et lecture rejouable pour la famille ciment, acteur direct du volet 171.
- D : cimentgatekit, castorsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ciment gagne un mode differentiel avec retention parametree.

### 17013 cimentpickkit

- Role : Ciments de concasseur : echantillonneur selectif pondere pour la famille ciment, acteur direct du volet 171.
- D : cimentlogkit, castorsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ciment gagne un mode differentiel avec poids ajustables.

### 17014 cimentfoldkit

- Role : Ciments de concasseur : pliage de cas identiques avec consommation pour la famille ciment, acteur direct du volet 171.
- D : cimentpickkit, castorsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ciment gagne un mode differentiel avec prises finies.

### 17015 cimentmarkkit

- Role : Ciments de concasseur : marqueur et recherche rapide par empreinte pour la famille ciment, acteur direct du volet 171.
- D : cimentfoldkit, castorsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ciment gagne un mode differentiel avec empreintes stables.

### 17016 cimentguardkit

- Role : Ciments de concasseur : sentinelle a seuils avec reprise mesuree pour la famille ciment, acteur direct du volet 171.
- D : cimentmarkkit, castorsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ciment gagne un mode differentiel avec escalation encadree.

### 17017 cimentledgerkit

- Role : Ciments de concasseur : etat des evenements horodate pour la famille ciment, acteur direct du volet 171.
- D : cimentguardkit, castorsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ciment gagne un mode differentiel avec export nettoye.

### 17018 cimentdrillkit

- Role : Ciments de concasseur : exercice complet de bout en bout avec rapport pour la famille ciment, acteur direct du volet 171.
- D : cimentledgerkit, castorsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille ciment gagne un mode differentiel avec scenarios tournes.

### 17019 cimentplankkit

- Role : Ciments de concasseur : cadre de resultats planifies et revus pour la famille ciment, acteur direct du volet 171.
- D : cimentdrillkit, castorsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ciment gagne un mode differentiel avec jalons coches.

### 17020 cimentsealkit

- Role : Ciments de concasseur : registre canonique signe pour la famille ciment, acteur direct du volet 171.
- D : cimentplankkit, castorsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ciment gagne un mode differentiel avec signature locale.

## Lot 1703 (Cimiers de heaume) (monolithes 17021 a 17030) —

### 17021 cimierlogkit

- Role : Cimiers de heaume : journal avec rotation et lecture rejouable pour la famille cimier, acteur direct du volet 171.
- D : learningkit, caurigatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cimier gagne un mode differentiel avec retention parametree.

### 17022 cimierpickkit

- Role : Cimiers de heaume : echantillonneur selectif pondere pour la famille cimier, acteur direct du volet 171.
- D : cimierlogkit, caurigatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cimier gagne un mode differentiel avec poids ajustables.

### 17023 cimierfoldkit

- Role : Cimiers de heaume : pliage de cas identiques avec consommation pour la famille cimier, acteur direct du volet 171.
- D : cimierpickkit, caurigatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cimier gagne un mode differentiel avec prises finies.

### 17024 cimiermarkkit

- Role : Cimiers de heaume : marqueur et recherche rapide par empreinte pour la famille cimier, acteur direct du volet 171.
- D : cimierfoldkit, caurigatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cimier gagne un mode differentiel avec empreintes stables.

### 17025 cimierguardkit

- Role : Cimiers de heaume : sentinelle a seuils avec reprise mesuree pour la famille cimier, acteur direct du volet 171.
- D : cimiermarkkit, caurigatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cimier gagne un mode differentiel avec escalation encadree.

### 17026 cimierledgerkit

- Role : Cimiers de heaume : etat des evenements horodate pour la famille cimier, acteur direct du volet 171.
- D : cimierguardkit, caurigatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cimier gagne un mode differentiel avec export nettoye.

### 17027 cimierdrillkit

- Role : Cimiers de heaume : exercice complet de bout en bout avec rapport pour la famille cimier, acteur direct du volet 171.
- D : cimierledgerkit, caurigatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille cimier gagne un mode differentiel avec scenarios tournes.

### 17028 cimierplankkit

- Role : Cimiers de heaume : cadre de resultats planifies et revus pour la famille cimier, acteur direct du volet 171.
- D : cimierdrillkit, caurigatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cimier gagne un mode differentiel avec jalons coches.

### 17029 cimiersealkit

- Role : Cimiers de heaume : registre canonique signe pour la famille cimier, acteur direct du volet 171.
- D : cimierplankkit, caurigatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cimier gagne un mode differentiel avec signature locale.

### 17030 cimiergatekit

- Role : Cimiers de heaume : porte d acces avec erreurs explicites et reprise a la barre pour la famille cimier, acteur direct du volet 171.
- D : cimiersealkit, caurigatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cimier gagne un mode differentiel avec permissions explicites.

## Lot 1704 (Circuits de commutateur) (monolithes 17031 a 17040) —

### 17031 circuitpickkit

- Role : Circuits de commutateur : echantillonneur selectif pondere pour la famille circuit, acteur direct du volet 171.
- D : learningkit, caveaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille circuit gagne un mode differentiel avec poids ajustables.

### 17032 circuitfoldkit

- Role : Circuits de commutateur : pliage de cas identiques avec consommation pour la famille circuit, acteur direct du volet 171.
- D : circuitpickkit, caveaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille circuit gagne un mode differentiel avec prises finies.

### 17033 circuitmarkkit

- Role : Circuits de commutateur : marqueur et recherche rapide par empreinte pour la famille circuit, acteur direct du volet 171.
- D : circuitfoldkit, caveaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille circuit gagne un mode differentiel avec empreintes stables.

### 17034 circuitguardkit

- Role : Circuits de commutateur : sentinelle a seuils avec reprise mesuree pour la famille circuit, acteur direct du volet 171.
- D : circuitmarkkit, caveaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille circuit gagne un mode differentiel avec escalation encadree.

### 17035 circuitledgerkit

- Role : Circuits de commutateur : etat des evenements horodate pour la famille circuit, acteur direct du volet 171.
- D : circuitguardkit, caveaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille circuit gagne un mode differentiel avec export nettoye.

### 17036 circuitdrillkit

- Role : Circuits de commutateur : exercice complet de bout en bout avec rapport pour la famille circuit, acteur direct du volet 171.
- D : circuitledgerkit, caveaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille circuit gagne un mode differentiel avec scenarios tournes.

### 17037 circuitplankkit

- Role : Circuits de commutateur : cadre de resultats planifies et revus pour la famille circuit, acteur direct du volet 171.
- D : circuitdrillkit, caveaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille circuit gagne un mode differentiel avec jalons coches.

### 17038 circuitsealkit

- Role : Circuits de commutateur : registre canonique signe pour la famille circuit, acteur direct du volet 171.
- D : circuitplankkit, caveaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille circuit gagne un mode differentiel avec signature locale.

### 17039 circuitgatekit

- Role : Circuits de commutateur : porte d acces avec erreurs explicites et reprise a la barre pour la famille circuit, acteur direct du volet 171.
- D : circuitsealkit, caveaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille circuit gagne un mode differentiel avec permissions explicites.

### 17040 circuitlogkit

- Role : Circuits de commutateur : journal avec rotation et lecture rejouable pour la famille circuit, acteur direct du volet 171.
- D : circuitgatekit, caveaulogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille circuit gagne un mode differentiel avec retention parametree.

## Lot 1705 (Citrouilles de compotier) (monolithes 17041 a 17050) —

### 17041 citrouillefoldkit

- Role : Citrouilles de compotier : pliage de cas identiques avec consommation pour la famille citrouille, acteur direct du volet 171.
- D : learningkit, cerclepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille citrouille gagne un mode differentiel avec prises finies.

### 17042 citrouillemarkkit

- Role : Citrouilles de compotier : marqueur et recherche rapide par empreinte pour la famille citrouille, acteur direct du volet 171.
- D : citrouillefoldkit, cerclepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille citrouille gagne un mode differentiel avec empreintes stables.

### 17043 citrouilleguardkit

- Role : Citrouilles de compotier : sentinelle a seuils avec reprise mesuree pour la famille citrouille, acteur direct du volet 171.
- D : citrouillemarkkit, cerclepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille citrouille gagne un mode differentiel avec escalation encadree.

### 17044 citrouilleledgerkit

- Role : Citrouilles de compotier : etat des evenements horodate pour la famille citrouille, acteur direct du volet 171.
- D : citrouilleguardkit, cerclepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille citrouille gagne un mode differentiel avec export nettoye.

### 17045 citrouilledrillkit

- Role : Citrouilles de compotier : exercice complet de bout en bout avec rapport pour la famille citrouille, acteur direct du volet 171.
- D : citrouilleledgerkit, cerclepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille citrouille gagne un mode differentiel avec scenarios tournes.

### 17046 citrouilleplankkit

- Role : Citrouilles de compotier : cadre de resultats planifies et revus pour la famille citrouille, acteur direct du volet 171.
- D : citrouilledrillkit, cerclepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille citrouille gagne un mode differentiel avec jalons coches.

### 17047 citrouillesealkit

- Role : Citrouilles de compotier : registre canonique signe pour la famille citrouille, acteur direct du volet 171.
- D : citrouilleplankkit, cerclepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille citrouille gagne un mode differentiel avec signature locale.

### 17048 citrouillegatekit

- Role : Citrouilles de compotier : porte d acces avec erreurs explicites et reprise a la barre pour la famille citrouille, acteur direct du volet 171.
- D : citrouillesealkit, cerclepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille citrouille gagne un mode differentiel avec permissions explicites.

### 17049 citrouillelogkit

- Role : Citrouilles de compotier : journal avec rotation et lecture rejouable pour la famille citrouille, acteur direct du volet 171.
- D : citrouillegatekit, cerclepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille citrouille gagne un mode differentiel avec retention parametree.

### 17050 citrouillepickkit

- Role : Citrouilles de compotier : echantillonneur selectif pondere pour la famille citrouille, acteur direct du volet 171.
- D : citrouillelogkit, cerclepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille citrouille gagne un mode differentiel avec poids ajustables.

## Lot 1706 (Cloisons de colombage) (monolithes 17051 a 17060) —

### 17051 cloisonmarkkit

- Role : Cloisons de colombage : marqueur et recherche rapide par empreinte pour la famille cloison, acteur direct du volet 171.
- D : learningkit, chamoisfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cloison gagne un mode differentiel avec empreintes stables.

### 17052 cloisonguardkit

- Role : Cloisons de colombage : sentinelle a seuils avec reprise mesuree pour la famille cloison, acteur direct du volet 171.
- D : cloisonmarkkit, chamoisfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cloison gagne un mode differentiel avec escalation encadree.

### 17053 cloisonledgerkit

- Role : Cloisons de colombage : etat des evenements horodate pour la famille cloison, acteur direct du volet 171.
- D : cloisonguardkit, chamoisfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cloison gagne un mode differentiel avec export nettoye.

### 17054 cloisondrillkit

- Role : Cloisons de colombage : exercice complet de bout en bout avec rapport pour la famille cloison, acteur direct du volet 171.
- D : cloisonledgerkit, chamoisfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille cloison gagne un mode differentiel avec scenarios tournes.

### 17055 cloisonplankkit

- Role : Cloisons de colombage : cadre de resultats planifies et revus pour la famille cloison, acteur direct du volet 171.
- D : cloisondrillkit, chamoisfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cloison gagne un mode differentiel avec jalons coches.

### 17056 cloisonsealkit

- Role : Cloisons de colombage : registre canonique signe pour la famille cloison, acteur direct du volet 171.
- D : cloisonplankkit, chamoisfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cloison gagne un mode differentiel avec signature locale.

### 17057 cloisongatekit

- Role : Cloisons de colombage : porte d acces avec erreurs explicites et reprise a la barre pour la famille cloison, acteur direct du volet 171.
- D : cloisonsealkit, chamoisfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cloison gagne un mode differentiel avec permissions explicites.

### 17058 cloisonlogkit

- Role : Cloisons de colombage : journal avec rotation et lecture rejouable pour la famille cloison, acteur direct du volet 171.
- D : cloisongatekit, chamoisfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cloison gagne un mode differentiel avec retention parametree.

### 17059 cloisonpickkit

- Role : Cloisons de colombage : echantillonneur selectif pondere pour la famille cloison, acteur direct du volet 171.
- D : cloisonlogkit, chamoisfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cloison gagne un mode differentiel avec poids ajustables.

### 17060 cloisonfoldkit

- Role : Cloisons de colombage : pliage de cas identiques avec consommation pour la famille cloison, acteur direct du volet 171.
- D : cloisonpickkit, chamoisfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille cloison gagne un mode differentiel avec prises finies.

## Lot 1707 (Coquerets de papillon) (monolithes 17061 a 17070) —

### 17061 coqueretguardkit

- Role : Coquerets de papillon : sentinelle a seuils avec reprise mesuree pour la famille coqueret, acteur direct du volet 171.
- D : learningkit, chantremarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille coqueret gagne un mode differentiel avec escalation encadree.

### 17062 coqueretledgerkit

- Role : Coquerets de papillon : etat des evenements horodate pour la famille coqueret, acteur direct du volet 171.
- D : coqueretguardkit, chantremarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille coqueret gagne un mode differentiel avec export nettoye.

### 17063 coqueretdrillkit

- Role : Coquerets de papillon : exercice complet de bout en bout avec rapport pour la famille coqueret, acteur direct du volet 171.
- D : coqueretledgerkit, chantremarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille coqueret gagne un mode differentiel avec scenarios tournes.

### 17064 coqueretplankkit

- Role : Coquerets de papillon : cadre de resultats planifies et revus pour la famille coqueret, acteur direct du volet 171.
- D : coqueretdrillkit, chantremarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille coqueret gagne un mode differentiel avec jalons coches.

### 17065 coqueretsealkit

- Role : Coquerets de papillon : registre canonique signe pour la famille coqueret, acteur direct du volet 171.
- D : coqueretplankkit, chantremarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille coqueret gagne un mode differentiel avec signature locale.

### 17066 coqueretgatekit

- Role : Coquerets de papillon : porte d acces avec erreurs explicites et reprise a la barre pour la famille coqueret, acteur direct du volet 171.
- D : coqueretsealkit, chantremarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille coqueret gagne un mode differentiel avec permissions explicites.

### 17067 coqueretlogkit

- Role : Coquerets de papillon : journal avec rotation et lecture rejouable pour la famille coqueret, acteur direct du volet 171.
- D : coqueretgatekit, chantremarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille coqueret gagne un mode differentiel avec retention parametree.

### 17068 coqueretpickkit

- Role : Coquerets de papillon : echantillonneur selectif pondere pour la famille coqueret, acteur direct du volet 171.
- D : coqueretlogkit, chantremarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille coqueret gagne un mode differentiel avec poids ajustables.

### 17069 coqueretfoldkit

- Role : Coquerets de papillon : pliage de cas identiques avec consommation pour la famille coqueret, acteur direct du volet 171.
- D : coqueretpickkit, chantremarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille coqueret gagne un mode differentiel avec prises finies.

### 17070 coqueretmarkkit

- Role : Coquerets de papillon : marqueur et recherche rapide par empreinte pour la famille coqueret, acteur direct du volet 171.
- D : coqueretfoldkit, chantremarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille coqueret gagne un mode differentiel avec empreintes stables.

## Lot 1708 (Cordes de cabestan) (monolithes 17071 a 17080) —

### 17071 cordeledgerkit

- Role : Cordes de cabestan : etat des evenements horodate pour la famille corde, acteur direct du volet 171.
- D : learningkit, charbonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corde gagne un mode differentiel avec export nettoye.

### 17072 cordedrillkit

- Role : Cordes de cabestan : exercice complet de bout en bout avec rapport pour la famille corde, acteur direct du volet 171.
- D : cordeledgerkit, charbonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille corde gagne un mode differentiel avec scenarios tournes.

### 17073 cordeplankkit

- Role : Cordes de cabestan : cadre de resultats planifies et revus pour la famille corde, acteur direct du volet 171.
- D : cordedrillkit, charbonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corde gagne un mode differentiel avec jalons coches.

### 17074 cordesealkit

- Role : Cordes de cabestan : registre canonique signe pour la famille corde, acteur direct du volet 171.
- D : cordeplankkit, charbonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corde gagne un mode differentiel avec signature locale.

### 17075 cordegatekit

- Role : Cordes de cabestan : porte d acces avec erreurs explicites et reprise a la barre pour la famille corde, acteur direct du volet 171.
- D : cordesealkit, charbonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corde gagne un mode differentiel avec permissions explicites.

### 17076 cordelogkit

- Role : Cordes de cabestan : journal avec rotation et lecture rejouable pour la famille corde, acteur direct du volet 171.
- D : cordegatekit, charbonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corde gagne un mode differentiel avec retention parametree.

### 17077 cordepickkit

- Role : Cordes de cabestan : echantillonneur selectif pondere pour la famille corde, acteur direct du volet 171.
- D : cordelogkit, charbonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corde gagne un mode differentiel avec poids ajustables.

### 17078 cordefoldkit

- Role : Cordes de cabestan : pliage de cas identiques avec consommation pour la famille corde, acteur direct du volet 171.
- D : cordepickkit, charbonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corde gagne un mode differentiel avec prises finies.

### 17079 cordemarkkit

- Role : Cordes de cabestan : marqueur et recherche rapide par empreinte pour la famille corde, acteur direct du volet 171.
- D : cordefoldkit, charbonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corde gagne un mode differentiel avec empreintes stables.

### 17080 cordeguardkit

- Role : Cordes de cabestan : sentinelle a seuils avec reprise mesuree pour la famille corde, acteur direct du volet 171.
- D : cordemarkkit, charbonguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corde gagne un mode differentiel avec escalation encadree.

## Lot 1709 (Corolles de nectar) (monolithes 17081 a 17090) —

### 17081 corolledrillkit

- Role : Corolles de nectar : exercice complet de bout en bout avec rapport pour la famille corolle, acteur direct du volet 171.
- D : learningkit, chayoteledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille corolle gagne un mode differentiel avec scenarios tournes.

### 17082 corolleplankkit

- Role : Corolles de nectar : cadre de resultats planifies et revus pour la famille corolle, acteur direct du volet 171.
- D : corolledrillkit, chayoteledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corolle gagne un mode differentiel avec jalons coches.

### 17083 corollesealkit

- Role : Corolles de nectar : registre canonique signe pour la famille corolle, acteur direct du volet 171.
- D : corolleplankkit, chayoteledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corolle gagne un mode differentiel avec signature locale.

### 17084 corollegatekit

- Role : Corolles de nectar : porte d acces avec erreurs explicites et reprise a la barre pour la famille corolle, acteur direct du volet 171.
- D : corollesealkit, chayoteledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corolle gagne un mode differentiel avec permissions explicites.

### 17085 corollelogkit

- Role : Corolles de nectar : journal avec rotation et lecture rejouable pour la famille corolle, acteur direct du volet 171.
- D : corollegatekit, chayoteledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corolle gagne un mode differentiel avec retention parametree.

### 17086 corollepickkit

- Role : Corolles de nectar : echantillonneur selectif pondere pour la famille corolle, acteur direct du volet 171.
- D : corollelogkit, chayoteledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corolle gagne un mode differentiel avec poids ajustables.

### 17087 corollefoldkit

- Role : Corolles de nectar : pliage de cas identiques avec consommation pour la famille corolle, acteur direct du volet 171.
- D : corollepickkit, chayoteledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corolle gagne un mode differentiel avec prises finies.

### 17088 corollemarkkit

- Role : Corolles de nectar : marqueur et recherche rapide par empreinte pour la famille corolle, acteur direct du volet 171.
- D : corollefoldkit, chayoteledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corolle gagne un mode differentiel avec empreintes stables.

### 17089 corolleguardkit

- Role : Corolles de nectar : sentinelle a seuils avec reprise mesuree pour la famille corolle, acteur direct du volet 171.
- D : corollemarkkit, chayoteledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corolle gagne un mode differentiel avec escalation encadree.

### 17090 corolleledgerkit

- Role : Corolles de nectar : etat des evenements horodate pour la famille corolle, acteur direct du volet 171.
- D : corolleguardkit, chayoteledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corolle gagne un mode differentiel avec export nettoye.

## Lot 1710 (gouvernance bilan des 17100) (monolithes 17091 a 17100) —

### 17091 corralplankkit

- Role : gouvernance bilan des 17100 : cadre de resultats planifies et revus pour la famille corral, acteur direct du volet 171.
- D : learningkit, chiffondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corral gagne un mode differentiel avec jalons coches.

### 17092 corralsealkit

- Role : gouvernance bilan des 17100 : registre canonique signe pour la famille corral, acteur direct du volet 171.
- D : corralplankkit, chiffondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corral gagne un mode differentiel avec signature locale.

### 17093 corralgatekit

- Role : gouvernance bilan des 17100 : porte d acces avec erreurs explicites et reprise a la barre pour la famille corral, acteur direct du volet 171.
- D : corralsealkit, chiffondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corral gagne un mode differentiel avec permissions explicites.

### 17094 corrallogkit

- Role : gouvernance bilan des 17100 : journal avec rotation et lecture rejouable pour la famille corral, acteur direct du volet 171.
- D : corralgatekit, chiffondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corral gagne un mode differentiel avec retention parametree.

### 17095 corralpickkit

- Role : gouvernance bilan des 17100 : echantillonneur selectif pondere pour la famille corral, acteur direct du volet 171.
- D : corrallogkit, chiffondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corral gagne un mode differentiel avec poids ajustables.

### 17096 corralfoldkit

- Role : gouvernance bilan des 17100 : pliage de cas identiques avec consommation pour la famille corral, acteur direct du volet 171.
- D : corralpickkit, chiffondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corral gagne un mode differentiel avec prises finies.

### 17097 corralmarkkit

- Role : gouvernance bilan des 17100 : marqueur et recherche rapide par empreinte pour la famille corral, acteur direct du volet 171.
- D : corralfoldkit, chiffondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corral gagne un mode differentiel avec empreintes stables.

### 17098 corralguardkit

- Role : gouvernance bilan des 17100 : sentinelle a seuils avec reprise mesuree pour la famille corral, acteur direct du volet 171.
- D : corralmarkkit, chiffondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corral gagne un mode differentiel avec escalation encadree.

### 17099 corralledgerkit

- Role : gouvernance bilan des 17100 : etat des evenements horodate pour la famille corral, acteur direct du volet 171.
- D : corralguardkit, chiffondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille corral gagne un mode differentiel avec export nettoye.

### 17100 corraldrillkit

- Role : gouvernance bilan des 17100 : exercice complet de bout en bout avec rapport pour la famille corral, acteur direct du volet 171.
- D : corralledgerkit, chiffondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille corral gagne un mode differentiel avec scenarios tournes.  
Fin du volet 171 (17001 a 17100).
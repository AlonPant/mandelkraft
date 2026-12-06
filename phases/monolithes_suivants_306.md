# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 306 (30501 a 30600)

Volet 306 : 100 monolithes numerotes de 30501 a 30600, dependances et noms verifies mecaniquement contre les volets 1 a 305 (volets 1 a 305), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 305, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 30600.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 305 issus des canvases livres, ranges de 3050 a 3060 avec rappel des volets 1 a 305 et des precints dump.  

## Createur de familles de themes (prefixe|theme) —

admiral|Admirals de halte de randonneur  
adonide|Adonides de ile de breton  
advents|Adventss de jardin de cure  
aegilops|Aegilopss de kiosque de jardin  
aerozep|Aerozeps de lanterne de tempete  
affiche|Affiches de moulin de vallon  
agaric|Agarics de nave de cathedrale  
aglaonique|Aglaoniques de orgue de Tribune  
agouti|Agoutis de perron de chateau  
ailante|Ailantes de quai de chargement  

## Lot 3050 (Admirals de halte de randonneur) (monolithes 30501 a 30510) —

### 30501 admiralsealkit

- Role : Admirals de halte de randonneur : registre canonique signe pour la famille admiral, acteur direct du volet 306.
- D : learningkit, aboyerplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille admiral gagne un mode differentiel avec signature locale.

### 30502 admiralgatekit

- Role : Admirals de halte de randonneur : porte d acces avec erreurs explicites et reprise a la barre pour la famille admiral, acteur direct du volet 306.
- D : admiralsealkit, aboyerplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille admiral gagne un mode differentiel avec permissions explicites.

### 30503 admirallogkit

- Role : Admirals de halte de randonneur : journal avec rotation et lecture rejouable pour la famille admiral, acteur direct du volet 306.
- D : admiralgatekit, aboyerplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille admiral gagne un mode differentiel avec retention parametree.

### 30504 admiralpickkit

- Role : Admirals de halte de randonneur : echantillonneur selectif pondere pour la famille admiral, acteur direct du volet 306.
- D : admirallogkit, aboyerplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille admiral gagne un mode differentiel avec poids ajustables.

### 30505 admiralfoldkit

- Role : Admirals de halte de randonneur : pliage de cas identiques avec consommation pour la famille admiral, acteur direct du volet 306.
- D : admiralpickkit, aboyerplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille admiral gagne un mode differentiel avec prises finies.

### 30506 admiralmarkkit

- Role : Admirals de halte de randonneur : marqueur et recherche rapide par empreinte pour la famille admiral, acteur direct du volet 306.
- D : admiralfoldkit, aboyerplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille admiral gagne un mode differentiel avec empreintes stables.

### 30507 admiralguardkit

- Role : Admirals de halte de randonneur : sentinelle a seuils avec reprise mesuree pour la famille admiral, acteur direct du volet 306.
- D : admiralmarkkit, aboyerplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille admiral gagne un mode differentiel avec escalation encadree.

### 30508 admiralledgerkit

- Role : Admirals de halte de randonneur : etat des evenements horodate pour la famille admiral, acteur direct du volet 306.
- D : admiralguardkit, aboyerplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille admiral gagne un mode differentiel avec export nettoye.

### 30509 admiraldrillkit

- Role : Admirals de halte de randonneur : exercice complet de bout en bout avec rapport pour la famille admiral, acteur direct du volet 306.
- D : admiralledgerkit, aboyerplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aerozep, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille admiral gagne un mode differentiel avec scenarios tournes.

### 30510 admiralplankkit

- Role : Admirals de halte de randonneur : cadre de resultats planifies et revus pour la famille admiral, acteur direct du volet 306.
- D : admiraldrillkit, aboyerplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille admiral gagne un mode differentiel avec jalons coches.

## Lot 3051 (Adonides de ile de breton) (monolithes 30511 a 30520) —

### 30511 adonidegatekit

- Role : Adonides de ile de breton : porte d acces avec erreurs explicites et reprise a la barre pour la famille adonide, acteur direct du volet 306.
- D : learningkit, accoliesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adonide gagne un mode differentiel avec permissions explicites.

### 30512 adonidelogkit

- Role : Adonides de ile de breton : journal avec rotation et lecture rejouable pour la famille adonide, acteur direct du volet 306.
- D : adonidegatekit, accoliesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adonide gagne un mode differentiel avec retention parametree.

### 30513 adonidepickkit

- Role : Adonides de ile de breton : echantillonneur selectif pondere pour la famille adonide, acteur direct du volet 306.
- D : adonidelogkit, accoliesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adonide gagne un mode differentiel avec poids ajustables.

### 30514 adonidefoldkit

- Role : Adonides de ile de breton : pliage de cas identiques avec consommation pour la famille adonide, acteur direct du volet 306.
- D : adonidepickkit, accoliesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adonide gagne un mode differentiel avec prises finies.

### 30515 adonidemarkkit

- Role : Adonides de ile de breton : marqueur et recherche rapide par empreinte pour la famille adonide, acteur direct du volet 306.
- D : adonidefoldkit, accoliesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adonide gagne un mode differentiel avec empreintes stables.

### 30516 adonideguardkit

- Role : Adonides de ile de breton : sentinelle a seuils avec reprise mesuree pour la famille adonide, acteur direct du volet 306.
- D : adonidemarkkit, accoliesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adonide gagne un mode differentiel avec escalation encadree.

### 30517 adonideledgerkit

- Role : Adonides de ile de breton : etat des evenements horodate pour la famille adonide, acteur direct du volet 306.
- D : adonideguardkit, accoliesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adonide gagne un mode differentiel avec export nettoye.

### 30518 adonidedrillkit

- Role : Adonides de ile de breton : exercice complet de bout en bout avec rapport pour la famille adonide, acteur direct du volet 306.
- D : adonideledgerkit, accoliesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aerozep, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille adonide gagne un mode differentiel avec scenarios tournes.

### 30519 adonideplankkit

- Role : Adonides de ile de breton : cadre de resultats planifies et revus pour la famille adonide, acteur direct du volet 306.
- D : adonidedrillkit, accoliesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adonide gagne un mode differentiel avec jalons coches.

### 30520 adonidesealkit

- Role : Adonides de ile de breton : registre canonique signe pour la famille adonide, acteur direct du volet 306.
- D : adonideplankkit, accoliesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille adonide gagne un mode differentiel avec signature locale.

## Lot 3052 (Adventss de jardin de cure) (monolithes 30521 a 30530) —

### 30521 adventslogkit

- Role : Adventss de jardin de cure : journal avec rotation et lecture rejouable pour la famille advents, acteur direct du volet 306.
- D : learningkit, acetategatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille advents gagne un mode differentiel avec retention parametree.

### 30522 adventspickkit

- Role : Adventss de jardin de cure : echantillonneur selectif pondere pour la famille advents, acteur direct du volet 306.
- D : adventslogkit, acetategatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille advents gagne un mode differentiel avec poids ajustables.

### 30523 adventsfoldkit

- Role : Adventss de jardin de cure : pliage de cas identiques avec consommation pour la famille advents, acteur direct du volet 306.
- D : adventspickkit, acetategatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille advents gagne un mode differentiel avec prises finies.

### 30524 adventsmarkkit

- Role : Adventss de jardin de cure : marqueur et recherche rapide par empreinte pour la famille advents, acteur direct du volet 306.
- D : adventsfoldkit, acetategatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille advents gagne un mode differentiel avec empreintes stables.

### 30525 adventsguardkit

- Role : Adventss de jardin de cure : sentinelle a seuils avec reprise mesuree pour la famille advents, acteur direct du volet 306.
- D : adventsmarkkit, acetategatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille advents gagne un mode differentiel avec escalation encadree.

### 30526 adventsledgerkit

- Role : Adventss de jardin de cure : etat des evenements horodate pour la famille advents, acteur direct du volet 306.
- D : adventsguardkit, acetategatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille advents gagne un mode differentiel avec export nettoye.

### 30527 adventsdrillkit

- Role : Adventss de jardin de cure : exercice complet de bout en bout avec rapport pour la famille advents, acteur direct du volet 306.
- D : adventsledgerkit, acetategatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aerozep, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille advents gagne un mode differentiel avec scenarios tournes.

### 30528 adventsplankkit

- Role : Adventss de jardin de cure : cadre de resultats planifies et revus pour la famille advents, acteur direct du volet 306.
- D : adventsdrillkit, acetategatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille advents gagne un mode differentiel avec jalons coches.

### 30529 adventssealkit

- Role : Adventss de jardin de cure : registre canonique signe pour la famille advents, acteur direct du volet 306.
- D : adventsplankkit, acetategatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille advents gagne un mode differentiel avec signature locale.

### 30530 adventsgatekit

- Role : Adventss de jardin de cure : porte d acces avec erreurs explicites et reprise a la barre pour la famille advents, acteur direct du volet 306.
- D : adventssealkit, acetategatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille advents gagne un mode differentiel avec permissions explicites.

## Lot 3053 (Aegilopss de kiosque de jardin) (monolithes 30531 a 30540) —

### 30531 aegilopspickkit

- Role : Aegilopss de kiosque de jardin : echantillonneur selectif pondere pour la famille aegilops, acteur direct du volet 306.
- D : learningkit, achillelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aegilops gagne un mode differentiel avec poids ajustables.

### 30532 aegilopsfoldkit

- Role : Aegilopss de kiosque de jardin : pliage de cas identiques avec consommation pour la famille aegilops, acteur direct du volet 306.
- D : aegilopspickkit, achillelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aegilops gagne un mode differentiel avec prises finies.

### 30533 aegilopsmarkkit

- Role : Aegilopss de kiosque de jardin : marqueur et recherche rapide par empreinte pour la famille aegilops, acteur direct du volet 306.
- D : aegilopsfoldkit, achillelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aegilops gagne un mode differentiel avec empreintes stables.

### 30534 aegilopsguardkit

- Role : Aegilopss de kiosque de jardin : sentinelle a seuils avec reprise mesuree pour la famille aegilops, acteur direct du volet 306.
- D : aegilopsmarkkit, achillelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aegilops gagne un mode differentiel avec escalation encadree.

### 30535 aegilopsledgerkit

- Role : Aegilopss de kiosque de jardin : etat des evenements horodate pour la famille aegilops, acteur direct du volet 306.
- D : aegilopsguardkit, achillelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aegilops gagne un mode differentiel avec export nettoye.

### 30536 aegilopsdrillkit

- Role : Aegilopss de kiosque de jardin : exercice complet de bout en bout avec rapport pour la famille aegilops, acteur direct du volet 306.
- D : aegilopsledgerkit, achillelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aerozep, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille aegilops gagne un mode differentiel avec scenarios tournes.

### 30537 aegilopsplankkit

- Role : Aegilopss de kiosque de jardin : cadre de resultats planifies et revus pour la famille aegilops, acteur direct du volet 306.
- D : aegilopsdrillkit, achillelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aegilops gagne un mode differentiel avec jalons coches.

### 30538 aegilopssealkit

- Role : Aegilopss de kiosque de jardin : registre canonique signe pour la famille aegilops, acteur direct du volet 306.
- D : aegilopsplankkit, achillelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aegilops gagne un mode differentiel avec signature locale.

### 30539 aegilopsgatekit

- Role : Aegilopss de kiosque de jardin : porte d acces avec erreurs explicites et reprise a la barre pour la famille aegilops, acteur direct du volet 306.
- D : aegilopssealkit, achillelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aegilops gagne un mode differentiel avec permissions explicites.

### 30540 aegilopslogkit

- Role : Aegilopss de kiosque de jardin : journal avec rotation et lecture rejouable pour la famille aegilops, acteur direct du volet 306.
- D : aegilopsgatekit, achillelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aegilops gagne un mode differentiel avec retention parametree.

## Lot 3054 (Aerozeps de lanterne de tempete) (monolithes 30541 a 30550) —

### 30541 aerozepfoldkit

- Role : Aerozeps de lanterne de tempete : pliage de cas identiques avec consommation pour la famille aerozep, acteur direct du volet 306.
- D : learningkit, acolytepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aerozep gagne un mode differentiel avec prises finies.

### 30542 aerozepmarkkit

- Role : Aerozeps de lanterne de tempete : marqueur et recherche rapide par empreinte pour la famille aerozep, acteur direct du volet 306.
- D : aerozepfoldkit, acolytepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aerozep gagne un mode differentiel avec empreintes stables.

### 30543 aerozepguardkit

- Role : Aerozeps de lanterne de tempete : sentinelle a seuils avec reprise mesuree pour la famille aerozep, acteur direct du volet 306.
- D : aerozepmarkkit, acolytepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aerozep gagne un mode differentiel avec escalation encadree.

### 30544 aerozepledgerkit

- Role : Aerozeps de lanterne de tempete : etat des evenements horodate pour la famille aerozep, acteur direct du volet 306.
- D : aerozepguardkit, acolytepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aerozep gagne un mode differentiel avec export nettoye.

### 30545 aerozepdrillkit

- Role : Aerozeps de lanterne de tempete : exercice complet de bout en bout avec rapport pour la famille aerozep, acteur direct du volet 306.
- D : aerozepledgerkit, acolytepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aerozep, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille aerozep gagne un mode differentiel avec scenarios tournes.

### 30546 aerozepplankkit

- Role : Aerozeps de lanterne de tempete : cadre de resultats planifies et revus pour la famille aerozep, acteur direct du volet 306.
- D : aerozepdrillkit, acolytepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aerozep gagne un mode differentiel avec jalons coches.

### 30547 aerozepsealkit

- Role : Aerozeps de lanterne de tempete : registre canonique signe pour la famille aerozep, acteur direct du volet 306.
- D : aerozepplankkit, acolytepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aerozep gagne un mode differentiel avec signature locale.

### 30548 aerozepgatekit

- Role : Aerozeps de lanterne de tempete : porte d acces avec erreurs explicites et reprise a la barre pour la famille aerozep, acteur direct du volet 306.
- D : aerozepsealkit, acolytepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aerozep gagne un mode differentiel avec permissions explicites.

### 30549 aerozeplogkit

- Role : Aerozeps de lanterne de tempete : journal avec rotation et lecture rejouable pour la famille aerozep, acteur direct du volet 306.
- D : aerozepgatekit, acolytepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aerozep gagne un mode differentiel avec retention parametree.

### 30550 aerozeppickkit

- Role : Aerozeps de lanterne de tempete : echantillonneur selectif pondere pour la famille aerozep, acteur direct du volet 306.
- D : aerozeplogkit, acolytepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aerozep gagne un mode differentiel avec poids ajustables.

## Lot 3055 (Affiches de moulin de vallon) (monolithes 30551 a 30560) —

### 30551 affichemarkkit

- Role : Affiches de moulin de vallon : marqueur et recherche rapide par empreinte pour la famille affiche, acteur direct du volet 306.
- D : learningkit, acoriafoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille affiche gagne un mode differentiel avec empreintes stables.

### 30552 afficheguardkit

- Role : Affiches de moulin de vallon : sentinelle a seuils avec reprise mesuree pour la famille affiche, acteur direct du volet 306.
- D : affichemarkkit, acoriafoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille affiche gagne un mode differentiel avec escalation encadree.

### 30553 afficheledgerkit

- Role : Affiches de moulin de vallon : etat des evenements horodate pour la famille affiche, acteur direct du volet 306.
- D : afficheguardkit, acoriafoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille affiche gagne un mode differentiel avec export nettoye.

### 30554 affichedrillkit

- Role : Affiches de moulin de vallon : exercice complet de bout en bout avec rapport pour la famille affiche, acteur direct du volet 306.
- D : afficheledgerkit, acoriafoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aerozep, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille affiche gagne un mode differentiel avec scenarios tournes.

### 30555 afficheplankkit

- Role : Affiches de moulin de vallon : cadre de resultats planifies et revus pour la famille affiche, acteur direct du volet 306.
- D : affichedrillkit, acoriafoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille affiche gagne un mode differentiel avec jalons coches.

### 30556 affichesealkit

- Role : Affiches de moulin de vallon : registre canonique signe pour la famille affiche, acteur direct du volet 306.
- D : afficheplankkit, acoriafoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille affiche gagne un mode differentiel avec signature locale.

### 30557 affichegatekit

- Role : Affiches de moulin de vallon : porte d acces avec erreurs explicites et reprise a la barre pour la famille affiche, acteur direct du volet 306.
- D : affichesealkit, acoriafoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille affiche gagne un mode differentiel avec permissions explicites.

### 30558 affichelogkit

- Role : Affiches de moulin de vallon : journal avec rotation et lecture rejouable pour la famille affiche, acteur direct du volet 306.
- D : affichegatekit, acoriafoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille affiche gagne un mode differentiel avec retention parametree.

### 30559 affichepickkit

- Role : Affiches de moulin de vallon : echantillonneur selectif pondere pour la famille affiche, acteur direct du volet 306.
- D : affichelogkit, acoriafoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille affiche gagne un mode differentiel avec poids ajustables.

### 30560 affichefoldkit

- Role : Affiches de moulin de vallon : pliage de cas identiques avec consommation pour la famille affiche, acteur direct du volet 306.
- D : affichepickkit, acoriafoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille affiche gagne un mode differentiel avec prises finies.

## Lot 3056 (Agarics de nave de cathedrale) (monolithes 30561 a 30570) —

### 30561 agaricguardkit

- Role : Agarics de nave de cathedrale : sentinelle a seuils avec reprise mesuree pour la famille agaric, acteur direct du volet 306.
- D : learningkit, acreagemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agaric gagne un mode differentiel avec escalation encadree.

### 30562 agaricledgerkit

- Role : Agarics de nave de cathedrale : etat des evenements horodate pour la famille agaric, acteur direct du volet 306.
- D : agaricguardkit, acreagemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agaric gagne un mode differentiel avec export nettoye.

### 30563 agaricdrillkit

- Role : Agarics de nave de cathedrale : exercice complet de bout en bout avec rapport pour la famille agaric, acteur direct du volet 306.
- D : agaricledgerkit, acreagemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aerozep, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille agaric gagne un mode differentiel avec scenarios tournes.

### 30564 agaricplankkit

- Role : Agarics de nave de cathedrale : cadre de resultats planifies et revus pour la famille agaric, acteur direct du volet 306.
- D : agaricdrillkit, acreagemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agaric gagne un mode differentiel avec jalons coches.

### 30565 agaricsealkit

- Role : Agarics de nave de cathedrale : registre canonique signe pour la famille agaric, acteur direct du volet 306.
- D : agaricplankkit, acreagemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agaric gagne un mode differentiel avec signature locale.

### 30566 agaricgatekit

- Role : Agarics de nave de cathedrale : porte d acces avec erreurs explicites et reprise a la barre pour la famille agaric, acteur direct du volet 306.
- D : agaricsealkit, acreagemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agaric gagne un mode differentiel avec permissions explicites.

### 30567 agariclogkit

- Role : Agarics de nave de cathedrale : journal avec rotation et lecture rejouable pour la famille agaric, acteur direct du volet 306.
- D : agaricgatekit, acreagemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agaric gagne un mode differentiel avec retention parametree.

### 30568 agaricpickkit

- Role : Agarics de nave de cathedrale : echantillonneur selectif pondere pour la famille agaric, acteur direct du volet 306.
- D : agariclogkit, acreagemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agaric gagne un mode differentiel avec poids ajustables.

### 30569 agaricfoldkit

- Role : Agarics de nave de cathedrale : pliage de cas identiques avec consommation pour la famille agaric, acteur direct du volet 306.
- D : agaricpickkit, acreagemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agaric gagne un mode differentiel avec prises finies.

### 30570 agaricmarkkit

- Role : Agarics de nave de cathedrale : marqueur et recherche rapide par empreinte pour la famille agaric, acteur direct du volet 306.
- D : agaricfoldkit, acreagemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agaric gagne un mode differentiel avec empreintes stables.

## Lot 3057 (Aglaoniques de orgue de Tribune) (monolithes 30571 a 30580) —

### 30571 aglaoniqueledgerkit

- Role : Aglaoniques de orgue de Tribune : etat des evenements horodate pour la famille aglaonique, acteur direct du volet 306.
- D : learningkit, actiniumguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aglaonique gagne un mode differentiel avec export nettoye.

### 30572 aglaoniquedrillkit

- Role : Aglaoniques de orgue de Tribune : exercice complet de bout en bout avec rapport pour la famille aglaonique, acteur direct du volet 306.
- D : aglaoniqueledgerkit, actiniumguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aerozep, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille aglaonique gagne un mode differentiel avec scenarios tournes.

### 30573 aglaoniqueplankkit

- Role : Aglaoniques de orgue de Tribune : cadre de resultats planifies et revus pour la famille aglaonique, acteur direct du volet 306.
- D : aglaoniquedrillkit, actiniumguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aglaonique gagne un mode differentiel avec jalons coches.

### 30574 aglaoniquesealkit

- Role : Aglaoniques de orgue de Tribune : registre canonique signe pour la famille aglaonique, acteur direct du volet 306.
- D : aglaoniqueplankkit, actiniumguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aglaonique gagne un mode differentiel avec signature locale.

### 30575 aglaoniquegatekit

- Role : Aglaoniques de orgue de Tribune : porte d acces avec erreurs explicites et reprise a la barre pour la famille aglaonique, acteur direct du volet 306.
- D : aglaoniquesealkit, actiniumguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aglaonique gagne un mode differentiel avec permissions explicites.

### 30576 aglaoniquelogkit

- Role : Aglaoniques de orgue de Tribune : journal avec rotation et lecture rejouable pour la famille aglaonique, acteur direct du volet 306.
- D : aglaoniquegatekit, actiniumguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aglaonique gagne un mode differentiel avec retention parametree.

### 30577 aglaoniquepickkit

- Role : Aglaoniques de orgue de Tribune : echantillonneur selectif pondere pour la famille aglaonique, acteur direct du volet 306.
- D : aglaoniquelogkit, actiniumguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aglaonique gagne un mode differentiel avec poids ajustables.

### 30578 aglaoniquefoldkit

- Role : Aglaoniques de orgue de Tribune : pliage de cas identiques avec consommation pour la famille aglaonique, acteur direct du volet 306.
- D : aglaoniquepickkit, actiniumguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aglaonique gagne un mode differentiel avec prises finies.

### 30579 aglaoniquemarkkit

- Role : Aglaoniques de orgue de Tribune : marqueur et recherche rapide par empreinte pour la famille aglaonique, acteur direct du volet 306.
- D : aglaoniquefoldkit, actiniumguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aglaonique gagne un mode differentiel avec empreintes stables.

### 30580 aglaoniqueguardkit

- Role : Aglaoniques de orgue de Tribune : sentinelle a seuils avec reprise mesuree pour la famille aglaonique, acteur direct du volet 306.
- D : aglaoniquemarkkit, actiniumguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aglaonique gagne un mode differentiel avec escalation encadree.

## Lot 3058 (Agoutis de perron de chateau) (monolithes 30581 a 30590) —

### 30581 agoutidrillkit

- Role : Agoutis de perron de chateau : exercice complet de bout en bout avec rapport pour la famille agouti, acteur direct du volet 306.
- D : learningkit, adagioledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aerozep, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille agouti gagne un mode differentiel avec scenarios tournes.

### 30582 agoutiplankkit

- Role : Agoutis de perron de chateau : cadre de resultats planifies et revus pour la famille agouti, acteur direct du volet 306.
- D : agoutidrillkit, adagioledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agouti gagne un mode differentiel avec jalons coches.

### 30583 agoutisealkit

- Role : Agoutis de perron de chateau : registre canonique signe pour la famille agouti, acteur direct du volet 306.
- D : agoutiplankkit, adagioledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agouti gagne un mode differentiel avec signature locale.

### 30584 agoutigatekit

- Role : Agoutis de perron de chateau : porte d acces avec erreurs explicites et reprise a la barre pour la famille agouti, acteur direct du volet 306.
- D : agoutisealkit, adagioledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agouti gagne un mode differentiel avec permissions explicites.

### 30585 agoutilogkit

- Role : Agoutis de perron de chateau : journal avec rotation et lecture rejouable pour la famille agouti, acteur direct du volet 306.
- D : agoutigatekit, adagioledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agouti gagne un mode differentiel avec retention parametree.

### 30586 agoutipickkit

- Role : Agoutis de perron de chateau : echantillonneur selectif pondere pour la famille agouti, acteur direct du volet 306.
- D : agoutilogkit, adagioledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agouti gagne un mode differentiel avec poids ajustables.

### 30587 agoutifoldkit

- Role : Agoutis de perron de chateau : pliage de cas identiques avec consommation pour la famille agouti, acteur direct du volet 306.
- D : agoutipickkit, adagioledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agouti gagne un mode differentiel avec prises finies.

### 30588 agoutimarkkit

- Role : Agoutis de perron de chateau : marqueur et recherche rapide par empreinte pour la famille agouti, acteur direct du volet 306.
- D : agoutifoldkit, adagioledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agouti gagne un mode differentiel avec empreintes stables.

### 30589 agoutiguardkit

- Role : Agoutis de perron de chateau : sentinelle a seuils avec reprise mesuree pour la famille agouti, acteur direct du volet 306.
- D : agoutimarkkit, adagioledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agouti gagne un mode differentiel avec escalation encadree.

### 30590 agoutiledgerkit

- Role : Agoutis de perron de chateau : etat des evenements horodate pour la famille agouti, acteur direct du volet 306.
- D : agoutiguardkit, adagioledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille agouti gagne un mode differentiel avec export nettoye.

## Lot 3059 (Ailantes de quai de chargement) (monolithes 30591 a 30600) —

### 30591 ailanteplankkit

- Role : Ailantes de quai de chargement : cadre de resultats planifies et revus pour la famille ailante, acteur direct du volet 306.
- D : learningkit, adjudantdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ailante gagne un mode differentiel avec jalons coches.

### 30592 ailantesealkit

- Role : Ailantes de quai de chargement : registre canonique signe pour la famille ailante, acteur direct du volet 306.
- D : ailanteplankkit, adjudantdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ailante gagne un mode differentiel avec signature locale.

### 30593 ailantegatekit

- Role : Ailantes de quai de chargement : porte d acces avec erreurs explicites et reprise a la barre pour la famille ailante, acteur direct du volet 306.
- D : ailantesealkit, adjudantdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ailante gagne un mode differentiel avec permissions explicites.

### 30594 ailantelogkit

- Role : Ailantes de quai de chargement : journal avec rotation et lecture rejouable pour la famille ailante, acteur direct du volet 306.
- D : ailantegatekit, adjudantdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ailante gagne un mode differentiel avec retention parametree.

### 30595 ailantepickkit

- Role : Ailantes de quai de chargement : echantillonneur selectif pondere pour la famille ailante, acteur direct du volet 306.
- D : ailantelogkit, adjudantdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ailante gagne un mode differentiel avec poids ajustables.

### 30596 ailantefoldkit

- Role : Ailantes de quai de chargement : pliage de cas identiques avec consommation pour la famille ailante, acteur direct du volet 306.
- D : ailantepickkit, adjudantdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ailante gagne un mode differentiel avec prises finies.

### 30597 ailantemarkkit

- Role : Ailantes de quai de chargement : marqueur et recherche rapide par empreinte pour la famille ailante, acteur direct du volet 306.
- D : ailantefoldkit, adjudantdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ailante gagne un mode differentiel avec empreintes stables.

### 30598 ailanteguardkit

- Role : Ailantes de quai de chargement : sentinelle a seuils avec reprise mesuree pour la famille ailante, acteur direct du volet 306.
- D : ailantemarkkit, adjudantdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ailante gagne un mode differentiel avec escalation encadree.

### 30599 ailanteledgerkit

- Role : Ailantes de quai de chargement : etat des evenements horodate pour la famille ailante, acteur direct du volet 306.
- D : ailanteguardkit, adjudantdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aerozep, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ailante gagne un mode differentiel avec export nettoye.

### 30600 ailantedrillkit

- Role : Ailantes de quai de chargement : exercice complet de bout en bout avec rapport pour la famille ailante, acteur direct du volet 306.
- D : ailanteledgerkit, adjudantdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aerozep, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille ailante gagne un mode differentiel avec scenarios tournes.  
Fin du volet 306 (30501 a 30600).

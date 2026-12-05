# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 284 (28301 a 28400)

Volet 284 : 100 monolithes numerotes de 28301 a 28400, dependances et noms verifies mecaniquement contre les volets 1 a 283 (volets 1 a 283), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 283, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 28400.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 283 issus des canvases livres, ranges de 2830 a 2840 avec rappel des volets 1 a 283 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

fanfare|Fanfares de kiosque  
farine|Farines de moulin  
faucon|Faucons de volerie  
faveur|Faveurs de cour  
ferblantier|Ferblantiers de chaudron  
figue|Figues de sechoir  
filature|Filatures de biais  
flamme|Flammes de forge  
forgeron|Forgerons de forge de village  
fougeraie|Fougeraies de sous bois

## Lot 2830 (Fanfares de kiosque) (monolithes 28301 a 28310) —

### 28301 fanfaresealkit

- Role : Fanfares de kiosque : registre canonique signe pour la famille fanfare, acteur direct du volet 284.
- D : learningkit, ecrevisseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fanfare gagne un mode differentiel avec signature locale.

### 28302 fanfaregatekit

- Role : Fanfares de kiosque : porte d acces avec erreurs explicites et reprise a la barre pour la famille fanfare, acteur direct du volet 284.
- D : fanfaresealkit, ecrevisseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fanfare gagne un mode differentiel avec permissions explicites.

### 28303 fanfarelogkit

- Role : Fanfares de kiosque : journal avec rotation et lecture rejouable pour la famille fanfare, acteur direct du volet 284.
- D : fanfaregatekit, ecrevisseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fanfare gagne un mode differentiel avec retention parametree.

### 28304 fanfarepickkit

- Role : Fanfares de kiosque : echantillonneur selectif pondere pour la famille fanfare, acteur direct du volet 284.
- D : fanfarelogkit, ecrevisseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fanfare gagne un mode differentiel avec poids ajustables.

### 28305 fanfarefoldkit

- Role : Fanfares de kiosque : pliage de cas identiques avec consommation pour la famille fanfare, acteur direct du volet 284.
- D : fanfarepickkit, ecrevisseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fanfare gagne un mode differentiel avec prises finies.

### 28306 fanfaremarkkit

- Role : Fanfares de kiosque : marqueur et recherche rapide par empreinte pour la famille fanfare, acteur direct du volet 284.
- D : fanfarefoldkit, ecrevisseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fanfare gagne un mode differentiel avec empreintes stables.

### 28307 fanfareguardkit

- Role : Fanfares de kiosque : sentinelle a seuils avec reprise mesuree pour la famille fanfare, acteur direct du volet 284.
- D : fanfaremarkkit, ecrevisseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fanfare gagne un mode differentiel avec escalation encadree.

### 28308 fanfareledgerkit

- Role : Fanfares de kiosque : etat des evenements horodate pour la famille fanfare, acteur direct du volet 284.
- D : fanfareguardkit, ecrevisseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fanfare gagne un mode differentiel avec export nettoye.

### 28309 fanfaredrillkit

- Role : Fanfares de kiosque : exercice complet de bout en bout avec rapport pour la famille fanfare, acteur direct du volet 284.
- D : fanfareledgerkit, ecrevisseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, ferblantier, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille fanfare gagne un mode differentiel avec scenarios tournes.

### 28310 fanfareplankkit

- Role : Fanfares de kiosque : cadre de resultats planifies et revus pour la famille fanfare, acteur direct du volet 284.
- D : fanfaredrillkit, ecrevisseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fanfare gagne un mode differentiel avec jalons coches.

## Lot 2831 (Farines de moulin) (monolithes 28311 a 28320) —

### 28311 farinegatekit

- Role : Farines de moulin : porte d acces avec erreurs explicites et reprise a la barre pour la famille farine, acteur direct du volet 284.
- D : learningkit, effraiesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille farine gagne un mode differentiel avec permissions explicites.

### 28312 farinelogkit

- Role : Farines de moulin : journal avec rotation et lecture rejouable pour la famille farine, acteur direct du volet 284.
- D : farinegatekit, effraiesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille farine gagne un mode differentiel avec retention parametree.

### 28313 farinepickkit

- Role : Farines de moulin : echantillonneur selectif pondere pour la famille farine, acteur direct du volet 284.
- D : farinelogkit, effraiesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille farine gagne un mode differentiel avec poids ajustables.

### 28314 farinefoldkit

- Role : Farines de moulin : pliage de cas identiques avec consommation pour la famille farine, acteur direct du volet 284.
- D : farinepickkit, effraiesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille farine gagne un mode differentiel avec prises finies.

### 28315 farinemarkkit

- Role : Farines de moulin : marqueur et recherche rapide par empreinte pour la famille farine, acteur direct du volet 284.
- D : farinefoldkit, effraiesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille farine gagne un mode differentiel avec empreintes stables.

### 28316 farineguardkit

- Role : Farines de moulin : sentinelle a seuils avec reprise mesuree pour la famille farine, acteur direct du volet 284.
- D : farinemarkkit, effraiesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille farine gagne un mode differentiel avec escalation encadree.

### 28317 farineledgerkit

- Role : Farines de moulin : etat des evenements horodate pour la famille farine, acteur direct du volet 284.
- D : farineguardkit, effraiesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille farine gagne un mode differentiel avec export nettoye.

### 28318 farinedrillkit

- Role : Farines de moulin : exercice complet de bout en bout avec rapport pour la famille farine, acteur direct du volet 284.
- D : farineledgerkit, effraiesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, ferblantier, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille farine gagne un mode differentiel avec scenarios tournes.

### 28319 farineplankkit

- Role : Farines de moulin : cadre de resultats planifies et revus pour la famille farine, acteur direct du volet 284.
- D : farinedrillkit, effraiesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille farine gagne un mode differentiel avec jalons coches.

### 28320 farinesealkit

- Role : Farines de moulin : registre canonique signe pour la famille farine, acteur direct du volet 284.
- D : farineplankkit, effraiesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille farine gagne un mode differentiel avec signature locale.

## Lot 2832 (Faucons de volerie) (monolithes 28321 a 28330) —

### 28321 fauconlogkit

- Role : Faucons de volerie : journal avec rotation et lecture rejouable pour la famille faucon, acteur direct du volet 284.
- D : learningkit, eglantinegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille faucon gagne un mode differentiel avec retention parametree.

### 28322 fauconpickkit

- Role : Faucons de volerie : echantillonneur selectif pondere pour la famille faucon, acteur direct du volet 284.
- D : fauconlogkit, eglantinegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille faucon gagne un mode differentiel avec poids ajustables.

### 28323 fauconfoldkit

- Role : Faucons de volerie : pliage de cas identiques avec consommation pour la famille faucon, acteur direct du volet 284.
- D : fauconpickkit, eglantinegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille faucon gagne un mode differentiel avec prises finies.

### 28324 fauconmarkkit

- Role : Faucons de volerie : marqueur et recherche rapide par empreinte pour la famille faucon, acteur direct du volet 284.
- D : fauconfoldkit, eglantinegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille faucon gagne un mode differentiel avec empreintes stables.

### 28325 fauconguardkit

- Role : Faucons de volerie : sentinelle a seuils avec reprise mesuree pour la famille faucon, acteur direct du volet 284.
- D : fauconmarkkit, eglantinegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille faucon gagne un mode differentiel avec escalation encadree.

### 28326 fauconledgerkit

- Role : Faucons de volerie : etat des evenements horodate pour la famille faucon, acteur direct du volet 284.
- D : fauconguardkit, eglantinegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille faucon gagne un mode differentiel avec export nettoye.

### 28327 faucondrillkit

- Role : Faucons de volerie : exercice complet de bout en bout avec rapport pour la famille faucon, acteur direct du volet 284.
- D : fauconledgerkit, eglantinegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, ferblantier, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille faucon gagne un mode differentiel avec scenarios tournes.

### 28328 fauconplankkit

- Role : Faucons de volerie : cadre de resultats planifies et revus pour la famille faucon, acteur direct du volet 284.
- D : faucondrillkit, eglantinegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille faucon gagne un mode differentiel avec jalons coches.

### 28329 fauconsealkit

- Role : Faucons de volerie : registre canonique signe pour la famille faucon, acteur direct du volet 284.
- D : fauconplankkit, eglantinegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille faucon gagne un mode differentiel avec signature locale.

### 28330 faucongatekit

- Role : Faucons de volerie : porte d acces avec erreurs explicites et reprise a la barre pour la famille faucon, acteur direct du volet 284.
- D : fauconsealkit, eglantinegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille faucon gagne un mode differentiel avec permissions explicites.

## Lot 2833 (Faveurs de cour) (monolithes 28331 a 28340) —

### 28331 faveurpickkit

- Role : Faveurs de cour : echantillonneur selectif pondere pour la famille faveur, acteur direct du volet 284.
- D : learningkit, elevagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille faveur gagne un mode differentiel avec poids ajustables.

### 28332 faveurfoldkit

- Role : Faveurs de cour : pliage de cas identiques avec consommation pour la famille faveur, acteur direct du volet 284.
- D : faveurpickkit, elevagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille faveur gagne un mode differentiel avec prises finies.

### 28333 faveurmarkkit

- Role : Faveurs de cour : marqueur et recherche rapide par empreinte pour la famille faveur, acteur direct du volet 284.
- D : faveurfoldkit, elevagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille faveur gagne un mode differentiel avec empreintes stables.

### 28334 faveurguardkit

- Role : Faveurs de cour : sentinelle a seuils avec reprise mesuree pour la famille faveur, acteur direct du volet 284.
- D : faveurmarkkit, elevagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille faveur gagne un mode differentiel avec escalation encadree.

### 28335 faveurledgerkit

- Role : Faveurs de cour : etat des evenements horodate pour la famille faveur, acteur direct du volet 284.
- D : faveurguardkit, elevagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille faveur gagne un mode differentiel avec export nettoye.

### 28336 faveurdrillkit

- Role : Faveurs de cour : exercice complet de bout en bout avec rapport pour la famille faveur, acteur direct du volet 284.
- D : faveurledgerkit, elevagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, ferblantier, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille faveur gagne un mode differentiel avec scenarios tournes.

### 28337 faveurplankkit

- Role : Faveurs de cour : cadre de resultats planifies et revus pour la famille faveur, acteur direct du volet 284.
- D : faveurdrillkit, elevagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille faveur gagne un mode differentiel avec jalons coches.

### 28338 faveursealkit

- Role : Faveurs de cour : registre canonique signe pour la famille faveur, acteur direct du volet 284.
- D : faveurplankkit, elevagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille faveur gagne un mode differentiel avec signature locale.

### 28339 faveurgatekit

- Role : Faveurs de cour : porte d acces avec erreurs explicites et reprise a la barre pour la famille faveur, acteur direct du volet 284.
- D : faveursealkit, elevagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille faveur gagne un mode differentiel avec permissions explicites.

### 28340 faveurlogkit

- Role : Faveurs de cour : journal avec rotation et lecture rejouable pour la famille faveur, acteur direct du volet 284.
- D : faveurgatekit, elevagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille faveur gagne un mode differentiel avec retention parametree.

## Lot 2834 (Ferblantiers de chaudron) (monolithes 28341 a 28350) —

### 28341 ferblantierfoldkit

- Role : Ferblantiers de chaudron : pliage de cas identiques avec consommation pour la famille ferblantier, acteur direct du volet 284.
- D : learningkit, elixirpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ferblantier gagne un mode differentiel avec prises finies.

### 28342 ferblantiermarkkit

- Role : Ferblantiers de chaudron : marqueur et recherche rapide par empreinte pour la famille ferblantier, acteur direct du volet 284.
- D : ferblantierfoldkit, elixirpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ferblantier gagne un mode differentiel avec empreintes stables.

### 28343 ferblantierguardkit

- Role : Ferblantiers de chaudron : sentinelle a seuils avec reprise mesuree pour la famille ferblantier, acteur direct du volet 284.
- D : ferblantiermarkkit, elixirpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ferblantier gagne un mode differentiel avec escalation encadree.

### 28344 ferblantierledgerkit

- Role : Ferblantiers de chaudron : etat des evenements horodate pour la famille ferblantier, acteur direct du volet 284.
- D : ferblantierguardkit, elixirpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ferblantier gagne un mode differentiel avec export nettoye.

### 28345 ferblantierdrillkit

- Role : Ferblantiers de chaudron : exercice complet de bout en bout avec rapport pour la famille ferblantier, acteur direct du volet 284.
- D : ferblantierledgerkit, elixirpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, ferblantier, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille ferblantier gagne un mode differentiel avec scenarios tournes.

### 28346 ferblantierplankkit

- Role : Ferblantiers de chaudron : cadre de resultats planifies et revus pour la famille ferblantier, acteur direct du volet 284.
- D : ferblantierdrillkit, elixirpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ferblantier gagne un mode differentiel avec jalons coches.

### 28347 ferblantiersealkit

- Role : Ferblantiers de chaudron : registre canonique signe pour la famille ferblantier, acteur direct du volet 284.
- D : ferblantierplankkit, elixirpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ferblantier gagne un mode differentiel avec signature locale.

### 28348 ferblantiergatekit

- Role : Ferblantiers de chaudron : porte d acces avec erreurs explicites et reprise a la barre pour la famille ferblantier, acteur direct du volet 284.
- D : ferblantiersealkit, elixirpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ferblantier gagne un mode differentiel avec permissions explicites.

### 28349 ferblantierlogkit

- Role : Ferblantiers de chaudron : journal avec rotation et lecture rejouable pour la famille ferblantier, acteur direct du volet 284.
- D : ferblantiergatekit, elixirpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ferblantier gagne un mode differentiel avec retention parametree.

### 28350 ferblantierpickkit

- Role : Ferblantiers de chaudron : echantillonneur selectif pondere pour la famille ferblantier, acteur direct du volet 284.
- D : ferblantierlogkit, elixirpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ferblantier gagne un mode differentiel avec poids ajustables.

## Lot 2835 (Figues de sechoir) (monolithes 28351 a 28360) —

### 28351 figuemarkkit

- Role : Figues de sechoir : marqueur et recherche rapide par empreinte pour la famille figue, acteur direct du volet 284.
- D : learningkit, elzevirfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille figue gagne un mode differentiel avec empreintes stables.

### 28352 figueguardkit

- Role : Figues de sechoir : sentinelle a seuils avec reprise mesuree pour la famille figue, acteur direct du volet 284.
- D : figuemarkkit, elzevirfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille figue gagne un mode differentiel avec escalation encadree.

### 28353 figueledgerkit

- Role : Figues de sechoir : etat des evenements horodate pour la famille figue, acteur direct du volet 284.
- D : figueguardkit, elzevirfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille figue gagne un mode differentiel avec export nettoye.

### 28354 figuedrillkit

- Role : Figues de sechoir : exercice complet de bout en bout avec rapport pour la famille figue, acteur direct du volet 284.
- D : figueledgerkit, elzevirfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, ferblantier, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille figue gagne un mode differentiel avec scenarios tournes.

### 28355 figueplankkit

- Role : Figues de sechoir : cadre de resultats planifies et revus pour la famille figue, acteur direct du volet 284.
- D : figuedrillkit, elzevirfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille figue gagne un mode differentiel avec jalons coches.

### 28356 figuesealkit

- Role : Figues de sechoir : registre canonique signe pour la famille figue, acteur direct du volet 284.
- D : figueplankkit, elzevirfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille figue gagne un mode differentiel avec signature locale.

### 28357 figuegatekit

- Role : Figues de sechoir : porte d acces avec erreurs explicites et reprise a la barre pour la famille figue, acteur direct du volet 284.
- D : figuesealkit, elzevirfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille figue gagne un mode differentiel avec permissions explicites.

### 28358 figuelogkit

- Role : Figues de sechoir : journal avec rotation et lecture rejouable pour la famille figue, acteur direct du volet 284.
- D : figuegatekit, elzevirfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille figue gagne un mode differentiel avec retention parametree.

### 28359 figuepickkit

- Role : Figues de sechoir : echantillonneur selectif pondere pour la famille figue, acteur direct du volet 284.
- D : figuelogkit, elzevirfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille figue gagne un mode differentiel avec poids ajustables.

### 28360 figuefoldkit

- Role : Figues de sechoir : pliage de cas identiques avec consommation pour la famille figue, acteur direct du volet 284.
- D : figuepickkit, elzevirfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille figue gagne un mode differentiel avec prises finies.

## Lot 2836 (Filatures de biais) (monolithes 28361 a 28370) —

### 28361 filatureguardkit

- Role : Filatures de biais : sentinelle a seuils avec reprise mesuree pour la famille filature, acteur direct du volet 284.
- D : learningkit, emeraudemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille filature gagne un mode differentiel avec escalation encadree.

### 28362 filatureledgerkit

- Role : Filatures de biais : etat des evenements horodate pour la famille filature, acteur direct du volet 284.
- D : filatureguardkit, emeraudemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille filature gagne un mode differentiel avec export nettoye.

### 28363 filaturedrillkit

- Role : Filatures de biais : exercice complet de bout en bout avec rapport pour la famille filature, acteur direct du volet 284.
- D : filatureledgerkit, emeraudemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, ferblantier, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille filature gagne un mode differentiel avec scenarios tournes.

### 28364 filatureplankkit

- Role : Filatures de biais : cadre de resultats planifies et revus pour la famille filature, acteur direct du volet 284.
- D : filaturedrillkit, emeraudemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille filature gagne un mode differentiel avec jalons coches.

### 28365 filaturesealkit

- Role : Filatures de biais : registre canonique signe pour la famille filature, acteur direct du volet 284.
- D : filatureplankkit, emeraudemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille filature gagne un mode differentiel avec signature locale.

### 28366 filaturegatekit

- Role : Filatures de biais : porte d acces avec erreurs explicites et reprise a la barre pour la famille filature, acteur direct du volet 284.
- D : filaturesealkit, emeraudemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille filature gagne un mode differentiel avec permissions explicites.

### 28367 filaturelogkit

- Role : Filatures de biais : journal avec rotation et lecture rejouable pour la famille filature, acteur direct du volet 284.
- D : filaturegatekit, emeraudemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille filature gagne un mode differentiel avec retention parametree.

### 28368 filaturepickkit

- Role : Filatures de biais : echantillonneur selectif pondere pour la famille filature, acteur direct du volet 284.
- D : filaturelogkit, emeraudemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille filature gagne un mode differentiel avec poids ajustables.

### 28369 filaturefoldkit

- Role : Filatures de biais : pliage de cas identiques avec consommation pour la famille filature, acteur direct du volet 284.
- D : filaturepickkit, emeraudemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille filature gagne un mode differentiel avec prises finies.

### 28370 filaturemarkkit

- Role : Filatures de biais : marqueur et recherche rapide par empreinte pour la famille filature, acteur direct du volet 284.
- D : filaturefoldkit, emeraudemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille filature gagne un mode differentiel avec empreintes stables.

## Lot 2837 (Flammes de forge) (monolithes 28371 a 28380) —

### 28371 flammeledgerkit

- Role : Flammes de forge : etat des evenements horodate pour la famille flamme, acteur direct du volet 284.
- D : learningkit, emouchetguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille flamme gagne un mode differentiel avec export nettoye.

### 28372 flammedrillkit

- Role : Flammes de forge : exercice complet de bout en bout avec rapport pour la famille flamme, acteur direct du volet 284.
- D : flammeledgerkit, emouchetguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, ferblantier, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille flamme gagne un mode differentiel avec scenarios tournes.

### 28373 flammeplankkit

- Role : Flammes de forge : cadre de resultats planifies et revus pour la famille flamme, acteur direct du volet 284.
- D : flammedrillkit, emouchetguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille flamme gagne un mode differentiel avec jalons coches.

### 28374 flammesealkit

- Role : Flammes de forge : registre canonique signe pour la famille flamme, acteur direct du volet 284.
- D : flammeplankkit, emouchetguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille flamme gagne un mode differentiel avec signature locale.

### 28375 flammegatekit

- Role : Flammes de forge : porte d acces avec erreurs explicites et reprise a la barre pour la famille flamme, acteur direct du volet 284.
- D : flammesealkit, emouchetguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille flamme gagne un mode differentiel avec permissions explicites.

### 28376 flammelogkit

- Role : Flammes de forge : journal avec rotation et lecture rejouable pour la famille flamme, acteur direct du volet 284.
- D : flammegatekit, emouchetguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille flamme gagne un mode differentiel avec retention parametree.

### 28377 flammepickkit

- Role : Flammes de forge : echantillonneur selectif pondere pour la famille flamme, acteur direct du volet 284.
- D : flammelogkit, emouchetguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille flamme gagne un mode differentiel avec poids ajustables.

### 28378 flammefoldkit

- Role : Flammes de forge : pliage de cas identiques avec consommation pour la famille flamme, acteur direct du volet 284.
- D : flammepickkit, emouchetguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille flamme gagne un mode differentiel avec prises finies.

### 28379 flammemarkkit

- Role : Flammes de forge : marqueur et recherche rapide par empreinte pour la famille flamme, acteur direct du volet 284.
- D : flammefoldkit, emouchetguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille flamme gagne un mode differentiel avec empreintes stables.

### 28380 flammeguardkit

- Role : Flammes de forge : sentinelle a seuils avec reprise mesuree pour la famille flamme, acteur direct du volet 284.
- D : flammemarkkit, emouchetguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille flamme gagne un mode differentiel avec escalation encadree.

## Lot 2838 (Forgerons de forge de village) (monolithes 28381 a 28390) —

### 28381 forgerondrillkit

- Role : Forgerons de forge de village : exercice complet de bout en bout avec rapport pour la famille forgeron, acteur direct du volet 284.
- D : learningkit, enclumeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, ferblantier, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille forgeron gagne un mode differentiel avec scenarios tournes.

### 28382 forgeronplankkit

- Role : Forgerons de forge de village : cadre de resultats planifies et revus pour la famille forgeron, acteur direct du volet 284.
- D : forgerondrillkit, enclumeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille forgeron gagne un mode differentiel avec jalons coches.

### 28383 forgeronsealkit

- Role : Forgerons de forge de village : registre canonique signe pour la famille forgeron, acteur direct du volet 284.
- D : forgeronplankkit, enclumeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille forgeron gagne un mode differentiel avec signature locale.

### 28384 forgerongatekit

- Role : Forgerons de forge de village : porte d acces avec erreurs explicites et reprise a la barre pour la famille forgeron, acteur direct du volet 284.
- D : forgeronsealkit, enclumeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille forgeron gagne un mode differentiel avec permissions explicites.

### 28385 forgeronlogkit

- Role : Forgerons de forge de village : journal avec rotation et lecture rejouable pour la famille forgeron, acteur direct du volet 284.
- D : forgerongatekit, enclumeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille forgeron gagne un mode differentiel avec retention parametree.

### 28386 forgeronpickkit

- Role : Forgerons de forge de village : echantillonneur selectif pondere pour la famille forgeron, acteur direct du volet 284.
- D : forgeronlogkit, enclumeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille forgeron gagne un mode differentiel avec poids ajustables.

### 28387 forgeronfoldkit

- Role : Forgerons de forge de village : pliage de cas identiques avec consommation pour la famille forgeron, acteur direct du volet 284.
- D : forgeronpickkit, enclumeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille forgeron gagne un mode differentiel avec prises finies.

### 28388 forgeronmarkkit

- Role : Forgerons de forge de village : marqueur et recherche rapide par empreinte pour la famille forgeron, acteur direct du volet 284.
- D : forgeronfoldkit, enclumeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille forgeron gagne un mode differentiel avec empreintes stables.

### 28389 forgeronguardkit

- Role : Forgerons de forge de village : sentinelle a seuils avec reprise mesuree pour la famille forgeron, acteur direct du volet 284.
- D : forgeronmarkkit, enclumeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille forgeron gagne un mode differentiel avec escalation encadree.

### 28390 forgeronledgerkit

- Role : Forgerons de forge de village : etat des evenements horodate pour la famille forgeron, acteur direct du volet 284.
- D : forgeronguardkit, enclumeledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille forgeron gagne un mode differentiel avec export nettoye.

## Lot 2839 (Fougeraies de sous bois) (monolithes 28391 a 28400) —

### 28391 fougeraieplankkit

- Role : Fougeraies de sous bois : cadre de resultats planifies et revus pour la famille fougeraie, acteur direct du volet 284.
- D : learningkit, engouleventdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fougeraie gagne un mode differentiel avec jalons coches.

### 28392 fougeraiesealkit

- Role : Fougeraies de sous bois : registre canonique signe pour la famille fougeraie, acteur direct du volet 284.
- D : fougeraieplankkit, engouleventdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fougeraie gagne un mode differentiel avec signature locale.

### 28393 fougeraiegatekit

- Role : Fougeraies de sous bois : porte d acces avec erreurs explicites et reprise a la barre pour la famille fougeraie, acteur direct du volet 284.
- D : fougeraiesealkit, engouleventdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fougeraie gagne un mode differentiel avec permissions explicites.

### 28394 fougeraielogkit

- Role : Fougeraies de sous bois : journal avec rotation et lecture rejouable pour la famille fougeraie, acteur direct du volet 284.
- D : fougeraiegatekit, engouleventdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fougeraie gagne un mode differentiel avec retention parametree.

### 28395 fougeraiepickkit

- Role : Fougeraies de sous bois : echantillonneur selectif pondere pour la famille fougeraie, acteur direct du volet 284.
- D : fougeraielogkit, engouleventdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fougeraie gagne un mode differentiel avec poids ajustables.

### 28396 fougeraiefoldkit

- Role : Fougeraies de sous bois : pliage de cas identiques avec consommation pour la famille fougeraie, acteur direct du volet 284.
- D : fougeraiepickkit, engouleventdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fougeraie gagne un mode differentiel avec prises finies.

### 28397 fougeraiemarkkit

- Role : Fougeraies de sous bois : marqueur et recherche rapide par empreinte pour la famille fougeraie, acteur direct du volet 284.
- D : fougeraiefoldkit, engouleventdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fougeraie gagne un mode differentiel avec empreintes stables.

### 28398 fougeraieguardkit

- Role : Fougeraies de sous bois : sentinelle a seuils avec reprise mesuree pour la famille fougeraie, acteur direct du volet 284.
- D : fougeraiemarkkit, engouleventdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fougeraie gagne un mode differentiel avec escalation encadree.

### 28399 fougeraieledgerkit

- Role : Fougeraies de sous bois : etat des evenements horodate pour la famille fougeraie, acteur direct du volet 284.
- D : fougeraieguardkit, engouleventdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, ferblantier, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fougeraie gagne un mode differentiel avec export nettoye.

### 28400 fougeraiedrillkit

- Role : Fougeraies de sous bois : exercice complet de bout en bout avec rapport pour la famille fougeraie, acteur direct du volet 284.
- D : fougeraieledgerkit, engouleventdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, ferblantier, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille fougeraie gagne un mode differentiel avec scenarios tournes.  
Fin du volet 284 (28301 a 28400).
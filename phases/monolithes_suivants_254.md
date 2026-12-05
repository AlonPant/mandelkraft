# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 254 (25301 a 25400)

Volet 254 : 100 monolithes numerotes de 25301 a 25400, dependances et noms verifies mecaniquement contre les volets 1 a 253 (volets 1 a 253), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 253, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 25400.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 253 issus des canvases livres, ranges de 2530 a 2540 avec rappel des volets 1 a 253 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

coupe|Coupes de tonnelier  
creme|Cremes de patissier  
etang|Etangs de lavoir  
fagot|Fagots de ramoneur  
fregate|Fregates de course  
gourbi|Gourbis de brousse  
gousse|Gousses de vanille  
grain|Grains de semence  
greffe|Greffes de palais  
hameau|Hameaux de canton

## Lot 2530 (Coupes de tonnelier) (monolithes 25301 a 25310) —

### 25301 coupesealkit

- Role : Coupes de tonnelier : registre canonique signe pour la famille coupe, acteur direct du volet 254.
- D : learningkit, cacheplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille coupe gagne un mode differentiel avec signature locale.

### 25302 coupegatekit

- Role : Coupes de tonnelier : porte d acces avec erreurs explicites et reprise a la barre pour la famille coupe, acteur direct du volet 254.
- D : coupesealkit, cacheplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille coupe gagne un mode differentiel avec permissions explicites.

### 25303 coupelogkit

- Role : Coupes de tonnelier : journal avec rotation et lecture rejouable pour la famille coupe, acteur direct du volet 254.
- D : coupegatekit, cacheplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille coupe gagne un mode differentiel avec retention parametree.

### 25304 coupepickkit

- Role : Coupes de tonnelier : echantillonneur selectif pondere pour la famille coupe, acteur direct du volet 254.
- D : coupelogkit, cacheplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille coupe gagne un mode differentiel avec poids ajustables.

### 25305 coupefoldkit

- Role : Coupes de tonnelier : pliage de cas identiques avec consommation pour la famille coupe, acteur direct du volet 254.
- D : coupepickkit, cacheplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille coupe gagne un mode differentiel avec prises finies.

### 25306 coupemarkkit

- Role : Coupes de tonnelier : marqueur et recherche rapide par empreinte pour la famille coupe, acteur direct du volet 254.
- D : coupefoldkit, cacheplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille coupe gagne un mode differentiel avec empreintes stables.

### 25307 coupeguardkit

- Role : Coupes de tonnelier : sentinelle a seuils avec reprise mesuree pour la famille coupe, acteur direct du volet 254.
- D : coupemarkkit, cacheplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille coupe gagne un mode differentiel avec escalation encadree.

### 25308 coupeledgerkit

- Role : Coupes de tonnelier : etat des evenements horodate pour la famille coupe, acteur direct du volet 254.
- D : coupeguardkit, cacheplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille coupe gagne un mode differentiel avec export nettoye.

### 25309 coupedrillkit

- Role : Coupes de tonnelier : exercice complet de bout en bout avec rapport pour la famille coupe, acteur direct du volet 254.
- D : coupeledgerkit, cacheplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille coupe gagne un mode differentiel avec scenarios tournes.

### 25310 coupeplankkit

- Role : Coupes de tonnelier : cadre de resultats planifies et revus pour la famille coupe, acteur direct du volet 254.
- D : coupedrillkit, cacheplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille coupe gagne un mode differentiel avec jalons coches.

## Lot 2531 (Cremes de patissier) (monolithes 25311 a 25320) —

### 25311 cremegatekit

- Role : Cremes de patissier : porte d acces avec erreurs explicites et reprise a la barre pour la famille creme, acteur direct du volet 254.
- D : learningkit, canonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille creme gagne un mode differentiel avec permissions explicites.

### 25312 cremelogkit

- Role : Cremes de patissier : journal avec rotation et lecture rejouable pour la famille creme, acteur direct du volet 254.
- D : cremegatekit, canonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille creme gagne un mode differentiel avec retention parametree.

### 25313 cremepickkit

- Role : Cremes de patissier : echantillonneur selectif pondere pour la famille creme, acteur direct du volet 254.
- D : cremelogkit, canonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille creme gagne un mode differentiel avec poids ajustables.

### 25314 cremefoldkit

- Role : Cremes de patissier : pliage de cas identiques avec consommation pour la famille creme, acteur direct du volet 254.
- D : cremepickkit, canonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille creme gagne un mode differentiel avec prises finies.

### 25315 crememarkkit

- Role : Cremes de patissier : marqueur et recherche rapide par empreinte pour la famille creme, acteur direct du volet 254.
- D : cremefoldkit, canonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille creme gagne un mode differentiel avec empreintes stables.

### 25316 cremeguardkit

- Role : Cremes de patissier : sentinelle a seuils avec reprise mesuree pour la famille creme, acteur direct du volet 254.
- D : crememarkkit, canonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille creme gagne un mode differentiel avec escalation encadree.

### 25317 cremeledgerkit

- Role : Cremes de patissier : etat des evenements horodate pour la famille creme, acteur direct du volet 254.
- D : cremeguardkit, canonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille creme gagne un mode differentiel avec export nettoye.

### 25318 cremedrillkit

- Role : Cremes de patissier : exercice complet de bout en bout avec rapport pour la famille creme, acteur direct du volet 254.
- D : cremeledgerkit, canonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille creme gagne un mode differentiel avec scenarios tournes.

### 25319 cremeplankkit

- Role : Cremes de patissier : cadre de resultats planifies et revus pour la famille creme, acteur direct du volet 254.
- D : cremedrillkit, canonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille creme gagne un mode differentiel avec jalons coches.

### 25320 cremesealkit

- Role : Cremes de patissier : registre canonique signe pour la famille creme, acteur direct du volet 254.
- D : cremeplankkit, canonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille creme gagne un mode differentiel avec signature locale.

## Lot 2532 (Etangs de lavoir) (monolithes 25321 a 25330) —

### 25321 etanglogkit

- Role : Etangs de lavoir : journal avec rotation et lecture rejouable pour la famille etang, acteur direct du volet 254.
- D : learningkit, cargogatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille etang gagne un mode differentiel avec retention parametree.

### 25322 etangpickkit

- Role : Etangs de lavoir : echantillonneur selectif pondere pour la famille etang, acteur direct du volet 254.
- D : etanglogkit, cargogatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille etang gagne un mode differentiel avec poids ajustables.

### 25323 etangfoldkit

- Role : Etangs de lavoir : pliage de cas identiques avec consommation pour la famille etang, acteur direct du volet 254.
- D : etangpickkit, cargogatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille etang gagne un mode differentiel avec prises finies.

### 25324 etangmarkkit

- Role : Etangs de lavoir : marqueur et recherche rapide par empreinte pour la famille etang, acteur direct du volet 254.
- D : etangfoldkit, cargogatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille etang gagne un mode differentiel avec empreintes stables.

### 25325 etangguardkit

- Role : Etangs de lavoir : sentinelle a seuils avec reprise mesuree pour la famille etang, acteur direct du volet 254.
- D : etangmarkkit, cargogatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille etang gagne un mode differentiel avec escalation encadree.

### 25326 etangledgerkit

- Role : Etangs de lavoir : etat des evenements horodate pour la famille etang, acteur direct du volet 254.
- D : etangguardkit, cargogatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille etang gagne un mode differentiel avec export nettoye.

### 25327 etangdrillkit

- Role : Etangs de lavoir : exercice complet de bout en bout avec rapport pour la famille etang, acteur direct du volet 254.
- D : etangledgerkit, cargogatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille etang gagne un mode differentiel avec scenarios tournes.

### 25328 etangplankkit

- Role : Etangs de lavoir : cadre de resultats planifies et revus pour la famille etang, acteur direct du volet 254.
- D : etangdrillkit, cargogatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille etang gagne un mode differentiel avec jalons coches.

### 25329 etangsealkit

- Role : Etangs de lavoir : registre canonique signe pour la famille etang, acteur direct du volet 254.
- D : etangplankkit, cargogatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille etang gagne un mode differentiel avec signature locale.

### 25330 etanggatekit

- Role : Etangs de lavoir : porte d acces avec erreurs explicites et reprise a la barre pour la famille etang, acteur direct du volet 254.
- D : etangsealkit, cargogatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille etang gagne un mode differentiel avec permissions explicites.

## Lot 2533 (Fagots de ramoneur) (monolithes 25331 a 25340) —

### 25331 fagotpickkit

- Role : Fagots de ramoneur : echantillonneur selectif pondere pour la famille fagot, acteur direct du volet 254.
- D : learningkit, cartelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fagot gagne un mode differentiel avec poids ajustables.

### 25332 fagotfoldkit

- Role : Fagots de ramoneur : pliage de cas identiques avec consommation pour la famille fagot, acteur direct du volet 254.
- D : fagotpickkit, cartelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fagot gagne un mode differentiel avec prises finies.

### 25333 fagotmarkkit

- Role : Fagots de ramoneur : marqueur et recherche rapide par empreinte pour la famille fagot, acteur direct du volet 254.
- D : fagotfoldkit, cartelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fagot gagne un mode differentiel avec empreintes stables.

### 25334 fagotguardkit

- Role : Fagots de ramoneur : sentinelle a seuils avec reprise mesuree pour la famille fagot, acteur direct du volet 254.
- D : fagotmarkkit, cartelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fagot gagne un mode differentiel avec escalation encadree.

### 25335 fagotledgerkit

- Role : Fagots de ramoneur : etat des evenements horodate pour la famille fagot, acteur direct du volet 254.
- D : fagotguardkit, cartelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fagot gagne un mode differentiel avec export nettoye.

### 25336 fagotdrillkit

- Role : Fagots de ramoneur : exercice complet de bout en bout avec rapport pour la famille fagot, acteur direct du volet 254.
- D : fagotledgerkit, cartelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille fagot gagne un mode differentiel avec scenarios tournes.

### 25337 fagotplankkit

- Role : Fagots de ramoneur : cadre de resultats planifies et revus pour la famille fagot, acteur direct du volet 254.
- D : fagotdrillkit, cartelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fagot gagne un mode differentiel avec jalons coches.

### 25338 fagotsealkit

- Role : Fagots de ramoneur : registre canonique signe pour la famille fagot, acteur direct du volet 254.
- D : fagotplankkit, cartelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fagot gagne un mode differentiel avec signature locale.

### 25339 fagotgatekit

- Role : Fagots de ramoneur : porte d acces avec erreurs explicites et reprise a la barre pour la famille fagot, acteur direct du volet 254.
- D : fagotsealkit, cartelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fagot gagne un mode differentiel avec permissions explicites.

### 25340 fagotlogkit

- Role : Fagots de ramoneur : journal avec rotation et lecture rejouable pour la famille fagot, acteur direct du volet 254.
- D : fagotgatekit, cartelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fagot gagne un mode differentiel avec retention parametree.

## Lot 2534 (Fregates de course) (monolithes 25341 a 25350) —

### 25341 fregatefoldkit

- Role : Fregates de course : pliage de cas identiques avec consommation pour la famille fregate, acteur direct du volet 254.
- D : learningkit, cassettepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fregate gagne un mode differentiel avec prises finies.

### 25342 fregatemarkkit

- Role : Fregates de course : marqueur et recherche rapide par empreinte pour la famille fregate, acteur direct du volet 254.
- D : fregatefoldkit, cassettepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fregate gagne un mode differentiel avec empreintes stables.

### 25343 fregateguardkit

- Role : Fregates de course : sentinelle a seuils avec reprise mesuree pour la famille fregate, acteur direct du volet 254.
- D : fregatemarkkit, cassettepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fregate gagne un mode differentiel avec escalation encadree.

### 25344 fregateledgerkit

- Role : Fregates de course : etat des evenements horodate pour la famille fregate, acteur direct du volet 254.
- D : fregateguardkit, cassettepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fregate gagne un mode differentiel avec export nettoye.

### 25345 fregatedrillkit

- Role : Fregates de course : exercice complet de bout en bout avec rapport pour la famille fregate, acteur direct du volet 254.
- D : fregateledgerkit, cassettepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille fregate gagne un mode differentiel avec scenarios tournes.

### 25346 fregateplankkit

- Role : Fregates de course : cadre de resultats planifies et revus pour la famille fregate, acteur direct du volet 254.
- D : fregatedrillkit, cassettepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fregate gagne un mode differentiel avec jalons coches.

### 25347 fregatesealkit

- Role : Fregates de course : registre canonique signe pour la famille fregate, acteur direct du volet 254.
- D : fregateplankkit, cassettepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fregate gagne un mode differentiel avec signature locale.

### 25348 fregategatekit

- Role : Fregates de course : porte d acces avec erreurs explicites et reprise a la barre pour la famille fregate, acteur direct du volet 254.
- D : fregatesealkit, cassettepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fregate gagne un mode differentiel avec permissions explicites.

### 25349 fregatelogkit

- Role : Fregates de course : journal avec rotation et lecture rejouable pour la famille fregate, acteur direct du volet 254.
- D : fregategatekit, cassettepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fregate gagne un mode differentiel avec retention parametree.

### 25350 fregatepickkit

- Role : Fregates de course : echantillonneur selectif pondere pour la famille fregate, acteur direct du volet 254.
- D : fregatelogkit, cassettepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fregate gagne un mode differentiel avec poids ajustables.

## Lot 2535 (Gourbis de brousse) (monolithes 25351 a 25360) —

### 25351 gourbimarkkit

- Role : Gourbis de brousse : marqueur et recherche rapide par empreinte pour la famille gourbi, acteur direct du volet 254.
- D : learningkit, chainefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gourbi gagne un mode differentiel avec empreintes stables.

### 25352 gourbiguardkit

- Role : Gourbis de brousse : sentinelle a seuils avec reprise mesuree pour la famille gourbi, acteur direct du volet 254.
- D : gourbimarkkit, chainefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gourbi gagne un mode differentiel avec escalation encadree.

### 25353 gourbiledgerkit

- Role : Gourbis de brousse : etat des evenements horodate pour la famille gourbi, acteur direct du volet 254.
- D : gourbiguardkit, chainefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gourbi gagne un mode differentiel avec export nettoye.

### 25354 gourbidrillkit

- Role : Gourbis de brousse : exercice complet de bout en bout avec rapport pour la famille gourbi, acteur direct du volet 254.
- D : gourbiledgerkit, chainefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille gourbi gagne un mode differentiel avec scenarios tournes.

### 25355 gourbiplankkit

- Role : Gourbis de brousse : cadre de resultats planifies et revus pour la famille gourbi, acteur direct du volet 254.
- D : gourbidrillkit, chainefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gourbi gagne un mode differentiel avec jalons coches.

### 25356 gourbisealkit

- Role : Gourbis de brousse : registre canonique signe pour la famille gourbi, acteur direct du volet 254.
- D : gourbiplankkit, chainefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gourbi gagne un mode differentiel avec signature locale.

### 25357 gourbigatekit

- Role : Gourbis de brousse : porte d acces avec erreurs explicites et reprise a la barre pour la famille gourbi, acteur direct du volet 254.
- D : gourbisealkit, chainefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gourbi gagne un mode differentiel avec permissions explicites.

### 25358 gourbilogkit

- Role : Gourbis de brousse : journal avec rotation et lecture rejouable pour la famille gourbi, acteur direct du volet 254.
- D : gourbigatekit, chainefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gourbi gagne un mode differentiel avec retention parametree.

### 25359 gourbipickkit

- Role : Gourbis de brousse : echantillonneur selectif pondere pour la famille gourbi, acteur direct du volet 254.
- D : gourbilogkit, chainefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gourbi gagne un mode differentiel avec poids ajustables.

### 25360 gourbifoldkit

- Role : Gourbis de brousse : pliage de cas identiques avec consommation pour la famille gourbi, acteur direct du volet 254.
- D : gourbipickkit, chainefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gourbi gagne un mode differentiel avec prises finies.

## Lot 2536 (Gousses de vanille) (monolithes 25361 a 25370) —

### 25361 gousseguardkit

- Role : Gousses de vanille : sentinelle a seuils avec reprise mesuree pour la famille gousse, acteur direct du volet 254.
- D : learningkit, chenemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gousse gagne un mode differentiel avec escalation encadree.

### 25362 gousseledgerkit

- Role : Gousses de vanille : etat des evenements horodate pour la famille gousse, acteur direct du volet 254.
- D : gousseguardkit, chenemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gousse gagne un mode differentiel avec export nettoye.

### 25363 goussedrillkit

- Role : Gousses de vanille : exercice complet de bout en bout avec rapport pour la famille gousse, acteur direct du volet 254.
- D : gousseledgerkit, chenemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille gousse gagne un mode differentiel avec scenarios tournes.

### 25364 gousseplankkit

- Role : Gousses de vanille : cadre de resultats planifies et revus pour la famille gousse, acteur direct du volet 254.
- D : goussedrillkit, chenemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gousse gagne un mode differentiel avec jalons coches.

### 25365 goussesealkit

- Role : Gousses de vanille : registre canonique signe pour la famille gousse, acteur direct du volet 254.
- D : gousseplankkit, chenemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gousse gagne un mode differentiel avec signature locale.

### 25366 goussegatekit

- Role : Gousses de vanille : porte d acces avec erreurs explicites et reprise a la barre pour la famille gousse, acteur direct du volet 254.
- D : goussesealkit, chenemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gousse gagne un mode differentiel avec permissions explicites.

### 25367 gousselogkit

- Role : Gousses de vanille : journal avec rotation et lecture rejouable pour la famille gousse, acteur direct du volet 254.
- D : goussegatekit, chenemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gousse gagne un mode differentiel avec retention parametree.

### 25368 goussepickkit

- Role : Gousses de vanille : echantillonneur selectif pondere pour la famille gousse, acteur direct du volet 254.
- D : gousselogkit, chenemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gousse gagne un mode differentiel avec poids ajustables.

### 25369 goussefoldkit

- Role : Gousses de vanille : pliage de cas identiques avec consommation pour la famille gousse, acteur direct du volet 254.
- D : goussepickkit, chenemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gousse gagne un mode differentiel avec prises finies.

### 25370 goussemarkkit

- Role : Gousses de vanille : marqueur et recherche rapide par empreinte pour la famille gousse, acteur direct du volet 254.
- D : goussefoldkit, chenemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille gousse gagne un mode differentiel avec empreintes stables.

## Lot 2537 (Grains de semence) (monolithes 25371 a 25380) —

### 25371 grainledgerkit

- Role : Grains de semence : etat des evenements horodate pour la famille grain, acteur direct du volet 254.
- D : learningkit, chenilguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grain gagne un mode differentiel avec export nettoye.

### 25372 graindrillkit

- Role : Grains de semence : exercice complet de bout en bout avec rapport pour la famille grain, acteur direct du volet 254.
- D : grainledgerkit, chenilguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille grain gagne un mode differentiel avec scenarios tournes.

### 25373 grainplankkit

- Role : Grains de semence : cadre de resultats planifies et revus pour la famille grain, acteur direct du volet 254.
- D : graindrillkit, chenilguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grain gagne un mode differentiel avec jalons coches.

### 25374 grainsealkit

- Role : Grains de semence : registre canonique signe pour la famille grain, acteur direct du volet 254.
- D : grainplankkit, chenilguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grain gagne un mode differentiel avec signature locale.

### 25375 graingatekit

- Role : Grains de semence : porte d acces avec erreurs explicites et reprise a la barre pour la famille grain, acteur direct du volet 254.
- D : grainsealkit, chenilguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grain gagne un mode differentiel avec permissions explicites.

### 25376 grainlogkit

- Role : Grains de semence : journal avec rotation et lecture rejouable pour la famille grain, acteur direct du volet 254.
- D : graingatekit, chenilguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grain gagne un mode differentiel avec retention parametree.

### 25377 grainpickkit

- Role : Grains de semence : echantillonneur selectif pondere pour la famille grain, acteur direct du volet 254.
- D : grainlogkit, chenilguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grain gagne un mode differentiel avec poids ajustables.

### 25378 grainfoldkit

- Role : Grains de semence : pliage de cas identiques avec consommation pour la famille grain, acteur direct du volet 254.
- D : grainpickkit, chenilguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grain gagne un mode differentiel avec prises finies.

### 25379 grainmarkkit

- Role : Grains de semence : marqueur et recherche rapide par empreinte pour la famille grain, acteur direct du volet 254.
- D : grainfoldkit, chenilguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grain gagne un mode differentiel avec empreintes stables.

### 25380 grainguardkit

- Role : Grains de semence : sentinelle a seuils avec reprise mesuree pour la famille grain, acteur direct du volet 254.
- D : grainmarkkit, chenilguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille grain gagne un mode differentiel avec escalation encadree.

## Lot 2538 (Greffes de palais) (monolithes 25381 a 25390) —

### 25381 greffedrillkit

- Role : Greffes de palais : exercice complet de bout en bout avec rapport pour la famille greffe, acteur direct du volet 254.
- D : learningkit, cidreledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille greffe gagne un mode differentiel avec scenarios tournes.

### 25382 greffeplankkit

- Role : Greffes de palais : cadre de resultats planifies et revus pour la famille greffe, acteur direct du volet 254.
- D : greffedrillkit, cidreledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille greffe gagne un mode differentiel avec jalons coches.

### 25383 greffesealkit

- Role : Greffes de palais : registre canonique signe pour la famille greffe, acteur direct du volet 254.
- D : greffeplankkit, cidreledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille greffe gagne un mode differentiel avec signature locale.

### 25384 greffegatekit

- Role : Greffes de palais : porte d acces avec erreurs explicites et reprise a la barre pour la famille greffe, acteur direct du volet 254.
- D : greffesealkit, cidreledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille greffe gagne un mode differentiel avec permissions explicites.

### 25385 greffelogkit

- Role : Greffes de palais : journal avec rotation et lecture rejouable pour la famille greffe, acteur direct du volet 254.
- D : greffegatekit, cidreledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille greffe gagne un mode differentiel avec retention parametree.

### 25386 greffepickkit

- Role : Greffes de palais : echantillonneur selectif pondere pour la famille greffe, acteur direct du volet 254.
- D : greffelogkit, cidreledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille greffe gagne un mode differentiel avec poids ajustables.

### 25387 greffefoldkit

- Role : Greffes de palais : pliage de cas identiques avec consommation pour la famille greffe, acteur direct du volet 254.
- D : greffepickkit, cidreledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille greffe gagne un mode differentiel avec prises finies.

### 25388 greffemarkkit

- Role : Greffes de palais : marqueur et recherche rapide par empreinte pour la famille greffe, acteur direct du volet 254.
- D : greffefoldkit, cidreledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille greffe gagne un mode differentiel avec empreintes stables.

### 25389 greffeguardkit

- Role : Greffes de palais : sentinelle a seuils avec reprise mesuree pour la famille greffe, acteur direct du volet 254.
- D : greffemarkkit, cidreledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille greffe gagne un mode differentiel avec escalation encadree.

### 25390 greffeledgerkit

- Role : Greffes de palais : etat des evenements horodate pour la famille greffe, acteur direct du volet 254.
- D : greffeguardkit, cidreledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille greffe gagne un mode differentiel avec export nettoye.

## Lot 2539 (Hameaux de canton) (monolithes 25391 a 25400) —

### 25391 hameauplankkit

- Role : Hameaux de canton : cadre de resultats planifies et revus pour la famille hameau, acteur direct du volet 254.
- D : learningkit, citrondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hameau gagne un mode differentiel avec jalons coches.

### 25392 hameausealkit

- Role : Hameaux de canton : registre canonique signe pour la famille hameau, acteur direct du volet 254.
- D : hameauplankkit, citrondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hameau gagne un mode differentiel avec signature locale.

### 25393 hameaugatekit

- Role : Hameaux de canton : porte d acces avec erreurs explicites et reprise a la barre pour la famille hameau, acteur direct du volet 254.
- D : hameausealkit, citrondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hameau gagne un mode differentiel avec permissions explicites.

### 25394 hameaulogkit

- Role : Hameaux de canton : journal avec rotation et lecture rejouable pour la famille hameau, acteur direct du volet 254.
- D : hameaugatekit, citrondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hameau gagne un mode differentiel avec retention parametree.

### 25395 hameaupickkit

- Role : Hameaux de canton : echantillonneur selectif pondere pour la famille hameau, acteur direct du volet 254.
- D : hameaulogkit, citrondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hameau gagne un mode differentiel avec poids ajustables.

### 25396 hameaufoldkit

- Role : Hameaux de canton : pliage de cas identiques avec consommation pour la famille hameau, acteur direct du volet 254.
- D : hameaupickkit, citrondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hameau gagne un mode differentiel avec prises finies.

### 25397 hameaumarkkit

- Role : Hameaux de canton : marqueur et recherche rapide par empreinte pour la famille hameau, acteur direct du volet 254.
- D : hameaufoldkit, citrondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hameau gagne un mode differentiel avec empreintes stables.

### 25398 hameauguardkit

- Role : Hameaux de canton : sentinelle a seuils avec reprise mesuree pour la famille hameau, acteur direct du volet 254.
- D : hameaumarkkit, citrondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hameau gagne un mode differentiel avec escalation encadree.

### 25399 hameauledgerkit

- Role : Hameaux de canton : etat des evenements horodate pour la famille hameau, acteur direct du volet 254.
- D : hameauguardkit, citrondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille hameau gagne un mode differentiel avec export nettoye.

### 25400 hameaudrillkit

- Role : Hameaux de canton : exercice complet de bout en bout avec rapport pour la famille hameau, acteur direct du volet 254.
- D : hameauledgerkit, citrondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille hameau gagne un mode differentiel avec scenarios tournes.  
Fin du volet 254 (25301 a 25400).
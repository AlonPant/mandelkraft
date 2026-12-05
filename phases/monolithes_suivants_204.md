# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 204 (20301 a 20400)

Volet 204 : 100 monolithes numerotes de 20301 a 20400, dependances et noms verifies mecaniquement contre les volets 1 a 203 (volets 1 a 203), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 203, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 20400.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 203 issus des canvases livres, ranges de 2031 a 2040 avec rappel des volets 1 a 203 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

donnees|Donnees de registre  
dormeur|Dormeurs de voie  
dosage|Dosages de formule  
dunes|Dunes de sable  
dunette|Dunettes de poupe  
duvet|Duvets de plume  
echafaudage|Echafaudages de macon  
echantillonneur|Echantillonneurs de balayage  
eclat|Eclats de verre  
ecole|Ecoles de hameau

## Lot 2031 (Donnees de registre) (monolithes 20301 a 20310) —

### 20301 donneessealkit

- Role : Donnees de registre : registre canonique signe pour la famille donnees, acteur direct du volet 204.
- D : learningkit, cristalplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille donnees gagne un mode differentiel avec signature locale.

### 20302 donneesgatekit

- Role : Donnees de registre : porte d acces avec erreurs explicites et reprise a la barre pour la famille donnees, acteur direct du volet 204.
- D : donneessealkit, cristalplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille donnees gagne un mode differentiel avec permissions explicites.

### 20303 donneeslogkit

- Role : Donnees de registre : journal avec rotation et lecture rejouable pour la famille donnees, acteur direct du volet 204.
- D : donneesgatekit, cristalplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille donnees gagne un mode differentiel avec retention parametree.

### 20304 donneespickkit

- Role : Donnees de registre : echantillonneur selectif pondere pour la famille donnees, acteur direct du volet 204.
- D : donneeslogkit, cristalplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille donnees gagne un mode differentiel avec poids ajustables.

### 20305 donneesfoldkit

- Role : Donnees de registre : pliage de cas identiques avec consommation pour la famille donnees, acteur direct du volet 204.
- D : donneespickkit, cristalplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille donnees gagne un mode differentiel avec prises finies.

### 20306 donneesmarkkit

- Role : Donnees de registre : marqueur et recherche rapide par empreinte pour la famille donnees, acteur direct du volet 204.
- D : donneesfoldkit, cristalplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille donnees gagne un mode differentiel avec empreintes stables.

### 20307 donneesguardkit

- Role : Donnees de registre : sentinelle a seuils avec reprise mesuree pour la famille donnees, acteur direct du volet 204.
- D : donneesmarkkit, cristalplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille donnees gagne un mode differentiel avec escalation encadree.

### 20308 donneesledgerkit

- Role : Donnees de registre : etat des evenements horodate pour la famille donnees, acteur direct du volet 204.
- D : donneesguardkit, cristalplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille donnees gagne un mode differentiel avec export nettoye.

### 20309 donneesdrillkit

- Role : Donnees de registre : exercice complet de bout en bout avec rapport pour la famille donnees, acteur direct du volet 204.
- D : donneesledgerkit, cristalplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille donnees gagne un mode differentiel avec scenarios tournes.

### 20310 donneesplankkit

- Role : Donnees de registre : cadre de resultats planifies et revus pour la famille donnees, acteur direct du volet 204.
- D : donneesdrillkit, cristalplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille donnees gagne un mode differentiel avec jalons coches.

## Lot 2032 (Dormeurs de voie) (monolithes 20311 a 20320) —

### 20311 dormeurgatekit

- Role : Dormeurs de voie : porte d acces avec erreurs explicites et reprise a la barre pour la famille dormeur, acteur direct du volet 204.
- D : learningkit, croisillonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dormeur gagne un mode differentiel avec permissions explicites.

### 20312 dormeurlogkit

- Role : Dormeurs de voie : journal avec rotation et lecture rejouable pour la famille dormeur, acteur direct du volet 204.
- D : dormeurgatekit, croisillonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dormeur gagne un mode differentiel avec retention parametree.

### 20313 dormeurpickkit

- Role : Dormeurs de voie : echantillonneur selectif pondere pour la famille dormeur, acteur direct du volet 204.
- D : dormeurlogkit, croisillonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dormeur gagne un mode differentiel avec poids ajustables.

### 20314 dormeurfoldkit

- Role : Dormeurs de voie : pliage de cas identiques avec consommation pour la famille dormeur, acteur direct du volet 204.
- D : dormeurpickkit, croisillonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dormeur gagne un mode differentiel avec prises finies.

### 20315 dormeurmarkkit

- Role : Dormeurs de voie : marqueur et recherche rapide par empreinte pour la famille dormeur, acteur direct du volet 204.
- D : dormeurfoldkit, croisillonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dormeur gagne un mode differentiel avec empreintes stables.

### 20316 dormeurguardkit

- Role : Dormeurs de voie : sentinelle a seuils avec reprise mesuree pour la famille dormeur, acteur direct du volet 204.
- D : dormeurmarkkit, croisillonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dormeur gagne un mode differentiel avec escalation encadree.

### 20317 dormeurledgerkit

- Role : Dormeurs de voie : etat des evenements horodate pour la famille dormeur, acteur direct du volet 204.
- D : dormeurguardkit, croisillonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dormeur gagne un mode differentiel avec export nettoye.

### 20318 dormeurdrillkit

- Role : Dormeurs de voie : exercice complet de bout en bout avec rapport pour la famille dormeur, acteur direct du volet 204.
- D : dormeurledgerkit, croisillonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille dormeur gagne un mode differentiel avec scenarios tournes.

### 20319 dormeurplankkit

- Role : Dormeurs de voie : cadre de resultats planifies et revus pour la famille dormeur, acteur direct du volet 204.
- D : dormeurdrillkit, croisillonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dormeur gagne un mode differentiel avec jalons coches.

### 20320 dormeursealkit

- Role : Dormeurs de voie : registre canonique signe pour la famille dormeur, acteur direct du volet 204.
- D : dormeurplankkit, croisillonsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dormeur gagne un mode differentiel avec signature locale.

## Lot 2033 (Dosages de formule) (monolithes 20321 a 20330) —

### 20321 dosagelogkit

- Role : Dosages de formule : journal avec rotation et lecture rejouable pour la famille dosage, acteur direct du volet 204.
- D : learningkit, devisgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dosage gagne un mode differentiel avec retention parametree.

### 20322 dosagepickkit

- Role : Dosages de formule : echantillonneur selectif pondere pour la famille dosage, acteur direct du volet 204.
- D : dosagelogkit, devisgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dosage gagne un mode differentiel avec poids ajustables.

### 20323 dosagefoldkit

- Role : Dosages de formule : pliage de cas identiques avec consommation pour la famille dosage, acteur direct du volet 204.
- D : dosagepickkit, devisgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dosage gagne un mode differentiel avec prises finies.

### 20324 dosagemarkkit

- Role : Dosages de formule : marqueur et recherche rapide par empreinte pour la famille dosage, acteur direct du volet 204.
- D : dosagefoldkit, devisgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dosage gagne un mode differentiel avec empreintes stables.

### 20325 dosageguardkit

- Role : Dosages de formule : sentinelle a seuils avec reprise mesuree pour la famille dosage, acteur direct du volet 204.
- D : dosagemarkkit, devisgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dosage gagne un mode differentiel avec escalation encadree.

### 20326 dosageledgerkit

- Role : Dosages de formule : etat des evenements horodate pour la famille dosage, acteur direct du volet 204.
- D : dosageguardkit, devisgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dosage gagne un mode differentiel avec export nettoye.

### 20327 dosagedrillkit

- Role : Dosages de formule : exercice complet de bout en bout avec rapport pour la famille dosage, acteur direct du volet 204.
- D : dosageledgerkit, devisgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille dosage gagne un mode differentiel avec scenarios tournes.

### 20328 dosageplankkit

- Role : Dosages de formule : cadre de resultats planifies et revus pour la famille dosage, acteur direct du volet 204.
- D : dosagedrillkit, devisgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dosage gagne un mode differentiel avec jalons coches.

### 20329 dosagesealkit

- Role : Dosages de formule : registre canonique signe pour la famille dosage, acteur direct du volet 204.
- D : dosageplankkit, devisgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dosage gagne un mode differentiel avec signature locale.

### 20330 dosagegatekit

- Role : Dosages de formule : porte d acces avec erreurs explicites et reprise a la barre pour la famille dosage, acteur direct du volet 204.
- D : dosagesealkit, devisgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dosage gagne un mode differentiel avec permissions explicites.

## Lot 2034 (Dunes de sable) (monolithes 20331 a 20340) —

### 20331 dunespickkit

- Role : Dunes de sable : echantillonneur selectif pondere pour la famille dunes, acteur direct du volet 204.
- D : learningkit, diagnosticlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunes gagne un mode differentiel avec poids ajustables.

### 20332 dunesfoldkit

- Role : Dunes de sable : pliage de cas identiques avec consommation pour la famille dunes, acteur direct du volet 204.
- D : dunespickkit, diagnosticlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunes gagne un mode differentiel avec prises finies.

### 20333 dunesmarkkit

- Role : Dunes de sable : marqueur et recherche rapide par empreinte pour la famille dunes, acteur direct du volet 204.
- D : dunesfoldkit, diagnosticlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunes gagne un mode differentiel avec empreintes stables.

### 20334 dunesguardkit

- Role : Dunes de sable : sentinelle a seuils avec reprise mesuree pour la famille dunes, acteur direct du volet 204.
- D : dunesmarkkit, diagnosticlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunes gagne un mode differentiel avec escalation encadree.

### 20335 dunesledgerkit

- Role : Dunes de sable : etat des evenements horodate pour la famille dunes, acteur direct du volet 204.
- D : dunesguardkit, diagnosticlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunes gagne un mode differentiel avec export nettoye.

### 20336 dunesdrillkit

- Role : Dunes de sable : exercice complet de bout en bout avec rapport pour la famille dunes, acteur direct du volet 204.
- D : dunesledgerkit, diagnosticlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunes gagne un mode differentiel avec scenarios tournes.

### 20337 dunesplankkit

- Role : Dunes de sable : cadre de resultats planifies et revus pour la famille dunes, acteur direct du volet 204.
- D : dunesdrillkit, diagnosticlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunes gagne un mode differentiel avec jalons coches.

### 20338 dunessealkit

- Role : Dunes de sable : registre canonique signe pour la famille dunes, acteur direct du volet 204.
- D : dunesplankkit, diagnosticlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunes gagne un mode differentiel avec signature locale.

### 20339 dunesgatekit

- Role : Dunes de sable : porte d acces avec erreurs explicites et reprise a la barre pour la famille dunes, acteur direct du volet 204.
- D : dunessealkit, diagnosticlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunes gagne un mode differentiel avec permissions explicites.

### 20340 duneslogkit

- Role : Dunes de sable : journal avec rotation et lecture rejouable pour la famille dunes, acteur direct du volet 204.
- D : dunesgatekit, diagnosticlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunes gagne un mode differentiel avec retention parametree.

## Lot 2035 (Dunettes de poupe) (monolithes 20341 a 20350) —

### 20341 dunettefoldkit

- Role : Dunettes de poupe : pliage de cas identiques avec consommation pour la famille dunette, acteur direct du volet 204.
- D : learningkit, diagonalepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunette gagne un mode differentiel avec prises finies.

### 20342 dunettemarkkit

- Role : Dunettes de poupe : marqueur et recherche rapide par empreinte pour la famille dunette, acteur direct du volet 204.
- D : dunettefoldkit, diagonalepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunette gagne un mode differentiel avec empreintes stables.

### 20343 dunetteguardkit

- Role : Dunettes de poupe : sentinelle a seuils avec reprise mesuree pour la famille dunette, acteur direct du volet 204.
- D : dunettemarkkit, diagonalepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunette gagne un mode differentiel avec escalation encadree.

### 20344 dunetteledgerkit

- Role : Dunettes de poupe : etat des evenements horodate pour la famille dunette, acteur direct du volet 204.
- D : dunetteguardkit, diagonalepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunette gagne un mode differentiel avec export nettoye.

### 20345 dunettedrillkit

- Role : Dunettes de poupe : exercice complet de bout en bout avec rapport pour la famille dunette, acteur direct du volet 204.
- D : dunetteledgerkit, diagonalepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunette gagne un mode differentiel avec scenarios tournes.

### 20346 dunetteplankkit

- Role : Dunettes de poupe : cadre de resultats planifies et revus pour la famille dunette, acteur direct du volet 204.
- D : dunettedrillkit, diagonalepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunette gagne un mode differentiel avec jalons coches.

### 20347 dunettesealkit

- Role : Dunettes de poupe : registre canonique signe pour la famille dunette, acteur direct du volet 204.
- D : dunetteplankkit, diagonalepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunette gagne un mode differentiel avec signature locale.

### 20348 dunettegatekit

- Role : Dunettes de poupe : porte d acces avec erreurs explicites et reprise a la barre pour la famille dunette, acteur direct du volet 204.
- D : dunettesealkit, diagonalepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunette gagne un mode differentiel avec permissions explicites.

### 20349 dunettelogkit

- Role : Dunettes de poupe : journal avec rotation et lecture rejouable pour la famille dunette, acteur direct du volet 204.
- D : dunettegatekit, diagonalepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunette gagne un mode differentiel avec retention parametree.

### 20350 dunettepickkit

- Role : Dunettes de poupe : echantillonneur selectif pondere pour la famille dunette, acteur direct du volet 204.
- D : dunettelogkit, diagonalepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dunette gagne un mode differentiel avec poids ajustables.

## Lot 2036 (Duvets de plume) (monolithes 20351 a 20360) —

### 20351 duvetmarkkit

- Role : Duvets de plume : marqueur et recherche rapide par empreinte pour la famille duvet, acteur direct du volet 204.
- D : learningkit, distilleriefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille duvet gagne un mode differentiel avec empreintes stables.

### 20352 duvetguardkit

- Role : Duvets de plume : sentinelle a seuils avec reprise mesuree pour la famille duvet, acteur direct du volet 204.
- D : duvetmarkkit, distilleriefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille duvet gagne un mode differentiel avec escalation encadree.

### 20353 duvetledgerkit

- Role : Duvets de plume : etat des evenements horodate pour la famille duvet, acteur direct du volet 204.
- D : duvetguardkit, distilleriefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille duvet gagne un mode differentiel avec export nettoye.

### 20354 duvetdrillkit

- Role : Duvets de plume : exercice complet de bout en bout avec rapport pour la famille duvet, acteur direct du volet 204.
- D : duvetledgerkit, distilleriefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille duvet gagne un mode differentiel avec scenarios tournes.

### 20355 duvetplankkit

- Role : Duvets de plume : cadre de resultats planifies et revus pour la famille duvet, acteur direct du volet 204.
- D : duvetdrillkit, distilleriefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille duvet gagne un mode differentiel avec jalons coches.

### 20356 duvetsealkit

- Role : Duvets de plume : registre canonique signe pour la famille duvet, acteur direct du volet 204.
- D : duvetplankkit, distilleriefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille duvet gagne un mode differentiel avec signature locale.

### 20357 duvetgatekit

- Role : Duvets de plume : porte d acces avec erreurs explicites et reprise a la barre pour la famille duvet, acteur direct du volet 204.
- D : duvetsealkit, distilleriefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille duvet gagne un mode differentiel avec permissions explicites.

### 20358 duvetlogkit

- Role : Duvets de plume : journal avec rotation et lecture rejouable pour la famille duvet, acteur direct du volet 204.
- D : duvetgatekit, distilleriefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille duvet gagne un mode differentiel avec retention parametree.

### 20359 duvetpickkit

- Role : Duvets de plume : echantillonneur selectif pondere pour la famille duvet, acteur direct du volet 204.
- D : duvetlogkit, distilleriefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille duvet gagne un mode differentiel avec poids ajustables.

### 20360 duvetfoldkit

- Role : Duvets de plume : pliage de cas identiques avec consommation pour la famille duvet, acteur direct du volet 204.
- D : duvetpickkit, distilleriefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille duvet gagne un mode differentiel avec prises finies.

## Lot 2037 (Echafaudages de macon) (monolithes 20361 a 20370) —

### 20361 echafaudageguardkit

- Role : Echafaudages de macon : sentinelle a seuils avec reprise mesuree pour la famille echafaudage, acteur direct du volet 204.
- D : learningkit, documentationmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echafaudage gagne un mode differentiel avec escalation encadree.

### 20362 echafaudageledgerkit

- Role : Echafaudages de macon : etat des evenements horodate pour la famille echafaudage, acteur direct du volet 204.
- D : echafaudageguardkit, documentationmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echafaudage gagne un mode differentiel avec export nettoye.

### 20363 echafaudagedrillkit

- Role : Echafaudages de macon : exercice complet de bout en bout avec rapport pour la famille echafaudage, acteur direct du volet 204.
- D : echafaudageledgerkit, documentationmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille echafaudage gagne un mode differentiel avec scenarios tournes.

### 20364 echafaudageplankkit

- Role : Echafaudages de macon : cadre de resultats planifies et revus pour la famille echafaudage, acteur direct du volet 204.
- D : echafaudagedrillkit, documentationmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echafaudage gagne un mode differentiel avec jalons coches.

### 20365 echafaudagesealkit

- Role : Echafaudages de macon : registre canonique signe pour la famille echafaudage, acteur direct du volet 204.
- D : echafaudageplankkit, documentationmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echafaudage gagne un mode differentiel avec signature locale.

### 20366 echafaudagegatekit

- Role : Echafaudages de macon : porte d acces avec erreurs explicites et reprise a la barre pour la famille echafaudage, acteur direct du volet 204.
- D : echafaudagesealkit, documentationmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echafaudage gagne un mode differentiel avec permissions explicites.

### 20367 echafaudagelogkit

- Role : Echafaudages de macon : journal avec rotation et lecture rejouable pour la famille echafaudage, acteur direct du volet 204.
- D : echafaudagegatekit, documentationmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echafaudage gagne un mode differentiel avec retention parametree.

### 20368 echafaudagepickkit

- Role : Echafaudages de macon : echantillonneur selectif pondere pour la famille echafaudage, acteur direct du volet 204.
- D : echafaudagelogkit, documentationmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echafaudage gagne un mode differentiel avec poids ajustables.

### 20369 echafaudagefoldkit

- Role : Echafaudages de macon : pliage de cas identiques avec consommation pour la famille echafaudage, acteur direct du volet 204.
- D : echafaudagepickkit, documentationmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echafaudage gagne un mode differentiel avec prises finies.

### 20370 echafaudagemarkkit

- Role : Echafaudages de macon : marqueur et recherche rapide par empreinte pour la famille echafaudage, acteur direct du volet 204.
- D : echafaudagefoldkit, documentationmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echafaudage gagne un mode differentiel avec empreintes stables.

## Lot 2038 (Echantillonneurs de balayage) (monolithes 20371 a 20380) —

### 20371 echantillonneurledgerkit

- Role : Echantillonneurs de balayage : etat des evenements horodate pour la famille echantillonneur, acteur direct du volet 204.
- D : learningkit, dolmenguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echantillonneur gagne un mode differentiel avec export nettoye.

### 20372 echantillonneurdrillkit

- Role : Echantillonneurs de balayage : exercice complet de bout en bout avec rapport pour la famille echantillonneur, acteur direct du volet 204.
- D : echantillonneurledgerkit, dolmenguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille echantillonneur gagne un mode differentiel avec scenarios tournes.

### 20373 echantillonneurplankkit

- Role : Echantillonneurs de balayage : cadre de resultats planifies et revus pour la famille echantillonneur, acteur direct du volet 204.
- D : echantillonneurdrillkit, dolmenguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echantillonneur gagne un mode differentiel avec jalons coches.

### 20374 echantillonneursealkit

- Role : Echantillonneurs de balayage : registre canonique signe pour la famille echantillonneur, acteur direct du volet 204.
- D : echantillonneurplankkit, dolmenguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echantillonneur gagne un mode differentiel avec signature locale.

### 20375 echantillonneurgatekit

- Role : Echantillonneurs de balayage : porte d acces avec erreurs explicites et reprise a la barre pour la famille echantillonneur, acteur direct du volet 204.
- D : echantillonneursealkit, dolmenguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echantillonneur gagne un mode differentiel avec permissions explicites.

### 20376 echantillonneurlogkit

- Role : Echantillonneurs de balayage : journal avec rotation et lecture rejouable pour la famille echantillonneur, acteur direct du volet 204.
- D : echantillonneurgatekit, dolmenguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echantillonneur gagne un mode differentiel avec retention parametree.

### 20377 echantillonneurpickkit

- Role : Echantillonneurs de balayage : echantillonneur selectif pondere pour la famille echantillonneur, acteur direct du volet 204.
- D : echantillonneurlogkit, dolmenguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echantillonneur gagne un mode differentiel avec poids ajustables.

### 20378 echantillonneurfoldkit

- Role : Echantillonneurs de balayage : pliage de cas identiques avec consommation pour la famille echantillonneur, acteur direct du volet 204.
- D : echantillonneurpickkit, dolmenguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echantillonneur gagne un mode differentiel avec prises finies.

### 20379 echantillonneurmarkkit

- Role : Echantillonneurs de balayage : marqueur et recherche rapide par empreinte pour la famille echantillonneur, acteur direct du volet 204.
- D : echantillonneurfoldkit, dolmenguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echantillonneur gagne un mode differentiel avec empreintes stables.

### 20380 echantillonneurguardkit

- Role : Echantillonneurs de balayage : sentinelle a seuils avec reprise mesuree pour la famille echantillonneur, acteur direct du volet 204.
- D : echantillonneurmarkkit, dolmenguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echantillonneur gagne un mode differentiel avec escalation encadree.

## Lot 2039 (Eclats de verre) (monolithes 20381 a 20390) —

### 20381 eclatdrillkit

- Role : Eclats de verre : exercice complet de bout en bout avec rapport pour la famille eclat, acteur direct du volet 204.
- D : learningkit, dominoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille eclat gagne un mode differentiel avec scenarios tournes.

### 20382 eclatplankkit

- Role : Eclats de verre : cadre de resultats planifies et revus pour la famille eclat, acteur direct du volet 204.
- D : eclatdrillkit, dominoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille eclat gagne un mode differentiel avec jalons coches.

### 20383 eclatsealkit

- Role : Eclats de verre : registre canonique signe pour la famille eclat, acteur direct du volet 204.
- D : eclatplankkit, dominoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille eclat gagne un mode differentiel avec signature locale.

### 20384 eclatgatekit

- Role : Eclats de verre : porte d acces avec erreurs explicites et reprise a la barre pour la famille eclat, acteur direct du volet 204.
- D : eclatsealkit, dominoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille eclat gagne un mode differentiel avec permissions explicites.

### 20385 eclatlogkit

- Role : Eclats de verre : journal avec rotation et lecture rejouable pour la famille eclat, acteur direct du volet 204.
- D : eclatgatekit, dominoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille eclat gagne un mode differentiel avec retention parametree.

### 20386 eclatpickkit

- Role : Eclats de verre : echantillonneur selectif pondere pour la famille eclat, acteur direct du volet 204.
- D : eclatlogkit, dominoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille eclat gagne un mode differentiel avec poids ajustables.

### 20387 eclatfoldkit

- Role : Eclats de verre : pliage de cas identiques avec consommation pour la famille eclat, acteur direct du volet 204.
- D : eclatpickkit, dominoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille eclat gagne un mode differentiel avec prises finies.

### 20388 eclatmarkkit

- Role : Eclats de verre : marqueur et recherche rapide par empreinte pour la famille eclat, acteur direct du volet 204.
- D : eclatfoldkit, dominoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille eclat gagne un mode differentiel avec empreintes stables.

### 20389 eclatguardkit

- Role : Eclats de verre : sentinelle a seuils avec reprise mesuree pour la famille eclat, acteur direct du volet 204.
- D : eclatmarkkit, dominoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille eclat gagne un mode differentiel avec escalation encadree.

### 20390 eclatledgerkit

- Role : Eclats de verre : etat des evenements horodate pour la famille eclat, acteur direct du volet 204.
- D : eclatguardkit, dominoledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille eclat gagne un mode differentiel avec export nettoye.

## Lot 2040 (Ecoles de hameau) (monolithes 20391 a 20400) —

### 20391 ecoleplankkit

- Role : Ecoles de hameau : cadre de resultats planifies et revus pour la famille ecole, acteur direct du volet 204.
- D : learningkit, donjondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ecole gagne un mode differentiel avec jalons coches.

### 20392 ecolesealkit

- Role : Ecoles de hameau : registre canonique signe pour la famille ecole, acteur direct du volet 204.
- D : ecoleplankkit, donjondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ecole gagne un mode differentiel avec signature locale.

### 20393 ecolegatekit

- Role : Ecoles de hameau : porte d acces avec erreurs explicites et reprise a la barre pour la famille ecole, acteur direct du volet 204.
- D : ecolesealkit, donjondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ecole gagne un mode differentiel avec permissions explicites.

### 20394 ecolelogkit

- Role : Ecoles de hameau : journal avec rotation et lecture rejouable pour la famille ecole, acteur direct du volet 204.
- D : ecolegatekit, donjondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ecole gagne un mode differentiel avec retention parametree.

### 20395 ecolepickkit

- Role : Ecoles de hameau : echantillonneur selectif pondere pour la famille ecole, acteur direct du volet 204.
- D : ecolelogkit, donjondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ecole gagne un mode differentiel avec poids ajustables.

### 20396 ecolefoldkit

- Role : Ecoles de hameau : pliage de cas identiques avec consommation pour la famille ecole, acteur direct du volet 204.
- D : ecolepickkit, donjondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ecole gagne un mode differentiel avec prises finies.

### 20397 ecolemarkkit

- Role : Ecoles de hameau : marqueur et recherche rapide par empreinte pour la famille ecole, acteur direct du volet 204.
- D : ecolefoldkit, donjondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ecole gagne un mode differentiel avec empreintes stables.

### 20398 ecoleguardkit

- Role : Ecoles de hameau : sentinelle a seuils avec reprise mesuree pour la famille ecole, acteur direct du volet 204.
- D : ecolemarkkit, donjondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ecole gagne un mode differentiel avec escalation encadree.

### 20399 ecoleledgerkit

- Role : Ecoles de hameau : etat des evenements horodate pour la famille ecole, acteur direct du volet 204.
- D : ecoleguardkit, donjondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ecole gagne un mode differentiel avec export nettoye.

### 20400 ecoledrillkit

- Role : Ecoles de hameau : exercice complet de bout en bout avec rapport pour la famille ecole, acteur direct du volet 204.
- D : ecoleledgerkit, donjondrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille ecole gagne un mode differentiel avec scenarios tournes.  
Fin du volet 204 (20301 a 20400).
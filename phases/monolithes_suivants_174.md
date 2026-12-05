# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 174 (17301 a 17400)

Volet 174 : 100 monolithes numerotes de 17301 a 17400, dependances et noms verifies mecaniquement contre les volets 1 a 173 (volets 1 a 173), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 173, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 17400.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 173 issus des canvases livres, ranges de 1731 a 1740 avec rappel des volets 1 a 173 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

bassinoire|Bassinoires de lissage  
batelage|Batelages de fret  
bayadere|Bayaderes de parade  
beauce|Beauces de reserve  
beige|Beiges de repere  
berthe|Berthes de voilage  
besogne|Besognes de chantier  
bismuth|Bismuths de marquage  
bistouri|Bistouris de coupe  
bocal|Bocaux de scellage

## Lot 1731 (Bassinoires de lissage) (monolithes 17301 a 17310) —

### 17301 bassinoiresealkit

- Role : Bassinoires de lissage : registre canonique signe pour la famille bassinoire, acteur direct du volet 174.
- D : learningkit, ardoiseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bassinoire gagne un mode differentiel avec signature locale.

### 17302 bassinoiregatekit

- Role : Bassinoires de lissage : porte d acces avec erreurs explicites et reprise a la barre pour la famille bassinoire, acteur direct du volet 174.
- D : bassinoiresealkit, ardoiseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bassinoire gagne un mode differentiel avec permissions explicites.

### 17303 bassinoirelogkit

- Role : Bassinoires de lissage : journal avec rotation et lecture rejouable pour la famille bassinoire, acteur direct du volet 174.
- D : bassinoiregatekit, ardoiseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bassinoire gagne un mode differentiel avec retention parametree.

### 17304 bassinoirepickkit

- Role : Bassinoires de lissage : echantillonneur selectif pondere pour la famille bassinoire, acteur direct du volet 174.
- D : bassinoirelogkit, ardoiseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bassinoire gagne un mode differentiel avec poids ajustables.

### 17305 bassinoirefoldkit

- Role : Bassinoires de lissage : pliage de cas identiques avec consommation pour la famille bassinoire, acteur direct du volet 174.
- D : bassinoirepickkit, ardoiseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bassinoire gagne un mode differentiel avec prises finies.

### 17306 bassinoiremarkkit

- Role : Bassinoires de lissage : marqueur et recherche rapide par empreinte pour la famille bassinoire, acteur direct du volet 174.
- D : bassinoirefoldkit, ardoiseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bassinoire gagne un mode differentiel avec empreintes stables.

### 17307 bassinoireguardkit

- Role : Bassinoires de lissage : sentinelle a seuils avec reprise mesuree pour la famille bassinoire, acteur direct du volet 174.
- D : bassinoiremarkkit, ardoiseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bassinoire gagne un mode differentiel avec escalation encadree.

### 17308 bassinoireledgerkit

- Role : Bassinoires de lissage : etat des evenements horodate pour la famille bassinoire, acteur direct du volet 174.
- D : bassinoireguardkit, ardoiseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bassinoire gagne un mode differentiel avec export nettoye.

### 17309 bassinoiredrillkit

- Role : Bassinoires de lissage : exercice complet de bout en bout avec rapport pour la famille bassinoire, acteur direct du volet 174.
- D : bassinoireledgerkit, ardoiseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille bassinoire gagne un mode differentiel avec scenarios tournes.

### 17310 bassinoireplankkit

- Role : Bassinoires de lissage : cadre de resultats planifies et revus pour la famille bassinoire, acteur direct du volet 174.
- D : bassinoiredrillkit, ardoiseplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bassinoire gagne un mode differentiel avec jalons coches.

## Lot 1732 (Batelages de fret) (monolithes 17311 a 17320) —

### 17311 batelagegatekit

- Role : Batelages de fret : porte d acces avec erreurs explicites et reprise a la barre pour la famille batelage, acteur direct du volet 174.
- D : learningkit, argilesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille batelage gagne un mode differentiel avec permissions explicites.

### 17312 batelagelogkit

- Role : Batelages de fret : journal avec rotation et lecture rejouable pour la famille batelage, acteur direct du volet 174.
- D : batelagegatekit, argilesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille batelage gagne un mode differentiel avec retention parametree.

### 17313 batelagepickkit

- Role : Batelages de fret : echantillonneur selectif pondere pour la famille batelage, acteur direct du volet 174.
- D : batelagelogkit, argilesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille batelage gagne un mode differentiel avec poids ajustables.

### 17314 batelagefoldkit

- Role : Batelages de fret : pliage de cas identiques avec consommation pour la famille batelage, acteur direct du volet 174.
- D : batelagepickkit, argilesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille batelage gagne un mode differentiel avec prises finies.

### 17315 batelagemarkkit

- Role : Batelages de fret : marqueur et recherche rapide par empreinte pour la famille batelage, acteur direct du volet 174.
- D : batelagefoldkit, argilesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille batelage gagne un mode differentiel avec empreintes stables.

### 17316 batelageguardkit

- Role : Batelages de fret : sentinelle a seuils avec reprise mesuree pour la famille batelage, acteur direct du volet 174.
- D : batelagemarkkit, argilesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille batelage gagne un mode differentiel avec escalation encadree.

### 17317 batelageledgerkit

- Role : Batelages de fret : etat des evenements horodate pour la famille batelage, acteur direct du volet 174.
- D : batelageguardkit, argilesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille batelage gagne un mode differentiel avec export nettoye.

### 17318 batelagedrillkit

- Role : Batelages de fret : exercice complet de bout en bout avec rapport pour la famille batelage, acteur direct du volet 174.
- D : batelageledgerkit, argilesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille batelage gagne un mode differentiel avec scenarios tournes.

### 17319 batelageplankkit

- Role : Batelages de fret : cadre de resultats planifies et revus pour la famille batelage, acteur direct du volet 174.
- D : batelagedrillkit, argilesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille batelage gagne un mode differentiel avec jalons coches.

### 17320 batelagesealkit

- Role : Batelages de fret : registre canonique signe pour la famille batelage, acteur direct du volet 174.
- D : batelageplankkit, argilesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille batelage gagne un mode differentiel avec signature locale.

## Lot 1733 (Bayaderes de parade) (monolithes 17321 a 17330) —

### 17321 bayaderelogkit

- Role : Bayaderes de parade : journal avec rotation et lecture rejouable pour la famille bayadere, acteur direct du volet 174.
- D : learningkit, armaturegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bayadere gagne un mode differentiel avec retention parametree.

### 17322 bayaderepickkit

- Role : Bayaderes de parade : echantillonneur selectif pondere pour la famille bayadere, acteur direct du volet 174.
- D : bayaderelogkit, armaturegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bayadere gagne un mode differentiel avec poids ajustables.

### 17323 bayaderefoldkit

- Role : Bayaderes de parade : pliage de cas identiques avec consommation pour la famille bayadere, acteur direct du volet 174.
- D : bayaderepickkit, armaturegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bayadere gagne un mode differentiel avec prises finies.

### 17324 bayaderemarkkit

- Role : Bayaderes de parade : marqueur et recherche rapide par empreinte pour la famille bayadere, acteur direct du volet 174.
- D : bayaderefoldkit, armaturegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bayadere gagne un mode differentiel avec empreintes stables.

### 17325 bayadereguardkit

- Role : Bayaderes de parade : sentinelle a seuils avec reprise mesuree pour la famille bayadere, acteur direct du volet 174.
- D : bayaderemarkkit, armaturegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bayadere gagne un mode differentiel avec escalation encadree.

### 17326 bayadereledgerkit

- Role : Bayaderes de parade : etat des evenements horodate pour la famille bayadere, acteur direct du volet 174.
- D : bayadereguardkit, armaturegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bayadere gagne un mode differentiel avec export nettoye.

### 17327 bayaderedrillkit

- Role : Bayaderes de parade : exercice complet de bout en bout avec rapport pour la famille bayadere, acteur direct du volet 174.
- D : bayadereledgerkit, armaturegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille bayadere gagne un mode differentiel avec scenarios tournes.

### 17328 bayadereplankkit

- Role : Bayaderes de parade : cadre de resultats planifies et revus pour la famille bayadere, acteur direct du volet 174.
- D : bayaderedrillkit, armaturegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bayadere gagne un mode differentiel avec jalons coches.

### 17329 bayaderesealkit

- Role : Bayaderes de parade : registre canonique signe pour la famille bayadere, acteur direct du volet 174.
- D : bayadereplankkit, armaturegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bayadere gagne un mode differentiel avec signature locale.

### 17330 bayaderegatekit

- Role : Bayaderes de parade : porte d acces avec erreurs explicites et reprise a la barre pour la famille bayadere, acteur direct du volet 174.
- D : bayaderesealkit, armaturegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bayadere gagne un mode differentiel avec permissions explicites.

## Lot 1734 (Beauces de reserve) (monolithes 17331 a 17340) —

### 17331 beaucepickkit

- Role : Beauces de reserve : echantillonneur selectif pondere pour la famille beauce, acteur direct du volet 174.
- D : learningkit, aubadelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beauce gagne un mode differentiel avec poids ajustables.

### 17332 beaucefoldkit

- Role : Beauces de reserve : pliage de cas identiques avec consommation pour la famille beauce, acteur direct du volet 174.
- D : beaucepickkit, aubadelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beauce gagne un mode differentiel avec prises finies.

### 17333 beaucemarkkit

- Role : Beauces de reserve : marqueur et recherche rapide par empreinte pour la famille beauce, acteur direct du volet 174.
- D : beaucefoldkit, aubadelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beauce gagne un mode differentiel avec empreintes stables.

### 17334 beauceguardkit

- Role : Beauces de reserve : sentinelle a seuils avec reprise mesuree pour la famille beauce, acteur direct du volet 174.
- D : beaucemarkkit, aubadelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beauce gagne un mode differentiel avec escalation encadree.

### 17335 beauceledgerkit

- Role : Beauces de reserve : etat des evenements horodate pour la famille beauce, acteur direct du volet 174.
- D : beauceguardkit, aubadelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beauce gagne un mode differentiel avec export nettoye.

### 17336 beaucedrillkit

- Role : Beauces de reserve : exercice complet de bout en bout avec rapport pour la famille beauce, acteur direct du volet 174.
- D : beauceledgerkit, aubadelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille beauce gagne un mode differentiel avec scenarios tournes.

### 17337 beauceplankkit

- Role : Beauces de reserve : cadre de resultats planifies et revus pour la famille beauce, acteur direct du volet 174.
- D : beaucedrillkit, aubadelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beauce gagne un mode differentiel avec jalons coches.

### 17338 beaucesealkit

- Role : Beauces de reserve : registre canonique signe pour la famille beauce, acteur direct du volet 174.
- D : beauceplankkit, aubadelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beauce gagne un mode differentiel avec signature locale.

### 17339 beaucegatekit

- Role : Beauces de reserve : porte d acces avec erreurs explicites et reprise a la barre pour la famille beauce, acteur direct du volet 174.
- D : beaucesealkit, aubadelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beauce gagne un mode differentiel avec permissions explicites.

### 17340 beaucelogkit

- Role : Beauces de reserve : journal avec rotation et lecture rejouable pour la famille beauce, acteur direct du volet 174.
- D : beaucegatekit, aubadelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beauce gagne un mode differentiel avec retention parametree.

## Lot 1735 (Beiges de repere) (monolithes 17341 a 17350) —

### 17341 beigefoldkit

- Role : Beiges de repere : pliage de cas identiques avec consommation pour la famille beige, acteur direct du volet 174.
- D : learningkit, augetpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beige gagne un mode differentiel avec prises finies.

### 17342 beigemarkkit

- Role : Beiges de repere : marqueur et recherche rapide par empreinte pour la famille beige, acteur direct du volet 174.
- D : beigefoldkit, augetpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beige gagne un mode differentiel avec empreintes stables.

### 17343 beigeguardkit

- Role : Beiges de repere : sentinelle a seuils avec reprise mesuree pour la famille beige, acteur direct du volet 174.
- D : beigemarkkit, augetpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beige gagne un mode differentiel avec escalation encadree.

### 17344 beigeledgerkit

- Role : Beiges de repere : etat des evenements horodate pour la famille beige, acteur direct du volet 174.
- D : beigeguardkit, augetpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beige gagne un mode differentiel avec export nettoye.

### 17345 beigedrillkit

- Role : Beiges de repere : exercice complet de bout en bout avec rapport pour la famille beige, acteur direct du volet 174.
- D : beigeledgerkit, augetpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille beige gagne un mode differentiel avec scenarios tournes.

### 17346 beigeplankkit

- Role : Beiges de repere : cadre de resultats planifies et revus pour la famille beige, acteur direct du volet 174.
- D : beigedrillkit, augetpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beige gagne un mode differentiel avec jalons coches.

### 17347 beigesealkit

- Role : Beiges de repere : registre canonique signe pour la famille beige, acteur direct du volet 174.
- D : beigeplankkit, augetpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beige gagne un mode differentiel avec signature locale.

### 17348 beigegatekit

- Role : Beiges de repere : porte d acces avec erreurs explicites et reprise a la barre pour la famille beige, acteur direct du volet 174.
- D : beigesealkit, augetpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beige gagne un mode differentiel avec permissions explicites.

### 17349 beigelogkit

- Role : Beiges de repere : journal avec rotation et lecture rejouable pour la famille beige, acteur direct du volet 174.
- D : beigegatekit, augetpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beige gagne un mode differentiel avec retention parametree.

### 17350 beigepickkit

- Role : Beiges de repere : echantillonneur selectif pondere pour la famille beige, acteur direct du volet 174.
- D : beigelogkit, augetpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille beige gagne un mode differentiel avec poids ajustables.

## Lot 1736 (Berthes de voilage) (monolithes 17351 a 17360) —

### 17351 berthemarkkit

- Role : Berthes de voilage : marqueur et recherche rapide par empreinte pour la famille berthe, acteur direct du volet 174.
- D : learningkit, avoinefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille berthe gagne un mode differentiel avec empreintes stables.

### 17352 bertheguardkit

- Role : Berthes de voilage : sentinelle a seuils avec reprise mesuree pour la famille berthe, acteur direct du volet 174.
- D : berthemarkkit, avoinefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille berthe gagne un mode differentiel avec escalation encadree.

### 17353 bertheledgerkit

- Role : Berthes de voilage : etat des evenements horodate pour la famille berthe, acteur direct du volet 174.
- D : bertheguardkit, avoinefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille berthe gagne un mode differentiel avec export nettoye.

### 17354 berthedrillkit

- Role : Berthes de voilage : exercice complet de bout en bout avec rapport pour la famille berthe, acteur direct du volet 174.
- D : bertheledgerkit, avoinefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille berthe gagne un mode differentiel avec scenarios tournes.

### 17355 bertheplankkit

- Role : Berthes de voilage : cadre de resultats planifies et revus pour la famille berthe, acteur direct du volet 174.
- D : berthedrillkit, avoinefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille berthe gagne un mode differentiel avec jalons coches.

### 17356 berthesealkit

- Role : Berthes de voilage : registre canonique signe pour la famille berthe, acteur direct du volet 174.
- D : bertheplankkit, avoinefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille berthe gagne un mode differentiel avec signature locale.

### 17357 berthegatekit

- Role : Berthes de voilage : porte d acces avec erreurs explicites et reprise a la barre pour la famille berthe, acteur direct du volet 174.
- D : berthesealkit, avoinefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille berthe gagne un mode differentiel avec permissions explicites.

### 17358 berthelogkit

- Role : Berthes de voilage : journal avec rotation et lecture rejouable pour la famille berthe, acteur direct du volet 174.
- D : berthegatekit, avoinefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille berthe gagne un mode differentiel avec retention parametree.

### 17359 berthepickkit

- Role : Berthes de voilage : echantillonneur selectif pondere pour la famille berthe, acteur direct du volet 174.
- D : berthelogkit, avoinefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille berthe gagne un mode differentiel avec poids ajustables.

### 17360 berthefoldkit

- Role : Berthes de voilage : pliage de cas identiques avec consommation pour la famille berthe, acteur direct du volet 174.
- D : berthepickkit, avoinefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille berthe gagne un mode differentiel avec prises finies.

## Lot 1737 (Besognes de chantier) (monolithes 17361 a 17370) —

### 17361 besogneguardkit

- Role : Besognes de chantier : sentinelle a seuils avec reprise mesuree pour la famille besogne, acteur direct du volet 174.
- D : learningkit, balustrademarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille besogne gagne un mode differentiel avec escalation encadree.

### 17362 besogneledgerkit

- Role : Besognes de chantier : etat des evenements horodate pour la famille besogne, acteur direct du volet 174.
- D : besogneguardkit, balustrademarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille besogne gagne un mode differentiel avec export nettoye.

### 17363 besognedrillkit

- Role : Besognes de chantier : exercice complet de bout en bout avec rapport pour la famille besogne, acteur direct du volet 174.
- D : besogneledgerkit, balustrademarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille besogne gagne un mode differentiel avec scenarios tournes.

### 17364 besogneplankkit

- Role : Besognes de chantier : cadre de resultats planifies et revus pour la famille besogne, acteur direct du volet 174.
- D : besognedrillkit, balustrademarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille besogne gagne un mode differentiel avec jalons coches.

### 17365 besognesealkit

- Role : Besognes de chantier : registre canonique signe pour la famille besogne, acteur direct du volet 174.
- D : besogneplankkit, balustrademarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille besogne gagne un mode differentiel avec signature locale.

### 17366 besognegatekit

- Role : Besognes de chantier : porte d acces avec erreurs explicites et reprise a la barre pour la famille besogne, acteur direct du volet 174.
- D : besognesealkit, balustrademarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille besogne gagne un mode differentiel avec permissions explicites.

### 17367 besognelogkit

- Role : Besognes de chantier : journal avec rotation et lecture rejouable pour la famille besogne, acteur direct du volet 174.
- D : besognegatekit, balustrademarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille besogne gagne un mode differentiel avec retention parametree.

### 17368 besognepickkit

- Role : Besognes de chantier : echantillonneur selectif pondere pour la famille besogne, acteur direct du volet 174.
- D : besognelogkit, balustrademarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille besogne gagne un mode differentiel avec poids ajustables.

### 17369 besognefoldkit

- Role : Besognes de chantier : pliage de cas identiques avec consommation pour la famille besogne, acteur direct du volet 174.
- D : besognepickkit, balustrademarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille besogne gagne un mode differentiel avec prises finies.

### 17370 besognemarkkit

- Role : Besognes de chantier : marqueur et recherche rapide par empreinte pour la famille besogne, acteur direct du volet 174.
- D : besognefoldkit, balustrademarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille besogne gagne un mode differentiel avec empreintes stables.

## Lot 1738 (Bismuths de marquage) (monolithes 17371 a 17380) —

### 17371 bismuthledgerkit

- Role : Bismuths de marquage : etat des evenements horodate pour la famille bismuth, acteur direct du volet 174.
- D : learningkit, barbicheguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bismuth gagne un mode differentiel avec export nettoye.

### 17372 bismuthdrillkit

- Role : Bismuths de marquage : exercice complet de bout en bout avec rapport pour la famille bismuth, acteur direct du volet 174.
- D : bismuthledgerkit, barbicheguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille bismuth gagne un mode differentiel avec scenarios tournes.

### 17373 bismuthplankkit

- Role : Bismuths de marquage : cadre de resultats planifies et revus pour la famille bismuth, acteur direct du volet 174.
- D : bismuthdrillkit, barbicheguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bismuth gagne un mode differentiel avec jalons coches.

### 17374 bismuthsealkit

- Role : Bismuths de marquage : registre canonique signe pour la famille bismuth, acteur direct du volet 174.
- D : bismuthplankkit, barbicheguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bismuth gagne un mode differentiel avec signature locale.

### 17375 bismuthgatekit

- Role : Bismuths de marquage : porte d acces avec erreurs explicites et reprise a la barre pour la famille bismuth, acteur direct du volet 174.
- D : bismuthsealkit, barbicheguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bismuth gagne un mode differentiel avec permissions explicites.

### 17376 bismuthlogkit

- Role : Bismuths de marquage : journal avec rotation et lecture rejouable pour la famille bismuth, acteur direct du volet 174.
- D : bismuthgatekit, barbicheguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bismuth gagne un mode differentiel avec retention parametree.

### 17377 bismuthpickkit

- Role : Bismuths de marquage : echantillonneur selectif pondere pour la famille bismuth, acteur direct du volet 174.
- D : bismuthlogkit, barbicheguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bismuth gagne un mode differentiel avec poids ajustables.

### 17378 bismuthfoldkit

- Role : Bismuths de marquage : pliage de cas identiques avec consommation pour la famille bismuth, acteur direct du volet 174.
- D : bismuthpickkit, barbicheguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bismuth gagne un mode differentiel avec prises finies.

### 17379 bismuthmarkkit

- Role : Bismuths de marquage : marqueur et recherche rapide par empreinte pour la famille bismuth, acteur direct du volet 174.
- D : bismuthfoldkit, barbicheguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bismuth gagne un mode differentiel avec empreintes stables.

### 17380 bismuthguardkit

- Role : Bismuths de marquage : sentinelle a seuils avec reprise mesuree pour la famille bismuth, acteur direct du volet 174.
- D : bismuthmarkkit, barbicheguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bismuth gagne un mode differentiel avec escalation encadree.

## Lot 1739 (Bistouris de coupe) (monolithes 17381 a 17390) —

### 17381 bistouridrillkit

- Role : Bistouris de coupe : exercice complet de bout en bout avec rapport pour la famille bistouri, acteur direct du volet 174.
- D : learningkit, barrageledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille bistouri gagne un mode differentiel avec scenarios tournes.

### 17382 bistouriplankkit

- Role : Bistouris de coupe : cadre de resultats planifies et revus pour la famille bistouri, acteur direct du volet 174.
- D : bistouridrillkit, barrageledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bistouri gagne un mode differentiel avec jalons coches.

### 17383 bistourisealkit

- Role : Bistouris de coupe : registre canonique signe pour la famille bistouri, acteur direct du volet 174.
- D : bistouriplankkit, barrageledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bistouri gagne un mode differentiel avec signature locale.

### 17384 bistourigatekit

- Role : Bistouris de coupe : porte d acces avec erreurs explicites et reprise a la barre pour la famille bistouri, acteur direct du volet 174.
- D : bistourisealkit, barrageledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bistouri gagne un mode differentiel avec permissions explicites.

### 17385 bistourilogkit

- Role : Bistouris de coupe : journal avec rotation et lecture rejouable pour la famille bistouri, acteur direct du volet 174.
- D : bistourigatekit, barrageledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bistouri gagne un mode differentiel avec retention parametree.

### 17386 bistouripickkit

- Role : Bistouris de coupe : echantillonneur selectif pondere pour la famille bistouri, acteur direct du volet 174.
- D : bistourilogkit, barrageledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bistouri gagne un mode differentiel avec poids ajustables.

### 17387 bistourifoldkit

- Role : Bistouris de coupe : pliage de cas identiques avec consommation pour la famille bistouri, acteur direct du volet 174.
- D : bistouripickkit, barrageledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bistouri gagne un mode differentiel avec prises finies.

### 17388 bistourimarkkit

- Role : Bistouris de coupe : marqueur et recherche rapide par empreinte pour la famille bistouri, acteur direct du volet 174.
- D : bistourifoldkit, barrageledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bistouri gagne un mode differentiel avec empreintes stables.

### 17389 bistouriguardkit

- Role : Bistouris de coupe : sentinelle a seuils avec reprise mesuree pour la famille bistouri, acteur direct du volet 174.
- D : bistourimarkkit, barrageledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bistouri gagne un mode differentiel avec escalation encadree.

### 17390 bistouriledgerkit

- Role : Bistouris de coupe : etat des evenements horodate pour la famille bistouri, acteur direct du volet 174.
- D : bistouriguardkit, barrageledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bistouri gagne un mode differentiel avec export nettoye.

## Lot 1740 (Bocaux de scellage) (monolithes 17391 a 17400) —

### 17391 bocalplankkit

- Role : Bocaux de scellage : cadre de resultats planifies et revus pour la famille bocal, acteur direct du volet 174.
- D : learningkit, barriquedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bocal gagne un mode differentiel avec jalons coches.

### 17392 bocalsealkit

- Role : Bocaux de scellage : registre canonique signe pour la famille bocal, acteur direct du volet 174.
- D : bocalplankkit, barriquedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bocal gagne un mode differentiel avec signature locale.

### 17393 bocalgatekit

- Role : Bocaux de scellage : porte d acces avec erreurs explicites et reprise a la barre pour la famille bocal, acteur direct du volet 174.
- D : bocalsealkit, barriquedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bocal gagne un mode differentiel avec permissions explicites.

### 17394 bocallogkit

- Role : Bocaux de scellage : journal avec rotation et lecture rejouable pour la famille bocal, acteur direct du volet 174.
- D : bocalgatekit, barriquedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bocal gagne un mode differentiel avec retention parametree.

### 17395 bocalpickkit

- Role : Bocaux de scellage : echantillonneur selectif pondere pour la famille bocal, acteur direct du volet 174.
- D : bocallogkit, barriquedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bocal gagne un mode differentiel avec poids ajustables.

### 17396 bocalfoldkit

- Role : Bocaux de scellage : pliage de cas identiques avec consommation pour la famille bocal, acteur direct du volet 174.
- D : bocalpickkit, barriquedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bocal gagne un mode differentiel avec prises finies.

### 17397 bocalmarkkit

- Role : Bocaux de scellage : marqueur et recherche rapide par empreinte pour la famille bocal, acteur direct du volet 174.
- D : bocalfoldkit, barriquedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bocal gagne un mode differentiel avec empreintes stables.

### 17398 bocalguardkit

- Role : Bocaux de scellage : sentinelle a seuils avec reprise mesuree pour la famille bocal, acteur direct du volet 174.
- D : bocalmarkkit, barriquedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bocal gagne un mode differentiel avec escalation encadree.

### 17399 bocalledgerkit

- Role : Bocaux de scellage : etat des evenements horodate pour la famille bocal, acteur direct du volet 174.
- D : bocalguardkit, barriquedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille bocal gagne un mode differentiel avec export nettoye.

### 17400 bocaldrillkit

- Role : Bocaux de scellage : exercice complet de bout en bout avec rapport pour la famille bocal, acteur direct du volet 174.
- D : bocalledgerkit, barriquedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille bocal gagne un mode differentiel avec scenarios tournes.  
Fin du volet 174 (17301 a 17400).
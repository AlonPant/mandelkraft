# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 307 (30601 a 30700)

Volet 307 : 100 monolithes numerotes de 30601 a 30700, dependances et noms verifies mecaniquement contre les volets 1 a 306 (volets 1 a 306), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 306, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 30700.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 306 issus des canvases livres, ranges de 3060 a 3070 avec rappel des volets 1 a 306 et des precints dump.  

## Createur de familles de themes (prefixe|theme) —

airelle|Airelles de rive de delta  
ajoncs|Ajoncss de silo de ferme  
alceste|Alcestes de tour de guet  
aleezza|Aleezzas de usine de verre  
algesie|Algesies de vallee de source  
alkane|Alkanes de wharf de peche  
alluvion|Alluvions de xystes de villa  
aloez|Aloezs de yard de gare  
alpaga|Alpagas de zocalo de plaza  
alphaaa|Alphaaas de annexe de mairie  

## Lot 3060 (Airelles de rive de delta) (monolithes 30601 a 30610) —

### 30601 airellesealkit

- Role : Airelles de rive de delta : registre canonique signe pour la famille airelle, acteur direct du volet 307.
- D : learningkit, admiralplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille airelle gagne un mode differentiel avec signature locale.

### 30602 airellegatekit

- Role : Airelles de rive de delta : porte d acces avec erreurs explicites et reprise a la barre pour la famille airelle, acteur direct du volet 307.
- D : airellesealkit, admiralplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille airelle gagne un mode differentiel avec permissions explicites.

### 30603 airellelogkit

- Role : Airelles de rive de delta : journal avec rotation et lecture rejouable pour la famille airelle, acteur direct du volet 307.
- D : airellegatekit, admiralplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille airelle gagne un mode differentiel avec retention parametree.

### 30604 airellepickkit

- Role : Airelles de rive de delta : echantillonneur selectif pondere pour la famille airelle, acteur direct du volet 307.
- D : airellelogkit, admiralplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille airelle gagne un mode differentiel avec poids ajustables.

### 30605 airellefoldkit

- Role : Airelles de rive de delta : pliage de cas identiques avec consommation pour la famille airelle, acteur direct du volet 307.
- D : airellepickkit, admiralplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille airelle gagne un mode differentiel avec prises finies.

### 30606 airellemarkkit

- Role : Airelles de rive de delta : marqueur et recherche rapide par empreinte pour la famille airelle, acteur direct du volet 307.
- D : airellefoldkit, admiralplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille airelle gagne un mode differentiel avec empreintes stables.

### 30607 airelleguardkit

- Role : Airelles de rive de delta : sentinelle a seuils avec reprise mesuree pour la famille airelle, acteur direct du volet 307.
- D : airellemarkkit, admiralplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille airelle gagne un mode differentiel avec escalation encadree.

### 30608 airelleledgerkit

- Role : Airelles de rive de delta : etat des evenements horodate pour la famille airelle, acteur direct du volet 307.
- D : airelleguardkit, admiralplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille airelle gagne un mode differentiel avec export nettoye.

### 30609 airelledrillkit

- Role : Airelles de rive de delta : exercice complet de bout en bout avec rapport pour la famille airelle, acteur direct du volet 307.
- D : airelleledgerkit, admiralplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, algesie, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille airelle gagne un mode differentiel avec scenarios tournes.

### 30610 airelleplankkit

- Role : Airelles de rive de delta : cadre de resultats planifies et revus pour la famille airelle, acteur direct du volet 307.
- D : airelledrillkit, admiralplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille airelle gagne un mode differentiel avec jalons coches.

## Lot 3061 (Ajoncss de silo de ferme) (monolithes 30611 a 30620) —

### 30611 ajoncsgatekit

- Role : Ajoncss de silo de ferme : porte d acces avec erreurs explicites et reprise a la barre pour la famille ajoncs, acteur direct du volet 307.
- D : learningkit, adonidesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ajoncs gagne un mode differentiel avec permissions explicites.

### 30612 ajoncslogkit

- Role : Ajoncss de silo de ferme : journal avec rotation et lecture rejouable pour la famille ajoncs, acteur direct du volet 307.
- D : ajoncsgatekit, adonidesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ajoncs gagne un mode differentiel avec retention parametree.

### 30613 ajoncspickkit

- Role : Ajoncss de silo de ferme : echantillonneur selectif pondere pour la famille ajoncs, acteur direct du volet 307.
- D : ajoncslogkit, adonidesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ajoncs gagne un mode differentiel avec poids ajustables.

### 30614 ajoncsfoldkit

- Role : Ajoncss de silo de ferme : pliage de cas identiques avec consommation pour la famille ajoncs, acteur direct du volet 307.
- D : ajoncspickkit, adonidesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ajoncs gagne un mode differentiel avec prises finies.

### 30615 ajoncsmarkkit

- Role : Ajoncss de silo de ferme : marqueur et recherche rapide par empreinte pour la famille ajoncs, acteur direct du volet 307.
- D : ajoncsfoldkit, adonidesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ajoncs gagne un mode differentiel avec empreintes stables.

### 30616 ajoncsguardkit

- Role : Ajoncss de silo de ferme : sentinelle a seuils avec reprise mesuree pour la famille ajoncs, acteur direct du volet 307.
- D : ajoncsmarkkit, adonidesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ajoncs gagne un mode differentiel avec escalation encadree.

### 30617 ajoncsledgerkit

- Role : Ajoncss de silo de ferme : etat des evenements horodate pour la famille ajoncs, acteur direct du volet 307.
- D : ajoncsguardkit, adonidesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ajoncs gagne un mode differentiel avec export nettoye.

### 30618 ajoncsdrillkit

- Role : Ajoncss de silo de ferme : exercice complet de bout en bout avec rapport pour la famille ajoncs, acteur direct du volet 307.
- D : ajoncsledgerkit, adonidesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, algesie, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille ajoncs gagne un mode differentiel avec scenarios tournes.

### 30619 ajoncsplankkit

- Role : Ajoncss de silo de ferme : cadre de resultats planifies et revus pour la famille ajoncs, acteur direct du volet 307.
- D : ajoncsdrillkit, adonidesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ajoncs gagne un mode differentiel avec jalons coches.

### 30620 ajoncssealkit

- Role : Ajoncss de silo de ferme : registre canonique signe pour la famille ajoncs, acteur direct du volet 307.
- D : ajoncsplankkit, adonidesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ajoncs gagne un mode differentiel avec signature locale.

## Lot 3062 (Alcestes de tour de guet) (monolithes 30621 a 30630) —

### 30621 alcestelogkit

- Role : Alcestes de tour de guet : journal avec rotation et lecture rejouable pour la famille alceste, acteur direct du volet 307.
- D : learningkit, adventsgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alceste gagne un mode differentiel avec retention parametree.

### 30622 alcestepickkit

- Role : Alcestes de tour de guet : echantillonneur selectif pondere pour la famille alceste, acteur direct du volet 307.
- D : alcestelogkit, adventsgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alceste gagne un mode differentiel avec poids ajustables.

### 30623 alcestefoldkit

- Role : Alcestes de tour de guet : pliage de cas identiques avec consommation pour la famille alceste, acteur direct du volet 307.
- D : alcestepickkit, adventsgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alceste gagne un mode differentiel avec prises finies.

### 30624 alcestemarkkit

- Role : Alcestes de tour de guet : marqueur et recherche rapide par empreinte pour la famille alceste, acteur direct du volet 307.
- D : alcestefoldkit, adventsgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alceste gagne un mode differentiel avec empreintes stables.

### 30625 alcesteguardkit

- Role : Alcestes de tour de guet : sentinelle a seuils avec reprise mesuree pour la famille alceste, acteur direct du volet 307.
- D : alcestemarkkit, adventsgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alceste gagne un mode differentiel avec escalation encadree.

### 30626 alcesteledgerkit

- Role : Alcestes de tour de guet : etat des evenements horodate pour la famille alceste, acteur direct du volet 307.
- D : alcesteguardkit, adventsgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alceste gagne un mode differentiel avec export nettoye.

### 30627 alcestedrillkit

- Role : Alcestes de tour de guet : exercice complet de bout en bout avec rapport pour la famille alceste, acteur direct du volet 307.
- D : alcesteledgerkit, adventsgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, algesie, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille alceste gagne un mode differentiel avec scenarios tournes.

### 30628 alcesteplankkit

- Role : Alcestes de tour de guet : cadre de resultats planifies et revus pour la famille alceste, acteur direct du volet 307.
- D : alcestedrillkit, adventsgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alceste gagne un mode differentiel avec jalons coches.

### 30629 alcestesealkit

- Role : Alcestes de tour de guet : registre canonique signe pour la famille alceste, acteur direct du volet 307.
- D : alcesteplankkit, adventsgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alceste gagne un mode differentiel avec signature locale.

### 30630 alcestegatekit

- Role : Alcestes de tour de guet : porte d acces avec erreurs explicites et reprise a la barre pour la famille alceste, acteur direct du volet 307.
- D : alcestesealkit, adventsgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alceste gagne un mode differentiel avec permissions explicites.

## Lot 3063 (Aleezzas de usine de verre) (monolithes 30631 a 30640) —

### 30631 aleezzapickkit

- Role : Aleezzas de usine de verre : echantillonneur selectif pondere pour la famille aleezza, acteur direct du volet 307.
- D : learningkit, aegilopslogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aleezza gagne un mode differentiel avec poids ajustables.

### 30632 aleezzafoldkit

- Role : Aleezzas de usine de verre : pliage de cas identiques avec consommation pour la famille aleezza, acteur direct du volet 307.
- D : aleezzapickkit, aegilopslogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aleezza gagne un mode differentiel avec prises finies.

### 30633 aleezzamarkkit

- Role : Aleezzas de usine de verre : marqueur et recherche rapide par empreinte pour la famille aleezza, acteur direct du volet 307.
- D : aleezzafoldkit, aegilopslogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aleezza gagne un mode differentiel avec empreintes stables.

### 30634 aleezzaguardkit

- Role : Aleezzas de usine de verre : sentinelle a seuils avec reprise mesuree pour la famille aleezza, acteur direct du volet 307.
- D : aleezzamarkkit, aegilopslogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aleezza gagne un mode differentiel avec escalation encadree.

### 30635 aleezzaledgerkit

- Role : Aleezzas de usine de verre : etat des evenements horodate pour la famille aleezza, acteur direct du volet 307.
- D : aleezzaguardkit, aegilopslogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aleezza gagne un mode differentiel avec export nettoye.

### 30636 aleezzadrillkit

- Role : Aleezzas de usine de verre : exercice complet de bout en bout avec rapport pour la famille aleezza, acteur direct du volet 307.
- D : aleezzaledgerkit, aegilopslogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, algesie, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille aleezza gagne un mode differentiel avec scenarios tournes.

### 30637 aleezzaplankkit

- Role : Aleezzas de usine de verre : cadre de resultats planifies et revus pour la famille aleezza, acteur direct du volet 307.
- D : aleezzadrillkit, aegilopslogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aleezza gagne un mode differentiel avec jalons coches.

### 30638 aleezzasealkit

- Role : Aleezzas de usine de verre : registre canonique signe pour la famille aleezza, acteur direct du volet 307.
- D : aleezzaplankkit, aegilopslogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aleezza gagne un mode differentiel avec signature locale.

### 30639 aleezzagatekit

- Role : Aleezzas de usine de verre : porte d acces avec erreurs explicites et reprise a la barre pour la famille aleezza, acteur direct du volet 307.
- D : aleezzasealkit, aegilopslogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aleezza gagne un mode differentiel avec permissions explicites.

### 30640 aleezzalogkit

- Role : Aleezzas de usine de verre : journal avec rotation et lecture rejouable pour la famille aleezza, acteur direct du volet 307.
- D : aleezzagatekit, aegilopslogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aleezza gagne un mode differentiel avec retention parametree.

## Lot 3064 (Algesies de vallee de source) (monolithes 30641 a 30650) —

### 30641 algesiefoldkit

- Role : Algesies de vallee de source : pliage de cas identiques avec consommation pour la famille algesie, acteur direct du volet 307.
- D : learningkit, aerozeppickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille algesie gagne un mode differentiel avec prises finies.

### 30642 algesiemarkkit

- Role : Algesies de vallee de source : marqueur et recherche rapide par empreinte pour la famille algesie, acteur direct du volet 307.
- D : algesiefoldkit, aerozeppickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille algesie gagne un mode differentiel avec empreintes stables.

### 30643 algesieguardkit

- Role : Algesies de vallee de source : sentinelle a seuils avec reprise mesuree pour la famille algesie, acteur direct du volet 307.
- D : algesiemarkkit, aerozeppickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille algesie gagne un mode differentiel avec escalation encadree.

### 30644 algesieledgerkit

- Role : Algesies de vallee de source : etat des evenements horodate pour la famille algesie, acteur direct du volet 307.
- D : algesieguardkit, aerozeppickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille algesie gagne un mode differentiel avec export nettoye.

### 30645 algesiedrillkit

- Role : Algesies de vallee de source : exercice complet de bout en bout avec rapport pour la famille algesie, acteur direct du volet 307.
- D : algesieledgerkit, aerozeppickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, algesie, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille algesie gagne un mode differentiel avec scenarios tournes.

### 30646 algesieplankkit

- Role : Algesies de vallee de source : cadre de resultats planifies et revus pour la famille algesie, acteur direct du volet 307.
- D : algesiedrillkit, aerozeppickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille algesie gagne un mode differentiel avec jalons coches.

### 30647 algesiesealkit

- Role : Algesies de vallee de source : registre canonique signe pour la famille algesie, acteur direct du volet 307.
- D : algesieplankkit, aerozeppickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille algesie gagne un mode differentiel avec signature locale.

### 30648 algesiegatekit

- Role : Algesies de vallee de source : porte d acces avec erreurs explicites et reprise a la barre pour la famille algesie, acteur direct du volet 307.
- D : algesiesealkit, aerozeppickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille algesie gagne un mode differentiel avec permissions explicites.

### 30649 algesielogkit

- Role : Algesies de vallee de source : journal avec rotation et lecture rejouable pour la famille algesie, acteur direct du volet 307.
- D : algesiegatekit, aerozeppickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille algesie gagne un mode differentiel avec retention parametree.

### 30650 algesiepickkit

- Role : Algesies de vallee de source : echantillonneur selectif pondere pour la famille algesie, acteur direct du volet 307.
- D : algesielogkit, aerozeppickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille algesie gagne un mode differentiel avec poids ajustables.

## Lot 3065 (Alkanes de wharf de peche) (monolithes 30651 a 30660) —

### 30651 alkanemarkkit

- Role : Alkanes de wharf de peche : marqueur et recherche rapide par empreinte pour la famille alkane, acteur direct du volet 307.
- D : learningkit, affichefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alkane gagne un mode differentiel avec empreintes stables.

### 30652 alkaneguardkit

- Role : Alkanes de wharf de peche : sentinelle a seuils avec reprise mesuree pour la famille alkane, acteur direct du volet 307.
- D : alkanemarkkit, affichefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alkane gagne un mode differentiel avec escalation encadree.

### 30653 alkaneledgerkit

- Role : Alkanes de wharf de peche : etat des evenements horodate pour la famille alkane, acteur direct du volet 307.
- D : alkaneguardkit, affichefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alkane gagne un mode differentiel avec export nettoye.

### 30654 alkanedrillkit

- Role : Alkanes de wharf de peche : exercice complet de bout en bout avec rapport pour la famille alkane, acteur direct du volet 307.
- D : alkaneledgerkit, affichefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, algesie, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille alkane gagne un mode differentiel avec scenarios tournes.

### 30655 alkaneplankkit

- Role : Alkanes de wharf de peche : cadre de resultats planifies et revus pour la famille alkane, acteur direct du volet 307.
- D : alkanedrillkit, affichefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alkane gagne un mode differentiel avec jalons coches.

### 30656 alkanesealkit

- Role : Alkanes de wharf de peche : registre canonique signe pour la famille alkane, acteur direct du volet 307.
- D : alkaneplankkit, affichefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alkane gagne un mode differentiel avec signature locale.

### 30657 alkanegatekit

- Role : Alkanes de wharf de peche : porte d acces avec erreurs explicites et reprise a la barre pour la famille alkane, acteur direct du volet 307.
- D : alkanesealkit, affichefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alkane gagne un mode differentiel avec permissions explicites.

### 30658 alkanelogkit

- Role : Alkanes de wharf de peche : journal avec rotation et lecture rejouable pour la famille alkane, acteur direct du volet 307.
- D : alkanegatekit, affichefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alkane gagne un mode differentiel avec retention parametree.

### 30659 alkanepickkit

- Role : Alkanes de wharf de peche : echantillonneur selectif pondere pour la famille alkane, acteur direct du volet 307.
- D : alkanelogkit, affichefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alkane gagne un mode differentiel avec poids ajustables.

### 30660 alkanefoldkit

- Role : Alkanes de wharf de peche : pliage de cas identiques avec consommation pour la famille alkane, acteur direct du volet 307.
- D : alkanepickkit, affichefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alkane gagne un mode differentiel avec prises finies.

## Lot 3066 (Alluvions de xystes de villa) (monolithes 30661 a 30670) —

### 30661 alluvionguardkit

- Role : Alluvions de xystes de villa : sentinelle a seuils avec reprise mesuree pour la famille alluvion, acteur direct du volet 307.
- D : learningkit, agaricmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alluvion gagne un mode differentiel avec escalation encadree.

### 30662 alluvionledgerkit

- Role : Alluvions de xystes de villa : etat des evenements horodate pour la famille alluvion, acteur direct du volet 307.
- D : alluvionguardkit, agaricmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alluvion gagne un mode differentiel avec export nettoye.

### 30663 alluviondrillkit

- Role : Alluvions de xystes de villa : exercice complet de bout en bout avec rapport pour la famille alluvion, acteur direct du volet 307.
- D : alluvionledgerkit, agaricmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, algesie, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille alluvion gagne un mode differentiel avec scenarios tournes.

### 30664 alluvionplankkit

- Role : Alluvions de xystes de villa : cadre de resultats planifies et revus pour la famille alluvion, acteur direct du volet 307.
- D : alluviondrillkit, agaricmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alluvion gagne un mode differentiel avec jalons coches.

### 30665 alluvionsealkit

- Role : Alluvions de xystes de villa : registre canonique signe pour la famille alluvion, acteur direct du volet 307.
- D : alluvionplankkit, agaricmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alluvion gagne un mode differentiel avec signature locale.

### 30666 alluviongatekit

- Role : Alluvions de xystes de villa : porte d acces avec erreurs explicites et reprise a la barre pour la famille alluvion, acteur direct du volet 307.
- D : alluvionsealkit, agaricmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alluvion gagne un mode differentiel avec permissions explicites.

### 30667 alluvionlogkit

- Role : Alluvions de xystes de villa : journal avec rotation et lecture rejouable pour la famille alluvion, acteur direct du volet 307.
- D : alluviongatekit, agaricmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alluvion gagne un mode differentiel avec retention parametree.

### 30668 alluvionpickkit

- Role : Alluvions de xystes de villa : echantillonneur selectif pondere pour la famille alluvion, acteur direct du volet 307.
- D : alluvionlogkit, agaricmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alluvion gagne un mode differentiel avec poids ajustables.

### 30669 alluvionfoldkit

- Role : Alluvions de xystes de villa : pliage de cas identiques avec consommation pour la famille alluvion, acteur direct du volet 307.
- D : alluvionpickkit, agaricmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alluvion gagne un mode differentiel avec prises finies.

### 30670 alluvionmarkkit

- Role : Alluvions de xystes de villa : marqueur et recherche rapide par empreinte pour la famille alluvion, acteur direct du volet 307.
- D : alluvionfoldkit, agaricmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alluvion gagne un mode differentiel avec empreintes stables.

## Lot 3067 (Aloezs de yard de gare) (monolithes 30671 a 30680) —

### 30671 aloezledgerkit

- Role : Aloezs de yard de gare : etat des evenements horodate pour la famille aloez, acteur direct du volet 307.
- D : learningkit, aglaoniqueguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aloez gagne un mode differentiel avec export nettoye.

### 30672 aloezdrillkit

- Role : Aloezs de yard de gare : exercice complet de bout en bout avec rapport pour la famille aloez, acteur direct du volet 307.
- D : aloezledgerkit, aglaoniqueguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, algesie, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille aloez gagne un mode differentiel avec scenarios tournes.

### 30673 aloezplankkit

- Role : Aloezs de yard de gare : cadre de resultats planifies et revus pour la famille aloez, acteur direct du volet 307.
- D : aloezdrillkit, aglaoniqueguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aloez gagne un mode differentiel avec jalons coches.

### 30674 aloezsealkit

- Role : Aloezs de yard de gare : registre canonique signe pour la famille aloez, acteur direct du volet 307.
- D : aloezplankkit, aglaoniqueguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aloez gagne un mode differentiel avec signature locale.

### 30675 aloezgatekit

- Role : Aloezs de yard de gare : porte d acces avec erreurs explicites et reprise a la barre pour la famille aloez, acteur direct du volet 307.
- D : aloezsealkit, aglaoniqueguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aloez gagne un mode differentiel avec permissions explicites.

### 30676 aloezlogkit

- Role : Aloezs de yard de gare : journal avec rotation et lecture rejouable pour la famille aloez, acteur direct du volet 307.
- D : aloezgatekit, aglaoniqueguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aloez gagne un mode differentiel avec retention parametree.

### 30677 aloezpickkit

- Role : Aloezs de yard de gare : echantillonneur selectif pondere pour la famille aloez, acteur direct du volet 307.
- D : aloezlogkit, aglaoniqueguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aloez gagne un mode differentiel avec poids ajustables.

### 30678 aloezfoldkit

- Role : Aloezs de yard de gare : pliage de cas identiques avec consommation pour la famille aloez, acteur direct du volet 307.
- D : aloezpickkit, aglaoniqueguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aloez gagne un mode differentiel avec prises finies.

### 30679 aloezmarkkit

- Role : Aloezs de yard de gare : marqueur et recherche rapide par empreinte pour la famille aloez, acteur direct du volet 307.
- D : aloezfoldkit, aglaoniqueguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aloez gagne un mode differentiel avec empreintes stables.

### 30680 aloezguardkit

- Role : Aloezs de yard de gare : sentinelle a seuils avec reprise mesuree pour la famille aloez, acteur direct du volet 307.
- D : aloezmarkkit, aglaoniqueguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aloez gagne un mode differentiel avec escalation encadree.

## Lot 3068 (Alpagas de zocalo de plaza) (monolithes 30681 a 30690) —

### 30681 alpagadrillkit

- Role : Alpagas de zocalo de plaza : exercice complet de bout en bout avec rapport pour la famille alpaga, acteur direct du volet 307.
- D : learningkit, agoutiledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, algesie, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille alpaga gagne un mode differentiel avec scenarios tournes.

### 30682 alpagaplankkit

- Role : Alpagas de zocalo de plaza : cadre de resultats planifies et revus pour la famille alpaga, acteur direct du volet 307.
- D : alpagadrillkit, agoutiledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alpaga gagne un mode differentiel avec jalons coches.

### 30683 alpagasealkit

- Role : Alpagas de zocalo de plaza : registre canonique signe pour la famille alpaga, acteur direct du volet 307.
- D : alpagaplankkit, agoutiledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alpaga gagne un mode differentiel avec signature locale.

### 30684 alpagagatekit

- Role : Alpagas de zocalo de plaza : porte d acces avec erreurs explicites et reprise a la barre pour la famille alpaga, acteur direct du volet 307.
- D : alpagasealkit, agoutiledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alpaga gagne un mode differentiel avec permissions explicites.

### 30685 alpagalogkit

- Role : Alpagas de zocalo de plaza : journal avec rotation et lecture rejouable pour la famille alpaga, acteur direct du volet 307.
- D : alpagagatekit, agoutiledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alpaga gagne un mode differentiel avec retention parametree.

### 30686 alpagapickkit

- Role : Alpagas de zocalo de plaza : echantillonneur selectif pondere pour la famille alpaga, acteur direct du volet 307.
- D : alpagalogkit, agoutiledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alpaga gagne un mode differentiel avec poids ajustables.

### 30687 alpagafoldkit

- Role : Alpagas de zocalo de plaza : pliage de cas identiques avec consommation pour la famille alpaga, acteur direct du volet 307.
- D : alpagapickkit, agoutiledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alpaga gagne un mode differentiel avec prises finies.

### 30688 alpagamarkkit

- Role : Alpagas de zocalo de plaza : marqueur et recherche rapide par empreinte pour la famille alpaga, acteur direct du volet 307.
- D : alpagafoldkit, agoutiledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alpaga gagne un mode differentiel avec empreintes stables.

### 30689 alpagaguardkit

- Role : Alpagas de zocalo de plaza : sentinelle a seuils avec reprise mesuree pour la famille alpaga, acteur direct du volet 307.
- D : alpagamarkkit, agoutiledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alpaga gagne un mode differentiel avec escalation encadree.

### 30690 alpagaledgerkit

- Role : Alpagas de zocalo de plaza : etat des evenements horodate pour la famille alpaga, acteur direct du volet 307.
- D : alpagaguardkit, agoutiledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alpaga gagne un mode differentiel avec export nettoye.

## Lot 3069 (Alphaaas de annexe de mairie) (monolithes 30691 a 30700) —

### 30691 alphaaaplankkit

- Role : Alphaaas de annexe de mairie : cadre de resultats planifies et revus pour la famille alphaaa, acteur direct du volet 307.
- D : learningkit, ailantedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alphaaa gagne un mode differentiel avec jalons coches.

### 30692 alphaaasealkit

- Role : Alphaaas de annexe de mairie : registre canonique signe pour la famille alphaaa, acteur direct du volet 307.
- D : alphaaaplankkit, ailantedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alphaaa gagne un mode differentiel avec signature locale.

### 30693 alphaaagatekit

- Role : Alphaaas de annexe de mairie : porte d acces avec erreurs explicites et reprise a la barre pour la famille alphaaa, acteur direct du volet 307.
- D : alphaaasealkit, ailantedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alphaaa gagne un mode differentiel avec permissions explicites.

### 30694 alphaaalogkit

- Role : Alphaaas de annexe de mairie : journal avec rotation et lecture rejouable pour la famille alphaaa, acteur direct du volet 307.
- D : alphaaagatekit, ailantedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alphaaa gagne un mode differentiel avec retention parametree.

### 30695 alphaaapickkit

- Role : Alphaaas de annexe de mairie : echantillonneur selectif pondere pour la famille alphaaa, acteur direct du volet 307.
- D : alphaaalogkit, ailantedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alphaaa gagne un mode differentiel avec poids ajustables.

### 30696 alphaaafoldkit

- Role : Alphaaas de annexe de mairie : pliage de cas identiques avec consommation pour la famille alphaaa, acteur direct du volet 307.
- D : alphaaapickkit, ailantedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alphaaa gagne un mode differentiel avec prises finies.

### 30697 alphaaamarkkit

- Role : Alphaaas de annexe de mairie : marqueur et recherche rapide par empreinte pour la famille alphaaa, acteur direct du volet 307.
- D : alphaaafoldkit, ailantedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alphaaa gagne un mode differentiel avec empreintes stables.

### 30698 alphaaaguardkit

- Role : Alphaaas de annexe de mairie : sentinelle a seuils avec reprise mesuree pour la famille alphaaa, acteur direct du volet 307.
- D : alphaaamarkkit, ailantedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alphaaa gagne un mode differentiel avec escalation encadree.

### 30699 alphaaaledgerkit

- Role : Alphaaas de annexe de mairie : etat des evenements horodate pour la famille alphaaa, acteur direct du volet 307.
- D : alphaaaguardkit, ailantedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, algesie, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille alphaaa gagne un mode differentiel avec export nettoye.

### 30700 alphaaadrillkit

- Role : Alphaaas de annexe de mairie : exercice complet de bout en bout avec rapport pour la famille alphaaa, acteur direct du volet 307.
- D : alphaaaledgerkit, ailantedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, algesie, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille alphaaa gagne un mode differentiel avec scenarios tournes.  
Fin du volet 307 (30601 a 30700).

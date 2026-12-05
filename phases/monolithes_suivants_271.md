# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 271 (27001 a 27100)

Volet 271 : 100 monolithes numerotes de 27001 a 27100, dependances et noms verifies mecaniquement contre les volets 1 a 270 (volets 1 a 270), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 270, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 27100.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 270 issus des canvases livres, ranges de 2700 a 2710 avec rappel des volets 1 a 270 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

troubadour|Troubadours de taverne  
troupeau|Troupeaux de draille  
trousse|Trousses de chirurgien  
truelle|Truelles de mortier  
tuilerie|Tuileries de champ  
tunnel|Tunnels de mine  
tuyau|Tuyaux de cheminee  
vapeur|Vapeurs de locomotive  
vasque|Vasques de lavabo  
verger|Vergers de normandie

## Lot 2700 (Troubadours de taverne) (monolithes 27001 a 27010) —

### 27001 troubadoursealkit

- Role : Troubadours de taverne : registre canonique signe pour la famille troubadour, acteur direct du volet 271.
- D : learningkit, trempeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille troubadour gagne un mode differentiel avec signature locale.

### 27002 troubadourgatekit

- Role : Troubadours de taverne : porte d acces avec erreurs explicites et reprise a la barre pour la famille troubadour, acteur direct du volet 271.
- D : troubadoursealkit, trempeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille troubadour gagne un mode differentiel avec permissions explicites.

### 27003 troubadourlogkit

- Role : Troubadours de taverne : journal avec rotation et lecture rejouable pour la famille troubadour, acteur direct du volet 271.
- D : troubadourgatekit, trempeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille troubadour gagne un mode differentiel avec retention parametree.

### 27004 troubadourpickkit

- Role : Troubadours de taverne : echantillonneur selectif pondere pour la famille troubadour, acteur direct du volet 271.
- D : troubadourlogkit, trempeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille troubadour gagne un mode differentiel avec poids ajustables.

### 27005 troubadourfoldkit

- Role : Troubadours de taverne : pliage de cas identiques avec consommation pour la famille troubadour, acteur direct du volet 271.
- D : troubadourpickkit, trempeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille troubadour gagne un mode differentiel avec prises finies.

### 27006 troubadourmarkkit

- Role : Troubadours de taverne : marqueur et recherche rapide par empreinte pour la famille troubadour, acteur direct du volet 271.
- D : troubadourfoldkit, trempeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille troubadour gagne un mode differentiel avec empreintes stables.

### 27007 troubadourguardkit

- Role : Troubadours de taverne : sentinelle a seuils avec reprise mesuree pour la famille troubadour, acteur direct du volet 271.
- D : troubadourmarkkit, trempeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille troubadour gagne un mode differentiel avec escalation encadree.

### 27008 troubadourledgerkit

- Role : Troubadours de taverne : etat des evenements horodate pour la famille troubadour, acteur direct du volet 271.
- D : troubadourguardkit, trempeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille troubadour gagne un mode differentiel avec export nettoye.

### 27009 troubadourdrillkit

- Role : Troubadours de taverne : exercice complet de bout en bout avec rapport pour la famille troubadour, acteur direct du volet 271.
- D : troubadourledgerkit, trempeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille troubadour gagne un mode differentiel avec scenarios tournes.

### 27010 troubadourplankkit

- Role : Troubadours de taverne : cadre de resultats planifies et revus pour la famille troubadour, acteur direct du volet 271.
- D : troubadourdrillkit, trempeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille troubadour gagne un mode differentiel avec jalons coches.

## Lot 2701 (Troupeaux de draille) (monolithes 27011 a 27020) —

### 27011 troupeaugatekit

- Role : Troupeaux de draille : porte d acces avec erreurs explicites et reprise a la barre pour la famille troupeau, acteur direct du volet 271.
- D : learningkit, tressesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille troupeau gagne un mode differentiel avec permissions explicites.

### 27012 troupeaulogkit

- Role : Troupeaux de draille : journal avec rotation et lecture rejouable pour la famille troupeau, acteur direct du volet 271.
- D : troupeaugatekit, tressesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille troupeau gagne un mode differentiel avec retention parametree.

### 27013 troupeaupickkit

- Role : Troupeaux de draille : echantillonneur selectif pondere pour la famille troupeau, acteur direct du volet 271.
- D : troupeaulogkit, tressesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille troupeau gagne un mode differentiel avec poids ajustables.

### 27014 troupeaufoldkit

- Role : Troupeaux de draille : pliage de cas identiques avec consommation pour la famille troupeau, acteur direct du volet 271.
- D : troupeaupickkit, tressesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille troupeau gagne un mode differentiel avec prises finies.

### 27015 troupeaumarkkit

- Role : Troupeaux de draille : marqueur et recherche rapide par empreinte pour la famille troupeau, acteur direct du volet 271.
- D : troupeaufoldkit, tressesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille troupeau gagne un mode differentiel avec empreintes stables.

### 27016 troupeauguardkit

- Role : Troupeaux de draille : sentinelle a seuils avec reprise mesuree pour la famille troupeau, acteur direct du volet 271.
- D : troupeaumarkkit, tressesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille troupeau gagne un mode differentiel avec escalation encadree.

### 27017 troupeauledgerkit

- Role : Troupeaux de draille : etat des evenements horodate pour la famille troupeau, acteur direct du volet 271.
- D : troupeauguardkit, tressesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille troupeau gagne un mode differentiel avec export nettoye.

### 27018 troupeaudrillkit

- Role : Troupeaux de draille : exercice complet de bout en bout avec rapport pour la famille troupeau, acteur direct du volet 271.
- D : troupeauledgerkit, tressesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille troupeau gagne un mode differentiel avec scenarios tournes.

### 27019 troupeauplankkit

- Role : Troupeaux de draille : cadre de resultats planifies et revus pour la famille troupeau, acteur direct du volet 271.
- D : troupeaudrillkit, tressesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille troupeau gagne un mode differentiel avec jalons coches.

### 27020 troupeausealkit

- Role : Troupeaux de draille : registre canonique signe pour la famille troupeau, acteur direct du volet 271.
- D : troupeauplankkit, tressesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille troupeau gagne un mode differentiel avec signature locale.

## Lot 2702 (Trousses de chirurgien) (monolithes 27021 a 27030) —

### 27021 trousselogkit

- Role : Trousses de chirurgien : journal avec rotation et lecture rejouable pour la famille trousse, acteur direct du volet 271.
- D : learningkit, treuilgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille trousse gagne un mode differentiel avec retention parametree.

### 27022 troussepickkit

- Role : Trousses de chirurgien : echantillonneur selectif pondere pour la famille trousse, acteur direct du volet 271.
- D : trousselogkit, treuilgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille trousse gagne un mode differentiel avec poids ajustables.

### 27023 troussefoldkit

- Role : Trousses de chirurgien : pliage de cas identiques avec consommation pour la famille trousse, acteur direct du volet 271.
- D : troussepickkit, treuilgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille trousse gagne un mode differentiel avec prises finies.

### 27024 troussemarkkit

- Role : Trousses de chirurgien : marqueur et recherche rapide par empreinte pour la famille trousse, acteur direct du volet 271.
- D : troussefoldkit, treuilgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille trousse gagne un mode differentiel avec empreintes stables.

### 27025 trousseguardkit

- Role : Trousses de chirurgien : sentinelle a seuils avec reprise mesuree pour la famille trousse, acteur direct du volet 271.
- D : troussemarkkit, treuilgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille trousse gagne un mode differentiel avec escalation encadree.

### 27026 trousseledgerkit

- Role : Trousses de chirurgien : etat des evenements horodate pour la famille trousse, acteur direct du volet 271.
- D : trousseguardkit, treuilgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille trousse gagne un mode differentiel avec export nettoye.

### 27027 troussedrillkit

- Role : Trousses de chirurgien : exercice complet de bout en bout avec rapport pour la famille trousse, acteur direct du volet 271.
- D : trousseledgerkit, treuilgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille trousse gagne un mode differentiel avec scenarios tournes.

### 27028 trousseplankkit

- Role : Trousses de chirurgien : cadre de resultats planifies et revus pour la famille trousse, acteur direct du volet 271.
- D : troussedrillkit, treuilgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille trousse gagne un mode differentiel avec jalons coches.

### 27029 troussesealkit

- Role : Trousses de chirurgien : registre canonique signe pour la famille trousse, acteur direct du volet 271.
- D : trousseplankkit, treuilgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille trousse gagne un mode differentiel avec signature locale.

### 27030 troussegatekit

- Role : Trousses de chirurgien : porte d acces avec erreurs explicites et reprise a la barre pour la famille trousse, acteur direct du volet 271.
- D : troussesealkit, treuilgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille trousse gagne un mode differentiel avec permissions explicites.

## Lot 2703 (Truelles de mortier) (monolithes 27031 a 27040) —

### 27031 truellepickkit

- Role : Truelles de mortier : echantillonneur selectif pondere pour la famille truelle, acteur direct du volet 271.
- D : learningkit, triagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille truelle gagne un mode differentiel avec poids ajustables.

### 27032 truellefoldkit

- Role : Truelles de mortier : pliage de cas identiques avec consommation pour la famille truelle, acteur direct du volet 271.
- D : truellepickkit, triagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille truelle gagne un mode differentiel avec prises finies.

### 27033 truellemarkkit

- Role : Truelles de mortier : marqueur et recherche rapide par empreinte pour la famille truelle, acteur direct du volet 271.
- D : truellefoldkit, triagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille truelle gagne un mode differentiel avec empreintes stables.

### 27034 truelleguardkit

- Role : Truelles de mortier : sentinelle a seuils avec reprise mesuree pour la famille truelle, acteur direct du volet 271.
- D : truellemarkkit, triagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille truelle gagne un mode differentiel avec escalation encadree.

### 27035 truelleledgerkit

- Role : Truelles de mortier : etat des evenements horodate pour la famille truelle, acteur direct du volet 271.
- D : truelleguardkit, triagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille truelle gagne un mode differentiel avec export nettoye.

### 27036 truelledrillkit

- Role : Truelles de mortier : exercice complet de bout en bout avec rapport pour la famille truelle, acteur direct du volet 271.
- D : truelleledgerkit, triagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille truelle gagne un mode differentiel avec scenarios tournes.

### 27037 truelleplankkit

- Role : Truelles de mortier : cadre de resultats planifies et revus pour la famille truelle, acteur direct du volet 271.
- D : truelledrillkit, triagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille truelle gagne un mode differentiel avec jalons coches.

### 27038 truellesealkit

- Role : Truelles de mortier : registre canonique signe pour la famille truelle, acteur direct du volet 271.
- D : truelleplankkit, triagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille truelle gagne un mode differentiel avec signature locale.

### 27039 truellegatekit

- Role : Truelles de mortier : porte d acces avec erreurs explicites et reprise a la barre pour la famille truelle, acteur direct du volet 271.
- D : truellesealkit, triagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille truelle gagne un mode differentiel avec permissions explicites.

### 27040 truellelogkit

- Role : Truelles de mortier : journal avec rotation et lecture rejouable pour la famille truelle, acteur direct du volet 271.
- D : truellegatekit, triagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille truelle gagne un mode differentiel avec retention parametree.

## Lot 2704 (Tuileries de champ) (monolithes 27041 a 27050) —

### 27041 tuileriefoldkit

- Role : Tuileries de champ : pliage de cas identiques avec consommation pour la famille tuilerie, acteur direct du volet 271.
- D : learningkit, tribunalpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tuilerie gagne un mode differentiel avec prises finies.

### 27042 tuileriemarkkit

- Role : Tuileries de champ : marqueur et recherche rapide par empreinte pour la famille tuilerie, acteur direct du volet 271.
- D : tuileriefoldkit, tribunalpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tuilerie gagne un mode differentiel avec empreintes stables.

### 27043 tuilerieguardkit

- Role : Tuileries de champ : sentinelle a seuils avec reprise mesuree pour la famille tuilerie, acteur direct du volet 271.
- D : tuileriemarkkit, tribunalpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tuilerie gagne un mode differentiel avec escalation encadree.

### 27044 tuilerieledgerkit

- Role : Tuileries de champ : etat des evenements horodate pour la famille tuilerie, acteur direct du volet 271.
- D : tuilerieguardkit, tribunalpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tuilerie gagne un mode differentiel avec export nettoye.

### 27045 tuileriedrillkit

- Role : Tuileries de champ : exercice complet de bout en bout avec rapport pour la famille tuilerie, acteur direct du volet 271.
- D : tuilerieledgerkit, tribunalpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille tuilerie gagne un mode differentiel avec scenarios tournes.

### 27046 tuilerieplankkit

- Role : Tuileries de champ : cadre de resultats planifies et revus pour la famille tuilerie, acteur direct du volet 271.
- D : tuileriedrillkit, tribunalpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tuilerie gagne un mode differentiel avec jalons coches.

### 27047 tuileriesealkit

- Role : Tuileries de champ : registre canonique signe pour la famille tuilerie, acteur direct du volet 271.
- D : tuilerieplankkit, tribunalpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tuilerie gagne un mode differentiel avec signature locale.

### 27048 tuileriegatekit

- Role : Tuileries de champ : porte d acces avec erreurs explicites et reprise a la barre pour la famille tuilerie, acteur direct du volet 271.
- D : tuileriesealkit, tribunalpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tuilerie gagne un mode differentiel avec permissions explicites.

### 27049 tuilerielogkit

- Role : Tuileries de champ : journal avec rotation et lecture rejouable pour la famille tuilerie, acteur direct du volet 271.
- D : tuileriegatekit, tribunalpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tuilerie gagne un mode differentiel avec retention parametree.

### 27050 tuileriepickkit

- Role : Tuileries de champ : echantillonneur selectif pondere pour la famille tuilerie, acteur direct du volet 271.
- D : tuilerielogkit, tribunalpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tuilerie gagne un mode differentiel avec poids ajustables.

## Lot 2705 (Tunnels de mine) (monolithes 27051 a 27060) —

### 27051 tunnelmarkkit

- Role : Tunnels de mine : marqueur et recherche rapide par empreinte pour la famille tunnel, acteur direct du volet 271.
- D : learningkit, tricotfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tunnel gagne un mode differentiel avec empreintes stables.

### 27052 tunnelguardkit

- Role : Tunnels de mine : sentinelle a seuils avec reprise mesuree pour la famille tunnel, acteur direct du volet 271.
- D : tunnelmarkkit, tricotfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tunnel gagne un mode differentiel avec escalation encadree.

### 27053 tunnelledgerkit

- Role : Tunnels de mine : etat des evenements horodate pour la famille tunnel, acteur direct du volet 271.
- D : tunnelguardkit, tricotfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tunnel gagne un mode differentiel avec export nettoye.

### 27054 tunneldrillkit

- Role : Tunnels de mine : exercice complet de bout en bout avec rapport pour la famille tunnel, acteur direct du volet 271.
- D : tunnelledgerkit, tricotfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille tunnel gagne un mode differentiel avec scenarios tournes.

### 27055 tunnelplankkit

- Role : Tunnels de mine : cadre de resultats planifies et revus pour la famille tunnel, acteur direct du volet 271.
- D : tunneldrillkit, tricotfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tunnel gagne un mode differentiel avec jalons coches.

### 27056 tunnelsealkit

- Role : Tunnels de mine : registre canonique signe pour la famille tunnel, acteur direct du volet 271.
- D : tunnelplankkit, tricotfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tunnel gagne un mode differentiel avec signature locale.

### 27057 tunnelgatekit

- Role : Tunnels de mine : porte d acces avec erreurs explicites et reprise a la barre pour la famille tunnel, acteur direct du volet 271.
- D : tunnelsealkit, tricotfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tunnel gagne un mode differentiel avec permissions explicites.

### 27058 tunnellogkit

- Role : Tunnels de mine : journal avec rotation et lecture rejouable pour la famille tunnel, acteur direct du volet 271.
- D : tunnelgatekit, tricotfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tunnel gagne un mode differentiel avec retention parametree.

### 27059 tunnelpickkit

- Role : Tunnels de mine : echantillonneur selectif pondere pour la famille tunnel, acteur direct du volet 271.
- D : tunnellogkit, tricotfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tunnel gagne un mode differentiel avec poids ajustables.

### 27060 tunnelfoldkit

- Role : Tunnels de mine : pliage de cas identiques avec consommation pour la famille tunnel, acteur direct du volet 271.
- D : tunnelpickkit, tricotfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tunnel gagne un mode differentiel avec prises finies.

## Lot 2706 (Tuyaux de cheminee) (monolithes 27061 a 27070) —

### 27061 tuyauguardkit

- Role : Tuyaux de cheminee : sentinelle a seuils avec reprise mesuree pour la famille tuyau, acteur direct du volet 271.
- D : learningkit, tringlemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tuyau gagne un mode differentiel avec escalation encadree.

### 27062 tuyauledgerkit

- Role : Tuyaux de cheminee : etat des evenements horodate pour la famille tuyau, acteur direct du volet 271.
- D : tuyauguardkit, tringlemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tuyau gagne un mode differentiel avec export nettoye.

### 27063 tuyaudrillkit

- Role : Tuyaux de cheminee : exercice complet de bout en bout avec rapport pour la famille tuyau, acteur direct du volet 271.
- D : tuyauledgerkit, tringlemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille tuyau gagne un mode differentiel avec scenarios tournes.

### 27064 tuyauplankkit

- Role : Tuyaux de cheminee : cadre de resultats planifies et revus pour la famille tuyau, acteur direct du volet 271.
- D : tuyaudrillkit, tringlemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tuyau gagne un mode differentiel avec jalons coches.

### 27065 tuyausealkit

- Role : Tuyaux de cheminee : registre canonique signe pour la famille tuyau, acteur direct du volet 271.
- D : tuyauplankkit, tringlemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tuyau gagne un mode differentiel avec signature locale.

### 27066 tuyaugatekit

- Role : Tuyaux de cheminee : porte d acces avec erreurs explicites et reprise a la barre pour la famille tuyau, acteur direct du volet 271.
- D : tuyausealkit, tringlemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tuyau gagne un mode differentiel avec permissions explicites.

### 27067 tuyaulogkit

- Role : Tuyaux de cheminee : journal avec rotation et lecture rejouable pour la famille tuyau, acteur direct du volet 271.
- D : tuyaugatekit, tringlemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tuyau gagne un mode differentiel avec retention parametree.

### 27068 tuyaupickkit

- Role : Tuyaux de cheminee : echantillonneur selectif pondere pour la famille tuyau, acteur direct du volet 271.
- D : tuyaulogkit, tringlemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tuyau gagne un mode differentiel avec poids ajustables.

### 27069 tuyaufoldkit

- Role : Tuyaux de cheminee : pliage de cas identiques avec consommation pour la famille tuyau, acteur direct du volet 271.
- D : tuyaupickkit, tringlemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tuyau gagne un mode differentiel avec prises finies.

### 27070 tuyaumarkkit

- Role : Tuyaux de cheminee : marqueur et recherche rapide par empreinte pour la famille tuyau, acteur direct du volet 271.
- D : tuyaufoldkit, tringlemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille tuyau gagne un mode differentiel avec empreintes stables.

## Lot 2707 (Vapeurs de locomotive) (monolithes 27071 a 27080) —

### 27071 vapeurledgerkit

- Role : Vapeurs de locomotive : etat des evenements horodate pour la famille vapeur, acteur direct du volet 271.
- D : learningkit, trinquetteguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille vapeur gagne un mode differentiel avec export nettoye.

### 27072 vapeurdrillkit

- Role : Vapeurs de locomotive : exercice complet de bout en bout avec rapport pour la famille vapeur, acteur direct du volet 271.
- D : vapeurledgerkit, trinquetteguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille vapeur gagne un mode differentiel avec scenarios tournes.

### 27073 vapeurplankkit

- Role : Vapeurs de locomotive : cadre de resultats planifies et revus pour la famille vapeur, acteur direct du volet 271.
- D : vapeurdrillkit, trinquetteguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille vapeur gagne un mode differentiel avec jalons coches.

### 27074 vapeursealkit

- Role : Vapeurs de locomotive : registre canonique signe pour la famille vapeur, acteur direct du volet 271.
- D : vapeurplankkit, trinquetteguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille vapeur gagne un mode differentiel avec signature locale.

### 27075 vapeurgatekit

- Role : Vapeurs de locomotive : porte d acces avec erreurs explicites et reprise a la barre pour la famille vapeur, acteur direct du volet 271.
- D : vapeursealkit, trinquetteguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille vapeur gagne un mode differentiel avec permissions explicites.

### 27076 vapeurlogkit

- Role : Vapeurs de locomotive : journal avec rotation et lecture rejouable pour la famille vapeur, acteur direct du volet 271.
- D : vapeurgatekit, trinquetteguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille vapeur gagne un mode differentiel avec retention parametree.

### 27077 vapeurpickkit

- Role : Vapeurs de locomotive : echantillonneur selectif pondere pour la famille vapeur, acteur direct du volet 271.
- D : vapeurlogkit, trinquetteguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille vapeur gagne un mode differentiel avec poids ajustables.

### 27078 vapeurfoldkit

- Role : Vapeurs de locomotive : pliage de cas identiques avec consommation pour la famille vapeur, acteur direct du volet 271.
- D : vapeurpickkit, trinquetteguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille vapeur gagne un mode differentiel avec prises finies.

### 27079 vapeurmarkkit

- Role : Vapeurs de locomotive : marqueur et recherche rapide par empreinte pour la famille vapeur, acteur direct du volet 271.
- D : vapeurfoldkit, trinquetteguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille vapeur gagne un mode differentiel avec empreintes stables.

### 27080 vapeurguardkit

- Role : Vapeurs de locomotive : sentinelle a seuils avec reprise mesuree pour la famille vapeur, acteur direct du volet 271.
- D : vapeurmarkkit, trinquetteguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille vapeur gagne un mode differentiel avec escalation encadree.

## Lot 2708 (Vasques de lavabo) (monolithes 27081 a 27090) —

### 27081 vasquedrillkit

- Role : Vasques de lavabo : exercice complet de bout en bout avec rapport pour la famille vasque, acteur direct du volet 271.
- D : learningkit, tripotledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille vasque gagne un mode differentiel avec scenarios tournes.

### 27082 vasqueplankkit

- Role : Vasques de lavabo : cadre de resultats planifies et revus pour la famille vasque, acteur direct du volet 271.
- D : vasquedrillkit, tripotledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille vasque gagne un mode differentiel avec jalons coches.

### 27083 vasquesealkit

- Role : Vasques de lavabo : registre canonique signe pour la famille vasque, acteur direct du volet 271.
- D : vasqueplankkit, tripotledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille vasque gagne un mode differentiel avec signature locale.

### 27084 vasquegatekit

- Role : Vasques de lavabo : porte d acces avec erreurs explicites et reprise a la barre pour la famille vasque, acteur direct du volet 271.
- D : vasquesealkit, tripotledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille vasque gagne un mode differentiel avec permissions explicites.

### 27085 vasquelogkit

- Role : Vasques de lavabo : journal avec rotation et lecture rejouable pour la famille vasque, acteur direct du volet 271.
- D : vasquegatekit, tripotledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille vasque gagne un mode differentiel avec retention parametree.

### 27086 vasquepickkit

- Role : Vasques de lavabo : echantillonneur selectif pondere pour la famille vasque, acteur direct du volet 271.
- D : vasquelogkit, tripotledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille vasque gagne un mode differentiel avec poids ajustables.

### 27087 vasquefoldkit

- Role : Vasques de lavabo : pliage de cas identiques avec consommation pour la famille vasque, acteur direct du volet 271.
- D : vasquepickkit, tripotledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille vasque gagne un mode differentiel avec prises finies.

### 27088 vasquemarkkit

- Role : Vasques de lavabo : marqueur et recherche rapide par empreinte pour la famille vasque, acteur direct du volet 271.
- D : vasquefoldkit, tripotledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille vasque gagne un mode differentiel avec empreintes stables.

### 27089 vasqueguardkit

- Role : Vasques de lavabo : sentinelle a seuils avec reprise mesuree pour la famille vasque, acteur direct du volet 271.
- D : vasquemarkkit, tripotledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille vasque gagne un mode differentiel avec escalation encadree.

### 27090 vasqueledgerkit

- Role : Vasques de lavabo : etat des evenements horodate pour la famille vasque, acteur direct du volet 271.
- D : vasqueguardkit, tripotledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille vasque gagne un mode differentiel avec export nettoye.

## Lot 2709 (Vergers de normandie) (monolithes 27091 a 27100) —

### 27091 vergerplankkit

- Role : Vergers de normandie : cadre de resultats planifies et revus pour la famille verger, acteur direct du volet 271.
- D : learningkit, trottoirdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille verger gagne un mode differentiel avec jalons coches.

### 27092 vergersealkit

- Role : Vergers de normandie : registre canonique signe pour la famille verger, acteur direct du volet 271.
- D : vergerplankkit, trottoirdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille verger gagne un mode differentiel avec signature locale.

### 27093 vergergatekit

- Role : Vergers de normandie : porte d acces avec erreurs explicites et reprise a la barre pour la famille verger, acteur direct du volet 271.
- D : vergersealkit, trottoirdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille verger gagne un mode differentiel avec permissions explicites.

### 27094 vergerlogkit

- Role : Vergers de normandie : journal avec rotation et lecture rejouable pour la famille verger, acteur direct du volet 271.
- D : vergergatekit, trottoirdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille verger gagne un mode differentiel avec retention parametree.

### 27095 vergerpickkit

- Role : Vergers de normandie : echantillonneur selectif pondere pour la famille verger, acteur direct du volet 271.
- D : vergerlogkit, trottoirdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille verger gagne un mode differentiel avec poids ajustables.

### 27096 vergerfoldkit

- Role : Vergers de normandie : pliage de cas identiques avec consommation pour la famille verger, acteur direct du volet 271.
- D : vergerpickkit, trottoirdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille verger gagne un mode differentiel avec prises finies.

### 27097 vergermarkkit

- Role : Vergers de normandie : marqueur et recherche rapide par empreinte pour la famille verger, acteur direct du volet 271.
- D : vergerfoldkit, trottoirdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille verger gagne un mode differentiel avec empreintes stables.

### 27098 vergerguardkit

- Role : Vergers de normandie : sentinelle a seuils avec reprise mesuree pour la famille verger, acteur direct du volet 271.
- D : vergermarkkit, trottoirdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille verger gagne un mode differentiel avec escalation encadree.

### 27099 vergerledgerkit

- Role : Vergers de normandie : etat des evenements horodate pour la famille verger, acteur direct du volet 271.
- D : vergerguardkit, trottoirdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille verger gagne un mode differentiel avec export nettoye.

### 27100 vergerdrillkit

- Role : Vergers de normandie : exercice complet de bout en bout avec rapport pour la famille verger, acteur direct du volet 271.
- D : vergerledgerkit, trottoirdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille verger gagne un mode differentiel avec scenarios tournes.  
Fin du volet 271 (27001 a 27100).
# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 310 (30901 a 31000)

Volet 310 : 100 monolithes numerotes de 30901 a 31000, dependances et noms verifies mecaniquement contre les volets 1 a 309 (volets 1 a 309), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 309, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 31000.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 309 issus des canvases livres, ranges de 3090 a 3100 avec rappel des volets 1 a 309 et des precints dump.  

## Createur de familles de themes (prefixe|theme) —

apanage|Apanages de atelier de quartier  
apero|Aperos de garde de phare  
aphelie|Aphelies de voute de crypte  
apiculture|Apicultures de cartable d ecole  
aplite|Aplites de bastingage de navire  
apogee|Apogees de chariot de mine  
appat|Appats de dome de observatoire  
aquarelle|Aquarelles de ecluse de canal  
aralie|Aralies de four a chaux  
aratoire|Aratoires de grotte de cristal  

## Lot 3090 (Apanages de atelier de quartier) (monolithes 30901 a 30910) —

### 30901 apanagesealkit

- Role : Apanages de atelier de quartier : registre canonique signe pour la famille apanage, acteur direct du volet 310.
- D : learningkit, anathemeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apanage gagne un mode differentiel avec signature locale.

### 30902 apanagegatekit

- Role : Apanages de atelier de quartier : porte d acces avec erreurs explicites et reprise a la barre pour la famille apanage, acteur direct du volet 310.
- D : apanagesealkit, anathemeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apanage gagne un mode differentiel avec permissions explicites.

### 30903 apanagelogkit

- Role : Apanages de atelier de quartier : journal avec rotation et lecture rejouable pour la famille apanage, acteur direct du volet 310.
- D : apanagegatekit, anathemeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apanage gagne un mode differentiel avec retention parametree.

### 30904 apanagepickkit

- Role : Apanages de atelier de quartier : echantillonneur selectif pondere pour la famille apanage, acteur direct du volet 310.
- D : apanagelogkit, anathemeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apanage gagne un mode differentiel avec poids ajustables.

### 30905 apanagefoldkit

- Role : Apanages de atelier de quartier : pliage de cas identiques avec consommation pour la famille apanage, acteur direct du volet 310.
- D : apanagepickkit, anathemeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apanage gagne un mode differentiel avec prises finies.

### 30906 apanagemarkkit

- Role : Apanages de atelier de quartier : marqueur et recherche rapide par empreinte pour la famille apanage, acteur direct du volet 310.
- D : apanagefoldkit, anathemeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apanage gagne un mode differentiel avec empreintes stables.

### 30907 apanageguardkit

- Role : Apanages de atelier de quartier : sentinelle a seuils avec reprise mesuree pour la famille apanage, acteur direct du volet 310.
- D : apanagemarkkit, anathemeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apanage gagne un mode differentiel avec escalation encadree.

### 30908 apanageledgerkit

- Role : Apanages de atelier de quartier : etat des evenements horodate pour la famille apanage, acteur direct du volet 310.
- D : apanageguardkit, anathemeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apanage gagne un mode differentiel avec export nettoye.

### 30909 apanagedrillkit

- Role : Apanages de atelier de quartier : exercice complet de bout en bout avec rapport pour la famille apanage, acteur direct du volet 310.
- D : apanageledgerkit, anathemeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aplite, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille apanage gagne un mode differentiel avec scenarios tournes.

### 30910 apanageplankkit

- Role : Apanages de atelier de quartier : cadre de resultats planifies et revus pour la famille apanage, acteur direct du volet 310.
- D : apanagedrillkit, anathemeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apanage gagne un mode differentiel avec jalons coches.

## Lot 3091 (Aperos de garde de phare) (monolithes 30911 a 30920) —

### 30911 aperogatekit

- Role : Aperos de garde de phare : porte d acces avec erreurs explicites et reprise a la barre pour la famille apero, acteur direct du volet 310.
- D : learningkit, andouillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apero gagne un mode differentiel avec permissions explicites.

### 30912 aperologkit

- Role : Aperos de garde de phare : journal avec rotation et lecture rejouable pour la famille apero, acteur direct du volet 310.
- D : aperogatekit, andouillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apero gagne un mode differentiel avec retention parametree.

### 30913 aperopickkit

- Role : Aperos de garde de phare : echantillonneur selectif pondere pour la famille apero, acteur direct du volet 310.
- D : aperologkit, andouillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apero gagne un mode differentiel avec poids ajustables.

### 30914 aperofoldkit

- Role : Aperos de garde de phare : pliage de cas identiques avec consommation pour la famille apero, acteur direct du volet 310.
- D : aperopickkit, andouillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apero gagne un mode differentiel avec prises finies.

### 30915 aperomarkkit

- Role : Aperos de garde de phare : marqueur et recherche rapide par empreinte pour la famille apero, acteur direct du volet 310.
- D : aperofoldkit, andouillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apero gagne un mode differentiel avec empreintes stables.

### 30916 aperoguardkit

- Role : Aperos de garde de phare : sentinelle a seuils avec reprise mesuree pour la famille apero, acteur direct du volet 310.
- D : aperomarkkit, andouillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apero gagne un mode differentiel avec escalation encadree.

### 30917 aperoledgerkit

- Role : Aperos de garde de phare : etat des evenements horodate pour la famille apero, acteur direct du volet 310.
- D : aperoguardkit, andouillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apero gagne un mode differentiel avec export nettoye.

### 30918 aperodrillkit

- Role : Aperos de garde de phare : exercice complet de bout en bout avec rapport pour la famille apero, acteur direct du volet 310.
- D : aperoledgerkit, andouillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aplite, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille apero gagne un mode differentiel avec scenarios tournes.

### 30919 aperoplankkit

- Role : Aperos de garde de phare : cadre de resultats planifies et revus pour la famille apero, acteur direct du volet 310.
- D : aperodrillkit, andouillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apero gagne un mode differentiel avec jalons coches.

### 30920 aperosealkit

- Role : Aperos de garde de phare : registre canonique signe pour la famille apero, acteur direct du volet 310.
- D : aperoplankkit, andouillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apero gagne un mode differentiel avec signature locale.

## Lot 3092 (Aphelies de voute de crypte) (monolithes 30921 a 30930) —

### 30921 aphelielogkit

- Role : Aphelies de voute de crypte : journal avec rotation et lecture rejouable pour la famille aphelie, acteur direct du volet 310.
- D : learningkit, anemonegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aphelie gagne un mode differentiel avec retention parametree.

### 30922 apheliepickkit

- Role : Aphelies de voute de crypte : echantillonneur selectif pondere pour la famille aphelie, acteur direct du volet 310.
- D : aphelielogkit, anemonegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aphelie gagne un mode differentiel avec poids ajustables.

### 30923 apheliefoldkit

- Role : Aphelies de voute de crypte : pliage de cas identiques avec consommation pour la famille aphelie, acteur direct du volet 310.
- D : apheliepickkit, anemonegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aphelie gagne un mode differentiel avec prises finies.

### 30924 apheliemarkkit

- Role : Aphelies de voute de crypte : marqueur et recherche rapide par empreinte pour la famille aphelie, acteur direct du volet 310.
- D : apheliefoldkit, anemonegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aphelie gagne un mode differentiel avec empreintes stables.

### 30925 aphelieguardkit

- Role : Aphelies de voute de crypte : sentinelle a seuils avec reprise mesuree pour la famille aphelie, acteur direct du volet 310.
- D : apheliemarkkit, anemonegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aphelie gagne un mode differentiel avec escalation encadree.

### 30926 aphelieledgerkit

- Role : Aphelies de voute de crypte : etat des evenements horodate pour la famille aphelie, acteur direct du volet 310.
- D : aphelieguardkit, anemonegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aphelie gagne un mode differentiel avec export nettoye.

### 30927 apheliedrillkit

- Role : Aphelies de voute de crypte : exercice complet de bout en bout avec rapport pour la famille aphelie, acteur direct du volet 310.
- D : aphelieledgerkit, anemonegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aplite, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille aphelie gagne un mode differentiel avec scenarios tournes.

### 30928 aphelieplankkit

- Role : Aphelies de voute de crypte : cadre de resultats planifies et revus pour la famille aphelie, acteur direct du volet 310.
- D : apheliedrillkit, anemonegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aphelie gagne un mode differentiel avec jalons coches.

### 30929 apheliesealkit

- Role : Aphelies de voute de crypte : registre canonique signe pour la famille aphelie, acteur direct du volet 310.
- D : aphelieplankkit, anemonegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aphelie gagne un mode differentiel avec signature locale.

### 30930 apheliegatekit

- Role : Aphelies de voute de crypte : porte d acces avec erreurs explicites et reprise a la barre pour la famille aphelie, acteur direct du volet 310.
- D : apheliesealkit, anemonegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aphelie gagne un mode differentiel avec permissions explicites.

## Lot 3093 (Apicultures de cartable d ecole) (monolithes 30931 a 30940) —

### 30931 apiculturepickkit

- Role : Apicultures de cartable d ecole : echantillonneur selectif pondere pour la famille apiculture, acteur direct du volet 310.
- D : learningkit, anglezlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apiculture gagne un mode differentiel avec poids ajustables.

### 30932 apiculturefoldkit

- Role : Apicultures de cartable d ecole : pliage de cas identiques avec consommation pour la famille apiculture, acteur direct du volet 310.
- D : apiculturepickkit, anglezlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apiculture gagne un mode differentiel avec prises finies.

### 30933 apiculturemarkkit

- Role : Apicultures de cartable d ecole : marqueur et recherche rapide par empreinte pour la famille apiculture, acteur direct du volet 310.
- D : apiculturefoldkit, anglezlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apiculture gagne un mode differentiel avec empreintes stables.

### 30934 apicultureguardkit

- Role : Apicultures de cartable d ecole : sentinelle a seuils avec reprise mesuree pour la famille apiculture, acteur direct du volet 310.
- D : apiculturemarkkit, anglezlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apiculture gagne un mode differentiel avec escalation encadree.

### 30935 apicultureledgerkit

- Role : Apicultures de cartable d ecole : etat des evenements horodate pour la famille apiculture, acteur direct du volet 310.
- D : apicultureguardkit, anglezlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apiculture gagne un mode differentiel avec export nettoye.

### 30936 apiculturedrillkit

- Role : Apicultures de cartable d ecole : exercice complet de bout en bout avec rapport pour la famille apiculture, acteur direct du volet 310.
- D : apicultureledgerkit, anglezlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aplite, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille apiculture gagne un mode differentiel avec scenarios tournes.

### 30937 apicultureplankkit

- Role : Apicultures de cartable d ecole : cadre de resultats planifies et revus pour la famille apiculture, acteur direct du volet 310.
- D : apiculturedrillkit, anglezlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apiculture gagne un mode differentiel avec jalons coches.

### 30938 apiculturesealkit

- Role : Apicultures de cartable d ecole : registre canonique signe pour la famille apiculture, acteur direct du volet 310.
- D : apicultureplankkit, anglezlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apiculture gagne un mode differentiel avec signature locale.

### 30939 apiculturegatekit

- Role : Apicultures de cartable d ecole : porte d acces avec erreurs explicites et reprise a la barre pour la famille apiculture, acteur direct du volet 310.
- D : apiculturesealkit, anglezlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apiculture gagne un mode differentiel avec permissions explicites.

### 30940 apiculturelogkit

- Role : Apicultures de cartable d ecole : journal avec rotation et lecture rejouable pour la famille apiculture, acteur direct du volet 310.
- D : apiculturegatekit, anglezlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apiculture gagne un mode differentiel avec retention parametree.

## Lot 3094 (Aplites de bastingage de navire) (monolithes 30941 a 30950) —

### 30941 aplitefoldkit

- Role : Aplites de bastingage de navire : pliage de cas identiques avec consommation pour la famille aplite, acteur direct du volet 310.
- D : learningkit, andesitepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aplite gagne un mode differentiel avec prises finies.

### 30942 aplitemarkkit

- Role : Aplites de bastingage de navire : marqueur et recherche rapide par empreinte pour la famille aplite, acteur direct du volet 310.
- D : aplitefoldkit, andesitepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aplite gagne un mode differentiel avec empreintes stables.

### 30943 apliteguardkit

- Role : Aplites de bastingage de navire : sentinelle a seuils avec reprise mesuree pour la famille aplite, acteur direct du volet 310.
- D : aplitemarkkit, andesitepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aplite gagne un mode differentiel avec escalation encadree.

### 30944 apliteledgerkit

- Role : Aplites de bastingage de navire : etat des evenements horodate pour la famille aplite, acteur direct du volet 310.
- D : apliteguardkit, andesitepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aplite gagne un mode differentiel avec export nettoye.

### 30945 aplitedrillkit

- Role : Aplites de bastingage de navire : exercice complet de bout en bout avec rapport pour la famille aplite, acteur direct du volet 310.
- D : apliteledgerkit, andesitepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aplite, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille aplite gagne un mode differentiel avec scenarios tournes.

### 30946 apliteplankkit

- Role : Aplites de bastingage de navire : cadre de resultats planifies et revus pour la famille aplite, acteur direct du volet 310.
- D : aplitedrillkit, andesitepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aplite gagne un mode differentiel avec jalons coches.

### 30947 aplitesealkit

- Role : Aplites de bastingage de navire : registre canonique signe pour la famille aplite, acteur direct du volet 310.
- D : apliteplankkit, andesitepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aplite gagne un mode differentiel avec signature locale.

### 30948 aplitegatekit

- Role : Aplites de bastingage de navire : porte d acces avec erreurs explicites et reprise a la barre pour la famille aplite, acteur direct du volet 310.
- D : aplitesealkit, andesitepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aplite gagne un mode differentiel avec permissions explicites.

### 30949 aplitelogkit

- Role : Aplites de bastingage de navire : journal avec rotation et lecture rejouable pour la famille aplite, acteur direct du volet 310.
- D : aplitegatekit, andesitepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aplite gagne un mode differentiel avec retention parametree.

### 30950 aplitepickkit

- Role : Aplites de bastingage de navire : echantillonneur selectif pondere pour la famille aplite, acteur direct du volet 310.
- D : aplitelogkit, andesitepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aplite gagne un mode differentiel avec poids ajustables.

## Lot 3095 (Apogees de chariot de mine) (monolithes 30951 a 30960) —

### 30951 apogeemarkkit

- Role : Apogees de chariot de mine : marqueur et recherche rapide par empreinte pour la famille apogee, acteur direct du volet 310.
- D : learningkit, animalisefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apogee gagne un mode differentiel avec empreintes stables.

### 30952 apogeeguardkit

- Role : Apogees de chariot de mine : sentinelle a seuils avec reprise mesuree pour la famille apogee, acteur direct du volet 310.
- D : apogeemarkkit, animalisefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apogee gagne un mode differentiel avec escalation encadree.

### 30953 apogeeledgerkit

- Role : Apogees de chariot de mine : etat des evenements horodate pour la famille apogee, acteur direct du volet 310.
- D : apogeeguardkit, animalisefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apogee gagne un mode differentiel avec export nettoye.

### 30954 apogeedrillkit

- Role : Apogees de chariot de mine : exercice complet de bout en bout avec rapport pour la famille apogee, acteur direct du volet 310.
- D : apogeeledgerkit, animalisefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aplite, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille apogee gagne un mode differentiel avec scenarios tournes.

### 30955 apogeeplankkit

- Role : Apogees de chariot de mine : cadre de resultats planifies et revus pour la famille apogee, acteur direct du volet 310.
- D : apogeedrillkit, animalisefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apogee gagne un mode differentiel avec jalons coches.

### 30956 apogeesealkit

- Role : Apogees de chariot de mine : registre canonique signe pour la famille apogee, acteur direct du volet 310.
- D : apogeeplankkit, animalisefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apogee gagne un mode differentiel avec signature locale.

### 30957 apogeegatekit

- Role : Apogees de chariot de mine : porte d acces avec erreurs explicites et reprise a la barre pour la famille apogee, acteur direct du volet 310.
- D : apogeesealkit, animalisefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apogee gagne un mode differentiel avec permissions explicites.

### 30958 apogeelogkit

- Role : Apogees de chariot de mine : journal avec rotation et lecture rejouable pour la famille apogee, acteur direct du volet 310.
- D : apogeegatekit, animalisefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apogee gagne un mode differentiel avec retention parametree.

### 30959 apogeepickkit

- Role : Apogees de chariot de mine : echantillonneur selectif pondere pour la famille apogee, acteur direct du volet 310.
- D : apogeelogkit, animalisefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apogee gagne un mode differentiel avec poids ajustables.

### 30960 apogeefoldkit

- Role : Apogees de chariot de mine : pliage de cas identiques avec consommation pour la famille apogee, acteur direct du volet 310.
- D : apogeepickkit, animalisefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille apogee gagne un mode differentiel avec prises finies.

## Lot 3096 (Appats de dome de observatoire) (monolithes 30961 a 30970) —

### 30961 appatguardkit

- Role : Appats de dome de observatoire : sentinelle a seuils avec reprise mesuree pour la famille appat, acteur direct du volet 310.
- D : learningkit, anismarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille appat gagne un mode differentiel avec escalation encadree.

### 30962 appatledgerkit

- Role : Appats de dome de observatoire : etat des evenements horodate pour la famille appat, acteur direct du volet 310.
- D : appatguardkit, anismarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille appat gagne un mode differentiel avec export nettoye.

### 30963 appatdrillkit

- Role : Appats de dome de observatoire : exercice complet de bout en bout avec rapport pour la famille appat, acteur direct du volet 310.
- D : appatledgerkit, anismarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aplite, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille appat gagne un mode differentiel avec scenarios tournes.

### 30964 appatplankkit

- Role : Appats de dome de observatoire : cadre de resultats planifies et revus pour la famille appat, acteur direct du volet 310.
- D : appatdrillkit, anismarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille appat gagne un mode differentiel avec jalons coches.

### 30965 appatsealkit

- Role : Appats de dome de observatoire : registre canonique signe pour la famille appat, acteur direct du volet 310.
- D : appatplankkit, anismarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille appat gagne un mode differentiel avec signature locale.

### 30966 appatgatekit

- Role : Appats de dome de observatoire : porte d acces avec erreurs explicites et reprise a la barre pour la famille appat, acteur direct du volet 310.
- D : appatsealkit, anismarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille appat gagne un mode differentiel avec permissions explicites.

### 30967 appatlogkit

- Role : Appats de dome de observatoire : journal avec rotation et lecture rejouable pour la famille appat, acteur direct du volet 310.
- D : appatgatekit, anismarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille appat gagne un mode differentiel avec retention parametree.

### 30968 appatpickkit

- Role : Appats de dome de observatoire : echantillonneur selectif pondere pour la famille appat, acteur direct du volet 310.
- D : appatlogkit, anismarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille appat gagne un mode differentiel avec poids ajustables.

### 30969 appatfoldkit

- Role : Appats de dome de observatoire : pliage de cas identiques avec consommation pour la famille appat, acteur direct du volet 310.
- D : appatpickkit, anismarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille appat gagne un mode differentiel avec prises finies.

### 30970 appatmarkkit

- Role : Appats de dome de observatoire : marqueur et recherche rapide par empreinte pour la famille appat, acteur direct du volet 310.
- D : appatfoldkit, anismarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille appat gagne un mode differentiel avec empreintes stables.

## Lot 3097 (Aquarelles de ecluse de canal) (monolithes 30971 a 30980) —

### 30971 aquarelleledgerkit

- Role : Aquarelles de ecluse de canal : etat des evenements horodate pour la famille aquarelle, acteur direct du volet 310.
- D : learningkit, annoneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aquarelle gagne un mode differentiel avec export nettoye.

### 30972 aquarelledrillkit

- Role : Aquarelles de ecluse de canal : exercice complet de bout en bout avec rapport pour la famille aquarelle, acteur direct du volet 310.
- D : aquarelleledgerkit, annoneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aplite, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille aquarelle gagne un mode differentiel avec scenarios tournes.

### 30973 aquarelleplankkit

- Role : Aquarelles de ecluse de canal : cadre de resultats planifies et revus pour la famille aquarelle, acteur direct du volet 310.
- D : aquarelledrillkit, annoneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aquarelle gagne un mode differentiel avec jalons coches.

### 30974 aquarellesealkit

- Role : Aquarelles de ecluse de canal : registre canonique signe pour la famille aquarelle, acteur direct du volet 310.
- D : aquarelleplankkit, annoneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aquarelle gagne un mode differentiel avec signature locale.

### 30975 aquarellegatekit

- Role : Aquarelles de ecluse de canal : porte d acces avec erreurs explicites et reprise a la barre pour la famille aquarelle, acteur direct du volet 310.
- D : aquarellesealkit, annoneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aquarelle gagne un mode differentiel avec permissions explicites.

### 30976 aquarellelogkit

- Role : Aquarelles de ecluse de canal : journal avec rotation et lecture rejouable pour la famille aquarelle, acteur direct du volet 310.
- D : aquarellegatekit, annoneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aquarelle gagne un mode differentiel avec retention parametree.

### 30977 aquarellepickkit

- Role : Aquarelles de ecluse de canal : echantillonneur selectif pondere pour la famille aquarelle, acteur direct du volet 310.
- D : aquarellelogkit, annoneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aquarelle gagne un mode differentiel avec poids ajustables.

### 30978 aquarellefoldkit

- Role : Aquarelles de ecluse de canal : pliage de cas identiques avec consommation pour la famille aquarelle, acteur direct du volet 310.
- D : aquarellepickkit, annoneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aquarelle gagne un mode differentiel avec prises finies.

### 30979 aquarellemarkkit

- Role : Aquarelles de ecluse de canal : marqueur et recherche rapide par empreinte pour la famille aquarelle, acteur direct du volet 310.
- D : aquarellefoldkit, annoneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aquarelle gagne un mode differentiel avec empreintes stables.

### 30980 aquarelleguardkit

- Role : Aquarelles de ecluse de canal : sentinelle a seuils avec reprise mesuree pour la famille aquarelle, acteur direct du volet 310.
- D : aquarellemarkkit, annoneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aquarelle gagne un mode differentiel avec escalation encadree.

## Lot 3098 (Aralies de four a chaux) (monolithes 30981 a 30990) —

### 30981 araliedrillkit

- Role : Aralies de four a chaux : exercice complet de bout en bout avec rapport pour la famille aralie, acteur direct du volet 310.
- D : learningkit, anseledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aplite, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille aralie gagne un mode differentiel avec scenarios tournes.

### 30982 aralieplankkit

- Role : Aralies de four a chaux : cadre de resultats planifies et revus pour la famille aralie, acteur direct du volet 310.
- D : araliedrillkit, anseledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aralie gagne un mode differentiel avec jalons coches.

### 30983 araliesealkit

- Role : Aralies de four a chaux : registre canonique signe pour la famille aralie, acteur direct du volet 310.
- D : aralieplankkit, anseledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aralie gagne un mode differentiel avec signature locale.

### 30984 araliegatekit

- Role : Aralies de four a chaux : porte d acces avec erreurs explicites et reprise a la barre pour la famille aralie, acteur direct du volet 310.
- D : araliesealkit, anseledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aralie gagne un mode differentiel avec permissions explicites.

### 30985 aralielogkit

- Role : Aralies de four a chaux : journal avec rotation et lecture rejouable pour la famille aralie, acteur direct du volet 310.
- D : araliegatekit, anseledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aralie gagne un mode differentiel avec retention parametree.

### 30986 araliepickkit

- Role : Aralies de four a chaux : echantillonneur selectif pondere pour la famille aralie, acteur direct du volet 310.
- D : aralielogkit, anseledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aralie gagne un mode differentiel avec poids ajustables.

### 30987 araliefoldkit

- Role : Aralies de four a chaux : pliage de cas identiques avec consommation pour la famille aralie, acteur direct du volet 310.
- D : araliepickkit, anseledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aralie gagne un mode differentiel avec prises finies.

### 30988 araliemarkkit

- Role : Aralies de four a chaux : marqueur et recherche rapide par empreinte pour la famille aralie, acteur direct du volet 310.
- D : araliefoldkit, anseledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aralie gagne un mode differentiel avec empreintes stables.

### 30989 aralieguardkit

- Role : Aralies de four a chaux : sentinelle a seuils avec reprise mesuree pour la famille aralie, acteur direct du volet 310.
- D : araliemarkkit, anseledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aralie gagne un mode differentiel avec escalation encadree.

### 30990 aralieledgerkit

- Role : Aralies de four a chaux : etat des evenements horodate pour la famille aralie, acteur direct du volet 310.
- D : aralieguardkit, anseledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aralie gagne un mode differentiel avec export nettoye.

## Lot 3099 (Aratoires de grotte de cristal) (monolithes 30991 a 31000) —

### 30991 aratoireplankkit

- Role : Aratoires de grotte de cristal : cadre de resultats planifies et revus pour la famille aratoire, acteur direct du volet 310.
- D : learningkit, anthelmedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aratoire gagne un mode differentiel avec jalons coches.

### 30992 aratoiresealkit

- Role : Aratoires de grotte de cristal : registre canonique signe pour la famille aratoire, acteur direct du volet 310.
- D : aratoireplankkit, anthelmedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aratoire gagne un mode differentiel avec signature locale.

### 30993 aratoiregatekit

- Role : Aratoires de grotte de cristal : porte d acces avec erreurs explicites et reprise a la barre pour la famille aratoire, acteur direct du volet 310.
- D : aratoiresealkit, anthelmedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aratoire gagne un mode differentiel avec permissions explicites.

### 30994 aratoirelogkit

- Role : Aratoires de grotte de cristal : journal avec rotation et lecture rejouable pour la famille aratoire, acteur direct du volet 310.
- D : aratoiregatekit, anthelmedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aratoire gagne un mode differentiel avec retention parametree.

### 30995 aratoirepickkit

- Role : Aratoires de grotte de cristal : echantillonneur selectif pondere pour la famille aratoire, acteur direct du volet 310.
- D : aratoirelogkit, anthelmedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aratoire gagne un mode differentiel avec poids ajustables.

### 30996 aratoirefoldkit

- Role : Aratoires de grotte de cristal : pliage de cas identiques avec consommation pour la famille aratoire, acteur direct du volet 310.
- D : aratoirepickkit, anthelmedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aratoire gagne un mode differentiel avec prises finies.

### 30997 aratoiremarkkit

- Role : Aratoires de grotte de cristal : marqueur et recherche rapide par empreinte pour la famille aratoire, acteur direct du volet 310.
- D : aratoirefoldkit, anthelmedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aratoire gagne un mode differentiel avec empreintes stables.

### 30998 aratoireguardkit

- Role : Aratoires de grotte de cristal : sentinelle a seuils avec reprise mesuree pour la famille aratoire, acteur direct du volet 310.
- D : aratoiremarkkit, anthelmedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aratoire gagne un mode differentiel avec escalation encadree.

### 30999 aratoireledgerkit

- Role : Aratoires de grotte de cristal : etat des evenements horodate pour la famille aratoire, acteur direct du volet 310.
- D : aratoireguardkit, anthelmedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, aplite, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aratoire gagne un mode differentiel avec export nettoye.

### 31000 aratoiredrillkit

- Role : Aratoires de grotte de cristal : exercice complet de bout en bout avec rapport pour la famille aratoire, acteur direct du volet 310.
- D : aratoireledgerkit, anthelmedrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, aplite, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille aratoire gagne un mode differentiel avec scenarios tournes.  
Fin du volet 310 (30901 a 31000).

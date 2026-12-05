# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 150 (14901 a 15000)

Volet 150 : 100 monolithes numerotes de 14901 a 15000, dependances et noms verifies mecaniquement contre les volets 1 a V-1 (volets 1 a V-1), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a V-1, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 15000.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a V-1 issus des canvases livres, ranges de 1491 a 1500 avec rappel des volets 1 a V-1 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

marrube|Marrubes de vivier  
meleze|Melezes de tringle  
myrte|Myrtes de tube  
navelle|Navelles de jalon  
nerprun|Nerpruns de xenon  
niaouli|Niaoulis de joug  
noisette|Noisettes de kefir  
noyer|Noyers de loustic  
oenanthe|Oenanthes de marchepied  
opoponax|Opoponax de napperon

## Lot 1491 (Marrubes de vivier) (monolithes 14901 a 14910) —

### 14901 marrubesealkit

- Role : Marrubes de vivier : registre canonique signe pour la famille marrube, acteur direct du volet 150.
- D : learningkit, imbuiranaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille marrube gagne un mode differentiel avec signature locale.

### 14902 marrubegatekit

- Role : Marrubes de vivier : porte d acces avec erreurs explicites et reprise a la barre pour la famille marrube, acteur direct du volet 150.
- D : marrubesealkit, imbuiranaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille marrube gagne un mode differentiel avec permissions explicites.

### 14903 marrubelogkit

- Role : Marrubes de vivier : journal avec rotation et lecture rejouable pour la famille marrube, acteur direct du volet 150.
- D : marrubegatekit, imbuiranaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille marrube gagne un mode differentiel avec retention parametree.

### 14904 marrubepickkit

- Role : Marrubes de vivier : echantillonneur selectif pondere pour la famille marrube, acteur direct du volet 150.
- D : marrubelogkit, imbuiranaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille marrube gagne un mode differentiel avec poids ajustables.

### 14905 marrubefoldkit

- Role : Marrubes de vivier : pliage de cas identiques avec consommation pour la famille marrube, acteur direct du volet 150.
- D : marrubepickkit, imbuiranaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille marrube gagne un mode differentiel avec prises finies.

### 14906 marrubemarkkit

- Role : Marrubes de vivier : marqueur et recherche rapide par empreinte pour la famille marrube, acteur direct du volet 150.
- D : marrubefoldkit, imbuiranaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille marrube gagne un mode differentiel avec empreintes stables.

### 14907 marrubeguardkit

- Role : Marrubes de vivier : sentinelle a seuils avec reprise mesuree pour la famille marrube, acteur direct du volet 150.
- D : marrubemarkkit, imbuiranaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille marrube gagne un mode differentiel avec escalation encadree.

### 14908 marrubeledgerkit

- Role : Marrubes de vivier : etat des evenements horodate pour la famille marrube, acteur direct du volet 150.
- D : marrubeguardkit, imbuiranaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille marrube gagne un mode differentiel avec export nettoye.

### 14909 marrubedrillkit

- Role : Marrubes de vivier : exercice complet de bout en bout avec rapport pour la famille marrube, acteur direct du volet 150.
- D : marrubeledgerkit, imbuiranaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille marrube gagne un mode differentiel avec scenarios tournes.

### 14910 marrubeplankkit

- Role : Marrubes de vivier : cadre de resultats planifies et revus pour la famille marrube, acteur direct du volet 150.
- D : marrubedrillkit, imbuiranaplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille marrube gagne un mode differentiel avec jalons coches.

## Lot 1492 (Melezes de tringle) (monolithes 14911 a 14920) —

### 14911 melezegatekit

- Role : Melezes de tringle : porte d acces avec erreurs explicites et reprise a la barre pour la famille meleze, acteur direct du volet 150.
- D : learningkit, jonquillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meleze gagne un mode differentiel avec permissions explicites.

### 14912 melezelogkit

- Role : Melezes de tringle : journal avec rotation et lecture rejouable pour la famille meleze, acteur direct du volet 150.
- D : melezegatekit, jonquillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meleze gagne un mode differentiel avec retention parametree.

### 14913 melezepickkit

- Role : Melezes de tringle : echantillonneur selectif pondere pour la famille meleze, acteur direct du volet 150.
- D : melezelogkit, jonquillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meleze gagne un mode differentiel avec poids ajustables.

### 14914 melezefoldkit

- Role : Melezes de tringle : pliage de cas identiques avec consommation pour la famille meleze, acteur direct du volet 150.
- D : melezepickkit, jonquillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meleze gagne un mode differentiel avec prises finies.

### 14915 melezemarkkit

- Role : Melezes de tringle : marqueur et recherche rapide par empreinte pour la famille meleze, acteur direct du volet 150.
- D : melezefoldkit, jonquillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meleze gagne un mode differentiel avec empreintes stables.

### 14916 melezeguardkit

- Role : Melezes de tringle : sentinelle a seuils avec reprise mesuree pour la famille meleze, acteur direct du volet 150.
- D : melezemarkkit, jonquillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meleze gagne un mode differentiel avec escalation encadree.

### 14917 melezeledgerkit

- Role : Melezes de tringle : etat des evenements horodate pour la famille meleze, acteur direct du volet 150.
- D : melezeguardkit, jonquillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meleze gagne un mode differentiel avec export nettoye.

### 14918 melezedrillkit

- Role : Melezes de tringle : exercice complet de bout en bout avec rapport pour la famille meleze, acteur direct du volet 150.
- D : melezeledgerkit, jonquillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille meleze gagne un mode differentiel avec scenarios tournes.

### 14919 melezeplankkit

- Role : Melezes de tringle : cadre de resultats planifies et revus pour la famille meleze, acteur direct du volet 150.
- D : melezedrillkit, jonquillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meleze gagne un mode differentiel avec jalons coches.

### 14920 melezesealkit

- Role : Melezes de tringle : registre canonique signe pour la famille meleze, acteur direct du volet 150.
- D : melezeplankkit, jonquillesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille meleze gagne un mode differentiel avec signature locale.

## Lot 1493 (Myrtes de tube) (monolithes 14921 a 14930) —

### 14921 myrtelogkit

- Role : Myrtes de tube : journal avec rotation et lecture rejouable pour la famille myrte, acteur direct du volet 150.
- D : learningkit, julepgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille myrte gagne un mode differentiel avec retention parametree.

### 14922 myrtepickkit

- Role : Myrtes de tube : echantillonneur selectif pondere pour la famille myrte, acteur direct du volet 150.
- D : myrtelogkit, julepgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille myrte gagne un mode differentiel avec poids ajustables.

### 14923 myrtefoldkit

- Role : Myrtes de tube : pliage de cas identiques avec consommation pour la famille myrte, acteur direct du volet 150.
- D : myrtepickkit, julepgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille myrte gagne un mode differentiel avec prises finies.

### 14924 myrtemarkkit

- Role : Myrtes de tube : marqueur et recherche rapide par empreinte pour la famille myrte, acteur direct du volet 150.
- D : myrtefoldkit, julepgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille myrte gagne un mode differentiel avec empreintes stables.

### 14925 myrteguardkit

- Role : Myrtes de tube : sentinelle a seuils avec reprise mesuree pour la famille myrte, acteur direct du volet 150.
- D : myrtemarkkit, julepgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille myrte gagne un mode differentiel avec escalation encadree.

### 14926 myrteledgerkit

- Role : Myrtes de tube : etat des evenements horodate pour la famille myrte, acteur direct du volet 150.
- D : myrteguardkit, julepgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille myrte gagne un mode differentiel avec export nettoye.

### 14927 myrtedrillkit

- Role : Myrtes de tube : exercice complet de bout en bout avec rapport pour la famille myrte, acteur direct du volet 150.
- D : myrteledgerkit, julepgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille myrte gagne un mode differentiel avec scenarios tournes.

### 14928 myrteplankkit

- Role : Myrtes de tube : cadre de resultats planifies et revus pour la famille myrte, acteur direct du volet 150.
- D : myrtedrillkit, julepgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille myrte gagne un mode differentiel avec jalons coches.

### 14929 myrtesealkit

- Role : Myrtes de tube : registre canonique signe pour la famille myrte, acteur direct du volet 150.
- D : myrteplankkit, julepgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille myrte gagne un mode differentiel avec signature locale.

### 14930 myrtegatekit

- Role : Myrtes de tube : porte d acces avec erreurs explicites et reprise a la barre pour la famille myrte, acteur direct du volet 150.
- D : myrtesealkit, julepgatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille myrte gagne un mode differentiel avec permissions explicites.

## Lot 1494 (Navelles de jalon) (monolithes 14931 a 14940) —

### 14931 navellepickkit

- Role : Navelles de jalon : echantillonneur selectif pondere pour la famille navelle, acteur direct du volet 150.
- D : learningkit, laiteronlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille navelle gagne un mode differentiel avec poids ajustables.

### 14932 navellefoldkit

- Role : Navelles de jalon : pliage de cas identiques avec consommation pour la famille navelle, acteur direct du volet 150.
- D : navellepickkit, laiteronlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille navelle gagne un mode differentiel avec prises finies.

### 14933 navellemarkkit

- Role : Navelles de jalon : marqueur et recherche rapide par empreinte pour la famille navelle, acteur direct du volet 150.
- D : navellefoldkit, laiteronlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille navelle gagne un mode differentiel avec empreintes stables.

### 14934 navelleguardkit

- Role : Navelles de jalon : sentinelle a seuils avec reprise mesuree pour la famille navelle, acteur direct du volet 150.
- D : navellemarkkit, laiteronlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille navelle gagne un mode differentiel avec escalation encadree.

### 14935 navelleledgerkit

- Role : Navelles de jalon : etat des evenements horodate pour la famille navelle, acteur direct du volet 150.
- D : navelleguardkit, laiteronlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille navelle gagne un mode differentiel avec export nettoye.

### 14936 navelledrillkit

- Role : Navelles de jalon : exercice complet de bout en bout avec rapport pour la famille navelle, acteur direct du volet 150.
- D : navelleledgerkit, laiteronlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille navelle gagne un mode differentiel avec scenarios tournes.

### 14937 navelleplankkit

- Role : Navelles de jalon : cadre de resultats planifies et revus pour la famille navelle, acteur direct du volet 150.
- D : navelledrillkit, laiteronlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille navelle gagne un mode differentiel avec jalons coches.

### 14938 navellesealkit

- Role : Navelles de jalon : registre canonique signe pour la famille navelle, acteur direct du volet 150.
- D : navelleplankkit, laiteronlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille navelle gagne un mode differentiel avec signature locale.

### 14939 navellegatekit

- Role : Navelles de jalon : porte d acces avec erreurs explicites et reprise a la barre pour la famille navelle, acteur direct du volet 150.
- D : navellesealkit, laiteronlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille navelle gagne un mode differentiel avec permissions explicites.

### 14940 navellelogkit

- Role : Navelles de jalon : journal avec rotation et lecture rejouable pour la famille navelle, acteur direct du volet 150.
- D : navellegatekit, laiteronlogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille navelle gagne un mode differentiel avec retention parametree.

## Lot 1495 (Nerpruns de xenon) (monolithes 14941 a 14950) —

### 14941 nerprunfoldkit

- Role : Nerpruns de xenon : pliage de cas identiques avec consommation pour la famille nerprun, acteur direct du volet 150.
- D : learningkit, lampourdepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille nerprun gagne un mode differentiel avec prises finies.

### 14942 nerprunmarkkit

- Role : Nerpruns de xenon : marqueur et recherche rapide par empreinte pour la famille nerprun, acteur direct du volet 150.
- D : nerprunfoldkit, lampourdepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille nerprun gagne un mode differentiel avec empreintes stables.

### 14943 nerprunguardkit

- Role : Nerpruns de xenon : sentinelle a seuils avec reprise mesuree pour la famille nerprun, acteur direct du volet 150.
- D : nerprunmarkkit, lampourdepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille nerprun gagne un mode differentiel avec escalation encadree.

### 14944 nerprunledgerkit

- Role : Nerpruns de xenon : etat des evenements horodate pour la famille nerprun, acteur direct du volet 150.
- D : nerprunguardkit, lampourdepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille nerprun gagne un mode differentiel avec export nettoye.

### 14945 nerprundrillkit

- Role : Nerpruns de xenon : exercice complet de bout en bout avec rapport pour la famille nerprun, acteur direct du volet 150.
- D : nerprunledgerkit, lampourdepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille nerprun gagne un mode differentiel avec scenarios tournes.

### 14946 nerprunplankkit

- Role : Nerpruns de xenon : cadre de resultats planifies et revus pour la famille nerprun, acteur direct du volet 150.
- D : nerprundrillkit, lampourdepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille nerprun gagne un mode differentiel avec jalons coches.

### 14947 nerprunsealkit

- Role : Nerpruns de xenon : registre canonique signe pour la famille nerprun, acteur direct du volet 150.
- D : nerprunplankkit, lampourdepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille nerprun gagne un mode differentiel avec signature locale.

### 14948 nerprungatekit

- Role : Nerpruns de xenon : porte d acces avec erreurs explicites et reprise a la barre pour la famille nerprun, acteur direct du volet 150.
- D : nerprunsealkit, lampourdepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille nerprun gagne un mode differentiel avec permissions explicites.

### 14949 nerprunlogkit

- Role : Nerpruns de xenon : journal avec rotation et lecture rejouable pour la famille nerprun, acteur direct du volet 150.
- D : nerprungatekit, lampourdepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille nerprun gagne un mode differentiel avec retention parametree.

### 14950 nerprunpickkit

- Role : Nerpruns de xenon : echantillonneur selectif pondere pour la famille nerprun, acteur direct du volet 150.
- D : nerprunlogkit, lampourdepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille nerprun gagne un mode differentiel avec poids ajustables.

## Lot 1496 (Niaoulis de joug) (monolithes 14951 a 14960) —

### 14951 niaoulimarkkit

- Role : Niaoulis de joug : marqueur et recherche rapide par empreinte pour la famille niaouli, acteur direct du volet 150.
- D : learningkit, lapacefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille niaouli gagne un mode differentiel avec empreintes stables.

### 14952 niaouliguardkit

- Role : Niaoulis de joug : sentinelle a seuils avec reprise mesuree pour la famille niaouli, acteur direct du volet 150.
- D : niaoulimarkkit, lapacefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille niaouli gagne un mode differentiel avec escalation encadree.

### 14953 niaouliledgerkit

- Role : Niaoulis de joug : etat des evenements horodate pour la famille niaouli, acteur direct du volet 150.
- D : niaouliguardkit, lapacefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille niaouli gagne un mode differentiel avec export nettoye.

### 14954 niaoulidrillkit

- Role : Niaoulis de joug : exercice complet de bout en bout avec rapport pour la famille niaouli, acteur direct du volet 150.
- D : niaouliledgerkit, lapacefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille niaouli gagne un mode differentiel avec scenarios tournes.

### 14955 niaouliplankkit

- Role : Niaoulis de joug : cadre de resultats planifies et revus pour la famille niaouli, acteur direct du volet 150.
- D : niaoulidrillkit, lapacefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille niaouli gagne un mode differentiel avec jalons coches.

### 14956 niaoulisealkit

- Role : Niaoulis de joug : registre canonique signe pour la famille niaouli, acteur direct du volet 150.
- D : niaouliplankkit, lapacefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille niaouli gagne un mode differentiel avec signature locale.

### 14957 niaouligatekit

- Role : Niaoulis de joug : porte d acces avec erreurs explicites et reprise a la barre pour la famille niaouli, acteur direct du volet 150.
- D : niaoulisealkit, lapacefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille niaouli gagne un mode differentiel avec permissions explicites.

### 14958 niaoulilogkit

- Role : Niaoulis de joug : journal avec rotation et lecture rejouable pour la famille niaouli, acteur direct du volet 150.
- D : niaouligatekit, lapacefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille niaouli gagne un mode differentiel avec retention parametree.

### 14959 niaoulipickkit

- Role : Niaoulis de joug : echantillonneur selectif pondere pour la famille niaouli, acteur direct du volet 150.
- D : niaoulilogkit, lapacefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille niaouli gagne un mode differentiel avec poids ajustables.

### 14960 niaoulifoldkit

- Role : Niaoulis de joug : pliage de cas identiques avec consommation pour la famille niaouli, acteur direct du volet 150.
- D : niaoulipickkit, lapacefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille niaouli gagne un mode differentiel avec prises finies.

## Lot 1497 (Noisettes de kefir) (monolithes 14961 a 14970) —

### 14961 noisetteguardkit

- Role : Noisettes de kefir : sentinelle a seuils avec reprise mesuree pour la famille noisette, acteur direct du volet 150.
- D : learningkit, linaigrettemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille noisette gagne un mode differentiel avec escalation encadree.

### 14962 noisetteledgerkit

- Role : Noisettes de kefir : etat des evenements horodate pour la famille noisette, acteur direct du volet 150.
- D : noisetteguardkit, linaigrettemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille noisette gagne un mode differentiel avec export nettoye.

### 14963 noisettedrillkit

- Role : Noisettes de kefir : exercice complet de bout en bout avec rapport pour la famille noisette, acteur direct du volet 150.
- D : noisetteledgerkit, linaigrettemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille noisette gagne un mode differentiel avec scenarios tournes.

### 14964 noisetteplankkit

- Role : Noisettes de kefir : cadre de resultats planifies et revus pour la famille noisette, acteur direct du volet 150.
- D : noisettedrillkit, linaigrettemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille noisette gagne un mode differentiel avec jalons coches.

### 14965 noisettesealkit

- Role : Noisettes de kefir : registre canonique signe pour la famille noisette, acteur direct du volet 150.
- D : noisetteplankkit, linaigrettemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille noisette gagne un mode differentiel avec signature locale.

### 14966 noisettegatekit

- Role : Noisettes de kefir : porte d acces avec erreurs explicites et reprise a la barre pour la famille noisette, acteur direct du volet 150.
- D : noisettesealkit, linaigrettemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille noisette gagne un mode differentiel avec permissions explicites.

### 14967 noisettelogkit

- Role : Noisettes de kefir : journal avec rotation et lecture rejouable pour la famille noisette, acteur direct du volet 150.
- D : noisettegatekit, linaigrettemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille noisette gagne un mode differentiel avec retention parametree.

### 14968 noisettepickkit

- Role : Noisettes de kefir : echantillonneur selectif pondere pour la famille noisette, acteur direct du volet 150.
- D : noisettelogkit, linaigrettemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille noisette gagne un mode differentiel avec poids ajustables.

### 14969 noisettefoldkit

- Role : Noisettes de kefir : pliage de cas identiques avec consommation pour la famille noisette, acteur direct du volet 150.
- D : noisettepickkit, linaigrettemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille noisette gagne un mode differentiel avec prises finies.

### 14970 noisettemarkkit

- Role : Noisettes de kefir : marqueur et recherche rapide par empreinte pour la famille noisette, acteur direct du volet 150.
- D : noisettefoldkit, linaigrettemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille noisette gagne un mode differentiel avec empreintes stables.

## Lot 1498 (Noyers de loustic) (monolithes 14971 a 14980) —

### 14971 noyerledgerkit

- Role : Noyers de loustic : etat des evenements horodate pour la famille noyer, acteur direct du volet 150.
- D : learningkit, linalolguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille noyer gagne un mode differentiel avec export nettoye.

### 14972 noyerdrillkit

- Role : Noyers de loustic : exercice complet de bout en bout avec rapport pour la famille noyer, acteur direct du volet 150.
- D : noyerledgerkit, linalolguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille noyer gagne un mode differentiel avec scenarios tournes.

### 14973 noyerplankkit

- Role : Noyers de loustic : cadre de resultats planifies et revus pour la famille noyer, acteur direct du volet 150.
- D : noyerdrillkit, linalolguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille noyer gagne un mode differentiel avec jalons coches.

### 14974 noyersealkit

- Role : Noyers de loustic : registre canonique signe pour la famille noyer, acteur direct du volet 150.
- D : noyerplankkit, linalolguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille noyer gagne un mode differentiel avec signature locale.

### 14975 noyergatekit

- Role : Noyers de loustic : porte d acces avec erreurs explicites et reprise a la barre pour la famille noyer, acteur direct du volet 150.
- D : noyersealkit, linalolguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille noyer gagne un mode differentiel avec permissions explicites.

### 14976 noyerlogkit

- Role : Noyers de loustic : journal avec rotation et lecture rejouable pour la famille noyer, acteur direct du volet 150.
- D : noyergatekit, linalolguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille noyer gagne un mode differentiel avec retention parametree.

### 14977 noyerpickkit

- Role : Noyers de loustic : echantillonneur selectif pondere pour la famille noyer, acteur direct du volet 150.
- D : noyerlogkit, linalolguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille noyer gagne un mode differentiel avec poids ajustables.

### 14978 noyerfoldkit

- Role : Noyers de loustic : pliage de cas identiques avec consommation pour la famille noyer, acteur direct du volet 150.
- D : noyerpickkit, linalolguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille noyer gagne un mode differentiel avec prises finies.

### 14979 noyermarkkit

- Role : Noyers de loustic : marqueur et recherche rapide par empreinte pour la famille noyer, acteur direct du volet 150.
- D : noyerfoldkit, linalolguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille noyer gagne un mode differentiel avec empreintes stables.

### 14980 noyerguardkit

- Role : Noyers de loustic : sentinelle a seuils avec reprise mesuree pour la famille noyer, acteur direct du volet 150.
- D : noyermarkkit, linalolguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille noyer gagne un mode differentiel avec escalation encadree.

## Lot 1499 (Oenanthes de marchepied) (monolithes 14981 a 14990) —

### 14981 oenanthedrillkit

- Role : Oenanthes de marchepied : exercice complet de bout en bout avec rapport pour la famille oenanthe, acteur direct du volet 150.
- D : learningkit, lupinledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille oenanthe gagne un mode differentiel avec scenarios tournes.

### 14982 oenantheplankkit

- Role : Oenanthes de marchepied : cadre de resultats planifies et revus pour la famille oenanthe, acteur direct du volet 150.
- D : oenanthedrillkit, lupinledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille oenanthe gagne un mode differentiel avec jalons coches.

### 14983 oenanthesealkit

- Role : Oenanthes de marchepied : registre canonique signe pour la famille oenanthe, acteur direct du volet 150.
- D : oenantheplankkit, lupinledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille oenanthe gagne un mode differentiel avec signature locale.

### 14984 oenanthegatekit

- Role : Oenanthes de marchepied : porte d acces avec erreurs explicites et reprise a la barre pour la famille oenanthe, acteur direct du volet 150.
- D : oenanthesealkit, lupinledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille oenanthe gagne un mode differentiel avec permissions explicites.

### 14985 oenanthelogkit

- Role : Oenanthes de marchepied : journal avec rotation et lecture rejouable pour la famille oenanthe, acteur direct du volet 150.
- D : oenanthegatekit, lupinledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille oenanthe gagne un mode differentiel avec retention parametree.

### 14986 oenanthepickkit

- Role : Oenanthes de marchepied : echantillonneur selectif pondere pour la famille oenanthe, acteur direct du volet 150.
- D : oenanthelogkit, lupinledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille oenanthe gagne un mode differentiel avec poids ajustables.

### 14987 oenanthefoldkit

- Role : Oenanthes de marchepied : pliage de cas identiques avec consommation pour la famille oenanthe, acteur direct du volet 150.
- D : oenanthepickkit, lupinledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille oenanthe gagne un mode differentiel avec prises finies.

### 14988 oenanthemarkkit

- Role : Oenanthes de marchepied : marqueur et recherche rapide par empreinte pour la famille oenanthe, acteur direct du volet 150.
- D : oenanthefoldkit, lupinledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille oenanthe gagne un mode differentiel avec empreintes stables.

### 14989 oenantheguardkit

- Role : Oenanthes de marchepied : sentinelle a seuils avec reprise mesuree pour la famille oenanthe, acteur direct du volet 150.
- D : oenanthemarkkit, lupinledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille oenanthe gagne un mode differentiel avec escalation encadree.

### 14990 oenantheledgerkit

- Role : Oenanthes de marchepied : etat des evenements horodate pour la famille oenanthe, acteur direct du volet 150.
- D : oenantheguardkit, lupinledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille oenanthe gagne un mode differentiel avec export nettoye.

## Lot 1500 (gouvernance bilan des 15000) (monolithes 14991 a 15000) —

### 14991 opoponaxplankkit

- Role : gouvernance bilan des 15000 : cadre de resultats planifies et revus pour la famille opoponax, acteur direct du volet 150.
- D : learningkit, macluradrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille opoponax gagne un mode differentiel avec jalons coches.

### 14992 opoponaxsealkit

- Role : gouvernance bilan des 15000 : registre canonique signe pour la famille opoponax, acteur direct du volet 150.
- D : opoponaxplankkit, macluradrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille opoponax gagne un mode differentiel avec signature locale.

### 14993 opoponaxgatekit

- Role : gouvernance bilan des 15000 : porte d acces avec erreurs explicites et reprise a la barre pour la famille opoponax, acteur direct du volet 150.
- D : opoponaxsealkit, macluradrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille opoponax gagne un mode differentiel avec permissions explicites.

### 14994 opoponaxlogkit

- Role : gouvernance bilan des 15000 : journal avec rotation et lecture rejouable pour la famille opoponax, acteur direct du volet 150.
- D : opoponaxgatekit, macluradrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille opoponax gagne un mode differentiel avec retention parametree.

### 14995 opoponaxpickkit

- Role : gouvernance bilan des 15000 : echantillonneur selectif pondere pour la famille opoponax, acteur direct du volet 150.
- D : opoponaxlogkit, macluradrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille opoponax gagne un mode differentiel avec poids ajustables.

### 14996 opoponaxfoldkit

- Role : gouvernance bilan des 15000 : pliage de cas identiques avec consommation pour la famille opoponax, acteur direct du volet 150.
- D : opoponaxpickkit, macluradrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille opoponax gagne un mode differentiel avec prises finies.

### 14997 opoponaxmarkkit

- Role : gouvernance bilan des 15000 : marqueur et recherche rapide par empreinte pour la famille opoponax, acteur direct du volet 150.
- D : opoponaxfoldkit, macluradrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille opoponax gagne un mode differentiel avec empreintes stables.

### 14998 opoponaxguardkit

- Role : gouvernance bilan des 15000 : sentinelle a seuils avec reprise mesuree pour la famille opoponax, acteur direct du volet 150.
- D : opoponaxmarkkit, macluradrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille opoponax gagne un mode differentiel avec escalation encadree.

### 14999 opoponaxledgerkit

- Role : gouvernance bilan des 15000 : etat des evenements horodate pour la famille opoponax, acteur direct du volet 150.
- D : opoponaxguardkit, macluradrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille opoponax gagne un mode differentiel avec export nettoye.

### 15000 opoponaxdrillkit

- Role : gouvernance bilan des 15000 : exercice complet de bout en bout avec rapport pour la famille opoponax, acteur direct du volet 150.
- D : opoponaxledgerkit, macluradrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille opoponax gagne un mode differentiel avec scenarios tournes.  
Fin du volet 150 (14901 a 15000).
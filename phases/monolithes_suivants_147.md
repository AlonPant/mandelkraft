# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 147 (14601 a 14700)

Volet 147 : 100 monolithes numerotes de 14601 a 14700, dependances et noms verifies mecaniquement contre les volets 1 a V-1 (volets 1 a V-1), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a V-1, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 14700.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a V-1 issus des canvases livres, ranges de 1461 a 1470 avec rappel des volets 1 a V-1 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

dactyle|Dactyles de lampion  
doucette|Doucettes de moule  
douceur|Douceurs de nombril  
echeveau|Echeveaux de pommeau  
esterlu|Esterlus de quignon  
fauvette|Fauvettes de rivet  
fenassy|Fenassys de sabot  
feverole|Feveroles de tamis  
frene|Frenes de tonneau  
fritillaire|Fritillaires de vernis

## Lot 1461 (Dactyles de lampion) (monolithes 14601 a 14610) —

### 14601 dactylesealkit

- Role : Dactyles de lampion : registre canonique signe pour la famille dactyle, acteur direct du volet 147.
- D : learningkit, chondrilleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dactyle gagne un mode differentiel avec signature locale.

### 14602 dactylegatekit

- Role : Dactyles de lampion : porte d acces avec erreurs explicites et reprise a la barre pour la famille dactyle, acteur direct du volet 147.
- D : dactylesealkit, chondrilleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dactyle gagne un mode differentiel avec permissions explicites.

### 14603 dactylelogkit

- Role : Dactyles de lampion : journal avec rotation et lecture rejouable pour la famille dactyle, acteur direct du volet 147.
- D : dactylegatekit, chondrilleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dactyle gagne un mode differentiel avec retention parametree.

### 14604 dactylepickkit

- Role : Dactyles de lampion : echantillonneur selectif pondere pour la famille dactyle, acteur direct du volet 147.
- D : dactylelogkit, chondrilleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dactyle gagne un mode differentiel avec poids ajustables.

### 14605 dactylefoldkit

- Role : Dactyles de lampion : pliage de cas identiques avec consommation pour la famille dactyle, acteur direct du volet 147.
- D : dactylepickkit, chondrilleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dactyle gagne un mode differentiel avec prises finies.

### 14606 dactylemarkkit

- Role : Dactyles de lampion : marqueur et recherche rapide par empreinte pour la famille dactyle, acteur direct du volet 147.
- D : dactylefoldkit, chondrilleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dactyle gagne un mode differentiel avec empreintes stables.

### 14607 dactyleguardkit

- Role : Dactyles de lampion : sentinelle a seuils avec reprise mesuree pour la famille dactyle, acteur direct du volet 147.
- D : dactylemarkkit, chondrilleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dactyle gagne un mode differentiel avec escalation encadree.

### 14608 dactyleledgerkit

- Role : Dactyles de lampion : etat des evenements horodate pour la famille dactyle, acteur direct du volet 147.
- D : dactyleguardkit, chondrilleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dactyle gagne un mode differentiel avec export nettoye.

### 14609 dactyledrillkit

- Role : Dactyles de lampion : exercice complet de bout en bout avec rapport pour la famille dactyle, acteur direct du volet 147.
- D : dactyleledgerkit, chondrilleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille dactyle gagne un mode differentiel avec scenarios tournes.

### 14610 dactyleplankkit

- Role : Dactyles de lampion : cadre de resultats planifies et revus pour la famille dactyle, acteur direct du volet 147.
- D : dactyledrillkit, chondrilleplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille dactyle gagne un mode differentiel avec jalons coches.

## Lot 1462 (Doucettes de moule) (monolithes 14611 a 14620) —

### 14611 doucettegatekit

- Role : Doucettes de moule : porte d acces avec erreurs explicites et reprise a la barre pour la famille doucette, acteur direct du volet 147.
- D : learningkit, cochlariasealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille doucette gagne un mode differentiel avec permissions explicites.

### 14612 doucettelogkit

- Role : Doucettes de moule : journal avec rotation et lecture rejouable pour la famille doucette, acteur direct du volet 147.
- D : doucettegatekit, cochlariasealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille doucette gagne un mode differentiel avec retention parametree.

### 14613 doucettepickkit

- Role : Doucettes de moule : echantillonneur selectif pondere pour la famille doucette, acteur direct du volet 147.
- D : doucettelogkit, cochlariasealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille doucette gagne un mode differentiel avec poids ajustables.

### 14614 doucettefoldkit

- Role : Doucettes de moule : pliage de cas identiques avec consommation pour la famille doucette, acteur direct du volet 147.
- D : doucettepickkit, cochlariasealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille doucette gagne un mode differentiel avec prises finies.

### 14615 doucettemarkkit

- Role : Doucettes de moule : marqueur et recherche rapide par empreinte pour la famille doucette, acteur direct du volet 147.
- D : doucettefoldkit, cochlariasealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille doucette gagne un mode differentiel avec empreintes stables.

### 14616 doucetteguardkit

- Role : Doucettes de moule : sentinelle a seuils avec reprise mesuree pour la famille doucette, acteur direct du volet 147.
- D : doucettemarkkit, cochlariasealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille doucette gagne un mode differentiel avec escalation encadree.

### 14617 doucetteledgerkit

- Role : Doucettes de moule : etat des evenements horodate pour la famille doucette, acteur direct du volet 147.
- D : doucetteguardkit, cochlariasealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille doucette gagne un mode differentiel avec export nettoye.

### 14618 doucettedrillkit

- Role : Doucettes de moule : exercice complet de bout en bout avec rapport pour la famille doucette, acteur direct du volet 147.
- D : doucetteledgerkit, cochlariasealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille doucette gagne un mode differentiel avec scenarios tournes.

### 14619 doucetteplankkit

- Role : Doucettes de moule : cadre de resultats planifies et revus pour la famille doucette, acteur direct du volet 147.
- D : doucettedrillkit, cochlariasealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille doucette gagne un mode differentiel avec jalons coches.

### 14620 doucettesealkit

- Role : Doucettes de moule : registre canonique signe pour la famille doucette, acteur direct du volet 147.
- D : doucetteplankkit, cochlariasealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille doucette gagne un mode differentiel avec signature locale.

## Lot 1463 (Douceurs de nombril) (monolithes 14621 a 14630) —

### 14621 douceurlogkit

- Role : Douceurs de nombril : journal avec rotation et lecture rejouable pour la famille douceur, acteur direct du volet 147.
- D : learningkit, consoudegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille douceur gagne un mode differentiel avec retention parametree.

### 14622 douceurpickkit

- Role : Douceurs de nombril : echantillonneur selectif pondere pour la famille douceur, acteur direct du volet 147.
- D : douceurlogkit, consoudegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille douceur gagne un mode differentiel avec poids ajustables.

### 14623 douceurfoldkit

- Role : Douceurs de nombril : pliage de cas identiques avec consommation pour la famille douceur, acteur direct du volet 147.
- D : douceurpickkit, consoudegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille douceur gagne un mode differentiel avec prises finies.

### 14624 douceurmarkkit

- Role : Douceurs de nombril : marqueur et recherche rapide par empreinte pour la famille douceur, acteur direct du volet 147.
- D : douceurfoldkit, consoudegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille douceur gagne un mode differentiel avec empreintes stables.

### 14625 douceurguardkit

- Role : Douceurs de nombril : sentinelle a seuils avec reprise mesuree pour la famille douceur, acteur direct du volet 147.
- D : douceurmarkkit, consoudegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille douceur gagne un mode differentiel avec escalation encadree.

### 14626 douceurledgerkit

- Role : Douceurs de nombril : etat des evenements horodate pour la famille douceur, acteur direct du volet 147.
- D : douceurguardkit, consoudegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille douceur gagne un mode differentiel avec export nettoye.

### 14627 douceurdrillkit

- Role : Douceurs de nombril : exercice complet de bout en bout avec rapport pour la famille douceur, acteur direct du volet 147.
- D : douceurledgerkit, consoudegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille douceur gagne un mode differentiel avec scenarios tournes.

### 14628 douceurplankkit

- Role : Douceurs de nombril : cadre de resultats planifies et revus pour la famille douceur, acteur direct du volet 147.
- D : douceurdrillkit, consoudegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille douceur gagne un mode differentiel avec jalons coches.

### 14629 douceursealkit

- Role : Douceurs de nombril : registre canonique signe pour la famille douceur, acteur direct du volet 147.
- D : douceurplankkit, consoudegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille douceur gagne un mode differentiel avec signature locale.

### 14630 douceurgatekit

- Role : Douceurs de nombril : porte d acces avec erreurs explicites et reprise a la barre pour la famille douceur, acteur direct du volet 147.
- D : douceursealkit, consoudegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille douceur gagne un mode differentiel avec permissions explicites.

## Lot 1464 (Echeveaux de pommeau) (monolithes 14631 a 14640) —

### 14631 echeveaupickkit

- Role : Echeveaux de pommeau : echantillonneur selectif pondere pour la famille echeveau, acteur direct du volet 147.
- D : learningkit, cornouillelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echeveau gagne un mode differentiel avec poids ajustables.

### 14632 echeveaufoldkit

- Role : Echeveaux de pommeau : pliage de cas identiques avec consommation pour la famille echeveau, acteur direct du volet 147.
- D : echeveaupickkit, cornouillelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echeveau gagne un mode differentiel avec prises finies.

### 14633 echeveaumarkkit

- Role : Echeveaux de pommeau : marqueur et recherche rapide par empreinte pour la famille echeveau, acteur direct du volet 147.
- D : echeveaufoldkit, cornouillelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echeveau gagne un mode differentiel avec empreintes stables.

### 14634 echeveauguardkit

- Role : Echeveaux de pommeau : sentinelle a seuils avec reprise mesuree pour la famille echeveau, acteur direct du volet 147.
- D : echeveaumarkkit, cornouillelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echeveau gagne un mode differentiel avec escalation encadree.

### 14635 echeveauledgerkit

- Role : Echeveaux de pommeau : etat des evenements horodate pour la famille echeveau, acteur direct du volet 147.
- D : echeveauguardkit, cornouillelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echeveau gagne un mode differentiel avec export nettoye.

### 14636 echeveaudrillkit

- Role : Echeveaux de pommeau : exercice complet de bout en bout avec rapport pour la famille echeveau, acteur direct du volet 147.
- D : echeveauledgerkit, cornouillelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille echeveau gagne un mode differentiel avec scenarios tournes.

### 14637 echeveauplankkit

- Role : Echeveaux de pommeau : cadre de resultats planifies et revus pour la famille echeveau, acteur direct du volet 147.
- D : echeveaudrillkit, cornouillelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echeveau gagne un mode differentiel avec jalons coches.

### 14638 echeveausealkit

- Role : Echeveaux de pommeau : registre canonique signe pour la famille echeveau, acteur direct du volet 147.
- D : echeveauplankkit, cornouillelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echeveau gagne un mode differentiel avec signature locale.

### 14639 echeveaugatekit

- Role : Echeveaux de pommeau : porte d acces avec erreurs explicites et reprise a la barre pour la famille echeveau, acteur direct du volet 147.
- D : echeveausealkit, cornouillelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echeveau gagne un mode differentiel avec permissions explicites.

### 14640 echeveaulogkit

- Role : Echeveaux de pommeau : journal avec rotation et lecture rejouable pour la famille echeveau, acteur direct du volet 147.
- D : echeveaugatekit, cornouillelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille echeveau gagne un mode differentiel avec retention parametree.

## Lot 1465 (Esterlus de quignon) (monolithes 14641 a 14650) —

### 14641 esterlufoldkit

- Role : Esterlus de quignon : pliage de cas identiques avec consommation pour la famille esterlu, acteur direct du volet 147.
- D : learningkit, couleuvrepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille esterlu gagne un mode differentiel avec prises finies.

### 14642 esterlumarkkit

- Role : Esterlus de quignon : marqueur et recherche rapide par empreinte pour la famille esterlu, acteur direct du volet 147.
- D : esterlufoldkit, couleuvrepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille esterlu gagne un mode differentiel avec empreintes stables.

### 14643 esterluguardkit

- Role : Esterlus de quignon : sentinelle a seuils avec reprise mesuree pour la famille esterlu, acteur direct du volet 147.
- D : esterlumarkkit, couleuvrepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille esterlu gagne un mode differentiel avec escalation encadree.

### 14644 esterluledgerkit

- Role : Esterlus de quignon : etat des evenements horodate pour la famille esterlu, acteur direct du volet 147.
- D : esterluguardkit, couleuvrepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille esterlu gagne un mode differentiel avec export nettoye.

### 14645 esterludrillkit

- Role : Esterlus de quignon : exercice complet de bout en bout avec rapport pour la famille esterlu, acteur direct du volet 147.
- D : esterluledgerkit, couleuvrepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille esterlu gagne un mode differentiel avec scenarios tournes.

### 14646 esterluplankkit

- Role : Esterlus de quignon : cadre de resultats planifies et revus pour la famille esterlu, acteur direct du volet 147.
- D : esterludrillkit, couleuvrepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille esterlu gagne un mode differentiel avec jalons coches.

### 14647 esterlusealkit

- Role : Esterlus de quignon : registre canonique signe pour la famille esterlu, acteur direct du volet 147.
- D : esterluplankkit, couleuvrepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille esterlu gagne un mode differentiel avec signature locale.

### 14648 esterlugatekit

- Role : Esterlus de quignon : porte d acces avec erreurs explicites et reprise a la barre pour la famille esterlu, acteur direct du volet 147.
- D : esterlusealkit, couleuvrepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille esterlu gagne un mode differentiel avec permissions explicites.

### 14649 esterlulogkit

- Role : Esterlus de quignon : journal avec rotation et lecture rejouable pour la famille esterlu, acteur direct du volet 147.
- D : esterlugatekit, couleuvrepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille esterlu gagne un mode differentiel avec retention parametree.

### 14650 esterlupickkit

- Role : Esterlus de quignon : echantillonneur selectif pondere pour la famille esterlu, acteur direct du volet 147.
- D : esterlulogkit, couleuvrepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille esterlu gagne un mode differentiel avec poids ajustables.

## Lot 1466 (Fauvettes de rivet) (monolithes 14651 a 14660) —

### 14651 fauvettemarkkit

- Role : Fauvettes de rivet : marqueur et recherche rapide par empreinte pour la famille fauvette, acteur direct du volet 147.
- D : learningkit, courbarilfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fauvette gagne un mode differentiel avec empreintes stables.

### 14652 fauvetteguardkit

- Role : Fauvettes de rivet : sentinelle a seuils avec reprise mesuree pour la famille fauvette, acteur direct du volet 147.
- D : fauvettemarkkit, courbarilfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fauvette gagne un mode differentiel avec escalation encadree.

### 14653 fauvetteledgerkit

- Role : Fauvettes de rivet : etat des evenements horodate pour la famille fauvette, acteur direct du volet 147.
- D : fauvetteguardkit, courbarilfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fauvette gagne un mode differentiel avec export nettoye.

### 14654 fauvettedrillkit

- Role : Fauvettes de rivet : exercice complet de bout en bout avec rapport pour la famille fauvette, acteur direct du volet 147.
- D : fauvetteledgerkit, courbarilfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille fauvette gagne un mode differentiel avec scenarios tournes.

### 14655 fauvetteplankkit

- Role : Fauvettes de rivet : cadre de resultats planifies et revus pour la famille fauvette, acteur direct du volet 147.
- D : fauvettedrillkit, courbarilfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fauvette gagne un mode differentiel avec jalons coches.

### 14656 fauvettesealkit

- Role : Fauvettes de rivet : registre canonique signe pour la famille fauvette, acteur direct du volet 147.
- D : fauvetteplankkit, courbarilfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fauvette gagne un mode differentiel avec signature locale.

### 14657 fauvettegatekit

- Role : Fauvettes de rivet : porte d acces avec erreurs explicites et reprise a la barre pour la famille fauvette, acteur direct du volet 147.
- D : fauvettesealkit, courbarilfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fauvette gagne un mode differentiel avec permissions explicites.

### 14658 fauvettelogkit

- Role : Fauvettes de rivet : journal avec rotation et lecture rejouable pour la famille fauvette, acteur direct du volet 147.
- D : fauvettegatekit, courbarilfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fauvette gagne un mode differentiel avec retention parametree.

### 14659 fauvettepickkit

- Role : Fauvettes de rivet : echantillonneur selectif pondere pour la famille fauvette, acteur direct du volet 147.
- D : fauvettelogkit, courbarilfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fauvette gagne un mode differentiel avec poids ajustables.

### 14660 fauvettefoldkit

- Role : Fauvettes de rivet : pliage de cas identiques avec consommation pour la famille fauvette, acteur direct du volet 147.
- D : fauvettepickkit, courbarilfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fauvette gagne un mode differentiel avec prises finies.

## Lot 1467 (Fenassys de sabot) (monolithes 14661 a 14670) —

### 14661 fenassyguardkit

- Role : Fenassys de sabot : sentinelle a seuils avec reprise mesuree pour la famille fenassy, acteur direct du volet 147.
- D : learningkit, crapaudinemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fenassy gagne un mode differentiel avec escalation encadree.

### 14662 fenassyledgerkit

- Role : Fenassys de sabot : etat des evenements horodate pour la famille fenassy, acteur direct du volet 147.
- D : fenassyguardkit, crapaudinemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fenassy gagne un mode differentiel avec export nettoye.

### 14663 fenassydrillkit

- Role : Fenassys de sabot : exercice complet de bout en bout avec rapport pour la famille fenassy, acteur direct du volet 147.
- D : fenassyledgerkit, crapaudinemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille fenassy gagne un mode differentiel avec scenarios tournes.

### 14664 fenassyplankkit

- Role : Fenassys de sabot : cadre de resultats planifies et revus pour la famille fenassy, acteur direct du volet 147.
- D : fenassydrillkit, crapaudinemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fenassy gagne un mode differentiel avec jalons coches.

### 14665 fenassysealkit

- Role : Fenassys de sabot : registre canonique signe pour la famille fenassy, acteur direct du volet 147.
- D : fenassyplankkit, crapaudinemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fenassy gagne un mode differentiel avec signature locale.

### 14666 fenassygatekit

- Role : Fenassys de sabot : porte d acces avec erreurs explicites et reprise a la barre pour la famille fenassy, acteur direct du volet 147.
- D : fenassysealkit, crapaudinemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fenassy gagne un mode differentiel avec permissions explicites.

### 14667 fenassylogkit

- Role : Fenassys de sabot : journal avec rotation et lecture rejouable pour la famille fenassy, acteur direct du volet 147.
- D : fenassygatekit, crapaudinemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fenassy gagne un mode differentiel avec retention parametree.

### 14668 fenassypickkit

- Role : Fenassys de sabot : echantillonneur selectif pondere pour la famille fenassy, acteur direct du volet 147.
- D : fenassylogkit, crapaudinemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fenassy gagne un mode differentiel avec poids ajustables.

### 14669 fenassyfoldkit

- Role : Fenassys de sabot : pliage de cas identiques avec consommation pour la famille fenassy, acteur direct du volet 147.
- D : fenassypickkit, crapaudinemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fenassy gagne un mode differentiel avec prises finies.

### 14670 fenassymarkkit

- Role : Fenassys de sabot : marqueur et recherche rapide par empreinte pour la famille fenassy, acteur direct du volet 147.
- D : fenassyfoldkit, crapaudinemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fenassy gagne un mode differentiel avec empreintes stables.

## Lot 1468 (Feveroles de tamis) (monolithes 14671 a 14680) —

### 14671 feveroleledgerkit

- Role : Feveroles de tamis : etat des evenements horodate pour la famille feverole, acteur direct du volet 147.
- D : learningkit, cressonnetteguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille feverole gagne un mode differentiel avec export nettoye.

### 14672 feveroledrillkit

- Role : Feveroles de tamis : exercice complet de bout en bout avec rapport pour la famille feverole, acteur direct du volet 147.
- D : feveroleledgerkit, cressonnetteguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille feverole gagne un mode differentiel avec scenarios tournes.

### 14673 feveroleplankkit

- Role : Feveroles de tamis : cadre de resultats planifies et revus pour la famille feverole, acteur direct du volet 147.
- D : feveroledrillkit, cressonnetteguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille feverole gagne un mode differentiel avec jalons coches.

### 14674 feverolesealkit

- Role : Feveroles de tamis : registre canonique signe pour la famille feverole, acteur direct du volet 147.
- D : feveroleplankkit, cressonnetteguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille feverole gagne un mode differentiel avec signature locale.

### 14675 feverolegatekit

- Role : Feveroles de tamis : porte d acces avec erreurs explicites et reprise a la barre pour la famille feverole, acteur direct du volet 147.
- D : feverolesealkit, cressonnetteguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille feverole gagne un mode differentiel avec permissions explicites.

### 14676 feverolelogkit

- Role : Feveroles de tamis : journal avec rotation et lecture rejouable pour la famille feverole, acteur direct du volet 147.
- D : feverolegatekit, cressonnetteguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille feverole gagne un mode differentiel avec retention parametree.

### 14677 feverolepickkit

- Role : Feveroles de tamis : echantillonneur selectif pondere pour la famille feverole, acteur direct du volet 147.
- D : feverolelogkit, cressonnetteguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille feverole gagne un mode differentiel avec poids ajustables.

### 14678 feverolefoldkit

- Role : Feveroles de tamis : pliage de cas identiques avec consommation pour la famille feverole, acteur direct du volet 147.
- D : feverolepickkit, cressonnetteguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille feverole gagne un mode differentiel avec prises finies.

### 14679 feverolemarkkit

- Role : Feveroles de tamis : marqueur et recherche rapide par empreinte pour la famille feverole, acteur direct du volet 147.
- D : feverolefoldkit, cressonnetteguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille feverole gagne un mode differentiel avec empreintes stables.

### 14680 feveroleguardkit

- Role : Feveroles de tamis : sentinelle a seuils avec reprise mesuree pour la famille feverole, acteur direct du volet 147.
- D : feverolemarkkit, cressonnetteguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille feverole gagne un mode differentiel avec escalation encadree.

## Lot 1469 (Frenes de tonneau) (monolithes 14681 a 14690) —

### 14681 frenedrillkit

- Role : Frenes de tonneau : exercice complet de bout en bout avec rapport pour la famille frene, acteur direct du volet 147.
- D : learningkit, crocusledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille frene gagne un mode differentiel avec scenarios tournes.

### 14682 freneplankkit

- Role : Frenes de tonneau : cadre de resultats planifies et revus pour la famille frene, acteur direct du volet 147.
- D : frenedrillkit, crocusledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille frene gagne un mode differentiel avec jalons coches.

### 14683 frenesealkit

- Role : Frenes de tonneau : registre canonique signe pour la famille frene, acteur direct du volet 147.
- D : freneplankkit, crocusledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille frene gagne un mode differentiel avec signature locale.

### 14684 frenegatekit

- Role : Frenes de tonneau : porte d acces avec erreurs explicites et reprise a la barre pour la famille frene, acteur direct du volet 147.
- D : frenesealkit, crocusledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille frene gagne un mode differentiel avec permissions explicites.

### 14685 frenelogkit

- Role : Frenes de tonneau : journal avec rotation et lecture rejouable pour la famille frene, acteur direct du volet 147.
- D : frenegatekit, crocusledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille frene gagne un mode differentiel avec retention parametree.

### 14686 frenepickkit

- Role : Frenes de tonneau : echantillonneur selectif pondere pour la famille frene, acteur direct du volet 147.
- D : frenelogkit, crocusledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille frene gagne un mode differentiel avec poids ajustables.

### 14687 frenefoldkit

- Role : Frenes de tonneau : pliage de cas identiques avec consommation pour la famille frene, acteur direct du volet 147.
- D : frenepickkit, crocusledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille frene gagne un mode differentiel avec prises finies.

### 14688 frenemarkkit

- Role : Frenes de tonneau : marqueur et recherche rapide par empreinte pour la famille frene, acteur direct du volet 147.
- D : frenefoldkit, crocusledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille frene gagne un mode differentiel avec empreintes stables.

### 14689 freneguardkit

- Role : Frenes de tonneau : sentinelle a seuils avec reprise mesuree pour la famille frene, acteur direct du volet 147.
- D : frenemarkkit, crocusledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille frene gagne un mode differentiel avec escalation encadree.

### 14690 freneledgerkit

- Role : Frenes de tonneau : etat des evenements horodate pour la famille frene, acteur direct du volet 147.
- D : freneguardkit, crocusledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille frene gagne un mode differentiel avec export nettoye.

## Lot 1470 (gouvernance bilan des 14700) (monolithes 14691 a 14700) —

### 14691 fritillaireplankkit

- Role : gouvernance bilan des 14700 : cadre de resultats planifies et revus pour la famille fritillaire, acteur direct du volet 147.
- D : learningkit, cumindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fritillaire gagne un mode differentiel avec jalons coches.

### 14692 fritillairesealkit

- Role : gouvernance bilan des 14700 : registre canonique signe pour la famille fritillaire, acteur direct du volet 147.
- D : fritillaireplankkit, cumindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fritillaire gagne un mode differentiel avec signature locale.

### 14693 fritillairegatekit

- Role : gouvernance bilan des 14700 : porte d acces avec erreurs explicites et reprise a la barre pour la famille fritillaire, acteur direct du volet 147.
- D : fritillairesealkit, cumindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fritillaire gagne un mode differentiel avec permissions explicites.

### 14694 fritillairelogkit

- Role : gouvernance bilan des 14700 : journal avec rotation et lecture rejouable pour la famille fritillaire, acteur direct du volet 147.
- D : fritillairegatekit, cumindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fritillaire gagne un mode differentiel avec retention parametree.

### 14695 fritillairepickkit

- Role : gouvernance bilan des 14700 : echantillonneur selectif pondere pour la famille fritillaire, acteur direct du volet 147.
- D : fritillairelogkit, cumindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fritillaire gagne un mode differentiel avec poids ajustables.

### 14696 fritillairefoldkit

- Role : gouvernance bilan des 14700 : pliage de cas identiques avec consommation pour la famille fritillaire, acteur direct du volet 147.
- D : fritillairepickkit, cumindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fritillaire gagne un mode differentiel avec prises finies.

### 14697 fritillairemarkkit

- Role : gouvernance bilan des 14700 : marqueur et recherche rapide par empreinte pour la famille fritillaire, acteur direct du volet 147.
- D : fritillairefoldkit, cumindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fritillaire gagne un mode differentiel avec empreintes stables.

### 14698 fritillaireguardkit

- Role : gouvernance bilan des 14700 : sentinelle a seuils avec reprise mesuree pour la famille fritillaire, acteur direct du volet 147.
- D : fritillairemarkkit, cumindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fritillaire gagne un mode differentiel avec escalation encadree.

### 14699 fritillaireledgerkit

- Role : gouvernance bilan des 14700 : etat des evenements horodate pour la famille fritillaire, acteur direct du volet 147.
- D : fritillaireguardkit, cumindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille fritillaire gagne un mode differentiel avec export nettoye.

### 14700 fritillairedrillkit

- Role : gouvernance bilan des 14700 : exercice complet de bout en bout avec rapport pour la famille fritillaire, acteur direct du volet 147.
- D : fritillaireledgerkit, cumindrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille fritillaire gagne un mode differentiel avec scenarios tournes.  
Fin du volet 147 (14601 a 14700).
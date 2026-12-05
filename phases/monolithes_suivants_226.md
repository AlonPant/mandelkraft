# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 226 (22501 a 22600)

Volet 226 : 100 monolithes numerotes de 22501 a 22600, dependances et noms verifies mecaniquement contre les volets 1 a 225 (volets 1 a 225), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 225, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 22600.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 225 issus des canvases livres, ranges de 2251 a 2260 avec rappel des volets 1 a 225 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

lecture|Lectures de veillee  
lentille|Lentilles de viseur  
lessive|Lessives de savon  
levage|Levages de grue  
levain|Levains de poolish  
liaison|Liaisons de rivet  
liane|Lianes de canopee  
liege|Lieges de bouchon  
lievre|Lievres de plaine  
ligne|Lignes de touche

## Lot 2251 (Lectures de veillee) (monolithes 22501 a 22510) —

### 22501 lecturesealkit

- Role : Lectures de veillee : registre canonique signe pour la famille lecture, acteur direct du volet 226.
- D : learningkit, lampeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lecture gagne un mode differentiel avec signature locale.

### 22502 lecturegatekit

- Role : Lectures de veillee : porte d acces avec erreurs explicites et reprise a la barre pour la famille lecture, acteur direct du volet 226.
- D : lecturesealkit, lampeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lecture gagne un mode differentiel avec permissions explicites.

### 22503 lecturelogkit

- Role : Lectures de veillee : journal avec rotation et lecture rejouable pour la famille lecture, acteur direct du volet 226.
- D : lecturegatekit, lampeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lecture gagne un mode differentiel avec retention parametree.

### 22504 lecturepickkit

- Role : Lectures de veillee : echantillonneur selectif pondere pour la famille lecture, acteur direct du volet 226.
- D : lecturelogkit, lampeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lecture gagne un mode differentiel avec poids ajustables.

### 22505 lecturefoldkit

- Role : Lectures de veillee : pliage de cas identiques avec consommation pour la famille lecture, acteur direct du volet 226.
- D : lecturepickkit, lampeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lecture gagne un mode differentiel avec prises finies.

### 22506 lecturemarkkit

- Role : Lectures de veillee : marqueur et recherche rapide par empreinte pour la famille lecture, acteur direct du volet 226.
- D : lecturefoldkit, lampeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lecture gagne un mode differentiel avec empreintes stables.

### 22507 lectureguardkit

- Role : Lectures de veillee : sentinelle a seuils avec reprise mesuree pour la famille lecture, acteur direct du volet 226.
- D : lecturemarkkit, lampeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lecture gagne un mode differentiel avec escalation encadree.

### 22508 lectureledgerkit

- Role : Lectures de veillee : etat des evenements horodate pour la famille lecture, acteur direct du volet 226.
- D : lectureguardkit, lampeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lecture gagne un mode differentiel avec export nettoye.

### 22509 lecturedrillkit

- Role : Lectures de veillee : exercice complet de bout en bout avec rapport pour la famille lecture, acteur direct du volet 226.
- D : lectureledgerkit, lampeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille lecture gagne un mode differentiel avec scenarios tournes.

### 22510 lectureplankkit

- Role : Lectures de veillee : cadre de resultats planifies et revus pour la famille lecture, acteur direct du volet 226.
- D : lecturedrillkit, lampeplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lecture gagne un mode differentiel avec jalons coches.

## Lot 2252 (Lentilles de viseur) (monolithes 22511 a 22520) —

### 22511 lentillegatekit

- Role : Lentilles de viseur : porte d acces avec erreurs explicites et reprise a la barre pour la famille lentille, acteur direct du volet 226.
- D : learningkit, lampistesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lentille gagne un mode differentiel avec permissions explicites.

### 22512 lentillelogkit

- Role : Lentilles de viseur : journal avec rotation et lecture rejouable pour la famille lentille, acteur direct du volet 226.
- D : lentillegatekit, lampistesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lentille gagne un mode differentiel avec retention parametree.

### 22513 lentillepickkit

- Role : Lentilles de viseur : echantillonneur selectif pondere pour la famille lentille, acteur direct du volet 226.
- D : lentillelogkit, lampistesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lentille gagne un mode differentiel avec poids ajustables.

### 22514 lentillefoldkit

- Role : Lentilles de viseur : pliage de cas identiques avec consommation pour la famille lentille, acteur direct du volet 226.
- D : lentillepickkit, lampistesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lentille gagne un mode differentiel avec prises finies.

### 22515 lentillemarkkit

- Role : Lentilles de viseur : marqueur et recherche rapide par empreinte pour la famille lentille, acteur direct du volet 226.
- D : lentillefoldkit, lampistesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lentille gagne un mode differentiel avec empreintes stables.

### 22516 lentilleguardkit

- Role : Lentilles de viseur : sentinelle a seuils avec reprise mesuree pour la famille lentille, acteur direct du volet 226.
- D : lentillemarkkit, lampistesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lentille gagne un mode differentiel avec escalation encadree.

### 22517 lentilleledgerkit

- Role : Lentilles de viseur : etat des evenements horodate pour la famille lentille, acteur direct du volet 226.
- D : lentilleguardkit, lampistesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lentille gagne un mode differentiel avec export nettoye.

### 22518 lentilledrillkit

- Role : Lentilles de viseur : exercice complet de bout en bout avec rapport pour la famille lentille, acteur direct du volet 226.
- D : lentilleledgerkit, lampistesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille lentille gagne un mode differentiel avec scenarios tournes.

### 22519 lentilleplankkit

- Role : Lentilles de viseur : cadre de resultats planifies et revus pour la famille lentille, acteur direct du volet 226.
- D : lentilledrillkit, lampistesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lentille gagne un mode differentiel avec jalons coches.

### 22520 lentillesealkit

- Role : Lentilles de viseur : registre canonique signe pour la famille lentille, acteur direct du volet 226.
- D : lentilleplankkit, lampistesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lentille gagne un mode differentiel avec signature locale.

## Lot 2253 (Lessives de savon) (monolithes 22521 a 22530) —

### 22521 lessivelogkit

- Role : Lessives de savon : journal avec rotation et lecture rejouable pour la famille lessive, acteur direct du volet 226.
- D : learningkit, landegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lessive gagne un mode differentiel avec retention parametree.

### 22522 lessivepickkit

- Role : Lessives de savon : echantillonneur selectif pondere pour la famille lessive, acteur direct du volet 226.
- D : lessivelogkit, landegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lessive gagne un mode differentiel avec poids ajustables.

### 22523 lessivefoldkit

- Role : Lessives de savon : pliage de cas identiques avec consommation pour la famille lessive, acteur direct du volet 226.
- D : lessivepickkit, landegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lessive gagne un mode differentiel avec prises finies.

### 22524 lessivemarkkit

- Role : Lessives de savon : marqueur et recherche rapide par empreinte pour la famille lessive, acteur direct du volet 226.
- D : lessivefoldkit, landegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lessive gagne un mode differentiel avec empreintes stables.

### 22525 lessiveguardkit

- Role : Lessives de savon : sentinelle a seuils avec reprise mesuree pour la famille lessive, acteur direct du volet 226.
- D : lessivemarkkit, landegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lessive gagne un mode differentiel avec escalation encadree.

### 22526 lessiveledgerkit

- Role : Lessives de savon : etat des evenements horodate pour la famille lessive, acteur direct du volet 226.
- D : lessiveguardkit, landegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lessive gagne un mode differentiel avec export nettoye.

### 22527 lessivedrillkit

- Role : Lessives de savon : exercice complet de bout en bout avec rapport pour la famille lessive, acteur direct du volet 226.
- D : lessiveledgerkit, landegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille lessive gagne un mode differentiel avec scenarios tournes.

### 22528 lessiveplankkit

- Role : Lessives de savon : cadre de resultats planifies et revus pour la famille lessive, acteur direct du volet 226.
- D : lessivedrillkit, landegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lessive gagne un mode differentiel avec jalons coches.

### 22529 lessivesealkit

- Role : Lessives de savon : registre canonique signe pour la famille lessive, acteur direct du volet 226.
- D : lessiveplankkit, landegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lessive gagne un mode differentiel avec signature locale.

### 22530 lessivegatekit

- Role : Lessives de savon : porte d acces avec erreurs explicites et reprise a la barre pour la famille lessive, acteur direct du volet 226.
- D : lessivesealkit, landegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lessive gagne un mode differentiel avec permissions explicites.

## Lot 2254 (Levages de grue) (monolithes 22531 a 22540) —

### 22531 levagepickkit

- Role : Levages de grue : echantillonneur selectif pondere pour la famille levage, acteur direct du volet 226.
- D : learningkit, langagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levage gagne un mode differentiel avec poids ajustables.

### 22532 levagefoldkit

- Role : Levages de grue : pliage de cas identiques avec consommation pour la famille levage, acteur direct du volet 226.
- D : levagepickkit, langagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levage gagne un mode differentiel avec prises finies.

### 22533 levagemarkkit

- Role : Levages de grue : marqueur et recherche rapide par empreinte pour la famille levage, acteur direct du volet 226.
- D : levagefoldkit, langagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levage gagne un mode differentiel avec empreintes stables.

### 22534 levageguardkit

- Role : Levages de grue : sentinelle a seuils avec reprise mesuree pour la famille levage, acteur direct du volet 226.
- D : levagemarkkit, langagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levage gagne un mode differentiel avec escalation encadree.

### 22535 levageledgerkit

- Role : Levages de grue : etat des evenements horodate pour la famille levage, acteur direct du volet 226.
- D : levageguardkit, langagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levage gagne un mode differentiel avec export nettoye.

### 22536 levagedrillkit

- Role : Levages de grue : exercice complet de bout en bout avec rapport pour la famille levage, acteur direct du volet 226.
- D : levageledgerkit, langagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille levage gagne un mode differentiel avec scenarios tournes.

### 22537 levageplankkit

- Role : Levages de grue : cadre de resultats planifies et revus pour la famille levage, acteur direct du volet 226.
- D : levagedrillkit, langagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levage gagne un mode differentiel avec jalons coches.

### 22538 levagesealkit

- Role : Levages de grue : registre canonique signe pour la famille levage, acteur direct du volet 226.
- D : levageplankkit, langagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levage gagne un mode differentiel avec signature locale.

### 22539 levagegatekit

- Role : Levages de grue : porte d acces avec erreurs explicites et reprise a la barre pour la famille levage, acteur direct du volet 226.
- D : levagesealkit, langagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levage gagne un mode differentiel avec permissions explicites.

### 22540 levagelogkit

- Role : Levages de grue : journal avec rotation et lecture rejouable pour la famille levage, acteur direct du volet 226.
- D : levagegatekit, langagelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levage gagne un mode differentiel avec retention parametree.

## Lot 2255 (Levains de poolish) (monolithes 22541 a 22550) —

### 22541 levainfoldkit

- Role : Levains de poolish : pliage de cas identiques avec consommation pour la famille levain, acteur direct du volet 226.
- D : learningkit, lansquenetpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levain gagne un mode differentiel avec prises finies.

### 22542 levainmarkkit

- Role : Levains de poolish : marqueur et recherche rapide par empreinte pour la famille levain, acteur direct du volet 226.
- D : levainfoldkit, lansquenetpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levain gagne un mode differentiel avec empreintes stables.

### 22543 levainguardkit

- Role : Levains de poolish : sentinelle a seuils avec reprise mesuree pour la famille levain, acteur direct du volet 226.
- D : levainmarkkit, lansquenetpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levain gagne un mode differentiel avec escalation encadree.

### 22544 levainledgerkit

- Role : Levains de poolish : etat des evenements horodate pour la famille levain, acteur direct du volet 226.
- D : levainguardkit, lansquenetpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levain gagne un mode differentiel avec export nettoye.

### 22545 levaindrillkit

- Role : Levains de poolish : exercice complet de bout en bout avec rapport pour la famille levain, acteur direct du volet 226.
- D : levainledgerkit, lansquenetpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille levain gagne un mode differentiel avec scenarios tournes.

### 22546 levainplankkit

- Role : Levains de poolish : cadre de resultats planifies et revus pour la famille levain, acteur direct du volet 226.
- D : levaindrillkit, lansquenetpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levain gagne un mode differentiel avec jalons coches.

### 22547 levainsealkit

- Role : Levains de poolish : registre canonique signe pour la famille levain, acteur direct du volet 226.
- D : levainplankkit, lansquenetpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levain gagne un mode differentiel avec signature locale.

### 22548 levaingatekit

- Role : Levains de poolish : porte d acces avec erreurs explicites et reprise a la barre pour la famille levain, acteur direct du volet 226.
- D : levainsealkit, lansquenetpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levain gagne un mode differentiel avec permissions explicites.

### 22549 levainlogkit

- Role : Levains de poolish : journal avec rotation et lecture rejouable pour la famille levain, acteur direct du volet 226.
- D : levaingatekit, lansquenetpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levain gagne un mode differentiel avec retention parametree.

### 22550 levainpickkit

- Role : Levains de poolish : echantillonneur selectif pondere pour la famille levain, acteur direct du volet 226.
- D : levainlogkit, lansquenetpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille levain gagne un mode differentiel avec poids ajustables.

## Lot 2256 (Liaisons de rivet) (monolithes 22551 a 22560) —

### 22551 liaisonmarkkit

- Role : Liaisons de rivet : marqueur et recherche rapide par empreinte pour la famille liaison, acteur direct du volet 226.
- D : learningkit, lapinfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liaison gagne un mode differentiel avec empreintes stables.

### 22552 liaisonguardkit

- Role : Liaisons de rivet : sentinelle a seuils avec reprise mesuree pour la famille liaison, acteur direct du volet 226.
- D : liaisonmarkkit, lapinfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liaison gagne un mode differentiel avec escalation encadree.

### 22553 liaisonledgerkit

- Role : Liaisons de rivet : etat des evenements horodate pour la famille liaison, acteur direct du volet 226.
- D : liaisonguardkit, lapinfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liaison gagne un mode differentiel avec export nettoye.

### 22554 liaisondrillkit

- Role : Liaisons de rivet : exercice complet de bout en bout avec rapport pour la famille liaison, acteur direct du volet 226.
- D : liaisonledgerkit, lapinfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille liaison gagne un mode differentiel avec scenarios tournes.

### 22555 liaisonplankkit

- Role : Liaisons de rivet : cadre de resultats planifies et revus pour la famille liaison, acteur direct du volet 226.
- D : liaisondrillkit, lapinfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liaison gagne un mode differentiel avec jalons coches.

### 22556 liaisonsealkit

- Role : Liaisons de rivet : registre canonique signe pour la famille liaison, acteur direct du volet 226.
- D : liaisonplankkit, lapinfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liaison gagne un mode differentiel avec signature locale.

### 22557 liaisongatekit

- Role : Liaisons de rivet : porte d acces avec erreurs explicites et reprise a la barre pour la famille liaison, acteur direct du volet 226.
- D : liaisonsealkit, lapinfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liaison gagne un mode differentiel avec permissions explicites.

### 22558 liaisonlogkit

- Role : Liaisons de rivet : journal avec rotation et lecture rejouable pour la famille liaison, acteur direct du volet 226.
- D : liaisongatekit, lapinfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liaison gagne un mode differentiel avec retention parametree.

### 22559 liaisonpickkit

- Role : Liaisons de rivet : echantillonneur selectif pondere pour la famille liaison, acteur direct du volet 226.
- D : liaisonlogkit, lapinfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liaison gagne un mode differentiel avec poids ajustables.

### 22560 liaisonfoldkit

- Role : Liaisons de rivet : pliage de cas identiques avec consommation pour la famille liaison, acteur direct du volet 226.
- D : liaisonpickkit, lapinfoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liaison gagne un mode differentiel avec prises finies.

## Lot 2257 (Lianes de canopee) (monolithes 22561 a 22570) —

### 22561 lianeguardkit

- Role : Lianes de canopee : sentinelle a seuils avec reprise mesuree pour la famille liane, acteur direct du volet 226.
- D : learningkit, lardonmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liane gagne un mode differentiel avec escalation encadree.

### 22562 lianeledgerkit

- Role : Lianes de canopee : etat des evenements horodate pour la famille liane, acteur direct du volet 226.
- D : lianeguardkit, lardonmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liane gagne un mode differentiel avec export nettoye.

### 22563 lianedrillkit

- Role : Lianes de canopee : exercice complet de bout en bout avec rapport pour la famille liane, acteur direct du volet 226.
- D : lianeledgerkit, lardonmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille liane gagne un mode differentiel avec scenarios tournes.

### 22564 lianeplankkit

- Role : Lianes de canopee : cadre de resultats planifies et revus pour la famille liane, acteur direct du volet 226.
- D : lianedrillkit, lardonmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liane gagne un mode differentiel avec jalons coches.

### 22565 lianesealkit

- Role : Lianes de canopee : registre canonique signe pour la famille liane, acteur direct du volet 226.
- D : lianeplankkit, lardonmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liane gagne un mode differentiel avec signature locale.

### 22566 lianegatekit

- Role : Lianes de canopee : porte d acces avec erreurs explicites et reprise a la barre pour la famille liane, acteur direct du volet 226.
- D : lianesealkit, lardonmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liane gagne un mode differentiel avec permissions explicites.

### 22567 lianelogkit

- Role : Lianes de canopee : journal avec rotation et lecture rejouable pour la famille liane, acteur direct du volet 226.
- D : lianegatekit, lardonmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liane gagne un mode differentiel avec retention parametree.

### 22568 lianepickkit

- Role : Lianes de canopee : echantillonneur selectif pondere pour la famille liane, acteur direct du volet 226.
- D : lianelogkit, lardonmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liane gagne un mode differentiel avec poids ajustables.

### 22569 lianefoldkit

- Role : Lianes de canopee : pliage de cas identiques avec consommation pour la famille liane, acteur direct du volet 226.
- D : lianepickkit, lardonmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liane gagne un mode differentiel avec prises finies.

### 22570 lianemarkkit

- Role : Lianes de canopee : marqueur et recherche rapide par empreinte pour la famille liane, acteur direct du volet 226.
- D : lianefoldkit, lardonmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liane gagne un mode differentiel avec empreintes stables.

## Lot 2258 (Lieges de bouchon) (monolithes 22571 a 22580) —

### 22571 liegeledgerkit

- Role : Lieges de bouchon : etat des evenements horodate pour la famille liege, acteur direct du volet 226.
- D : learningkit, laverieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liege gagne un mode differentiel avec export nettoye.

### 22572 liegedrillkit

- Role : Lieges de bouchon : exercice complet de bout en bout avec rapport pour la famille liege, acteur direct du volet 226.
- D : liegeledgerkit, laverieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille liege gagne un mode differentiel avec scenarios tournes.

### 22573 liegeplankkit

- Role : Lieges de bouchon : cadre de resultats planifies et revus pour la famille liege, acteur direct du volet 226.
- D : liegedrillkit, laverieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liege gagne un mode differentiel avec jalons coches.

### 22574 liegesealkit

- Role : Lieges de bouchon : registre canonique signe pour la famille liege, acteur direct du volet 226.
- D : liegeplankkit, laverieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liege gagne un mode differentiel avec signature locale.

### 22575 liegegatekit

- Role : Lieges de bouchon : porte d acces avec erreurs explicites et reprise a la barre pour la famille liege, acteur direct du volet 226.
- D : liegesealkit, laverieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liege gagne un mode differentiel avec permissions explicites.

### 22576 liegelogkit

- Role : Lieges de bouchon : journal avec rotation et lecture rejouable pour la famille liege, acteur direct du volet 226.
- D : liegegatekit, laverieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liege gagne un mode differentiel avec retention parametree.

### 22577 liegepickkit

- Role : Lieges de bouchon : echantillonneur selectif pondere pour la famille liege, acteur direct du volet 226.
- D : liegelogkit, laverieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liege gagne un mode differentiel avec poids ajustables.

### 22578 liegefoldkit

- Role : Lieges de bouchon : pliage de cas identiques avec consommation pour la famille liege, acteur direct du volet 226.
- D : liegepickkit, laverieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liege gagne un mode differentiel avec prises finies.

### 22579 liegemarkkit

- Role : Lieges de bouchon : marqueur et recherche rapide par empreinte pour la famille liege, acteur direct du volet 226.
- D : liegefoldkit, laverieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liege gagne un mode differentiel avec empreintes stables.

### 22580 liegeguardkit

- Role : Lieges de bouchon : sentinelle a seuils avec reprise mesuree pour la famille liege, acteur direct du volet 226.
- D : liegemarkkit, laverieguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille liege gagne un mode differentiel avec escalation encadree.

## Lot 2259 (Lievres de plaine) (monolithes 22581 a 22590) —

### 22581 lievredrillkit

- Role : Lievres de plaine : exercice complet de bout en bout avec rapport pour la famille lievre, acteur direct du volet 226.
- D : learningkit, lavisledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille lievre gagne un mode differentiel avec scenarios tournes.

### 22582 lievreplankkit

- Role : Lievres de plaine : cadre de resultats planifies et revus pour la famille lievre, acteur direct du volet 226.
- D : lievredrillkit, lavisledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lievre gagne un mode differentiel avec jalons coches.

### 22583 lievresealkit

- Role : Lievres de plaine : registre canonique signe pour la famille lievre, acteur direct du volet 226.
- D : lievreplankkit, lavisledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lievre gagne un mode differentiel avec signature locale.

### 22584 lievregatekit

- Role : Lievres de plaine : porte d acces avec erreurs explicites et reprise a la barre pour la famille lievre, acteur direct du volet 226.
- D : lievresealkit, lavisledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lievre gagne un mode differentiel avec permissions explicites.

### 22585 lievrelogkit

- Role : Lievres de plaine : journal avec rotation et lecture rejouable pour la famille lievre, acteur direct du volet 226.
- D : lievregatekit, lavisledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lievre gagne un mode differentiel avec retention parametree.

### 22586 lievrepickkit

- Role : Lievres de plaine : echantillonneur selectif pondere pour la famille lievre, acteur direct du volet 226.
- D : lievrelogkit, lavisledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lievre gagne un mode differentiel avec poids ajustables.

### 22587 lievrefoldkit

- Role : Lievres de plaine : pliage de cas identiques avec consommation pour la famille lievre, acteur direct du volet 226.
- D : lievrepickkit, lavisledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lievre gagne un mode differentiel avec prises finies.

### 22588 lievremarkkit

- Role : Lievres de plaine : marqueur et recherche rapide par empreinte pour la famille lievre, acteur direct du volet 226.
- D : lievrefoldkit, lavisledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lievre gagne un mode differentiel avec empreintes stables.

### 22589 lievreguardkit

- Role : Lievres de plaine : sentinelle a seuils avec reprise mesuree pour la famille lievre, acteur direct du volet 226.
- D : lievremarkkit, lavisledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lievre gagne un mode differentiel avec escalation encadree.

### 22590 lievreledgerkit

- Role : Lievres de plaine : etat des evenements horodate pour la famille lievre, acteur direct du volet 226.
- D : lievreguardkit, lavisledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille lievre gagne un mode differentiel avec export nettoye.

## Lot 2260 (Lignes de touche) (monolithes 22591 a 22600) —

### 22591 ligneplankkit

- Role : Lignes de touche : cadre de resultats planifies et revus pour la famille ligne, acteur direct du volet 226.
- D : learningkit, lavoirdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ligne gagne un mode differentiel avec jalons coches.

### 22592 lignesealkit

- Role : Lignes de touche : registre canonique signe pour la famille ligne, acteur direct du volet 226.
- D : ligneplankkit, lavoirdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ligne gagne un mode differentiel avec signature locale.

### 22593 lignegatekit

- Role : Lignes de touche : porte d acces avec erreurs explicites et reprise a la barre pour la famille ligne, acteur direct du volet 226.
- D : lignesealkit, lavoirdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ligne gagne un mode differentiel avec permissions explicites.

### 22594 lignelogkit

- Role : Lignes de touche : journal avec rotation et lecture rejouable pour la famille ligne, acteur direct du volet 226.
- D : lignegatekit, lavoirdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ligne gagne un mode differentiel avec retention parametree.

### 22595 lignepickkit

- Role : Lignes de touche : echantillonneur selectif pondere pour la famille ligne, acteur direct du volet 226.
- D : lignelogkit, lavoirdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ligne gagne un mode differentiel avec poids ajustables.

### 22596 lignefoldkit

- Role : Lignes de touche : pliage de cas identiques avec consommation pour la famille ligne, acteur direct du volet 226.
- D : lignepickkit, lavoirdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ligne gagne un mode differentiel avec prises finies.

### 22597 lignemarkkit

- Role : Lignes de touche : marqueur et recherche rapide par empreinte pour la famille ligne, acteur direct du volet 226.
- D : lignefoldkit, lavoirdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ligne gagne un mode differentiel avec empreintes stables.

### 22598 ligneguardkit

- Role : Lignes de touche : sentinelle a seuils avec reprise mesuree pour la famille ligne, acteur direct du volet 226.
- D : lignemarkkit, lavoirdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ligne gagne un mode differentiel avec escalation encadree.

### 22599 ligneledgerkit

- Role : Lignes de touche : etat des evenements horodate pour la famille ligne, acteur direct du volet 226.
- D : ligneguardkit, lavoirdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ligne gagne un mode differentiel avec export nettoye.

### 22600 lignedrillkit

- Role : Lignes de touche : exercice complet de bout en bout avec rapport pour la famille ligne, acteur direct du volet 226.
- D : ligneledgerkit, lavoirdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille ligne gagne un mode differentiel avec scenarios tournes.  
Fin du volet 226 (22501 a 22600).
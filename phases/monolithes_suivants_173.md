# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 173 (17201 a 17300)

Volet 173 : 100 monolithes numerotes de 17201 a 17300, dependances et noms verifies mecaniquement contre les volets 1 a 172 (volets 1 a 172), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 172, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 17300.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 172 issus des canvases livres, ranges de 1721 a 1730 avec rappel des volets 1 a 172 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

ardoise|Ardoises de facturation  
argile|Argiles de modelage  
armature|Armatures de report  
aubade|Aubades de veillee  
auget|Augets de dosage  
avoine|Avoines de nourrissage  
balustrade|Balustrades de garde  
barbiche|Barbiches de tri  
barrage|Barrages de retenue  
barrique|Barriques de conservation

## Lot 1721 (Ardoises de facturation) (monolithes 17201 a 17210) —

### 17201 ardoisesealkit

- Role : Ardoises de facturation : registre canonique signe pour la famille ardoise, acteur direct du volet 173.
- D : learningkit, agrapheplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ardoise gagne un mode differentiel avec signature locale.

### 17202 ardoisegatekit

- Role : Ardoises de facturation : porte d acces avec erreurs explicites et reprise a la barre pour la famille ardoise, acteur direct du volet 173.
- D : ardoisesealkit, agrapheplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ardoise gagne un mode differentiel avec permissions explicites.

### 17203 ardoiselogkit

- Role : Ardoises de facturation : journal avec rotation et lecture rejouable pour la famille ardoise, acteur direct du volet 173.
- D : ardoisegatekit, agrapheplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ardoise gagne un mode differentiel avec retention parametree.

### 17204 ardoisepickkit

- Role : Ardoises de facturation : echantillonneur selectif pondere pour la famille ardoise, acteur direct du volet 173.
- D : ardoiselogkit, agrapheplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ardoise gagne un mode differentiel avec poids ajustables.

### 17205 ardoisefoldkit

- Role : Ardoises de facturation : pliage de cas identiques avec consommation pour la famille ardoise, acteur direct du volet 173.
- D : ardoisepickkit, agrapheplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ardoise gagne un mode differentiel avec prises finies.

### 17206 ardoisemarkkit

- Role : Ardoises de facturation : marqueur et recherche rapide par empreinte pour la famille ardoise, acteur direct du volet 173.
- D : ardoisefoldkit, agrapheplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ardoise gagne un mode differentiel avec empreintes stables.

### 17207 ardoiseguardkit

- Role : Ardoises de facturation : sentinelle a seuils avec reprise mesuree pour la famille ardoise, acteur direct du volet 173.
- D : ardoisemarkkit, agrapheplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ardoise gagne un mode differentiel avec escalation encadree.

### 17208 ardoiseledgerkit

- Role : Ardoises de facturation : etat des evenements horodate pour la famille ardoise, acteur direct du volet 173.
- D : ardoiseguardkit, agrapheplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ardoise gagne un mode differentiel avec export nettoye.

### 17209 ardoisedrillkit

- Role : Ardoises de facturation : exercice complet de bout en bout avec rapport pour la famille ardoise, acteur direct du volet 173.
- D : ardoiseledgerkit, agrapheplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille ardoise gagne un mode differentiel avec scenarios tournes.

### 17210 ardoiseplankkit

- Role : Ardoises de facturation : cadre de resultats planifies et revus pour la famille ardoise, acteur direct du volet 173.
- D : ardoisedrillkit, agrapheplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille ardoise gagne un mode differentiel avec jalons coches.

## Lot 1722 (Argiles de modelage) (monolithes 17211 a 17220) —

### 17211 argilegatekit

- Role : Argiles de modelage : porte d acces avec erreurs explicites et reprise a la barre pour la famille argile, acteur direct du volet 173.
- D : learningkit, almanachsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille argile gagne un mode differentiel avec permissions explicites.

### 17212 argilelogkit

- Role : Argiles de modelage : journal avec rotation et lecture rejouable pour la famille argile, acteur direct du volet 173.
- D : argilegatekit, almanachsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille argile gagne un mode differentiel avec retention parametree.

### 17213 argilepickkit

- Role : Argiles de modelage : echantillonneur selectif pondere pour la famille argile, acteur direct du volet 173.
- D : argilelogkit, almanachsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille argile gagne un mode differentiel avec poids ajustables.

### 17214 argilefoldkit

- Role : Argiles de modelage : pliage de cas identiques avec consommation pour la famille argile, acteur direct du volet 173.
- D : argilepickkit, almanachsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille argile gagne un mode differentiel avec prises finies.

### 17215 argilemarkkit

- Role : Argiles de modelage : marqueur et recherche rapide par empreinte pour la famille argile, acteur direct du volet 173.
- D : argilefoldkit, almanachsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille argile gagne un mode differentiel avec empreintes stables.

### 17216 argileguardkit

- Role : Argiles de modelage : sentinelle a seuils avec reprise mesuree pour la famille argile, acteur direct du volet 173.
- D : argilemarkkit, almanachsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille argile gagne un mode differentiel avec escalation encadree.

### 17217 argileledgerkit

- Role : Argiles de modelage : etat des evenements horodate pour la famille argile, acteur direct du volet 173.
- D : argileguardkit, almanachsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille argile gagne un mode differentiel avec export nettoye.

### 17218 argiledrillkit

- Role : Argiles de modelage : exercice complet de bout en bout avec rapport pour la famille argile, acteur direct du volet 173.
- D : argileledgerkit, almanachsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille argile gagne un mode differentiel avec scenarios tournes.

### 17219 argileplankkit

- Role : Argiles de modelage : cadre de resultats planifies et revus pour la famille argile, acteur direct du volet 173.
- D : argiledrillkit, almanachsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille argile gagne un mode differentiel avec jalons coches.

### 17220 argilesealkit

- Role : Argiles de modelage : registre canonique signe pour la famille argile, acteur direct du volet 173.
- D : argileplankkit, almanachsealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille argile gagne un mode differentiel avec signature locale.

## Lot 1723 (Armatures de report) (monolithes 17221 a 17230) —

### 17221 armaturelogkit

- Role : Armatures de report : journal avec rotation et lecture rejouable pour la famille armature, acteur direct du volet 173.
- D : learningkit, alouettegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille armature gagne un mode differentiel avec retention parametree.

### 17222 armaturepickkit

- Role : Armatures de report : echantillonneur selectif pondere pour la famille armature, acteur direct du volet 173.
- D : armaturelogkit, alouettegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille armature gagne un mode differentiel avec poids ajustables.

### 17223 armaturefoldkit

- Role : Armatures de report : pliage de cas identiques avec consommation pour la famille armature, acteur direct du volet 173.
- D : armaturepickkit, alouettegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille armature gagne un mode differentiel avec prises finies.

### 17224 armaturemarkkit

- Role : Armatures de report : marqueur et recherche rapide par empreinte pour la famille armature, acteur direct du volet 173.
- D : armaturefoldkit, alouettegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille armature gagne un mode differentiel avec empreintes stables.

### 17225 armatureguardkit

- Role : Armatures de report : sentinelle a seuils avec reprise mesuree pour la famille armature, acteur direct du volet 173.
- D : armaturemarkkit, alouettegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille armature gagne un mode differentiel avec escalation encadree.

### 17226 armatureledgerkit

- Role : Armatures de report : etat des evenements horodate pour la famille armature, acteur direct du volet 173.
- D : armatureguardkit, alouettegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille armature gagne un mode differentiel avec export nettoye.

### 17227 armaturedrillkit

- Role : Armatures de report : exercice complet de bout en bout avec rapport pour la famille armature, acteur direct du volet 173.
- D : armatureledgerkit, alouettegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille armature gagne un mode differentiel avec scenarios tournes.

### 17228 armatureplankkit

- Role : Armatures de report : cadre de resultats planifies et revus pour la famille armature, acteur direct du volet 173.
- D : armaturedrillkit, alouettegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille armature gagne un mode differentiel avec jalons coches.

### 17229 armaturesealkit

- Role : Armatures de report : registre canonique signe pour la famille armature, acteur direct du volet 173.
- D : armatureplankkit, alouettegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille armature gagne un mode differentiel avec signature locale.

### 17230 armaturegatekit

- Role : Armatures de report : porte d acces avec erreurs explicites et reprise a la barre pour la famille armature, acteur direct du volet 173.
- D : armaturesealkit, alouettegatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille armature gagne un mode differentiel avec permissions explicites.

## Lot 1724 (Aubades de veillee) (monolithes 17231 a 17240) —

### 17231 aubadepickkit

- Role : Aubades de veillee : echantillonneur selectif pondere pour la famille aubade, acteur direct du volet 173.
- D : learningkit, amaryllislogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aubade gagne un mode differentiel avec poids ajustables.

### 17232 aubadefoldkit

- Role : Aubades de veillee : pliage de cas identiques avec consommation pour la famille aubade, acteur direct du volet 173.
- D : aubadepickkit, amaryllislogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aubade gagne un mode differentiel avec prises finies.

### 17233 aubademarkkit

- Role : Aubades de veillee : marqueur et recherche rapide par empreinte pour la famille aubade, acteur direct du volet 173.
- D : aubadefoldkit, amaryllislogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aubade gagne un mode differentiel avec empreintes stables.

### 17234 aubadeguardkit

- Role : Aubades de veillee : sentinelle a seuils avec reprise mesuree pour la famille aubade, acteur direct du volet 173.
- D : aubademarkkit, amaryllislogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aubade gagne un mode differentiel avec escalation encadree.

### 17235 aubadeledgerkit

- Role : Aubades de veillee : etat des evenements horodate pour la famille aubade, acteur direct du volet 173.
- D : aubadeguardkit, amaryllislogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aubade gagne un mode differentiel avec export nettoye.

### 17236 aubadedrillkit

- Role : Aubades de veillee : exercice complet de bout en bout avec rapport pour la famille aubade, acteur direct du volet 173.
- D : aubadeledgerkit, amaryllislogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille aubade gagne un mode differentiel avec scenarios tournes.

### 17237 aubadeplankkit

- Role : Aubades de veillee : cadre de resultats planifies et revus pour la famille aubade, acteur direct du volet 173.
- D : aubadedrillkit, amaryllislogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aubade gagne un mode differentiel avec jalons coches.

### 17238 aubadesealkit

- Role : Aubades de veillee : registre canonique signe pour la famille aubade, acteur direct du volet 173.
- D : aubadeplankkit, amaryllislogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aubade gagne un mode differentiel avec signature locale.

### 17239 aubadegatekit

- Role : Aubades de veillee : porte d acces avec erreurs explicites et reprise a la barre pour la famille aubade, acteur direct du volet 173.
- D : aubadesealkit, amaryllislogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aubade gagne un mode differentiel avec permissions explicites.

### 17240 aubadelogkit

- Role : Aubades de veillee : journal avec rotation et lecture rejouable pour la famille aubade, acteur direct du volet 173.
- D : aubadegatekit, amaryllislogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille aubade gagne un mode differentiel avec retention parametree.

## Lot 1725 (Augets de dosage) (monolithes 17241 a 17250) —

### 17241 augetfoldkit

- Role : Augets de dosage : pliage de cas identiques avec consommation pour la famille auget, acteur direct du volet 173.
- D : learningkit, ammoniacpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille auget gagne un mode differentiel avec prises finies.

### 17242 augetmarkkit

- Role : Augets de dosage : marqueur et recherche rapide par empreinte pour la famille auget, acteur direct du volet 173.
- D : augetfoldkit, ammoniacpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille auget gagne un mode differentiel avec empreintes stables.

### 17243 augetguardkit

- Role : Augets de dosage : sentinelle a seuils avec reprise mesuree pour la famille auget, acteur direct du volet 173.
- D : augetmarkkit, ammoniacpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille auget gagne un mode differentiel avec escalation encadree.

### 17244 augetledgerkit

- Role : Augets de dosage : etat des evenements horodate pour la famille auget, acteur direct du volet 173.
- D : augetguardkit, ammoniacpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille auget gagne un mode differentiel avec export nettoye.

### 17245 augetdrillkit

- Role : Augets de dosage : exercice complet de bout en bout avec rapport pour la famille auget, acteur direct du volet 173.
- D : augetledgerkit, ammoniacpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille auget gagne un mode differentiel avec scenarios tournes.

### 17246 augetplankkit

- Role : Augets de dosage : cadre de resultats planifies et revus pour la famille auget, acteur direct du volet 173.
- D : augetdrillkit, ammoniacpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille auget gagne un mode differentiel avec jalons coches.

### 17247 augetsealkit

- Role : Augets de dosage : registre canonique signe pour la famille auget, acteur direct du volet 173.
- D : augetplankkit, ammoniacpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille auget gagne un mode differentiel avec signature locale.

### 17248 augetgatekit

- Role : Augets de dosage : porte d acces avec erreurs explicites et reprise a la barre pour la famille auget, acteur direct du volet 173.
- D : augetsealkit, ammoniacpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille auget gagne un mode differentiel avec permissions explicites.

### 17249 augetlogkit

- Role : Augets de dosage : journal avec rotation et lecture rejouable pour la famille auget, acteur direct du volet 173.
- D : augetgatekit, ammoniacpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille auget gagne un mode differentiel avec retention parametree.

### 17250 augetpickkit

- Role : Augets de dosage : echantillonneur selectif pondere pour la famille auget, acteur direct du volet 173.
- D : augetlogkit, ammoniacpickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille auget gagne un mode differentiel avec poids ajustables.

## Lot 1726 (Avoines de nourrissage) (monolithes 17251 a 17260) —

### 17251 avoinemarkkit

- Role : Avoines de nourrissage : marqueur et recherche rapide par empreinte pour la famille avoine, acteur direct du volet 173.
- D : learningkit, amphibolefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille avoine gagne un mode differentiel avec empreintes stables.

### 17252 avoineguardkit

- Role : Avoines de nourrissage : sentinelle a seuils avec reprise mesuree pour la famille avoine, acteur direct du volet 173.
- D : avoinemarkkit, amphibolefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille avoine gagne un mode differentiel avec escalation encadree.

### 17253 avoineledgerkit

- Role : Avoines de nourrissage : etat des evenements horodate pour la famille avoine, acteur direct du volet 173.
- D : avoineguardkit, amphibolefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille avoine gagne un mode differentiel avec export nettoye.

### 17254 avoinedrillkit

- Role : Avoines de nourrissage : exercice complet de bout en bout avec rapport pour la famille avoine, acteur direct du volet 173.
- D : avoineledgerkit, amphibolefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille avoine gagne un mode differentiel avec scenarios tournes.

### 17255 avoineplankkit

- Role : Avoines de nourrissage : cadre de resultats planifies et revus pour la famille avoine, acteur direct du volet 173.
- D : avoinedrillkit, amphibolefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille avoine gagne un mode differentiel avec jalons coches.

### 17256 avoinesealkit

- Role : Avoines de nourrissage : registre canonique signe pour la famille avoine, acteur direct du volet 173.
- D : avoineplankkit, amphibolefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille avoine gagne un mode differentiel avec signature locale.

### 17257 avoinegatekit

- Role : Avoines de nourrissage : porte d acces avec erreurs explicites et reprise a la barre pour la famille avoine, acteur direct du volet 173.
- D : avoinesealkit, amphibolefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille avoine gagne un mode differentiel avec permissions explicites.

### 17258 avoinelogkit

- Role : Avoines de nourrissage : journal avec rotation et lecture rejouable pour la famille avoine, acteur direct du volet 173.
- D : avoinegatekit, amphibolefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille avoine gagne un mode differentiel avec retention parametree.

### 17259 avoinepickkit

- Role : Avoines de nourrissage : echantillonneur selectif pondere pour la famille avoine, acteur direct du volet 173.
- D : avoinelogkit, amphibolefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille avoine gagne un mode differentiel avec poids ajustables.

### 17260 avoinefoldkit

- Role : Avoines de nourrissage : pliage de cas identiques avec consommation pour la famille avoine, acteur direct du volet 173.
- D : avoinepickkit, amphibolefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille avoine gagne un mode differentiel avec prises finies.

## Lot 1727 (Balustrades de garde) (monolithes 17261 a 17270) —

### 17261 balustradeguardkit

- Role : Balustrades de garde : sentinelle a seuils avec reprise mesuree pour la famille balustrade, acteur direct du volet 173.
- D : learningkit, andainmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille balustrade gagne un mode differentiel avec escalation encadree.

### 17262 balustradeledgerkit

- Role : Balustrades de garde : etat des evenements horodate pour la famille balustrade, acteur direct du volet 173.
- D : balustradeguardkit, andainmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille balustrade gagne un mode differentiel avec export nettoye.

### 17263 balustradedrillkit

- Role : Balustrades de garde : exercice complet de bout en bout avec rapport pour la famille balustrade, acteur direct du volet 173.
- D : balustradeledgerkit, andainmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille balustrade gagne un mode differentiel avec scenarios tournes.

### 17264 balustradeplankkit

- Role : Balustrades de garde : cadre de resultats planifies et revus pour la famille balustrade, acteur direct du volet 173.
- D : balustradedrillkit, andainmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille balustrade gagne un mode differentiel avec jalons coches.

### 17265 balustradesealkit

- Role : Balustrades de garde : registre canonique signe pour la famille balustrade, acteur direct du volet 173.
- D : balustradeplankkit, andainmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille balustrade gagne un mode differentiel avec signature locale.

### 17266 balustradegatekit

- Role : Balustrades de garde : porte d acces avec erreurs explicites et reprise a la barre pour la famille balustrade, acteur direct du volet 173.
- D : balustradesealkit, andainmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille balustrade gagne un mode differentiel avec permissions explicites.

### 17267 balustradelogkit

- Role : Balustrades de garde : journal avec rotation et lecture rejouable pour la famille balustrade, acteur direct du volet 173.
- D : balustradegatekit, andainmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille balustrade gagne un mode differentiel avec retention parametree.

### 17268 balustradepickkit

- Role : Balustrades de garde : echantillonneur selectif pondere pour la famille balustrade, acteur direct du volet 173.
- D : balustradelogkit, andainmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille balustrade gagne un mode differentiel avec poids ajustables.

### 17269 balustradefoldkit

- Role : Balustrades de garde : pliage de cas identiques avec consommation pour la famille balustrade, acteur direct du volet 173.
- D : balustradepickkit, andainmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille balustrade gagne un mode differentiel avec prises finies.

### 17270 balustrademarkkit

- Role : Balustrades de garde : marqueur et recherche rapide par empreinte pour la famille balustrade, acteur direct du volet 173.
- D : balustradefoldkit, andainmarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille balustrade gagne un mode differentiel avec empreintes stables.

## Lot 1728 (Barbiches de tri) (monolithes 17271 a 17280) —

### 17271 barbicheledgerkit

- Role : Barbiches de tri : etat des evenements horodate pour la famille barbiche, acteur direct du volet 173.
- D : learningkit, antenneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barbiche gagne un mode differentiel avec export nettoye.

### 17272 barbichedrillkit

- Role : Barbiches de tri : exercice complet de bout en bout avec rapport pour la famille barbiche, acteur direct du volet 173.
- D : barbicheledgerkit, antenneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille barbiche gagne un mode differentiel avec scenarios tournes.

### 17273 barbicheplankkit

- Role : Barbiches de tri : cadre de resultats planifies et revus pour la famille barbiche, acteur direct du volet 173.
- D : barbichedrillkit, antenneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barbiche gagne un mode differentiel avec jalons coches.

### 17274 barbichesealkit

- Role : Barbiches de tri : registre canonique signe pour la famille barbiche, acteur direct du volet 173.
- D : barbicheplankkit, antenneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barbiche gagne un mode differentiel avec signature locale.

### 17275 barbichegatekit

- Role : Barbiches de tri : porte d acces avec erreurs explicites et reprise a la barre pour la famille barbiche, acteur direct du volet 173.
- D : barbichesealkit, antenneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barbiche gagne un mode differentiel avec permissions explicites.

### 17276 barbichelogkit

- Role : Barbiches de tri : journal avec rotation et lecture rejouable pour la famille barbiche, acteur direct du volet 173.
- D : barbichegatekit, antenneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barbiche gagne un mode differentiel avec retention parametree.

### 17277 barbichepickkit

- Role : Barbiches de tri : echantillonneur selectif pondere pour la famille barbiche, acteur direct du volet 173.
- D : barbichelogkit, antenneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barbiche gagne un mode differentiel avec poids ajustables.

### 17278 barbichefoldkit

- Role : Barbiches de tri : pliage de cas identiques avec consommation pour la famille barbiche, acteur direct du volet 173.
- D : barbichepickkit, antenneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barbiche gagne un mode differentiel avec prises finies.

### 17279 barbichemarkkit

- Role : Barbiches de tri : marqueur et recherche rapide par empreinte pour la famille barbiche, acteur direct du volet 173.
- D : barbichefoldkit, antenneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barbiche gagne un mode differentiel avec empreintes stables.

### 17280 barbicheguardkit

- Role : Barbiches de tri : sentinelle a seuils avec reprise mesuree pour la famille barbiche, acteur direct du volet 173.
- D : barbichemarkkit, antenneguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barbiche gagne un mode differentiel avec escalation encadree.

## Lot 1729 (Barrages de retenue) (monolithes 17281 a 17290) —

### 17281 barragedrillkit

- Role : Barrages de retenue : exercice complet de bout en bout avec rapport pour la famille barrage, acteur direct du volet 173.
- D : learningkit, aphelandraledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille barrage gagne un mode differentiel avec scenarios tournes.

### 17282 barrageplankkit

- Role : Barrages de retenue : cadre de resultats planifies et revus pour la famille barrage, acteur direct du volet 173.
- D : barragedrillkit, aphelandraledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barrage gagne un mode differentiel avec jalons coches.

### 17283 barragesealkit

- Role : Barrages de retenue : registre canonique signe pour la famille barrage, acteur direct du volet 173.
- D : barrageplankkit, aphelandraledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barrage gagne un mode differentiel avec signature locale.

### 17284 barragegatekit

- Role : Barrages de retenue : porte d acces avec erreurs explicites et reprise a la barre pour la famille barrage, acteur direct du volet 173.
- D : barragesealkit, aphelandraledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barrage gagne un mode differentiel avec permissions explicites.

### 17285 barragelogkit

- Role : Barrages de retenue : journal avec rotation et lecture rejouable pour la famille barrage, acteur direct du volet 173.
- D : barragegatekit, aphelandraledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barrage gagne un mode differentiel avec retention parametree.

### 17286 barragepickkit

- Role : Barrages de retenue : echantillonneur selectif pondere pour la famille barrage, acteur direct du volet 173.
- D : barragelogkit, aphelandraledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barrage gagne un mode differentiel avec poids ajustables.

### 17287 barragefoldkit

- Role : Barrages de retenue : pliage de cas identiques avec consommation pour la famille barrage, acteur direct du volet 173.
- D : barragepickkit, aphelandraledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barrage gagne un mode differentiel avec prises finies.

### 17288 barragemarkkit

- Role : Barrages de retenue : marqueur et recherche rapide par empreinte pour la famille barrage, acteur direct du volet 173.
- D : barragefoldkit, aphelandraledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barrage gagne un mode differentiel avec empreintes stables.

### 17289 barrageguardkit

- Role : Barrages de retenue : sentinelle a seuils avec reprise mesuree pour la famille barrage, acteur direct du volet 173.
- D : barragemarkkit, aphelandraledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barrage gagne un mode differentiel avec escalation encadree.

### 17290 barrageledgerkit

- Role : Barrages de retenue : etat des evenements horodate pour la famille barrage, acteur direct du volet 173.
- D : barrageguardkit, aphelandraledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barrage gagne un mode differentiel avec export nettoye.

## Lot 1730 (Barriques de conservation) (monolithes 17291 a 17300) —

### 17291 barriqueplankkit

- Role : Barriques de conservation : cadre de resultats planifies et revus pour la famille barrique, acteur direct du volet 173.
- D : learningkit, aplombdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barrique gagne un mode differentiel avec jalons coches.

### 17292 barriquesealkit

- Role : Barriques de conservation : registre canonique signe pour la famille barrique, acteur direct du volet 173.
- D : barriqueplankkit, aplombdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barrique gagne un mode differentiel avec signature locale.

### 17293 barriquegatekit

- Role : Barriques de conservation : porte d acces avec erreurs explicites et reprise a la barre pour la famille barrique, acteur direct du volet 173.
- D : barriquesealkit, aplombdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barrique gagne un mode differentiel avec permissions explicites.

### 17294 barriquelogkit

- Role : Barriques de conservation : journal avec rotation et lecture rejouable pour la famille barrique, acteur direct du volet 173.
- D : barriquegatekit, aplombdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barrique gagne un mode differentiel avec retention parametree.

### 17295 barriquepickkit

- Role : Barriques de conservation : echantillonneur selectif pondere pour la famille barrique, acteur direct du volet 173.
- D : barriquelogkit, aplombdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barrique gagne un mode differentiel avec poids ajustables.

### 17296 barriquefoldkit

- Role : Barriques de conservation : pliage de cas identiques avec consommation pour la famille barrique, acteur direct du volet 173.
- D : barriquepickkit, aplombdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barrique gagne un mode differentiel avec prises finies.

### 17297 barriquemarkkit

- Role : Barriques de conservation : marqueur et recherche rapide par empreinte pour la famille barrique, acteur direct du volet 173.
- D : barriquefoldkit, aplombdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barrique gagne un mode differentiel avec empreintes stables.

### 17298 barriqueguardkit

- Role : Barriques de conservation : sentinelle a seuils avec reprise mesuree pour la famille barrique, acteur direct du volet 173.
- D : barriquemarkkit, aplombdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barrique gagne un mode differentiel avec escalation encadree.

### 17299 barriqueledgerkit

- Role : Barriques de conservation : etat des evenements horodate pour la famille barrique, acteur direct du volet 173.
- D : barriqueguardkit, aplombdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille barrique gagne un mode differentiel avec export nettoye.

### 17300 barriquedrillkit

- Role : Barriques de conservation : exercice complet de bout en bout avec rapport pour la famille barrique, acteur direct du volet 173.
- D : barriqueledgerkit, aplombdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille barrique gagne un mode differentiel avec scenarios tournes.  
Fin du volet 173 (17201 a 17300).
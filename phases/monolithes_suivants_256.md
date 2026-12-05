# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 - volet 256 (25501 a 25600)

Volet 256 : 100 monolithes numerotes de 25501 a 25600, dependances et noms verifies mecaniquement contre les volets 1 a 255 (volets 1 a 255), les precints dump et learningkit.  
Regles : chaque kit est un monolithe .ps1 autonome, ascii pur hors tiret long, sans walrus, sans dependance exterieure, taille sous 1024000 octets.  
Regles : la completion du volet exige la completion totale des volets 1 a 255, volet par volet, lot par lot, kit par kit.  
Regles : toute reference croisee cite un nom reellement livre ; zero auto-reference, zero reference inconnue.  
Regles : la completion du volet exige la completion totale du lot 10 (gouvernance) en dernier.  
Regles : la completion du volet exige la completion totale avant bilan, aucune livraison partielle toleree.  
Regles : la completion du volet exige la completion totale avant bilan des 25600.  
Regles : la completion du volet exige la completion totale avec verdict de la porte de sortie kit par kit.  
Regles : chaque kit est livre en un seul fichier body byte-exact, juge aux memes tests que la base v6.57.  
Regles : la completion du volet exige la completion totale avant construction, lot 10 compris.  
Dependances p10 : groupes figes 18 a 50 du gabarit (memoire, autonomie, IA, securite, donnees, interface, tests, orchestration, reseau, fichiers, Godot, agents, utilitaires, gouvernance), groupes 51 a 255 issus des canvases livres, ranges de 2550 a 2560 avec rappel des volets 1 a 255 et des precints dump.

## Createur de familles de themes (prefixe|theme) —

menhir|Menhirs de lande  
moire|Moires de soie  
omble|Ombles de torrent  
palier|Paliers de meunerie  
patio|Patios de cloitre  
peche|Peches de chalut  
pente|Pentes de toboggan  
pertuis|Pertuis de serrure  
phare|Phares de cap  
piste|Pistes de rallye

## Lot 2550 (Menhirs de lande) (monolithes 25501 a 25510) —

### 25501 menhirsealkit

- Role : Menhirs de lande : registre canonique signe pour la famille menhir, acteur direct du volet 256.
- D : learningkit, haubanplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menhir gagne un mode differentiel avec signature locale.

### 25502 menhirgatekit

- Role : Menhirs de lande : porte d acces avec erreurs explicites et reprise a la barre pour la famille menhir, acteur direct du volet 256.
- D : menhirsealkit, haubanplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menhir gagne un mode differentiel avec permissions explicites.

### 25503 menhirlogkit

- Role : Menhirs de lande : journal avec rotation et lecture rejouable pour la famille menhir, acteur direct du volet 256.
- D : menhirgatekit, haubanplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menhir gagne un mode differentiel avec retention parametree.

### 25504 menhirpickkit

- Role : Menhirs de lande : echantillonneur selectif pondere pour la famille menhir, acteur direct du volet 256.
- D : menhirlogkit, haubanplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menhir gagne un mode differentiel avec poids ajustables.

### 25505 menhirfoldkit

- Role : Menhirs de lande : pliage de cas identiques avec consommation pour la famille menhir, acteur direct du volet 256.
- D : menhirpickkit, haubanplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menhir gagne un mode differentiel avec prises finies.

### 25506 menhirmarkkit

- Role : Menhirs de lande : marqueur et recherche rapide par empreinte pour la famille menhir, acteur direct du volet 256.
- D : menhirfoldkit, haubanplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menhir gagne un mode differentiel avec empreintes stables.

### 25507 menhirguardkit

- Role : Menhirs de lande : sentinelle a seuils avec reprise mesuree pour la famille menhir, acteur direct du volet 256.
- D : menhirmarkkit, haubanplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menhir gagne un mode differentiel avec escalation encadree.

### 25508 menhirledgerkit

- Role : Menhirs de lande : etat des evenements horodate pour la famille menhir, acteur direct du volet 256.
- D : menhirguardkit, haubanplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menhir gagne un mode differentiel avec export nettoye.

### 25509 menhirdrillkit

- Role : Menhirs de lande : exercice complet de bout en bout avec rapport pour la famille menhir, acteur direct du volet 256.
- D : menhirledgerkit, haubanplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille menhir gagne un mode differentiel avec scenarios tournes.

### 25510 menhirplankkit

- Role : Menhirs de lande : cadre de resultats planifies et revus pour la famille menhir, acteur direct du volet 256.
- D : menhirdrillkit, haubanplankkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille menhir gagne un mode differentiel avec jalons coches.

## Lot 2551 (Moires de soie) (monolithes 25511 a 25520) —

### 25511 moiregatekit

- Role : Moires de soie : porte d acces avec erreurs explicites et reprise a la barre pour la famille moire, acteur direct du volet 256.
- D : learningkit, hersesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille moire gagne un mode differentiel avec permissions explicites.

### 25512 moirelogkit

- Role : Moires de soie : journal avec rotation et lecture rejouable pour la famille moire, acteur direct du volet 256.
- D : moiregatekit, hersesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille moire gagne un mode differentiel avec retention parametree.

### 25513 moirepickkit

- Role : Moires de soie : echantillonneur selectif pondere pour la famille moire, acteur direct du volet 256.
- D : moirelogkit, hersesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille moire gagne un mode differentiel avec poids ajustables.

### 25514 moirefoldkit

- Role : Moires de soie : pliage de cas identiques avec consommation pour la famille moire, acteur direct du volet 256.
- D : moirepickkit, hersesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille moire gagne un mode differentiel avec prises finies.

### 25515 moiremarkkit

- Role : Moires de soie : marqueur et recherche rapide par empreinte pour la famille moire, acteur direct du volet 256.
- D : moirefoldkit, hersesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille moire gagne un mode differentiel avec empreintes stables.

### 25516 moireguardkit

- Role : Moires de soie : sentinelle a seuils avec reprise mesuree pour la famille moire, acteur direct du volet 256.
- D : moiremarkkit, hersesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille moire gagne un mode differentiel avec escalation encadree.

### 25517 moireledgerkit

- Role : Moires de soie : etat des evenements horodate pour la famille moire, acteur direct du volet 256.
- D : moireguardkit, hersesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille moire gagne un mode differentiel avec export nettoye.

### 25518 moiredrillkit

- Role : Moires de soie : exercice complet de bout en bout avec rapport pour la famille moire, acteur direct du volet 256.
- D : moireledgerkit, hersesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille moire gagne un mode differentiel avec scenarios tournes.

### 25519 moireplankkit

- Role : Moires de soie : cadre de resultats planifies et revus pour la famille moire, acteur direct du volet 256.
- D : moiredrillkit, hersesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille moire gagne un mode differentiel avec jalons coches.

### 25520 moiresealkit

- Role : Moires de soie : registre canonique signe pour la famille moire, acteur direct du volet 256.
- D : moireplankkit, hersesealkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille moire gagne un mode differentiel avec signature locale.

## Lot 2552 (Ombles de torrent) (monolithes 25521 a 25530) —

### 25521 omblelogkit

- Role : Ombles de torrent : journal avec rotation et lecture rejouable pour la famille omble, acteur direct du volet 256.
- D : learningkit, hivergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille omble gagne un mode differentiel avec retention parametree.

### 25522 omblepickkit

- Role : Ombles de torrent : echantillonneur selectif pondere pour la famille omble, acteur direct du volet 256.
- D : omblelogkit, hivergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille omble gagne un mode differentiel avec poids ajustables.

### 25523 omblefoldkit

- Role : Ombles de torrent : pliage de cas identiques avec consommation pour la famille omble, acteur direct du volet 256.
- D : omblepickkit, hivergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille omble gagne un mode differentiel avec prises finies.

### 25524 omblemarkkit

- Role : Ombles de torrent : marqueur et recherche rapide par empreinte pour la famille omble, acteur direct du volet 256.
- D : omblefoldkit, hivergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille omble gagne un mode differentiel avec empreintes stables.

### 25525 ombleguardkit

- Role : Ombles de torrent : sentinelle a seuils avec reprise mesuree pour la famille omble, acteur direct du volet 256.
- D : omblemarkkit, hivergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille omble gagne un mode differentiel avec escalation encadree.

### 25526 ombleledgerkit

- Role : Ombles de torrent : etat des evenements horodate pour la famille omble, acteur direct du volet 256.
- D : ombleguardkit, hivergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille omble gagne un mode differentiel avec export nettoye.

### 25527 ombledrillkit

- Role : Ombles de torrent : exercice complet de bout en bout avec rapport pour la famille omble, acteur direct du volet 256.
- D : ombleledgerkit, hivergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille omble gagne un mode differentiel avec scenarios tournes.

### 25528 ombleplankkit

- Role : Ombles de torrent : cadre de resultats planifies et revus pour la famille omble, acteur direct du volet 256.
- D : ombledrillkit, hivergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille omble gagne un mode differentiel avec jalons coches.

### 25529 omblesealkit

- Role : Ombles de torrent : registre canonique signe pour la famille omble, acteur direct du volet 256.
- D : ombleplankkit, hivergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille omble gagne un mode differentiel avec signature locale.

### 25530 omblegatekit

- Role : Ombles de torrent : porte d acces avec erreurs explicites et reprise a la barre pour la famille omble, acteur direct du volet 256.
- D : omblesealkit, hivergatekit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille omble gagne un mode differentiel avec permissions explicites.

## Lot 2553 (Paliers de meunerie) (monolithes 25531 a 25540) —

### 25531 palierpickkit

- Role : Paliers de meunerie : echantillonneur selectif pondere pour la famille palier, acteur direct du volet 256.
- D : learningkit, houlelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille palier gagne un mode differentiel avec poids ajustables.

### 25532 palierfoldkit

- Role : Paliers de meunerie : pliage de cas identiques avec consommation pour la famille palier, acteur direct du volet 256.
- D : palierpickkit, houlelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille palier gagne un mode differentiel avec prises finies.

### 25533 paliermarkkit

- Role : Paliers de meunerie : marqueur et recherche rapide par empreinte pour la famille palier, acteur direct du volet 256.
- D : palierfoldkit, houlelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille palier gagne un mode differentiel avec empreintes stables.

### 25534 palierguardkit

- Role : Paliers de meunerie : sentinelle a seuils avec reprise mesuree pour la famille palier, acteur direct du volet 256.
- D : paliermarkkit, houlelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille palier gagne un mode differentiel avec escalation encadree.

### 25535 palierledgerkit

- Role : Paliers de meunerie : etat des evenements horodate pour la famille palier, acteur direct du volet 256.
- D : palierguardkit, houlelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille palier gagne un mode differentiel avec export nettoye.

### 25536 palierdrillkit

- Role : Paliers de meunerie : exercice complet de bout en bout avec rapport pour la famille palier, acteur direct du volet 256.
- D : palierledgerkit, houlelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille palier gagne un mode differentiel avec scenarios tournes.

### 25537 palierplankkit

- Role : Paliers de meunerie : cadre de resultats planifies et revus pour la famille palier, acteur direct du volet 256.
- D : palierdrillkit, houlelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille palier gagne un mode differentiel avec jalons coches.

### 25538 paliersealkit

- Role : Paliers de meunerie : registre canonique signe pour la famille palier, acteur direct du volet 256.
- D : palierplankkit, houlelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille palier gagne un mode differentiel avec signature locale.

### 25539 paliergatekit

- Role : Paliers de meunerie : porte d acces avec erreurs explicites et reprise a la barre pour la famille palier, acteur direct du volet 256.
- D : paliersealkit, houlelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille palier gagne un mode differentiel avec permissions explicites.

### 25540 palierlogkit

- Role : Paliers de meunerie : journal avec rotation et lecture rejouable pour la famille palier, acteur direct du volet 256.
- D : paliergatekit, houlelogkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille palier gagne un mode differentiel avec retention parametree.

## Lot 2554 (Patios de cloitre) (monolithes 25541 a 25550) —

### 25541 patiofoldkit

- Role : Patios de cloitre : pliage de cas identiques avec consommation pour la famille patio, acteur direct du volet 256.
- D : learningkit, lainepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille patio gagne un mode differentiel avec prises finies.

### 25542 patiomarkkit

- Role : Patios de cloitre : marqueur et recherche rapide par empreinte pour la famille patio, acteur direct du volet 256.
- D : patiofoldkit, lainepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille patio gagne un mode differentiel avec empreintes stables.

### 25543 patioguardkit

- Role : Patios de cloitre : sentinelle a seuils avec reprise mesuree pour la famille patio, acteur direct du volet 256.
- D : patiomarkkit, lainepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille patio gagne un mode differentiel avec escalation encadree.

### 25544 patioledgerkit

- Role : Patios de cloitre : etat des evenements horodate pour la famille patio, acteur direct du volet 256.
- D : patioguardkit, lainepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille patio gagne un mode differentiel avec export nettoye.

### 25545 patiodrillkit

- Role : Patios de cloitre : exercice complet de bout en bout avec rapport pour la famille patio, acteur direct du volet 256.
- D : patioledgerkit, lainepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille patio gagne un mode differentiel avec scenarios tournes.

### 25546 patioplankkit

- Role : Patios de cloitre : cadre de resultats planifies et revus pour la famille patio, acteur direct du volet 256.
- D : patiodrillkit, lainepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille patio gagne un mode differentiel avec jalons coches.

### 25547 patiosealkit

- Role : Patios de cloitre : registre canonique signe pour la famille patio, acteur direct du volet 256.
- D : patioplankkit, lainepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille patio gagne un mode differentiel avec signature locale.

### 25548 patiogatekit

- Role : Patios de cloitre : porte d acces avec erreurs explicites et reprise a la barre pour la famille patio, acteur direct du volet 256.
- D : patiosealkit, lainepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille patio gagne un mode differentiel avec permissions explicites.

### 25549 patiologkit

- Role : Patios de cloitre : journal avec rotation et lecture rejouable pour la famille patio, acteur direct du volet 256.
- D : patiogatekit, lainepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille patio gagne un mode differentiel avec retention parametree.

### 25550 patiopickkit

- Role : Patios de cloitre : echantillonneur selectif pondere pour la famille patio, acteur direct du volet 256.
- D : patiologkit, lainepickkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille patio gagne un mode differentiel avec poids ajustables.

## Lot 2555 (Peches de chalut) (monolithes 25551 a 25560) —

### 25551 pechemarkkit

- Role : Peches de chalut : marqueur et recherche rapide par empreinte pour la famille peche, acteur direct du volet 256.
- D : learningkit, lanternefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peche gagne un mode differentiel avec empreintes stables.

### 25552 pecheguardkit

- Role : Peches de chalut : sentinelle a seuils avec reprise mesuree pour la famille peche, acteur direct du volet 256.
- D : pechemarkkit, lanternefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peche gagne un mode differentiel avec escalation encadree.

### 25553 pecheledgerkit

- Role : Peches de chalut : etat des evenements horodate pour la famille peche, acteur direct du volet 256.
- D : pecheguardkit, lanternefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peche gagne un mode differentiel avec export nettoye.

### 25554 pechedrillkit

- Role : Peches de chalut : exercice complet de bout en bout avec rapport pour la famille peche, acteur direct du volet 256.
- D : pecheledgerkit, lanternefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille peche gagne un mode differentiel avec scenarios tournes.

### 25555 pecheplankkit

- Role : Peches de chalut : cadre de resultats planifies et revus pour la famille peche, acteur direct du volet 256.
- D : pechedrillkit, lanternefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peche gagne un mode differentiel avec jalons coches.

### 25556 pechesealkit

- Role : Peches de chalut : registre canonique signe pour la famille peche, acteur direct du volet 256.
- D : pecheplankkit, lanternefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peche gagne un mode differentiel avec signature locale.

### 25557 pechegatekit

- Role : Peches de chalut : porte d acces avec erreurs explicites et reprise a la barre pour la famille peche, acteur direct du volet 256.
- D : pechesealkit, lanternefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peche gagne un mode differentiel avec permissions explicites.

### 25558 pechelogkit

- Role : Peches de chalut : journal avec rotation et lecture rejouable pour la famille peche, acteur direct du volet 256.
- D : pechegatekit, lanternefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peche gagne un mode differentiel avec retention parametree.

### 25559 pechepickkit

- Role : Peches de chalut : echantillonneur selectif pondere pour la famille peche, acteur direct du volet 256.
- D : pechelogkit, lanternefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peche gagne un mode differentiel avec poids ajustables.

### 25560 pechefoldkit

- Role : Peches de chalut : pliage de cas identiques avec consommation pour la famille peche, acteur direct du volet 256.
- D : pechepickkit, lanternefoldkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille peche gagne un mode differentiel avec prises finies.

## Lot 2556 (Pentes de toboggan) (monolithes 25561 a 25570) —

### 25561 penteguardkit

- Role : Pentes de toboggan : sentinelle a seuils avec reprise mesuree pour la famille pente, acteur direct du volet 256.
- D : learningkit, lottemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pente gagne un mode differentiel avec escalation encadree.

### 25562 penteledgerkit

- Role : Pentes de toboggan : etat des evenements horodate pour la famille pente, acteur direct du volet 256.
- D : penteguardkit, lottemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pente gagne un mode differentiel avec export nettoye.

### 25563 pentedrillkit

- Role : Pentes de toboggan : exercice complet de bout en bout avec rapport pour la famille pente, acteur direct du volet 256.
- D : penteledgerkit, lottemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille pente gagne un mode differentiel avec scenarios tournes.

### 25564 penteplankkit

- Role : Pentes de toboggan : cadre de resultats planifies et revus pour la famille pente, acteur direct du volet 256.
- D : pentedrillkit, lottemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pente gagne un mode differentiel avec jalons coches.

### 25565 pentesealkit

- Role : Pentes de toboggan : registre canonique signe pour la famille pente, acteur direct du volet 256.
- D : penteplankkit, lottemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pente gagne un mode differentiel avec signature locale.

### 25566 pentegatekit

- Role : Pentes de toboggan : porte d acces avec erreurs explicites et reprise a la barre pour la famille pente, acteur direct du volet 256.
- D : pentesealkit, lottemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pente gagne un mode differentiel avec permissions explicites.

### 25567 pentelogkit

- Role : Pentes de toboggan : journal avec rotation et lecture rejouable pour la famille pente, acteur direct du volet 256.
- D : pentegatekit, lottemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pente gagne un mode differentiel avec retention parametree.

### 25568 pentepickkit

- Role : Pentes de toboggan : echantillonneur selectif pondere pour la famille pente, acteur direct du volet 256.
- D : pentelogkit, lottemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pente gagne un mode differentiel avec poids ajustables.

### 25569 pentefoldkit

- Role : Pentes de toboggan : pliage de cas identiques avec consommation pour la famille pente, acteur direct du volet 256.
- D : pentepickkit, lottemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pente gagne un mode differentiel avec prises finies.

### 25570 pentemarkkit

- Role : Pentes de toboggan : marqueur et recherche rapide par empreinte pour la famille pente, acteur direct du volet 256.
- D : pentefoldkit, lottemarkkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pente gagne un mode differentiel avec empreintes stables.

## Lot 2557 (Pertuis de serrure) (monolithes 25571 a 25580) —

### 25571 pertuisledgerkit

- Role : Pertuis de serrure : etat des evenements horodate pour la famille pertuis, acteur direct du volet 256.
- D : learningkit, lumiereguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pertuis gagne un mode differentiel avec export nettoye.

### 25572 pertuisdrillkit

- Role : Pertuis de serrure : exercice complet de bout en bout avec rapport pour la famille pertuis, acteur direct du volet 256.
- D : pertuisledgerkit, lumiereguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille pertuis gagne un mode differentiel avec scenarios tournes.

### 25573 pertuisplankkit

- Role : Pertuis de serrure : cadre de resultats planifies et revus pour la famille pertuis, acteur direct du volet 256.
- D : pertuisdrillkit, lumiereguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pertuis gagne un mode differentiel avec jalons coches.

### 25574 pertuissealkit

- Role : Pertuis de serrure : registre canonique signe pour la famille pertuis, acteur direct du volet 256.
- D : pertuisplankkit, lumiereguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pertuis gagne un mode differentiel avec signature locale.

### 25575 pertuisgatekit

- Role : Pertuis de serrure : porte d acces avec erreurs explicites et reprise a la barre pour la famille pertuis, acteur direct du volet 256.
- D : pertuissealkit, lumiereguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pertuis gagne un mode differentiel avec permissions explicites.

### 25576 pertuislogkit

- Role : Pertuis de serrure : journal avec rotation et lecture rejouable pour la famille pertuis, acteur direct du volet 256.
- D : pertuisgatekit, lumiereguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pertuis gagne un mode differentiel avec retention parametree.

### 25577 pertuispickkit

- Role : Pertuis de serrure : echantillonneur selectif pondere pour la famille pertuis, acteur direct du volet 256.
- D : pertuislogkit, lumiereguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pertuis gagne un mode differentiel avec poids ajustables.

### 25578 pertuisfoldkit

- Role : Pertuis de serrure : pliage de cas identiques avec consommation pour la famille pertuis, acteur direct du volet 256.
- D : pertuispickkit, lumiereguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pertuis gagne un mode differentiel avec prises finies.

### 25579 pertuismarkkit

- Role : Pertuis de serrure : marqueur et recherche rapide par empreinte pour la famille pertuis, acteur direct du volet 256.
- D : pertuisfoldkit, lumiereguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pertuis gagne un mode differentiel avec empreintes stables.

### 25580 pertuisguardkit

- Role : Pertuis de serrure : sentinelle a seuils avec reprise mesuree pour la famille pertuis, acteur direct du volet 256.
- D : pertuismarkkit, lumiereguardkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille pertuis gagne un mode differentiel avec escalation encadree.

## Lot 2558 (Phares de cap) (monolithes 25581 a 25590) —

### 25581 pharedrillkit

- Role : Phares de cap : exercice complet de bout en bout avec rapport pour la famille phare, acteur direct du volet 256.
- D : learningkit, mailleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille phare gagne un mode differentiel avec scenarios tournes.

### 25582 phareplankkit

- Role : Phares de cap : cadre de resultats planifies et revus pour la famille phare, acteur direct du volet 256.
- D : pharedrillkit, mailleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille phare gagne un mode differentiel avec jalons coches.

### 25583 pharesealkit

- Role : Phares de cap : registre canonique signe pour la famille phare, acteur direct du volet 256.
- D : phareplankkit, mailleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille phare gagne un mode differentiel avec signature locale.

### 25584 pharegatekit

- Role : Phares de cap : porte d acces avec erreurs explicites et reprise a la barre pour la famille phare, acteur direct du volet 256.
- D : pharesealkit, mailleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille phare gagne un mode differentiel avec permissions explicites.

### 25585 pharelogkit

- Role : Phares de cap : journal avec rotation et lecture rejouable pour la famille phare, acteur direct du volet 256.
- D : pharegatekit, mailleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille phare gagne un mode differentiel avec retention parametree.

### 25586 pharepickkit

- Role : Phares de cap : echantillonneur selectif pondere pour la famille phare, acteur direct du volet 256.
- D : pharelogkit, mailleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille phare gagne un mode differentiel avec poids ajustables.

### 25587 pharefoldkit

- Role : Phares de cap : pliage de cas identiques avec consommation pour la famille phare, acteur direct du volet 256.
- D : pharepickkit, mailleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille phare gagne un mode differentiel avec prises finies.

### 25588 pharemarkkit

- Role : Phares de cap : marqueur et recherche rapide par empreinte pour la famille phare, acteur direct du volet 256.
- D : pharefoldkit, mailleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille phare gagne un mode differentiel avec empreintes stables.

### 25589 phareguardkit

- Role : Phares de cap : sentinelle a seuils avec reprise mesuree pour la famille phare, acteur direct du volet 256.
- D : pharemarkkit, mailleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille phare gagne un mode differentiel avec escalation encadree.

### 25590 phareledgerkit

- Role : Phares de cap : etat des evenements horodate pour la famille phare, acteur direct du volet 256.
- D : phareguardkit, mailleledgerkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille phare gagne un mode differentiel avec export nettoye.

## Lot 2559 (Pistes de rallye) (monolithes 25591 a 25600) —

### 25591 pisteplankkit

- Role : Pistes de rallye : cadre de resultats planifies et revus pour la famille piste, acteur direct du volet 256.
- D : learningkit, matelasdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec jalons coches.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piste gagne un mode differentiel avec jalons coches.

### 25592 pistesealkit

- Role : Pistes de rallye : registre canonique signe pour la famille piste, acteur direct du volet 256.
- D : pisteplankkit, matelasdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec signature locale.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piste gagne un mode differentiel avec signature locale.

### 25593 pistegatekit

- Role : Pistes de rallye : porte d acces avec erreurs explicites et reprise a la barre pour la famille piste, acteur direct du volet 256.
- D : pistesealkit, matelasdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec permissions explicites.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piste gagne un mode differentiel avec permissions explicites.

### 25594 pistelogkit

- Role : Pistes de rallye : journal avec rotation et lecture rejouable pour la famille piste, acteur direct du volet 256.
- D : pistegatekit, matelasdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec retention parametree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piste gagne un mode differentiel avec retention parametree.

### 25595 pistepickkit

- Role : Pistes de rallye : echantillonneur selectif pondere pour la famille piste, acteur direct du volet 256.
- D : pistelogkit, matelasdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec poids ajustables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piste gagne un mode differentiel avec poids ajustables.

### 25596 pistefoldkit

- Role : Pistes de rallye : pliage de cas identiques avec consommation pour la famille piste, acteur direct du volet 256.
- D : pistepickkit, matelasdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec prises finies.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piste gagne un mode differentiel avec prises finies.

### 25597 pistemarkkit

- Role : Pistes de rallye : marqueur et recherche rapide par empreinte pour la famille piste, acteur direct du volet 256.
- D : pistefoldkit, matelasdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec empreintes stables.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piste gagne un mode differentiel avec empreintes stables.

### 25598 pisteguardkit

- Role : Pistes de rallye : sentinelle a seuils avec reprise mesuree pour la famille piste, acteur direct du volet 256.
- D : pistemarkkit, matelasdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec escalation encadree.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piste gagne un mode differentiel avec escalation encadree.

### 25599 pisteledgerkit

- Role : Pistes de rallye : etat des evenements horodate pour la famille piste, acteur direct du volet 256.
- D : pisteguardkit, matelasdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec export nettoye.
- Tests : 6 cas headless (nominal, vide, debordement, etat invalide, rejoue, cloture).
- Evolution : apres validation du volet, la famille piste gagne un mode differentiel avec export nettoye.

### 25600 pistedrillkit

- Role : Pistes de rallye : exercice complet de bout en bout avec rapport pour la famille piste, acteur direct du volet 256.
- D : pisteledgerkit, matelasdrillkit
- Sortie : snippet socle commun du volet : run(entree) -&gt; sortie avec etats tyes et ascii, sans walrus ni allocation externe, avec scenarios tournes.
- Tests : 8 cas headless sur le chemin d exercice complet (nominal, vide, debordement, etat invalide, reprise, rejoue, cloture).
- Evolution : apres validation du volet, la famille piste gagne un mode differentiel avec scenarios tournes.  
Fin du volet 256 (25501 a 25600).
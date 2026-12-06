#!/usr/bin/env python3
# ============================================================================
#  ci/valider_roundtrip.py - GARDE DE CONTENU PARTS <-> KIT (CI)
#
#  Complement de ci/valider_corpus.py (structure, index, ensembles) : ce
#  controle compare le CONTENU de chaque bloc [START/x] ... [x/END] des
#  parties au fichier correspondant du kit mandelkraft/.
#
#  Verifie, sans rien modifier :
#    [R/1] chaque bloc de part correspondant a un monolithe du kit a un
#          contenu strictement identique au fichier mandelkraft/<nom>
#          (apres normalisation BOM / CRLF / fin de fichier) ;
#    [R/2] aucun nom de monolithe n apparait dans deux parties differentes
#          avec des contenus divergents (doublon de bloc) ;
#    [R/3] tout bloc reference un fichier existant du kit (pas de bloc
#          fantome).
#
#  Sortie : 0 = round-trip coherent ; 1 = au moins un defaut (lignes [ERREUR]).
#  Les lignes [AVERTISSEMENT] signalent un bloc non resolu (ni chemin de kit
#  ni monolithe) sans changer le code de sortie (correctif C3).
#  Usage : python3 ci/valider_roundtrip.py [--racine <dossier du depot>]
#  (ascii pur, compatible Python 3.8+, sans dependance externe)
# ============================================================================

import argparse
import os
import re
import sys

RE_START = re.compile(r"^\[START/(.+)\]$")
RE_END = re.compile(r"^\[(.+)/END\]$")
BLOCS_SOCLE = {"PROJECT_CONTEXT", "INDEX_SUMMARY", "AI_STRATEGY"}
RE_PARTIE = re.compile(r"^projet_mandelkraft_part_(\d+)\.txt$")


class Etat:
    def __init__(self):
        self.erreurs = 0
        self.avertissements = 0

    def err(self, message):
        self.erreurs += 1
        print("[ERREUR] %s" % message)

    def avert(self, message):
        self.avertissements += 1
        print("[AVERTISSEMENT] %s" % message)


def lire_texte(chemin, etat):
    with open(chemin, "rb") as f:
        octets = f.read()
    if octets.startswith(b"\xef\xbb\xbf"):
        octets = octets[3:]
    try:
        texte = octets.decode("utf-8")
    except UnicodeDecodeError:
        etat.err("fichier non UTF-8 : %s" % chemin)
        return None
    return texte.replace("\r\n", "\n")


def normaliser(contenu):
    return contenu.rstrip("\n")


def chemin_kit(nom, racine):
    if "/" in nom:
        return os.path.join(racine, nom)
    if nom.startswith("build_mandelkraft_") and nom.endswith(".ps1"):
        return os.path.join(racine, "mandelkraft", nom)
    return None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--racine", default=".")
    args = ap.parse_args()
    racine = args.racine
    etat = Etat()

    parties = []
    for nom in os.listdir(racine):
        m = RE_PARTIE.match(nom)
        if m:
            parties.append((int(m.group(1)), nom))
    if not parties:
        etat.err("aucune partie projet_mandelkraft_part_*.txt trouvee")
        print("ECHEC : round-trip incoherent (%d erreur(s))" % etat.erreurs)
        sys.exit(1)
    parties.sort()

    vus = {}
    compares = 0
    ignores_socle = 0
    for numero, nom_partie in parties:
        texte = lire_texte(os.path.join(racine, nom_partie), etat)
        if texte is None:
            continue
        lignes = texte.split("\n")
        i = 0
        n = len(lignes)
        while i < n:
            m1 = RE_START.match(lignes[i])
            if not m1:
                i += 1
                continue
            nom = m1.group(1)
            j = i + 1
            while j < n and lignes[j] != "[%s/END]" % nom:
                j += 1
            if j >= n:
                etat.err("partie %d : bloc %s non ferme (valider_corpus le signale aussi)" % (numero, nom))
                break
            contenu_part = normaliser("\n".join(lignes[i + 1:j]))
            i = j + 1
            if nom in BLOCS_SOCLE:
                ignores_socle += 1
                continue
            chemin = chemin_kit(nom, racine)
            if chemin is None:
                etat.avert("partie %d : bloc %s non resolu (ni chemin de kit ni monolithe)"
                           % (numero, nom))
                continue
            if not os.path.isfile(chemin):
                etat.err("partie %d : bloc %s sans fichier kit (%s)" % (numero, nom, chemin))
                continue
            texte_kit = lire_texte(chemin, etat)
            if texte_kit is None:
                continue
            contenu_kit = normaliser(texte_kit)
            compares += 1
            if nom in vus:
                if vus[nom][1] != contenu_part:
                    etat.err("partie %d : bloc %s duplique avec un contenu different (deja vu en partie %d)"
                             % (numero, nom, vus[nom][0]))
            else:
                vus[nom] = (numero, contenu_part)
            if contenu_part != contenu_kit:
                lignes_kit = contenu_kit.split("\n")
                lignes_part = contenu_part.split("\n")
                detail = "longueurs %d vs %d lignes" % (len(lignes_part), len(lignes_kit))
                for k, (a, b) in enumerate(zip(lignes_part, lignes_kit)):
                    if a != b:
                        detail = "ligne %d : kit=%r part=%r" % (k + 1, b[:60], a[:60])
                        break
                etat.err("partie %d : contenu divergent pour %s (%s)" % (numero, nom, detail))

    print("[OK] parties : %d ; blocs compares au kit : %d ; blocs socle ignores : %d ; blocs non resolus : %d"
          % (len(parties), compares, ignores_socle, etat.avertissements))
    if etat.erreurs:
        print("ECHEC : round-trip incoherent (%d erreur(s))" % etat.erreurs)
        sys.exit(1)
    print("SUCCES : round-trip coherent")


if __name__ == "__main__":
    main()

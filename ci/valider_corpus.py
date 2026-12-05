#!/usr/bin/env python3
# ============================================================================
#  ci/valider_corpus.py - GARDE DE COHERENCE DU CORPUS (CI)
#
#  Verifie, sans rien modifier :
#    [1/5] parties contiguës : projet_mandelkraft_part_1.txt a part_N.txt,
#          aucune numérotation manquante ;
#    [2/5] intégrité des blocs : dans chaque partie, tout [START/x] est suivi
#          de son [x/END], aucun bloc imbriqué ni tronqué ;
#    [3/5] index global : chaque entrée "nom : partie P, lignes A a B"
#          pointe exactement sur [START/nom] (ligne A) et [nom/END] (ligne B)
#          de la partie P ;
#    [4/5] équivalence triple : les monolithes des parts == les entrées de
#          l index global == les fichiers mandelkraft/build_mandelkraft_*.ps1 ;
#    [5/6] aucun fichier build_mandelkraft_*.ps1 vide ;
#    [6/6] resumes internes : dans chaque partie, chaque entree du bloc
#          INDEX_SUMMARY pointe exactement sur [START/nom] (ligne A) et
#          [nom/END] (ligne B), sans doublon ni bloc oublie.
#
#  Sortie : 0 = corpus cohérent ; 1 = au moins un défaut (lignes [ERREUR]).
#  Usage : python3 ci/valider_corpus.py [--racine <dossier du depot>]
#  (ascii pur, compatible Python 3.8+, sans dependance externe)
# ============================================================================

import argparse
import os
import re
import sys

RE_INDEX = re.compile(r"^(build_mandelkraft_\S+\.ps1) : partie (\d+), lignes (\d+) a (\d+),")
RE_RESUME = re.compile(r"^(build_mandelkraft_\S+\.ps1) : lignes (\d+) a (\d+)(?: \((.*)\))?$")
RE_START = re.compile(r"^\[START/(.+)\]$")
RE_END = re.compile(r"^\[(.+)/END\]$")
BLOCS_SOCLE = {"PROJECT_CONTEXT", "INDEX_SUMMARY", "AI_STRATEGY"}


class Etat:
    def __init__(self):
        self.erreurs = 0

    def err(self, message):
        self.erreurs += 1
        print("[ERREUR] %s" % message)


def lire_lignes(chemin, etat):
    with open(chemin, "rb") as f:
        octets = f.read()
    if octets.startswith(b"\xef\xbb\xbf"):
        octets = octets[3:]
    try:
        texte = octets.decode("utf-8")
    except UnicodeDecodeError:
        etat.err("partie non UTF-8 : %s" % chemin)
        return []
    return texte.split("\n")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--racine", default=".")
    args = ap.parse_args()
    racine = args.racine
    etat = Etat()

    fichiers_parts = {}
    for nom in os.listdir(racine):
        m = re.match(r"^projet_mandelkraft_part_(\d+)\.txt$", nom)
        if m:
            fichiers_parts[int(m.group(1))] = nom
    if not fichiers_parts:
        etat.err("aucune partie projet_mandelkraft_part_*.txt trouvee")
        print("ECHEC : corpus incoherent (%d erreur(s))" % etat.erreurs)
        sys.exit(1)
    numeros = sorted(fichiers_parts)
    if numeros != list(range(1, len(numeros) + 1)):
        etat.err("numerotation des parties non contigue : %s ... %s" % (numeros[:5], numeros[-5:]))

    blocs_parts = set()
    for numero in numeros:
        lignes = lire_lignes(os.path.join(racine, fichiers_parts[numero]), etat)
        pile = []
        for i, ligne in enumerate(lignes, 1):
            ligne = ligne.rstrip("\r")
            m1 = RE_START.match(ligne)
            m2 = RE_END.match(ligne)
            if m1 and m2:
                etat.err("partie %d ligne %d : START et END sur la meme ligne (%s)" % (numero, i, ligne[:60]))
            elif m1:
                nom = m1.group(1)
                if nom in BLOCS_SOCLE:
                    if pile:
                        etat.err("partie %d ligne %d : %s imbrique dans %s" % (numero, i, nom, pile[-1]))
                    pile.append(nom)
                else:
                    blocs_parts.add(nom)
                    if pile and pile[-1] != "AI_STRATEGY" and pile[-1] != "INDEX_SUMMARY" and pile[-1] != "PROJECT_CONTEXT":
                        etat.err("partie %d ligne %d : bloc %s imbrique dans %s" % (numero, i, nom, pile[-1]))
                    pile.append(nom)
            elif m2:
                nom = m2.group(1)
                if not pile or pile[-1] != nom:
                    etat.err("partie %d ligne %d : [ %s/END ] sans [START/%s] ouvert" % (numero, i, nom, nom))
                else:
                    pile.pop()
        if pile:
            etat.err("partie %d : %d bloc(s) non fermes a la fin (ex : %s)" % (numero, len(pile), pile[-1]))

    index = {}
    chemin_index = os.path.join(racine, "projet_mandelkraft_index_global.txt")
    if not os.path.isfile(chemin_index):
        etat.err("index global absent : %s" % chemin_index)
    else:
        for ligne in lire_lignes(chemin_index, etat):
            m = RE_INDEX.match(ligne.rstrip("\r"))
            if m:
                if m.group(1) in index:
                    etat.err("index global : entree dupliquee %s" % m.group(1))
                index[m.group(1)] = (int(m.group(2)), int(m.group(3)), int(m.group(4)))

    cache_parts = {}

    def lignes_part(numero):
        if numero not in cache_parts:
            if numero not in fichiers_parts:
                return None
            cache_parts[numero] = lire_lignes(os.path.join(racine, fichiers_parts[numero]), etat)
        return cache_parts[numero]

    for nom, (numero, debut, fin) in sorted(index.items()):
        lignes = lignes_part(numero)
        if lignes is None:
            etat.err("index global : %s vise la partie %d inexistante" % (nom, numero))
            continue
        ok_debut = debut >= 1 and debut <= len(lignes) and lignes[debut - 1].rstrip("\r") == "[START/%s]" % nom
        ok_fin = fin >= 1 and fin <= len(lignes) and lignes[fin - 1].rstrip("\r") == "[%s/END]" % nom
        if not ok_debut or not ok_fin:
            etat.err("index global : plage inexacte pour %s (partie %d, lignes %d a %d)" % (nom, numero, debut, fin))

    fichiers_mono = set()
    dossier = os.path.join(racine, "mandelkraft")
    if os.path.isdir(dossier):
        for nom in os.listdir(dossier):
            if nom.startswith("build_mandelkraft_") and nom.endswith(".ps1"):
                fichiers_mono.add(nom)
                chemin = os.path.join(dossier, nom)
                if os.path.getsize(chemin) == 0:
                    etat.err("monolithe vide : mandelkraft/%s" % nom)
    else:
        etat.err("dossier mandelkraft/ absent")

    resume_vus = set()
    for numero in numeros:
        lignes = lignes_part(numero)
        if lignes is None:
            continue
        debuts = {}
        fins = {}
        for i, ligne in enumerate(lignes, 1):
            l = ligne.rstrip("\r")
            m1 = RE_START.match(l)
            m2 = RE_END.match(l)
            if m1 and m1.group(1).startswith("build_mandelkraft_"):
                debuts[m1.group(1)] = i
            elif m2 and m2.group(1).startswith("build_mandelkraft_"):
                fins[m2.group(1)] = i
        entrees = {}
        for ligne in lignes:
            m = RE_RESUME.match(ligne.rstrip("\r"))
            if m:
                nom = m.group(1)
                if nom in entrees:
                    etat.err("partie %d : entree de resume interne dupliquee : %s" % (numero, nom))
                entrees[nom] = (int(m.group(2)), int(m.group(3)))
        for nom in sorted(debuts):
            resume_vus.add(nom)
            if nom not in entrees:
                etat.err("partie %d : bloc sans entree de resume interne : %s" % (numero, nom))
        for nom in sorted(entrees):
            debut, fin = entrees[nom]
            if nom not in debuts or nom not in fins:
                etat.err("partie %d : resume interne vise un bloc absent : %s" % (numero, nom))
                continue
            ok_debut = debut == debuts[nom]
            ok_fin = fin == fins[nom]
            if not ok_debut or not ok_fin:
                etat.err("partie %d : resume interne plage inexacte pour %s (annonce %d a %d, reel %d a %d)" % (numero, nom, debut, fin, debuts[nom], fins[nom]))

    manquants_parts = fichiers_mono - blocs_parts
    if manquants_parts:
        liste = sorted(manquants_parts)
        etat.err("%d monolithe(s) absent(s) des parts (ex : %s)" % (len(liste), ", ".join(liste[:3])))
    en_trop_parts = blocs_parts - fichiers_mono
    if en_trop_parts:
        liste = sorted(en_trop_parts)
        etat.err("%d bloc(s) de part sans monolithe (ex : %s)" % (len(liste), ", ".join(liste[:3])))
    manquants_index = fichiers_mono - set(index)
    if manquants_index:
        liste = sorted(manquants_index)
        etat.err("%d monolithe(s) absent(s) de l index global (ex : %s)" % (len(liste), ", ".join(liste[:3])))
    en_trop_index = set(index) - fichiers_mono
    if en_trop_index:
        liste = sorted(en_trop_index)
        etat.err("%d entree(s) d index sans monolithe (ex : %s)" % (len(liste), ", ".join(liste[:3])))

    print("[OK] parties : %d ; monolithes : %d ; index : %d ; resumes internes : %d" % (len(numeros), len(fichiers_mono), len(index), len(resume_vus)))
    if etat.erreurs:
        print("ECHEC : corpus incoherent (%d erreur(s))" % etat.erreurs)
        sys.exit(1)
    print("SUCCES : corpus coherent")


if __name__ == "__main__":
    main()

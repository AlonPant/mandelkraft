#!/usr/bin/env python3
#  ci/regen_index_global.py - REGENERATION DE L INDEX GLOBAL DEPUIS LES PARTS
#
#  L index global (projet_mandelkraft_index_global.txt) decrit pour chaque
#  monolithe sa partie et ses lignes [START/nom] .. [nom/END]. Apres des
#  fusions massives ou un decalage parts/index, cet outil regenere l index
#  depuis les parts REELLES (les parts sont la reference quand le
#  round-trip passe). Ensuite : valider_corpus.py + valider_roundtrip.py
#  doivent rendre rc=0 tous les deux.
#  Usage : python3 ci/regen_index_global.py [--racine <dossier du depot>]
#  (ascii pur, compatible Python 3.8+, sans dependance externe)

import os
import re
import sys

racine = "."
args = sys.argv[1:]
if "--racine" in args:
    i = args.index("--racine")
    if i + 1 < len(args):
        racine = args[i + 1]
RE_START = re.compile(r"^\[START/(.+)\]$")
RE_END = re.compile(r"^\[(.+)/END\]$")

parts = []
for nom in sorted(os.listdir(racine)):
    m = re.match(r"^projet_mandelkraft_part_(\d+)\.txt$", nom)
    if m:
        parts.append((int(m.group(1)), nom))
parts.sort()

entrees = []
for numero, nom in parts:
    with open(os.path.join(racine, nom), "rb") as f:
        octets = f.read()
    if octets.startswith(b"\xef\xbb\xbf"):
        octets = octets[3:]
    lignes = octets.decode("utf-8").split("\n")
    courant = None
    debut = 0
    for i, ligne in enumerate(lignes):
        l = ligne.rstrip("\r")
        ms = RE_START.match(l)
        me = RE_END.match(l)
        if ms:
            courant = ms.group(1)
            debut = i + 1
        elif me and courant and me.group(1) == courant:
            if not courant.startswith("build_mandelkraft_"):
                courant = None
                continue
            taille = len(("[START/%s]" % courant).encode("utf-8")) + 2
            for j in range(debut, i):
                taille += len(lignes[j - 1].rstrip("\r").encode("utf-8")) + 2
            taille += len(("[%s/END]" % courant).encode("utf-8")) + 2 + 2
            ko = round(taille / 1024.0, 1)
            entrees.append("%s : partie %d, lignes %d a %d, %.1f Ko" % (
                courant, numero, debut, i + 1, ko))
            courant = None

entetes = [
    "=== INDEX GLOBAL DES MONOLITHES (_mandelkraft_fusion v3.4) ===",
    "limite par partie : 3.8 Mo ; decoupage a la frontiere des blocs, aucun monolithe coupe.",
    "",
]
texte = "\r\n".join(entetes + entrees) + "\r\n"
with open(os.path.join(racine, "projet_mandelkraft_index_global.txt"), "wb") as f:
    f.write(b"\xef\xbb\xbf" + texte.encode("utf-8"))
print("index regenere : %d entrees" % len(entrees))

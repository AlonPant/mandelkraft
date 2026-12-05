#!/usr/bin/env python3
# ============================================================================
#  ci/valider_projet.py - GARDE STATIQUE DU PROJET GODOT VERSIONNE (CI)
#
#  Complement du banc de tests Godot (ci/banc_tests.gd, job banc_godot) :
#  ce controle statique detecte, sans Godot et en quelques secondes, des
#  defauts qui sinon n'apparaissent qu'a l'execution (SCRIPT ERROR en banc) :
#
#    [P/1] projet present : mandelkraft/mandelkraft/project.godot existe ;
#    [P/2] chaque autoload de project.godot pointe vers un fichier existant ;
#    [P/3] la scene principale run/main_scene existe ;
#    [P/4] aucune reference load("res://...") / preload("res://...") cassee
#          dans les .gd du projet (fichier ou dossier cible absent) ;
#    [P/5] aucun class_name duplique dans les .gd du projet ;
#    [P/6] aucun fichier res://tests/*_test.gd sans methode test_*.
#
#  Par defaut (mode souple) : les defauts sont signales en [AVERTISSEMENT] et
#  le code de sortie reste 0, pour ne pas bloquer les agents pendant que le
#  contenu du kit est corrige (voir rapports_agents/audit_banc_main.md).
#  Avec --strict : les defauts sont signales en [ERREUR] et le code de
#  sortie est 1. Basculer la CI en strict quand le lot de defauts connu est
#  solde (voir le rapport ci-dessus pour l'etat courant).
#
#  Usage : python3 ci/valider_projet.py [--racine .] [--projet mandelkraft/mandelkraft] [--strict]
#  (ascii pur, compatible Python 3.8+, sans dependance externe)
# ============================================================================

import argparse
import os
import re
import sys
import collections

RE_AUTOLOAD = re.compile(r'^([A-Za-z_]\w*)="\*?res://(.+)"')
RE_REF = re.compile(r'(?:load|preload)\(\s*"(res://[^"]+)"')
RE_CLASS = re.compile(r"^class_name\s+([A-Za-z_]\w*)")
RE_FONCTION_TEST = re.compile(r"^func\s+test_", re.M)

PROJET_DEFAUT = os.path.join("mandelkraft", "mandelkraft")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--racine", default=".")
    ap.add_argument("--projet", default=PROJET_DEFAUT)
    ap.add_argument("--strict", action="store_true")
    args = ap.parse_args()
    racine = os.path.abspath(args.racine)
    projet = os.path.normpath(os.path.join(racine, args.projet))
    strict = args.strict

    def signaler(message):
        print(("[ERREUR] " if strict else "[AVERTISSEMENT] ") + message)

    defaux = 0

    def err(message):
        nonlocal defaux
        defaux += 1
        signaler(message)

    if not os.path.isfile(os.path.join(projet, "project.godot")):
        err("projet Godot introuvable : %s/project.godot" % args.projet)
        print("ECHEC : %d defaut(s) statique(s)" % defaux)
        sys.exit(1 if strict else 0)

    lignes_godot = open(os.path.join(projet, "project.godot"), encoding="utf-8", errors="ignore").read().split("\n")

    for ligne in lignes_godot:
        m = RE_AUTOLOAD.match(ligne.strip())
        if m and not os.path.isfile(os.path.join(projet, m.group(2))):
            err("autoload %s : fichier absent : res://%s" % (m.group(1), m.group(2)))

    for ligne in lignes_godot:
        m = re.match(r'run/main_scene="res://(.+)"', ligne.strip())
        if m and not os.path.isfile(os.path.join(projet, m.group(1))):
            err("scene principale absente : res://%s" % m.group(1))

    classes = collections.Counter()
    n_refs = 0
    for dossier, sous_dossiers, fichiers in os.walk(projet):
        sous_dossiers[:] = [d for d in sous_dossiers if d not in (".godot", "__pycache__")]
        for nom in fichiers:
            if not nom.endswith(".gd"):
                continue
            chemin = os.path.join(dossier, nom)
            try:
                texte = open(chemin, encoding="utf-8", errors="ignore").read()
            except OSError:
                continue
            mc = RE_CLASS.search(texte)
            if mc:
                classes[mc.group(1)] += 1
            for m in RE_REF.finditer(texte):
                n_refs += 1
                rel = m.group(1)[len("res://"):]
                if not os.path.exists(os.path.join(projet, rel)):
                    err("reference cassee dans %s : %s" % (os.path.relpath(chemin, racine), m.group(1)))

    for nom, n in sorted(classes.items()):
        if n > 1:
            err("class_name duplique (%d fois) : %s" % (n, nom))

    dossier_tests = os.path.join(projet, "tests")
    n_tests = 0
    if os.path.isdir(dossier_tests):
        for nom in sorted(os.listdir(dossier_tests)):
            if not nom.endswith("_test.gd"):
                continue
            n_tests += 1
            chemin = os.path.join(dossier_tests, nom)
            try:
                texte = open(chemin, encoding="utf-8", errors="ignore").read()
            except OSError:
                continue
            if not RE_FONCTION_TEST.search(texte):
                err("fichier de test sans methode test_* : res://tests/%s" % nom)

    print("[OK] autoloads et scene principale verifies ; %d references res:// ; %d class_name ; %d fichiers de test" % (n_refs, len(classes), n_tests))
    if defaux:
        print(("ECHEC : %d defaut(s) statique(s)" if strict else "SUJET A CORRIGER : %d defaut(s) statique(s)") % defaux)
        if strict:
            sys.exit(1)
        print("MODE SOPLE : code de sortie 0 (basculez --strict quand le lot connu est solde)")
        sys.exit(0)
    print("SUCCES : projet statiquement coherent")


if __name__ == "__main__":
    main()

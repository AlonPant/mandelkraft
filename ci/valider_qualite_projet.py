#!/usr/bin/env python3
# ============================================================================
#  ci/valider_qualite_projet.py - QUALITE STATIQUE DU PROJET GODOT GENERE
#
#  Complement de ci/valider_projet.py : ce controle vise des defauts que la
#  garde existante ne voit pas, car elle verifie l'existence des fichiers et
#  non leur contenu :
#    [Q1] stubs : fichier d'autoload portant le marqueur "stub du socle", et
#         petits fichiers .gd sous servers/ ou addons/ (moins de 300 octets) ;
#    [Q2] ASCII pur dans les .gd (AGENTS.md, regle 2) ;
#    [Q3] indentation par espaces, alors que le projet utilise des tabulations ;
#    [Q4] operateur := present dans un .gd (regle du projet, meme dans une chaine) ;
#    [Q5] retour chariot isole (CR sans LF), que Godot rejette ;
#    [Q6] fichier .gd vide (AGENTS.md, regle 6).
#
#  Mode souple (par defaut) : constats en [AVERTISSEMENT], code de sortie 0.
#  Mode --strict : constats en [ERREUR], code de sortie 1.
#  Projet absent : code de sortie 2.
#
#  Usage : python3 ci/valider_qualite_projet.py [--racine .] [--projet mandelkraft/mandelkraft] [--strict] [--max 20]
#  (ascii pur, Python 3.8 ou plus, sans dependance externe)
# ============================================================================

import argparse
import os
import re
import sys

SEUIL_PETIT_OCTETS = 300
MARQUEUR_STUB = b"stub du socle"
RE_AUTOLOAD = re.compile(rb'^([A-Za-z_][A-Za-z0-9_]*)="\*?res://([^"]+)"')
RE_CR_ISOLE = re.compile(rb"\r(?!\n)")
RE_NON_ASCII = re.compile(rb"[\x80-\xff]")
DOSSIERS_SERVICES = ("servers", "addons")
LIBELLES = {
    "Q1": "stubs et petits fichiers de service",
    "Q2": "caracteres non ASCII",
    "Q3": "indentation par espaces",
    "Q4": "operateur := interdit",
    "Q5": "retour chariot isole",
    "Q6": "fichiers vides",
}


def fichiers_gd(projet):
    """Chemins absolus des .gd du projet (hors .godot et __pycache__)."""
    for dossier, sous_dossiers, fichiers in os.walk(projet):
        sous_dossiers[:] = sorted(d for d in sous_dossiers if d not in (".godot", "__pycache__"))
        for nom in sorted(fichiers):
            if nom.endswith(".gd"):
                yield os.path.join(dossier, nom)


def numero_ligne(data, position):
    return data.count(b"\n", 0, position) + 1


def analyser(racine, projet):
    """Renvoie les constats : liste de (code, chemin relatif a la racine, detail)."""
    constats = []

    def rel(chemin):
        return os.path.relpath(chemin, racine).replace(os.sep, "/")

    # [Q1] autoloads dont le fichier est un stub (marqueur)
    chemin_godot = os.path.join(projet, "project.godot")
    if os.path.isfile(chemin_godot):
        with open(chemin_godot, "rb") as f:
            lignes = f.read().splitlines()
        for ligne in lignes:
            m = RE_AUTOLOAD.match(ligne.strip())
            if not m:
                continue
            nom = m.group(1).decode("ascii")
            cible = os.path.join(projet, m.group(2).decode("ascii").replace("/", os.sep))
            if not os.path.isfile(cible):
                continue  # absence : traitee par ci/valider_projet.py
            with open(cible, "rb") as f:
                data = f.read()
            if MARQUEUR_STUB in data:
                constats.append(("Q1", rel(cible), "autoload %s : fichier stub (marqueur 'stub du socle')" % nom))

    # [Q1] petits fichiers .gd sous servers/ ou addons/ (possibles stubs)
    deja = set(c[1] for c in constats)
    for gd in fichiers_gd(projet):
        premier = os.path.relpath(gd, projet).replace(os.sep, "/").split("/", 1)[0]
        if premier not in DOSSIERS_SERVICES:
            continue
        taille = os.path.getsize(gd)
        if 0 < taille < SEUIL_PETIT_OCTETS and rel(gd) not in deja:
            constats.append(("Q1", rel(gd), "petit fichier de service (%d o) : possible stub" % taille))

    # [Q2] [Q3] [Q4] [Q5] [Q6] : contenu des .gd
    for gd in fichiers_gd(projet):
        chemin = rel(gd)
        with open(gd, "rb") as f:
            data = f.read()
        if len(data) == 0:
            constats.append(("Q6", chemin, "fichier .gd vide"))
            continue
        m_non_ascii = RE_NON_ASCII.search(data)
        if m_non_ascii:
            constats.append(("Q2", chemin, "caractere non ASCII ligne %d" % numero_ligne(data, m_non_ascii.start())))
        for n, ligne in enumerate(data.split(b"\n"), start=1):
            if ligne.startswith(b" ") and ligne.strip() and not ligne.lstrip().startswith(b"#"):
                constats.append(("Q3", chemin, "indentation par espaces ligne %d" % n))
                break
        pos_walrus = data.find(b":=")
        if pos_walrus >= 0:
            constats.append(("Q4", chemin, "operateur := ligne %d" % numero_ligne(data, pos_walrus)))
        m_cr = RE_CR_ISOLE.search(data)
        if m_cr:
            constats.append(("Q5", chemin, "retour chariot isole ligne %d" % numero_ligne(data, m_cr.start())))
    return constats


def main(argv=None):
    ap = argparse.ArgumentParser(description="Qualite statique du projet Godot genere.")
    ap.add_argument("--racine", default=".")
    ap.add_argument("--projet", default=os.path.join("mandelkraft", "mandelkraft"))
    ap.add_argument("--strict", action="store_true")
    ap.add_argument("--max", type=int, default=20, help="constats affiches par categorie")
    args = ap.parse_args(argv)
    racine = os.path.abspath(args.racine)
    projet = os.path.normpath(os.path.join(racine, args.projet))
    if not os.path.isfile(os.path.join(projet, "project.godot")):
        print("[ERREUR] projet Godot introuvable : %s/project.godot" % args.projet)
        return 2
    constats = analyser(racine, projet)
    if not constats:
        print("[OK] aucune anomalie de qualite statique dans %s" % args.projet)
        return 0
    marque = "[ERREUR] " if args.strict else "[AVERTISSEMENT] "
    for code in sorted(LIBELLES):
        liste = [c for c in constats if c[0] == code]
        if not liste:
            continue
        print("%s[%s] %s : %d constat(s)" % (marque, code, LIBELLES[code], len(liste)))
        for _, chemin, detail in liste[:max(args.max, 0)]:
            print("    %s : %s" % (chemin, detail))
        if len(liste) > args.max:
            print("    ... %d constat(s) supplementaire(s) non affiches (--max)" % (len(liste) - args.max))
    if args.strict:
        print("ECHEC : %d constat(s) de qualite" % len(constats))
        return 1
    print("MODE SOUPLE : %d constat(s), code de sortie 0 (utiliser --strict pour bloquer)" % len(constats))
    return 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
# ============================================================================
#  ci/balayer_secrets.py - BALAYAGE DES SECRETS (CI)
#
#  Detecte les jetons et cles privees oublies dans les fichiers textes du
#  depot (haute signalisation : formats de jetons reconnus, cles privees).
#  Le registre multi-comptes IA ne stocke que des NOMS de variables
#  d'environnement : aucun jeton ne doit donc jamais apparaitre ici.
#
#  Sortie : 0 = aucun secret detecte ; 1 = au moins un soupcon (lignes
#  [SECRET]) ; 2 = erreur d'execution.
#  Usage : python3 ci/balayer_secrets.py [--racine <dossier du depot>]
#  (ascii pur, Python 3.8+, stdlib seule)
# ============================================================================

import argparse
import os
import re
import sys

TAILLE_MAX = 5 * 1024 * 1024
EXTENSIONS_TEXTES = {
    ".ps1", ".gd", ".md", ".txt", ".json", ".yml", ".yaml", ".cfg", ".bat",
    ".py", ".tscn", ".godot", ".sh", ".js", ".toml", ".ini", ".env",
}

MOTIFS = [
    ("jeton GitHub (ghp_)", re.compile(r"ghp_[A-Za-z0-9]{36}")),
    ("jeton application GitHub", re.compile(r"github_pat_[A-Za-z0-9_]{22,}")),
    ("jeton OAuth GitHub", re.compile(r"gh[ousr]_[A-Za-z0-9]{36}")),
    ("cle API Anthropic", re.compile(r"sk-ant-[A-Za-z0-9_-]{20,}")),
    ("cle API OpenAI", re.compile(r"sk-(proj-)?[A-Za-z0-9_-]{40,}")),
    ("cle AWS", re.compile(r"AKIA[0-9A-Z]{16}")),
    ("cle Google", re.compile(r"AIza[0-9A-Za-z_\-]{35}")),
    ("jeton Slack", re.compile(r"xox[abprs]-[A-Za-z0-9\-]{10,}")),
    ("cle privee", re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----")),
]


def est_texte_souhaite(chemin):
    if os.path.getsize(chemin) > TAILLE_MAX:
        return False
    return os.path.splitext(chemin)[1].lower() in EXTENSIONS_TEXTES


def masquer(extrait):
    if len(extrait) > 12:
        return extrait[:8] + "..." + extrait[-4:]
    return extrait[:4] + "..."


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--racine", default=".")
    args = ap.parse_args()
    racine = os.path.abspath(args.racine)
    soupcons = 0

    for dossier, sous_dossiers, fichiers in os.walk(racine):
        sous_dossiers[:] = [d for d in sous_dossiers if d not in (".git", "node_modules", "__pycache__")]
        for nom in fichiers:
            chemin = os.path.join(dossier, nom)
            if not est_texte_souhaite(chemin):
                continue
            try:
                with open(chemin, "r", encoding="utf-8", errors="ignore") as f:
                    for numero, ligne in enumerate(f, 1):
                        for libelle, motif in MOTIFS:
                            m = motif.search(ligne)
                            if m:
                                soupcons += 1
                                print("[SECRET] %s ligne %d : %s (%s)" % (
                                    os.path.relpath(chemin, racine), numero,
                                    libelle, masquer(m.group(0))))
            except OSError as e:
                print("[AVERTISSEMENT] fichier illisible : %s (%s)" % (chemin, e))

    if soupcons:
        print("ECHEC : %d secret(s) soupconne(s) dans le depot" % soupcons)
        sys.exit(1)
    print("SUCCES : aucun secret detecte")


if __name__ == "__main__":
    main()

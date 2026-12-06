#!/usr/bin/env python3
"""Compile chaque script .gd du projet Godot avec Godot 4.7 (headless, --check-only).

Informatif par defaut : le rapport JSON liste les scripts en echec. Les autoloads
du projet (section [autoload] de project.godot) sont reperes a part ; avec
--autoloads-bloquants, un autoload en echec rend le code de sortie non nul.
"""
import argparse
import concurrent.futures as cf
import json
import os
import re
import subprocess
import sys


def autoloads(projet):
    chemin = os.path.join(projet, "project.godot")
    trouves = set()
    if not os.path.isfile(chemin):
        return trouves
    dans = False
    with open(chemin, encoding="utf-8", errors="replace") as f:
        for ligne in f:
            ligne = ligne.strip()
            if ligne.startswith("["):
                dans = ligne == "[autoload]"
                continue
            if dans:
                m = re.search(r'res://([^"]+\.gd)', ligne)
                if m:
                    trouves.add(m.group(1))
    return trouves


def compiler(godot, projet, rel):
    try:
        p = subprocess.run(
            [godot, "--headless", "--path", projet, "--check-only", "--script", "res://" + rel],
            capture_output=True, text=True, timeout=120)
    except subprocess.TimeoutExpired:
        return rel, -1, "timeout"
    erreur = ""
    for ligne in ((p.stdout or "") + (p.stderr or "")).splitlines():
        if "Parse Error" in ligne or "SCRIPT ERROR" in ligne:
            erreur = ligne.strip()[:300]
            break
    return rel, p.returncode, erreur


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--godot", required=True, help="chemin du binaire Godot 4.7")
    ap.add_argument("--projet", required=True, help="dossier du projet (contient project.godot)")
    ap.add_argument("--workers", type=int, default=4)
    ap.add_argument("--limite", type=int, default=0, help="0 = tous les scripts (test local)")
    ap.add_argument("--rapport", default="compilation_gdscript.json")
    ap.add_argument("--autoloads-bloquants", action="store_true")
    args = ap.parse_args()

    projet = os.path.abspath(args.projet)
    scripts = []
    for dp, _dn, fn in os.walk(projet):
        for nom in fn:
            if nom.endswith(".gd"):
                scripts.append(os.path.relpath(os.path.join(dp, nom), projet).replace(os.sep, "/"))
    scripts.sort()
    if args.limite > 0:
        scripts = scripts[:args.limite]
    auto = autoloads(projet)

    with cf.ThreadPoolExecutor(max_workers=args.workers) as pool:
        resultats = [
            {"script": rel, "compile": rc == 0, "code": rc, "erreur": err, "autoload": rel in auto}
            for rel, rc, err in pool.map(lambda r: compiler(args.godot, projet, r), scripts)
        ]
    echecs = [r for r in resultats if not r["compile"]]
    echecs_auto = [r for r in echecs if r["autoload"]]
    rapport = {
        "total": len(resultats),
        "compilent": len(resultats) - len(echecs),
        "echecs": len(echecs),
        "autoloads_en_echec": len(echecs_auto),
        "scripts": resultats,
    }
    with open(args.rapport, "w", encoding="utf-8") as f:
        json.dump(rapport, f, ensure_ascii=True, indent=1)

    print("COMPILATION GDSCRIPT : %d/%d compilent, %d en echec, %d autoload(s) en echec"
          % (rapport["compilent"], rapport["total"], len(echecs), len(echecs_auto)))
    for r in echecs[:20]:
        print("  ECHEC %s : %s" % (r["script"], r["erreur"] or "code %d" % r["code"]))
    if len(echecs) > 20:
        print("  ... %d autre(s) dans %s" % (len(echecs) - 20, args.rapport))
    return 1 if (args.autoloads_bloquants and echecs_auto) else 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
# ============================================================================
#  ci/corriger_gdscript.py - CORRECTEUR MECANIQUE DU GDSCRIPT DES MONOLITHES
#
#  Corrige, dans le GDScript genere par les monolithes build_mandelkraft_*.ps1
#  (here-strings @' '@ et @" "@ contenant extends / class_name / func), des
#  defauts reproductibles releves par une compilation Godot 4.7 headless :
#
#    [G1] String(x)            -> str(x)      (regle projet : pas de String(Variant))
#    [G2] celage / raport      -> calage / rapport (fautes de frappe du generateur)
#    [G3] if/elif/while sans ':' final (ligne simple, bloc indente en dessous)
#    [G4] appel _h_X_<op>() jamais defini (set, sync, plan...) -> _h_X_run()
#    [G5] TESTS_DE_BASE : identifiants nus -> chaines entre guillemets
#    [G6] appel direct d'une methode gardee par has_method -> call("nom")
#    [G7] "{, " parasite dans un litteral de dictionnaire
#    [G8] "kit": nom / chemin d'etat avec 'nom' non declare -> constante NOM
#
#  Regles de conception (AGENTS.md) :
#    - la source de verite est le monolithe : chaque correction est rejouee a
#      l'identique dans le bloc de la part ; un kit dont le bloc diverge du
#      monolithe est SAUTE et signale (jamais de demi-correction) ;
#    - aucune correction ne change le nombre de lignes : les plages de
#      l'index global ne bougent pas ; l'index n'est pas modifie ;
#    - idempotent : une seconde execution ne change rien ;
#    - ascii pur, Python 3.8+, aucune dependance.
#
#  Usage : python3 ci/corriger_gdscript.py [--racine <depot>] [--appliquer]
#  Sans --appliquer : simulation (compte seulement). Code retour 0 si OK.
#  Verifier ensuite : ci/valider_roundtrip.py et ci/balayer_secrets.py.
# ============================================================================

import argparse
import bisect
import glob
import os
import re
import sys

RE_START = re.compile(r"^\[START/(build_mandelkraft_[^\]]+\.ps1)\]\r\n", re.M)
RE_HS = re.compile(r"(@'\r?\n)(.*?)(\r?\n'@)|(@\"\r?\n)(.*?)(\r?\n\"@)", re.S)
RE_STRING = re.compile(r"(?<![A-Za-z0-9_.])String\(")
RE_IDENT = r"(?<![A-Za-z0-9_])%s(?![A-Za-z0-9_])"


def _equilibre(s):
    return (s.count("(") == s.count(")") and s.count("[") == s.count("]")
            and s.count("{") == s.count("}"))


def _g1_g2(g):
    g = RE_STRING.sub("str(", g)
    g = re.sub(RE_IDENT % "celage", "calage", g)
    g = re.sub(RE_IDENT % "raport", "rapport", g)
    return g


def _g3(g):
    lignes = g.split("\n")
    sortie = []
    for i, l in enumerate(lignes):
        m = re.match(r"^(\t*)(if|elif|while)\s+\S", l)
        if (m and not l.rstrip().endswith(":") and "#" not in l and _equilibre(l)
                and not re.search(r"(\band|\bor|,|\\|\+|-|\*|/)\s*$", l.rstrip())):
            suivante = next((x for x in lignes[i + 1:] if x.strip()), "")
            n_ind = len(suivante) - len(suivante.lstrip("\t"))
            if n_ind == len(m.group(1)) + 1:
                l = l.rstrip() + ":"
        sortie.append(l)
    return "\n".join(sortie)


def _g4(g):
    prefixes = set(re.findall(r"(_h_[A-Za-z0-9_]+?)_(?!run\b|report\b)[a-z]+\(", g))
    for p in prefixes:
        if ("func " + p + "_run(") not in g:
            continue
        for op in set(re.findall(re.escape(p) + r"_([a-z]+)\(", g)):
            if op not in ("run", "report") and ("func " + p + "_" + op + "(") not in g:
                g = g.replace(p + "_" + op + "(", p + "_run(")
    return g


def _g5(g):
    def citer(m):
        items = re.split(r",\s*", m.group(2))
        items = [('"' + i + '"') if re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", i)
                 and i not in ("true", "false", "null") else i for i in items]
        return m.group(1) + ", ".join(items) + "]"
    return re.sub(r"(?m)^(const TESTS_DE_BASE: Array = \[)([^\]\n]*)\]", citer, g)


def _g6(g):
    return re.sub(r'(?m)^(\t+if has_method\("([A-Za-z_][A-Za-z0-9_]*)"\):\n\t+)\2\(\)[ \t]*$',
                  lambda m: m.group(1) + 'call("' + m.group(2) + '")', g)


def _g7(g):
    return re.sub(r"\{,[ \t]*", "{", g)


def _g8(g):
    lignes = g.split("\n")
    sortie = list(lignes)
    debuts = [i for i, l in enumerate(lignes) if re.match(r"^(?:_T_)*func ", l)]
    for i, l in enumerate(lignes):
        if '"kit": nom' not in l:
            continue
        k = bisect.bisect_right(debuts, i) - 1
        a = debuts[k] if k >= 0 else 0
        b = debuts[k + 1] if k + 1 < len(debuts) else len(lignes)
        portee = "\n".join(lignes[a:b]).replace('"nom":', "")
        if re.search(r"(?<![A-Za-z0-9_])(var nom\b|nom:)", portee) or re.search(r"\(.*\bnom\b\s*:", lignes[a]):
            continue
        sortie[i] = re.sub(r'"kit": nom(?![A-Za-z0-9_])', '"kit": NOM', l)
    res = "\n".join(sortie)
    return re.sub(r'(user://mandelkrafter/" \+ )nom( \+ "\.json")', r"\1NOM\2", res)


REGLES = [_g1_g2, _g3, _g4, _g5, _g6, _g7, _g8]


def corriger_gd(g):
    for regle in REGLES:
        g = regle(g)
    return g


def corriger_texte(texte):
    """Applique les regles au seul GDScript des here-strings d'un monolithe ou d'un bloc."""
    def rep(m):
        if m.group(1):
            a, g, z = m.group(1), m.group(2), m.group(3)
        else:
            a, g, z = m.group(4), m.group(5), m.group(6)
        if "extends " in g or "class_name" in g or "func " in g:
            crlf = "\r\n" in g
            g2 = corriger_gd(g.replace("\r\n", "\n"))
            g = g2.replace("\n", "\r\n") if crlf else g2
        return a + g + z
    return RE_HS.sub(rep, texte)


def _norm(s):
    return s.replace("\r\n", "\n").rstrip("\n")


def main():
    ap = argparse.ArgumentParser(description="Correcteur mecanique du GDScript des monolithes")
    ap.add_argument("--racine", default=".", help="racine du depot")
    ap.add_argument("--appliquer", action="store_true", help="ecrit les corrections (sinon simulation)")
    a = ap.parse_args()
    racine = os.path.abspath(a.racine)
    kit = os.path.join(racine, "mandelkraft")
    parts = glob.glob(os.path.join(racine, "projet_mandelkraft_part_*.txt"))
    if not parts or not os.path.isdir(kit):
        print("[ERREUR] depot introuvable : parts ou mandelkraft/ absents dans " + racine)
        return 2

    modifies, sautes, deja_ok = [], [], 0
    plan = {}  # nom -> (nouveau_texte_monolithe)
    for nom in sorted(os.listdir(kit)):
        if not (nom.startswith("build_mandelkraft_") and nom.endswith(".ps1")):
            continue
        with open(os.path.join(kit, nom), "rb") as f:
            brut = f.read().decode("utf-8")
        neuf = corriger_texte(brut)
        if neuf == brut:
            deja_ok += 1
        else:
            plan[nom] = (brut, neuf)

    # parties : remplace chaque bloc concerne, a condition qu'il soit identique au monolithe
    en_part = set()
    for p in sorted(parts):
        with open(p, "rb") as f:
            brut = f.read()
        bom = brut.startswith(b"\xef\xbb\xbf")
        d = brut.decode("utf-8-sig")
        sortie, pos, change = [], 0, False
        for m in RE_START.finditer(d):
            nom = m.group(1)
            fin = "[" + nom + "/END]"
            e = d.find(fin, m.end())
            if nom not in plan or e < 0:
                continue
            corps = d[m.end():e]
            ancien, neuf = plan[nom]
            if _norm(corps) != _norm(ancien):
                sautes.append(nom)
                continue
            nc = corriger_texte(corps)
            sortie.append(d[pos:m.end()])
            sortie.append(nc)
            pos = e
            change = True
            en_part.add(nom)
        if change and a.appliquer:
            sortie.append(d[pos:])
            with open(p, "wb") as f:
                f.write((b"\xef\xbb\xbf" if bom else b"") + "".join(sortie).encode("utf-8"))

    for nom, (ancien, neuf) in sorted(plan.items()):
        if nom in sautes or nom not in en_part:
            if nom not in sautes:
                sautes.append(nom)
            continue
        if a.appliquer:
            with open(os.path.join(kit, nom), "wb") as f:
                f.write(neuf.encode("utf-8"))
        modifies.append(nom)

    mode = "APPLIQUE" if a.appliquer else "SIMULATION"
    print("[%s] monolithes corriges : %d ; deja conformes : %d ; sautes (bloc divergent ou absent) : %d"
          % (mode, len(modifies), deja_ok, len(sautes)))
    for nom in sautes[:20]:
        print("  [SAUTE] " + nom)
    return 0


if __name__ == "__main__":
    sys.exit(main())

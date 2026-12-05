#!/usr/bin/env python3
# ============================================================================
#  outils/simuler_installation.py - SIMULATEUR D'INSTALLATION MANDELKRAFT
#
#  Reproduit en Python, sans PowerShell, ce que fait _install_mandelkraft.ps1 :
#  il execute le socle build_mandelkraft_base.ps1 puis TOUS les
#  build_mandelkraft_*.ps1 (ordre alphabetique), en appliquant exactement la
#  semantique des deux fonctions d'ecriture :
#    - Write-FileUtf8      : n'ecrit JAMAIS un fichier existant ;
#    - Write-FileUtf8Kraft : ecrit toujours, puis relit et compare.
#  Les monolithes sont analyses statiquement (here-strings @'...'@ et
#  @"..."@, scalaires, Join-Path, tableaux, tables et boucles foreach
#  simples) et les fichiers sont produits dans l'arborescence cible :
#    - chemins relatifs cibles par Write-FileUtf8      -> dossier projet ;
#    - chemins cibles par Write-FileUtf8Kraft          -> selon $Racine
#      ($PSScriptRoot = kit, Join-Path $PSScriptRoot "mandelkraft" = projet).
#
#  Limite documentee : les scenes .tscn de scenes_generated sont produites a
#  l'execution par les modules scnegen DANS Godot (res://), elles ne sont pas
#  simulables hors Godot ; le rapport les signale.
#
#  Sortie : 0 = simulation terminee ; 1 = kit ou socle introuvable.
#  Usage :
#    python3 outils/simuler_installation.py [--racine .] [--kit mandelkraft]
#        [--sortie mandelkraft/mandelkraft] [--purger]
#  (ascii pur, compatible Python 3.8+, sans dependance externe)
# ============================================================================

import argparse
import os
import re
import shutil
import sys
from collections import Counter

RE_HERESTRING = re.compile(r"^\s*(?:\[[A-Za-z_][\w\.\[\]]*\])?\s*\$([A-Za-z_][A-Za-z0-9_]*)\s*=\s*@([\'\"])\s*$")
RE_SCALAIRE = re.compile(r"^\s*(?:\[[A-Za-z_][\w\.\[\]]*\])?\s*\$([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.+?)\s*$")
RE_CALL = re.compile(r"Write-FileUtf8(Kraft)?\s+([^\n]+)")
RE_WRITEALL = re.compile(r"\[System\.IO\.File\]::WriteAllText\(\s*(\$[A-Za-z_][A-Za-z0-9_]*|\"[^\"]*\")\s*,\s*(\$[A-Za-z_][A-Za-z0-9_]*|\"[^\"]*\")")
RE_VAR = re.compile(r"^\$([A-Za-z_][A-Za-z0-9_]*)$")
RE_DOLLAR = re.compile(r"\$([A-Za-z_][A-Za-z0-9_]*)")


def decouper_arguments(texte):
    """decoupe une liste d'arguments PowerShell respectant guillemets et parens"""
    morceaux = []
    courant = ""
    guillemet = ""
    profondeur = 0
    for c in texte:
        if guillemet:
            courant += c
            if c == guillemet:
                guillemet = ""
            continue
        if c in "\"'":
            guillemet = c
            courant += c
            continue
        if c == "(":
            profondeur += 1
        elif c == ")":
            profondeur -= 1
        if c == " " and profondeur == 0:
            if courant.strip():
                morceaux.append(courant.strip())
            courant = ""
            continue
        courant += c
    if courant.strip():
        morceaux.append(courant.strip())
    return morceaux


def convertir_gd_marque(brut):
    nettoye = brut.strip("\r\n")
    lignes = []
    for ligne in nettoye.split("\n"):
        if ligne.startswith("_T_"):
            ligne = ligne[3:]
        lignes.append(ligne.replace("_T_", "\t"))
    return "\n".join(lignes) + "\n"


def desescape(texte):
    return (texte.replace("`r", "").replace("`n", "\n").replace("`t", "\t")
            .replace("`\"", "\"").replace("\"\"", "\"").replace("`'", "'"))


class Simulateur:
    def __init__(self, racine, kit_rel, sortie_rel):
        self.racine = os.path.abspath(racine)
        self.kit = os.path.join(self.racine, kit_rel)
        self.projet = os.path.join(self.racine, sortie_rel)
        self.stats = Counter()
        self.alertes = []
        self.non_resolus = []

    def alerte(self, message):
        self.alertes.append(message)
        self.stats["alertes"] += 1

    # ------------------------------------------------------------------
    # resolution d'expressions PowerShell simples (cotes, Join-Path, vars)
    # ------------------------------------------------------------------
    def resoudre_expr(self, expr, env, contexte):
        expr = self.normaliser_parens(expr.strip())
        while expr.startswith("(") and expr.endswith(")") and self.parentheses_equilibrees(expr):
            interieur = expr[1:-1].strip()
            if "Join-Path" in interieur or "+" in interieur or interieur.startswith("$") or interieur.startswith('"') or interieur.startswith("'"):
                expr = interieur
            else:
                break
        if expr == "$PSScriptRoot":
            return "@KIT@"
        if expr == "Get-RacineProjet":
            return "@KIT@/mandelkraft"
        if len(expr) >= 2 and expr[0] in "\"'" and expr[-1] == expr[0] and expr.count(expr[0]) == 2:
            if expr[0] == '"':
                valeur = desescape(expr[1:-1])
                if "$" in valeur:
                    valeur = self.interpoler_powershell(valeur, env)
                return valeur
            return expr[1:-1].replace("''", "'")
        if RE_VAR.match(expr):
            return env.get(expr[1:])
        if expr.startswith("Join-Path"):
            morceaux = decouper_arguments(expr[9:])
            vals = []
            for morceau in morceaux:
                v = self.resoudre_expr(morceau, env, contexte)
                if v is None:
                    return None
                vals.append(v)
            if not vals:
                return None
            racines = [k for k, v in enumerate(vals)
                       if isinstance(v, str) and (v.startswith("@KIT@") or v.startswith("@PROJET@"))]
            if len(vals) > 1 and racines:
                k = racines[-1]
                return "/".join(v.replace("\\", "/").strip("/") for v in vals[k:] if v != "")
            return "/".join(v.replace("\\", "/").strip("/") for v in vals if v != "")
        if "+" in expr:
            morceaux = self.split_plus(expr)
            if morceaux is not None:
                vals = []
                for morceau in morceaux:
                    v = self.resoudre_expr(morceau, env, contexte)
                    if v is None or not isinstance(v, str):
                        return None
                    vals.append(v)
                return "".join(vals)
        mh = re.match(r"^\$([A-Za-z_][A-Za-z0-9_]*)\[\$([A-Za-z_][A-Za-z0-9_]*)\]$", expr)
        if mh:
            table = env.get("__hashtables__", {}).get(mh.group(1))
            cle = env.get(mh.group(2))
            if isinstance(table, dict) and cle in table:
                return table[cle]
        return None

    # ------------------------------------------------------------------
    # interpolation des variables dans une chaine double-quotee PowerShell
    # ------------------------------------------------------------------
    def interpoler_powershell(self, valeur, env):
        if "$(" in valeur:
            return None
        def remplacer(m):
            nom = m.group(1)
            v = env.get(nom)
            if not isinstance(v, str):
                raise KeyError(nom)
            return v
        try:
            return re.sub(r"\$([A-Za-z_][A-Za-z0-9_]*)", remplacer, valeur)
        except KeyError:
            return None

    def split_plus(self, expr):
        morceaux = []
        courant = ""
        guillemet = ""
        profondeur = 0
        for c in expr:
            if guillemet:
                courant += c
                if c == guillemet:
                    guillemet = ""
                continue
            if c in "\"'":
                guillemet = c
                courant += c
                continue
            if c == "(":
                profondeur += 1
            elif c == ")":
                profondeur -= 1
            if c == "+" and profondeur == 0:
                if courant.strip() == "":
                    return None
                morceaux.append(courant.strip())
                courant = ""
                continue
            courant += c
        if courant.strip():
            morceaux.append(courant.strip())
        if len(morceaux) < 2:
            return None
        return morceaux

    def normaliser_parens(self, expr):
        while expr.count(")") > expr.count("(") and expr.endswith(")"):
            expr = expr[:-1].rstrip()
        while expr.count("(") > expr.count(")") and expr.startswith("("):
            expr = expr[1:].lstrip()
        return expr

    def parentheses_equilibrees(self, expr):
        prof = 0
        for c in expr:
            if c == "(":
                prof += 1
            elif c == ")":
                prof -= 1
        return prof == 0

    # ------------------------------------------------------------------
    # evaluation du contenu d'un appel d'ecriture
    # ------------------------------------------------------------------
    def evaluer_contenu(self, expr, env, herestrings, contexte, tableaux=None):
        expr = self.normaliser_parens(expr.strip())
        if self.split_plus(expr) is not None:
            return self.evaluer_concat(expr, env, herestrings, contexte, tableaux)
        if expr.startswith("(") and expr.endswith(")") and self.parentheses_equilibrees(expr) and self.cloquant(expr):
            interieur = expr[1:-1].strip()
            if "+ " in interieur or " +" in interieur or interieur.endswith("+"):
                return self.evaluer_concat(interieur, env, herestrings, contexte, tableaux)
            if " -join " in interieur:
                tableau, separateur = interieur.split(" -join ", 1)
                tv, ok1 = self.evaluer_contenu(tableau, env, herestrings, contexte, tableaux)
                sv, ok2 = self.evaluer_contenu(separateur, env, herestrings, contexte, tableaux)
                if ok1 and ok2 and isinstance(sv, str):
                    if isinstance(tv, list):
                        return sv.join(tv), True
                    if isinstance(tv, str):
                        return tv, True
                return None, False
            expr = interieur
        mconv = re.match(r"^Convert-GdMarque\s+\$([A-Za-z_][A-Za-z0-9_]*)$", expr)
        if mconv:
            source, ok = self.evaluer_contenu("$" + mconv.group(1), env, herestrings, contexte, tableaux)
            if ok and isinstance(source, str):
                return convertir_gd_marque(source), True
            return None, False
        if RE_VAR.match(expr):
            nom = expr[1:]
            if nom in herestrings:
                brut, brut_quoted = herestrings[nom], nom in self.here_quoted
                if brut_quoted:
                    brut = self.interpoler(brut, env, {k: v for k, v in herestrings.items()})
                return brut, True
            if tableaux is not None and nom in tableaux:
                return tableaux[nom], True
            if nom in env and isinstance(env[nom], (str, list)):
                return env[nom], True
            return None, False
        if len(expr) >= 2 and expr[0] in "\"'" and expr[-1] == expr[0]:
            if expr[0] == '"':
                valeur = desescape(expr[1:-1])
                if "$" in valeur:
                    valeur = self.interpoler_powershell(valeur, env)
                    if valeur is None:
                        return None, False
                return valeur, True

        return None, False

    def cloquant(self, expr):
        prof = 0
        for j, c in enumerate(expr):
            if c == "(":
                prof += 1
            elif c == ")":
                prof -= 1
                if prof == 0:
                    return j == len(expr) - 1
        return False

    def evaluer_concat(self, texte, env, herestrings, contexte, tableaux=None):
        morceaux = decouper_arguments(texte)
        resultat = ""
        for morceau in morceaux:
            if morceau == "+":
                continue
            v, ok = self.evaluer_contenu(morceau, env, herestrings, contexte, tableaux)
            if not ok or not isinstance(v, str):
                return None, False
            resultat += v
        return resultat, True

    # ------------------------------------------------------------------
    # analyse d'un monolithe
    # ------------------------------------------------------------------
    def analyser(self, chemin_ps, nom_ps):
        try:
            texte = open(chemin_ps, "rb").read().decode("utf-8")
        except UnicodeDecodeError:
            texte = open(chemin_ps, "rb").read().decode("cp1252", errors="replace")
        texte = texte.replace("\r\n", "\n")
        lignes = texte.split("\n")
        env = {}
        hashtables = {}
        env["__hashtables__"] = hashtables
        self.here_quoted = set()
        herestrings = {}
        tableaux = {}
        i = 0
        n = len(lignes)
        while i < n:
            ligne = lignes[i]
            hm = RE_HERESTRING.match(ligne)
            if hm:
                nom, guillemet = hm.group(1), hm.group(2)
                corps = []
                fin = "'@" if guillemet == "'" else '"@'
                i += 1
                while i < n and lignes[i].strip() != fin:
                    corps.append(lignes[i])
                    i += 1
                contenu = "\n".join(corps) + "\n"
                if guillemet == '"':
                    contenu = self.interpoler(contenu, env, herestrings)
                herestrings[nom] = contenu
                i += 1
                continue
            hm2 = re.match(r"^\s*\$([A-Za-z_][A-Za-z0-9_]*)\s*=\s*@\{", ligne)
            if hm2:
                nom = hm2.group(1)
                prof = ligne.count("{") - ligne.count("}")
                bloc = [ligne]
                while prof > 0 and i + 1 < n:
                    i += 1
                    bloc.append(lignes[i])
                    prof += lignes[i].count("{") - lignes[i].count("}")
                hashtables[nom] = self.parser_hashtable("\n".join(bloc))
                i += 1
                continue
            hm3 = re.match(r"^\s*\$([A-Za-z_][A-Za-z0-9_]*)\s*=\s*@\(", ligne)
            if hm3:
                nom = hm3.group(1)
                bloc = ligne
                while (bloc.count("(") > bloc.count(")") or bloc.rstrip().endswith(",") or
                       (not bloc.rstrip().endswith(")") and i + 1 < n and
                        not re.search(r"\)\s*$", bloc))) and i + 1 < n:
                    i += 1
                    bloc += " " + lignes[i].strip()
                elements = [e.strip() for e in bloc[bloc.index("(") + 1:bloc.rindex(")")].split(",") if e.strip()]
                vals = []
                ok = True
                for e in elements:
                    v, ok2 = self.evaluer_contenu(e, env, herestrings, nom_ps)
                    if not ok2 or not isinstance(v, str):
                        ok = False
                        break
                    vals.append(v)
                if ok:
                    tableaux[nom] = vals
                i += 1
                continue
            plus_egal = re.match(r"^\s*\$([A-Za-z_][A-Za-z0-9_]*)\s*\+=\s*(.+?)\s*$", ligne)
            if plus_egal and "@'" not in ligne and '@"' not in ligne:
                nom, expr = plus_egal.group(1), plus_egal.group(2)
                v, ok = self.evaluer_contenu(expr, env, herestrings, nom_ps) if False else (None, False)
                if len(expr) >= 2 and expr[0] in "\"'" and expr[-1] == expr[0]:
                    v = desescape(expr[1:-1]) if expr[0] == '"' else expr[1:-1]
                    ok = True
                elif RE_VAR.match(expr) and expr[1:] in herestrings:
                    v, ok = herestrings[expr[1:]], True
                elif RE_VAR.match(expr) and expr[1:] in env:
                    v, ok = env[expr[1:]], True
                if ok:
                    tableaux.setdefault(nom, [])
                    if isinstance(v, str):
                        tableaux[nom].append(v)
                i += 1
                continue
            sm = RE_SCALAIRE.match(ligne)
            if sm and "@'" not in ligne and '@"' not in ligne and "@{" not in ligne and "@(" not in ligne:
                nom, expr = sm.group(1), sm.group(2)
                v, ok = self.evaluer_contenu(expr, env, herestrings, nom_ps, tableaux)
                if not ok:
                    v = self.resoudre_expr(expr, env, nom_ps)
                    ok = v is not None
                if ok and v is not None:
                    env[nom] = v
            i += 1

        if "Racine" in env:
            racine = env["Racine"]
        else:
            racine = "@PROJET@"
        cible = env.get("RepCible", "@PROJET@")

        texte2 = "\n".join(lignes)
        texte2 = self.retirer_foreach(texte2)
        self.traiter_foreach(texte, env, herestrings, hashtables, racine, cible, nom_ps)
        for m in RE_CALL.finditer(texte2):
            kraft = bool(m.group(1))
            args = m.group(2).strip()
            if args.startswith("{"):
                continue
            self.traiter_appel(args, kraft, env, herestrings, tableaux, racine, cible, nom_ps, hashtables)
        for m in RE_WRITEALL.finditer(texte2):
            chemin_val = self.resoudre_expr(m.group(1), env, nom_ps)
            contenu_val = self.resoudre_expr(m.group(2), env, nom_ps)
            if chemin_val is None or contenu_val is None:
                continue
            if not isinstance(contenu_val, str) or not contenu_val.strip():
                continue
            if "$" in chemin_val:
                continue
            self.ecrire_fichier(self.chemin_absolu(cible, chemin_val), contenu_val, True)
        self.stats["monolithes_traites"] += 1

    def retirer_foreach(self, texte):
        sorties = []
        curseur = 0
        for m in re.finditer(r"foreach \(\$[A-Za-z_][A-Za-z0-9_]* in \$[A-Za-z_][A-Za-z0-9_]*\.Keys\) \{", texte):
            prof = 0
            debut = m.end() - 1
            fin = -1
            for j in range(debut, len(texte)):
                if texte[j] == "{":
                    prof += 1
                elif texte[j] == "}":
                    prof -= 1
                    if prof == 0:
                        fin = j
                        break
            if fin < 0:
                continue
            sorties.append(texte[curseur:m.start()])
            sorties.append("\n" * (fin - m.start() + 1))
            curseur = fin + 1
        sorties.append(texte[curseur:])
        return "".join(sorties)

    def traiter_foreach(self, texte, env, herestrings, hashtables, racine, cible, nom_ps):
        for m in re.finditer(r"foreach \(\$([A-Za-z_][A-Za-z0-9_]*) in \$([A-Za-z_][A-Za-z0-9_]*)\.Keys\) \{", texte):
            var, table_nom = m.group(1), m.group(2)
            table = hashtables.get(table_nom)
            if not isinstance(table, dict) or not table:
                continue
            prof = 0
            debut = m.end() - 1
            fin = -1
            for j in range(debut, len(texte)):
                if texte[j] == "{":
                    prof += 1
                elif texte[j] == "}":
                    prof -= 1
                    if prof == 0:
                        fin = j
                        break
            if fin < 0:
                continue
            corps = texte[debut + 1:fin]
            env2 = dict(env)
            env2["__hashtables__"] = hashtables
            for cle, valeur in table.items():
                env3 = dict(env2)
                env3[var] = cle
                motif = "\\$(\\w+)\\s*=\\s*\\[string\\]\\$" + table_nom + "\\[\\$" + var + "\\]"
                hm3 = re.search(motif, corps)
                if hm3:
                    env3[hm3.group(1)] = valeur
                for mc in RE_CALL.finditer(corps):
                    kraft = bool(mc.group(1))
                    args = mc.group(2).strip()
                    if args.startswith("{"):
                        continue
                    self.traiter_appel(args, kraft, env3, herestrings, {}, racine, cible, nom_ps, hashtables)

    def parser_hashtable(self, bloc):
        entrees = {}
        corps = re.sub(r"^\s*\$\w+\s*=\s*@\{", "", bloc)
        corps = corps.rstrip()
        if corps.endswith("}"):
            corps = corps[:-1]
        for paire in re.findall(r'"([^"]+)"\s*=\s*"([^"]*)"', corps):
            entrees[paire[0]] = paire[1]
        return entrees

    def interpoler(self, contenu, env, herestrings):
        def remplacer(m):
            nom = m.group(1)
            if nom in env and isinstance(env[nom], str):
                return env[nom]
            if nom in herestrings:
                return herestrings[nom]
            return m.group(0)
        contenu = re.sub(r"\$\(([A-Za-z_][A-Za-z0-9_]*)\)", remplacer, contenu)
        contenu = RE_DOLLAR.sub(remplacer, contenu)
        return contenu

    # ------------------------------------------------------------------
    # resolution du chemin + ecriture
    # ------------------------------------------------------------------
    def chemin_absolu(self, cible_base, chemin):
        ch = chemin.replace("\\", "/")
        pos = max(ch.rfind("@KIT@"), ch.rfind("@PROJET@"))
        if pos != -1:
            if ch[pos:].startswith("@PROJET@"):
                base = self.projet
                rel = ch[pos + 8:].strip("/")
            else:
                base = self.kit
                rel = ch[pos + 5:].strip("/")
            return os.path.normpath(os.path.join(base, rel))
        if cible_base == "@PROJET@":
            base = self.projet
        else:
            base = self.kit
            reste = cible_base
            posr = max(reste.rfind("@KIT@"), reste.rfind("@PROJET@"))
            if posr > 0:
                reste = reste[posr:]
            if reste.startswith("@KIT@"):
                reste = reste[5:].strip("/")
            if reste.startswith("@PROJET@"):
                reste = reste[8:].strip("/")
            if reste not in ("", "."):
                base = os.path.normpath(os.path.join(base, reste.replace("\\", "/")))
        rel = ch.strip("/")
        parties = rel.split("/")
        while parties and parties[0] in ("@KIT@", "@PROJET@"):
            parties.pop(0)
        rel = "/".join(parties)
        final = os.path.normpath(os.path.join(base, rel))
        projet_norm = os.path.normpath(os.path.join(self.kit, "mandelkraft"))
        fantome = os.path.join(projet_norm, "mandelkraft")
        while final == fantome or final.startswith(fantome + os.sep):
            final = projet_norm + final[len(fantome):]
        return final

    def traiter_appel(self, args, kraft, env, herestrings, tableaux, racine, cible, nom_ps, hashtables):
        args = args.strip().rstrip(";")
        cible_base = racine if kraft else cible
        chemin_expr = None
        contenu_expr = None
        mb = re.match(r'^-(?:Chemin|Path|Fichier)\s+(".+?"|\$\w+|\(Join-Path[^)]*\)(?:\s*\+\s*"[^"]*")?)\s*[,-]?\s*(?:-?(?:Contenu|Value|Texte)\s+)?(.+)$', args)
        if mb:
            chemin_expr = mb.group(1).strip()
            contenu_expr = mb.group(2).strip()
        elif args.startswith("(Join-Path") or args.startswith("(("):
            prof = 0
            fin = -1
            for j, c in enumerate(args):
                if c == "(":
                    prof += 1
                elif c == ")":
                    prof -= 1
                    if prof == 0:
                        fin = j
                        break
            if fin > 0:
                chemin_expr = args[:fin + 1]
                reste = args[fin + 1:].strip()
                if reste.startswith(","):
                    reste = reste[1:].strip()
                contenu_expr = reste
        elif args.startswith('"'):
            m = re.match(r'^"((?:[^"`]|`.)*)"\s*,?\s*(.+)$', args)
            if m:
                chemin_expr = '"' + m.group(1) + '"'
                contenu_expr = m.group(2).strip()
        elif args.startswith("$"):
            m = re.match(r'^(\$\w+)\s*,?\s*(.+)$', args)
            if m:
                chemin_expr = m.group(1)
                contenu_expr = m.group(2).strip()
        if chemin_expr is None or not contenu_expr or contenu_expr == "":
            return
        chemin_val = self.resoudre_expr(chemin_expr, env, nom_ps)
        if chemin_val is None or chemin_val == "@KIT@" or chemin_val == "@PROJET@":
            self.stats["chemins_non_resolus"] += 1
            self.non_resolus.append(nom_ps + " : chemin " + chemin_expr[:60])
            return
        if "$" in chemin_val:
            self.stats["chemins_non_resolus"] += 1
            self.non_resolus.append(nom_ps + " : chemin " + chemin_expr[:60])
            return
        contenu_val, fiable = self.evaluer_contenu(contenu_expr, env, herestrings, nom_ps, tableaux)
        if contenu_val is None or not fiable:
            self.stats["contenus_non_resolus"] += 1
            self.non_resolus.append(nom_ps + " : contenu " + contenu_expr[:60])
            return
        if not isinstance(contenu_val, str):
            self.stats["contenus_non_texte"] += 1
            return
        chemin_final = self.chemin_absolu(cible_base, chemin_val)
        self.ecrire_fichier(chemin_final, contenu_val, kraft)

    def ecrire_fichier(self, chemin, contenu, kraft):
        if not contenu.strip():
            self.stats["contenus_vides"] += 1
            return
        if re.search(r'["\'+$()]', os.path.basename(chemin)) or not os.path.basename(chemin).strip():
            self.non_resolus.append(chemin + "  (nom de fichier non resolu)")
            self.stats["chemins_non_resolus"] += 1
            return
        if not contenu.endswith("\n"):
            contenu += "\n"
        if os.path.exists(chemin) and not kraft:
            self.stats["deja_presents"] += 1
            return
        dossier = os.path.dirname(chemin)
        if dossier and not os.path.isdir(dossier):
            os.makedirs(dossier, exist_ok=True)
        with open(chemin, "w", encoding="utf-8", newline="") as f:
            f.write(contenu)
        relu = open(chemin, "r", encoding="utf-8").read()
        if relu != contenu:
            self.stats["relecture_divergente"] += 1
            return
        self.stats["ecrits"] += 1

    # ------------------------------------------------------------------
    # orchestration
    # ------------------------------------------------------------------
    def lancer(self):
        monos = sorted(f for f in os.listdir(self.kit)
                       if f.startswith("build_mandelkraft_") and f.endswith(".ps1"))
        if "build_mandelkraft_base.ps1" not in monos:
            print("[SIMU] [ECHEC] socle build_mandelkraft_base.ps1 absent de %s" % self.kit)
            return 1
        ordre = ["build_mandelkraft_base.ps1"] + [f for f in monos if f != "build_mandelkraft_base.ps1"]
        print("[SIMU] kit : %d monolithe(s) ; cible : %s" % (len(ordre), self.projet))
        for nom in ordre:
            try:
                self.analyser(os.path.join(self.kit, nom), nom)
            except Exception as e:
                self.alerte("erreur %s : %s" % (nom, e))
                self.stats["monolithes_en_erreur"] += 1
        return 0

    def rapport(self):
        s = self.stats
        print("------------------------------------------------------------------")
        print("[SIMU] monolithes traites   : %d" % s["monolithes_traites"])
        print("[SIMU] monolithes en erreur : %d" % s["monolithes_en_erreur"])
        print("[SIMU] fichiers ecrits      : %d" % s["ecrits"])
        print("[SIMU] deja presents (Utf8) : %d" % s["deja_presents"])
        print("[SIMU] chemins non resolus  : %d" % s["chemins_non_resolus"])
        print("[SIMU] contenus non resolus : %d" % s["contenus_non_resolus"])
        print("[SIMU] contenus non texte   : %d" % s["contenus_non_texte"])
        print("[SIMU] contenus vides       : %d" % s["contenus_vides"])
        print("[SIMU] alertes              : %d" % len(self.alertes))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--racine", default=".")
    ap.add_argument("--kit", default="mandelkraft")
    ap.add_argument("--sortie", default="mandelkraft/mandelkraft")
    ap.add_argument("--purger", action="store_true")
    args = ap.parse_args()
    sim = Simulateur(args.racine, args.kit, args.sortie)
    if not os.path.isdir(sim.kit):
        print("[SIMU] [ECHEC] kit introuvable : %s" % sim.kit)
        return 1
    if args.purger and os.path.isdir(sim.projet):
        shutil.rmtree(sim.projet)
        print("[SIMU] ancien dossier projet purge")
    code = sim.lancer()
    sim.rapport()
    if sim.non_resolus:
        os.makedirs(os.path.join(sim.racine, "logs"), exist_ok=True)
        with open(os.path.join(sim.racine, "logs", "simulation_installation_non_resolus.txt"), "w", encoding="utf-8") as f:
            f.write("\n".join(sim.non_resolus) + "\n")
        print("[SIMU] detail des non-resolus : logs/simulation_installation_non_resolus.txt")
    return code


if __name__ == "__main__":
    sys.exit(main())

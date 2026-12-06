#!/usr/bin/env python3
# Tests de regression du correctif C3 de ci/valider_roundtrip.py.
# Lancement : python3 -m unittest -v tests/test_valider_roundtrip_c3.py
# Variable optionnelle : VALIDATEUR=chemin/vers/valider_roundtrip.py
# (par defaut : ci/valider_roundtrip.py, relatif a la racine du depot).
import os
import shutil
import subprocess
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
RACINE_DEPOT = os.path.abspath(os.path.join(HERE, ".."))
VALIDATEUR = os.environ.get(
    "VALIDATEUR", os.path.join(RACINE_DEPOT, "ci", "valider_roundtrip.py"))

PARTIE = """[START/PROJECT_CONTEXT]
contexte
[PROJECT_CONTEXT/END]
[START/build_mandelkraft_alpha_alphakit.ps1]
ligne A
ligne B
[build_mandelkraft_alpha_alphakit.ps1/END]
[START/saga_client.gd]
extends Node
[saga_client.gd/END]
[START/build_mandelkraft_beta_betakit.ps1]
x
[build_mandelkraft_beta_betakit.ps1/END]
"""

ALPHA_OK = b"ligne A\nligne B\n"
BETA_OK = b"x\n"


class ValiderRoundtripC3(unittest.TestCase):

    def setUp(self):
        self.tmp = tempfile.mkdtemp()
        os.makedirs(os.path.join(self.tmp, "mandelkraft"))
        with open(os.path.join(self.tmp, "projet_mandelkraft_part_1.txt"),
                  "w", encoding="ascii", newline="") as f:
            f.write(PARTIE)

    def tearDown(self):
        shutil.rmtree(self.tmp, ignore_errors=True)

    def ecrire_kit(self, nom, octets):
        with open(os.path.join(self.tmp, "mandelkraft", nom), "wb") as f:
            f.write(octets)

    def lancer(self):
        return subprocess.run(
            [sys.executable, VALIDATEUR, "--racine", self.tmp],
            capture_output=True, text=True)

    def test_bloc_non_resolu_signale_en_avertissement(self):
        # C3 : saga_client.gd n'est ni un chemin avec "/" ni un kit ;
        # il doit etre signale, et non ignore en silence.
        self.ecrire_kit("build_mandelkraft_alpha_alphakit.ps1", ALPHA_OK)
        self.ecrire_kit("build_mandelkraft_beta_betakit.ps1", BETA_OK)
        r = self.lancer()
        lignes = [l for l in r.stdout.splitlines() if l.startswith("[AVERTISSEMENT]")]
        self.assertEqual(len(lignes), 1, r.stdout)
        self.assertIn("saga_client.gd", lignes[0])

    def test_socle_non_signale(self):
        # Les blocs du socle (PROJECT_CONTEXT, ...) sont ignores volontairement.
        self.ecrire_kit("build_mandelkraft_alpha_alphakit.ps1", ALPHA_OK)
        self.ecrire_kit("build_mandelkraft_beta_betakit.ps1", BETA_OK)
        r = self.lancer()
        self.assertNotIn("PROJECT_CONTEXT", r.stdout)

    def test_corpus_coherent_reussit_avec_avertissement(self):
        # L'avertissement ne change pas le code de sortie.
        self.ecrire_kit("build_mandelkraft_alpha_alphakit.ps1", ALPHA_OK)
        self.ecrire_kit("build_mandelkraft_beta_betakit.ps1", BETA_OK)
        r = self.lancer()
        self.assertEqual(r.returncode, 0, r.stdout)
        self.assertIn("SUCCES", r.stdout)

    def test_divergence_echoue(self):
        self.ecrire_kit("build_mandelkraft_alpha_alphakit.ps1", ALPHA_OK)
        self.ecrire_kit("build_mandelkraft_beta_betakit.ps1", b"y\n")
        r = self.lancer()
        self.assertEqual(r.returncode, 1, r.stdout)
        self.assertIn("contenu divergent", r.stdout)

    def test_kit_illisible_une_seule_erreur(self):
        # C3 (bis) : un kit non UTF-8 ne doit produire qu'une erreur.
        self.ecrire_kit("build_mandelkraft_alpha_alphakit.ps1", b"\xff\xfe\n")
        self.ecrire_kit("build_mandelkraft_beta_betakit.ps1", BETA_OK)
        r = self.lancer()
        self.assertEqual(r.stdout.count("[ERREUR]"), 1, r.stdout)

    def test_aucune_partie_echoue(self):
        os.remove(os.path.join(self.tmp, "projet_mandelkraft_part_1.txt"))
        r = self.lancer()
        self.assertEqual(r.returncode, 1)


if __name__ == "__main__":
    unittest.main()

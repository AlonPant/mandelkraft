#!/usr/bin/env python3
# Tests de ci/valider_qualite_projet.py (unittest, sans dependance externe).
# Lancement : cd ci && python3 -m unittest -v tests_valider_qualite_projet

import contextlib
import io
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import valider_qualite_projet as vq  # noqa: E402

GD_NORMAL = (
    "extends Node\n"
    "\n"
    "const VERSION: int = 1\n"
    "\n"
    "func _ready() -> void:\n"
    "\tvar valeur: int = VERSION\n"
    "\tif valeur > 0:\n"
    "\t\tprint(\"pret\")\n"
    "\n"
    "func calcul(a: int, b: int) -> int:\n"
    "\treturn a + b\n"
    "\n"
    "func message() -> String:\n"
    "\treturn \"bonjour depuis le socle\"\n"
    "\n"
    "# ligne de remplissage pour depasser le seuil de petit fichier.\n"
    "# ligne de remplissage pour depasser le seuil de petit fichier.\n"
    "# ligne de remplissage pour depasser le seuil de petit fichier.\n"
)


class QualiteProjet(unittest.TestCase):

    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.racine = self._tmp.name
        self.projet = os.path.join(self.racine, "mandelkraft", "mandelkraft")
        self.ecrire("project.godot",
                    '[autoload]\n\nSagaClient="*res://servers/llm/saga_client.gd"\n'
                    'OllamaClient="*res://servers/ollama/ollama_client.gd"\n')
        self.ecrire("servers/llm/saga_client.gd", GD_NORMAL)
        self.ecrire("servers/ollama/ollama_client.gd", GD_NORMAL)

    def tearDown(self):
        self._tmp.cleanup()

    def ecrire(self, relatif, contenu):
        chemin = os.path.join(self.projet, relatif.replace("/", os.sep))
        os.makedirs(os.path.dirname(chemin), exist_ok=True)
        octets = contenu.encode("utf-8") if isinstance(contenu, str) else contenu
        with open(chemin, "wb") as f:
            f.write(octets)
        return chemin

    def constats(self):
        return vq.analyser(self.racine, self.projet)

    def codes(self):
        return [c[0] for c in self.constats()]

    def lancer(self, *options):
        sortie = io.StringIO()
        arguments = ["--racine", self.racine, "--projet", os.path.join("mandelkraft", "mandelkraft")]
        with contextlib.redirect_stdout(sortie):
            code = vq.main(arguments + list(options))
        return code, sortie.getvalue()

    def test_projet_propre_sans_constat(self):
        self.assertEqual(self.constats(), [])
        code, texte = self.lancer()
        self.assertEqual(code, 0)
        self.assertIn("[OK]", texte)

    def test_stub_detecte_par_marqueur_une_seule_fois(self):
        self.ecrire("servers/llm/saga_client.gd",
                    "# servers/llm/saga_client.gd - autoload SagaClient - stub du socle (correctif v2.0)\n"
                    "extends Node\n")
        q1 = [c for c in self.constats() if c[0] == "Q1"]
        self.assertEqual(len(q1), 1, q1)
        self.assertIn("SagaClient", q1[0][2])

    def test_petit_fichier_de_service_signale(self):
        self.ecrire("servers/tts/tts_service.gd", "extends Node\n")
        self.assertTrue(any(c[0] == "Q1" and "tts_service" in c[1] for c in self.constats()))

    def test_petit_fichier_hors_services_ignore(self):
        self.ecrire("tests/petit_test.gd", "func test_x() -> String:\n\treturn \"\"\n")
        self.assertNotIn("Q1", self.codes())

    def test_non_ascii(self):
        self.ecrire("servers/llm/saga_client.gd", GD_NORMAL + "# accent : e\u00e9\n")
        self.assertIn("Q2", self.codes())

    def test_indentation_par_espaces(self):
        self.ecrire("servers/llm/saga_client.gd", GD_NORMAL.replace("\treturn a + b", "    return a + b"))
        self.assertIn("Q3", self.codes())

    def test_operateur_walrus(self):
        self.ecrire("servers/llm/saga_client.gd", GD_NORMAL + "var x := 1\n")
        self.assertIn("Q4", self.codes())

    def test_retour_chariot_isole(self):
        self.ecrire("servers/llm/saga_client.gd", GD_NORMAL.encode("utf-8") + b"var a = 1\rvar b = 2\n")
        self.assertIn("Q5", self.codes())

    def test_fichier_vide(self):
        self.ecrire("servers/export/export_manager.gd", b"")
        self.assertIn("Q6", self.codes())

    def test_mode_souple_code_0(self):
        self.ecrire("servers/tts/tts_service.gd", "extends Node\n")
        code, texte = self.lancer()
        self.assertEqual(code, 0)
        self.assertIn("[AVERTISSEMENT]", texte)
        self.assertIn("MODE SOUPLE", texte)

    def test_mode_strict_code_1(self):
        self.ecrire("servers/tts/tts_service.gd", "extends Node\n")
        code, texte = self.lancer("--strict")
        self.assertEqual(code, 1)
        self.assertIn("[ERREUR]", texte)

    def test_projet_absent_code_2(self):
        os.remove(os.path.join(self.projet, "project.godot"))
        code, texte = self.lancer()
        self.assertEqual(code, 2)


if __name__ == "__main__":
    unittest.main()

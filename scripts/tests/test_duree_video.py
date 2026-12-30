"""Tests de scripts/duree_video.py : python3 -m unittest scripts/tests/test_duree_video.py"""
import importlib.util
import pathlib
import unittest

spec = importlib.util.spec_from_file_location(
    "duree_video", pathlib.Path(__file__).resolve().parents[1] / "duree_video.py")
assert spec is not None and spec.loader is not None
dv = importlib.util.module_from_spec(spec)
spec.loader.exec_module(dv)


def mesure(nom, mots, duree):
    return {"script": "x", "intervenant": nom, "mots": mots, "pauses": 0, "duree": duree}


class TestDureeVideo(unittest.TestCase):
    def test_compte_la_voix_et_les_pauses(self):
        texte = ("# Vidéo\n\n- Mots : 9\n\n## Script\n\n[Pause de 6 secondes]\n\n"
                 "C'est l'agent, dit-il.\n\n[Écran : pendant 9 secondes]\n\n"
                 "## Plan de montage\n\nMots non lus.\n")
        self.assertEqual(dv.analyser(texte), (3, 6))

    def test_sans_section_script(self):
        with self.assertRaises(ValueError):
            dv.analyser("# Vidéo\n")

    def test_debit_du_groupe_si_trop_peu_de_mesures(self):
        m = [mesure("A", 200, 60)] * 3 + [mesure("B", 100, 60)]
        self.assertEqual(dv.debits(m, "A"), (200, 200, 200, "A"))
        self.assertEqual(dv.debits(m, "B"), (175, 100, 200, "groupe"))

    def test_estimation_avec_pause(self):
        self.assertEqual(dv.estimer(400, 10, (200, 100, 400, "A")), (130, 70, 250))


if __name__ == "__main__":
    unittest.main()

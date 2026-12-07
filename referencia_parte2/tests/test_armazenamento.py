import sys
import unittest
import tempfile

from pathlib import Path


RAIZ = Path(
    __file__
).resolve().parents[1]

sys.path.insert(

    0,

    str(RAIZ / "app")

)

from armazenamento import (

    bytes_para_mb,

    bytes_para_gb,

    classificar_armazenamento,

    tamanho_diretorio

)


class TestArmazenamento(unittest.TestCase):

    def test_converter_mb(self):

        self.assertEqual(

            bytes_para_mb(1048576),

            1.0

        )


    def test_converter_gb(self):

        self.assertEqual(

            bytes_para_gb(1073741824),

            1.0

        )


    def test_estado_normal(self):

        self.assertEqual(

            classificar_armazenamento(69),

            "NORMAL"

        )


    def test_estado_atencao(self):

        self.assertEqual(

            classificar_armazenamento(70),

            "ATENÇÃO"

        )


    def test_estado_alerta(self):

        self.assertEqual(

            classificar_armazenamento(85),

            "ALERTA"

        )


    def test_estado_critico(self):

        self.assertEqual(

            classificar_armazenamento(95),

            "CRÍTICO"

        )


    def test_percentagem_invalida(self):

        with self.assertRaises(ValueError):

            classificar_armazenamento(101)


    def test_percentagem_negativa(self):

        with self.assertRaises(ValueError):

            classificar_armazenamento(-1)


    def test_diretorio_vazio(self):

        with tempfile.TemporaryDirectory() as pasta:

            resultado = tamanho_diretorio(
                pasta
            )

            self.assertEqual(

                resultado["bytes"],

                0

            )

            self.assertEqual(

                resultado["ficheiros"],

                0

            )


    def test_diretorio_com_ficheiros(self):

        with tempfile.TemporaryDirectory() as pasta:

            caminho = Path(pasta)

            (caminho / "teste1.txt").write_bytes(

                b"A" * 100

            )

            (caminho / "teste2.txt").write_bytes(

                b"B" * 200

            )

            resultado = tamanho_diretorio(
                caminho
            )

            self.assertEqual(

                resultado["bytes"],

                300

            )

            self.assertEqual(

                resultado["ficheiros"],

                2

            )


    def test_diretorio_inexistente(self):

        with tempfile.TemporaryDirectory() as pasta:

            resultado = tamanho_diretorio(

                Path(pasta) / "inexistente"

            )

            self.assertFalse(

                resultado["disponivel"]

            )


if __name__ == "__main__":

    unittest.main()

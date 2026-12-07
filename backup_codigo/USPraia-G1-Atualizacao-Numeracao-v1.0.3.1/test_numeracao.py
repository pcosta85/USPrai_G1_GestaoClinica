import unittest
from unittest.mock import Mock
from financeiro_numeracao import proximo_numero, emitir_fatura_automatica

class ErroBD(Exception):
    def __init__(self, errno, mensagem):
        self.errno = errno
        super().__init__(mensagem)

class TestNumeracao(unittest.TestCase):
    def test_inicio_serie(self):
        consultar = Mock(side_effect=[[{"ano": 2026}], [{"ultimo": 0}]])
        self.assertEqual(proximo_numero(None, consultar), "FT-2026-000001")
        self.assertEqual(consultar.call_args.args[2], ("^FT-2026-[0-9]{1,12}$",))
    def test_continuacao(self):
        consultar = Mock(side_effect=[[{"ano": 2027}], [{"ultimo": 123}]])
        self.assertEqual(proximo_numero(None, consultar), "FT-2027-000124")
    def test_sem_truncar(self):
        consultar = Mock(side_effect=[[{"ano": 2026}], [{"ultimo": 999999}]])
        self.assertEqual(proximo_numero(None, consultar), "FT-2026-1000000")
    def test_limite(self):
        consultar = Mock(side_effect=[[{"ano": 2026}], [{"ultimo": 999999999999}]])
        with self.assertRaises(ValueError):
            proximo_numero(None, consultar)
    def test_emissao(self):
        consultar = Mock(side_effect=[[{"ano": 2026}], [{"ultimo": 2}]])
        chamar = Mock(return_value=[{"fatura_id": 3, "valor_total": 2000}])
        numero, result = emitir_fatura_automatica(None, 4, consultar, chamar)
        self.assertEqual(numero, "FT-2026-000003")
        self.assertEqual(result[0]["fatura_id"], 3)
        chamar.assert_called_once_with(None, "gestao_clinica.sp_emitir_fatura", (4, numero))
    def test_colisao(self):
        consultar = Mock(side_effect=[[{"ano": 2026}], [{"ultimo": 2}], [{"ano": 2026}], [{"ultimo": 3}]])
        chamar = Mock(side_effect=[ErroBD(1062, "Duplicate entry for key 'uk_fatura_numero'"), [{"fatura_id": 4}]])
        numero, _ = emitir_fatura_automatica(None, 4, consultar, chamar)
        self.assertEqual(numero, "FT-2026-000004")
        self.assertEqual(chamar.call_count, 2)
    def test_nao_repete_outros_erros(self):
        for erro in (ErroBD(1062, "uk_fatura_consulta"), ErroBD(2013, "Lost connection")):
            with self.subTest(erro=erro):
                consultar = Mock(side_effect=[[{"ano": 2026}], [{"ultimo": 2}]])
                chamar = Mock(side_effect=erro)
                with self.assertRaises(ErroBD):
                    emitir_fatura_automatica(None, 4, consultar, chamar)
                self.assertEqual(chamar.call_count, 1)
    def test_limite_tentativas(self):
        consultar = Mock(side_effect=[[{"ano": 2026}], [{"ultimo": 2}]]*5)
        chamar = Mock(side_effect=ErroBD(1062, "uk_fatura_numero"))
        with self.assertRaises(ErroBD):
            emitir_fatura_automatica(None, 4, consultar, chamar)
        self.assertEqual(chamar.call_count, 5)

if __name__ == "__main__":
    unittest.main()

import tempfile
import unittest
from pathlib import Path
from unittest.mock import Mock, MagicMock
from dba_servicos import *

class TestDBA(unittest.TestCase):
    def test_prioridade(self):
        self.assertEqual(validar_incidente(" Teste "," descrição ","ALTA"),("Teste","descrição","ALTA"))
        with self.assertRaises(ValueError): validar_incidente("","x","ALTA")
        with self.assertRaises(ValueError): validar_incidente("x","x","INVALIDA")
    def test_resolucao(self):
        with self.assertRaises(ValueError): validar_estado("RESOLVIDO","")
        self.assertEqual(validar_estado("ABERTO",""),("ABERTO",None))
        self.assertEqual(validar_estado("RESOLVIDO"," ok "),("RESOLVIDO","ok"))
    def test_perfil(self):
        sessao=Mock(perfil="MEDICO")
        with self.assertRaises(PermissionError): autorizar(sessao,"MONITORIZAR")
        sessao.exigir_permissao.assert_not_called()
    def test_porta(self):
        sessao=Mock(perfil="DBA")
        sessao.conexao=MagicMock()
        c=sessao.conexao.cursor.return_value.__enter__.return_value
        c.fetchone.return_value=(3306,)
        with self.assertRaises(RuntimeError): criar_incidente(sessao,"x","y","MEDIA")
        c.execute.assert_called_once_with("SELECT @@port")
    def test_insert_parametrizado(self):
        sessao=Mock(perfil="DBA",usuario_id=1)
        sessao.conexao=MagicMock()
        c=sessao.conexao.cursor.return_value.__enter__.return_value
        c.fetchone.return_value=(3307,)
        criar_incidente(sessao,"Teste","Descrição","MEDIA")
        self.assertEqual(c.execute.call_args.args[1],(1,"Teste","Descrição","MEDIA"))
    def test_indicadores(self):
        for v in (-1,101,float("nan")):
            with self.assertRaises(ValueError): registar_monitorizacao(Mock(),v,1,1,1)
    def test_hash(self):
        with tempfile.TemporaryDirectory() as d:
            raiz=Path(d); p=raiz/"a.sql"; p.write_bytes(b"abc")
            h=hash_ficheiro(p)
            self.assertEqual(h,"ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
            self.assertTrue(verificar_backup(str(p),h,raiz)[0])
            self.assertFalse(verificar_backup(str(p),"0"*64,raiz)[0])
    def test_limite_pasta(self):
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)/"a.sql"; p.write_bytes(b"abc")
            raiz=Path(d)/"backups"; raiz.mkdir()
            with self.assertRaises(ValueError): verificar_backup(str(p),"0"*64,raiz)
    def test_argumentos_backup(self):
        args=argumentos_mysql()
        self.assertIn("--port=3307",args)
        self.assertIn("--ssl-mode=VERIFY_IDENTITY",args)
        self.assertNotIn("--password",args)
    def test_restauro_nao_aceita_estado_indefinido(self):
        with self.assertRaises(ValueError): registar_restauro(Mock(),1,"PENDENTE","teste")
        with self.assertRaises(ValueError): registar_restauro(Mock(),1,"SUCESSO","")

if __name__=="__main__": unittest.main()

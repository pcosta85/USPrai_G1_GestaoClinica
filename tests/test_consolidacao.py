import ast,re,pathlib,unittest
ROOT=pathlib.Path(__file__).resolve().parents[1]
class TestProjeto(unittest.TestCase):
 def test_sintaxe(self):
  for p in ROOT.rglob('*.py'): ast.parse(p.read_text(encoding='utf-8-sig'),filename=str(p))
 def test_estrutura(self):
  s=(ROOT/'sql/referencia/estrutura_clinica.sql').read_text(encoding='utf-8')
  self.assertEqual(len(re.findall(r'^CREATE TABLE `',s,re.M)),22)
  self.assertEqual(len(re.findall(r'^/\*!50001 VIEW `',s,re.M)),16)
  self.assertEqual(len(re.findall(r'^CREATE DEFINER=.* PROCEDURE `',s,re.M)),10)
 def test_modulos(self):
  from app.modules import MODULES_BY_ROLE,ACTIONS
  s=(ROOT/'sql/referencia/estrutura_clinica.sql').read_text()
  self.assertEqual(len(MODULES_BY_ROLE),4)
  for modules in MODULES_BY_ROLE.values():
   for _,_,table in modules: self.assertIn('`'+table.split('.')[1]+'`',s)
  for actions in ACTIONS.values():
   for _,_,proc,_ in actions:self.assertIn('PROCEDURE `'+proc+'`',s)

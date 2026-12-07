"""Aplica alterações cirúrgicas a main.py e app/modules.py, sem tocar no MySQL."""
from pathlib import Path
import argparse
import ast
import shutil
from datetime import datetime

IMPORT = "from app.forms.tratamento_form import TratamentoForm"
NEW_IMPORT = IMPORT + "\nfrom app.forms.diagnostico_form import DiagnosticoForm, PERMISSAO as PERMISSAO_DIAGNOSTICO"
METHOD = '''    def abrir_form_diagnostico(self):
        self.sessao.exigir_permissao(PERMISSAO_DIAGNOSTICO)
        if self.sessao.perfil != "MEDICO" or self.page != "Minhas consultas":
            raise PermissionError("Operação reservada às próprias consultas do médico.")
        selecionados = self.tree.selection()
        if not selecionados:
            messagebox.showwarning("Diagnóstico", "Selecione uma consulta na tabela.", parent=self)
            return
        consulta_id = int(self.tree.set(selecionados[0], "consulta_id"))
        tabela = self.modules["Minhas consultas"]
        DiagnosticoForm(parent=self, sessao=self.sessao, consulta_id=consulta_id,
                        callback=lambda: self.load(tabela))

'''
DISPATCH = '''            if proc == "sp_atualizar_diagnostico":
                self.abrir_form_diagnostico()
                return

'''
KEY = '    def run_action(self, proc, fields, permission):'
ACTION = '''            if proc == "sp_registar_tratamento":'''
OLD_TUPLE = '''            "Diagnóstico",
            "CONSULTAS_GERIR",
            "sp_atualizar_diagnostico",'''
NEW_TUPLE = '''            "Atualizar diagnóstico",
            "CONSULTAS_DIAGNOSTICAR",
            "sp_atualizar_diagnostico",'''


def substituir(texto, antes, depois):
    if texto.count(antes) != 1:
        raise ValueError(f"Versão diferente da esperada: {antes[:90]!r}. Nenhum ficheiro alterado.")
    return texto.replace(antes, depois, 1)


def preparar(main, modules):
    main = substituir(main, IMPORT, NEW_IMPORT)
    main = substituir(main, KEY, METHOD + KEY)
    main = substituir(main, ACTION, DISPATCH + ACTION)
    modules = substituir(modules, OLD_TUPLE, NEW_TUPLE)
    ast.parse(main)
    ast.parse(modules)
    return main, modules


def aplicar(root):
    origem = Path(__file__).resolve().parent
    main = root / "main.py"
    modules = root / "app" / "modules.py"
    form = root / "app" / "forms" / "diagnostico_form.py"
    if not main.is_file() or not modules.is_file() or not form.parent.is_dir():
        raise ValueError("Indique a pasta raiz do projeto, com main.py e app.")
    original_main = main.read_text(encoding="utf-8-sig")
    original_modules = modules.read_text(encoding="utf-8-sig")
    novo_form = (origem / "diagnostico_form.py").read_text(encoding="utf-8")
    ast.parse(novo_form)
    if form.exists():
        if (NEW_IMPORT in original_main and METHOD in original_main and DISPATCH in original_main
                and NEW_TUPLE in original_modules and form.read_text(encoding="utf-8-sig") == novo_form):
            print("Atualização já instalada.")
            return
        raise ValueError("Já existe diagnostico_form.py. Nenhum ficheiro alterado.")
    novos = preparar(original_main, original_modules)
    backup = root / ("backup_codigo_diagnostico_" + datetime.now().strftime("%Y%m%d_%H%M%S_%f"))
    (backup / "app").mkdir(parents=True)
    shutil.copy2(main, backup / "main.py")
    shutil.copy2(modules, backup / "app" / "modules.py")
    try:
        main.write_text(novos[0], encoding="utf-8")
        modules.write_text(novos[1], encoding="utf-8")
        form.write_text(novo_form, encoding="utf-8")
        for ficheiro in (main, modules, form):
            compile(ficheiro.read_text(encoding="utf-8"), str(ficheiro), "exec")
    except Exception:
        shutil.copy2(backup / "main.py", main)
        shutil.copy2(backup / "app" / "modules.py", modules)
        if form.exists():
            form.unlink()
        raise
    print("Atualização instalada. Cópia de segurança:", backup)
    print("Execute também 01_permissao_diagnostico.sql antes de iniciar sessão.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("projeto", type=Path, help="Pasta raiz do projeto")
    args = parser.parse_args()
    try:
        aplicar(args.projeto.resolve())
    except (OSError, ValueError, SyntaxError) as exc:
        parser.exit(1, f"ERRO: {exc}\n")

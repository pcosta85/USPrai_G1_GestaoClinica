"""Atualização incremental v1.0.3.1, sem alterar a base de dados."""
import argparse
import ast
from datetime import datetime
from hashlib import sha256
from pathlib import Path
import shutil

HASH_ANTERIOR = "0a21de258214f70c4a6e0ae6a92424993970a8e68d1da0578a1fad1c6a4a8118"

def aplicar(root):
    pasta = root / "app" / "forms"
    origem = Path(__file__).resolve().parent
    nomes = ("financeiro_form.py", "financeiro_numeracao.py")
    form, helper = [pasta / nome for nome in nomes]
    fontes = {pasta / nome: (origem / nome).read_text(encoding="utf-8") for nome in nomes}
    atual = form.read_text(encoding="utf-8-sig")
    if all(p.is_file() and p.read_text(encoding="utf-8-sig") == s for p,s in fontes.items()):
        print("Numeração automática já instalada.")
        return
    if sha256(atual.encode("utf-8")).hexdigest() != HASH_ANTERIOR or helper.exists():
        raise ValueError("Código financeiro diferente do v1.0.3 original. Nenhum ficheiro alterado.")
    main = (root / "main.py").read_text(encoding="utf-8-sig")
    if "from app.forms.financeiro_form import FinanceiroForm" not in main:
        raise ValueError("Integração financeira não encontrada no main.py.")
    for codigo in fontes.values():
        ast.parse(codigo)
    backup = root / ("backup_codigo_numeracao_" + datetime.now().strftime("%Y%m%d_%H%M%S_%f"))
    backup.mkdir()
    shutil.copy2(form, backup / form.name)
    try:
        helper.write_text(fontes[helper], encoding="utf-8")
        form.write_text(fontes[form], encoding="utf-8")
    except Exception:
        shutil.copy2(backup / form.name, form)
        if helper.exists():
            helper.unlink()
        raise
    print("Numeração automática instalada. Backup:", backup)

if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("projeto", type=Path)
    try:
        aplicar(p.parse_args().projeto.resolve())
    except (OSError, ValueError, SyntaxError) as e:
        p.exit(1, f"ERRO: {e}\n")

"""Instala apenas a integração DBA; preserva todos os componentes existentes."""
import argparse
import ast
from datetime import datetime
from pathlib import Path
import shutil

def aplicar(root):
    main=root/"main.py"
    pasta=root/"app"/"forms"
    origem=Path(__file__).resolve().parent
    fontes={pasta/n:(origem/n).read_text(encoding="utf-8") for n in ("dba_servicos.py","dba_interface.py")}
    old=main.read_text(encoding="utf-8-sig")
    if not (pasta/"financeiro_numeracao.py").is_file():
        raise ValueError("Instale primeiro a numeração automática v1.0.3.1.")
    if "from app.forms.dba_interface import adicionar_acoes" in old:
        if "adicionar_acoes(self, bar)" in old and all(p.is_file() and p.read_text(encoding="utf-8-sig")==v for p,v in fontes.items()):
            print("Atualização DBA já instalada.")
            return
        raise ValueError("Atualização DBA parcial/modificada; não será sobrescrita.")
    if any(p.exists() for p in fontes):
        raise ValueError("Ficheiros DBA já existem; nenhuma substituição.")
    a="from app.forms.financeiro_form import FinanceiroForm"
    b="        for label, permission, proc, fields in ACTIONS.get(self.page, []):"
    c='                c.execute("SELECT * FROM " + table + " LIMIT 500")'
    if any(old.count(x)!=1 for x in (a,b,c)):
        raise ValueError("main.py incompatível; nenhuma alteração efetuada.")
    new=old.replace(a,a+"\nfrom app.forms.dba_interface import adicionar_acoes",1)
    new=new.replace(b,"        adicionar_acoes(self, bar)\n"+b,1)
    new=new.replace(c,'''                ordem = {
                    "Utilizadores": "usuario_id",
                    "Auditoria": "acesso_id DESC",
                    "Incidentes": "incidente_id DESC",
                    "Backups": "backup_id DESC",
                    "Restauros": "restauro_id DESC",
                    "Monitorização": "monitorizacao_id DESC",
                    "Armazenamento": "total_mb DESC",
                }.get(self.page) if self.sessao.perfil == "DBA" else None
                c.execute("SELECT * FROM " + table + (" ORDER BY " + ordem if ordem else "") + " LIMIT 500")''',1)
    new=new.replace('text="Versão 1.0.0"','text="Versão 1.0.4"',1)
    for source in (new,*fontes.values()): ast.parse(source)
    backup=root/("backup_codigo_dba_"+datetime.now().strftime("%Y%m%d_%H%M%S_%f"))
    backup.mkdir()
    shutil.copy2(main,backup/"main.py")
    try:
        for p,v in fontes.items(): p.write_text(v,encoding="utf-8")
        main.write_text(new,encoding="utf-8")
    except Exception:
        shutil.copy2(backup/"main.py",main)
        for p in fontes: p.unlink(missing_ok=True)
        raise
    print("Atualização DBA v1.0.4 instalada. Backup:",backup)

if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("projeto",type=Path)
    try: aplicar(p.parse_args().projeto.resolve())
    except (OSError,ValueError,SyntaxError) as e: p.exit(1,f"ERRO: {e}\n")

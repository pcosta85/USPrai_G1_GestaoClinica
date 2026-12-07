"""Ações DBA na interface atual, sem substituir os módulos clínicos."""
import queue
import threading
from pathlib import Path
import customtkinter as ctk
import psutil
from tkinter import ttk, messagebox
from app.database import consultar
from app.forms import dba_servicos as s

def modal(app, titulo):
    w = ctk.CTkToplevel(app)
    w.title(titulo)
    w.geometry("720x480")
    w.minsize(450, 320)
    w.transient(app)
    w.grab_set()
    ctk.CTkLabel(w, text=titulo, font=("Segoe UI",22,"bold")).pack(anchor="w",padx=20,pady=16)
    return w

def mostrar_dados(app, titulo, permissao, sql):
    s.autorizar(app.sessao, permissao)
    rows = consultar(app.conn, sql)
    w = modal(app, titulo)
    frame = ctk.CTkFrame(w)
    frame.pack(fill="both",expand=True,padx=15,pady=12)
    frame.grid_rowconfigure(0,weight=1)
    frame.grid_columnconfigure(0,weight=1)
    cols = list(rows[0]) if rows else []
    tree = ttk.Treeview(frame,columns=cols,show="headings",style="Clinic.Treeview")
    tree.grid(row=0,column=0,sticky="nsew")
    for col in cols:
        tree.heading(col,text=col.replace("_"," ").capitalize())
        tree.column(col,width=155,stretch=False)
    for r in rows:
        tree.insert("","end",values=["" if r[c] is None else r[c] for c in cols])
    for orient, row, col, sticky, cmd, prop in (
        ("vertical",0,1,"ns",tree.yview,"yscrollcommand"),
        ("horizontal",1,0,"ew",tree.xview,"xscrollcommand")):
        sb=ttk.Scrollbar(frame,orient=orient,command=cmd)
        sb.grid(row=row,column=col,sticky=sticky)
        tree.configure(**{prop:sb.set})
    ctk.CTkLabel(w,text=f"{len(rows)} registos").pack()
    ctk.CTkButton(w,text="Fechar",command=w.destroy).pack(pady=12)

def formulario(app, titulo, campos, salvar):
    w=modal(app,titulo)
    body=ctk.CTkScrollableFrame(w)
    body.pack(fill="both",expand=True,padx=20,pady=4)
    entradas=[]
    for label, opcoes, inicial in campos:
        ctk.CTkLabel(body,text=label,anchor="w").pack(fill="x")
        if opcoes:
            item=ctk.CTkComboBox(body,values=list(opcoes),state="readonly",height=35)
            item.set(inicial or opcoes[0])
        elif label.startswith(("Descrição","Solução","Observações")):
            item=ctk.CTkTextbox(body,height=90)
            if inicial: item.insert("1.0",inicial)
        else:
            item=ctk.CTkEntry(body,height=35)
            if inicial: item.insert(0,inicial)
        item.pack(fill="x",pady=(3,10))
        entradas.append(item)
    rodape=ctk.CTkFrame(w,fg_color="transparent")
    rodape.pack(fill="x",padx=20,pady=14)
    def guardar():
        try:
            vals=[i.get("1.0","end-1c") if isinstance(i,ctk.CTkTextbox) else i.get() for i in entradas]
            if not messagebox.askyesno("Confirmar","Guardar este registo?",parent=w): return
            salvar(*vals)
        except Exception as e:
            messagebox.showerror("DBA",str(e),parent=w)
            return
        messagebox.showinfo("DBA","Operação concluída.",parent=w)
        w.destroy()
        app.load(app.modules[app.page])
    ctk.CTkButton(rodape,text="Cancelar",fg_color="#555555",command=w.destroy).pack(side="left",expand=True,fill="x",padx=4)
    ctk.CTkButton(rodape,text="Guardar",command=guardar).pack(side="left",expand=True,fill="x",padx=4)

def selecionado(app, campo):
    sel=app.tree.selection()
    if not sel: raise ValueError("Selecione um registo na tabela.")
    return app.tree.set(sel[0],campo)

def novo_incidente(app):
    formulario(app,"Novo incidente",[
        ("Título",None,""),("Descrição *",None,""),("Prioridade",s.PRIORIDADES,"MEDIA")],
        lambda *a:s.criar_incidente(app.sessao,*a))

def editar_incidente(app):
    ident=int(selecionado(app,"incidente_id"))
    estado=selecionado(app,"estado")
    solucao=selecionado(app,"solucao")
    formulario(app,f"Incidente {ident}",[
        ("Estado",s.ESTADOS_INCIDENTE,estado),("Solução / observações",None,solucao)],
        lambda *a:s.alterar_incidente(app.sessao,ident,*a))

def amostra(app):
    s.autorizar(app.sessao,"MONITORIZAR")
    if not messagebox.askyesno("Monitorização","Registar os indicadores atuais do computador e MySQL?",parent=app): return
    rows=consultar(app.conn,"SHOW GLOBAL STATUS LIKE 'Threads_connected'")
    conexoes=int(rows[0]["Value"])
    cpu=psutil.cpu_percent(interval=0.2)
    ram=psutil.virtual_memory().percent
    disco=psutil.disk_usage(str(s.BASE)).percent
    s.registar_monitorizacao(app.sessao,cpu,ram,disco,conexoes)
    app.load(app.modules[app.page])

def tarefa(app,titulo,func,concluir):
    """Executa só I/O de ficheiros/processo em thread; a conexão SQL fica na UI."""
    w=modal(app,titulo)
    w.geometry("500x220")
    w.protocol("WM_DELETE_WINDOW",lambda:None)
    ctk.CTkLabel(w,text="A executar. Aguarde a conclusão.",wraplength=420).pack(pady=15)
    bar=ctk.CTkProgressBar(w,mode="indeterminate")
    bar.pack(fill="x",padx=30,pady=15)
    bar.start()
    q=queue.Queue()
    def worker():
        try: q.put((True,func()))
        except Exception as e: q.put((False,str(e)))
    def poll():
        try: ok,res=q.get_nowait()
        except queue.Empty:
            w.after(200,poll)
            return
        bar.stop()
        w.destroy()
        if not ok:
            messagebox.showerror("DBA",res,parent=app)
            return
        try: concluir(res)
        except Exception as e: messagebox.showerror("DBA",str(e),parent=app)
    threading.Thread(target=worker,daemon=True).start()
    w.after(200,poll)

def novo_backup(app):
    s.autorizar(app.sessao,"BACKUP_GERIR")
    if not messagebox.askyesno("Backup","Criar backup lógico dos três schemas de MySQLClinica:3307?\nUtiliza o login-path clinica_backup.",parent=app): return
    def concluir(res):
        try:
            s.registar_backup(app.sessao,res)
        except Exception as e:
            raise RuntimeError(f"Dump criado em {res[1]}, mas o registo na BD falhou: {e}") from e
        app.load(app.modules[app.page])
        messagebox.showinfo("Backup",f"Backup criado: {res[0]}\nSHA-256: {res[3]}",parent=app)
    tarefa(app,"Criar backup lógico",s.executar_backup,concluir)

def verificar(app):
    s.autorizar(app.sessao,"BACKUP_GERIR")
    caminho=selecionado(app,"caminho_ficheiro")
    esperado=selecionado(app,"checksum_sha256")
    def concluir(res):
        ok,digest=res
        fn=messagebox.showinfo if ok else messagebox.showwarning
        fn("Integridade",("SHA-256 corresponde." if ok else "SHA-256 NÃO corresponde.")+f"\n{digest}",parent=app)
    tarefa(app,"Verificar SHA-256",lambda:s.verificar_backup(caminho,esperado),concluir)

def restauro(app):
    s.autorizar(app.sessao,"RESTAURO_GERIR")
    rows=consultar(app.conn,"SELECT backup_id,nome_backup FROM clinica_dba.registo_backups WHERE estado='SUCESSO' ORDER BY backup_id DESC LIMIT 500")
    opcoes={f"{r['backup_id']} | {r['nome_backup']}":r["backup_id"] for r in rows}
    if not opcoes: raise ValueError("Não existem backups com sucesso registado.")
    if not messagebox.askyesno("Restauro","Este formulário APENAS regista o resultado de um teste externo já realizado na porta 3308. Continuar?",parent=app): return
    formulario(app,"Registar teste de restauro externo",[
        ("Backup",tuple(opcoes),""),("Resultado",("SUCESSO","FALHA"),"FALHA"),
        ("Observações / evidência do teste *",None,"")],
        lambda b,e,o:s.registar_restauro(app.sessao,opcoes[b],e,o))

def adicionar_acoes(app,bar):
    if app.sessao.perfil!="DBA": return
    def add(label,perm,fn):
        if not app.sessao.tem_permissao(perm): return
        def executar():
            try:
                s.autorizar(app.sessao,perm)
                fn()
            except Exception as e: messagebox.showerror("DBA",str(e),parent=app)
        ctk.CTkButton(bar,text=label,command=executar,width=134).pack(side="left",padx=4,pady=8)
    def dados(label,perm,sql):
        add(label,perm,lambda:mostrar_dados(app,label,perm,sql))
    if app.page=="Utilizadores":
        dados("Perfis / permissões","USUARIOS_GERIR","SELECT * FROM clinica_seguranca.vw_permissoes_perfil ORDER BY perfil,codigo LIMIT 500")
    elif app.page=="Auditoria":
        dados("Atividades","AUDITORIA_CONSULTAR","SELECT * FROM clinica_seguranca.registo_atividades ORDER BY atividade_id DESC LIMIT 500")
        dados("Alterações","AUDITORIA_CONSULTAR","SELECT usuario_id,operacao,registo_id FROM clinica_seguranca.historico_alteracoes ORDER BY historico_id DESC LIMIT 500")
    elif app.page=="Incidentes":
        add("Novo incidente","INCIDENTES_GERIR",lambda:novo_incidente(app))
        add("Alterar estado","INCIDENTES_GERIR",lambda:editar_incidente(app))
    elif app.page=="Backups":
        add("Criar backup","BACKUP_GERIR",lambda:novo_backup(app))
        add("Verificar SHA-256","BACKUP_GERIR",lambda:verificar(app))
    elif app.page=="Restauros":
        add("Registar teste externo","RESTAURO_GERIR",lambda:restauro(app))
    elif app.page=="Monitorização":
        add("Registar indicadores","MONITORIZAR",lambda:amostra(app))
    elif app.page=="Armazenamento":
        dados("Detalhe por tabela","MONITORIZAR","SELECT * FROM clinica_dba.vw_armazenamento_tabelas ORDER BY total_mb DESC LIMIT 500")

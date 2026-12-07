import platform
import shutil
from pathlib import Path
import customtkinter as ctk
import psutil
from tkinter import ttk, messagebox, simpledialog
from app.auth import autenticar
from app.database import chamar_procedure
from app.modules import MODULES_BY_ROLE, ACTIONS
from app.forms.tratamento_form import TratamentoForm
from app.forms.recepcao_form import RecepcaoForm
from app.forms.financeiro_form import FinanceiroForm
from app.forms.dba_interface import adicionar_acoes
from app.forms.diagnostico_form import DiagnosticoForm, PERMISSAO as PERMISSAO_DIAGNOSTICO

ctk.set_appearance_mode("dark")
ctk.set_default_color_theme("blue")


class App(ctk.CTk):
    def __init__(self):
        super().__init__()
        self.title("USPraia-G1-GestaoClinica")
        self.geometry("1280x900")
        self.minsize(900, 600)
        self.conn = None
        self.username = ""
        self.page = "Preparação"
        self.pk = None
        self.protocol("WM_DELETE_WINDOW", self.close)
        self.login_screen()

    def clear(self):
        for w in self.winfo_children():
            w.destroy()

    def login_screen(self):
        self.clear()
        panel = ctk.CTkFrame(self, width=420, height=520, fg_color="#292929")
        panel.place(relx=0.5, rely=0.5, anchor="center")
        panel.pack_propagate(False)
        ctk.CTkLabel(panel, text="GESTÃO CLÍNICA", font=("Segoe UI", 28, "bold")).pack(
            pady=(35, 4)
        )
        ctk.CTkLabel(
            panel, text="Universidade de Santiago | USPraia-G1", text_color="gray65"
        ).pack(pady=(0, 24))
        self.user = ctk.CTkEntry(
            panel, width=310, height=42, placeholder_text="Utilizador MySQL"
        )
        self.user.pack(pady=8)
        self.password = ctk.CTkEntry(
            panel, width=310, height=42, placeholder_text="Palavra-passe", show="*"
        )
        self.password.pack(pady=8)
        self.appuser = ctk.CTkEntry(
            panel, width=310, height=42, placeholder_text="Utilizador da aplicação"
        )
        self.appuser.pack(pady=8)
        self.apppass = ctk.CTkEntry(
            panel,
            width=310,
            height=42,
            placeholder_text="Palavra-passe da aplicação",
            show="*",
        )
        self.apppass.pack(pady=8)
        self.password.bind("<Return>", lambda e: self.login())
        ctk.CTkButton(
            panel, text="Entrar", width=310, height=42, command=self.login
        ).pack(pady=16)
        ctk.CTkLabel(
            panel, text="MySQLClinica • 127.0.0.1:3307", text_color="gray65"
        ).pack()
        self.user.focus_set()

    def login(self):
        self.sessao = autenticar(
            self.user.get().strip(),
            self.password.get(),
            self.appuser.get().strip(),
            self.apppass.get(),
        )
        self.password.delete(0, "end")
        self.apppass.delete(0, "end")
        if not self.sessao:
            messagebox.showerror("Acesso", "Credenciais, TLS ou perfil inválidos.")
            return
        self.conn = self.sessao.conexao
        self.username = self.sessao.username
        self.modules = {
            n: t
            for n, p, t in MODULES_BY_ROLE[self.sessao.perfil]
            if self.sessao.tem_permissao(p)
        }
        self.shell()

    def shell(self):
        self.clear()
        self.configure(fg_color="#242424")
        side = ctk.CTkFrame(self, width=230, corner_radius=0, fg_color="#292929")
        side.pack(side="left", fill="y")
        side.pack_propagate(False)
        ctk.CTkLabel(side, text="GESTÃO CLÍNICA", font=("Segoe UI", 22, "bold")).pack(
            pady=(30, 4)
        )
        ctk.CTkLabel(
            side, text="USPraia-G1 | " + self.sessao.perfil, text_color="gray60"
        ).pack(pady=(0, 30))
        self.buttons = {}
        for name in ["Preparação", *self.modules]:
            b = ctk.CTkButton(
                side, text=name, height=32, command=lambda n=name: self.navigate(n)
            )
            b.pack(fill="x", padx=15, pady=5)
            self.buttons[name] = b
        ctk.CTkButton(
            side,
            text="Sair / Terminar sessão",
            fg_color="#aa3025",
            hover_color="#81251e",
            command=self.logout,
        ).pack(side="bottom", fill="x", padx=15, pady=(12, 25))
        ctk.CTkLabel(side, text="Versão 1.0.4", text_color="gray60").pack(side="bottom")
        self.content = ctk.CTkFrame(self, fg_color="transparent")
        self.content.pack(side="left", fill="both", expand=True, padx=25, pady=20)
        self.navigate("Preparação")

    def navigate(self, name):
        self.page = name
        for n, b in self.buttons.items():
            b.configure(fg_color="#154d70" if n == name else "#21699c")
        for w in self.content.winfo_children():
            w.destroy()
        if name == "Preparação":
            self.dashboard()
        else:
            self.table_page(self.modules[name])

    def heading(self, parent, title, subtitle):
        ctk.CTkLabel(
            parent, text=title, font=("Segoe UI", 28, "bold"), anchor="w"
        ).pack(fill="x", pady=(0, 4))
        ctk.CTkLabel(parent, text=subtitle, text_color="gray60", anchor="w").pack(
            fill="x", pady=(0, 25)
        )

    def dashboard(self):
        p = ctk.CTkScrollableFrame(self.content, fg_color="transparent")
        p.pack(fill="both", expand=True)
        self.heading(
            p, "Preparação do Ambiente", "Parte I — Configuração inicial do projeto"
        )
        info = ctk.CTkFrame(p, fg_color="#292929")
        info.pack(fill="x", pady=(0, 18))
        ctk.CTkLabel(
            info,
            justify="left",
            anchor="w",
            text="Instituição: Universidade de Santiago\nGrupo: USPraia-G1\nTema: Gestão de Clínica\nDisciplina: Administração de Sistemas e Bases de Dados\nAno letivo: 2026/2027\nSistema: "
            + platform.system()
            + " "
            + platform.release(),
        ).pack(fill="x", padx=20, pady=20)
        cards = ctk.CTkFrame(p, fg_color="transparent")
        cards.pack(fill="x")
        for i in range(3):
            cards.grid_columnconfigure(i, weight=1, uniform="cards")
        self.metrics = {}
        for i, (label, value) in enumerate(
            [
                ("CPU do computador", "—"),
                ("Memória RAM", "—"),
                ("Disco do projeto", "—"),
                ("Python", platform.python_version()),
                ("Ligação MySQL", "Ligado"),
                ("Porta configurada", "3307"),
            ]
        ):
            card = ctk.CTkFrame(cards, fg_color="#292929", height=105)
            card.grid(row=i // 3, column=i % 3, sticky="nsew", padx=6, pady=8)
            card.grid_propagate(False)
            card.grid_columnconfigure(0, weight=1)
            ctk.CTkLabel(card, text=label, text_color="gray60").grid(
                row=0, column=0, pady=(15, 5)
            )
            v = ctk.CTkLabel(card, text=value, font=("Segoe UI", 24, "bold"))
            v.grid(row=1, column=0)
            self.metrics[label] = v
        conf = ctk.CTkFrame(p, fg_color="#292929")
        conf.pack(fill="x", pady=18)
        ctk.CTkLabel(
            conf, text="Configuração MySQL", font=("Segoe UI", 21, "bold")
        ).pack(anchor="w", padx=20, pady=18)
        ctk.CTkLabel(
            conf,
            justify="left",
            text=f"Servidor: 127.0.0.1\nPorta: 3307\nUtilizador: {self.username}\n\nSchema clínico: gestao_clinica\nSchema de segurança: clinica_seguranca\nSchema DBA: clinica_dba",
        ).pack(anchor="w", padx=20)
        self.status = ctk.CTkLabel(
            conf, text="Sessão MySQL estabelecida.", text_color="#79c99e"
        )
        self.status.pack(anchor="w", padx=20, pady=15)
        ctk.CTkButton(
            conf, text="Testar ligação MySQL", command=self.test_connection
        ).pack(anchor="w", padx=20, pady=(0, 8))
        ctk.CTkButton(
            conf, text="Actualizar indicadores", command=self.refresh_metrics
        ).pack(anchor="w", padx=20, pady=(0, 20))
        self.refresh_metrics()

    def refresh_metrics(self):
        for key, value in [
            ("CPU do computador", psutil.cpu_percent(interval=0.1)),
            ("Memória RAM", psutil.virtual_memory().percent),
            (
                "Disco do projeto",
                shutil.disk_usage(Path(__file__).resolve().parent).used
                / shutil.disk_usage(Path(__file__).resolve().parent).total
                * 100,
            ),
        ]:
            self.metrics[key].configure(text=f"{value:.1f}%")

    def test_connection(self):
        try:
            with self.conn.cursor() as c:
                c.execute("SELECT @@port")
                port = c.fetchone()[0]
            self.status.configure(
                text=f"Ligação confirmada — porta {port}", text_color="#79c99e"
            )
            self.metrics["Ligação MySQL"].configure(text="Ligado")
        except Exception as e:
            self.status.configure(text="Falha na ligação", text_color="#ef8888")
            self.metrics["Ligação MySQL"].configure(text="Erro")
            messagebox.showerror("MySQL", str(e))

    def table_page(self, table):
        self.heading(
            self.content, self.page, "Gestão de Clínica — consulta de registos"
        )
        bar = ctk.CTkFrame(self.content)
        bar.pack(fill="x", pady=(0, 12))
        ctk.CTkButton(bar, text="Actualizar", command=lambda: self.load(table)).pack(
            side="left", padx=6, pady=8
        )
        adicionar_acoes(self, bar)
        for label, permission, proc, fields in ACTIONS.get(self.page, []):
            if self.sessao.tem_permissao(permission):
                ctk.CTkButton(
                    bar,
                    text=label,
                    command=lambda p=proc, f=fields, k=permission: self.run_action(
                        p, f, k
                    ),
                ).pack(side="left", padx=4)
        frame = ctk.CTkFrame(self.content)
        frame.pack(fill="both", expand=True)
        frame.grid_rowconfigure(0, weight=1)
        frame.grid_columnconfigure(0, weight=1)
        style = ttk.Style(self)
        style.theme_use("clam")
        style.configure(
            "Clinic.Treeview",
            background="#292929",
            fieldbackground="#292929",
            foreground="#eeeeee",
            rowheight=32,
            borderwidth=0,
        )
        style.configure(
            "Clinic.Treeview.Heading",
            background="#353535",
            foreground="#eeeeee",
            font=("Segoe UI", 10, "bold"),
        )
        style.map("Clinic.Treeview", background=[("selected", "#21699c")])
        self.tree = ttk.Treeview(
            frame, show="headings", style="Clinic.Treeview", selectmode="browse"
        )
        self.tree.grid(row=0, column=0, sticky="nsew")
        for orient, row, col, sticky, cmd in [
            ("vertical", 0, 1, "ns", self.tree.yview),
            ("horizontal", 1, 0, "ew", self.tree.xview),
        ]:
            sb = ttk.Scrollbar(frame, orient=orient, command=cmd)
            sb.grid(row=row, column=col, sticky=sticky)
            self.tree.configure(
                **{
                    (
                        "yscrollcommand" if orient == "vertical" else "xscrollcommand"
                    ): sb.set
                }
            )
        self.count = ctk.CTkLabel(self.content, text="", anchor="w")
        self.count.pack(fill="x")
        self.load(table)

    def load(self, table):
        if table not in self.modules.values():
            return
        self.pk = None
        try:
            with self.conn.cursor() as c:
                ordem = {
                    "Utilizadores": "usuario_id",
                    "Auditoria": "acesso_id DESC",
                    "Incidentes": "incidente_id DESC",
                    "Backups": "backup_id DESC",
                    "Restauros": "restauro_id DESC",
                    "Monitorização": "monitorizacao_id DESC",
                    "Armazenamento": "total_mb DESC",
                }.get(self.page) if self.sessao.perfil == "DBA" else None
                c.execute("SELECT * FROM " + table + (" ORDER BY " + ordem if ordem else "") + " LIMIT 500")
                rows = c.fetchall()
                cols = c.column_names
            self.tree.delete(*self.tree.get_children())
            self.tree["columns"] = cols
            for col in cols:
                self.tree.heading(col, text=col.replace("_", " ").capitalize())
                self.tree.column(col, width=155, minwidth=85, stretch=False)
            for row in rows:
                self.tree.insert(
                    "", "end", values=["" if v is None else v for v in row]
                )
            self.count.configure(text=f"{len(rows)} registos apresentados (limite 500)")
            if table == "pacientes":
                self.pk = next((x for x in ("paciente_id", "id") if x in cols), None)
        except Exception as e:
            messagebox.showerror("Consulta", str(e))

    def abrir_form_tratamento(self):
        self.sessao.exigir_permissao("TRATAMENTOS_GERIR")
        tabela = self.modules["Tratamentos"]
        TratamentoForm(
            parent=self,
            sessao=self.sessao,
            callback=lambda: self.load(tabela),
        )

    def abrir_form_diagnostico(self):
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

    def run_action(self, proc, fields, permission):
        try:
            self.sessao.exigir_permissao(permission)

            if proc == "sp_atualizar_diagnostico":
                self.abrir_form_diagnostico()
                return

            if proc in ("sp_cadastrar_paciente", "sp_agendar_consulta"):
                operacao = "paciente" if proc == "sp_cadastrar_paciente" else "agenda"
                pagina = "Pacientes" if operacao == "paciente" else "Agenda"
                if self.sessao.perfil != "RECECIONISTA" or self.page != pagina:
                    raise PermissionError("Operação não autorizada.")
                tabela = self.modules[pagina]
                RecepcaoForm(self, self.sessao, operacao, callback=lambda: self.load(tabela))
                return

            if proc in ("sp_emitir_fatura", "sp_registar_pagamento"):
                operacao = "fatura" if proc == "sp_emitir_fatura" else "pagamento"
                pagina = "Faturas" if operacao == "fatura" else "Pagamentos"
                if self.sessao.perfil != "FINANCEIRO" or self.page != pagina:
                    raise PermissionError("Operação não autorizada.")
                tabela = self.modules[pagina]
                FinanceiroForm(self, self.sessao, operacao, callback=lambda: self.load(tabela))
                return

            if proc == "sp_registar_tratamento":
                self.abrir_form_tratamento()
                return

            args = []
            for field in fields:
                value = simpledialog.askstring("Operação", field, parent=self)
                if value is None:
                    return
                args.append(value.strip() or None)

            if not messagebox.askyesno("Confirmar", "Executar operação?", parent=self):
                return

            chamar_procedure(self.conn, "gestao_clinica." + proc, tuple(args))
            self.load(self.modules[self.page])
        except Exception as e:
            messagebox.showerror("Operação", str(e), parent=self)

    def logout(self):
        if self.conn:
            self.conn.close()
            self.conn = None
        self.username = ""
        self.login_screen()

    def close(self):
        if self.conn:
            self.conn.close()
        self.destroy()


if __name__ == "__main__":
    App().mainloop()

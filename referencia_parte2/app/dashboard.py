
import customtkinter as ctk

from tkinter import ttk, messagebox

import mysql.connector

from database import consultar, chamar_procedure


MODULOS = {

    "DBA": [

        (
            "Utilizadores",
            "USUARIOS_GERIR",
            "SELECT * FROM "
            "clinica_seguranca."
            "vw_utilizadores_administracao"
        ),

        (
            "Auditoria",
            "AUDITORIA_CONSULTAR",
            "SELECT * FROM "
            "clinica_seguranca.registo_acessos "
            "ORDER BY data_acesso DESC LIMIT 200"
        ),

        (
            "Incidentes",
            "INCIDENTES_GERIR",
            "SELECT * FROM clinica_dba.incidentes"
        ),

        (
            "Backups",
            "BACKUP_GERIR",
            "SELECT * FROM "
            "clinica_dba.registo_backups"
        ),

        (
            "Restauros",
            "RESTAURO_GERIR",
            "SELECT * FROM "
            "clinica_dba.registo_restauros"
        ),

        (
            "Monitorização",
            "MONITORIZAR",
            "SELECT * FROM clinica_dba.monitorizacao "
            "ORDER BY data_registo DESC LIMIT 200"
        )
    ],

    "MEDICO": [

        (
            "Meus pacientes",
            "PACIENTES_CONSULTAR",
            "SELECT * FROM "
            "gestao_clinica.vw_meus_pacientes"
        ),

        (
            "Minhas consultas",
            "CONSULTAS_CONSULTAR",
            "SELECT * FROM "
            "gestao_clinica.vw_minhas_consultas"
        ),

        (
            "Tratamentos",
            "TRATAMENTOS_GERIR",
            "SELECT * FROM gestao_clinica.tratamentos"
        )
    ],

    "RECECIONISTA": [

        (
            "Pacientes",
            "PACIENTES_CONSULTAR",
            "SELECT paciente_id, nome, telefone, "
            "email, estado "
            "FROM gestao_clinica.pacientes"
        ),

        (
            "Agenda",
            "CONSULTAS_CONSULTAR",
            "SELECT * FROM "
            "gestao_clinica.vw_agenda_recepcao"
        )
    ],

    "FINANCEIRO": [

        (
            "Faturas",
            "FATURAS_GERIR",
            "SELECT * FROM "
            "gestao_clinica.vw_financeiro_seguro"
        ),

        (
            "Consultas para faturação",
            "FATURAS_GERIR",
            "SELECT * FROM "
            "gestao_clinica.vw_consultas_faturacao"
        ),

        (
            "Pagamentos e saldos",
            "PAGAMENTOS_GERIR",
            "SELECT * FROM "
            "gestao_clinica.vw_financeiro_seguro"
        )
    ]
}


class DashboardView(ctk.CTkFrame):

    def __init__(
        self,
        master,
        sessao,
        on_logout
    ):

        super().__init__(master)

        self.sessao = sessao
        self.on_logout = on_logout

        self.pack(
            fill="both",
            expand=True
        )

        self.criar_interface()

    def criar_interface(self):

        self.sidebar = ctk.CTkFrame(
            self,
            width=240,
            corner_radius=0,
            fg_color="#17365D"
        )

        self.sidebar.pack(
            side="left",
            fill="y"
        )

        self.sidebar.pack_propagate(False)

        ctk.CTkLabel(
            self.sidebar,
            text="GESTÃO CLÍNICA",
            text_color="white",
            font=("Arial", 19, "bold")
        ).pack(pady=(25, 10))

        ctk.CTkLabel(
            self.sidebar,
            text=self.sessao.nome,
            text_color="white",
            wraplength=210
        ).pack(pady=5)

        ctk.CTkLabel(
            self.sidebar,
            text=self.sessao.perfil,
            text_color="#9CCBFF"
        ).pack(pady=(0, 25))

        for titulo, permissao, sql in MODULOS.get(
            self.sessao.perfil, []
        ):

            if self.sessao.tem_permissao(permissao):

                ctk.CTkButton(
                    self.sidebar,
                    text=titulo,
                    height=38,
                    anchor="w",
                    fg_color="transparent",
                    hover_color="#28527A",
                    command=lambda t=titulo,
                                   p=permissao,
                                   s=sql: self.abrir_modulo(
                                       t, p, s
                                   )
                ).pack(
                    fill="x",
                    padx=12,
                    pady=4
                )

        ctk.CTkButton(
            self.sidebar,
            text="Terminar sessão",
            fg_color="#B91C1C",
            hover_color="#991B1B",
            command=self.logout
        ).pack(
            side="bottom",
            fill="x",
            padx=15,
            pady=20
        )

        self.conteudo = ctk.CTkFrame(
            self,
            fg_color="transparent"
        )

        self.conteudo.pack(
            side="right",
            fill="both",
            expand=True,
            padx=20,
            pady=20
        )

        self.titulo = ctk.CTkLabel(
            self.conteudo,
            text="Painel de controlo",
            font=("Arial", 25, "bold")
        )

        self.titulo.pack(
            anchor="w",
            pady=(5, 20)
        )

        self.area_dados = ctk.CTkFrame(
            self.conteudo
        )

        self.area_dados.pack(
            fill="both",
            expand=True
        )

        ctk.CTkLabel(
            self.area_dados,
            text="Selecione um módulo no menu lateral."
        ).pack(pady=40)

    def abrir_modulo(
        self,
        titulo,
        permissao,
        sql
    ):

        try:

            self.sessao.exigir_permissao(
                permissao
            )

            dados = consultar(
                self.sessao.conexao,
                sql
            )

            self.titulo.configure(text=titulo)

            for widget in (
                self.area_dados.winfo_children()
            ):

                widget.destroy()

            if not dados:

                ctk.CTkLabel(
                    self.area_dados,
                    text="Não existem registos."
                ).pack(pady=30)

            else:

                colunas = list(dados[0].keys())

                tabela = ttk.Treeview(
                    self.area_dados,
                    columns=colunas,
                    show="headings"
                )

                scroll_y = ttk.Scrollbar(
                    self.area_dados,
                    orient="vertical",
                    command=tabela.yview
                )

                scroll_x = ttk.Scrollbar(
                    self.area_dados,
                    orient="horizontal",
                    command=tabela.xview
                )

                tabela.configure(
                    yscrollcommand=scroll_y.set,
                    xscrollcommand=scroll_x.set
                )

                self.area_dados.grid_rowconfigure(
                    0, weight=1
                )

                self.area_dados.grid_columnconfigure(
                    0, weight=1
                )

                tabela.grid(
                    row=0,
                    column=0,
                    sticky="nsew"
                )

                scroll_y.grid(
                    row=0,
                    column=1,
                    sticky="ns"
                )

                scroll_x.grid(
                    row=1,
                    column=0,
                    sticky="ew"
                )

                for coluna in colunas:

                    tabela.heading(
                        coluna,
                        text=coluna.replace(
                            "_", " "
                        ).title()
                    )

                    tabela.column(
                        coluna,
                        width=150,
                        anchor="w"
                    )

                for registo in dados:

                    tabela.insert(
                        "",
                        "end",
                        values=[
                            registo[c]
                            if registo[c] is not None
                            else ""
                            for c in colunas
                        ]
                    )

            chamar_procedure(
                self.sessao.conexao,
                "clinica_seguranca."
                "sp_registar_atividade",
                (
                    titulo,
                    "CONSULTAR",
                    "Consulta de módulo",
                    "SUCESSO"
                )
            )

        except (
            PermissionError,
            mysql.connector.Error
        ):

            messagebox.showerror(
                "Acesso negado",
                "Operação não autorizada "
                "ou ligação indisponível."
            )

    def logout(self):

        try:

            chamar_procedure(
                self.sessao.conexao,
                "clinica_seguranca."
                "sp_registar_atividade",
                (
                    "SEGURANCA",
                    "LOGOUT",
                    "Sessão terminada",
                    "SUCESSO"
                )
            )

        except mysql.connector.Error:

            pass

        finally:

            self.sessao.terminar()
            self.on_logout()

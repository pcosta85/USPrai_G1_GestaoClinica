import customtkinter as ctk

from tkinter import ttk
from tkinter import messagebox

from app.armazenamento import (

    ArmazenamentoRepository,

    obter_disco,

    obter_diretorios

)


class ArmazenamentoView(ctk.CTkFrame):

    def __init__(self, master, sessao):

        super().__init__(master)

        self.sessao = sessao

        self.sessao.exigir_permissao(
            "INCIDENTES_GERIR"
        )

        self.repository = ArmazenamentoRepository(
            self.sessao.conexao
        )

        self.pack(
            fill="both",
            expand=True,
            padx=10,
            pady=10
        )

        self.criar_interface()

        self.atualizar()


    def criar_interface(self):

        cabecalho = ctk.CTkFrame(
            self,
            fg_color="transparent"
        )

        cabecalho.pack(
            fill="x",
            padx=15,
            pady=15
        )

        ctk.CTkLabel(

            cabecalho,

            text="Gestão de armazenamento",

            font=("Arial", 25, "bold")

        ).pack(side="left")

        ctk.CTkButton(

            cabecalho,

            text="Atualizar",

            command=self.atualizar,

            width=120

        ).pack(side="right")


        self.cards = ctk.CTkFrame(
            self,
            fg_color="transparent"
        )

        self.cards.pack(
            fill="x",
            padx=15,
            pady=5
        )

        for coluna in range(4):

            self.cards.grid_columnconfigure(
                coluna,
                weight=1
            )

        self.lbl_schemas = self.criar_card(
            "Schemas", 0
        )

        self.lbl_tabelas = self.criar_card(
            "Tabelas", 1
        )

        self.lbl_tamanho = self.criar_card(
            "Tamanho total", 2
        )

        self.lbl_livre = self.criar_card(
            "Espaço livre", 3
        )


        frame_disco = ctk.CTkFrame(self)

        frame_disco.pack(
            fill="x",
            padx=15,
            pady=10
        )

        self.lbl_disco = ctk.CTkLabel(

            frame_disco,

            text="Utilização do disco",

            font=("Arial", 15, "bold")

        )

        self.lbl_disco.pack(
            anchor="w",
            padx=15,
            pady=(10, 5)
        )

        self.progresso = ctk.CTkProgressBar(
            frame_disco
        )

        self.progresso.pack(
            fill="x",
            padx=15,
            pady=10
        )

        self.progresso.set(0)

        self.lbl_estado = ctk.CTkLabel(
            frame_disco,
            text="Estado: --"
        )

        self.lbl_estado.pack(
            anchor="w",
            padx=15,
            pady=(0, 10)
        )


        self.abas = ctk.CTkTabview(self)

        self.abas.pack(
            fill="both",
            expand=True,
            padx=15,
            pady=10
        )

        self.abas.add("Schemas")

        self.abas.add("Tabelas")

        self.abas.add("Diretórios")


        self.tree_schemas = self.criar_tabela(

            self.abas.tab("Schemas"),

            (

                "Schema",
                "Tabelas",
                "Dados MB",
                "Índices MB",
                "Total MB"

            )

        )

        self.tree_tabelas = self.criar_tabela(

            self.abas.tab("Tabelas"),

            (

                "Schema",
                "Tabela",
                "Motor",
                "Registos estimados",
                "Total MB"

            )

        )

        self.tree_diretorios = self.criar_tabela(

            self.abas.tab("Diretórios"),

            (

                "Diretório",
                "Ficheiros",
                "Tamanho MB",
                "Estado"

            )

        )


    def criar_card(self, titulo, coluna):

        frame = ctk.CTkFrame(
            self.cards
        )

        frame.grid(

            row=0,

            column=coluna,

            sticky="nsew",

            padx=5,

            pady=5

        )

        ctk.CTkLabel(

            frame,

            text=titulo,

            font=("Arial", 13)

        ).pack(pady=(12, 3))

        valor = ctk.CTkLabel(

            frame,

            text="--",

            font=("Arial", 24, "bold")

        )

        valor.pack(
            pady=(3, 12)
        )

        return valor


    def criar_tabela(self, master, colunas):

        frame = ctk.CTkFrame(master)

        frame.pack(
            fill="both",
            expand=True
        )

        frame.grid_rowconfigure(
            0, weight=1
        )

        frame.grid_columnconfigure(
            0, weight=1
        )

        tree = ttk.Treeview(

            frame,

            columns=colunas,

            show="headings"

        )

        for coluna in colunas:

            tree.heading(
                coluna,
                text=coluna
            )

            tree.column(

                coluna,

                width=140,

                minwidth=80,

                anchor="center"

            )

        scroll_y = ttk.Scrollbar(

            frame,

            orient="vertical",

            command=tree.yview

        )

        scroll_x = ttk.Scrollbar(

            frame,

            orient="horizontal",

            command=tree.xview

        )

        tree.configure(

            yscrollcommand=scroll_y.set,

            xscrollcommand=scroll_x.set

        )

        tree.grid(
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

        return tree


    @staticmethod
    def limpar_tabela(tree):

        for item in tree.get_children():

            tree.delete(item)


    def atualizar(self):

        try:

            self.sessao.exigir_permissao(
                "INCIDENTES_GERIR"
            )

            disco = obter_disco()

            schemas = self.repository.obter_schemas()

            tabelas = self.repository.obter_tabelas()

            diretorios = obter_diretorios()

            total_tabelas = sum(

                int(item["total_tabelas"])

                for item in schemas

            )

            total_mb = sum(

                float(item["total_mb"] or 0)

                for item in schemas

            )

            self.lbl_schemas.configure(
                text=str(len(schemas))
            )

            self.lbl_tabelas.configure(
                text=str(total_tabelas)
            )

            self.lbl_tamanho.configure(
                text=f"{total_mb:.2f} MB"
            )

            self.lbl_livre.configure(
                text=f"{disco['livre_gb']:.2f} GB"
            )

            self.lbl_disco.configure(

                text=(

                    f"Utilização do disco: "

                    f"{disco['percentagem']}%"

                )

            )

            self.progresso.set(
                disco["percentagem"] / 100
            )

            cores = {

                "NORMAL": "#16a34a",

                "ATENÇÃO": "#ca8a04",

                "ALERTA": "#ea580c",

                "CRÍTICO": "#dc2626"

            }

            cor = cores[disco["estado"]]

            self.progresso.configure(
                progress_color=cor
            )

            self.lbl_estado.configure(

                text=f"Estado: {disco['estado']}",

                text_color=cor

            )


            self.limpar_tabela(
                self.tree_schemas
            )

            for item in schemas:

                self.tree_schemas.insert(

                    "",

                    "end",

                    values=(

                        item["schema_nome"],

                        item["total_tabelas"],

                        item["dados_mb"],

                        item["indices_mb"],

                        item["total_mb"]

                    )

                )


            self.limpar_tabela(
                self.tree_tabelas
            )

            for item in tabelas:

                self.tree_tabelas.insert(

                    "",

                    "end",

                    values=(

                        item["schema_nome"],

                        item["tabela"],

                        item["motor"],

                        item["registos_estimados"],

                        item["total_mb"]

                    )

                )


            self.limpar_tabela(
                self.tree_diretorios
            )

            for item in diretorios:

                if not item["disponivel"]:

                    estado = "Indisponível"

                elif item["erros"]:

                    estado = "Leitura parcial"

                else:

                    estado = "OK"

                self.tree_diretorios.insert(

                    "",

                    "end",

                    values=(

                        item["diretorio"],

                        item["ficheiros"],

                        item["tamanho_mb"],

                        estado

                    )

                )

        except Exception:

            messagebox.showerror(

                "Armazenamento",

                "Não foi possível atualizar os dados. "

                "Verifique a ligação e as permissões."

            )

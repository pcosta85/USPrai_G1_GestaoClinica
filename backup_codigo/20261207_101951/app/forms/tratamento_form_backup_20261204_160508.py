
from decimal import Decimal

import customtkinter as ctk

from tkinter import messagebox

from app.database import consultar, chamar_procedure


class TratamentoForm(ctk.CTkToplevel):

    def __init__(
        self,
        parent,
        sessao,
        callback=None
    ):

        sessao.exigir_permissao(
            "TRATAMENTOS_GERIR"
        )

        super().__init__(parent)

        self.parent = parent
        self.sessao = sessao
        self.conn = sessao.conexao
        self.callback = callback

        self.consultas = {}
        self.tratamentos = {}

        self.title("Registar tratamento")
        self.geometry("680x680")
        self.minsize(600, 580)

        self.transient(parent)

        self.protocol(
            "WM_DELETE_WINDOW",
            self.destroy
        )

        self.consulta_var = ctk.StringVar()
        self.tratamento_var = ctk.StringVar()
        self.quantidade_var = ctk.StringVar(value="1")
        self.preco_var = ctk.StringVar(value="0,00 CVE")
        self.subtotal_var = ctk.StringVar(value="0,00 CVE")

        self.criar_interface()

        self.quantidade_var.trace_add(
            "write",
            self.calcular_subtotal
        )

        self.carregar_dados()

        self.update_idletasks()
        self.centralizar()
        self.grab_set()
        self.focus()


    def centralizar(self):

        largura = self.winfo_width()
        altura = self.winfo_height()

        x = (
            self.parent.winfo_rootx()
            + (self.parent.winfo_width() - largura) // 2
        )

        y = (
            self.parent.winfo_rooty()
            + (self.parent.winfo_height() - altura) // 2
        )

        self.geometry(f"+{max(0, x)}+{max(0, y)}")


    @staticmethod
    def formatar_moeda(valor):

        texto = f"{valor:,.2f}"

        texto = (
            texto.replace(",", "X")
            .replace(".", ",")
            .replace("X", ".")
        )

        return f"{texto} CVE"


    def criar_interface(self):

        painel = ctk.CTkScrollableFrame(
            self,
            fg_color="transparent"
        )

        painel.pack(
            fill="both",
            expand=True,
            padx=25,
            pady=20
        )

        ctk.CTkLabel(
            painel,
            text="Registar tratamento",
            font=("Segoe UI", 26, "bold"),
            anchor="w"
        ).pack(fill="x")

        ctk.CTkLabel(
            painel,
            text="Gestão Clínica | USPraia-G1 | MEDICO",
            text_color="gray65",
            anchor="w"
        ).pack(
            fill="x",
            pady=(0, 20)
        )

        # Consulta

        ctk.CTkLabel(
            painel,
            text="Consulta",
            anchor="w"
        ).pack(fill="x")

        self.combo_consulta = ctk.CTkComboBox(
            painel,
            variable=self.consulta_var,
            values=["A carregar..."],
            state="readonly",
            height=40
        )

        self.combo_consulta.pack(
            fill="x",
            pady=(4, 15)
        )

        # Tratamento

        ctk.CTkLabel(
            painel,
            text="Tratamento",
            anchor="w"
        ).pack(fill="x")

        self.combo_tratamento = ctk.CTkComboBox(
            painel,
            variable=self.tratamento_var,
            values=["A carregar..."],
            state="readonly",
            command=self.selecionar_tratamento,
            height=40
        )

        self.combo_tratamento.pack(
            fill="x",
            pady=(4, 15)
        )

        # Quantidade e preço

        linha = ctk.CTkFrame(
            painel,
            fg_color="transparent"
        )

        linha.pack(fill="x", pady=(0, 15))

        linha.grid_columnconfigure(0, weight=1)
        linha.grid_columnconfigure(1, weight=1)

        ctk.CTkLabel(
            linha,
            text="Quantidade"
        ).grid(row=0, column=0, sticky="w")

        ctk.CTkLabel(
            linha,
            text="Preço unitário"
        ).grid(
            row=0,
            column=1,
            sticky="w",
            padx=(10, 0)
        )

        self.entry_quantidade = ctk.CTkEntry(
            linha,
            textvariable=self.quantidade_var,
            height=40
        )

        self.entry_quantidade.grid(
            row=1,
            column=0,
            sticky="ew",
            pady=4
        )

        self.entry_preco = ctk.CTkEntry(
            linha,
            textvariable=self.preco_var,
            state="readonly",
            height=40
        )

        self.entry_preco.grid(
            row=1,
            column=1,
            sticky="ew",
            padx=(10, 0),
            pady=4
        )

        # Observações

        ctk.CTkLabel(
            painel,
            text="Observações",
            anchor="w"
        ).pack(fill="x")

        self.observacoes = ctk.CTkTextbox(
            painel,
            height=100,
            font=("Segoe UI", 13)
        )

        self.observacoes.pack(
            fill="x",
            pady=(4, 15)
        )

        # Subtotal

        resumo = ctk.CTkFrame(
            painel,
            fg_color="#303030"
        )

        resumo.pack(fill="x", pady=(0, 20))

        ctk.CTkLabel(
            resumo,
            text="Valor total do tratamento",
            text_color="gray70"
        ).pack(pady=(10, 0))

        ctk.CTkLabel(
            resumo,
            textvariable=self.subtotal_var,
            font=("Segoe UI", 28, "bold"),
            text_color="#79c99e"
        ).pack(pady=(0, 12))

        # Botões

        botoes = ctk.CTkFrame(
            painel,
            fg_color="transparent"
        )

        botoes.pack(fill="x")

        botoes.grid_columnconfigure(0, weight=1)
        botoes.grid_columnconfigure(1, weight=1)

        ctk.CTkButton(
            botoes,
            text="Cancelar",
            fg_color="#555555",
            hover_color="#444444",
            height=42,
            command=self.destroy
        ).grid(
            row=0,
            column=0,
            sticky="ew",
            padx=(0, 5)
        )

        self.btn_registar = ctk.CTkButton(
            botoes,
            text="Registar tratamento",
            height=42,
            state="disabled",
            command=self.registar
        )

        self.btn_registar.grid(
            row=0,
            column=1,
            sticky="ew",
            padx=(5, 0)
        )


    def carregar_dados(self):

        try:

            consultas = consultar(
                self.conn,
                """
                SELECT
                    consulta_id,
                    paciente,
                    data_consulta,
                    estado
                FROM gestao_clinica.vw_minhas_consultas
                ORDER BY data_consulta DESC
                """
            )

            tratamentos = consultar(
                self.conn,
                """
                SELECT
                    tratamento_id,
                    nome,
                    preco
                FROM gestao_clinica.vw_catalogo_tratamentos
                ORDER BY nome
                """
            )

            for consulta in consultas:

                data = consulta[
                    "data_consulta"
                ].strftime("%d/%m/%Y %H:%M")

                texto = (
                    f"{consulta['consulta_id']} | "
                    f"{consulta['paciente']} | "
                    f"{data} | "
                    f"{consulta['estado']}"
                )

                self.consultas[texto] = consulta

            for tratamento in tratamentos:

                texto = (
                    f"{tratamento['tratamento_id']} - "
                    f"{tratamento['nome']}"
                )

                self.tratamentos[texto] = tratamento

            lista_consultas = list(self.consultas)

            lista_tratamentos = list(self.tratamentos)

            self.combo_consulta.configure(
                values=lista_consultas
                or ["Sem consultas disponíveis"]
            )

            self.combo_tratamento.configure(
                values=lista_tratamentos
                or ["Sem tratamentos disponíveis"]
            )

            self.consulta_var.set(
                lista_consultas[0]
                if lista_consultas
                else "Sem consultas disponíveis"
            )

            self.tratamento_var.set(
                lista_tratamentos[0]
                if lista_tratamentos
                else "Sem tratamentos disponíveis"
            )

            self.calcular_subtotal()

        except Exception as erro:

            self.btn_registar.configure(
                state="disabled"
            )

            messagebox.showerror(
                "Erro de consulta",
                str(erro),
                parent=self
            )


    def selecionar_tratamento(self, valor):

        self.calcular_subtotal()


    def calcular_subtotal(self, *_):

        tratamento = self.tratamentos.get(
            self.tratamento_var.get()
        )

        if not tratamento:

            self.preco_var.set("0,00 CVE")
            self.subtotal_var.set("0,00 CVE")

            self.btn_registar.configure(
                state="disabled"
            )

            return

        preco = Decimal(
            str(tratamento["preco"])
        )

        self.preco_var.set(
            self.formatar_moeda(preco)
        )

        try:

            quantidade = int(
                self.quantidade_var.get()
            )

            if not 1 <= quantidade <= 4294967295:
                raise ValueError

        except ValueError:

            self.subtotal_var.set(
                "Quantidade inválida"
            )

            self.btn_registar.configure(
                state="disabled"
            )

            return

        subtotal = preco * quantidade

        self.subtotal_var.set(
            self.formatar_moeda(subtotal)
        )

        self.btn_registar.configure(
            state="normal"
            if self.consultas
            else "disabled"
        )


    def registar(self):

        try:

            self.sessao.exigir_permissao(
                "TRATAMENTOS_GERIR"
            )

            consulta = self.consultas.get(
                self.consulta_var.get()
            )

            tratamento = self.tratamentos.get(
                self.tratamento_var.get()
            )

            if not consulta:

                raise ValueError(
                    "Selecione uma consulta válida."
                )

            if not tratamento:

                raise ValueError(
                    "Selecione um tratamento válido."
                )

            quantidade = int(
                self.quantidade_var.get()
            )

            if not 1 <= quantidade <= 4294967295:

                raise ValueError(
                    "Quantidade inválida."
                )

            observacoes = self.observacoes.get(
                "1.0",
                "end"
            ).strip()

            preco = Decimal(
                str(tratamento["preco"])
            )

            subtotal = preco * quantidade

            confirmar = messagebox.askyesno(
                "Confirmar tratamento",
                (
                    f"Consulta: {consulta['consulta_id']}\n"
                    f"Paciente: {consulta['paciente']}\n"
                    f"Tratamento: {tratamento['nome']}\n"
                    f"Quantidade: {quantidade}\n"
                    f"Subtotal estimado: "
                    f"{self.formatar_moeda(subtotal)}\n\n"
                    "Confirma o registo?"
                ),
                parent=self
            )

            if not confirmar:
                return

            self.btn_registar.configure(
                state="disabled"
            )

            chamar_procedure(
                self.conn,
                "gestao_clinica.sp_registar_tratamento",
                (
                    consulta["consulta_id"],
                    tratamento["tratamento_id"],
                    quantidade,
                    observacoes or None
                )
            )

        except Exception as erro:

            messagebox.showerror(
                "Erro no registo",
                str(erro),
                parent=self
            )

            self.calcular_subtotal()

            return

        messagebox.showinfo(
            "Sucesso",
            "Tratamento registado com sucesso.",
            parent=self
        )

        self.destroy()

        if self.callback:
            self.callback()

import platform
import threading
import queue

from tkinter import messagebox

import customtkinter as ctk

import psutil

from config.settings import BASE_DIR, INSTITUICAO, GRUPO, TEMA, DISCIPLINA, ANO_LETIVO


class SetupView(ctk.CTk):
    def __init__(self, config, database, logger):

        super().__init__()

        self.config = config

        self.database = database

        self.logger = logger

        self.resultados = queue.Queue()

        self.cards = {}

        # ==================================
        # CONFIGURACAO DA JANELA
        # ==================================

        self.title(self.config.app_name)

        self.geometry("1100x720")

        self.minsize(850, 600)

        self.protocol("WM_DELETE_WINDOW", self.fechar)

        self.grid_columnconfigure(1, weight=1)

        self.grid_rowconfigure(0, weight=1)

        # ==================================
        # COMPONENTES
        # ==================================

        self.criar_sidebar()

        self.criar_conteudo()

        self.atualizar_recursos()

        self.verificar_resultados()

    # ======================================
    # MENU LATERAL
    # ======================================

    def criar_sidebar(self):

        sidebar = ctk.CTkFrame(self, width=230, corner_radius=0)

        sidebar.grid(row=0, column=0, sticky="nsew")

        sidebar.grid_propagate(False)

        sidebar.grid_columnconfigure(0, weight=1)

        sidebar.grid_rowconfigure(8, weight=1)

        ctk.CTkLabel(
            sidebar, text="GESTÃO CLÍNICA", font=ctk.CTkFont(size=21, weight="bold")
        ).grid(row=0, column=0, padx=15, pady=(30, 5))

        ctk.CTkLabel(sidebar, text=GRUPO, text_color="gray").grid(
            row=1, column=0, pady=(0, 30)
        )

        ctk.CTkButton(
            sidebar, text="Preparação", height=42, command=self.atualizar_recursos
        ).grid(row=2, column=0, padx=15, pady=6, sticky="ew")

        ctk.CTkButton(sidebar, text="Pacientes", state="disabled").grid(
            row=3, column=0, padx=15, pady=6, sticky="ew"
        )

        ctk.CTkButton(sidebar, text="Médicos", state="disabled").grid(
            row=4, column=0, padx=15, pady=6, sticky="ew"
        )

        ctk.CTkButton(sidebar, text="Consultas", state="disabled").grid(
            row=5, column=0, padx=15, pady=6, sticky="ew"
        )

        ctk.CTkButton(sidebar, text="Tratamentos", state="disabled").grid(
            row=6, column=0, padx=15, pady=6, sticky="ew"
        )

        ctk.CTkButton(sidebar, text="Pagamentos", state="disabled").grid(
            row=7, column=0, padx=15, pady=6, sticky="ew"
        )

        ctk.CTkLabel(
            sidebar, text=(f"Versão {self.config.app_version}"), text_color="gray"
        ).grid(row=9, column=0, pady=10)

        ctk.CTkButton(
            sidebar,
            text="Sair",
            fg_color="#A93226",
            hover_color="#922B21",
            command=self.fechar,
        ).grid(row=10, column=0, padx=15, pady=(10, 25), sticky="ew")

    # ======================================
    # CONTEUDO PRINCIPAL
    # ======================================

    def criar_conteudo(self):

        self.conteudo = ctk.CTkScrollableFrame(
            self, corner_radius=0, fg_color="transparent"
        )

        self.conteudo.grid(row=0, column=1, padx=15, pady=15, sticky="nsew")

        self.conteudo.grid_columnconfigure((0, 1, 2), weight=1)

        ctk.CTkLabel(
            self.conteudo,
            text="Preparação do Ambiente",
            font=ctk.CTkFont(size=28, weight="bold"),
        ).grid(row=0, column=0, columnspan=3, padx=10, pady=(10, 5), sticky="w")

        ctk.CTkLabel(
            self.conteudo,
            text="Parte I — Configuração inicial do projeto",
            text_color="gray",
        ).grid(row=1, column=0, columnspan=3, padx=10, pady=(0, 20), sticky="w")

        self.criar_informacoes()

        self.criar_card("cpu", "CPU do computador", "—", 3, 0)

        self.criar_card("ram", "Memória RAM", "—", 3, 1)

        self.criar_card("disco", "Disco do projeto", "—", 3, 2)

        self.criar_card("python", "Python", platform.python_version(), 4, 0)

        self.criar_card("mysql", "Ligação MySQL", "Por testar", 4, 1)

        self.criar_card("porta", "Porta configurada", str(self.config.db_port), 4, 2)

        self.criar_painel_mysql()

    # ======================================
    # INFORMACOES DO PROJETO
    # ======================================

    def criar_informacoes(self):

        frame = ctk.CTkFrame(self.conteudo)

        frame.grid(row=2, column=0, columnspan=3, padx=10, pady=10, sticky="ew")

        informacoes = (
            f"Instituição: {INSTITUICAO}\n"
            f"Grupo: {GRUPO}\n"
            f"Tema: {TEMA}\n"
            f"Disciplina: {DISCIPLINA}\n"
            f"Ano letivo: {ANO_LETIVO}\n"
            f"Sistema: {platform.system()} "
            f"{platform.release()}"
        )

        ctk.CTkLabel(
            frame,
            text=informacoes,
            justify="left",
            anchor="w",
            font=ctk.CTkFont(size=14),
        ).pack(padx=20, pady=20, anchor="w")

    # ======================================
    # CRIAR INDICADORES
    # ======================================

    def criar_card(self, chave, titulo, valor, linha, coluna):

        card = ctk.CTkFrame(self.conteudo, corner_radius=10)

        card.grid(row=linha, column=coluna, padx=10, pady=10, sticky="nsew")

        ctk.CTkLabel(card, text=titulo, text_color="gray").pack(padx=12, pady=(15, 5))

        label_valor = ctk.CTkLabel(
            card, text=valor, font=ctk.CTkFont(size=24, weight="bold")
        )

        label_valor.pack(padx=12, pady=(5, 20))

        self.cards[chave] = label_valor

    # ======================================
    # PAINEL MYSQL
    # ======================================

    def criar_painel_mysql(self):

        frame = ctk.CTkFrame(self.conteudo)

        frame.grid(row=5, column=0, columnspan=3, padx=10, pady=15, sticky="ew")

        ctk.CTkLabel(
            frame, text="Configuração MySQL", font=ctk.CTkFont(size=20, weight="bold")
        ).pack(padx=20, pady=(20, 10), anchor="w")

        texto = (
            f"Servidor: {self.config.db_host}\n"
            f"Porta: {self.config.db_port}\n"
            f"Utilizador: {self.config.db_user}\n\n"
            f"Schema clínico: "
            f"{self.config.schema_clinica}\n"
            f"Schema de segurança: "
            f"{self.config.schema_seguranca}\n"
            f"Schema DBA: "
            f"{self.config.schema_dba}"
        )

        ctk.CTkLabel(frame, text=texto, justify="left").pack(
            padx=20, pady=10, anchor="w"
        )

        self.lbl_estado = ctk.CTkLabel(
            frame,
            text="Instância MySQL por configurar.",
            text_color="#E0A84E",
            wraplength=550,
        )

        self.lbl_estado.pack(padx=20, pady=10, anchor="w")

        self.btn_testar = ctk.CTkButton(
            frame, text="Testar ligação MySQL", command=self.testar_mysql
        )

        self.btn_testar.pack(padx=20, pady=(5, 20), anchor="w")

    # ======================================
    # ATUALIZAR RECURSOS
    # ======================================

    def atualizar_recursos(self):

        cpu = psutil.cpu_percent(interval=None)

        ram = psutil.virtual_memory()

        disco = psutil.disk_usage(str(BASE_DIR))

        self.cards["cpu"].configure(text=f"{cpu:.1f}%")

        self.cards["ram"].configure(text=f"{ram.percent:.1f}%")

        self.cards["disco"].configure(text=f"{disco.percent:.1f}%")

    # ======================================
    # TESTAR MYSQL
    # ======================================

    def testar_mysql(self):

        self.btn_testar.configure(state="disabled")

        self.lbl_estado.configure(text="A testar ligação...", text_color="#E0A84E")

        threading.Thread(target=self.executar_teste_mysql, daemon=True).start()

    def executar_teste_mysql(self):

        try:
            resultado = self.database.testar()

        except Exception:
            resultado = {
                "sucesso": False,
                "mensagem": "Erro inesperado na ligação.",
                "dados": None,
            }

        self.resultados.put(resultado)

    # ======================================
    # PROCESSAR RESULTADOS
    # ======================================

    def verificar_resultados(self):

        try:
            resultado = self.resultados.get_nowait()

            self.apresentar_resultado(resultado)

        except queue.Empty:
            pass

        self.after(200, self.verificar_resultados)

    def apresentar_resultado(self, resultado):

        self.btn_testar.configure(state="normal")

        if resultado["sucesso"]:
            dados = resultado["dados"]

            self.cards["mysql"].configure(text="Online", text_color="#2ECC71")

            self.lbl_estado.configure(
                text=(
                    "Ligação estabelecida.\n"
                    f"MySQL: {dados['versao']}\n"
                    f"Servidor: {dados['servidor']}\n"
                    f"Porta: {dados['porta']}"
                ),
                text_color="#2ECC71",
            )

        else:
            self.cards["mysql"].configure(text="Sem ligação", text_color="#E0A84E")

            self.lbl_estado.configure(text=resultado["mensagem"], text_color="#E0A84E")

    # ======================================
    # ENCERRAR APLICACAO
    # ======================================

    def fechar(self):

        confirmar = messagebox.askyesno(
            "Sair", "Pretende encerrar a aplicação?", parent=self
        )

        if confirmar:
            self.logger.info("Aplicação encerrada.")

            self.destroy()

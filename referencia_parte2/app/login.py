
import customtkinter as ctk

from tkinter import messagebox

from auth import autenticar


class LoginView(ctk.CTkFrame):

    def __init__(self, master, on_login):

        super().__init__(
            master,
            fg_color="transparent"
        )

        self.on_login = on_login

        self.pack(
            fill="both",
            expand=True
        )

        self.criar_interface()

    def criar_interface(self):

        painel = ctk.CTkFrame(
            self,
            width=440,
            corner_radius=20
        )

        painel.place(
            relx=0.5,
            rely=0.5,
            anchor="center"
        )

        ctk.CTkLabel(
            painel,
            text="GESTÃO DE CLÍNICA",
            font=("Arial", 25, "bold")
        ).pack(padx=40, pady=(30, 5))

        ctk.CTkLabel(
            painel,
            text="USPraia-G1 | ASBD",
            font=("Arial", 14)
        ).pack(pady=(0, 20))

        self.mysql_user = ctk.CTkEntry(
            painel,
            width=330,
            height=40,
            placeholder_text="Conta MySQL"
        )

        self.mysql_user.pack(pady=7)

        self.mysql_password = ctk.CTkEntry(
            painel,
            width=330,
            height=40,
            placeholder_text="Palavra-passe MySQL",
            show="*"
        )

        self.mysql_password.pack(pady=7)

        self.username = ctk.CTkEntry(
            painel,
            width=330,
            height=40,
            placeholder_text="Utilizador da aplicação"
        )

        self.username.pack(pady=7)

        self.password = ctk.CTkEntry(
            painel,
            width=330,
            height=40,
            placeholder_text="Palavra-passe da aplicação",
            show="*"
        )

        self.password.pack(pady=7)

        self.btn_login = ctk.CTkButton(
            painel,
            text="Iniciar sessão",
            width=330,
            height=42,
            command=self.entrar
        )

        self.btn_login.pack(pady=(20, 10))

        ctk.CTkLabel(
            painel,
            text="MySQLClinica | Porta 3307",
            text_color="gray"
        ).pack(pady=(5, 25))

        self.password.bind(
            "<Return>",
            lambda event: self.entrar()
        )

    def entrar(self):

        mysql_user = self.mysql_user.get().strip()
        mysql_password = self.mysql_password.get()
        username = self.username.get().strip()
        password = self.password.get()

        if not all([
            mysql_user,
            mysql_password,
            username,
            password
        ]):

            messagebox.showwarning(
                "Autenticação",
                "Preencha todos os campos."
            )

            return

        self.btn_login.configure(
            state="disabled",
            text="A autenticar..."
        )

        self.update_idletasks()

        try:

            sessao = autenticar(
                mysql_user,
                mysql_password,
                username,
                password
            )

            self.mysql_password.delete(0, "end")
            self.password.delete(0, "end")

            if sessao is None:

                messagebox.showerror(
                    "Acesso negado",
                    "Credenciais inválidas ou "
                    "utilizador não autorizado."
                )

                return

            self.on_login(sessao)

        finally:

            if self.winfo_exists():

                self.btn_login.configure(
                    state="normal",
                    text="Iniciar sessão"
                )

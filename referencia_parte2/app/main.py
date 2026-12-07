import customtkinter as ctk

from login import LoginView
from dashboard import DashboardView


ctk.set_appearance_mode("Light")
ctk.set_default_color_theme("blue")


class Aplicacao(ctk.CTk):

    def __init__(self):

        super().__init__()

        self.title(
            "USPraia-G1 - Gestão de Clínica"
        )

        self.geometry("1200x750")
        self.minsize(900, 600)

        self.sessao = None
        self.pagina = None

        self.protocol(
            "WM_DELETE_WINDOW",
            self.encerrar
        )

        self.mostrar_login()

    def limpar_pagina(self):

        if self.pagina:

            self.pagina.destroy()
            self.pagina = None

    def mostrar_login(self):

        self.limpar_pagina()

        self.sessao = None

        self.pagina = LoginView(
            self,
            self.mostrar_dashboard
        )

    def mostrar_dashboard(self, sessao):

        self.limpar_pagina()

        self.sessao = sessao

        self.pagina = DashboardView(
            self,
            sessao,
            self.mostrar_login
        )

    def encerrar(self):

        if self.sessao:
            self.sessao.terminar()

        self.destroy()


if __name__ == "__main__":

    app = Aplicacao()

    app.mainloop()

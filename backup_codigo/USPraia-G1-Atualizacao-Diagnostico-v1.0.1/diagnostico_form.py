"""Formulário de diagnóstico médico: consulta pela view e gravação pela procedure."""
import customtkinter as ctk
from tkinter import messagebox
from app.database import consultar, chamar_procedure

PERMISSAO = "CONSULTAS_DIAGNOSTICAR"
ESTADOS_EDITAVEIS = {"CONFIRMADA", "REALIZADA"}
SQL_CONSULTA = (
    "SELECT consulta_id, paciente, data_consulta, diagnostico, observacoes, estado "
    "FROM gestao_clinica.vw_minhas_consultas WHERE consulta_id = %s"
)


def obter_consulta(sessao, consulta_id):
    sessao.exigir_permissao(PERMISSAO)
    if sessao.perfil != "MEDICO":
        raise PermissionError("Operação reservada ao perfil MEDICO.")
    rows = consultar(sessao.conexao, SQL_CONSULTA, (consulta_id,))
    if len(rows) != 1:
        raise PermissionError("Consulta indisponível para este médico.")
    return rows[0]


class DiagnosticoForm(ctk.CTkToplevel):
    def __init__(self, parent, sessao, consulta_id, callback=None):
        # Verificar antes de criar a janela.
        consulta = obter_consulta(sessao, consulta_id)
        if consulta["estado"] not in ESTADOS_EDITAVEIS:
            raise ValueError("Só é possível editar consultas CONFIRMADAS ou REALIZADAS.")
        super().__init__(parent)
        self.sessao = sessao
        self.consulta = consulta
        self.callback = callback
        self.title("Atualizar diagnóstico")
        self.transient(parent)
        self.minsize(420, 380)
        largura = min(700, max(420, self.winfo_screenwidth() - 80))
        altura = min(690, max(380, self.winfo_screenheight() - 100))
        parent.update_idletasks()
        x = max(0, min(parent.winfo_rootx() + (parent.winfo_width() - largura)//2,
                       self.winfo_screenwidth() - largura))
        y = max(0, min(parent.winfo_rooty() + (parent.winfo_height() - altura)//2,
                       self.winfo_screenheight() - altura - 50))
        self.geometry(f"{largura}x{altura}+{x}+{y}")
        self.protocol("WM_DELETE_WINDOW", self.destroy)

        cab = ctk.CTkFrame(self, fg_color="transparent")
        cab.pack(fill="x", padx=24, pady=(18, 8))
        ctk.CTkLabel(cab, text="Atualizar diagnóstico",
                     font=("Segoe UI", 24, "bold"), anchor="w").pack(fill="x")
        ctk.CTkLabel(cab, text="Gestão Clínica | USPraia-G1 | MEDICO",
                     text_color="gray65", anchor="w").pack(fill="x")
        # Rodapé fixo, fora da área de scroll.
        rodape = ctk.CTkFrame(self, fg_color="transparent")
        rodape.pack(side="bottom", fill="x", padx=24, pady=(8, 18))
        rodape.grid_columnconfigure((0, 1), weight=1)
        ctk.CTkButton(rodape, text="Cancelar", fg_color="#555555",
                     hover_color="#444444", height=42, command=self.destroy).grid(
                         row=0, column=0, sticky="ew", padx=(0, 6))
        self.btn = ctk.CTkButton(rodape, text="Guardar diagnóstico", height=42,
                                 command=self.guardar)
        self.btn.grid(row=0, column=1, sticky="ew", padx=(6, 0))

        corpo = ctk.CTkScrollableFrame(self, fg_color="transparent")
        corpo.pack(fill="both", expand=True, padx=24, pady=4)
        dados = ctk.CTkFrame(corpo, fg_color="#303030")
        dados.pack(fill="x", pady=(0, 14))
        for nome, valor in (
            ("Consulta", consulta["consulta_id"]),
            ("Paciente", consulta["paciente"]),
            ("Data", consulta["data_consulta"]),
            ("Estado", consulta["estado"]),
        ):
            ctk.CTkLabel(dados, text=f"{nome}: {valor}", anchor="w",
                         justify="left", wraplength=max(280, largura - 100)).pack(
                             fill="x", padx=12, pady=3)
        self.diagnostico = self.campo(corpo, "Diagnóstico *", consulta["diagnostico"], 130)
        self.observacoes = self.campo(corpo, "Observações", consulta["observacoes"], 110)
        ctk.CTkLabel(corpo, text="* Campo obrigatório", text_color="gray65",
                     anchor="w").pack(fill="x")
        self.update_idletasks()
        self.grab_set()
        self.diagnostico.focus_set()

    @staticmethod
    def campo(parent, titulo, valor, altura):
        ctk.CTkLabel(parent, text=titulo, anchor="w").pack(fill="x")
        caixa = ctk.CTkTextbox(parent, height=altura, font=("Segoe UI", 13), wrap="word")
        caixa.pack(fill="x", pady=(4, 14))
        if valor is not None:
            caixa.insert("1.0", valor)
        return caixa

    def guardar(self):
        diag = self.diagnostico.get("1.0", "end-1c")
        obs = self.observacoes.get("1.0", "end-1c")
        if not diag.strip():
            messagebox.showwarning("Validação", "Preencha o diagnóstico.", parent=self)
            return
        # Preservar NULL quando as observações já estavam vazias.
        if obs == "" and self.consulta["observacoes"] is None:
            obs = None
        if (diag, obs) == (self.consulta["diagnostico"], self.consulta["observacoes"]):
            messagebox.showinfo("Diagnóstico", "Não existem alterações para guardar.", parent=self)
            return
        if not messagebox.askyesno("Confirmar", f"Guardar alterações da consulta {self.consulta['consulta_id']}?",
                                  parent=self):
            return
        self.btn.configure(state="disabled")
        try:
            atual = obter_consulta(self.sessao, self.consulta["consulta_id"])
            if atual["estado"] not in ESTADOS_EDITAVEIS:
                raise ValueError("O estado da consulta não permite alterações.")
            if any(atual[c] != self.consulta[c] for c in ("diagnostico", "observacoes")):
                raise ValueError("O registo foi alterado. Feche e reabra o formulário.")
            chamar_procedure(self.sessao.conexao, "gestao_clinica.sp_atualizar_diagnostico",
                             (self.consulta["consulta_id"], diag, obs))
        except Exception as exc:
            messagebox.showerror("Diagnóstico", str(exc), parent=self)
            self.btn.configure(state="normal")
            return
        messagebox.showinfo("Diagnóstico", "Diagnóstico atualizado com sucesso.", parent=self)
        self.destroy()
        if self.callback:
            self.callback()

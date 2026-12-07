"""Formulários financeiros. A escrita é delegada às procedures existentes."""
import customtkinter as ctk
from tkinter import messagebox
from app.database import consultar, chamar_procedure
from app.forms.financeiro_validacao import METODOS, validar_pagamento
from app.forms.financeiro_numeracao import emitir_fatura_automatica

class FinanceiroForm(ctk.CTkToplevel):
    def __init__(self, parent, sessao, operacao, callback=None):
        self.sessao = sessao
        self.operacao = operacao
        self.callback = callback
        self.permissao = {"fatura": "FATURAS_GERIR", "pagamento": "PAGAMENTOS_GERIR"}[operacao]
        self.verificar()
        if operacao == "fatura":
            rows = consultar(sessao.conexao,
                "SELECT consulta_id, paciente, data_consulta, valor_consulta "
                "FROM gestao_clinica.vw_consultas_faturacao ORDER BY data_consulta, consulta_id")
            self.opcoes = {f"{r['consulta_id']} | {r['paciente']} | {r['data_consulta']}": r for r in rows}
        else:
            rows = consultar(sessao.conexao,
                "SELECT fatura_id, numero_fatura, saldo, situacao "
                "FROM gestao_clinica.vw_financeiro_seguro "
                "WHERE situacao IN ('PENDENTE','PARCIAL') AND saldo > 0 ORDER BY fatura_id")
            self.opcoes = {f"{r['fatura_id']} | {r['numero_fatura']} | Saldo: {r['saldo']} CVE": r for r in rows}
        if not self.opcoes:
            raise ValueError("Não existem consultas por faturar." if operacao == "fatura" else "Não existem faturas com saldo pendente.")
        super().__init__(parent)
        titulo = "Emitir fatura" if operacao == "fatura" else "Registar pagamento"
        self.title(titulo)
        self.transient(parent)
        self.minsize(420, 390)
        w = min(740, max(420, self.winfo_screenwidth()-80))
        h = min(620, max(390, self.winfo_screenheight()-100))
        self.geometry(f"{w}x{h}")
        ctk.CTkLabel(self, text=titulo, font=("Segoe UI", 24, "bold"), anchor="w").pack(fill="x", padx=24, pady=(18, 2))
        ctk.CTkLabel(self, text="USPraia-G1 | FINANCEIRO", text_color="gray65", anchor="w").pack(fill="x", padx=24)
        rodape = ctk.CTkFrame(self, fg_color="transparent")
        rodape.pack(side="bottom", fill="x", padx=24, pady=18)
        ctk.CTkButton(rodape, text="Cancelar", fg_color="#555555", command=self.destroy, height=42).pack(side="left", expand=True, fill="x", padx=(0,6))
        self.btn = ctk.CTkButton(rodape, text="Guardar", command=self.guardar, height=42)
        self.btn.pack(side="left", expand=True, fill="x", padx=(6,0))
        self.body = ctk.CTkScrollableFrame(self, fg_color="transparent")
        self.body.pack(fill="both", expand=True, padx=24, pady=12)
        self.label("Consulta realizada *" if operacao == "fatura" else "Fatura pendente *")
        self.escolha = ctk.CTkComboBox(self.body, values=list(self.opcoes), state="readonly", command=self.mostrar, height=40)
        self.escolha.pack(fill="x", pady=(4,12))
        self.escolha.set("Selecione...")
        self.info = ctk.CTkLabel(self.body, text="Selecione um registo.", anchor="w", justify="left", wraplength=350)
        self.info.pack(fill="x", pady=(0,12))
        if operacao == "fatura":
            self.label("Número da fatura")
            ctk.CTkLabel(self.body, text="Automático — atribuído ao guardar",
                         anchor="w", fg_color=("#e7e7e7", "#353638"),
                         corner_radius=6, height=38).pack(fill="x", pady=(4,12))
            self.label("O valor final é calculado na base de dados, incluindo tratamentos.")
        else:
            self.valor = self.entry("Valor a pagar * (CVE)")
            self.label("Método de pagamento *")
            self.metodo = ctk.CTkComboBox(self.body, values=list(METODOS), state="readonly", height=38)
            self.metodo.pack(fill="x", pady=(4,12))
            self.metodo.set("Selecione...")
            self.referencia = self.entry("Referência (opcional)")
        self.grab_set()
        self.escolha.focus_set()

    def verificar(self):
        if self.sessao.perfil != "FINANCEIRO":
            raise PermissionError("Operação reservada ao perfil financeiro.")
        self.sessao.exigir_permissao(self.permissao)

    def label(self, texto):
        ctk.CTkLabel(self.body, text=texto, anchor="w", justify="left", wraplength=350).pack(fill="x")

    def entry(self, texto):
        self.label(texto)
        item = ctk.CTkEntry(self.body, height=38)
        item.pack(fill="x", pady=(4,12))
        return item

    def mostrar(self, escolha):
        r = self.opcoes.get(escolha)
        if not r:
            return
        if self.operacao == "fatura":
            self.info.configure(text=f"Valor base da consulta: {r['valor_consulta']} CVE (sem tratamentos)")
        else:
            self.info.configure(text=f"Saldo atual: {r['saldo']} CVE")

    def guardar(self):
        try:
            self.verificar()
            r = self.opcoes.get(self.escolha.get())
            if not r:
                raise ValueError("Selecione um registo.")
            if self.operacao == "fatura":
                proc = "sp_emitir_fatura"
                args = (r["consulta_id"],)
            else:
                proc = "sp_registar_pagamento"
                args = (r["fatura_id"], *validar_pagamento(self.valor.get(), self.metodo.get(), self.referencia.get(), r["saldo"]))
        except (PermissionError, ValueError) as e:
            messagebox.showwarning("Validação", str(e), parent=self)
            return
        if not messagebox.askyesno("Confirmar", "Guardar esta operação financeira?", parent=self):
            return
        self.btn.configure(state="disabled")
        try:
            if self.operacao == "fatura":
                numero, res = emitir_fatura_automatica(
                    self.sessao.conexao, args[0], consultar, chamar_procedure)
            else:
                res = chamar_procedure(self.sessao.conexao, "gestao_clinica." + proc, args)
        except Exception as e:
            messagebox.showerror("Operação", str(e), parent=self)
            self.btn.configure(state="normal")
            return
        # A procedure é a fonte definitiva dos valores, não a estimativa da interface.
        msg = "Operação guardada com sucesso."
        if self.operacao == "fatura":
            msg += f"\nNúmero da fatura: {numero}."
        if res:
            if self.operacao == "fatura" and "valor_total" in res[0]:
                msg += f"\nTotal da fatura: {res[0]['valor_total']} CVE."
            elif self.operacao == "pagamento" and "saldo_restante" in res[0]:
                msg += f"\nSaldo restante: {res[0]['saldo_restante']} CVE."
        messagebox.showinfo("Financeiro", msg, parent=self)
        self.destroy()
        if self.callback:
            self.callback()

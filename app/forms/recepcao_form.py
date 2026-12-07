"""Formulários da receção. Toda gravação utiliza procedures existentes."""
from datetime import date, datetime
from decimal import Decimal, InvalidOperation
import re
import customtkinter as ctk
from tkinter import messagebox
from app.database import consultar, chamar_procedure


def validar_paciente(v):
    nome, nif, nascimento, sexo, telefone, email, morada = (s.strip() for s in v)
    if not nome or len(nome) > 150:
        raise ValueError("Nome obrigatório (até 150 caracteres).")
    if nif and not re.fullmatch(r"[0-9]{9}", nif):
        raise ValueError("O NIF deve ter 9 dígitos.")
    try:
        d = date.fromisoformat(nascimento)
    except ValueError:
        raise ValueError("Data de nascimento inválida: AAAA-MM-DD.")
    if d > date.today():
        raise ValueError("Data de nascimento não pode ser futura.")
    if sexo not in ("M", "F", "OUTRO", "NAO_INFORMADO"):
        raise ValueError("Selecione o sexo.")
    if len(telefone) > 25 or len(email) > 150 or len(morada) > 255:
        raise ValueError("Contacto ou morada excede o limite.")
    if email and not re.fullmatch(r"[^\s@]+@[^\s@]+\.[^\s@]+", email):
        raise ValueError("Email inválido.")
    return nome, nif or None, d, sexo, telefone or None, email or None, morada or None


def validar_agenda(paciente, medico, data, motivo, valor):
    try:
        d = datetime.strptime(data.strip(), "%Y-%m-%d %H:%M")
    except ValueError:
        raise ValueError("Data/hora inválida: AAAA-MM-DD HH:MM.")
    if d <= datetime.now():
        raise ValueError("Escolha uma data futura.")
    try:
        v = Decimal(valor.strip().replace(",", "."))
    except InvalidOperation:
        raise ValueError("Introduza um valor válido em CVE.")
    if not v.is_finite() or v < 0 or v > Decimal("9999999999.99") or v.as_tuple().exponent < -2:
        raise ValueError("Valor inválido: máximo de duas casas decimais e não negativo.")
    if len(motivo.strip()) > 255:
        raise ValueError("Motivo: máximo de 255 caracteres.")
    return paciente, medico, d, motivo.strip() or None, v


class RecepcaoForm(ctk.CTkToplevel):
    def __init__(self, parent, sessao, operacao, callback=None):
        self.sessao = sessao
        self.operacao = operacao
        self.callback = callback
        self.permissao = {"paciente": "PACIENTES_GERIR", "agenda": "CONSULTAS_AGENDAR"}[operacao]
        self.verificar()
        # Ler apenas views autorizadas antes de criar a janela.
        if operacao == "agenda":
            self.pacientes = {f"{r['paciente_id']} | {r['nome']}": r['paciente_id']
                              for r in consultar(sessao.conexao, "SELECT paciente_id, nome FROM gestao_clinica.vw_recepcao_pacientes_app WHERE estado = 'ATIVO' ORDER BY nome")}
            self.medicos = {f"{r['medico_id']} | {r['nome']}": r['medico_id']
                            for r in consultar(sessao.conexao, "SELECT medico_id, nome FROM gestao_clinica.vw_recepcao_medicos_app ORDER BY nome")}
            if not self.pacientes or not self.medicos:
                raise ValueError("Não existem pacientes ou médicos ativos disponíveis.")
        super().__init__(parent)
        titulo = "Registar paciente" if operacao == "paciente" else "Agendar consulta"
        self.title(titulo)
        self.transient(parent)
        self.minsize(420, 380)
        w = min(700, max(420, self.winfo_screenwidth()-80))
        h = min(740, max(380, self.winfo_screenheight()-100))
        x = max(0, min(parent.winfo_rootx()+(parent.winfo_width()-w)//2, self.winfo_screenwidth()-w))
        y = max(0, min(parent.winfo_rooty()+(parent.winfo_height()-h)//2, self.winfo_screenheight()-h-50))
        self.geometry(f"{w}x{h}+{x}+{y}")
        ctk.CTkLabel(self, text=titulo, font=("Segoe UI", 24, "bold"), anchor="w").pack(fill="x", padx=24, pady=(18, 2))
        ctk.CTkLabel(self, text="USPraia-G1 | RECECIONISTA", text_color="gray65", anchor="w").pack(fill="x", padx=24)
        footer = ctk.CTkFrame(self, fg_color="transparent")
        footer.pack(side="bottom", fill="x", padx=24, pady=18)
        footer.grid_columnconfigure(0, weight=1)
        footer.grid_columnconfigure(1, weight=1)
        ctk.CTkButton(footer, text="Cancelar", fg_color="#555555", command=self.destroy, height=42).grid(row=0, column=0, sticky="ew", padx=(0, 6))
        self.btn = ctk.CTkButton(footer, text="Guardar", command=self.guardar, height=42)
        self.btn.grid(row=0, column=1, sticky="ew", padx=(6, 0))
        self.body = ctk.CTkScrollableFrame(self, fg_color="transparent")
        self.body.pack(fill="both", expand=True, padx=24, pady=12)
        self.campos = []
        if operacao == "paciente":
            for label in ("Nome completo *", "NIF (9 dígitos)", "Nascimento * (AAAA-MM-DD)"):
                self.entry(label)
            self.combo("Sexo", ["M", "F", "OUTRO", "NAO_INFORMADO"], "NAO_INFORMADO")
            for label in ("Telefone", "Email", "Morada"):
                self.entry(label)
        else:
            self.combo("Paciente *", list(self.pacientes), "Selecione...")
            self.combo("Médico *", list(self.medicos), "Selecione...")
            self.entry("Data/hora * (AAAA-MM-DD HH:MM)")
            self.entry("Motivo")
            self.entry("Valor * (CVE)", "0.00")
        self.update_idletasks()
        self.grab_set()
        self.campos[0].focus_set()

    def verificar(self):
        if self.sessao.perfil != "RECECIONISTA":
            raise PermissionError("Operação reservada à receção.")
        self.sessao.exigir_permissao(self.permissao)

    def entry(self, label, valor=""):
        ctk.CTkLabel(self.body, text=label, anchor="w").pack(fill="x")
        campo = ctk.CTkEntry(self.body, height=38)
        campo.pack(fill="x", pady=(4, 12))
        if valor:
            campo.insert(0, valor)
        self.campos.append(campo)

    def combo(self, label, values, default):
        ctk.CTkLabel(self.body, text=label, anchor="w").pack(fill="x")
        campo = ctk.CTkComboBox(self.body, values=values, state="readonly", height=38)
        campo.pack(fill="x", pady=(4, 12))
        campo.set(default)
        self.campos.append(campo)

    def guardar(self):
        try:
            self.verificar()
            v = [c.get() for c in self.campos]
            if self.operacao == "paciente":
                args = validar_paciente(v)
                proc = "sp_cadastrar_paciente"
            else:
                if v[0] not in self.pacientes or v[1] not in self.medicos:
                    raise ValueError("Selecione paciente e médico.")
                args = validar_agenda(self.pacientes[v[0]], self.medicos[v[1]], *v[2:])
                proc = "sp_agendar_consulta"
        except (ValueError, PermissionError) as exc:
            messagebox.showwarning("Validação", str(exc), parent=self)
            return
        if not messagebox.askyesno("Confirmar", "Guardar o registo?", parent=self):
            return
        self.btn.configure(state="disabled")
        try:
            chamar_procedure(self.sessao.conexao, "gestao_clinica." + proc, args)
        except Exception as exc:
            messagebox.showerror("Operação", str(exc), parent=self)
            self.btn.configure(state="normal")
            return
        messagebox.showinfo("Operação", "Registo guardado com sucesso.", parent=self)
        self.destroy()
        if self.callback:
            self.callback()

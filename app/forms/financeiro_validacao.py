"""Regras de entrada do módulo Financeiro; sem dependências de interface."""
from decimal import Decimal, InvalidOperation
import re

METODOS = ("DINHEIRO", "CARTAO", "TRANSFERENCIA", "OUTRO")

def validar_numero(numero):
    numero = numero.strip()
    if not numero or len(numero) > 40:
        raise ValueError("Número de fatura obrigatório (1 a 40 caracteres).")
    return numero

def validar_pagamento(valor, metodo, referencia, saldo):
    valor = valor.strip().replace(",", ".")
    if not re.fullmatch(r"[0-9]+(?:\.[0-9]{1,2})?", valor):
        raise ValueError("Introduza o valor em CVE, com até duas casas decimais.")
    try:
        quantia = Decimal(valor)
    except InvalidOperation:
        raise ValueError("Valor inválido.")
    if quantia <= 0 or quantia > Decimal("9999999999.99"):
        raise ValueError("Valor fora dos limites permitidos.")
    if quantia > Decimal(str(saldo)):
        raise ValueError("O valor excede o saldo da fatura.")
    if metodo not in METODOS:
        raise ValueError("Selecione um método de pagamento.")
    referencia = referencia.strip()
    if len(referencia) > 100:
        raise ValueError("Referência: máximo de 100 caracteres.")
    return quantia, metodo, referencia or None

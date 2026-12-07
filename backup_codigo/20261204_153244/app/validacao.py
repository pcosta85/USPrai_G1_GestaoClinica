import re

from decimal import Decimal, InvalidOperation


def validar_username(username):

    username = username.strip()

    if not re.fullmatch(
        r"[A-Za-z0-9_.-]{3,60}",
        username
    ):

        raise ValueError(
            "Username inválido."
        )

    return username


def validar_id(valor):

    try:

        identificador = int(valor)

    except (ValueError, TypeError):

        raise ValueError(
            "Identificador inválido."
        )

    if identificador <= 0:

        raise ValueError(
            "O identificador deve ser positivo."
        )

    return identificador


def validar_texto(
    valor,
    campo,
    maximo=255
):

    valor = str(valor).strip()

    if not valor:

        raise ValueError(
            f"O campo {campo} é obrigatório."
        )

    if len(valor) > maximo:

        raise ValueError(
            f"O campo {campo} excede "
            f"{maximo} caracteres."
        )

    return valor


def validar_email(email):

    email = email.strip()

    if not re.fullmatch(
        r"[^@\s]+@[^@\s]+\.[^@\s]+",
        email
    ):

        raise ValueError(
            "Endereço de email inválido."
        )

    return email


def validar_valor(valor):

    try:

        numero = Decimal(
            str(valor).replace(",", ".")
        )

    except InvalidOperation:

        raise ValueError(
            "Valor monetário inválido."
        )

    if not numero.is_finite():

        raise ValueError(
            "Valor monetário inválido."
        )

    if numero <= 0:

        raise ValueError(
            "O valor deve ser superior a zero."
        )

    return numero.quantize(
        Decimal("0.01")
    )

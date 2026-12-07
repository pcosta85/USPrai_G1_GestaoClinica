import bcrypt


MIN_PASSWORD_LENGTH = 12
MAX_PASSWORD_BYTES = 72
BCRYPT_ROUNDS = 12


def validar_password(password: str):

    if not isinstance(password, str):

        raise ValueError(
            "Palavra-passe inválida."
        )

    if len(password) < MIN_PASSWORD_LENGTH:

        raise ValueError(
            "Utilize pelo menos 12 caracteres."
        )

    if len(password.encode("utf-8")) > MAX_PASSWORD_BYTES:

        raise ValueError(
            "A palavra-passe excede 72 bytes."
        )

    if not password.strip():

        raise ValueError(
            "Palavra-passe inválida."
        )


def gerar_hash(password: str) -> str:

    validar_password(password)

    password_hash = bcrypt.hashpw(

        password.encode("utf-8"),

        bcrypt.gensalt(
            rounds=BCRYPT_ROUNDS
        )
    )

    return password_hash.decode("utf-8")


def verificar_password(
    password: str,
    password_hash: str
) -> bool:

    try:

        password_bytes = password.encode("utf-8")

        if len(password_bytes) > MAX_PASSWORD_BYTES:

            return False

        return bcrypt.checkpw(

            password_bytes,

            password_hash.encode("utf-8")
        )

    except (
        ValueError,
        TypeError,
        AttributeError
    ):

        return False

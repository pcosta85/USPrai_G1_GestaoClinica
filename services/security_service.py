import bcrypt


class SecurityService:
    MIN_PASSWORD_LENGTH = 12

    MAX_PASSWORD_BYTES = 72

    # ======================================
    # VALIDAR PASSWORD
    # ======================================

    @staticmethod
    def validar_password(password):

        if not isinstance(password, str):
            raise ValueError("Palavra-passe inválida.")

        if len(password) < SecurityService.MIN_PASSWORD_LENGTH:
            raise ValueError("A palavra-passe deve possuir pelo menos 12 caracteres.")

        if len(password.encode("utf-8")) > (SecurityService.MAX_PASSWORD_BYTES):
            raise ValueError("A palavra-passe excede o limite de 72 bytes do bcrypt.")

        return True

    # ======================================
    # GERAR HASH
    # ======================================

    @staticmethod
    def gerar_hash(password):

        SecurityService.validar_password(password)

        password_bytes = password.encode("utf-8")

        salt = bcrypt.gensalt(rounds=12)

        password_hash = bcrypt.hashpw(password_bytes, salt)

        return password_hash.decode("utf-8")

    # ======================================
    # VERIFICAR PASSWORD
    # ======================================

    @staticmethod
    def verificar_password(password, password_hash):

        try:
            password_bytes = password.encode("utf-8")

            if len(password_bytes) > 72:
                return False

            return bcrypt.checkpw(password_bytes, password_hash.encode("utf-8"))

        except (ValueError, TypeError, AttributeError):
            return False

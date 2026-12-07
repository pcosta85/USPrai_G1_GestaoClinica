import os

from dotenv import load_dotenv

from config.settings import ENV_FILE


class ConfigService:
    def __init__(self):

        load_dotenv(dotenv_path=ENV_FILE, override=False)

    # ======================================
    # CONFIGURACOES GENERICAS
    # ======================================

    def get(self, chave, default=None):

        return os.getenv(chave, default)

    def getint(self, chave, default=0):

        valor = self.get(chave, str(default))

        try:
            return int(valor)

        except (ValueError, TypeError):
            raise ValueError(f"Configuração inválida: {chave}")

    # ======================================
    # APLICACAO
    # ======================================

    @property
    def app_name(self):

        return self.get("APP_NAME", "USPraia-G1-GestaoClinica")

    @property
    def app_version(self):

        return self.get("APP_VERSION", "0.1.0")

    @property
    def app_env(self):

        return self.get("APP_ENV", "development")

    # ======================================
    # MYSQL
    # ======================================

    @property
    def db_host(self):

        return self.get("DB_HOST", "127.0.0.1")

    @property
    def db_port(self):

        return self.getint("DB_PORT", 3307)

    @property
    def db_user(self):

        return self.get("DB_USER", "clinica_app")

    @property
    def db_password(self):

        return self.get("DB_PASSWORD", "")

    @property
    def db_timeout(self):

        return self.getint("DB_TIMEOUT", 5)

    # ======================================
    # SCHEMAS
    # ======================================

    @property
    def schema_clinica(self):

        return self.get("DB_SCHEMA_CLINICA", "gestao_clinica")

    @property
    def schema_seguranca(self):

        return self.get("DB_SCHEMA_SEGURANCA", "clinica_seguranca")

    @property
    def schema_dba(self):

        return self.get("DB_SCHEMA_DBA", "clinica_dba")

    # ======================================
    # INTERFACE
    # ======================================

    @property
    def app_theme(self):

        return self.get("APP_THEME", "dark")

    @property
    def app_color_theme(self):

        return self.get("APP_COLOR_THEME", "blue")

    @property
    def log_level(self):

        return self.get("LOG_LEVEL", "INFO")

    # ======================================
    # VALIDACAO
    # ======================================

    def validar(self):

        if not self.db_host:
            raise ValueError("O endereço do MySQL não foi definido.")

        if not 1 <= self.db_port <= 65535:
            raise ValueError("Porta MySQL inválida.")

        if self.db_timeout <= 0:
            raise ValueError("Tempo de ligação inválido.")

        if self.app_theme not in ("dark", "light", "system"):
            raise ValueError("Tema da aplicação inválido.")

        return True

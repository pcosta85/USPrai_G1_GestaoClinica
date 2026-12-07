import logging

from contextlib import contextmanager

import mysql.connector

from mysql.connector import Error

from services.config_service import ConfigService


class Database:
    def __init__(self, config: ConfigService):

        self.config = config

        self.logger = logging.getLogger("gestao_clinica")

    # ======================================
    # ESTABELECER LIGACAO
    # ======================================

    def conectar(self, schema=None):

        if not self.config.db_password:
            raise ValueError("A palavra-passe MySQL ainda não foi configurada.")

        parametros = {
            "host": self.config.db_host,
            "port": self.config.db_port,
            "user": self.config.db_user,
            "password": self.config.db_password,
            "charset": "utf8mb4",
            "autocommit": False,
            "connection_timeout": (self.config.db_timeout),
        }

        if schema:
            parametros["database"] = schema

        return mysql.connector.connect(**parametros)

    # ======================================
    # GESTAO DA LIGACAO
    # ======================================

    @contextmanager
    def sessao(self, schema=None):

        conn = self.conectar(schema)

        try:
            yield conn

            conn.commit()

        except Exception:
            conn.rollback()

            raise

        finally:
            conn.close()

    # ======================================
    # TESTAR LIGACAO
    # ======================================

    def testar(self):

        conn = None

        cursor = None

        try:
            conn = self.conectar()

            cursor = conn.cursor(dictionary=True)

            cursor.execute(
                """
                SELECT
                    VERSION() AS versao,
                    @@hostname AS servidor,
                    @@port AS porta,
                    CURRENT_USER() AS utilizador
                """
            )

            dados = cursor.fetchone()

            self.logger.info("Ligação MySQL estabelecida.")

            return {
                "sucesso": True,
                "mensagem": "Ligação estabelecida.",
                "dados": dados,
            }

        except (Error, ValueError) as erro:
            self.logger.warning(
                "Teste de ligação MySQL sem sucesso. Tipo: %s", type(erro).__name__
            )

            return {"sucesso": False, "mensagem": str(erro), "dados": None}

        finally:
            if cursor is not None:
                cursor.close()

            if conn is not None:
                conn.close()


from getpass import getpass

import mysql.connector

from app.security import gerar_hash


HOST = "127.0.0.1"
PORT = 3307


def main():

    conexao = None
    cursor = None

    try:

        print("=" * 50)
        print("CONFIGURAÇÃO DE UTILIZADORES")
        print("USPraia-G1-GestaoClinica")
        print("=" * 50)

        admin = input(
            "Conta administrativa MySQL: "
        ).strip()

        admin_password = getpass(
            "Palavra-passe MySQL: "
        )

        username = input(
            "Username da aplicação: "
        ).strip()

        password = getpass(
            "Nova palavra-passe da aplicação: "
        )

        confirmacao = getpass(
            "Confirmar palavra-passe: "
        )

        if password != confirmacao:
            print("As palavras-passe não coincidem.")
            return

        password_hash = gerar_hash(password)

        conexao = mysql.connector.connect(
            host=HOST,
            port=PORT,
            user=admin,
            password=admin_password,
            database="clinica_seguranca",
            ssl_disabled=False
        )

        cursor = conexao.cursor()

        cursor.execute("SELECT @@port")

        if cursor.fetchone()[0] != PORT:
            raise RuntimeError("Instância incorreta.")

        cursor.execute(
            "SHOW SESSION STATUS LIKE 'Ssl_cipher'"
        )

        if not cursor.fetchone()[1]:
            raise RuntimeError("Ligação sem TLS.")

        sql = """
            UPDATE usuarios u
            INNER JOIN perfis p
                ON p.perfil_id = u.perfil_id
            SET
                u.password_hash = %s,
                u.estado = 'ATIVO'
            WHERE u.username = %s
            AND u.mysql_username IS NOT NULL
            AND p.estado = 'ATIVO'
        """

        cursor.execute(
            sql,
            (password_hash, username)
        )

        if cursor.rowcount != 1:

            conexao.rollback()

            print(
                "Utilizador não encontrado "
                "ou sem conta MySQL associada."
            )

            return

        conexao.commit()

        print(
            f"Palavra-passe configurada "
            f"para {username}."
        )

    except (
        mysql.connector.Error,
        ValueError,
        RuntimeError
    ) as erro:

        if conexao:
            conexao.rollback()

        print(f"Operação não concluída: {erro}")

    finally:

        if cursor:
            cursor.close()

        if conexao:
            conexao.close()


if __name__ == "__main__":
    main()

from pathlib import Path

import mysql.connector


HOST = "127.0.0.1"
PORT = 3307

CA_FILE = Path(
    r"C:\ASBD\MySQLClinica\certs\ca.pem"
)


def conectar(username, password):

    if not CA_FILE.is_file():

        raise RuntimeError(
            "Certificado CA não encontrado."
        )

    conexao = mysql.connector.connect(

        host=HOST,
        port=PORT,

        user=username,
        password=password,

        connection_timeout=10,

        ssl_disabled=False,
        ssl_ca=str(CA_FILE),

        ssl_verify_cert=True,
        ssl_verify_identity=True,

        tls_versions=[
            "TLSv1.2",
            "TLSv1.3"
        ],

        autocommit=True
    )

    cursor = None

    try:

        cursor = conexao.cursor()

        cursor.execute("SELECT @@port")

        if cursor.fetchone()[0] != PORT:

            raise RuntimeError(
                "Instância MySQL incorreta."
            )

        cursor.execute(
            "SHOW SESSION STATUS "
            "LIKE 'Ssl_cipher'"
        )

        resultado = cursor.fetchone()

        if not resultado or not resultado[1]:

            raise RuntimeError(
                "Ligação TLS indisponível."
            )

        cursor.execute(
            "SET SESSION TRANSACTION "
            "ISOLATION LEVEL READ COMMITTED"
        )

        cursor.execute("SET ROLE DEFAULT")

        return conexao

    except Exception:

        conexao.close()

        raise

    finally:

        if cursor:
            cursor.close()


def consultar(
    conexao,
    sql,
    parametros=None
):

    cursor = conexao.cursor(dictionary=True)

    try:

        cursor.execute(
            sql,
            parametros or ()
        )

        return cursor.fetchall()

    finally:

        cursor.close()


def chamar_procedure(
    conexao,
    procedure,
    parametros=()
):

    cursor = conexao.cursor(dictionary=True)

    resultados = []

    try:

        cursor.callproc(
            procedure,
            parametros
        )

        for resultado in cursor.stored_results():

            resultados.extend(
                resultado.fetchall()
            )

        return resultados

    finally:

        cursor.close()

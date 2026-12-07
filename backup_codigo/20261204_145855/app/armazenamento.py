from pathlib import Path

import psutil

from app.database import consultar


BASE_DIR = Path(
    r"C:\ASBD\MySQLClinica"
)

SCHEMAS = (

    "gestao_clinica",
    "clinica_seguranca",
    "clinica_dba"

)


def bytes_para_mb(valor):

    return round(
        valor / (1024 ** 2), 2
    )


def bytes_para_gb(valor):

    return round(
        valor / (1024 ** 3), 2
    )


def classificar_armazenamento(percentagem):

    if not 0 <= percentagem <= 100:

        raise ValueError(
            "Percentagem inválida."
        )

    if percentagem >= 95:

        return "CRÍTICO"

    if percentagem >= 85:

        return "ALERTA"

    if percentagem >= 70:

        return "ATENÇÃO"

    return "NORMAL"


def obter_disco(caminho=BASE_DIR):

    caminho = Path(caminho)

    if not caminho.exists():

        raise FileNotFoundError(
            "Diretório MySQLClinica não encontrado."
        )

    disco = psutil.disk_usage(
        str(caminho)
    )

    return {

        "total_gb": bytes_para_gb(
            disco.total
        ),

        "utilizado_gb": bytes_para_gb(
            disco.used
        ),

        "livre_gb": bytes_para_gb(
            disco.free
        ),

        "percentagem": disco.percent,

        "estado": classificar_armazenamento(
            disco.percent
        )

    }


def tamanho_diretorio(caminho):

    caminho = Path(caminho)

    if not caminho.exists():

        return {

            "bytes": 0,
            "ficheiros": 0,
            "erros": 0,
            "disponivel": False

        }

    total = 0

    quantidade = 0

    erros = 0

    try:

        for ficheiro in caminho.rglob("*"):

            try:

                if ficheiro.is_symlink():

                    continue

                if ficheiro.is_file():

                    total += ficheiro.stat().st_size

                    quantidade += 1

            except OSError:

                erros += 1

    except OSError:

        erros += 1

    return {

        "bytes": total,

        "ficheiros": quantidade,

        "erros": erros,

        "disponivel": True

    }


def obter_diretorios():

    pastas = (

        "data",
        "logs",
        "backups",
        "certs",
        "monitoring",
        "reports"

    )

    resultados = []

    for nome in pastas:

        caminho = BASE_DIR / nome

        dados = tamanho_diretorio(
            caminho
        )

        resultados.append({

            "diretorio": nome,

            "ficheiros": dados["ficheiros"],

            "tamanho_mb": bytes_para_mb(
                dados["bytes"]
            ),

            "erros": dados["erros"],

            "disponivel": dados["disponivel"]

        })

    return resultados


class ArmazenamentoRepository:

    def __init__(self, conexao):

        self.conexao = conexao


    def verificar_instancia(self):

        resultado = consultar(

            self.conexao,

            """
            SELECT

                @@port AS porta,

                @@datadir AS diretorio,

                VERSION() AS versao
            """

        )

        if resultado[0]["porta"] != 3307:

            raise RuntimeError(
                "Instância MySQL incorreta."
            )

        return resultado[0]


    def obter_schemas(self):

        self.verificar_instancia()

        return consultar(

            self.conexao,

            """
            SELECT *

            FROM
                clinica_dba.vw_armazenamento_schemas

            ORDER BY total_mb DESC
            """

        )


    def obter_tabelas(self):

        self.verificar_instancia()

        return consultar(

            self.conexao,

            """
            SELECT *

            FROM
                clinica_dba.vw_armazenamento_tabelas

            ORDER BY total_mb DESC
            """

        )


    def obter_resumo(self):

        schemas = self.obter_schemas()

        return {

            "total_schemas": len(schemas),

            "total_tabelas": sum(

                int(item["total_tabelas"])

                for item in schemas

            ),

            "total_mb": round(

                sum(

                    float(item["total_mb"] or 0)

                    for item in schemas

                ),

                2

            )

        }


from app.database import consultar


class IncidentesRepository:

    def __init__(self, sessao):

        self.sessao = sessao


    def listar(self):

        self.sessao.exigir_permissao(
            "INCIDENTES_GERIR"
        )

        sql = """
            SELECT *
            FROM clinica_dba.incidentes
            LIMIT 200
        """

        return consultar(
            self.sessao.conexao,
            sql
        )


    def total(self):

        self.sessao.exigir_permissao(
            "INCIDENTES_GERIR"
        )

        sql = """
            SELECT COUNT(*) AS total
            FROM clinica_dba.incidentes
        """

        resultado = consultar(
            self.sessao.conexao,
            sql
        )

        return resultado[0]["total"]

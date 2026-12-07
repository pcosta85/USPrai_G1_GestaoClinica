"""Numeração anual automática; mantém a procedure e restrições existentes."""

def proximo_numero(conexao, consultar):
    ano = int(consultar(conexao, "SELECT YEAR(CURRENT_DATE()) AS ano")[0]["ano"])
    padrao = f"^FT-{ano}-[0-9]{{1,12}}$"
    sql = (
        "SELECT COALESCE(MAX(CAST(SUBSTRING_INDEX(numero_fatura, '-', -1) "
        "AS UNSIGNED)), 0) AS ultimo "
        "FROM gestao_clinica.vw_financeiro_seguro WHERE numero_fatura REGEXP %s"
    )
    ultimo = int(consultar(conexao, sql, (padrao,))[0]["ultimo"])
    if ultimo >= 999999999999:
        raise ValueError("Série anual esgotada. Contacte o administrador.")
    return f"FT-{ano}-{ultimo + 1:06d}"


def emitir_fatura_automatica(conexao, consulta_id, consultar, chamar_procedure):
    """Repete só colidir com a chave única de número, após rollback da procedure."""
    for tentativa in range(5):
        numero = proximo_numero(conexao, consultar)
        try:
            resultados = chamar_procedure(
                conexao, "gestao_clinica.sp_emitir_fatura", (consulta_id, numero))
            return numero, resultados
        except Exception as erro:
            # Não repetir por consulta já faturada, erro de rede ou outro erro.
            if (getattr(erro, "errno", None) != 1062
                    or "uk_fatura_numero" not in str(erro)
                    or tentativa == 4):
                raise

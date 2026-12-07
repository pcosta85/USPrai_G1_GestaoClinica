
import logging
import mysql.connector

from app.database import (
    conectar,
    consultar,
    chamar_procedure
)

from app.security import verificar_password
from app.session import Sessao


# =====================================================
# CONFIGURACAO DE DIAGNOSTICO
# =====================================================

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(message)s"
)

logger = logging.getLogger(__name__)


# =====================================================
# ROLES MYSQL
# =====================================================

ROLES = {
    "DBA": "role_clinica_dba",
    "MEDICO": "role_clinica_medico",
    "RECECIONISTA": "role_clinica_recepcao",
    "FINANCEIRO": "role_clinica_financeiro"
}


# =====================================================
# AUTENTICACAO
# =====================================================

def autenticar(
    mysql_username,
    mysql_password,
    username,
    password
):

    conexao = None
    autenticado = False
    etapa = "Inicialização"

    try:

        # 1. Validar campos

        etapa = "Validação dos campos"

        if not all([
            mysql_username,
            mysql_password,
            username,
            password
        ]):
            logger.warning("Existem campos vazios.")
            return None

        # 2. Ligação MySQL com TLS

        etapa = "Ligação MySQL e TLS"

        conexao = conectar(
            mysql_username,
            mysql_password
        )

        logger.info("[OK] Ligação MySQL estabelecida.")

        # 3. Obter dados de autenticação

        etapa = "sp_obter_autenticacao"

        dados = chamar_procedure(
            conexao,
            "clinica_seguranca.sp_obter_autenticacao"
        )

        if len(dados) != 1:
            logger.warning(
                "Número inesperado de registos: %s",
                len(dados)
            )
            return None

        usuario = dados[0]

        logger.info("[OK] Utilizador encontrado.")

        # 4. Validar utilizador e palavra-passe

        etapa = "Validação das credenciais"

        valido = (
            usuario["username"] == username
            and usuario["estado"] == "ATIVO"
            and usuario["estado_perfil"] == "ATIVO"
            and verificar_password(
                password,
                usuario["password_hash"]
            )
        )

        if not valido:

            logger.warning("Credenciais ou estado inválidos.")

            etapa = "Registo de acesso inválido"

            chamar_procedure(
                conexao,
                "clinica_seguranca.sp_registar_acesso",
                ("FALHA", "Autenticação inválida")
            )

            return None

        logger.info("[OK] Credenciais validadas.")

        # 5. Validar perfil

        etapa = "Validação do perfil"

        perfil = usuario["perfil"]

        if perfil not in ROLES:
            logger.warning("Perfil não reconhecido.")
            return None

        # 6. Verificar roles MySQL

        etapa = "Validação das roles MySQL"

        roles = consultar(
            conexao,
            """
            SELECT ROLE_NAME
            FROM INFORMATION_SCHEMA.ENABLED_ROLES
            """
        )

        roles_ativas = {
            item["ROLE_NAME"]
            for item in roles
        }

        logger.info("Perfil: %s", perfil)
        logger.info("Roles ativas: %s", roles_ativas)

        if roles_ativas != {ROLES[perfil]}:

            logger.warning("Role MySQL incompatível.")

            etapa = "Registo de role incompatível"

            chamar_procedure(
                conexao,
                "clinica_seguranca.sp_registar_acesso",
                ("FALHA", "Role incompatível")
            )

            return None

        logger.info("[OK] Role MySQL validada.")

        # 7. Consultar permissões

        etapa = "sp_minhas_permissoes"

        permissoes = chamar_procedure(
            conexao,
            "clinica_seguranca.sp_minhas_permissoes"
        )

        codigos = {
            item["codigo"]
            for item in permissoes
        }

        logger.info(
            "[OK] Permissões carregadas: %s",
            len(codigos)
        )

        # 8. Criar sessão

        etapa = "Criação da sessão"

        sessao = Sessao(
            usuario_id=usuario["usuario_id"],
            nome=usuario["nome"],
            username=usuario["username"],
            perfil=perfil,
            conexao=conexao,
            permissoes=codigos
        )

        # 9. Registar acesso

        etapa = "sp_registar_acesso"

        chamar_procedure(
            conexao,
            "clinica_seguranca.sp_registar_acesso",
            ("SUCESSO", "Autenticação na aplicação")
        )

        logger.info("[OK] Acesso registado.")

        # 10. Concluir autenticação

        autenticado = True

        logger.info(
            "AUTENTICAÇÃO CONCLUÍDA COM SUCESSO"
        )

        return sessao

    except mysql.connector.Error as erro:

        logger.error(
            "Erro MySQL | Etapa: %s | Código: %s | SQLSTATE: %s",
            etapa,
            erro.errno,
            erro.sqlstate
        )

        return None

    except (RuntimeError, ValueError, TypeError, KeyError) as erro:

        logger.error(
            "Erro da aplicação | Etapa: %s | Tipo: %s",
            etapa,
            type(erro).__name__
        )

        return None

    finally:

        if conexao is not None and not autenticado:

            try:
                conexao.close()

            except mysql.connector.Error:
                logger.warning("Erro ao fechar a ligação.")

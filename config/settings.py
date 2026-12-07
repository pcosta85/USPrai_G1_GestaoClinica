from pathlib import Path


# ==========================================
# DIRETORIO PRINCIPAL
# ==========================================

BASE_DIR = Path(__file__).resolve().parent.parent


# ==========================================
# DIRETORIOS DO PROJETO
# ==========================================

CONFIG_DIR = BASE_DIR / "config"

DATABASE_DIR = BASE_DIR / "database"

MODELS_DIR = BASE_DIR / "models"

SERVICES_DIR = BASE_DIR / "services"

VIEWS_DIR = BASE_DIR / "views"

SQL_DIR = BASE_DIR / "sql"

ASSETS_DIR = BASE_DIR / "assets"

ICONS_DIR = ASSETS_DIR / "icons"

IMAGES_DIR = ASSETS_DIR / "images"

BACKUPS_DIR = BASE_DIR / "backups"

LOGS_DIR = BASE_DIR / "logs"

EXPORTS_DIR = BASE_DIR / "exports"

DOCS_DIR = BASE_DIR / "docs"

EVIDENCIAS_DIR = BASE_DIR / "evidencias"


# ==========================================
# FICHEIROS
# ==========================================

ENV_FILE = BASE_DIR / ".env"

LOG_FILE = LOGS_DIR / "gestao_clinica.log"


# ==========================================
# INFORMACOES ACADEMICAS
# ==========================================

INSTITUICAO = "Universidade de Santiago"

GRUPO = "USPraia-G1"

TEMA = "Gestão de Clínica"

DISCIPLINA = "Administração de Sistemas e Bases de Dados"

ANO_LETIVO = "2026/2027"


# ==========================================
# CRIACAO DOS DIRETORIOS
# ==========================================


def preparar_diretorios():

    diretorios = [
        CONFIG_DIR,
        DATABASE_DIR,
        MODELS_DIR,
        SERVICES_DIR,
        VIEWS_DIR,
        SQL_DIR,
        ASSETS_DIR,
        ICONS_DIR,
        IMAGES_DIR,
        BACKUPS_DIR,
        LOGS_DIR,
        EXPORTS_DIR,
        DOCS_DIR,
        EVIDENCIAS_DIR,
    ]

    for diretorio in diretorios:
        diretorio.mkdir(parents=True, exist_ok=True)

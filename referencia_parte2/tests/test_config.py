import pytest

from services.config_service import ConfigService


def test_nome_aplicacao(monkeypatch):

    monkeypatch.setenv("APP_NAME", "USPraia-G1-GestaoClinica")

    config = ConfigService()

    assert config.app_name == "USPraia-G1-GestaoClinica"


def test_porta_mysql(monkeypatch):

    monkeypatch.setenv("DB_PORT", "3307")

    config = ConfigService()

    assert config.db_port == 3307


def test_porta_invalida(monkeypatch):

    monkeypatch.setenv("DB_PORT", "70000")

    config = ConfigService()

    with pytest.raises(ValueError):
        config.validar()


def test_schemas(monkeypatch):

    monkeypatch.setenv("DB_SCHEMA_CLINICA", "gestao_clinica")

    monkeypatch.setenv("DB_SCHEMA_SEGURANCA", "clinica_seguranca")

    monkeypatch.setenv("DB_SCHEMA_DBA", "clinica_dba")

    config = ConfigService()

    assert config.schema_clinica == "gestao_clinica"

    assert config.schema_seguranca == "clinica_seguranca"

    assert config.schema_dba == "clinica_dba"

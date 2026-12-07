import pytest

from services.security_service import SecurityService


def test_gerar_hash():

    password = "ClinicaTeste2026!"

    password_hash = SecurityService.gerar_hash(password)

    assert password_hash != password

    assert len(password_hash) == 60


def test_password_correta():

    password = "ClinicaTeste2026!"

    password_hash = SecurityService.gerar_hash(password)

    assert SecurityService.verificar_password(password, password_hash)


def test_password_incorreta():

    password_hash = SecurityService.gerar_hash("ClinicaTeste2026!")

    assert not (
        SecurityService.verificar_password("PasswordErrada2026!", password_hash)
    )


def test_password_curta():

    with pytest.raises(ValueError):
        SecurityService.gerar_hash("12345")


def test_hash_invalido():

    assert not (
        SecurityService.verificar_password("ClinicaTeste2026!", "hash-invalido")
    )


def test_salt_aleatorio():

    password = "ClinicaTeste2026!"

    hash1 = SecurityService.gerar_hash(password)

    hash2 = SecurityService.gerar_hash(password)

    assert hash1 != hash2

import logging

from logging.handlers import RotatingFileHandler

from config.settings import LOG_FILE


def configurar_logger(nivel="INFO"):

    logger = logging.getLogger("gestao_clinica")

    logger.setLevel(getattr(logging, nivel.upper(), logging.INFO))

    logger.propagate = False

    if logger.handlers:
        return logger

    LOG_FILE.parent.mkdir(parents=True, exist_ok=True)

    formato = logging.Formatter("%(asctime)s | %(levelname)s | %(name)s | %(message)s")

    # ======================================
    # LOG EM FICHEIRO
    # ======================================

    file_handler = RotatingFileHandler(
        LOG_FILE, maxBytes=5 * 1024 * 1024, backupCount=5, encoding="utf-8"
    )

    file_handler.setFormatter(formato)

    logger.addHandler(file_handler)

    # ======================================
    # LOG NO TERMINAL
    # ======================================

    console_handler = logging.StreamHandler()

    console_handler.setFormatter(formato)

    logger.addHandler(console_handler)

    return logger

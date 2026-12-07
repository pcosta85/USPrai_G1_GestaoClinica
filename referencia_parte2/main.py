import customtkinter as ctk

from config.settings import preparar_diretorios

from services.config_service import ConfigService

from services.logger_service import configurar_logger

from database.connection import Database

from views.setup_view import SetupView


def main():

    # ======================================
    # PREPARAR DIRETORIOS
    # ======================================

    preparar_diretorios()

    # ======================================
    # CONFIGURACOES
    # ======================================

    config = ConfigService()

    config.validar()

    # ======================================
    # LOGS
    # ======================================

    logger = configurar_logger(config.log_level)

    logger.info("Aplicação iniciada.")

    logger.info("Projeto: %s", config.app_name)

    logger.info("Versão: %s", config.app_version)

    # ======================================
    # INTERFACE GRAFICA
    # ======================================

    ctk.set_appearance_mode(config.app_theme)

    ctk.set_default_color_theme(config.app_color_theme)

    # ======================================
    # BASE DE DADOS
    # ======================================

    database = Database(config)

    # ======================================
    # INICIAR APLICACAO
    # ======================================

    app = SetupView(config=config, database=database, logger=logger)

    app.mainloop()


if __name__ == "__main__":
    main()

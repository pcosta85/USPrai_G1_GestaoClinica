# ============================================================
# PROJETO: USPraia-G1-GestaoClinica
# FICHEIRO: app/modules.py
# DESCRIÇÃO: Módulos, permissões e ações por perfil
# ============================================================


# ============================================================
# 1. MÓDULOS POR PERFIL
# ============================================================

MODULES_BY_ROLE = {
    # --------------------------------------------------------
    # DBA — Administração de bases de dados
    # --------------------------------------------------------
    "DBA": [
        (
            "Utilizadores",
            "USUARIOS_GERIR",
            "clinica_seguranca.vw_utilizadores_administracao",
        ),
        (
            "Auditoria",
            "AUDITORIA_CONSULTAR",
            "clinica_seguranca.registo_acessos",
        ),
        (
            "Incidentes",
            "INCIDENTES_GERIR",
            "clinica_dba.incidentes",
        ),
        (
            "Backups",
            "BACKUP_GERIR",
            "clinica_dba.registo_backups",
        ),
        (
            "Restauros",
            "RESTAURO_GERIR",
            "clinica_dba.registo_restauros",
        ),
        (
            "Monitorização",
            "MONITORIZAR",
            "clinica_dba.monitorizacao",
        ),
        (
            "Armazenamento",
            "MONITORIZAR",
            "clinica_dba.vw_armazenamento_schemas",
        ),
    ],

    # --------------------------------------------------------
    # MÉDICO — Gestão clínica
    # --------------------------------------------------------
    "MEDICO": [
        (
            "Meus pacientes",
            "PACIENTES_CONSULTAR",
            "gestao_clinica.vw_meus_pacientes",
        ),
        (
            "Minhas consultas",
            "CONSULTAS_CONSULTAR",
            "gestao_clinica.vw_minhas_consultas",
        ),
        (
            "Tratamentos",
            "TRATAMENTOS_GERIR",
            "gestao_clinica.vw_meus_tratamentos",
        ),
    ],

    # --------------------------------------------------------
    # RECECIONISTA — Atendimento e agendamento
    # --------------------------------------------------------
    "RECECIONISTA": [
        (
            "Pacientes",
            "PACIENTES_CONSULTAR",
            "gestao_clinica.vw_recepcao_pacientes_app",
        ),
        (
            "Agenda",
            "CONSULTAS_CONSULTAR",
            "gestao_clinica.vw_recepcao_agenda_app",
        ),
    ],

    # --------------------------------------------------------
    # FINANCEIRO — Faturação e pagamentos
    # --------------------------------------------------------
    "FINANCEIRO": [
        (
            "Faturas",
            "FATURAS_GERIR",
            "gestao_clinica.vw_consultas_faturacao",
        ),
        (
            "Pagamentos",
            "PAGAMENTOS_GERIR",
            "gestao_clinica.vw_financeiro_seguro",
        ),
    ],
}


# ============================================================
# 2. AÇÕES DISPONÍVEIS POR MÓDULO
# ============================================================

ACTIONS = {
    # --------------------------------------------------------
    # Cadastro de pacientes
    # --------------------------------------------------------
    "Pacientes": [
        (
            "Novo paciente",
            "PACIENTES_GERIR",
            "sp_cadastrar_paciente",
            [
                "Nome",
                "NIF",
                "Nascimento AAAA-MM-DD",
                "Sexo",
                "Telefone",
                "Email",
                "Morada",
            ],
        ),
    ],

    # --------------------------------------------------------
    # Agendamento de consultas
    # --------------------------------------------------------
    "Agenda": [
        (
            "Agendar",
            "CONSULTAS_AGENDAR",
            "sp_agendar_consulta",
            [
                "ID paciente",
                "ID médico",
                "Data AAAA-MM-DD HH:MM:SS",
                "Motivo",
                "Valor",
            ],
        ),
    ],

    # --------------------------------------------------------
    # Diagnóstico médico
    # --------------------------------------------------------
    "Minhas consultas": [
        (
            "Atualizar diagnóstico",
            "CONSULTAS_DIAGNOSTICAR",
            "sp_atualizar_diagnostico",
            [
                "ID consulta",
                "Diagnóstico",
                "Observações",
            ],
        ),
    ],

    # --------------------------------------------------------
    # Registo de tratamentos
    # --------------------------------------------------------
    "Tratamentos": [
        (
            "Registar",
            "TRATAMENTOS_GERIR",
            "sp_registar_tratamento",
            [
                "ID consulta",
                "ID tratamento",
                "Quantidade",
                "Observações",
            ],
        ),
    ],

    # --------------------------------------------------------
    # Emissão de faturas
    # --------------------------------------------------------
    "Faturas": [
        (
            "Emitir",
            "FATURAS_GERIR",
            "sp_emitir_fatura",
            [
                "ID consulta",
                "Número fatura",
            ],
        ),
    ],

    # --------------------------------------------------------
    # Registo de pagamentos
    # --------------------------------------------------------
    "Pagamentos": [
        (
            "Registar",
            "PAGAMENTOS_GERIR",
            "sp_registar_pagamento",
            [
                "ID fatura",
                "Valor",
                "Método",
                "Referência",
            ],
        ),
    ],
}

MODULES_BY_ROLE = {
    "DBA": [
        (
            "Utilizadores",
            "USUARIOS_GERIR",
            "clinica_seguranca.vw_utilizadores_administracao",
        ),
        ("Auditoria", "AUDITORIA_CONSULTAR", "clinica_seguranca.registo_acessos"),
        ("Incidentes", "INCIDENTES_GERIR", "clinica_dba.incidentes"),
        ("Backups", "BACKUP_GERIR", "clinica_dba.registo_backups"),
        ("Restauros", "RESTAURO_GERIR", "clinica_dba.registo_restauros"),
        ("Monitorização", "MONITORIZAR", "clinica_dba.monitorizacao"),
        ("Armazenamento", "MONITORIZAR", "clinica_dba.vw_armazenamento_schemas"),
    ],
    "MEDICO": [
        ("Meus pacientes", "PACIENTES_CONSULTAR", "gestao_clinica.vw_meus_tratamentos"),
        (
            "Minhas consultas",
            "CONSULTAS_CONSULTAR",
            "gestao_clinica.vw_minhas_consultas",
        ),
        ("Tratamentos", "TRATAMENTOS_GERIR", "gestao_clinica.vw_meus_tratamentos"),
    ],
    "RECECIONISTA": [
        ("Pacientes", "PACIENTES_CONSULTAR", "gestao_clinica.pacientes"),
        ("Agenda", "CONSULTAS_CONSULTAR", "gestao_clinica.vw_agenda_recepcao"),
    ],
    "FINANCEIRO": [
        ("Faturas", "FATURAS_GERIR", "gestao_clinica.vw_consultas_faturacao"),
        ("Pagamentos", "PAGAMENTOS_GERIR", "gestao_clinica.vw_financeiro_seguro"),
    ],
}
ACTIONS = {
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
        )
    ],
    "Agenda": [
        (
            "Agendar",
            "CONSULTAS_GERIR",
            "sp_agendar_consulta",
            ["ID paciente", "ID médico", "Data AAAA-MM-DD HH:MM:SS", "Motivo", "Valor"],
        )
    ],
    "Minhas consultas": [
        (
            "Diagnóstico",
            "CONSULTAS_GERIR",
            "sp_atualizar_diagnostico",
            ["ID consulta", "Diagnóstico", "Observações"],
        )
    ],
    "Tratamentos": [
        (
            "Registar",
            "TRATAMENTOS_GERIR",
            "sp_registar_tratamento",
            ["ID consulta", "ID tratamento", "Quantidade", "Observações"],
        )
    ],
    "Faturas": [
        (
            "Emitir",
            "FATURAS_GERIR",
            "sp_emitir_fatura",
            ["ID consulta", "Número fatura"],
        )
    ],
    "Pagamentos": [
        (
            "Registar",
            "PAGAMENTOS_GERIR",
            "sp_registar_pagamento",
            ["ID fatura", "Valor", "Método", "Referência"],
        )
    ],
}

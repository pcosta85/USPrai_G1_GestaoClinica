USE gestao_clinica;

DELIMITER $$

CREATE DEFINER =
    'clinica_audit_definer'@'localhost'
TRIGGER trg_v_consultas_update

AFTER UPDATE ON consultas

FOR EACH ROW

BEGIN

    DECLARE v_usuario_id INT UNSIGNED DEFAULT NULL;

    SELECT MAX(usuario_id)
    INTO v_usuario_id

    FROM clinica_seguranca.usuarios

    WHERE mysql_username =
        SUBSTRING_INDEX(USER(), '@', 1);

    IF NOT (OLD.estado <=> NEW.estado)
       OR NOT (
           OLD.data_consulta <=> NEW.data_consulta
       )
       OR NOT (
           OLD.diagnostico <=> NEW.diagnostico
       )
       OR NOT (
           OLD.observacoes <=> NEW.observacoes
       )
    THEN

        INSERT INTO
            clinica_seguranca.historico_alteracoes
        (
            usuario_id,
            tabela,
            operacao,
            registo_id,
            dados_anteriores,
            dados_novos
        )
        VALUES
        (
            v_usuario_id,
            'gestao_clinica.consultas',
            'UPDATE',
            NEW.consulta_id,

            JSON_OBJECT(
                'estado', OLD.estado,
                'data_consulta', OLD.data_consulta,
                'conta_mysql', USER()
            ),

            JSON_OBJECT(
                'estado', NEW.estado,
                'data_consulta', NEW.data_consulta,
                'diagnostico_alterado',
                    NOT (
                        OLD.diagnostico
                        <=> NEW.diagnostico
                    ),
                'observacoes_alteradas',
                    NOT (
                        OLD.observacoes
                        <=> NEW.observacoes
                    )
            )
        );

    END IF;

END$$

DELIMITER ;

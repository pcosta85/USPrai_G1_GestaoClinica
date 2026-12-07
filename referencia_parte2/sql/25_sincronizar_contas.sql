SELECT
    u.username,
    u.mysql_username,
    u.estado AS estado_aplicacao,
    m.account_locked AS bloqueio_mysql,

    CASE

        WHEN m.User IS NULL
            THEN 'CONTA MYSQL INEXISTENTE'

        WHEN u.estado = 'ATIVO'
             AND m.account_locked = 'Y'
            THEN 'VERIFICAR BLOQUEIO MYSQL'

        WHEN u.estado <> 'ATIVO'
             AND m.account_locked = 'N'
            THEN 'CONTA MYSQL DEVE SER REVISTA'

        ELSE 'CONSISTENTE'

    END AS situacao

FROM clinica_seguranca.usuarios u

LEFT JOIN mysql.user m
    ON m.User = u.mysql_username
    AND m.Host = '127.0.0.1';

-- Executar exclusivamente na instancia 3307

SELECT @@port, @@datadir;

SHOW VARIABLES LIKE 'log_bin';

SHOW VARIABLES LIKE 'binlog_format';

SHOW VARIABLES LIKE 'binlog_row_image';

SHOW VARIABLES LIKE 'sync_binlog';

SHOW VARIABLES LIKE 'innodb_flush_log_at_trx_commit';

SHOW VARIABLES LIKE 'binlog_expire_logs_seconds';

SHOW BINARY LOGS;

SHOW MASTER STATUS;

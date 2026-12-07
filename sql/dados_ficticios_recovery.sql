-- Apenas para revisão e execução manual na instância isolada 3308.
-- Confirmar SELECT @@port, @@datadir antes de executar.
START TRANSACTION;
INSERT INTO gestao_clinica.pacientes(nome,data_nascimento,sexo,email,morada)
VALUES ('Paciente Demonstração A','1990-01-01','NAO_INFORMADO','demo-a@example.invalid','Praia'),
('Paciente Demonstração B','1985-02-01','NAO_INFORMADO','demo-b@example.invalid','Praia');
-- Por defeito não persistir dados.
ROLLBACK;

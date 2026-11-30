SET NAMES utf8mb4;
-- =====================================================================
-- E7 - Demonstração de integridade: comandos que DEVEM falhar.
-- A mensagem de erro abaixo de cada comando foi colada do MySQL 8.0.46.
-- (Rode um por vez no Workbench; cada um falha e não altera nada.)
-- =====================================================================
USE monitoramento_ambiental;

-- E7-1 | Violação de INTEGRIDADE REFERENCIAL: excluir um sensor que já tem leituras, calibrações e manutenções (linha pai com filhos)
DELETE FROM sensor WHERE id_sensor = 1;
-- MENSAGEM DO SGBD: ERROR 1451 (23000) at line 1: Cannot delete or update a parent row: a foreign key constraint fails (`monitoramento_ambiental`.`calibracao`, CONSTRAINT `fk_calibracao_sensor` FOREIGN KEY (`id_sensor`) REFERENCES `sensor` (`id_sensor`))

-- E7-2 | Violação de CHAVE: inserir sensor com chave primária que já existe (id_sensor = 1)
INSERT INTO sensor (id_sensor, id_estacao, id_grandeza, numero_serie, modelo, data_instalacao, situacao)
VALUES (1, 1, 1, 'SN-PM25-9999', 'AirSense P25', '2026-01-01', 'OPERANDO');
-- MENSAGEM DO SGBD: ERROR 1062 (23000) at line 1: Duplicate entry '1' for key 'sensor.PRIMARY'

-- E7-3 | Violação de DOMÍNIO: sensor com situação fora de ('OPERANDO','INATIVO')
INSERT INTO sensor (id_sensor, id_estacao, id_grandeza, numero_serie, modelo, data_instalacao, situacao)
VALUES (99, 1, 1, 'SN-PM25-0099', 'AirSense P25', '2026-01-01', 'QUEBRADO');
-- MENSAGEM DO SGBD: ERROR 3819 (HY000) at line 1: Check constraint 'ck_sensor_situacao' is violated.

-- EXTRA-A | FK composta: leitura do sensor 1 apontando para calibração que pertence a OUTRO sensor
INSERT INTO leitura (id_sensor, data_hora, valor, id_calibracao)
VALUES (1, '2020-01-01 00:00:00', 10.000, (SELECT MIN(id_calibracao) FROM calibracao WHERE id_sensor = 2));
-- MENSAGEM DO SGBD: ERROR 1452 (23000) at line 1: Cannot add or update a child row: a foreign key constraint fails (`monitoramento_ambiental`.`leitura`, CONSTRAINT `fk_leitura_calibracao` FOREIGN KEY (`id_calibracao`, `id_sensor`) REFERENCES `calibracao` (`id_calibracao`, `id_sensor`))

-- EXTRA-B | Especialização exclusiva: marcar como CORRETIVA uma manutenção que já é PREVENTIVA (id 1)
INSERT INTO manutencao_corretiva (id_manutencao, defeito, data_quebra)
VALUES (1, 'Teste', NOW());
-- MENSAGEM DO SGBD: ERROR 1452 (23000) at line 1: Cannot add or update a child row: a foreign key constraint fails (`monitoramento_ambiental`.`manutencao_corretiva`, CONSTRAINT `fk_manut_corr` FOREIGN KEY (`id_manutencao`, `tipo`) REFERENCES `manutencao` (`id_manutencao`, `tipo`))

-- EXTRA-C | Regra de vigência: calibração com validade anterior à data de calibração
INSERT INTO calibracao (id_sensor, id_tecnico, data_calibracao, data_validade)
VALUES (1, 1, '2026-06-01', '2026-05-01');
-- MENSAGEM DO SGBD: ERROR 3819 (HY000) at line 1: Check constraint 'ck_calibracao_vigencia' is violated.

SET NAMES utf8mb4;
USE monitoramento_ambiental;

SELECT COUNT(*) AS linhas_leitura,
       ROUND(COUNT(*) * 8 / 1024 / 1024, 1)  AS mb_so_unidade_estimado,
       ROUND(COUNT(*) * 20 / 1024 / 1024, 1) AS mb_unidade_e_nome_estimado_20B_medios
FROM leitura;

DROP TABLE IF EXISTS leitura_desnorm;
CREATE TABLE leitura_desnorm (
  id_sensor     SMALLINT UNSIGNED NOT NULL,
  data_hora     DATETIME NOT NULL,
  valor         DECIMAL(8,3) NOT NULL,
  id_calibracao INT UNSIGNED NOT NULL,
  grandeza      VARCHAR(40) NOT NULL,
  unidade       VARCHAR(10) NOT NULL,
  PRIMARY KEY (id_sensor, data_hora),
  KEY idx_ld_data (data_hora),
  KEY idx_ld_cal (id_calibracao, id_sensor)
);

INSERT INTO leitura_desnorm
SELECT l.id_sensor, l.data_hora, l.valor, l.id_calibracao, g.nome, u.simbolo
FROM leitura l
JOIN sensor s         ON s.id_sensor = l.id_sensor
JOIN grandeza g       ON g.id_grandeza = s.id_grandeza
JOIN unidade_medida u ON u.id_unidade = g.id_unidade;

ANALYZE TABLE leitura, leitura_desnorm;

SELECT table_name AS tabela, table_rows AS linhas_aprox,
       ROUND(data_length  / 1024 / 1024, 1) AS dados_mb,
       ROUND(index_length / 1024 / 1024, 1) AS indices_mb,
       ROUND((data_length + index_length) / 1024 / 1024, 1) AS total_mb,
       ROUND((data_length + index_length) / table_rows, 1)  AS bytes_por_linha
FROM information_schema.tables
WHERE table_schema = 'monitoramento_ambiental'
  AND table_name IN ('leitura','leitura_desnorm');

SET @mes_ini = DATE_FORMAT(CURDATE() - INTERVAL 1 MONTH, '%Y-%m-01');

EXPLAIN ANALYZE
SELECT x.id_sensor, x.dia, ROUND(x.soma / x.qtd, 2) AS media
FROM (SELECT id_sensor, DATE(data_hora) AS dia, SUM(valor) AS soma, COUNT(*) AS qtd
      FROM leitura
      WHERE data_hora >= @mes_ini AND data_hora < @mes_ini + INTERVAL 1 MONTH
      GROUP BY id_sensor, DATE(data_hora)) x;

EXPLAIN ANALYZE
SELECT id_sensor, dia, ROUND(soma_valores / qtd_leituras, 2) AS media
FROM resumo_diario
WHERE dia >= @mes_ini AND dia < @mes_ini + INTERVAL 1 MONTH;

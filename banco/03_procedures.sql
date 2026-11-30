SET NAMES utf8mb4;
USE monitoramento_ambiental;

DROP PROCEDURE IF EXISTS sp_atualizar_resumo_diario;
DROP PROCEDURE IF EXISTS sp_gerar_leituras;

DELIMITER $$

CREATE PROCEDURE sp_atualizar_resumo_diario()
BEGIN
  DELETE FROM resumo_diario;
  INSERT INTO resumo_diario (id_sensor, dia, qtd_leituras, soma_valores, valor_min, valor_max)
  SELECT id_sensor, DATE(data_hora), COUNT(*), SUM(valor), MIN(valor), MAX(valor)
  FROM leitura
  GROUP BY id_sensor, DATE(data_hora);
END$$

CREATE PROCEDURE sp_gerar_leituras(IN p_dias INT)
BEGIN
  DECLARE v_fim      DATETIME;
  DECLARE v_inicio   DATETIME;
  DECLARE v_n_max    INT;
  DECLARE v_h_ultima INT;
  DECLARE v_id       SMALLINT UNSIGNED DEFAULT 0;

  SET v_fim      = TIMESTAMP(DATE_FORMAT(NOW(), '%Y-%m-%d %H:%i:00'));
  SET v_inicio   = TIMESTAMP(DATE_FORMAT(v_fim - INTERVAL p_dias DAY, '%Y-%m-%d %H:00:00'));
  SET v_n_max    = TIMESTAMPDIFF(MINUTE, v_inicio, v_fim);
  SET v_h_ultima = v_n_max DIV 60;

  SET SESSION cte_max_recursion_depth = 10000000;
  SET SESSION foreign_key_checks = 0;
  SET SESSION unique_checks = 0;

  TRUNCATE TABLE alerta;
  TRUNCATE TABLE leitura;
  DELETE FROM resumo_diario;

  DROP TEMPORARY TABLE IF EXISTS tmp_min;
  CREATE TEMPORARY TABLE tmp_min (
    n INT NOT NULL PRIMARY KEY,
    ts DATETIME NOT NULL,
    h INT NOT NULL,
    minuto_dia SMALLINT NOT NULL
  );
  INSERT INTO tmp_min (n, ts, h, minuto_dia)
  WITH RECURSIVE seq (n) AS (
    SELECT 0 UNION ALL SELECT n + 1 FROM seq WHERE n < v_n_max
  )
  SELECT n, v_inicio + INTERVAL n MINUTE, n DIV 60,
         HOUR(v_inicio + INTERVAL n MINUTE) * 60 + MINUTE(v_inicio + INTERVAL n MINUTE)
  FROM seq;

  DROP TEMPORARY TABLE IF EXISTS tmp_param;
  CREATE TEMPORARY TABLE tmp_param (
    id_sensor SMALLINT UNSIGNED NOT NULL PRIMARY KEY,
    lim1 DECIMAL(8,3), lim2 DECIMAL(8,3), lim3 DECIMAL(8,3),
    id_lim1 INT UNSIGNED, id_lim2 INT UNSIGNED, id_lim3 INT UNSIGNED,
    n_fim INT NOT NULL, gap_ini INT NOT NULL, gap_fim INT NOT NULL,
    ts_fim DATETIME NOT NULL
  );
  INSERT INTO tmp_param
  SELECT s.id_sensor,
         v1.valor_limite, v2.valor_limite, v3.valor_limite,
         v1.id_limiar,    v2.id_limiar,    v3.id_limiar,
         CASE s.id_sensor WHEN 3 THEN v_n_max - 150
                          WHEN 8 THEN v_n_max - 2*1440
                          ELSE v_n_max END,
         CASE s.id_sensor WHEN 12 THEN v_n_max - 20*1440
                          WHEN 20 THEN v_n_max - 40*1440
                          ELSE -1 END,
         CASE s.id_sensor WHEN 12 THEN v_n_max - 17*1440
                          WHEN 20 THEN v_n_max - 38*1440
                          ELSE -1 END,
         v_inicio + INTERVAL (CASE s.id_sensor WHEN 3 THEN v_n_max - 150
                                               WHEN 8 THEN v_n_max - 2*1440
                                               ELSE v_n_max END) MINUTE
  FROM sensor s
  JOIN v_limiar_efetivo v1 ON v1.id_estacao = s.id_estacao AND v1.id_grandeza = s.id_grandeza AND v1.id_nivel = 1
  JOIN v_limiar_efetivo v2 ON v2.id_estacao = s.id_estacao AND v2.id_grandeza = s.id_grandeza AND v2.id_nivel = 2
  JOIN v_limiar_efetivo v3 ON v3.id_estacao = s.id_estacao AND v3.id_grandeza = s.id_grandeza AND v3.id_nivel = 3
  WHERE s.id_sensor <= 30;

  DROP TEMPORARY TABLE IF EXISTS tmp_cal;
  CREATE TEMPORARY TABLE tmp_cal AS
  SELECT id_calibracao, id_sensor, data_calibracao AS ini,
         LEAD(data_calibracao) OVER (PARTITION BY id_sensor ORDER BY data_calibracao) AS fim
  FROM calibracao;

  sensores: LOOP
    SELECT MIN(id_sensor) INTO v_id FROM tmp_param WHERE id_sensor > v_id;
    IF v_id IS NULL THEN LEAVE sensores; END IF;

    INSERT INTO leitura (id_sensor, data_hora, valor, id_calibracao)
    SELECT p.id_sensor, m.ts,
           ROUND(
             CASE
               WHEN MOD(m.h * 7 + p.id_sensor * 13, 173) < 2
                 OR (p.id_sensor IN (1,6) AND m.h = v_h_ultima)
                 THEN p.lim1 + (p.lim3 - p.lim1) *
                      CAST(ELT(1 + MOD(m.h * 5 + p.id_sensor, 4), '0.10','0.35','0.60','1.10') AS DECIMAL(4,2))
                      + p.lim1 * 0.02 * RAND()
               ELSE p.lim1 * (0.30 + 0.12 * SIN(2 * PI() * m.minuto_dia / 1440 + p.id_sensor) + 0.08 * RAND())
             END, 3),
           c.id_calibracao
    FROM tmp_param p
    JOIN tmp_min m ON m.n <= p.n_fim AND NOT (m.n BETWEEN p.gap_ini AND p.gap_fim)
    JOIN tmp_cal c ON c.id_sensor = p.id_sensor
                  AND m.ts >= c.ini AND (c.fim IS NULL OR m.ts < c.fim)
    WHERE p.id_sensor = v_id;
    COMMIT;
  END LOOP sensores;

  INSERT INTO alerta (id_sensor, data_hora, id_limiar, data_encerramento, observacao)
  SELECT l.id_sensor, l.data_hora,
         CASE WHEN l.valor >= p.lim3 THEN p.id_lim3
              WHEN l.valor >= p.lim2 THEN p.id_lim2
              ELSE p.id_lim1 END,
         IF(l.data_hora + INTERVAL 59 MINUTE <= p.ts_fim, l.data_hora + INTERVAL 59 MINUTE, NULL),
         NULL
  FROM leitura l
  JOIN tmp_param p ON p.id_sensor = l.id_sensor
  WHERE MINUTE(l.data_hora) = 0 AND l.valor >= p.lim1;
  COMMIT;

  CALL sp_atualizar_resumo_diario();
  COMMIT;

  SET SESSION unique_checks = 1;
  SET SESSION foreign_key_checks = 1;
END$$

DELIMITER ;

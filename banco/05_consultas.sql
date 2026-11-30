-- =====================================================================
-- E6 - Consultas SQL (5 do enunciado + 5 propostas pelo grupo)
-- Cada consulta: pergunta em comentário, SQL e resultado obtido (até 12 linhas).
-- Resultado gerado em MySQL 8.0.46 em 2026-11-24; tempo = 2ª execução (cache quente).
-- Como as consultas usam NOW(), rode CALL sp_gerar_leituras(93) no mesmo dia da demonstração.
-- =====================================================================
SET NAMES utf8mb4;
USE monitoramento_ambiental;

SET @mes_ini = DATE_FORMAT(CURDATE() - INTERVAL 1 MONTH, '%Y-%m-01');

-- Pergunta 1: Qual a média diária de cada grandeza, por estação, no mês? (mês anterior completo, variável @mes_ini; versão sobre a tabela normalizada 'leitura', agregando por sensor/dia ANTES de juntar com as dimensões)
SELECT e.nome AS estacao, g.nome AS grandeza, x.dia,
       ROUND(SUM(x.soma) / SUM(x.qtd), 2) AS media, u.simbolo AS unidade
FROM (SELECT id_sensor, DATE(data_hora) AS dia, SUM(valor) AS soma, COUNT(*) AS qtd
      FROM leitura
      WHERE data_hora >= @mes_ini AND data_hora < @mes_ini + INTERVAL 1 MONTH
      GROUP BY id_sensor, DATE(data_hora)) x
JOIN sensor s         ON s.id_sensor = x.id_sensor
JOIN estacao e        ON e.id_estacao = s.id_estacao
JOIN grandeza g       ON g.id_grandeza = s.id_grandeza
JOIN unidade_medida u ON u.id_unidade = g.id_unidade
GROUP BY e.id_estacao, e.nome, g.id_grandeza, g.nome, u.simbolo, x.dia
ORDER BY e.nome, g.nome, x.dia;
-- RESULTADO (898 linha(s); 1.68s):
-- +----------------------------+-------------------------------+------------+-------+---------+
-- | estacao                    | grandeza                      | dia        | media | unidade |
-- +----------------------------+-------------------------------+------------+-------+---------+
-- | Algodoal                   | Dióxido de nitrogênio (NO2)   | 2026-10-01 | 81.97 | µg/m³   |
-- | Algodoal                   | Dióxido de nitrogênio (NO2)   | 2026-10-02 | 67.69 | µg/m³   |
-- | Algodoal                   | Dióxido de nitrogênio (NO2)   | 2026-10-03 | 67.93 | µg/m³   |
-- | Algodoal                   | Dióxido de nitrogênio (NO2)   | 2026-10-04 | 75.43 | µg/m³   |
-- | Algodoal                   | Dióxido de nitrogênio (NO2)   | 2026-10-05 | 68.02 | µg/m³   |
-- | Algodoal                   | Dióxido de nitrogênio (NO2)   | 2026-10-06 | 67.84 | µg/m³   |
-- | Algodoal                   | Dióxido de nitrogênio (NO2)   | 2026-10-07 | 68.07 | µg/m³   |
-- | Algodoal                   | Dióxido de nitrogênio (NO2)   | 2026-10-08 | 73.51 | µg/m³   |
-- | Algodoal                   | Dióxido de nitrogênio (NO2)   | 2026-10-09 | 67.88 | µg/m³   |
-- | Algodoal                   | Dióxido de nitrogênio (NO2)   | 2026-10-10 | 68.07 | µg/m³   |
-- | Algodoal                   | Dióxido de nitrogênio (NO2)   | 2026-10-11 | 78.17 | µg/m³   |
-- | Algodoal                   | Dióxido de nitrogênio (NO2)   | 2026-10-12 | 68.37 | µg/m³   |
-- +----------------------------+-------------------------------+------------+-------+---------+
-- ... (demais 886 linhas omitidas)

-- Pergunta 1 (variante): mesma pergunta usando a desnormalização controlada 'resumo_diario' (média = soma/quantidade, correta mesmo com 2 sensores da mesma grandeza na estação)
SELECT e.nome AS estacao, g.nome AS grandeza, r.dia,
       ROUND(SUM(r.soma_valores) / SUM(r.qtd_leituras), 2) AS media, u.simbolo AS unidade
FROM resumo_diario r
JOIN sensor s         ON s.id_sensor = r.id_sensor
JOIN estacao e        ON e.id_estacao = s.id_estacao
JOIN grandeza g       ON g.id_grandeza = s.id_grandeza
JOIN unidade_medida u ON u.id_unidade = g.id_unidade
WHERE r.dia >= @mes_ini AND r.dia < @mes_ini + INTERVAL 1 MONTH
GROUP BY e.id_estacao, e.nome, g.id_grandeza, g.nome, u.simbolo, r.dia
ORDER BY e.nome, g.nome, r.dia;
-- RESULTADO (898 linha(s); 0.01s):
-- +----------------------------+-------------------------------+------------+-------+---------+
-- | estacao                    | grandeza                      | dia        | media | unidade |
-- +----------------------------+-------------------------------+------------+-------+---------+
-- | Algodoal                   | Dióxido de nitrogênio (NO2)   | 2026-10-01 | 81.97 | µg/m³   |
-- | Algodoal                   | Dióxido de nitrogênio (NO2)   | 2026-10-02 | 67.69 | µg/m³   |
-- | Algodoal                   | Dióxido de nitrogênio (NO2)   | 2026-10-03 | 67.93 | µg/m³   |
-- | Algodoal                   | Dióxido de nitrogênio (NO2)   | 2026-10-04 | 75.43 | µg/m³   |
-- | Algodoal                   | Dióxido de nitrogênio (NO2)   | 2026-10-05 | 68.02 | µg/m³   |
-- | Algodoal                   | Dióxido de nitrogênio (NO2)   | 2026-10-06 | 67.84 | µg/m³   |
-- | Algodoal                   | Dióxido de nitrogênio (NO2)   | 2026-10-07 | 68.07 | µg/m³   |
-- | Algodoal                   | Dióxido de nitrogênio (NO2)   | 2026-10-08 | 73.51 | µg/m³   |
-- | Algodoal                   | Dióxido de nitrogênio (NO2)   | 2026-10-09 | 67.88 | µg/m³   |
-- | Algodoal                   | Dióxido de nitrogênio (NO2)   | 2026-10-10 | 68.07 | µg/m³   |
-- | Algodoal                   | Dióxido de nitrogênio (NO2)   | 2026-10-11 | 78.17 | µg/m³   |
-- | Algodoal                   | Dióxido de nitrogênio (NO2)   | 2026-10-12 | 68.37 | µg/m³   |
-- +----------------------------+-------------------------------+------------+-------+---------+
-- ... (demais 886 linhas omitidas)

-- Pergunta 2: Quais leituras ficaram fora do limiar nas últimas 24 horas? (usa o limiar EFETIVO: o da estação, se houver, senão o geral; informa o nível atingido)
SELECT e.nome AS estacao, s.id_sensor, g.nome AS grandeza, l.data_hora, l.valor, u.simbolo AS unidade,
       v1.valor_limite AS limiar_atencao, v1.origem AS origem_limiar,
       CASE WHEN l.valor >= v3.valor_limite THEN 'Emergência'
            WHEN l.valor >= v2.valor_limite THEN 'Alerta'
            ELSE 'Atenção' END AS nivel_atingido
FROM leitura l
JOIN sensor s         ON s.id_sensor = l.id_sensor
JOIN estacao e        ON e.id_estacao = s.id_estacao
JOIN grandeza g       ON g.id_grandeza = s.id_grandeza
JOIN unidade_medida u ON u.id_unidade = g.id_unidade
JOIN v_limiar_efetivo v1 ON v1.id_estacao = s.id_estacao AND v1.id_grandeza = s.id_grandeza AND v1.id_nivel = 1
JOIN v_limiar_efetivo v2 ON v2.id_estacao = s.id_estacao AND v2.id_grandeza = s.id_grandeza AND v2.id_nivel = 2
JOIN v_limiar_efetivo v3 ON v3.id_estacao = s.id_estacao AND v3.id_grandeza = s.id_grandeza AND v3.id_nivel = 3
WHERE l.data_hora >= NOW() - INTERVAL 24 HOUR
  AND l.valor >= v1.valor_limite
ORDER BY l.data_hora DESC, e.nome;
-- RESULTADO (590 linha(s); 0.79s):
-- +----------------------------+-----------+-------------------------------+---------------------+---------+---------+----------------+---------------+----------------+
-- | estacao                    | id_sensor | grandeza                      | data_hora           | valor   | unidade | limiar_atencao | origem_limiar | nivel_atingido |
-- +----------------------------+-----------+-------------------------------+---------------------+---------+---------+----------------+---------------+----------------+
-- | Centro                     |         1 | PM2.5                         | 2026-11-24 11:24:00 |  42.640 | µg/m³   |         25.000 | GERAL         | Atenção        |
-- | Distrito Industrial        |         6 | PM2.5                         | 2026-11-24 11:24:00 |  55.143 | µg/m³   |         25.000 | GERAL         | Alerta         |
-- | Centro                     |         1 | PM2.5                         | 2026-11-24 11:23:00 |  42.810 | µg/m³   |         25.000 | GERAL         | Atenção        |
-- | Distrito Industrial        |         6 | PM2.5                         | 2026-11-24 11:23:00 |  55.347 | µg/m³   |         25.000 | GERAL         | Alerta         |
-- | Centro                     |         1 | PM2.5                         | 2026-11-24 11:22:00 |  42.970 | µg/m³   |         25.000 | GERAL         | Atenção        |
-- | Distrito Industrial        |         6 | PM2.5                         | 2026-11-24 11:22:00 |  55.197 | µg/m³   |         25.000 | GERAL         | Alerta         |
-- | Centro                     |         1 | PM2.5                         | 2026-11-24 11:21:00 |  42.846 | µg/m³   |         25.000 | GERAL         | Atenção        |
-- | Distrito Industrial        |         6 | PM2.5                         | 2026-11-24 11:21:00 |  55.380 | µg/m³   |         25.000 | GERAL         | Alerta         |
-- | Centro                     |         1 | PM2.5                         | 2026-11-24 11:20:00 |  42.754 | µg/m³   |         25.000 | GERAL         | Atenção        |
-- | Distrito Industrial        |         6 | PM2.5                         | 2026-11-24 11:20:00 |  55.234 | µg/m³   |         25.000 | GERAL         | Alerta         |
-- | Centro                     |         1 | PM2.5                         | 2026-11-24 11:19:00 |  42.974 | µg/m³   |         25.000 | GERAL         | Atenção        |
-- | Distrito Industrial        |         6 | PM2.5                         | 2026-11-24 11:19:00 |  55.263 | µg/m³   |         25.000 | GERAL         | Alerta         |
-- +----------------------------+-----------+-------------------------------+---------------------+---------+---------+----------------+---------------+----------------+
-- ... (demais 578 linhas omitidas)

-- Pergunta 3: Quais sensores estão sem enviar leitura há mais de uma hora? (só sensores OPERANDO; inclui os que nunca enviaram)
SELECT e.nome AS estacao, s.id_sensor, s.numero_serie, g.nome AS grandeza,
       ul.ultima_leitura,
       TIMESTAMPDIFF(MINUTE, ul.ultima_leitura, NOW()) AS minutos_sem_leitura
FROM sensor s
JOIN estacao e  ON e.id_estacao = s.id_estacao
JOIN grandeza g ON g.id_grandeza = s.id_grandeza
LEFT JOIN (SELECT id_sensor, MAX(data_hora) AS ultima_leitura
           FROM leitura GROUP BY id_sensor) ul ON ul.id_sensor = s.id_sensor
WHERE s.situacao = 'OPERANDO'
  AND (ul.ultima_leitura IS NULL OR ul.ultima_leitura < NOW() - INTERVAL 1 HOUR)
ORDER BY ul.ultima_leitura IS NULL DESC, ul.ultima_leitura;
-- RESULTADO (3 linha(s); 0.01s):
-- +---------------------+-----------+--------------+--------------+---------------------+---------------------+
-- | estacao             | id_sensor | numero_serie | grandeza     | ultima_leitura      | minutos_sem_leitura |
-- +---------------------+-----------+--------------+--------------+---------------------+---------------------+
-- | Zona Rural Norte    |        31 | SN-PM25-0031 | PM2.5        | NULL                |                NULL |
-- | Distrito Industrial |         8 | SN-O3-0008   | Ozônio (O3)  | 2026-11-22 11:24:00 |                2881 |
-- | Centro              |         3 | SN-O3-0003   | Ozônio (O3)  | 2026-11-24 08:54:00 |                 151 |
-- +---------------------+-----------+--------------+--------------+---------------------+---------------------+

-- Pergunta 4: Quais estações acumularam mais alertas no trimestre? (últimos 3 meses; estações sem alerta aparecem com 0)
SELECT e.nome AS estacao,
       COUNT(a.id_alerta) AS total_alertas,
       SUM(a.id_limiar IS NOT NULL AND n.id_nivel = 3) AS emergencias
FROM estacao e
LEFT JOIN sensor s        ON s.id_estacao = e.id_estacao
LEFT JOIN alerta a        ON a.id_sensor = s.id_sensor
                         AND a.data_hora >= NOW() - INTERVAL 3 MONTH
LEFT JOIN limiar li       ON li.id_limiar = a.id_limiar
LEFT JOIN nivel_alerta n  ON n.id_nivel = li.id_nivel
GROUP BY e.id_estacao, e.nome
ORDER BY total_alertas DESC, e.nome;
-- RESULTADO (10 linha(s); 0.01s):
-- +-----------------------------------+---------------+-------------+
-- | estacao                           | total_alertas | emergencias |
-- +-----------------------------------+---------------+-------------+
-- | Centro                            |           129 |          31 |
-- | Distrito Industrial               |           127 |          31 |
-- | Av. Independência                 |           103 |          27 |
-- | Parque do Engenho Central         |           100 |          24 |
-- | Algodoal                          |            78 |          19 |
-- | Ponte do Mirante                  |            78 |          19 |
-- | Barragem do Rio Piracicaba        |            76 |          19 |
-- | Ribeirão dos Marins               |            76 |          19 |
-- | Terminal Rodoviário (desativada)  |             0 |           0 |
-- | Zona Rural Norte                  |             0 |           0 |
-- +-----------------------------------+---------------+-------------+

-- Pergunta 5: Quais sensores estão com calibração vencida? (última calibração com validade anterior a hoje; sem calibração nenhuma também conta)
SELECT e.nome AS estacao, s.id_sensor, s.numero_serie, g.nome AS grandeza,
       ca.data_calibracao AS ultima_calibracao, ca.data_validade,
       DATEDIFF(CURDATE(), ca.data_validade) AS dias_vencida
FROM sensor s
JOIN estacao e  ON e.id_estacao = s.id_estacao
JOIN grandeza g ON g.id_grandeza = s.id_grandeza
LEFT JOIN v_calibracao_atual ca ON ca.id_sensor = s.id_sensor
WHERE s.situacao = 'OPERANDO'
  AND (ca.id_calibracao IS NULL OR ca.data_validade < CURDATE())
ORDER BY dias_vencida DESC;
-- RESULTADO (5 linha(s); 0.01s):
-- +----------------------------+-----------+--------------+-------------------------------+-------------------+---------------+--------------+
-- | estacao                    | id_sensor | numero_serie | grandeza                      | ultima_calibracao | data_validade | dias_vencida |
-- +----------------------------+-----------+--------------+-------------------------------+-------------------+---------------+--------------+
-- | Distrito Industrial        |         9 | SN-NO2-0009  | Dióxido de nitrogênio (NO2)   | 2026-03-20        | 2026-09-16    |           69 |
-- | Ribeirão dos Marins        |        27 | SN-O3-0027   | Ozônio (O3)                   | 2026-03-22        | 2026-09-18    |           67 |
-- | Parque do Engenho Central  |        15 | SN-PM25-0015 | PM2.5                         | 2026-03-24        | 2026-09-20    |           65 |
-- | Centro                     |         4 | SN-NO2-0004  | Dióxido de nitrogênio (NO2)   | 2026-03-25        | 2026-09-21    |           64 |
-- | Barragem do Rio Piracicaba |        22 | SN-NIV-0022  | Nível do rio                  | 2026-03-27        | 2026-09-23    |           62 |
-- +----------------------------+-----------+--------------+-------------------------------+-------------------+---------------+--------------+

-- Pergunta 6 (do grupo): Quais sensores estão parados por defeito agora (manutenção corretiva em aberto) e há quanto tempo quebraram?
SELECT e.nome AS estacao, s.id_sensor, g.nome AS grandeza, t.nome AS tecnico_responsavel,
       mc.defeito, mc.data_quebra,
       TIMESTAMPDIFF(HOUR, mc.data_quebra, NOW()) AS horas_parado
FROM manutencao m
JOIN manutencao_corretiva mc ON mc.id_manutencao = m.id_manutencao
JOIN sensor s   ON s.id_sensor = m.id_sensor
JOIN estacao e  ON e.id_estacao = s.id_estacao
JOIN grandeza g ON g.id_grandeza = s.id_grandeza
JOIN tecnico t  ON t.id_tecnico = m.id_tecnico
WHERE m.data_fim IS NULL
ORDER BY horas_parado DESC;
-- RESULTADO (2 linha(s); 0.00s):
-- +---------------------+-----------+--------------+---------------------+--------------------------------------+---------------------+--------------+
-- | estacao             | id_sensor | grandeza     | tecnico_responsavel | defeito                              | data_quebra         | horas_parado |
-- +---------------------+-----------+--------------+---------------------+--------------------------------------+---------------------+--------------+
-- | Distrito Industrial |         8 | Ozônio (O3)  | Juliana Moraes      | Bomba de amostragem travada          | 2026-11-22 11:24:08 |           48 |
-- | Centro              |         3 | Ozônio (O3)  | Ana Paula Ferraz    | Falha de comunicação (módulo GSM)    | 2026-11-24 08:54:08 |            2 |
-- +---------------------+-----------+--------------+---------------------+--------------------------------------+---------------------+--------------+

-- Pergunta 7 (do grupo): Qual o custo total de manutenção por técnico e por tipo (preventiva/corretiva) nos últimos 12 meses?
SELECT t.nome AS tecnico,
       SUM(CASE WHEN m.tipo = 'P' THEN m.custo ELSE 0 END) AS custo_preventiva,
       SUM(CASE WHEN m.tipo = 'C' THEN m.custo ELSE 0 END) AS custo_corretiva,
       SUM(m.custo) AS custo_total, COUNT(*) AS qtd_manutencoes
FROM tecnico t
LEFT JOIN manutencao m ON m.id_tecnico = t.id_tecnico
                      AND m.data_inicio >= CURDATE() - INTERVAL 12 MONTH
GROUP BY t.id_tecnico, t.nome
ORDER BY custo_total DESC;
-- RESULTADO (10 linha(s); 0.00s):
-- +--------------------------+------------------+-----------------+-------------+-----------------+
-- | tecnico                  | custo_preventiva | custo_corretiva | custo_total | qtd_manutencoes |
-- +--------------------------+------------------+-----------------+-------------+-----------------+
-- | Paulo Henrique Souza     |           300.00 |         1480.00 |     1780.00 |               4 |
-- | Marcos Vinícius Pereira  |           240.00 |         1480.00 |     1720.00 |               4 |
-- | Ricardo Tavares          |           360.00 |          920.00 |     1280.00 |               4 |
-- | Fernanda Ribeiro         |           240.00 |          350.00 |      590.00 |               4 |
-- | Carlos Eduardo Lima      |           480.00 |            0.00 |      480.00 |               3 |
-- | Beatriz Nogueira         |           480.00 |            0.00 |      480.00 |               3 |
-- | Juliana Moraes           |           420.00 |            0.00 |      420.00 |               4 |
-- | Rodrigo Almeida          |           420.00 |            0.00 |      420.00 |               3 |
-- | Larissa Campos           |           360.00 |            0.00 |      360.00 |               3 |
-- | Ana Paula Ferraz         |           300.00 |            0.00 |      300.00 |               4 |
-- +--------------------------+------------------+-----------------+-------------+-----------------+

-- Pergunta 8 (do grupo): Quais alertas estão em aberto agora, com estação, grandeza, nível e há quanto tempo?
SELECT a.id_alerta, e.nome AS estacao, g.nome AS grandeza, n.nome AS nivel,
       l.valor, u.simbolo AS unidade, li.valor_limite AS limiar_violado,
       a.data_hora AS aberto_em, TIMESTAMPDIFF(MINUTE, a.data_hora, NOW()) AS minutos_aberto
FROM alerta a
JOIN leitura l        ON l.id_sensor = a.id_sensor AND l.data_hora = a.data_hora
JOIN limiar li        ON li.id_limiar = a.id_limiar
JOIN nivel_alerta n   ON n.id_nivel = li.id_nivel
JOIN sensor s         ON s.id_sensor = a.id_sensor
JOIN estacao e        ON e.id_estacao = s.id_estacao
JOIN grandeza g       ON g.id_grandeza = s.id_grandeza
JOIN unidade_medida u ON u.id_unidade = g.id_unidade
WHERE a.data_encerramento IS NULL
ORDER BY a.data_hora;
-- RESULTADO (2 linha(s); 0.01s):
-- +-----------+---------------------+----------+-----------+--------+---------+----------------+---------------------+----------------+
-- | id_alerta | estacao             | grandeza | nivel     | valor  | unidade | limiar_violado | aberto_em           | minutos_aberto |
-- +-----------+---------------------+----------+-----------+--------+---------+----------------+---------------------+----------------+
-- |        27 | Centro              | PM2.5    | Atenção   | 42.687 | µg/m³   |         25.000 | 2026-11-24 11:00:00 |             25 |
-- |       157 | Distrito Industrial | PM2.5    | Alerta    | 55.238 | µg/m³   |         50.000 | 2026-11-24 11:00:00 |             25 |
-- +-----------+---------------------+----------+-----------+--------+---------+----------------+---------------------+----------------+

-- Pergunta 9 (do grupo): Quais estações têm limiar próprio (sobrepondo o geral) e quanto ele difere do limiar geral da grandeza (nível Atenção)?
SELECT e.nome AS estacao, g.nome AS grandeza,
       lg.valor_limite AS limiar_geral, le.valor_limite AS limiar_da_estacao,
       ROUND(le.valor_limite - lg.valor_limite, 3) AS diferenca
FROM limiar le
JOIN estacao e  ON e.id_estacao = le.id_estacao
JOIN grandeza g ON g.id_grandeza = le.id_grandeza
JOIN limiar lg  ON lg.id_estacao IS NULL AND lg.id_grandeza = le.id_grandeza AND lg.id_nivel = le.id_nivel
WHERE le.id_nivel = 1
ORDER BY e.nome, g.nome;
-- RESULTADO (5 linha(s); 0.00s):
-- +----------------------------+---------------+--------------+-------------------+-----------+
-- | estacao                    | grandeza      | limiar_geral | limiar_da_estacao | diferenca |
-- +----------------------------+---------------+--------------+-------------------+-----------+
-- | Barragem do Rio Piracicaba | Nível do rio  |        3.000 |             3.500 |     0.500 |
-- | Parque do Engenho Central  | Ozônio (O3)   |      100.000 |            80.000 |   -20.000 |
-- | Parque do Engenho Central  | PM10          |       50.000 |            30.000 |   -20.000 |
-- | Parque do Engenho Central  | PM2.5         |       25.000 |            15.000 |   -10.000 |
-- | Ponte do Mirante           | Nível do rio  |        3.000 |             2.500 |    -0.500 |
-- +----------------------------+---------------+--------------+-------------------+-----------+

-- Pergunta 10 (do grupo): Na última semana, qual o percentual de leituras coletadas com a calibração já VENCIDA, por sensor? (usa a calibração registrada em cada leitura)
SELECT e.nome AS estacao, s.id_sensor, g.nome AS grandeza,
       COUNT(*) AS leituras_semana,
       SUM(DATE(l.data_hora) > c.data_validade) AS com_calibracao_vencida,
       ROUND(100 * SUM(DATE(l.data_hora) > c.data_validade) / COUNT(*), 1) AS pct_vencida
FROM leitura l
JOIN calibracao c ON c.id_calibracao = l.id_calibracao
JOIN sensor s     ON s.id_sensor = l.id_sensor
JOIN estacao e    ON e.id_estacao = s.id_estacao
JOIN grandeza g   ON g.id_grandeza = s.id_grandeza
WHERE l.data_hora >= NOW() - INTERVAL 7 DAY
GROUP BY e.nome, s.id_sensor, g.nome
HAVING com_calibracao_vencida > 0
ORDER BY pct_vencida DESC, s.id_sensor;
-- RESULTADO (5 linha(s); 1.85s):
-- +----------------------------+-----------+-------------------------------+-----------------+------------------------+-------------+
-- | estacao                    | id_sensor | grandeza                      | leituras_semana | com_calibracao_vencida | pct_vencida |
-- +----------------------------+-----------+-------------------------------+-----------------+------------------------+-------------+
-- | Centro                     |         4 | Dióxido de nitrogênio (NO2)   |           10079 |                  10079 |       100.0 |
-- | Distrito Industrial        |         9 | Dióxido de nitrogênio (NO2)   |           10079 |                  10079 |       100.0 |
-- | Parque do Engenho Central  |        15 | PM2.5                         |           10079 |                  10079 |       100.0 |
-- | Barragem do Rio Piracicaba |        22 | Nível do rio                  |           10079 |                  10079 |       100.0 |
-- | Ribeirão dos Marins        |        27 | Ozônio (O3)                   |           10079 |                  10079 |       100.0 |
-- +----------------------------+-----------+-------------------------------+-----------------+------------------------+-------------+

namespace MonitoramentoAmbiental;

public sealed record ConsultaSql(string Codigo, string Titulo, string Sql, string AbaExcel)
{
    public bool UsaMesIni => Sql.Contains("@mes_ini");

    public override string ToString() => $"{Codigo} - {Titulo}";
}

public static class Consultas
{
    public static readonly IReadOnlyList<ConsultaSql> Lista = new[]
    {
        new ConsultaSql("Q1", "Pergunta 1: Qual a média diária de cada grandeza, por estação, no mês?",
"""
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
""",
            "Q01 Media diaria"),
        new ConsultaSql("Q1B", "Pergunta 1 (variante): média diária usando o resumo_diario",
"""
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
""",
            "Q01b Media (resumo)"),
        new ConsultaSql("Q2", "Pergunta 2: Quais leituras ficaram fora do limiar nas últimas 24 horas?",
"""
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
""",
            "Q02 Fora do limiar 24h"),
        new ConsultaSql("Q3", "Pergunta 3: Quais sensores estão sem enviar leitura há mais de uma hora?",
"""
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
""",
            "Q03 Sensores sem leitura"),
        new ConsultaSql("Q4", "Pergunta 4: Quais estações acumularam mais alertas no trimestre?",
"""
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
""",
            "Q04 Alertas por estacao"),
        new ConsultaSql("Q5", "Pergunta 5: Quais sensores estão com calibração vencida?",
"""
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
""",
            "Q05 Calibracao vencida"),
        new ConsultaSql("Q6", "Pergunta 6 (do grupo): Quais sensores estão parados por defeito agora (manutenção corretiva em aberto) e há quanto tempo quebraram?",
"""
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
""",
            "Q06 Parados por defeito"),
        new ConsultaSql("Q7", "Pergunta 7 (do grupo): Qual o custo total de manutenção por técnico e por tipo (preventiva/corretiva) nos últimos 12 meses?",
"""
SELECT t.nome AS tecnico,
       SUM(CASE WHEN m.tipo = 'P' THEN m.custo ELSE 0 END) AS custo_preventiva,
       SUM(CASE WHEN m.tipo = 'C' THEN m.custo ELSE 0 END) AS custo_corretiva,
       SUM(m.custo) AS custo_total, COUNT(*) AS qtd_manutencoes
FROM tecnico t
LEFT JOIN manutencao m ON m.id_tecnico = t.id_tecnico
                      AND m.data_inicio >= CURDATE() - INTERVAL 12 MONTH
GROUP BY t.id_tecnico, t.nome
ORDER BY custo_total DESC;
""",
            "Q07 Custo manutencao"),
        new ConsultaSql("Q8", "Pergunta 8 (do grupo): Quais alertas estão em aberto agora, com estação, grandeza, nível e há quanto tempo?",
"""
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
""",
            "Q08 Alertas em aberto"),
        new ConsultaSql("Q9", "Pergunta 9 (do grupo): Quais estações têm limiar próprio (sobrepondo o geral) e quanto ele difere do limiar geral da grandeza (nível Atenção)?",
"""
SELECT e.nome AS estacao, g.nome AS grandeza,
       lg.valor_limite AS limiar_geral, le.valor_limite AS limiar_da_estacao,
       ROUND(le.valor_limite - lg.valor_limite, 3) AS diferenca
FROM limiar le
JOIN estacao e  ON e.id_estacao = le.id_estacao
JOIN grandeza g ON g.id_grandeza = le.id_grandeza
JOIN limiar lg  ON lg.id_estacao IS NULL AND lg.id_grandeza = le.id_grandeza AND lg.id_nivel = le.id_nivel
WHERE le.id_nivel = 1
ORDER BY e.nome, g.nome;
""",
            "Q09 Limiar proprio"),
        new ConsultaSql("Q10", "Pergunta 10 (do grupo): Na última semana, qual o percentual de leituras coletadas com a calibração já VENCIDA, por sensor?",
"""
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
""",
            "Q10 Leituras calib vencida"),
    };
}

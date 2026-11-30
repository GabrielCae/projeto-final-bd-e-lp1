SET NAMES utf8mb4;
USE monitoramento_ambiental;
CALL sp_gerar_leituras(93);

SELECT 'leitura' AS tabela, COUNT(*) AS linhas FROM leitura
UNION ALL SELECT 'alerta', COUNT(*) FROM alerta
UNION ALL SELECT 'resumo_diario', COUNT(*) FROM resumo_diario;

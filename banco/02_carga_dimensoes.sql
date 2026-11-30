SET NAMES utf8mb4;
USE monitoramento_ambiental;

INSERT INTO unidade_medida (id_unidade, simbolo, descricao) VALUES
 (1,'µg/m³','Microgramas por metro cúbico'),
 (2,'ppm','Partes por milhão'),
 (3,'m','Metros'),
 (4,'m³/s','Metros cúbicos por segundo'),
 (5,'mm','Milímetros'),
 (6,'NTU','Unidade nefelométrica de turbidez');

INSERT INTO grandeza (id_grandeza, nome, categoria, id_unidade) VALUES
 (1,'PM2.5','AR',1), (2,'PM10','AR',1), (3,'Ozônio (O3)','AR',1),
 (4,'Dióxido de nitrogênio (NO2)','AR',1), (5,'Monóxido de carbono (CO)','AR',2),
 (6,'Dióxido de enxofre (SO2)','AR',1), (7,'Nível do rio','RIO',3),
 (8,'Vazão do rio','RIO',4), (9,'Precipitação','RIO',5), (10,'Turbidez da água','RIO',6);

INSERT INTO nivel_alerta (id_nivel, nome) VALUES (1,'Atenção'),(2,'Alerta'),(3,'Emergência');

INSERT INTO estacao (id_estacao, nome, logradouro, bairro, latitude, longitude, data_instalacao, situacao) VALUES
 (1,'Centro','Praça José Bonifácio','Centro',-22.725300,-47.649200,'2023-03-10','ATIVA'),
 (2,'Distrito Industrial','Av. Limeira, 2500','Distrito Industrial',-22.690100,-47.610400,'2023-03-10','ATIVA'),
 (3,'Av. Independência','Av. Independência, 900','Alemães',-22.700800,-47.640300,'2023-05-22','ATIVA'),
 (4,'Parque do Engenho Central','Av. Maurice Allain, 454','Engenho Central',-22.736900,-47.651500,'2023-05-22','ATIVA'),
 (5,'Ponte do Mirante','Rua do Porto, s/n','Rio das Pedras',-22.724400,-47.644400,'2023-08-15','ATIVA'),
 (6,'Barragem do Rio Piracicaba','Rod. Samuel de Castro Neves','Santa Terezinha',-22.713200,-47.684600,'2023-08-15','ATIVA'),
 (7,'Ribeirão dos Marins','Estrada dos Marins, km 3','Marins',-22.771000,-47.600900,'2024-02-01','ATIVA'),
 (8,'Algodoal','Rua Algodoal, 120','Algodoal',-22.742500,-47.620700,'2024-02-01','ATIVA'),
 (9,'Zona Rural Norte','Estrada Municipal PIR-010','Zona Rural',-22.640000,-47.660000,CURDATE() - INTERVAL 2 DAY,'ATIVA'),
 (10,'Terminal Rodoviário (desativada)','Av. Armando de Salles Oliveira','Centro',-22.727700,-47.645500,'2023-03-10','INATIVA');

INSERT INTO tecnico (id_tecnico, nome, matricula, email, data_admissao) VALUES
 (1,'Marcos Vinícius Pereira','T-0001','marcos.pereira@prefeitura.example','2019-02-04'),
 (2,'Ana Paula Ferraz','T-0002','ana.ferraz@prefeitura.example','2020-06-15'),
 (3,'Ricardo Tavares','T-0003','ricardo.tavares@prefeitura.example','2018-09-10'),
 (4,'Juliana Moraes','T-0004','juliana.moraes@prefeitura.example','2021-01-18'),
 (5,'Carlos Eduardo Lima','T-0005',NULL,'2017-03-27'),
 (6,'Fernanda Ribeiro','T-0006','fernanda.ribeiro@prefeitura.example','2022-04-11'),
 (7,'Paulo Henrique Souza','T-0007','paulo.souza@prefeitura.example','2019-11-05'),
 (8,'Larissa Campos','T-0008','larissa.campos@prefeitura.example','2023-02-20'),
 (9,'Rodrigo Almeida','T-0009',NULL,'2016-08-01'),
 (10,'Beatriz Nogueira','T-0010','beatriz.nogueira@prefeitura.example','2024-07-08');

INSERT INTO tecnico_telefone (id_tecnico, telefone) VALUES
 (1,'19991110001'),(1,'1934220001'),(2,'19991110002'),(3,'19991110003'),(3,'1934220003'),
 (4,'19991110004'),(5,'19991110005'),(6,'19991110006'),(6,'1934220006'),(7,'19991110007'),
 (8,'19991110008'),(9,'19991110009'),(10,'19991110010'),(10,'1934220010');

INSERT INTO sensor (id_sensor, id_estacao, id_grandeza, numero_serie, modelo, data_instalacao, situacao) VALUES
 (1,1,1,'SN-PM25-0001','AirSense P25','2023-03-10','OPERANDO'),
 (2,1,2,'SN-PM10-0002','AirSense P10','2023-03-10','OPERANDO'),
 (3,1,3,'SN-O3-0003','GasPro O3','2023-03-10','OPERANDO'),
 (4,1,4,'SN-NO2-0004','GasPro NO2','2023-03-10','OPERANDO'),
 (5,1,5,'SN-CO-0005','GasPro CO','2023-03-10','OPERANDO'),
 (6,2,1,'SN-PM25-0006','AirSense P25','2023-03-10','OPERANDO'),
 (7,2,2,'SN-PM10-0007','AirSense P10','2023-03-10','OPERANDO'),
 (8,2,3,'SN-O3-0008','GasPro O3','2023-03-10','OPERANDO'),
 (9,2,4,'SN-NO2-0009','GasPro NO2','2023-03-10','OPERANDO'),
 (10,2,5,'SN-CO-0010','GasPro CO','2023-03-10','OPERANDO'),
 (11,3,1,'SN-PM25-0011','AirSense P25','2023-05-22','OPERANDO'),
 (12,3,2,'SN-PM10-0012','AirSense P10','2023-05-22','OPERANDO'),
 (13,3,4,'SN-NO2-0013','GasPro NO2','2023-05-22','OPERANDO'),
 (14,3,5,'SN-CO-0014','GasPro CO','2023-05-22','OPERANDO'),
 (15,4,1,'SN-PM25-0015','AirSense P25','2023-05-22','OPERANDO'),
 (16,4,2,'SN-PM10-0016','AirSense P10','2023-05-22','OPERANDO'),
 (17,4,3,'SN-O3-0017','GasPro O3','2023-05-22','OPERANDO'),
 (18,4,4,'SN-NO2-0018','GasPro NO2','2023-05-22','OPERANDO'),
 (19,5,7,'SN-NIV-0019','HidroRadar R1','2023-08-15','OPERANDO'),
 (20,5,1,'SN-PM25-0020','AirSense P25','2023-08-15','OPERANDO'),
 (21,5,2,'SN-PM10-0021','AirSense P10','2023-08-15','OPERANDO'),
 (22,6,7,'SN-NIV-0022','HidroRadar R1','2023-08-15','OPERANDO'),
 (23,6,7,'SN-NIV-0023','Boia BX-200','2023-08-15','OPERANDO'),
 (24,6,2,'SN-PM10-0024','AirSense P10','2023-08-15','OPERANDO'),
 (25,7,7,'SN-NIV-0025','HidroRadar R1','2024-02-01','OPERANDO'),
 (26,7,1,'SN-PM25-0026','AirSense P25','2024-02-01','OPERANDO'),
 (27,7,3,'SN-O3-0027','GasPro O3','2024-02-01','OPERANDO'),
 (28,8,1,'SN-PM25-0028','AirSense P25','2024-02-01','OPERANDO'),
 (29,8,2,'SN-PM10-0029','AirSense P10','2024-02-01','OPERANDO'),
 (30,8,4,'SN-NO2-0030','GasPro NO2','2024-02-01','OPERANDO'),
 (31,9,1,'SN-PM25-0031','AirSense P25',CURDATE() - INTERVAL 2 DAY,'OPERANDO'),
 (32,9,7,'SN-NIV-0032','HidroRadar R1',CURDATE() - INTERVAL 2 DAY,'INATIVO');

INSERT INTO limiar (id_grandeza, id_estacao, id_nivel, valor_limite) VALUES
 (1,NULL,1,25),(1,NULL,2,50),(1,NULL,3,75),
 (2,NULL,1,50),(2,NULL,2,100),(2,NULL,3,150),
 (3,NULL,1,100),(3,NULL,2,160),(3,NULL,3,200),
 (4,NULL,1,200),(4,NULL,2,320),(4,NULL,3,400),
 (5,NULL,1,9),(5,NULL,2,15),(5,NULL,3,30),
 (6,NULL,1,40),(6,NULL,2,80),(6,NULL,3,120),
 (7,NULL,1,3.0),(7,NULL,2,4.0),(7,NULL,3,5.0),
 (8,NULL,1,300),(8,NULL,2,450),(8,NULL,3,600),
 (9,NULL,1,20),(9,NULL,2,40),(9,NULL,3,60),
 (10,NULL,1,40),(10,NULL,2,70),(10,NULL,3,100);

INSERT INTO limiar (id_grandeza, id_estacao, id_nivel, valor_limite) VALUES
 (1,4,1,15),(1,4,2,30),(1,4,3,50),
 (2,4,1,30),(2,4,2,60),(2,4,3,90),
 (3,4,1,80),(3,4,2,130),(3,4,3,180),
 (7,5,1,2.5),(7,5,2,3.5),(7,5,3,4.5),
 (7,6,1,3.5),(7,6,2,4.5),(7,6,3,5.5);

INSERT INTO calibracao (id_sensor, id_tecnico, data_calibracao, data_validade, fator_ganho, deslocamento, certificado)
SELECT s.id_sensor, 1 + MOD(s.id_sensor,10),
       CURDATE() - INTERVAL (240 + MOD(s.id_sensor,10)) DAY,
       CURDATE() - INTERVAL (60  + MOD(s.id_sensor,10)) DAY,
       ROUND(0.97 + MOD(s.id_sensor,7)*0.01, 5),
       ROUND(-0.5 + MOD(s.id_sensor,5)*0.25, 3),
       CONCAT('CERT-A-', LPAD(s.id_sensor,4,'0'))
FROM sensor s WHERE s.id_sensor <= 30;

INSERT INTO calibracao (id_sensor, id_tecnico, data_calibracao, data_validade, fator_ganho, deslocamento, certificado)
SELECT s.id_sensor, 1 + MOD(s.id_sensor + 3,10),
       CURDATE() - INTERVAL (65 + MOD(s.id_sensor,10)) DAY,
       CURDATE() - INTERVAL (65 + MOD(s.id_sensor,10)) DAY + INTERVAL 180 DAY,
       ROUND(0.98 + MOD(s.id_sensor,5)*0.01, 5),
       ROUND(-0.25 + MOD(s.id_sensor,4)*0.1, 3),
       CONCAT('CERT-B-', LPAD(s.id_sensor,4,'0'))
FROM sensor s WHERE s.id_sensor <= 30 AND s.id_sensor NOT IN (4,9,15,22,27);

INSERT INTO calibracao (id_sensor, id_tecnico, data_calibracao, data_validade, fator_ganho, deslocamento, certificado)
SELECT s.id_sensor, 10, CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 180 DAY,
       1.00000, 0.000, CONCAT('CERT-N-', LPAD(s.id_sensor,4,'0'))
FROM sensor s WHERE s.id_sensor IN (31,32);

INSERT INTO manutencao (id_manutencao, id_sensor, id_tecnico, tipo, data_inicio, data_fim, custo, descricao)
SELECT s.id_sensor, s.id_sensor, 1 + MOD(s.id_sensor,10), 'P',
       CURDATE() - INTERVAL (10 + MOD(s.id_sensor,30)) DAY + INTERVAL 9 HOUR,
       CURDATE() - INTERVAL (10 + MOD(s.id_sensor,30)) DAY + INTERVAL 11 HOUR,
       80 + MOD(s.id_sensor,5)*20,
       'Limpeza, inspeção visual e teste de comunicação'
FROM sensor s WHERE s.id_sensor <= 30;

INSERT INTO manutencao_preventiva (id_manutencao, periodicidade_dias, checklist)
SELECT id_manutencao, 90, 'Limpeza; cabos; bateria; sinal; relógio'
FROM manutencao WHERE tipo = 'P';

INSERT INTO manutencao (id_manutencao, id_sensor, id_tecnico, tipo, data_inicio, data_fim, custo, descricao) VALUES
 (101, 3, 2,'C', NOW() - INTERVAL 2 HOUR,  NULL, 0,      'Sensor sem comunicação; técnico acionado'),
 (102, 8, 4,'C', NOW() - INTERVAL 1 DAY,   NULL, 0,      'Aguardando peça (bomba de amostragem)'),
 (103,12, 6,'C', CURDATE() - INTERVAL 18 DAY, CURDATE() - INTERVAL 17 DAY, 350.00, 'Limpeza óptica e troca de filtro'),
 (104,20, 3,'C', CURDATE() - INTERVAL 39 DAY, CURDATE() - INTERVAL 38 DAY, 920.00, 'Desobstrução e troca da boia'),
 (105, 5, 1,'C', CURDATE() - INTERVAL 149 DAY, CURDATE() - INTERVAL 148 DAY, 1480.00, 'Troca da célula eletroquímica'),
 (106,14, 7,'C', CURDATE() - INTERVAL 119 DAY, CURDATE() - INTERVAL 118 DAY, 1480.00, 'Troca da célula eletroquímica');

INSERT INTO manutencao_corretiva (id_manutencao, defeito, causa, data_quebra) VALUES
 (101,'Falha de comunicação (módulo GSM)', NULL, NOW() - INTERVAL 150 MINUTE),
 (102,'Bomba de amostragem travada', NULL, NOW() - INTERVAL 2 DAY),
 (103,'Sensor óptico obstruído','Poeira acumulada', CURDATE() - INTERVAL 20 DAY),
 (104,'Boia travada','Sedimentos após cheia', CURDATE() - INTERVAL 40 DAY),
 (105,'Resposta lenta e deriva','Fim da vida útil da célula', CURDATE() - INTERVAL 150 DAY),
 (106,'Resposta lenta e deriva','Fim da vida útil da célula', CURDATE() - INTERVAL 120 DAY);

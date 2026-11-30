SET NAMES utf8mb4;
DROP DATABASE IF EXISTS monitoramento_ambiental;
CREATE DATABASE monitoramento_ambiental
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE monitoramento_ambiental;

CREATE TABLE unidade_medida (
  id_unidade  TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  simbolo     VARCHAR(10) NOT NULL,
  descricao   VARCHAR(60) NOT NULL,
  CONSTRAINT pk_unidade_medida PRIMARY KEY (id_unidade),
  CONSTRAINT uq_unidade_simbolo UNIQUE (simbolo)
);

CREATE TABLE grandeza (
  id_grandeza TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome        VARCHAR(40) NOT NULL,
  categoria   VARCHAR(3)  NOT NULL,
  id_unidade  TINYINT UNSIGNED NOT NULL,
  CONSTRAINT pk_grandeza PRIMARY KEY (id_grandeza),
  CONSTRAINT uq_grandeza_nome UNIQUE (nome),
  CONSTRAINT ck_grandeza_categoria CHECK (categoria IN ('AR','RIO')),
  CONSTRAINT fk_grandeza_unidade FOREIGN KEY (id_unidade)
    REFERENCES unidade_medida (id_unidade)
);

CREATE TABLE nivel_alerta (
  id_nivel TINYINT UNSIGNED NOT NULL,
  nome     VARCHAR(15) NOT NULL,
  CONSTRAINT pk_nivel_alerta PRIMARY KEY (id_nivel),
  CONSTRAINT uq_nivel_nome UNIQUE (nome),
  CONSTRAINT ck_nivel_faixa CHECK (id_nivel BETWEEN 1 AND 3)
);

CREATE TABLE estacao (
  id_estacao      SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome            VARCHAR(60) NOT NULL,
  logradouro      VARCHAR(80) NULL,
  bairro          VARCHAR(50) NULL,
  latitude        DECIMAL(9,6) NOT NULL,
  longitude       DECIMAL(9,6) NOT NULL,
  data_instalacao DATE NOT NULL,
  situacao        VARCHAR(7) NOT NULL DEFAULT 'ATIVA',
  CONSTRAINT pk_estacao PRIMARY KEY (id_estacao),
  CONSTRAINT uq_estacao_nome UNIQUE (nome),
  CONSTRAINT ck_estacao_lat CHECK (latitude  BETWEEN -90  AND 90),
  CONSTRAINT ck_estacao_lon CHECK (longitude BETWEEN -180 AND 180),
  CONSTRAINT ck_estacao_situacao CHECK (situacao IN ('ATIVA','INATIVA'))
);

CREATE TABLE tecnico (
  id_tecnico    SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome          VARCHAR(80) NOT NULL,
  matricula     VARCHAR(10) NOT NULL,
  email         VARCHAR(80) NULL,
  data_admissao DATE NOT NULL,
  CONSTRAINT pk_tecnico PRIMARY KEY (id_tecnico),
  CONSTRAINT uq_tecnico_matricula UNIQUE (matricula)
);

CREATE TABLE tecnico_telefone (
  id_tecnico SMALLINT UNSIGNED NOT NULL,
  telefone   VARCHAR(15) NOT NULL,
  CONSTRAINT pk_tecnico_telefone PRIMARY KEY (id_tecnico, telefone),
  CONSTRAINT fk_telefone_tecnico FOREIGN KEY (id_tecnico)
    REFERENCES tecnico (id_tecnico) ON DELETE CASCADE
);

CREATE TABLE sensor (
  id_sensor       SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_estacao      SMALLINT UNSIGNED NOT NULL,
  id_grandeza     TINYINT  UNSIGNED NOT NULL,
  numero_serie    VARCHAR(30) NOT NULL,
  modelo          VARCHAR(40) NULL,
  data_instalacao DATE NOT NULL,
  situacao        VARCHAR(8) NOT NULL DEFAULT 'OPERANDO',
  CONSTRAINT pk_sensor PRIMARY KEY (id_sensor),
  CONSTRAINT uq_sensor_serie UNIQUE (numero_serie),
  CONSTRAINT ck_sensor_situacao CHECK (situacao IN ('OPERANDO','INATIVO')),
  CONSTRAINT fk_sensor_estacao  FOREIGN KEY (id_estacao)  REFERENCES estacao (id_estacao),
  CONSTRAINT fk_sensor_grandeza FOREIGN KEY (id_grandeza) REFERENCES grandeza (id_grandeza)
);

CREATE TABLE calibracao (
  id_calibracao   INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_sensor       SMALLINT UNSIGNED NOT NULL,
  id_tecnico      SMALLINT UNSIGNED NOT NULL,
  data_calibracao DATE NOT NULL,
  data_validade   DATE NOT NULL,
  fator_ganho     DECIMAL(8,5) NOT NULL DEFAULT 1,
  deslocamento    DECIMAL(8,3) NOT NULL DEFAULT 0,
  certificado     VARCHAR(30) NULL,
  CONSTRAINT pk_calibracao PRIMARY KEY (id_calibracao),
  CONSTRAINT uq_calibracao_sensor_data UNIQUE (id_sensor, data_calibracao),
  CONSTRAINT uq_calibracao_id_sensor UNIQUE (id_calibracao, id_sensor),
  CONSTRAINT ck_calibracao_vigencia CHECK (data_validade > data_calibracao),
  CONSTRAINT ck_calibracao_ganho CHECK (fator_ganho > 0),
  CONSTRAINT fk_calibracao_sensor  FOREIGN KEY (id_sensor)  REFERENCES sensor (id_sensor),
  CONSTRAINT fk_calibracao_tecnico FOREIGN KEY (id_tecnico) REFERENCES tecnico (id_tecnico)
);

CREATE TABLE leitura (
  id_sensor     SMALLINT UNSIGNED NOT NULL,
  data_hora     DATETIME NOT NULL,
  valor         DECIMAL(8,3) NOT NULL,
  id_calibracao INT UNSIGNED NOT NULL,
  CONSTRAINT pk_leitura PRIMARY KEY (id_sensor, data_hora),
  KEY idx_leitura_data (data_hora),
  CONSTRAINT fk_leitura_sensor FOREIGN KEY (id_sensor) REFERENCES sensor (id_sensor),
  CONSTRAINT fk_leitura_calibracao FOREIGN KEY (id_calibracao, id_sensor)
    REFERENCES calibracao (id_calibracao, id_sensor)
);

CREATE TABLE limiar (
  id_limiar    INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_grandeza  TINYINT UNSIGNED NOT NULL,
  id_estacao   SMALLINT UNSIGNED NULL,
  id_nivel     TINYINT UNSIGNED NOT NULL,
  valor_limite DECIMAL(8,3) NOT NULL,
  id_estacao_chave SMALLINT UNSIGNED GENERATED ALWAYS AS (IFNULL(id_estacao, 0)) STORED,
  CONSTRAINT pk_limiar PRIMARY KEY (id_limiar),
  CONSTRAINT uq_limiar_escopo UNIQUE (id_grandeza, id_estacao_chave, id_nivel),
  CONSTRAINT ck_limiar_valor CHECK (valor_limite > 0),
  CONSTRAINT fk_limiar_grandeza FOREIGN KEY (id_grandeza) REFERENCES grandeza (id_grandeza),
  CONSTRAINT fk_limiar_estacao  FOREIGN KEY (id_estacao)  REFERENCES estacao (id_estacao),
  CONSTRAINT fk_limiar_nivel    FOREIGN KEY (id_nivel)    REFERENCES nivel_alerta (id_nivel)
);

CREATE TABLE alerta (
  id_alerta         INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_sensor         SMALLINT UNSIGNED NOT NULL,
  data_hora         DATETIME NOT NULL,
  id_limiar         INT UNSIGNED NOT NULL,
  data_encerramento DATETIME NULL,
  observacao        VARCHAR(200) NULL,
  CONSTRAINT pk_alerta PRIMARY KEY (id_alerta),
  CONSTRAINT uq_alerta_leitura UNIQUE (id_sensor, data_hora),
  CONSTRAINT ck_alerta_encerramento CHECK (data_encerramento IS NULL OR data_encerramento > data_hora),
  CONSTRAINT fk_alerta_leitura FOREIGN KEY (id_sensor, data_hora)
    REFERENCES leitura (id_sensor, data_hora),
  CONSTRAINT fk_alerta_limiar FOREIGN KEY (id_limiar) REFERENCES limiar (id_limiar)
);

CREATE TABLE manutencao (
  id_manutencao INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_sensor     SMALLINT UNSIGNED NOT NULL,
  id_tecnico    SMALLINT UNSIGNED NOT NULL,
  tipo          CHAR(1) NOT NULL,
  data_inicio   DATETIME NOT NULL,
  data_fim      DATETIME NULL,
  custo         DECIMAL(10,2) NOT NULL DEFAULT 0,
  descricao     VARCHAR(200) NULL,
  CONSTRAINT pk_manutencao PRIMARY KEY (id_manutencao),
  CONSTRAINT uq_manutencao_tipo UNIQUE (id_manutencao, tipo),
  CONSTRAINT ck_manutencao_tipo CHECK (tipo IN ('P','C')),
  CONSTRAINT ck_manutencao_custo CHECK (custo >= 0),
  CONSTRAINT ck_manutencao_periodo CHECK (data_fim IS NULL OR data_fim >= data_inicio),
  CONSTRAINT fk_manutencao_sensor  FOREIGN KEY (id_sensor)  REFERENCES sensor (id_sensor),
  CONSTRAINT fk_manutencao_tecnico FOREIGN KEY (id_tecnico) REFERENCES tecnico (id_tecnico)
);

CREATE TABLE manutencao_preventiva (
  id_manutencao      INT UNSIGNED NOT NULL,
  tipo               CHAR(1) NOT NULL DEFAULT 'P',
  periodicidade_dias SMALLINT UNSIGNED NOT NULL,
  checklist          VARCHAR(200) NULL,
  CONSTRAINT pk_manut_prev PRIMARY KEY (id_manutencao),
  CONSTRAINT ck_manut_prev_tipo CHECK (tipo = 'P'),
  CONSTRAINT ck_manut_prev_period CHECK (periodicidade_dias > 0),
  CONSTRAINT fk_manut_prev FOREIGN KEY (id_manutencao, tipo)
    REFERENCES manutencao (id_manutencao, tipo)
);

CREATE TABLE manutencao_corretiva (
  id_manutencao INT UNSIGNED NOT NULL,
  tipo          CHAR(1) NOT NULL DEFAULT 'C',
  defeito       VARCHAR(100) NOT NULL,
  causa         VARCHAR(100) NULL,
  data_quebra   DATETIME NOT NULL,
  CONSTRAINT pk_manut_corr PRIMARY KEY (id_manutencao),
  CONSTRAINT ck_manut_corr_tipo CHECK (tipo = 'C'),
  CONSTRAINT fk_manut_corr FOREIGN KEY (id_manutencao, tipo)
    REFERENCES manutencao (id_manutencao, tipo)
);

CREATE TABLE resumo_diario (
  id_sensor     SMALLINT UNSIGNED NOT NULL,
  dia           DATE NOT NULL,
  qtd_leituras  SMALLINT UNSIGNED NOT NULL,
  soma_valores  DECIMAL(14,3) NOT NULL,
  valor_min     DECIMAL(8,3) NOT NULL,
  valor_max     DECIMAL(8,3) NOT NULL,
  CONSTRAINT pk_resumo_diario PRIMARY KEY (id_sensor, dia),
  CONSTRAINT fk_resumo_sensor FOREIGN KEY (id_sensor) REFERENCES sensor (id_sensor)
);

CREATE VIEW v_limiar_efetivo AS
SELECT e.id_estacao,
       g.id_grandeza,
       n.id_nivel,
       COALESCE(le.id_limiar,    lg.id_limiar)    AS id_limiar,
       COALESCE(le.valor_limite, lg.valor_limite) AS valor_limite,
       IF(le.id_limiar IS NULL, 'GERAL', 'ESTACAO') AS origem
FROM estacao e
CROSS JOIN grandeza g
CROSS JOIN nivel_alerta n
LEFT JOIN limiar le ON le.id_estacao = e.id_estacao
                   AND le.id_grandeza = g.id_grandeza
                   AND le.id_nivel = n.id_nivel
LEFT JOIN limiar lg ON lg.id_estacao IS NULL
                   AND lg.id_grandeza = g.id_grandeza
                   AND lg.id_nivel = n.id_nivel
WHERE COALESCE(le.id_limiar, lg.id_limiar) IS NOT NULL;

CREATE VIEW v_calibracao_atual AS
SELECT id_calibracao, id_sensor, id_tecnico, data_calibracao, data_validade
FROM (SELECT c.*,
             ROW_NUMBER() OVER (PARTITION BY id_sensor ORDER BY data_calibracao DESC) AS rn
      FROM calibracao c) x
WHERE rn = 1;

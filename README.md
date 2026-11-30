# Monitoramento ambiental com estações IoT

Pasta com tudo o que precisa rodar: o banco de dados (pasta banco) e a aplicação em C# (pasta app).

## O que precisa estar instalado
- MySQL 8.0 (Workbench ou linha de comando)
- Visual Studio com o .NET 10 SDK e a carga de trabalho de Windows Forms

## 1. Criar o banco
No MySQL Workbench, abra e execute os arquivos da pasta banco nesta ordem:

1. 01_ddl.sql
2. 02_carga_dimensoes.sql
3. 03_procedures.sql
4. 04_carga_leituras.sql (gera cerca de 4 milhões de leituras, leva uns 1 minuto)

Se preferir, execute o executar_scripts.bat e digite a senha do root.

Os outros arquivos da pasta banco são o 05_consultas.sql (consultas com os resultados), o 06_integridade.sql (comandos que devem falhar) e o 07_estimativa_3fn.sql (comparação de espaço entre a tabela normalizada e a desnormalizada).

## 2. Rodar a aplicação
1. Abra app\MonitoramentoAmbiental.csproj no Visual Studio.
2. No arquivo app\appsettings.json, troque a senha pelo valor do seu MySQL. Servidor, porta, banco e usuário também ficam ali.
3. Execute com F5. O menu principal abre os cadastros de todas as tabelas, as consultas e os relatórios em Excel.

## Antes de apresentar
Algumas consultas usam a hora atual (últimas 24 horas, sem leitura há mais de uma hora). Para os dados acompanharem o momento da apresentação, use o botão "Regerar leituras" do menu principal ou rode CALL sp_gerar_leituras(93);

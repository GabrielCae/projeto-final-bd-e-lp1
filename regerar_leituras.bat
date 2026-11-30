@echo off
chcp 65001 >nul
rem Se o mysql.exe estiver em outro lugar, troque o caminho abaixo
set MYSQL="D:\MySQL\MySQL Server 8.0\bin\mysql.exe"
set /p SENHA=Senha do root do MySQL: 
echo Gerando as leituras (pode levar de 1 a 5 minutos, nao feche esta janela)...
%MYSQL% -u root --password=%SENHA% --default-character-set=utf8mb4 monitoramento_ambiental -e "CALL sp_gerar_leituras(93); SELECT COUNT(*) AS leituras, MAX(data_hora) AS ultima_leitura FROM leitura;"
if errorlevel 1 (echo Deu erro. Confira a senha e se o servico MySQL80 esta ligado.) else (echo Leituras regeradas.)
pause

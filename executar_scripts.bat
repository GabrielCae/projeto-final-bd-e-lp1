@echo off
chcp 65001 >nul
rem Se o mysql.exe nao estiver no PATH, troque pela caminho completo, por exemplo "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
set MYSQL=mysql
set /p SENHA=Senha do usuario root do MySQL: 
cd /d "%~dp0banco"
for %%F in (01_ddl.sql 02_carga_dimensoes.sql 03_procedures.sql 04_carga_leituras.sql) do (
  echo Executando %%F ...
  %MYSQL% -u root --password=%SENHA% --default-character-set=utf8mb4 < %%F
  if errorlevel 1 (echo Erro em %%F & pause & exit /b 1)
)
echo Banco criado e carregado.
pause

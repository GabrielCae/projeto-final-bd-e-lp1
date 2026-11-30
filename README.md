# Monitoramento ambiental com estações IoT

Projeto final de Banco de Dados e Linguagem de Programação I (Tema 14).

Integrantes: Gabriel Caetano da Silva e Guilherme de Souza Campeon.

## Estrutura
- `banco/`: scripts SQL (criação, carga, procedures, consultas, integridade e medição da 3FN)
- `app/`: aplicação em C# (.NET 10, Windows Forms)
- `docs/`: relatório com os entregáveis E1 a E7 (`Relatorio_Projeto_Final.pdf`) e a imagem do modelo conceitual

Modelo conceitual no brModelo Web: https://app.brmodeloweb.com/publicview/6b0d63b862be41a0c12532ee

## O que precisa estar instalado
- MySQL 8.0 (Workbench ou linha de comando)
- .NET 10 SDK (ou Visual Studio com a carga de trabalho de Windows Forms)

## 1. Criar o banco
Execute, nesta ordem, os arquivos da pasta `banco`:

1. `01_ddl.sql`
2. `02_carga_dimensoes.sql`
3. `03_procedures.sql`
4. `04_carga_leituras.sql` (gera cerca de 4 milhões de leituras, leva uns 1 a 5 minutos)

Pela linha de comando, dentro da pasta `banco`, cada arquivo roda assim:

```
mysql -u root -p --default-character-set=utf8mb4 < 01_ddl.sql
```

Os outros arquivos da pasta são o `05_consultas.sql` (consultas com os resultados), o `06_integridade.sql` (comandos que devem falhar) e o `07_estimativa_3fn.sql` (comparação de espaço entre a tabela normalizada e a desnormalizada).

## 2. Rodar a aplicação
1. No arquivo `app/appsettings.json`, troque a senha pelo valor do seu MySQL. Servidor, porta, banco e usuário também ficam ali.
2. Dentro da pasta `app`, rode `dotnet run` ou abra `MonitoramentoAmbiental.csproj` no Visual Studio e execute com F5.
3. O menu principal abre o cadastro de todas as tabelas, as consultas e os relatórios em Excel.

## Antes de apresentar
Algumas consultas usam a hora atual (últimas 24 horas, sensores sem leitura há mais de uma hora). Para os dados acompanharem o momento da apresentação, use o botão "Regerar leituras" do menu principal ou rode `CALL sp_gerar_leituras(93);`.
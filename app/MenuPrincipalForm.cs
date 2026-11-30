using System.Data;
using MySqlConnector;

namespace MonitoramentoAmbiental;

public class MenuPrincipalForm : Form
{
    private readonly Label _status = new()
    {
        Dock = DockStyle.Bottom, Height = 28, TextAlign = ContentAlignment.MiddleLeft,
        Padding = new Padding(10, 0, 0, 0), BorderStyle = BorderStyle.FixedSingle
    };
    private readonly FlowLayoutPanel _raiz = new()
    {
        Dock = DockStyle.Fill, FlowDirection = FlowDirection.TopDown, WrapContents = false,
        AutoScroll = true, Padding = new Padding(12)
    };

    public MenuPrincipalForm()
    {
        Text = "Monitoramento Ambiental - Estações IoT | Menu principal";
        StartPosition = FormStartPosition.CenterScreen;
        ClientSize = new Size(830, 620);

        var titulo = new Label
        {
            Text = "Monitoramento ambiental com estações IoT",
            Font = new Font("Segoe UI", 15f, FontStyle.Bold), AutoSize = true, Margin = new Padding(4, 4, 4, 10)
        };
        _raiz.Controls.Add(titulo);

        _raiz.Controls.Add(Grupo("Cadastros (CRUD de todas as tabelas)",
            Catalogo.Tabelas.Select(t => Botao(t.Titulo, () => new CrudForm(t).Show(this)))));

        _raiz.Controls.Add(Grupo("Consultas e relatórios", new[]
        {
            Botao("Consultas SQL (Q1-Q10)", () => new ConsultasForm().Show(this)),
            Botao("Exportar TODAS as consultas (Excel)", async () => await ExportarConsultasAsync()),
            Botao("Exportar TODAS as tabelas (Excel)", async () => await ExportarTabelasAsync()),
        }));

        _raiz.Controls.Add(Grupo("Banco de dados", new[]
        {
            Botao("Testar conexão", TestarConexao),
            Botao("Regerar leituras (CALL sp_gerar_leituras)", async () => await RegerarLeiturasAsync()),
            Botao("Atualizar resumo diário", async () => await AtualizarResumoAsync()),
            Botao("Sair", Close),
        }));

        Controls.Add(_raiz);
        Controls.Add(_status);
        Load += (_, _) => TestarConexao();
    }

    private static Button Botao(string texto, Action acao)
    {
        var b = new Button { Text = texto, Width = 245, Height = 34, Margin = new Padding(4) };
        b.Click += (_, _) => acao();
        return b;
    }

    private static GroupBox Grupo(string titulo, IEnumerable<Button> botoes)
    {
        var lista = botoes.ToList();
        var flow = new FlowLayoutPanel { Dock = DockStyle.Fill, Padding = new Padding(6) };
        flow.Controls.AddRange(lista.Cast<Control>().ToArray());
        var linhas = (int)Math.Ceiling(lista.Count / 3.0);
        return new GroupBox
        {
            Text = titulo, Width = 790, Height = linhas * 42 + 34, Margin = new Padding(4, 4, 4, 8),
            Controls = { flow }
        };
    }

    private void TestarConexao()
    {
        try
        {
            using var conn = Db.Open();
            using var cmd = new MySqlCommand("SELECT COUNT(*) FROM leitura", conn);
            var n = Convert.ToInt64(cmd.ExecuteScalar());
            _status.Text = $"Conectado a {conn.Database} em {conn.DataSource} - {n:N0} leituras no banco.";
        }
        catch (Exception ex)
        {
            _status.Text = "Sem conexão com o MySQL.";
            MessageBox.Show("Não foi possível conectar.\nConfira o appsettings.json (senha do MySQL) e se o " +
                            "banco foi criado pelos scripts 01 a 04.\n\n" + ex.Message,
                            "Conexão", MessageBoxButtons.OK, MessageBoxIcon.Warning);
        }
    }

    private async Task ExecutarLongaAsync(string rotulo, string comando)
    {
        Enabled = false;
        UseWaitCursor = true;
        _status.Text = rotulo + " (pode levar alguns minutos)...";
        try
        {
            await Task.Run(() =>
            {
                using var conn = Db.Open();
                using var cmd = new MySqlCommand(comando, conn) { CommandTimeout = 0 };
                cmd.ExecuteNonQuery();
            });
            _status.Text = rotulo + ": concluído.";
        }
        catch (Exception ex)
        {
            _status.Text = rotulo + ": falhou.";
            MessageBox.Show(ex.Message, rotulo, MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
        finally
        {
            UseWaitCursor = false;
            Enabled = true;
        }
        TestarConexao();
    }

    private async Task RegerarLeiturasAsync()
    {
        var r = MessageBox.Show(
            "Isto APAGA as leituras e os alertas atuais e gera tudo de novo (93 dias, 1 leitura por minuto " +
            "por sensor, ~4 milhões de linhas), relativo à data/hora de agora.\n\nContinuar?",
            "Regerar leituras", MessageBoxButtons.YesNo, MessageBoxIcon.Question);
        if (r != DialogResult.Yes) return;
        await ExecutarLongaAsync("Geração das leituras", "CALL sp_gerar_leituras(93)");
    }

    private async Task AtualizarResumoAsync() =>
        await ExecutarLongaAsync("Atualização do resumo diário", "CALL sp_atualizar_resumo_diario()");

    private async Task ExportarConsultasAsync()
    {
        var caminho = ExcelExport.EscolherArquivo("consultas");
        if (caminho == null) return;

        Enabled = false;
        UseWaitCursor = true;
        _status.Text = "Executando as consultas e montando o Excel...";
        try
        {
            await Task.Run(() =>
            {
                var abas = Consultas.Lista
                    .Select(c => (c.AbaExcel, Db.Query(c.Sql, c.UsaMesIni)))
                    .ToArray();
                ExcelExport.Salvar(caminho, abas);
            });
            _status.Text = "Relatório de consultas salvo em " + caminho;
        }
        catch (Exception ex)
        {
            _status.Text = "Falha ao exportar.";
            MessageBox.Show(ex.Message, "Exportar consultas", MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
        finally
        {
            UseWaitCursor = false;
            Enabled = true;
        }
    }

    private async Task ExportarTabelasAsync()
    {
        var caminho = ExcelExport.EscolherArquivo("tabelas");
        if (caminho == null) return;

        Enabled = false;
        UseWaitCursor = true;
        _status.Text = "Lendo as tabelas e montando o Excel...";
        try
        {
            await Task.Run(() =>
            {
                var abas = Catalogo.Tabelas.Select(t =>
                {
                    var sql = $"SELECT * FROM `{t.Tabela}`" +
                              (t.OrdemPor != null ? " ORDER BY " + t.OrdemPor : "") +
                              (t.Limitavel ? " LIMIT 50000" : "");
                    return (t.Tabela, Db.Query(sql));
                }).ToArray();
                ExcelExport.Salvar(caminho, abas);
            });
            _status.Text = "Relatório de tabelas salvo em " + caminho + " (leitura: 50.000 mais recentes).";
        }
        catch (Exception ex)
        {
            _status.Text = "Falha ao exportar.";
            MessageBox.Show(ex.Message, "Exportar tabelas", MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
        finally
        {
            UseWaitCursor = false;
            Enabled = true;
        }
    }
}

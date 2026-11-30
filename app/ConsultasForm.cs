using System.Data;
using System.Diagnostics;

namespace MonitoramentoAmbiental;

public class ConsultasForm : Form
{
    private readonly ComboBox _combo = new()
    {
        DropDownStyle = ComboBoxStyle.DropDownList, Width = 760
    };
    private readonly TextBox _sql = new()
    {
        Dock = DockStyle.Top, Height = 190, Multiline = true, ReadOnly = true,
        ScrollBars = ScrollBars.Vertical, Font = new Font("Consolas", 9.5f), BackColor = Color.White
    };
    private readonly DataGridView _grid = new()
    {
        Dock = DockStyle.Fill, ReadOnly = true, AllowUserToAddRows = false,
        AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells
    };
    private readonly Label _info = new()
    {
        Dock = DockStyle.Bottom, Height = 26, TextAlign = ContentAlignment.MiddleLeft,
        Padding = new Padding(8, 0, 0, 0)
    };
    private readonly Button _executar = new() { Text = "Executar", AutoSize = true };
    private readonly Button _exportar = new() { Text = "Exportar Excel", AutoSize = true, Enabled = false };

    private DataTable? _ultimo;

    public ConsultasForm()
    {
        Text = "Consultas SQL - Monitoramento Ambiental";
        StartPosition = FormStartPosition.CenterParent;
        ClientSize = new Size(1100, 640);

        foreach (var c in Consultas.Lista) _combo.Items.Add(c);
        _combo.SelectedIndexChanged += (_, _) => MostrarSql();

        var topo = new FlowLayoutPanel { Dock = DockStyle.Top, Height = 42, Padding = new Padding(6) };
        topo.Controls.Add(_combo);
        topo.Controls.Add(_executar);
        topo.Controls.Add(_exportar);

        Controls.Add(_grid);
        Controls.Add(_info);
        Controls.Add(_sql);
        Controls.Add(topo);

        _executar.Click += async (_, _) => await ExecutarAsync();
        _exportar.Click += (_, _) => Exportar();

        Load += (_, _) => { if (_combo.Items.Count > 0) _combo.SelectedIndex = 0; };
    }

    private ConsultaSql? Atual => _combo.SelectedItem as ConsultaSql;

    private void MostrarSql()
    {
        _sql.Text = Atual?.Sql.Replace("\n", Environment.NewLine) ?? "";
        _info.Text = "Clique em Executar.";
    }

    private async Task ExecutarAsync()
    {
        var consulta = Atual;
        if (consulta == null) return;

        _executar.Enabled = false;
        _exportar.Enabled = false;
        UseWaitCursor = true;
        _info.Text = "Executando...";
        try
        {
            var cronometro = Stopwatch.StartNew();
            var tabela = await Task.Run(() => Db.Query(consulta.Sql, consulta.UsaMesIni));
            cronometro.Stop();

            _ultimo = tabela;
            _grid.DataSource = tabela;
            _info.Text = $"{tabela.Rows.Count} linha(s) em {cronometro.Elapsed.TotalSeconds:F2} s";
            _exportar.Enabled = true;
        }
        catch (Exception ex)
        {
            _info.Text = "Erro ao executar.";
            MessageBox.Show(ex.Message, "Erro na consulta", MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
        finally
        {
            UseWaitCursor = false;
            _executar.Enabled = true;
        }
    }

    private void Exportar()
    {
        if (_ultimo == null || Atual == null) return;
        try
        {
            var caminho = ExcelExport.EscolherArquivo(Atual.Codigo);
            if (caminho == null) return;
            ExcelExport.Salvar(caminho, (Atual.AbaExcel, _ultimo));
            _info.Text = "Relatório salvo em " + caminho;
        }
        catch (Exception ex)
        {
            MessageBox.Show(ex.Message, "Erro ao exportar", MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
    }
}

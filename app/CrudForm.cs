using System.Data;
using MySqlConnector;

namespace MonitoramentoAmbiental;

public class CrudForm : Form
{
    private sealed record ColMeta(string Nome, bool EhPk, bool EhAuto, bool EhGerada);

    private readonly TabelaInfo _info;
    private readonly DataGridView _grid = new()
    {
        Dock = DockStyle.Fill,
        AllowUserToAddRows = true,
        AllowUserToDeleteRows = true,
        AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.AllCells,
        SelectionMode = DataGridViewSelectionMode.FullRowSelect
    };
    private readonly Label _status = new()
    {
        Dock = DockStyle.Bottom, Height = 26, TextAlign = ContentAlignment.MiddleLeft,
        Padding = new Padding(8, 0, 0, 0)
    };
    private readonly NumericUpDown _limite = new()
    {
        Minimum = 10, Maximum = 100000, Value = 500, Increment = 100, Width = 80
    };

    private DataTable _dt = new();
    private List<ColMeta> _meta = new();

    public CrudForm(TabelaInfo info)
    {
        _info = info;
        Text = $"CRUD - {info.Titulo}  [{info.Tabela}]";
        StartPosition = FormStartPosition.CenterParent;
        ClientSize = new Size(1000, 560);

        var painel = new FlowLayoutPanel { Dock = DockStyle.Top, Height = 42, Padding = new Padding(6) };
        painel.Controls.Add(Botao("Recarregar / descartar", (_, _) => Carregar()));
        painel.Controls.Add(Botao("Salvar alterações", (_, _) => Salvar()));
        painel.Controls.Add(Botao("Exportar Excel", (_, _) => Exportar()));
        if (info.Limitavel)
        {
            painel.Controls.Add(new Label { Text = "Linhas:", AutoSize = true, Margin = new Padding(12, 8, 0, 0) });
            painel.Controls.Add(_limite);
        }

        Controls.Add(_grid);
        Controls.Add(_status);
        Controls.Add(painel);

        _grid.DataError += (_, e) =>
        {
            MessageBox.Show($"Valor inválido na coluna '{_grid.Columns[e.ColumnIndex].HeaderText}'.\n{e.Exception?.Message}",
                "Dado inválido", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            e.ThrowException = false;
        };

        Load += (_, _) => Carregar();
    }

    private static Button Botao(string texto, EventHandler acao)
    {
        var b = new Button { Text = texto, AutoSize = true, Margin = new Padding(3) };
        b.Click += acao;
        return b;
    }

    private void Carregar()
    {
        try
        {
            using var conn = Db.Open();
            _meta = LerMetadados(conn);

            var sql = $"SELECT * FROM `{_info.Tabela}`";
            if (_info.OrdemPor != null) sql += " ORDER BY " + _info.OrdemPor;
            if (_info.Limitavel) sql += $" LIMIT {(int)_limite.Value}";

            _dt = new DataTable(_info.Tabela);
            using var adapter = new MySqlDataAdapter(sql, conn);
            adapter.Fill(_dt);

            _grid.DataSource = _dt;
            foreach (DataGridViewColumn col in _grid.Columns)
            {
                var m = _meta.FirstOrDefault(x => x.Nome == col.Name);
                if (m != null && (m.EhAuto || m.EhGerada))
                {
                    col.ReadOnly = true;
                    col.DefaultCellStyle.BackColor = SystemColors.ControlLight;
                }
            }

            _status.Text = $"{_dt.Rows.Count} linha(s) carregada(s). Edite direto na grade; " +
                           "Delete remove a linha selecionada; nada é gravado até clicar em \"Salvar alterações\".";
        }
        catch (Exception ex)
        {
            MessageBox.Show(ex.Message, "Erro ao carregar", MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
    }

    private List<ColMeta> LerMetadados(MySqlConnection conn)
    {
        var lista = new List<ColMeta>();
        using var cmd = new MySqlCommand(
            "SELECT COLUMN_NAME, COLUMN_KEY, EXTRA FROM information_schema.COLUMNS " +
            "WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = @t ORDER BY ORDINAL_POSITION", conn);
        cmd.Parameters.AddWithValue("@t", _info.Tabela);
        using var rd = cmd.ExecuteReader();
        while (rd.Read())
        {
            var extra = rd.GetString(2);
            lista.Add(new ColMeta(
                rd.GetString(0),
                rd.GetString(1) == "PRI",
                extra.Contains("auto_increment", StringComparison.OrdinalIgnoreCase),
                extra.Contains("STORED GENERATED", StringComparison.OrdinalIgnoreCase)
                    || extra.Contains("VIRTUAL GENERATED", StringComparison.OrdinalIgnoreCase)));
        }
        return lista;
    }

    private static bool EhNulo(object v) =>
        v == DBNull.Value || (v is string s && string.IsNullOrWhiteSpace(s));

    private static object ParaBanco(object v) => EhNulo(v) ? DBNull.Value : v;

    private void Salvar()
    {
        _grid.EndEdit();
        _grid.BindingContext?[_dt].EndCurrentEdit();

        var linhas = _dt.Rows.Cast<DataRow>()
            .Where(r => r.RowState is DataRowState.Added or DataRowState.Modified or DataRowState.Deleted)
            .ToList();
        if (linhas.Count == 0)
        {
            _status.Text = "Nenhuma alteração para salvar.";
            return;
        }

        var pks = _meta.Where(m => m.EhPk).ToList();
        if (pks.Count == 0)
        {
            MessageBox.Show("Tabela sem chave primária: não é possível salvar por aqui.");
            return;
        }

        using var conn = Db.Open();
        using var tx = conn.BeginTransaction();
        try
        {
            foreach (var r in linhas)
            {
                switch (r.RowState)
                {
                    case DataRowState.Added: Inserir(conn, tx, r); break;
                    case DataRowState.Modified: Atualizar(conn, tx, r, pks); break;
                    case DataRowState.Deleted: Excluir(conn, tx, r, pks); break;
                }
            }
            tx.Commit();
            _dt.AcceptChanges();
            _status.Text = $"{linhas.Count} alteração(ões) gravada(s) com sucesso.";
        }
        catch (Exception ex)
        {
            tx.Rollback();
            MessageBox.Show("O MySQL recusou a gravação e NADA foi alterado:\n\n" + ex.Message,
                "Violação de integridade", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            _status.Text = "Gravação desfeita (rollback). Corrija os dados ou clique em Recarregar.";
        }
    }

    private void Inserir(MySqlConnection conn, MySqlTransaction tx, DataRow r)
    {
        var cols = _meta.Where(m => !m.EhGerada && !(m.EhAuto && EhNulo(r[m.Nome]))).ToList();
        var sql = $"INSERT INTO `{_info.Tabela}` ({string.Join(", ", cols.Select(c => $"`{c.Nome}`"))}) " +
                  $"VALUES ({string.Join(", ", cols.Select((_, i) => $"@p{i}"))})";
        using var cmd = new MySqlCommand(sql, conn, tx);
        for (var i = 0; i < cols.Count; i++)
            cmd.Parameters.AddWithValue($"@p{i}", ParaBanco(r[cols[i].Nome]));
        cmd.ExecuteNonQuery();

        var auto = _meta.FirstOrDefault(m => m.EhAuto);
        if (auto != null && EhNulo(r[auto.Nome]))
            r[auto.Nome] = Convert.ChangeType(cmd.LastInsertedId, _dt.Columns[auto.Nome]!.DataType);
    }

    private void Atualizar(MySqlConnection conn, MySqlTransaction tx, DataRow r, List<ColMeta> pks)
    {
        var sets = _meta.Where(m => !m.EhGerada && !m.EhAuto).ToList();
        var sql = $"UPDATE `{_info.Tabela}` SET " +
                  string.Join(", ", sets.Select((c, i) => $"`{c.Nome}` = @s{i}")) +
                  " WHERE " + string.Join(" AND ", pks.Select((c, i) => $"`{c.Nome}` = @k{i}"));
        using var cmd = new MySqlCommand(sql, conn, tx);
        for (var i = 0; i < sets.Count; i++)
            cmd.Parameters.AddWithValue($"@s{i}", ParaBanco(r[sets[i].Nome]));
        for (var i = 0; i < pks.Count; i++)
            cmd.Parameters.AddWithValue($"@k{i}", r[pks[i].Nome, DataRowVersion.Original]);
        cmd.ExecuteNonQuery();
    }

    private void Excluir(MySqlConnection conn, MySqlTransaction tx, DataRow r, List<ColMeta> pks)
    {
        var sql = $"DELETE FROM `{_info.Tabela}` WHERE " +
                  string.Join(" AND ", pks.Select((c, i) => $"`{c.Nome}` = @k{i}"));
        using var cmd = new MySqlCommand(sql, conn, tx);
        for (var i = 0; i < pks.Count; i++)
            cmd.Parameters.AddWithValue($"@k{i}", r[pks[i].Nome, DataRowVersion.Original]);
        cmd.ExecuteNonQuery();
    }

    private void Exportar()
    {
        try
        {
            var caminho = ExcelExport.EscolherArquivo(_info.Tabela);
            if (caminho == null) return;
            ExcelExport.Salvar(caminho, (_info.Titulo, _dt));
            _status.Text = "Relatório salvo em " + caminho;
        }
        catch (Exception ex)
        {
            MessageBox.Show(ex.Message, "Erro ao exportar", MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
    }
}

using System.Data;
using ClosedXML.Excel;

namespace MonitoramentoAmbiental;

public static class ExcelExport
{
    public static void Salvar(string caminho, params (string Aba, DataTable Dados)[] abas)
    {
        using var wb = new XLWorkbook();
        foreach (var (aba, dados) in abas)
        {
            var ws = wb.Worksheets.Add(Normalizar(dados), NomeAba(aba));
            ws.Columns().AdjustToContents();
        }
        wb.SaveAs(caminho);
    }

    public static string? EscolherArquivo(string nomeSugerido)
    {
        using var dlg = new SaveFileDialog
        {
            Filter = "Planilha Excel (*.xlsx)|*.xlsx",
            FileName = $"{nomeSugerido}_{DateTime.Now:yyyyMMdd_HHmm}.xlsx"
        };
        return dlg.ShowDialog() == DialogResult.OK ? dlg.FileName : null;
    }

    private static string NomeAba(string nome)
    {
        var invalidos = new[] { '\\', '/', '?', '*', '[', ']', ':' };
        var limpo = new string(nome.Where(ch => !invalidos.Contains(ch)).ToArray());
        return limpo.Length > 31 ? limpo[..31] : limpo;
    }

    private static DataTable Normalizar(DataTable origem)
    {
        var copia = new DataTable(origem.TableName);
        foreach (DataColumn c in origem.Columns)
        {
            var t = c.DataType;
            if (t == typeof(byte) || t == typeof(sbyte) || t == typeof(short) || t == typeof(ushort)
                || t == typeof(uint) || t == typeof(ulong))
                t = typeof(long);
            else if (!(t == typeof(string) || t == typeof(DateTime) || t == typeof(decimal)
                       || t == typeof(double) || t == typeof(int) || t == typeof(long) || t == typeof(bool)))
                t = typeof(string);
            copia.Columns.Add(c.ColumnName, t);
        }

        foreach (DataRow linha in origem.Rows)
        {
            var nova = copia.NewRow();
            foreach (DataColumn c in origem.Columns)
            {
                var valor = linha[c];
                nova[c.ColumnName] = valor == DBNull.Value
                    ? DBNull.Value
                    : Convert.ChangeType(valor, copia.Columns[c.ColumnName]!.DataType);
            }
            copia.Rows.Add(nova);
        }
        return copia;
    }
}

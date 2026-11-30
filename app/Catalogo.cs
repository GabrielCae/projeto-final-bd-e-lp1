namespace MonitoramentoAmbiental;

public sealed record TabelaInfo(string Titulo, string Tabela, string? OrdemPor = null, bool Limitavel = false);

public static class Catalogo
{
    public static readonly IReadOnlyList<TabelaInfo> Tabelas = new[]
    {
        new TabelaInfo("Unidades de medida", "unidade_medida"),
        new TabelaInfo("Grandezas", "grandeza"),
        new TabelaInfo("Níveis de alerta", "nivel_alerta"),
        new TabelaInfo("Estações", "estacao"),
        new TabelaInfo("Técnicos", "tecnico"),
        new TabelaInfo("Telefones dos técnicos", "tecnico_telefone"),
        new TabelaInfo("Sensores", "sensor"),
        new TabelaInfo("Calibrações", "calibracao"),
        new TabelaInfo("Leituras (mais recentes)", "leitura", "data_hora DESC", true),
        new TabelaInfo("Limiares", "limiar"),
        new TabelaInfo("Alertas", "alerta", "data_hora DESC"),
        new TabelaInfo("Manutenções", "manutencao"),
        new TabelaInfo("Manutenções preventivas", "manutencao_preventiva"),
        new TabelaInfo("Manutenções corretivas", "manutencao_corretiva"),
        new TabelaInfo("Resumo diário", "resumo_diario", "dia DESC"),
    };
}

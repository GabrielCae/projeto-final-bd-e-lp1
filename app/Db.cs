using System.Data;
using System.Text.Json;
using MySqlConnector;

namespace MonitoramentoAmbiental;

public sealed class DbSettings
{
    public string Server { get; set; } = "localhost";
    public int Port { get; set; } = 3306;
    public string Database { get; set; } = "monitoramento_ambiental";
    public string User { get; set; } = "root";
    public string Password { get; set; } = "";
}

public static class Db
{
    private static string? _connectionString;

    public static string ConnectionString => _connectionString ??= Build();

    private static string Build()
    {
        var settings = new DbSettings();
        var path = Path.Combine(AppContext.BaseDirectory, "appsettings.json");
        if (File.Exists(path))
        {
            var opts = new JsonSerializerOptions { PropertyNameCaseInsensitive = true };
            settings = JsonSerializer.Deserialize<DbSettings>(File.ReadAllText(path), opts) ?? settings;
        }

        var b = new MySqlConnectionStringBuilder
        {
            Server = settings.Server,
            Port = (uint)settings.Port,
            Database = settings.Database,
            UserID = settings.User,
            Password = settings.Password,
            CharacterSet = "utf8mb4",
            AllowUserVariables = true,
            AllowPublicKeyRetrieval = true,
            DefaultCommandTimeout = 120
        };
        return b.ConnectionString;
    }

    public static MySqlConnection Open()
    {
        var conn = new MySqlConnection(ConnectionString);
        conn.Open();
        return conn;
    }

    public static DataTable Query(string sql, bool definirMesIni = false)
    {
        using var conn = Open();
        if (definirMesIni)
        {
            using var set = new MySqlCommand(
                "SET @mes_ini = DATE_FORMAT(CURDATE() - INTERVAL 1 MONTH, '%Y-%m-01')", conn);
            set.ExecuteNonQuery();
        }
        using var cmd = new MySqlCommand(sql, conn);
        using var adapter = new MySqlDataAdapter(cmd);
        var dt = new DataTable();
        adapter.Fill(dt);
        return dt;
    }
}

using System.Data.Common;
using MySqlConnector;

namespace Acquario.Web.Data;

public class MySqlConnectionFactory : IDbConnectionFactory
{
    private readonly string _connectionString;

    public MySqlConnectionFactory(string connectionString)
    {
        _connectionString = connectionString;
    }

    public DbConnection CreateConnection() => new MySqlConnection(_connectionString);
}

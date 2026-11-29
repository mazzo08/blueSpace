using System.Data.Common;

namespace Acquario.Web.Data;

public interface IDbConnectionFactory
{
    /// <summary>Crea una nuova connessione (non ancora aperta: Dapper la apre da solo).</summary>
    DbConnection CreateConnection();
}

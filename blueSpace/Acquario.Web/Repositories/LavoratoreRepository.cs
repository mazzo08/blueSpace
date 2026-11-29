using Acquario.Web.Data;
using Acquario.Web.Models;
using Dapper;

namespace Acquario.Web.Repositories;

public class LavoratoreRepository : ILavoratoreRepository
{
    private readonly IDbConnectionFactory _factory;

    public LavoratoreRepository(IDbConnectionFactory factory)
    {
        _factory = factory;
    }

    public async Task<IEnumerable<Lavoratore>> GetAllAsync()
    {
        const string sql = @"SELECT id_lavoratore, nome_lavoratore, cognome_lavoratore
                             FROM lavoratore
                             ORDER BY cognome_lavoratore, nome_lavoratore";

        using var conn = _factory.CreateConnection();
        return await conn.QueryAsync<Lavoratore>(sql);
    }

    public async Task<Lavoratore?> GetByIdAsync(int id)
    {
        const string sql = @"SELECT id_lavoratore, nome_lavoratore, cognome_lavoratore
                             FROM lavoratore
                             WHERE id_lavoratore = @id";

        using var conn = _factory.CreateConnection();
        return await conn.QuerySingleOrDefaultAsync<Lavoratore>(sql, new { id });
    }

    public async Task<int> AddAsync(Lavoratore lavoratore)
    {
        const string sql = @"INSERT INTO lavoratore (nome_lavoratore, cognome_lavoratore)
                             VALUES (@NomeLavoratore, @CognomeLavoratore);
                             SELECT LAST_INSERT_ID();";

        using var conn = _factory.CreateConnection();
        return await conn.ExecuteScalarAsync<int>(sql, lavoratore);
    }
}

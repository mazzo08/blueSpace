using Acquario.Web.Data;
using Acquario.Web.Models;
using Dapper;

namespace Acquario.Web.Repositories;

public class VascaRepository : IVascaRepository
{
    private readonly IDbConnectionFactory _factory;

    public VascaRepository(IDbConnectionFactory factory)
    {
        _factory = factory;
    }

    public async Task<IEnumerable<Vasca>> GetAllAsync()
    {
        const string sql = @"SELECT id_vasca, nome_vasca, sala, litri, salinita
                             FROM vasca
                             ORDER BY sala, nome_vasca";

        using var conn = _factory.CreateConnection();
        return await conn.QueryAsync<Vasca>(sql);
    }

    public async Task<Vasca?> GetByIdAsync(int id)
    {
        const string sql = @"SELECT id_vasca, nome_vasca, sala, litri, salinita
                             FROM vasca
                             WHERE id_vasca = @id";

        using var conn = _factory.CreateConnection();
        return await conn.QuerySingleOrDefaultAsync<Vasca>(sql, new { id });
    }

    public async Task<int> AddAsync(Vasca vasca)
    {
        const string sql = @"INSERT INTO vasca (nome_vasca, sala, litri, salinita)
                             VALUES (@NomeVasca, @Sala, @Litri, @Salinita);
                             SELECT LAST_INSERT_ID();";

        var parametri = new
        {
            vasca.NomeVasca,
            vasca.Sala,
            vasca.Litri,
            vasca.Salinita
        };

        using var conn = _factory.CreateConnection();
        return await conn.ExecuteScalarAsync<int>(sql, parametri);
    }
}

using Acquario.Web.Data;
using Acquario.Web.Models;
using Dapper;

namespace Acquario.Web.Repositories;

public class SpecieRepository : ISpecieRepository
{
    private readonly IDbConnectionFactory _factory;

    public SpecieRepository(IDbConnectionFactory factory)
    {
        _factory = factory;
    }

    public async Task<IEnumerable<Specie>> GetAllAsync()
    {
        const string sql = @"SELECT id_specie, nome_specie, descrizione
                             FROM specie
                             ORDER BY nome_specie";

        using var conn = _factory.CreateConnection();
        return await conn.QueryAsync<Specie>(sql);
    }

    public async Task<Specie?> GetByIdAsync(int id)
    {
        const string sql = @"SELECT id_specie, nome_specie, descrizione
                             FROM specie
                             WHERE id_specie = @id";

        using var conn = _factory.CreateConnection();
        return await conn.QuerySingleOrDefaultAsync<Specie>(sql, new { id });
    }

    public async Task<int> AddAsync(Specie specie)
    {
        const string sql = @"INSERT INTO specie (nome_specie, descrizione)
                             VALUES (@NomeSpecie, @Descrizione);
                             SELECT LAST_INSERT_ID();";

        using var conn = _factory.CreateConnection();
        return await conn.ExecuteScalarAsync<int>(sql, specie);
    }
}

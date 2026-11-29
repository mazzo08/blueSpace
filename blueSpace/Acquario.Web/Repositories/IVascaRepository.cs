using Acquario.Web.Models;

namespace Acquario.Web.Repositories;

public interface IVascaRepository
{
    Task<IEnumerable<Vasca>> GetAllAsync();
    Task<Vasca?> GetByIdAsync(int id);

    /// <summary>Inserisce la vasca e restituisce l'id generato.</summary>
    Task<int> AddAsync(Vasca vasca);
}

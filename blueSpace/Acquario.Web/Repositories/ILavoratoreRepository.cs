using Acquario.Web.Models;

namespace Acquario.Web.Repositories;

public interface ILavoratoreRepository
{
    Task<IEnumerable<Lavoratore>> GetAllAsync();
    Task<Lavoratore?> GetByIdAsync(int id);

    /// <summary>Inserisce il lavoratore e restituisce l'id generato.</summary>
    Task<int> AddAsync(Lavoratore lavoratore);
}

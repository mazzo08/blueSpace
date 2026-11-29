using Acquario.Web.Models;

namespace Acquario.Web.Repositories;

public interface ISpecieRepository
{
    Task<IEnumerable<Specie>> GetAllAsync();
    Task<Specie?> GetByIdAsync(int id);

    /// <summary>Inserisce la specie e restituisce l'id generato.</summary>
    Task<int> AddAsync(Specie specie);
}

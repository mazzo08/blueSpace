using Acquario.Web.Repositories;
using Microsoft.AspNetCore.Mvc.RazorPages;
using SpecieModel = Acquario.Web.Models.Specie;

namespace Acquario.Web.Pages.Specie;

public class IndexModel : PageModel
{
    private readonly ISpecieRepository _repo;

    public IndexModel(ISpecieRepository repo)
    {
        _repo = repo;
    }

    public IEnumerable<SpecieModel> Elenco { get; private set; } = Enumerable.Empty<SpecieModel>();

    public async Task OnGetAsync()
    {
        Elenco = await _repo.GetAllAsync();
    }
}

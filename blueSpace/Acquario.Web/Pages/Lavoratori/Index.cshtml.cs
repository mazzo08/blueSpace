using Acquario.Web.Models;
using Acquario.Web.Repositories;
using Microsoft.AspNetCore.Mvc.RazorPages;

namespace Acquario.Web.Pages.Lavoratori;

public class IndexModel : PageModel
{
    private readonly ILavoratoreRepository _repo;

    public IndexModel(ILavoratoreRepository repo)
    {
        _repo = repo;
    }

    public IEnumerable<Lavoratore> Elenco { get; private set; } = Enumerable.Empty<Lavoratore>();

    public async Task OnGetAsync()
    {
        Elenco = await _repo.GetAllAsync();
    }
}

using Acquario.Web.Models;
using Acquario.Web.Repositories;
using Microsoft.AspNetCore.Mvc.RazorPages;

namespace Acquario.Web.Pages.Vasche;

public class IndexModel : PageModel
{
    private readonly IVascaRepository _repo;

    public IndexModel(IVascaRepository repo)
    {
        _repo = repo;
    }

    public IEnumerable<Vasca> Elenco { get; private set; } = Enumerable.Empty<Vasca>();

    public async Task OnGetAsync()
    {
        Elenco = await _repo.GetAllAsync();
    }
}

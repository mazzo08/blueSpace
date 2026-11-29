using Acquario.Web.Models;
using Acquario.Web.Repositories;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;

namespace Acquario.Web.Pages.Vasche;

public class CreateModel : PageModel
{
    private readonly IVascaRepository _repo;

    public CreateModel(IVascaRepository repo)
    {
        _repo = repo;
    }

    [BindProperty]
    public Vasca Vasca { get; set; } = new();

    public void OnGet()
    {
    }

    public async Task<IActionResult> OnPostAsync()
    {
        // Include anche la regola dolce = salinità 0 / salata = salinità > 0 (vedi Vasca.Validate).
        if (!ModelState.IsValid)
            return Page();

        await _repo.AddAsync(Vasca);

        TempData["Messaggio"] = $"Vasca «{Vasca.NomeVasca}» aggiunta.";
        return RedirectToPage("Index");
    }
}

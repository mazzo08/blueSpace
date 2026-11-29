using Acquario.Web.Models;
using Acquario.Web.Repositories;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;

namespace Acquario.Web.Pages.Lavoratori;

public class CreateModel : PageModel
{
    private readonly ILavoratoreRepository _repo;

    public CreateModel(ILavoratoreRepository repo)
    {
        _repo = repo;
    }

    [BindProperty]
    public Lavoratore Lavoratore { get; set; } = new();

    public void OnGet()
    {
    }

    public async Task<IActionResult> OnPostAsync()
    {
        if (!ModelState.IsValid)
            return Page();

        await _repo.AddAsync(Lavoratore);

        TempData["Messaggio"] = $"Lavoratore {Lavoratore.NomeLavoratore} {Lavoratore.CognomeLavoratore} aggiunto.";
        return RedirectToPage("Index");
    }
}

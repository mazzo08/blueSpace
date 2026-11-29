using Acquario.Web.Repositories;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using SpecieModel = Acquario.Web.Models.Specie;

namespace Acquario.Web.Pages.Specie;

public class CreateModel : PageModel
{
    private readonly ISpecieRepository _repo;

    public CreateModel(ISpecieRepository repo)
    {
        _repo = repo;
    }

    [BindProperty]
    public SpecieModel Specie { get; set; } = new();

    public void OnGet()
    {
    }

    public async Task<IActionResult> OnPostAsync()
    {
        if (!ModelState.IsValid)
            return Page();

        await _repo.AddAsync(Specie);

        TempData["Messaggio"] = $"Specie «{Specie.NomeSpecie}» aggiunta.";
        return RedirectToPage("Index");
    }
}

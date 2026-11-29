using System.ComponentModel.DataAnnotations;

namespace Acquario.Web.Models;

public class Specie
{
    public int IdSpecie { get; set; }

    [Required(ErrorMessage = "Il nome della specie è obbligatorio.")]
    [StringLength(60, ErrorMessage = "Massimo 60 caratteri.")]
    [Display(Name = "Nome specie")]
    public string NomeSpecie { get; set; } = string.Empty;

    [StringLength(255, ErrorMessage = "Massimo 255 caratteri.")]
    [Display(Name = "Descrizione")]
    public string? Descrizione { get; set; }
}

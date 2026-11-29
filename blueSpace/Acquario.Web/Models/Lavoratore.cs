using System.ComponentModel.DataAnnotations;

namespace Acquario.Web.Models;

public class Lavoratore
{
    public int IdLavoratore { get; set; }

    [Required(ErrorMessage = "Il nome è obbligatorio.")]
    [StringLength(50, ErrorMessage = "Massimo 50 caratteri.")]
    [Display(Name = "Nome")]
    public string NomeLavoratore { get; set; } = string.Empty;

    [Required(ErrorMessage = "Il cognome è obbligatorio.")]
    [StringLength(50, ErrorMessage = "Massimo 50 caratteri.")]
    [Display(Name = "Cognome")]
    public string CognomeLavoratore { get; set; } = string.Empty;
}

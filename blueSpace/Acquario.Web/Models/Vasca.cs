using System.ComponentModel.DataAnnotations;

namespace Acquario.Web.Models;



public class Vasca 
{
    public int IdVasca { get; set; }

    [Required(ErrorMessage = "Il nome della vasca è obbligatorio.")]
    [StringLength(50, ErrorMessage = "Massimo 50 caratteri.")]
    [Display(Name = "Nome vasca")]
    public string NomeVasca { get; set; } = string.Empty;

    [Required(ErrorMessage = "La sala è obbligatoria.")]
    [StringLength(50, ErrorMessage = "Massimo 50 caratteri.")]
    [Display(Name = "Sala")]
    public string Sala { get; set; } = string.Empty;

    [Range(1, int.MaxValue, ErrorMessage = "I litri devono essere maggiori di 0.")]
    [Display(Name = "Litri")]
    public int Litri { get; set; }    

    // DECIMAL(4,1) nel database: al massimo 999.9
    [Range(0, 999.9, ErrorMessage = "La salinità deve essere tra 0 e 999,9.")]
    [Display(Name = "Salinità (g/l)")]
    public decimal Salinita { get; set; }    
}

using Acquario.Web.Data;
using Acquario.Web.Repositories;
using Dapper;

// Le colonne MySQL usano snake_case (id_vasca, nome_vasca...):
// con questa opzione Dapper le collega alle proprietà C# (IdVasca, NomeVasca...).
DefaultTypeMap.MatchNamesWithUnderscores = true;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddRazorPages();

var connectionString = builder.Configuration.GetConnectionString("Acquario")
    ?? throw new InvalidOperationException("Manca la stringa di connessione 'Acquario' in appsettings.json.");

// Una sola factory per tutta l'app: ogni repository apre e chiude la propria connessione.
builder.Services.AddSingleton<IDbConnectionFactory>(new MySqlConnectionFactory(connectionString));

// Repository: uno per tabella. Le tabelle dipendenti verranno aggiunte qui.
builder.Services.AddScoped<ISpecieRepository, SpecieRepository>();
builder.Services.AddScoped<IVascaRepository, VascaRepository>();
builder.Services.AddScoped<ILavoratoreRepository, LavoratoreRepository>();

var app = builder.Build();

if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Error");
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseStaticFiles();
app.UseRouting();
app.UseAuthorization();

app.MapRazorPages();

app.Run();

namespace ClinicaCitasLoginNuevo.Models;

public class Paciente
{
    public int Id { get; set; }
    public string NombreCompleto { get; set; } = "";
    public string Cedula { get; set; } = "";
    public int Edad { get; set; }
    public string Telefono { get; set; } = "";
}

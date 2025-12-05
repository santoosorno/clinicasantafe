using System;

namespace ClinicaCitasLoginNuevo.Models;

public class Espera
{
    public int Id { get; set; }
    public Paciente Paciente { get; set; } = new Paciente();
    public DateTime FechaSolicitud { get; set; }
    public string Motivo { get; set; } = "";
    public string Contacto { get; set; } = "";
}
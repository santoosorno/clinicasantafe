using System;

namespace ClinicaCitasLoginNuevo.Models;

public class Cita
{
    public int Id { get; set; }
    public DateTime Fecha { get; set; }
    public string Hora { get; set; } = "";
    public string Motivo { get; set; } = "";
    public Paciente Paciente { get; set; } = new Paciente();
    public Medico Medico { get; set; } = new Medico();
    public bool Confirmada { get; set; } = false;
}

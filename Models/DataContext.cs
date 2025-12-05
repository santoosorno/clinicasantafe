using System;
using System.Collections.Generic;
using System.Linq;

namespace ClinicaCitasLoginNuevo.Models;

public static class DataContext
{
    public static List<Paciente> Pacientes { get; }
    public static List<Medico> Medicos { get; }
    public static List<Cita> Citas { get; }
    public static List<Espera> WaitList { get; }

    static DataContext()
    {
        Pacientes = new List<Paciente>
        {
            new Paciente{ Id=1, NombreCompleto="Juan Pérez", Cedula="001-00001", Edad=30, Telefono="8888-0001"},
            new Paciente{ Id=2, NombreCompleto="María Gómez", Cedula="001-00002", Edad=25, Telefono="8888-0002"},
            new Paciente{ Id=3, NombreCompleto="Carlos Ramírez", Cedula="001-00003", Edad=40, Telefono="8888-0003"},
            new Paciente{ Id=4, NombreCompleto="Laura Méndez", Cedula="001-00004", Edad=32, Telefono="8888-0004"},
            new Paciente{ Id=5, NombreCompleto="Pedro Sánchez", Cedula="001-00005", Edad=29, Telefono="8888-0005"},
            new Paciente{ Id=6, NombreCompleto="Elena López", Cedula="001-00006", Edad=35, Telefono="8888-0006"},
            new Paciente{ Id=7, NombreCompleto="Sofía Torres", Cedula="001-00007", Edad=22, Telefono="8888-0007"},
            new Paciente{ Id=8, NombreCompleto="Luis Castillo", Cedula="001-00008", Edad=28, Telefono="8888-0008"},
            new Paciente{ Id=9, NombreCompleto="Miguel Rivas", Cedula="001-00009", Edad=31, Telefono="8888-0009"},
            new Paciente{ Id=10, NombreCompleto="Sara Martínez", Cedula="001-00010", Edad=27, Telefono="8888-0010"}
        };

        Medicos = new List<Medico>
        {
            new Medico{ Id=1, NombreCompleto="Dr. Juan Morales", Especialidad="Medicina General"},
            new Medico{ Id=2, NombreCompleto="Dra. Rosa Martínez", Especialidad="Pediatría"},
            new Medico{ Id=3, NombreCompleto="Dr. Carlos Sánchez", Especialidad="Ginecología"}
        };

        Citas = new List<Cita>
        {
            new Cita{ Id=1, Fecha=DateTime.Today, Hora="09:00 AM", Motivo="Consulta general", Paciente=Pacientes[0], Medico=Medicos[0]},
            new Cita{ Id=2, Fecha=DateTime.Today.AddDays(1), Hora="10:00 AM", Motivo="Dolor de cabeza", Paciente=Pacientes[1], Medico=Medicos[1]},
            new Cita{ Id=3, Fecha=DateTime.Today.AddDays(1), Hora="11:30 AM", Motivo="Chequeo", Paciente=Pacientes[2], Medico=Medicos[2]},
        };

        WaitList = new List<Espera>
        {
            new Espera{ Id=1, Paciente=Pacientes[3], FechaSolicitud=DateTime.Today.AddDays(-2), Motivo="Consulta general", Contacto="8888-0101"},
            new Espera{ Id=2, Paciente=Pacientes[4], FechaSolicitud=DateTime.Today.AddDays(-1), Motivo="Vacunación", Contacto="8888-0102"}
        };
    }

    // ---------------- MÉTODOS ----------------

    public static Cita? GetCitaById(int id) =>
        Citas.FirstOrDefault(c => c.Id == id);

    public static Espera? GetEsperaById(int id) =>
        WaitList.FirstOrDefault(e => e.Id == id);

    public static Cita CreateCitaFromEspera(Espera e, DateTime fecha, string hora, Medico medico)
    {
        var nextId = Citas.Any() ? Citas.Max(c => c.Id) + 1 : 1;

        var cita = new Cita
        {
            Id = nextId,
            Fecha = fecha,
            Hora = hora,
            Motivo = e.Motivo,
            Paciente = e.Paciente,
            Medico = medico
        };

        Citas.Add(cita);
        WaitList.Remove(e);
        return cita;
    }

    public static IEnumerable<object> GetEventsForCalendar()
    {
        return Citas.Select(c => new {
            id = c.Id,
            title = c.Paciente?.NombreCompleto ?? "Cita",
            start = c.Fecha.ToString("s"),
            allDay = false,
            confirmed = c.Confirmada
        });
    }
}

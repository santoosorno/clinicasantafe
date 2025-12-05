using Microsoft.AspNetCore.Mvc;
using ClinicaCitasLoginNuevo.Models;

namespace ClinicaCitasLoginNuevo.Controllers
{
    public class CalendarioController : Controller
    {
        public IActionResult Index()
        {
            return View();
        }

        [HttpGet]
        public IActionResult GetEvents()
        {
            var events = DataContext.GetEventsForCalendar();
            return Json(events);
        }

        [HttpPost]
        public IActionResult CreateEvent(int pacienteId, int medicoId, DateTime fecha, string hora, string motivo)
        {
            var paciente = DataContext.Pacientes.FirstOrDefault(p => p.Id == pacienteId);
            var medico = DataContext.Medicos.FirstOrDefault(m => m.Id == medicoId);
            if (paciente == null || medico == null) return BadRequest("Paciente o médico no encontrados");

            var nextId = DataContext.Citas.Any() ? DataContext.Citas.Max(c => c.Id) + 1 : 1;
            var cita = new Cita { Id = nextId, Fecha = fecha, Hora = hora, Motivo = motivo, Paciente = paciente, Medico = medico };
            DataContext.Citas.Add(cita);
            return Json(new { success = true, id = cita.Id });
        }
    }
}
using Microsoft.AspNetCore.Mvc;
using ClinicaCitasLoginNuevo.Models;

namespace ClinicaCitasLoginNuevo.Controllers
{
    public class AgendasController : Controller
    {
        public IActionResult Index()
        {
            return View();
        }

        [HttpGet]
        public IActionResult GetAgendas()
        {
            var agendas = DataContext.Medicos.Select(m => new {
                Medico = m.NombreCompleto,
                Especialidad = m.Especialidad,
                Citas = DataContext.Citas.Where(c => c.Medico?.Id == m.Id).Select(c => new {
                    c.Id, Fecha = c.Fecha.ToString("yyyy-MM-dd"), c.Hora, Paciente = c.Paciente?.NombreCompleto
                })
            });

            return Json(agendas);
        }
    }
}
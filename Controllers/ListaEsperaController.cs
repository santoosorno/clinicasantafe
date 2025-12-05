using Microsoft.AspNetCore.Mvc;
using ClinicaCitasLoginNuevo.Models;

namespace ClinicaCitasLoginNuevo.Controllers
{
    public class ListaEsperaController : Controller
    {
        public IActionResult Index()
        {
            return View();
        }

        public IActionResult Detalle(int id)
        {
            ViewBag.Id = id;
            return View();
        }

        [HttpPost]
        public IActionResult MoveToCita(int id, DateTime fecha, string hora, int medicoId)
        {
            var espera = DataContext.GetEsperaById(id);
            var medico = DataContext.Medicos.FirstOrDefault(m => m.Id == medicoId);
            if (espera == null || medico == null) return BadRequest("No se encontró entrada de espera o médico");
            var cita = DataContext.CreateCitaFromEspera(espera, fecha, hora, medico);
            return Json(new { success = true, citaId = cita.Id });
        }
    }
}
using Microsoft.AspNetCore.Mvc;
using ClinicaCitasLoginNuevo.Models;

namespace ClinicaCitasLoginNuevo.Controllers
{
    public class ConfirmacionCitaController : Controller
    {
        public IActionResult Index()
        {
            return View();
        }

        [HttpPost]
        public IActionResult Confirm(int id)
        {
            var cita = DataContext.GetCitaById(id);
            if (cita == null) return NotFound();
            cita.Confirmada = true;
            return Json(new { success = true, id = cita.Id });
        }
    }
}
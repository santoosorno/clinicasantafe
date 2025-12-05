using Microsoft.AspNetCore.Mvc;

namespace ClinicaCitasLoginNuevo.Controllers
{
    public class AdministracionController : Controller
    {
        public IActionResult Index()
        {
            return View();
        }
    }
}
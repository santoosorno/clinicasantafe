using Microsoft.AspNetCore.Mvc;
using ClinicaCitasLoginNuevo.Models;

namespace ClinicaCitasLoginNuevo.Controllers;

public class CitasController : Controller
{
    private bool IsLogged() => !string.IsNullOrEmpty(HttpContext.Session.GetString("UsuarioLogueado"));

    public IActionResult Index()
    {
        if (!IsLogged())
            return RedirectToAction("Login", "Account");

        var citas = DataContext.Citas.OrderBy(c => c.Fecha).ThenBy(c => c.Hora).ToList();
        return View(citas);
    }

    public IActionResult Details(int id)
    {
        if (!IsLogged())
            return RedirectToAction("Login", "Account");

        var cita = DataContext.GetCitaById(id);
        if (cita == null)
            return NotFound();

        return View(cita);
    }
}

using Microsoft.AspNetCore.Mvc;
using ClinicaCitasLoginNuevo.Models;

namespace ClinicaCitasLoginNuevo.Controllers;

public class PacientesController : Controller
{
    private bool IsLogged() => !string.IsNullOrEmpty(HttpContext.Session.GetString("UsuarioLogueado"));

    public IActionResult Index()
    {
        if (!IsLogged())
            return RedirectToAction("Login", "Account");

        var pacientes = DataContext.Pacientes.OrderBy(p => p.NombreCompleto).ToList();
        return View(pacientes);
    }

    public IActionResult Details(int id)
    {
        if (!IsLogged())
            return RedirectToAction("Login", "Account");

        var paciente = DataContext.Pacientes.FirstOrDefault(p => p.Id == id);
        if (paciente == null)
            return NotFound();

        return View(paciente);
    }
}

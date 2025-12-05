using Microsoft.AspNetCore.Mvc;
using ClinicaCitasLoginNuevo.Models;

namespace ClinicaCitasLoginNuevo.Controllers;

public class AccountController : Controller
{
    private const string SESSION_USER_KEY = "UsuarioLogueado";

    public IActionResult Login()
    {
        return View();
    }

    [HttpPost]
    public IActionResult Login(Usuario usuario)
    {
        // Usuario fijo: admin / 1234
        if (usuario.UserName == "admin" && usuario.Password == "1234")
        {
            HttpContext.Session.SetString(SESSION_USER_KEY, usuario.UserName);
            return RedirectToAction("Index", "Home");
        }

        ViewBag.Error = "Usuario o contraseña incorrectos";
        return View(usuario);
    }

    public IActionResult Logout()
    {
        HttpContext.Session.Clear();
        return RedirectToAction("Login");
    }
}

using Microsoft.AspNetCore.Mvc;
using ClinicaCitasLoginNuevo.Models;
using System.Text;

namespace ClinicaCitasLoginNuevo.Controllers
{
    public class ReporteController : Controller
    {
        public IActionResult Index()
        {
            return View();
        }

        [HttpPost]
        public IActionResult ExportCsv(DateTime? inicio, DateTime? fin)
        {
            var citas = DataContext.Citas.AsEnumerable();
            if (inicio.HasValue) citas = citas.Where(c => c.Fecha >= inicio.Value);
            if (fin.HasValue) citas = citas.Where(c => c.Fecha <= fin.Value);

            var sb = new StringBuilder();
            sb.AppendLine("Id,Fecha,Hora,Paciente,Medico,Motivo,Confirmada");
            foreach (var c in citas)
            {
                sb.AppendLine($"{c.Id},{c.Fecha:yyyy-MM-dd},{c.Hora},\"{c.Paciente?.NombreCompleto}\",\"{c.Medico?.NombreCompleto}\",\"{c.Motivo}\",{c.Confirmada}");
            }

            var bytes = Encoding.UTF8.GetBytes(sb.ToString());
            return File(bytes, "text/csv", "reporte_citas.csv");
        }
    }
}
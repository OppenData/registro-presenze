using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using RegistroPresenze.Api.Data;
using RegistroPresenze.Api.Models.DTO;
using RegistroPresenze.Api.Models.Entity;

namespace RegistroPresenze.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class AuthController : ControllerBase
{
    private readonly ApplicationDbContext _context;
    private readonly IConfiguration _configuration;
    private readonly PasswordHasher<Utente> _passwordHasher = new();

    public AuthController(
        ApplicationDbContext context,
        IConfiguration configuration)
    {
        _context = context;
        _configuration = configuration;
    }

    [HttpPost("login")]
    public async Task<ActionResult<LoginResponseDTO>> Login(LoginDTO dto)
    {
        var email = dto.Email.Trim().ToLower();

        var utente = await _context.Utenti
            .Include(u => u.Docente)
            .Include(u => u.Studente)
            .FirstOrDefaultAsync(u => u.Email.ToLower() == email);

        if (utente == null || !utente.Attivo)
            return Unauthorized();

        var verifica = _passwordHasher.VerifyHashedPassword(utente, utente.PasswordHash, dto.Password);
        if (verifica == PasswordVerificationResult.Failed)
            return Unauthorized();

        var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_configuration["Jwt:Key"]!));
        var creds = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);

        var claims = new[]
        {
          new Claim(ClaimTypes.NameIdentifier, utente.Id.ToString()),
          new Claim(ClaimTypes.Email, utente.Email),
          new Claim(ClaimTypes.Role, utente.Ruolo.ToString()),
          new Claim("DocenteId", utente.DocenteId?.ToString() ?? ""),
          new Claim("StudenteId", utente.StudenteId?.ToString() ?? "")
      };

        var expiresMinutes = int.Parse(_configuration["Jwt:ExpiresMinutes"]!);

        var token = new JwtSecurityToken(
            issuer: _configuration["Jwt:Issuer"],
            audience: _configuration["Jwt:Audience"],
            claims: claims,
            expires: DateTime.UtcNow.AddMinutes(expiresMinutes),
            signingCredentials: creds
        );

        return Ok(new LoginResponseDTO
        {
            Token = new JwtSecurityTokenHandler().WriteToken(token),
            Email = utente.Email,
            Ruolo = utente.Ruolo.ToString(),
            DocenteId = utente.DocenteId,
            StudenteId = utente.StudenteId,
            DocenteNomeCompleto = utente.Docente == null
                ? null
                : $"{utente.Docente.Cognome} {utente.Docente.Nome}",
            StudenteNomeCompleto = utente.Studente == null
                ? null
                : $"{utente.Studente.Cognome} {utente.Studente.Nome}"
        });
    }
}

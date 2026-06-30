using Microsoft.AspNetCore.Mvc;
using TaskFlow.Api.Application.DTOs;
using TaskFlow.Api.Infrastructure.Auth;

namespace TaskFlow.Api.Controllers;

[ApiController]
[Route("api/auth")]
public class AuthController : ControllerBase
{
    private readonly AuthService _auth;

    public AuthController(AuthService auth)
    {
        _auth = auth;
    }

    [HttpPost("login")]
    public IActionResult Login(LoginDto dto)
    {
        var result = _auth.Login(dto.Username, dto.Password);
        return Ok(result);
    }
}

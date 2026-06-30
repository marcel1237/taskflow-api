using Microsoft.IdentityModel.Tokens;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using TaskFlow.Api.Domain.Entities;
using TaskFlow.Api.Infrastructure.Data;
using BCrypt.Net;

namespace TaskFlow.Api.Infrastructure.Auth;

public class AuthService
{
    private readonly AppDbContext _context;

    public AuthService(AppDbContext context)
    {
        _context = context;
    }

    public object Login(string username, string password)
    {
        var user = _context.Users.FirstOrDefault(x => x.Username == username);

        if (user == null || !BCrypt.Net.BCrypt.Verify(password, user.PasswordHash))
            throw new Exception("Invalid credentials");

        var accessToken = GenerateJwt(user);
        var refreshToken = GenerateRefreshToken(user);

        return new
        {
            accessToken,
            refreshToken
        };
    }

    private string GenerateJwt(User user)
    {
        var key = Encoding.ASCII.GetBytes("SUPER_SECRET_KEY_123");

        var tokenHandler = new JwtSecurityTokenHandler();

        var tokenDescriptor = new SecurityTokenDescriptor
        {
            Subject = new ClaimsIdentity(new[]
            {
                new Claim(ClaimTypes.Name, user.Username)
            }),
            Expires = DateTime.UtcNow.AddMinutes(15),
            SigningCredentials = new SigningCredentials(
                new SymmetricSecurityKey(key),
                SecurityAlgorithms.HmacSha256Signature)
        };

        return tokenHandler.WriteToken(tokenHandler.CreateToken(tokenDescriptor));
    }

    private string GenerateRefreshToken(User user)
    {
        var refresh = new RefreshToken
        {
            Token = Guid.NewGuid().ToString(),
            Expires = DateTime.UtcNow.AddDays(7),
            UserId = user.Id
        };

        _context.RefreshTokens.Add(refresh);
        _context.SaveChanges();

        return refresh.Token;
    }
}

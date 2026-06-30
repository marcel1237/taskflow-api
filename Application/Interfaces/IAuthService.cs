using TaskFlow.Api.Domain.Entities;

namespace TaskFlow.Api.Application.Interfaces;

public interface IAuthService
{
    string Authenticate(string username, string password);
}

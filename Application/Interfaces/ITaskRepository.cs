using TaskFlow.Api.Domain.Entities;

namespace TaskFlow.Api.Application.Interfaces;

public interface ITaskRepository
{
    Task<List<TaskItem>> GetAll();
    Task<TaskItem?> GetById(int id);
    Task Add(TaskItem task);
}

using TaskFlow.Api.DTOs;
using TaskFlow.Api.Models;
using TaskFlow.Api.Repositories;

namespace TaskFlow.Api.Services;

public class TaskService
{
    private readonly TaskRepository _repo;

    public TaskService(TaskRepository repo)
    {
        _repo = repo;
    }

    public Task<List<TaskItem>> GetAll() => _repo.GetAllAsync();

    public Task<TaskItem?> GetById(int id) => _repo.GetByIdAsync(id);

    public async Task Create(TaskCreateDto dto)
    {
        var task = new TaskItem
        {
            Title = dto.Title,
            Description = dto.Description
        };

        await _repo.AddAsync(task);
    }

    public async Task Update(int id, TaskUpdateDto dto)
    {
        var task = await _repo.GetByIdAsync(id);
        if (task == null) return;

        task.Title = dto.Title;
        task.Description = dto.Description;
        task.IsCompleted = dto.IsCompleted;

        await _repo.UpdateAsync(task);
    }

    public async Task Delete(int id)
    {
        var task = await _repo.GetByIdAsync(id);
        if (task == null) return;

        await _repo.DeleteAsync(task);
    }
}

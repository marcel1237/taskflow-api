using Microsoft.EntityFrameworkCore;
using TaskFlow.Api.Domain.Entities;
using TaskFlow.Api.Application.Interfaces;
using TaskFlow.Api.Infrastructure.Data;

namespace TaskFlow.Api.Infrastructure.Repositories;

public class TaskRepository : ITaskRepository
{
    private readonly AppDbContext _context;

    public TaskRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<List<TaskItem>> GetAll()
        => await _context.Tasks.ToListAsync();

    public async Task<TaskItem?> GetById(int id)
        => await _context.Tasks.FindAsync(id);

    public async Task Add(TaskItem task)
    {
        _context.Tasks.Add(task);
        await _context.SaveChangesAsync();
    }
}

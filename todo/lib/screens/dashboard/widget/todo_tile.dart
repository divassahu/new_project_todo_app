import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../providers/todo_provider.dart';
import '../../../data/models/todo_model.dart';
import '../../../core/theme/app_theme.dart';
import 'add_todo_sheet.dart';

class TodoTile extends StatelessWidget {
  final TodoModel todo;
  const TodoTile({super.key, required this.todo});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompleted = todo.status == TodoStatus.completed;

    return Dismissible(
      key: ValueKey(todo.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _confirmDelete(context),
      background: _buildDeleteBackground(),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCheckbox(context, isCompleted),
                  const SizedBox(width: 12),

                  Expanded(child: _buildContent(theme, isCompleted)),

                  const SizedBox(width: 4),
                  _buildEditButton(context),
                ],
              ),

              const SizedBox(height: 10),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatusBadge(isCompleted),

                  Row(
                    children: [
                      _buildSourceBadge(),
                      const SizedBox(width: 8),

                      Text(
                        _formatCreatedTime(todo.createdAt),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.35),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatCreatedTime(DateTime date) {
    final now = DateTime.now();
    final isToday =
        date.year == now.year && date.month == now.month && date.day == now.day;

    if (isToday) {
      return 'Today ${DateFormat('hh:mm a').format(date)}';
    }
    return DateFormat('MMM d, hh:mm a').format(date);
  }

  Widget _buildCheckbox(BuildContext context, bool isCompleted) {
    return GestureDetector(
      onTap: () => context.read<TodoProvider>().toggleStatus(todo.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: isCompleted ? AppTheme.primaryColor : Colors.transparent,
          border: Border.all(
            color: isCompleted
                ? AppTheme.primaryColor
                : Colors.grey.withOpacity(0.4),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(6),
        ),
        child: isCompleted
            ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
            : null,
      ),
    );
  }

  Widget _buildContent(ThemeData theme, bool isCompleted) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          todo.title,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            decoration: isCompleted ? TextDecoration.lineThrough : null,
            decorationColor: theme.colorScheme.onSurface.withOpacity(0.4),
            color: isCompleted
                ? theme.colorScheme.onSurface.withOpacity(0.4)
                : null,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (todo.description.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            todo.description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }

  Widget _buildEditButton(BuildContext context) {
    return Tooltip(
      message: todo.isFromApi ? 'API tasks are read-only' : 'Edit task',
      child: InkWell(
        onTap: todo.isFromApi ? null : () => _openEditSheet(context),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: todo.isFromApi
                ? Colors.grey.withOpacity(0.08)
                : AppTheme.primaryColor.withOpacity(0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.edit_outlined,
            size: 16,
            color: todo.isFromApi
                ? Colors.grey.withOpacity(0.35)
                : AppTheme.primaryColor,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(bool isCompleted) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isCompleted
            ? const Color(0xFF4CAF50).withOpacity(0.12)
            : const Color(0xFFFF6B6B).withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isCompleted
                ? Icons.check_circle_outline_rounded
                : Icons.schedule_rounded,
            size: 10,
            color: isCompleted
                ? const Color(0xFF4CAF50)
                : const Color(0xFFFF6B6B),
          ),
          const SizedBox(width: 4),
          Text(
            isCompleted ? 'Completed' : 'Pending',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: isCompleted
                  ? const Color(0xFF4CAF50)
                  : const Color(0xFFFF6B6B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSourceBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: todo.isFromApi
            ? AppTheme.accentColor.withOpacity(0.12)
            : AppTheme.primaryColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        todo.isFromApi ? 'API' : 'Local',
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: todo.isFromApi ? AppTheme.accentColor : AppTheme.primaryColor,
        ),
      ),
    );
  }

  Widget _buildDeleteBackground() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFF6B6B),
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.delete_outline_rounded, color: Colors.white, size: 24),
          SizedBox(height: 4),
          Text(
            'Delete',
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Task'),
        content: Text('Delete "${todo.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx, true);
              context.read<TodoProvider>().deleteTodo(todo.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B6B),
              minimumSize: const Size(80, 40),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _openEditSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      builder: (_) => AddTodoSheet(existingTodo: todo),
    );
  }
}

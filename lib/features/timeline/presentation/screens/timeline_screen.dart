import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../wedding/presentation/providers/wedding_provider.dart';
import '../../domain/models/task_category.dart';
import '../../domain/models/task_priority.dart';
import '../../domain/models/task_status.dart';
import '../../domain/models/wedding_task.dart';
import '../providers/task_provider.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

class TimelineScreen extends ConsumerWidget {
  const TimelineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final weddingAsync = ref.watch(currentWeddingProvider);
    final tasksAsync = ref.watch(weddingTasksProvider);
    final action = ref.watch(taskControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.timelineTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(weddingTasksProvider),
          ),
        ],
      ),
      floatingActionButton: weddingAsync.maybeWhen(
        data:
            (w) =>
                w == null
                    ? null
                    : FloatingActionButton.extended(
                      onPressed:
                          action.isLoading
                              ? null
                              : () => _showAddTaskSheet(context, ref, l10n),
                      icon: const Icon(Icons.add),
                      label: Text(l10n.taskAdd),
                    ),
        orElse: () => null,
      ),
      body: weddingAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l10n.errorGeneric)),
        data: (wedding) {
          if (wedding == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(l10n.dashboardNoWedding, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => context.goNamed('createWedding'),
                      child: Text(l10n.createWeddingTitle),
                    ),
                  ],
                ),
              ),
            );
          }

          return tasksAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error:
                (_, __) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(l10n.timelineLoadError),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () => ref.invalidate(weddingTasksProvider),
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                ),
            data: (tasks) {
              if (tasks.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          l10n.timelineEmpty,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton(
                          onPressed:
                              action.isLoading
                                  ? null
                                  : () async {
                                    final ok =
                                        await ref
                                            .read(
                                              taskControllerProvider.notifier,
                                            )
                                            .seedSuggestedTasks();
                                    if (ok && context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(l10n.timelineSeeded),
                                        ),
                                      );
                                    }
                                  },
                          child: Text(l10n.timelineUseSuggested),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final todo =
                  tasks.where((t) => t.status == TaskStatus.todo).toList();
              final inProgress =
                  tasks
                      .where((t) => t.status == TaskStatus.inProgress)
                      .toList();
              final done =
                  tasks.where((t) => t.status == TaskStatus.done).toList();

              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                children: [
                  _ProgressHeader(
                    total: tasks.length,
                    done: done.length,
                    l10n: l10n,
                    theme: theme,
                  ),
                  const SizedBox(height: 16),
                  if (inProgress.isNotEmpty) ...[
                    Text(
                      l10n.taskStatusInProgress,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...inProgress.map(
                      (t) => _TaskTile(
                        task: t,
                        l10n: l10n,
                        isLoading: action.isLoading,
                        onStatus:
                            (s) => ref
                                .read(taskControllerProvider.notifier)
                                .setStatus(t, s),
                        onDelete:
                            () => ref
                                .read(taskControllerProvider.notifier)
                                .deleteTask(t),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (todo.isNotEmpty) ...[
                    Text(
                      l10n.taskStatusTodo,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...todo.map(
                      (t) => _TaskTile(
                        task: t,
                        l10n: l10n,
                        isLoading: action.isLoading,
                        onStatus:
                            (s) => ref
                                .read(taskControllerProvider.notifier)
                                .setStatus(t, s),
                        onDelete:
                            () => ref
                                .read(taskControllerProvider.notifier)
                                .deleteTask(t),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (done.isNotEmpty) ...[
                    Text(
                      l10n.taskStatusDone,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...done.map(
                      (t) => _TaskTile(
                        task: t,
                        l10n: l10n,
                        isLoading: action.isLoading,
                        onStatus:
                            (s) => ref
                                .read(taskControllerProvider.notifier)
                                .setStatus(t, s),
                        onDelete:
                            () => ref
                                .read(taskControllerProvider.notifier)
                                .deleteTask(t),
                      ),
                    ),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({
    required this.total,
    required this.done,
    required this.l10n,
    required this.theme,
  });

  final int total;
  final int done;
  final AppLocalizations l10n;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : done / total;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.timelineProgress(done, total),
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress),
          ],
        ),
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({
    required this.task,
    required this.l10n,
    required this.isLoading,
    required this.onStatus,
    required this.onDelete,
  });

  final WeddingTask task;
  final AppLocalizations l10n;
  final bool isLoading;
  final void Function(TaskStatus status) onStatus;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateStr =
        task.dueDate == null ? null : DateFormat.yMMMd().format(task.dueDate!);
    final overdue =
        task.dueDate != null &&
        task.status != TaskStatus.done &&
        task.dueDate!.isBefore(DateTime.now());

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          task.status == TaskStatus.done
              ? Icons.check_circle
              : task.status == TaskStatus.inProgress
              ? Icons.timelapse
              : Icons.radio_button_unchecked,
          color:
              task.status == TaskStatus.done
                  ? theme.colorScheme.primary
                  : overdue
                  ? theme.colorScheme.error
                  : null,
        ),
        title: Text(
          task.title,
          style:
              task.status == TaskStatus.done
                  ? TextStyle(
                    decoration: TextDecoration.lineThrough,
                    color: theme.colorScheme.onSurfaceVariant,
                  )
                  : null,
        ),
        subtitle: Text(
          [
            _categoryLabel(l10n, task.category),
            _priorityLabel(l10n, task.priority),
            if (dateStr != null) dateStr,
          ].join(' · '),
        ),
        trailing: PopupMenuButton<String>(
          enabled: !isLoading,
          onSelected: (value) {
            switch (value) {
              case 'todo':
                onStatus(TaskStatus.todo);
              case 'in_progress':
                onStatus(TaskStatus.inProgress);
              case 'done':
                onStatus(TaskStatus.done);
              case 'delete':
                onDelete();
            }
          },
          itemBuilder:
              (context) => [
                PopupMenuItem(value: 'todo', child: Text(l10n.taskStatusTodo)),
                PopupMenuItem(
                  value: 'in_progress',
                  child: Text(l10n.taskStatusInProgress),
                ),
                PopupMenuItem(value: 'done', child: Text(l10n.taskStatusDone)),
                const PopupMenuDivider(),
                PopupMenuItem(value: 'delete', child: Text(l10n.taskDelete)),
              ],
        ),
      ),
    );
  }
}

Future<void> _showAddTaskSheet(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
) async {
  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  TaskCategory category = TaskCategory.other;
  TaskPriority priority = TaskPriority.medium;
  DateTime? dueDate;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModal) {
          return Padding(
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 24,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.taskAdd, style: Theme.of(ctx).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleCtrl,
                    decoration: InputDecoration(labelText: l10n.taskTitle),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.taskDescription,
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<TaskCategory>(
                    value: category,
                    decoration: InputDecoration(labelText: l10n.taskCategory),
                    items:
                        TaskCategory.all
                            .map(
                              (c) => DropdownMenuItem(
                                value: c,
                                child: Text(_categoryLabel(l10n, c)),
                              ),
                            )
                            .toList(),
                    onChanged: (v) {
                      if (v != null) setModal(() => category = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<TaskPriority>(
                    value: priority,
                    decoration: InputDecoration(labelText: l10n.taskPriority),
                    items:
                        TaskPriority.values
                            .map(
                              (p) => DropdownMenuItem(
                                value: p,
                                child: Text(_priorityLabel(l10n, p)),
                              ),
                            )
                            .toList(),
                    onChanged: (v) {
                      if (v != null) setModal(() => priority = v);
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.taskDueDate),
                    subtitle: Text(
                      dueDate == null
                          ? l10n.taskNoDueDate
                          : DateFormat.yMMMd().format(dueDate!),
                    ),
                    trailing: const Icon(Icons.calendar_today_outlined),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: dueDate ?? DateTime.now(),
                        firstDate: DateTime.now().subtract(
                          const Duration(days: 30),
                        ),
                        lastDate: DateTime.now().add(
                          const Duration(days: 365 * 3),
                        ),
                      );
                      if (picked != null) setModal(() => dueDate = picked);
                    },
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () async {
                      if (titleCtrl.text.trim().isEmpty) return;
                      final ok = await ref
                          .read(taskControllerProvider.notifier)
                          .addTask(
                            title: titleCtrl.text,
                            description: descCtrl.text,
                            category: category,
                            priority: priority,
                            dueDate: dueDate,
                          );
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (ok && context.mounted) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(l10n.taskAdded)));
                      }
                    },
                    child: Text(l10n.taskSave),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

String _categoryLabel(AppLocalizations l10n, TaskCategory c) {
  switch (c) {
    case TaskCategory.venue:
      return l10n.taskCatVenue;
    case TaskCategory.decorations:
      return l10n.taskCatDecorations;
    case TaskCategory.photography:
      return l10n.taskCatPhotography;
    case TaskCategory.clothing:
      return l10n.taskCatClothing;
    case TaskCategory.makeup:
      return l10n.taskCatMakeup;
    case TaskCategory.invitations:
      return l10n.taskCatInvitations;
    case TaskCategory.guests:
      return l10n.taskCatGuests;
    case TaskCategory.payments:
      return l10n.taskCatPayments;
    case TaskCategory.catering:
      return l10n.taskCatCatering;
    case TaskCategory.videography:
      return l10n.taskCatVideography;
    case TaskCategory.transportation:
      return l10n.taskCatTransportation;
    case TaskCategory.cake:
      return l10n.taskCatCake;
    case TaskCategory.music:
      return l10n.taskCatMusic;
    case TaskCategory.other:
      return l10n.taskCatOther;
  }
}

String _priorityLabel(AppLocalizations l10n, TaskPriority p) {
  switch (p) {
    case TaskPriority.low:
      return l10n.taskPriorityLow;
    case TaskPriority.medium:
      return l10n.taskPriorityMedium;
    case TaskPriority.high:
      return l10n.taskPriorityHigh;
  }
}

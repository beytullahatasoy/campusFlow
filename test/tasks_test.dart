import 'package:campus_flow/models/event_task.dart';
import 'package:flutter_test/flutter_test.dart';

EventTask _task(String id, TaskStatus status) => EventTask(
  id: id,
  eventId: 'e1',
  clubId: 'yazilim',
  title: 'Görev $id',
  description: '',
  dueAt: DateTime.utc(2027, 3, 1),
  status: status,
);

void main() {
  test('progress is done over total and zero without tasks', () {
    expect(TaskProgress(const []).ratio, 0);
    final progress = TaskProgress([
      _task('1', TaskStatus.done),
      _task('2', TaskStatus.done),
      _task('3', TaskStatus.todo),
      _task('4', TaskStatus.inProgress),
    ]);
    expect(progress.ratio, .5);
    expect(progress.label, '2/4 görev tamamlandı (%50)');
  });

  test('task maps preserve a missing assignee', () {
    final task = _task('1', TaskStatus.todo);
    expect(EventTask.fromMap('1', task.toMap()).toMap(), task.toMap());
    expect(task.toMap()['assignedTo'], isNull);
  });
}

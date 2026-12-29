enum TaskStatus {
  todo('Yapılacak'),
  inProgress('Devam ediyor'),
  done('Tamamlandı');

  const TaskStatus(this.label);
  final String label;
}

// Etkinlik hazırlık görevi (afiş, konuşmacı, mekân, duyuru gibi).
class EventTask {
  const EventTask({
    required this.id,
    required this.eventId,
    required this.clubId,
    required this.title,
    required this.description,
    required this.dueAt,
    this.assignedTo,
    this.status = TaskStatus.todo,
    this.assignedAt,
  });

  factory EventTask.fromMap(String id, Map<String, Object?> map) => EventTask(
    id: id,
    eventId: map['eventId'] as String,
    clubId: map['clubId'] as String,
    title: map['title'] as String,
    description: map['description'] as String,
    dueAt: (map['dueAt'] as DateTime).toUtc(),
    assignedTo: map['assignedTo'] as String?,
    status: TaskStatus.values.byName(map['status'] as String),
    assignedAt: (map['assignedAt'] as DateTime?)?.toUtc(),
  );

  final String id;
  final String eventId;
  final String clubId;
  final String title;
  final String description;
  final DateTime dueAt;
  final String? assignedTo;
  final TaskStatus status;
  final DateTime? assignedAt;

  Map<String, Object?> toMap() => {
    'eventId': eventId,
    'clubId': clubId,
    'title': title,
    'description': description,
    'dueAt': dueAt.toUtc(),
    'assignedTo': assignedTo,
    'status': status.name,
    if (assignedAt != null) 'assignedAt': assignedAt!.toUtc(),
  };
}

// İlerleme = tamamlanan / toplam. Görev yoksa sıfıra bölmemek için 0'dır.
// Sayım kayıtlı durumdan yapıldığı için aynı görevi tekrar tamamlamak sayıyı
// artırmaz.
class TaskProgress {
  TaskProgress(Iterable<EventTask> tasks)
    : total = tasks.length,
      done = tasks.where((task) => task.status == TaskStatus.done).length;

  final int total;
  final int done;

  double get ratio => total == 0 ? 0 : done / total;
  String get label =>
      '$done/$total görev tamamlandı (%${(ratio * 100).round()})';
}

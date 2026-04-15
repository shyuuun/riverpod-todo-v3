import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class Todo {
  String id;
  final String task;
  final DateTime timeCreated;
  bool completed;

  Todo({
    String? id,
    required this.task,
    DateTime? timeCreated,
    this.completed = false,
  }) : timeCreated = timeCreated ?? DateTime.now(),
       id = id ?? _uuid.v4();
}

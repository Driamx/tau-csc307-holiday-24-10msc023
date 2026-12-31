class Note {
  String title;
  String body;
  DateTime time;
  bool pinned;
  bool done;

  Note({
    required this.title,
    required this.body,
    required this.time,
    this.pinned = false,
    this.done = false,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'body': body,
        'time': time.toIso8601String(),
        'pinned': pinned,
        'done': done,
      };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
        title: json['title'],
        body: json['body'],
        time: DateTime.parse(json['time']),
        pinned: json['pinned'],
        done: json['done'],
      );
}
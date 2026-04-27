
enum MissionStatus { completed, inProgress, planned }

enum AssistantStatus { idle, listening, thinking, speaking, off }

class Contact {
  final String id;
  final String name;
  final String role;
  Contact({required this.id, required this.name, required this.role});
}

class Message {
  final String id;
  final String conversationId;
  final String text;
  final String sender;
  final String senderName;
  final String timestamp;
  bool isRead;

  Message({
    required this.id,
    required this.conversationId,
    required this.text,
    required this.sender,
    required this.senderName,
    required this.timestamp,
    this.isRead = false,
  });
}

class Mission {
  final String id;
  final String from;
  final String to;
  final String client;
  final String time;
  final MissionStatus status;

  Mission({
    required this.id, 
    required this.from, 
    required this.to, 
    required this.client, 
    required this.time, 
    required this.status
  });
}

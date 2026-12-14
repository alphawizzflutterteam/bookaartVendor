class MessageBody {
  final int? userId;
  final String? message;
  final String messageType;

  MessageBody({
    required this.userId,
    this.message,
    this.messageType = 'text',
  });

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'message_type': messageType,
      if (message != null && message!.isNotEmpty) 'message': message,
    };
  }
}

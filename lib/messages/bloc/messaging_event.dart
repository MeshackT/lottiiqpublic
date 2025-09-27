import 'package:equatable/equatable.dart';

abstract class MessageEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadMessages extends MessageEvent {}

class SendMessage extends MessageEvent {
  final String message;
  final String userName;

  SendMessage(this.message, this.userName);

  @override
  List<Object?> get props => [message, userName];
}

// Renamed event to avoid conflict with state class
class MessageErrorOccurred extends MessageEvent {
  final String error;

  MessageErrorOccurred(this.error);

  @override
  List<Object?> get props => [error];
}

class ToggleLikeMessage extends MessageEvent {
  final String messageId;

  ToggleLikeMessage(this.messageId);

  @override
  List<Object?> get props => [messageId];
}

class DeleteMessage extends MessageEvent {
  final String messageId;
  final String messageUserId; // new

  DeleteMessage(this.messageId, this.messageUserId);

  @override
  List<Object?> get props => [messageId, messageUserId];
}

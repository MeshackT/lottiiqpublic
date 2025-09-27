import 'package:equatable/equatable.dart';
import 'package:lottoiq/model/messaging_model.dart';

abstract class MessageState extends Equatable {
  @override
  List<Object?> get props => [];
}

class MessageInitial extends MessageState {}

class MessageLoading extends MessageState {}

class MessageSending extends MessageState {}

class MessageLoaded extends MessageState {
  final List<ChatMessage> messages;

  MessageLoaded(this.messages);

  @override
  List<Object?> get props => [messages];
}

class MessageError extends MessageState {
  final String error;

  MessageError(this.error);

  @override
  List<Object?> get props => [error];
}

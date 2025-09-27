import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottoiq/messages/bloc/messaging_event.dart';
import 'package:lottoiq/messages/bloc/messaging_state.dart';
import 'package:lottoiq/model/messaging_model.dart';
import 'package:lottoiq/repository/messaging_repository.dart';

class MessageBloc extends Bloc<MessageEvent, MessageState> {
  final MessageRepository repository;
  StreamSubscription<List<ChatMessage>>? _messagesSubscription;

  MessageBloc(this.repository) : super(MessageInitial()) {
    on<LoadMessages>(_onLoadMessages);
    on<_MessagesUpdated>(_onMessagesUpdated);
    on<SendMessage>(_onSendMessage);
    on<MessageErrorOccurred>(_onMessageErrorOccurred);
    on<ToggleLikeMessage>(_onToggleLikeMessage);
    on<DeleteMessage>(_onDeleteMessage);
  }

  Future<void> _onLoadMessages(
    LoadMessages event,
    Emitter<MessageState> emit,
  ) async {
    emit(MessageLoading());

    await _messagesSubscription?.cancel();

    _messagesSubscription = repository.messagesStream().listen(
      (messages) {
        add(_MessagesUpdated(messages));
      },
      onError: (error) {
        add(MessageErrorOccurred(error.toString())); // <== use new event name
      },
    );
  }

  void _onMessageErrorOccurred(
    MessageErrorOccurred event,
    Emitter<MessageState> emit,
  ) {
    emit(MessageError(event.error)); // emits the error **state**
  }

  Future<void> _onSendMessage(
    SendMessage event,
    Emitter<MessageState> emit,
  ) async {
    // Emit sending state so UI can show loader on send button
    emit(MessageSending());

    try {
      await repository.sendMessage(event.message, event.userName);
      // After successful send, do not emit MessageLoaded here
      // The Firestore stream subscription will emit updated messages which triggers MessageLoaded
    } catch (e) {
      add(MessageErrorOccurred('Failed to send message: ${e.toString()}'));
    }
  }

  void _onMessagesUpdated(_MessagesUpdated event, Emitter<MessageState> emit) {
    emit(MessageLoaded(event.messages));
  }

  void _onMessageError(MessageError event, Emitter<MessageState> emit) {
    emit(event); // ✅ emit MessageError state
  }

  Future<void> _onToggleLikeMessage(
    ToggleLikeMessage event,
    Emitter<MessageState> emit,
  ) async {
    final currentUserId = repository.currentUserId;

    try {
      await repository.toggleLike(event.messageId, currentUserId);
      // No need to emit a new state here; messages stream will update automatically
    } catch (e) {
      add(MessageErrorOccurred('Failed to update like: ${e.toString()}'));
    }
  }

  Future<void> _onDeleteMessage(
    DeleteMessage event,
    Emitter<MessageState> emit,
  ) async {
    final currentUserId = repository.currentUserId;

    if (event.messageUserId != currentUserId) {
      add(MessageErrorOccurred('You can only delete your own messages.'));
      return;
    }

    try {
      await repository.deleteMessage(event.messageId);
    } catch (e) {
      add(MessageErrorOccurred('Failed to delete message: ${e.toString()}'));
    }
  }

  @override
  Future<void> close() {
    _messagesSubscription?.cancel();
    return super.close();
  }
}

// Private event used only within bloc
class _MessagesUpdated extends MessageEvent {
  final List<ChatMessage> messages;

  _MessagesUpdated(this.messages);

  @override
  List<Object?> get props => [messages];
}

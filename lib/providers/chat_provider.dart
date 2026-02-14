import 'package:flutter/material.dart';
import '../models/chat_model.dart';
import '../services/mock_data_service.dart';

class ChatProvider extends ChangeNotifier {
  List<ChatModel> _chats = [];
  Map<String, List<MessageModel>> _messages = {};
  bool _isLoading = false;

  List<ChatModel> get chats => _chats;
  bool get isLoading => _isLoading;

  int get totalUnreadCount => _chats.fold(0, (sum, chat) => sum + chat.unreadCount);

  Future<void> loadChats() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));
    _chats = MockDataService.getChats();

    _isLoading = false;
    notifyListeners();
  }

  List<MessageModel> getMessages(String chatId) {
    if (!_messages.containsKey(chatId)) {
      _messages[chatId] = MockDataService.getMessages(chatId);
    }
    return _messages[chatId] ?? [];
  }

  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String receiverId,
    required String content,
    MessageType type = MessageType.text,
  }) async {
    final message = MessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      chatId: chatId,
      senderId: senderId,
      receiverId: receiverId,
      content: content,
      type: type,
      timestamp: DateTime.now(),
    );

    if (!_messages.containsKey(chatId)) {
      _messages[chatId] = [];
    }
    _messages[chatId]!.add(message);

    // Update last message in chat
    final chatIndex = _chats.indexWhere((c) => c.id == chatId);
    if (chatIndex != -1) {
      final chat = _chats[chatIndex];
      _chats[chatIndex] = ChatModel(
        id: chat.id,
        participantId: chat.participantId,
        participantName: chat.participantName,
        participantImage: chat.participantImage,
        lastMessage: content,
        lastMessageTime: DateTime.now(),
        unreadCount: 0,
        isOnline: chat.isOnline,
      );
    }

    notifyListeners();
  }

  Future<void> startChat({
    required String participantId,
    required String participantName,
    String? participantImage,
  }) async {
    // Check if chat already exists
    final existingChat = _chats.where((c) => c.participantId == participantId).firstOrNull;
    if (existingChat != null) return;

    final chat = ChatModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      participantId: participantId,
      participantName: participantName,
      participantImage: participantImage,
      lastMessage: 'Chat started',
      lastMessageTime: DateTime.now(),
      unreadCount: 0,
      isOnline: false,
    );

    _chats.insert(0, chat);
    notifyListeners();
  }

  void markAsRead(String chatId) {
    final chatIndex = _chats.indexWhere((c) => c.id == chatId);
    if (chatIndex != -1) {
      final chat = _chats[chatIndex];
      _chats[chatIndex] = ChatModel(
        id: chat.id,
        participantId: chat.participantId,
        participantName: chat.participantName,
        participantImage: chat.participantImage,
        lastMessage: chat.lastMessage,
        lastMessageTime: chat.lastMessageTime,
        unreadCount: 0,
        isOnline: chat.isOnline,
      );
      notifyListeners();
    }
  }

  ChatModel? getChatByParticipant(String participantId) {
    return _chats.where((c) => c.participantId == participantId).firstOrNull;
  }
}

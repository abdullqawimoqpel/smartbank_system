import 'package:uuid/uuid.dart';
import '../data/repositories/hybrid_account_repository.dart';
import 'notification_service.dart';

/// خدمة دعم العملاء (تذاكر)
class CustomerSupportService {
  final HybridAccountRepository _repository;
  final NotificationService _notificationService;

  CustomerSupportService({
    required HybridAccountRepository repository,
    required NotificationService notificationService,
  })  : _repository = repository,
        _notificationService = notificationService;

  /// إنشاء تذكرة دعم جديدة
  Future<SupportTicket> createTicket({
    required String userId,
    required String subject,
    required String description,
    TicketPriority priority = TicketPriority.medium,
  }) async {
    final ticket = SupportTicket(
      id: const Uuid().v4(),
      userId: userId,
      subject: subject,
      description: description,
      priority: priority,
      createdAt: DateTime.now(),
    );
    await _saveTicket(ticket);
    await _notificationService.sendLocalNotification(
      title: 'Ticket Created',
      body: 'Your support ticket has been created. Reference: ${ticket.id}',
    );
    return ticket;
  }

  /// إضافة رسالة إلى التذكرة
  Future<void> addMessage({
    required String ticketId,
    required String userId,
    required String message,
    bool isAdmin = false,
  }) async {
    final ticket = await _getTicket(ticketId);
    if (ticket == null) throw Exception('Ticket not found');

    final msg = TicketMessage(
      id: const Uuid().v4(),
      userId: userId,
      isAdmin: isAdmin,
      message: message,
      timestamp: DateTime.now(),
    );
    ticket.messages.add(msg);
    await _saveTicket(ticket);

    if (isAdmin) {
      await _notificationService.sendLocalNotification(
        title: 'New Response',
        body: 'Admin responded to your ticket: $ticketId',
      );
    }
  }

  /// حل التذكرة
  Future<void> resolveTicket(String ticketId) async {
    final ticket = await _getTicket(ticketId);
    if (ticket == null) throw Exception('Ticket not found');
    ticket.status = TicketStatus.resolved;
    ticket.resolvedAt = DateTime.now();
    await _saveTicket(ticket);
  }

  /// جلب تذاكر المستخدم
  Future<List<SupportTicket>> getUserTickets(String userId) async {
    return await _getTickets(userId: userId);
  }

  /// جلب جميع التذاكر (للمسؤول)
  Future<List<SupportTicket>> getAllTickets({
    TicketStatus? status,
    TicketPriority? priority,
  }) async {
    return await _getTickets(status: status, priority: priority);
  }

  // محاكاة حفظ واسترجاع (يجب استخدام قاعدة بيانات حقيقية)
  Future<void> _saveTicket(SupportTicket ticket) async {
    // TODO: حفظ في SQLite أو Firestore
  }

  Future<SupportTicket?> _getTicket(String ticketId) async {
    // TODO: استرجاع من قاعدة البيانات
    return null;
  }

  Future<List<SupportTicket>> _getTickets({
    String? userId,
    TicketStatus? status,
    TicketPriority? priority,
  }) async {
    // TODO: استرجاع من قاعدة البيانات
    return [];
  }
}

class SupportTicket {
  final String id;
  final String userId;
  final String subject;
  final String description;
  final TicketPriority priority;
  TicketStatus status;
  final List<TicketMessage> messages;
  final DateTime createdAt;
  DateTime? resolvedAt;

  SupportTicket({
    required this.id,
    required this.userId,
    required this.subject,
    required this.description,
    required this.priority,
    this.status = TicketStatus.open,
    this.messages = const [],
    required this.createdAt,
    this.resolvedAt,
  });
}

class TicketMessage {
  final String id;
  final String userId;
  final bool isAdmin;
  final String message;
  final DateTime timestamp;

  TicketMessage({
    required this.id,
    required this.userId,
    required this.isAdmin,
    required this.message,
    required this.timestamp,
  });
}

enum TicketPriority { low, medium, high, urgent }
enum TicketStatus { open, inProgress, resolved, closed }

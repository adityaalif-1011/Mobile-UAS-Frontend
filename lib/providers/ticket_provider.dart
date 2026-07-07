import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/comment.dart';
import '../models/ticket.dart';
import '../repositories/ticket_repository.dart';

class TicketProvider extends ChangeNotifier {
  final TicketRepository _ticketRepository;

  List<Ticket> _tickets = [];
  Ticket? _selectedTicket;
  bool _isLoading = false;
  String? _error;

  TicketProvider(this._ticketRepository);

  List<Ticket> get tickets => _tickets;
  Ticket? get selectedTicket => _selectedTicket;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchTickets({String? assignedToId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _ticketRepository.getTickets(
        assignedToId: assignedToId,
      );
      _tickets = data
          .map((e) => Ticket.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      _error = e.response?.data?['message'] as String? ??
          'Failed to load tickets';
    } catch (_) {
      _error = 'An unexpected error occurred';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchTicket(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _ticketRepository.getTicketById(id);
      _selectedTicket = Ticket.fromJson(data);
      final index = _tickets.indexWhere((t) => t.id == id);
      if (index != -1) {
        _tickets[index] = _selectedTicket!;
      }
    } on DioException catch (e) {
      _error = e.response?.data?['message'] as String? ??
          'Failed to load ticket';
    } catch (_) {
      _error = 'An unexpected error occurred';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> createTicket({
    required String title,
    required String description,
    required String priority,
    required String category,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _ticketRepository.createTicket(
        title: title,
        description: description,
        priority: priority,
        category: category,
      );
      final ticket = Ticket.fromJson(data);
      _tickets.insert(0, ticket);
      _selectedTicket = ticket;
    } on DioException catch (e) {
      _error = e.response?.data?['message'] as String? ??
          'Failed to create ticket';
    } catch (_) {
      _error = 'An unexpected error occurred';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> updateStatus({
    required String ticketId,
    required String status,
  }) async {
    _error = null;
    notifyListeners();

    try {
      final data = await _ticketRepository.updateStatus(
        ticketId: ticketId,
        status: status,
      );
      _selectedTicket = Ticket.fromJson(data);
      final index = _tickets.indexWhere((t) => t.id == ticketId);
      if (index != -1) {
        _tickets[index] = _selectedTicket!;
      }
      return true;
    } on DioException catch (e) {
      _error = e.response?.data?['message'] as String? ??
          'Failed to update status';
      return false;
    } catch (_) {
      _error = 'An unexpected error occurred';
      return false;
    }
  }

  Future<bool> assignTicket({
    required String ticketId,
    required String assignedToId,
  }) async {
    _error = null;
    notifyListeners();

    try {
      final data = await _ticketRepository.assignTicket(
        ticketId: ticketId,
        assignedToId: assignedToId,
      );
      _selectedTicket = Ticket.fromJson(data);
      final index = _tickets.indexWhere((t) => t.id == ticketId);
      if (index != -1) {
        _tickets[index] = _selectedTicket!;
      }
      return true;
    } on DioException catch (e) {
      _error = e.response?.data?['message'] as String? ??
          'Failed to assign ticket';
      return false;
    } catch (_) {
      _error = 'An unexpected error occurred';
      return false;
    }
  }

  Future<void> addComment({
    required String ticketId,
    required String content,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _ticketRepository.addComment(
        ticketId: ticketId,
        message: content,
      );
      final comment = Comment.fromJson(data);
      if (_selectedTicket?.id == ticketId) {
        final updatedComments = [...?_selectedTicket!.comments, comment];
        _selectedTicket = Ticket(
          id: _selectedTicket!.id,
          ticketNumber: _selectedTicket!.ticketNumber,
          title: _selectedTicket!.title,
          description: _selectedTicket!.description,
          status: _selectedTicket!.status,
          priority: _selectedTicket!.priority,
          category: _selectedTicket!.category,
          createdBy: _selectedTicket!.createdBy,
          assignedTo: _selectedTicket!.assignedTo,
          comments: updatedComments,
          attachments: _selectedTicket!.attachments,
          createdAt: _selectedTicket!.createdAt,
          updatedAt: _selectedTicket!.updatedAt,
        );
      }
    } on DioException catch (e) {
      _error = e.response?.data?['message'] as String? ??
          'Failed to add comment';
    } catch (_) {
      _error = 'An unexpected error occurred';
    }

    _isLoading = false;
    notifyListeners();
  }
}

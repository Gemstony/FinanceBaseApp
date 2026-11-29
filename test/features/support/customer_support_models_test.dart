import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/features/support/data/customer_support_models.dart';

void main() {
  test('decodes the owned ticket thread and attachment metadata', () {
    final ticket = CustomerSupportTicket.fromJson({
      'id': 7,
      'ticket_number': 'SUP-ABC123',
      'subject': 'Account help',
      'category': 'account',
      'status': 'waiting_customer',
      'updated_at': '2026-11-30T10:00:00Z',
      'messages': [
        {
          'id': 18,
          'from_customer': false,
          'message': 'Please attach a clearer image.',
          'attachment_name': 'instructions.pdf',
          'attachment_url': '/support/7/18',
          'created_at': '2026-11-30T10:00:00Z',
        },
      ],
    });

    expect(ticket.ticketNumber, 'SUP-ABC123');
    expect(ticket.status, 'waiting_customer');
    expect(ticket.messages.single.fromCustomer, isFalse);
    expect(ticket.messages.single.attachmentName, 'instructions.pdf');
  });
}

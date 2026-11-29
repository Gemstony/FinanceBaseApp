import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/widgets/app_error_state.dart';
import '../data/customer_support_api.dart';
import '../data/customer_support_models.dart';

class SupportTicketsPage extends StatefulWidget {
  const SupportTicketsPage({required this.api, super.key});
  final CustomerSupportApi api;

  @override
  State<SupportTicketsPage> createState() => _SupportTicketsPageState();
}

class _SupportTicketsPageState extends State<SupportTicketsPage> {
  late Future<List<CustomerSupportTicket>> _tickets;
  final _subject = TextEditingController();
  final _message = TextEditingController();
  String _category = 'account';
  bool _sending = false;
  PlatformFile? _attachment;

  Future<void> _pickAttachment() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (mounted && result.isNotEmpty) {
      setState(() => _attachment = result.first);
    }
  }

  @override
  void initState() {
    super.initState();
    _tickets = widget.api.getTickets();
  }

  @override
  void dispose() {
    _subject.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _reloadTickets() async {
    final tickets = widget.api.getTickets();
    setState(() {
      _tickets = tickets;
    });
    await tickets;
  }

  Future<void> _create() async {
    if (_subject.text.trim().length < 4 || _message.text.trim().length < 5) {
      return;
    }
    setState(() => _sending = true);
    try {
      await widget.api.createTicket(
        subject: _subject.text.trim(),
        category: _category,
        message: _message.text.trim(),
        attachment: _attachment,
      );
      _subject.clear();
      _message.clear();
      _attachment = null;
      await _reloadTickets();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$error')));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const LocalizedText('Contact support')),
    body: RefreshIndicator(
      onRefresh: _reloadTickets,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            AppStrings.of(context).text('New support request'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _subject,
            decoration: InputDecoration(
              labelText: AppStrings.of(context).text('Subject'),
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: InputDecoration(
              labelText: AppStrings.of(context).text('Category'),
            ),
            items:
                const [
                      'account',
                      'loan',
                      'savings',
                      'payment',
                      'documents',
                      'other',
                    ]
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text(value.replaceAll('_', ' ')),
                      ),
                    )
                    .toList(),
            onChanged: (value) => setState(() => _category = value ?? 'other'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _message,
            minLines: 3,
            maxLines: 6,
            decoration: InputDecoration(
              labelText: AppStrings.of(context).text('How can we help?'),
            ),
          ),
          TextButton.icon(
            onPressed: _pickAttachment,
            icon: const Icon(Icons.attach_file),
            label: Text(
              _attachment?.name ??
                  AppStrings.of(context).text('Attach a file (optional)'),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _sending ? null : _create,
            child: Text(
              AppStrings.of(context)
                  .text(_sending ? 'Sending...' : 'Send request'),
            ),
          ),
          const Divider(height: 32),
          Text(
            AppStrings.of(context).text('Your support requests'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          FutureBuilder<List<CustomerSupportTicket>>(
            future: _tickets,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return AppErrorState(
                  message: 'Unable to load support requests.',
                );
              }
              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.data!.isEmpty) {
                return const LocalizedText('No support requests yet.');
              }
              return Column(
                children: [
                  for (final ticket in snapshot.data!)
                    Card(
                      child: ListTile(
                        title: Text(ticket.subject),
                        subtitle: Text(
                          '${ticket.ticketNumber} · ${ticket.status.replaceAll('_', ' ')}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/support/${ticket.id}'),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    ),
  );
}

class SupportTicketPage extends StatefulWidget {
  const SupportTicketPage({
    required this.api,
    required this.ticketId,
    super.key,
  });
  final CustomerSupportApi api;
  final int ticketId;

  @override
  State<SupportTicketPage> createState() => _SupportTicketPageState();
}

class _SupportTicketPageState extends State<SupportTicketPage> {
  late Future<CustomerSupportTicket> _ticket;
  final _reply = TextEditingController();
  bool _sending = false;
  PlatformFile? _attachment;

  @override
  void initState() {
    super.initState();
    _ticket = widget.api.getTicket(widget.ticketId);
  }

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_reply.text.trim().length < 2) return;
    setState(() => _sending = true);
    try {
      await widget.api.reply(
        ticketId: widget.ticketId,
        message: _reply.text.trim(),
        attachment: _attachment,
      );
      _reply.clear();
      _attachment = null;
      setState(() => _ticket = widget.api.getTicket(widget.ticketId));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$error')));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const LocalizedText('Support conversation')),
    body: FutureBuilder<CustomerSupportTicket>(
      future: _ticket,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return AppErrorState(message: 'Unable to load this support request.');
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final ticket = snapshot.data!;
        return Column(
          children: [
            ListTile(
              title: Text(ticket.subject),
              subtitle: Text('${ticket.ticketNumber} · ${ticket.status}'),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final item in ticket.messages)
                    Align(
                      alignment: item.fromCustomer
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.message),
                              if (item.attachmentName != null)
                                TextButton.icon(
                                  onPressed: () => widget.api.saveAttachment(
                                    ticketId: widget.ticketId,
                                    messageId: item.id,
                                    fileName: item.attachmentName!,
                                  ),
                                  icon: const Icon(Icons.download),
                                  label: Text(item.attachmentName!),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (ticket.status != 'closed')
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _reply,
                          decoration: InputDecoration(
                            labelText: AppStrings.of(context).text('Reply'),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: AppStrings.of(context).text('Attach file'),
                        onPressed: _sending
                            ? null
                            : () async {
                                final result = await FilePicker.pickFiles(
                                  type: FileType.custom,
                                  allowedExtensions: const [
                                    'pdf',
                                    'jpg',
                                    'jpeg',
                                    'png',
                                  ],
                                );
                                if (mounted && result.isNotEmpty) {
                                  setState(() => _attachment = result.first);
                                }
                              },
                        icon: const Icon(Icons.attach_file),
                      ),
                      IconButton(
                        onPressed: _sending ? null : _send,
                        icon: const Icon(Icons.send),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

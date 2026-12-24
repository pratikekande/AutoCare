import 'package:flutter/material.dart';
import '../blocs/common.dart';
import '../services/api_service.dart';
import 'confirm_dialog.dart';

class SendInvoiceButton extends StatefulWidget {
  const SendInvoiceButton({super.key, required this.serviceId});

  final int serviceId;

  @override
  State<SendInvoiceButton> createState() => _SendInvoiceButtonState();
}

class _SendInvoiceButtonState extends State<SendInvoiceButton> {
  bool _sending = false;

  Future<void> _send() async {
    final ok = await showConfirmDialog(context,
        title: 'Send invoice',
        message: 'Email this invoice to the customer?',
        confirmLabel: 'Send');
    if (!ok || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sending = true);
    String result;
    try {
      result = await ApiService.instance.sendInvoice(widget.serviceId);
    } catch (e) {
      result = errorText(e);
    }
    messenger.showSnackBar(SnackBar(content: Text(result)));
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: 'Email invoice',
        icon: _sending
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.email_outlined),
        onPressed: _sending ? null : _send,
      );
}

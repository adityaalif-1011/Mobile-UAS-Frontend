import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../providers/ticket_provider.dart';
import '../../../repositories/ticket_repository.dart';

class CreateTicketScreen extends StatefulWidget {
  const CreateTicketScreen({super.key});

  @override
  State<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends State<CreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _category = 'OTHER';
  String _priority = 'MEDIUM';

  XFile? _selectedImage;
  bool _isSubmitting = false;

  static const _categories = [
    'NETWORK',
    'HARDWARE',
    'SOFTWARE',
    'OTHER',
  ];

  static const _priorities = ['LOW', 'MEDIUM', 'HIGH', 'CRITICAL'];

  String _displayCategory(String value) {
    return value.isNotEmpty ? '${value[0]}${value.substring(1).toLowerCase()}' : value;
  }

  String _displayPriority(String value) {
    return value.isNotEmpty ? '${value[0]}${value.substring(1).toLowerCase()}' : value;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage({required bool fromCamera}) async {
    final picker = ImagePicker();
    final source = fromCamera ? ImageSource.camera : ImageSource.gallery;
    final file = await picker.pickImage(source: source);
    if (file != null) {
      setState(() => _selectedImage = file);
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(fromCamera: true);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(fromCamera: false);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final provider = context.read<TicketProvider>();
    await provider.createTicket(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      priority: _priority,
      category: _category,
    );
    if (!mounted) return;

    if (provider.error != null) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error!)),
      );
      return;
    }

    // Upload attachment if selected
    if (_selectedImage != null && provider.selectedTicket != null) {
      try {
        final ticketId = provider.selectedTicket!.id;
        final repo = TicketRepository();
        await repo.uploadAttachment(
          ticketId: ticketId,
          filePath: _selectedImage!.path,
          fileName: _selectedImage!.name,
        );
      } catch (_) {
        // Ignore upload errors — ticket was created
      }
    }

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ticket created successfully')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TicketProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Create Ticket')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                ),
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Title is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  alignLabelWithHint: true,
                ),
                maxLines: 5,
                textInputAction: TextInputAction.newline,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Description is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                ),
                items: _categories
                    .map((c) => DropdownMenuItem(
                        value: c, child: Text(_displayCategory(c))))
                    .toList(),
                onChanged: (value) => setState(() => _category = value!),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _priority,
                decoration: const InputDecoration(
                  labelText: 'Priority',
                ),
                items: _priorities
                    .map(
                      (p) => DropdownMenuItem(
                        value: p,
                        child: Text(_displayPriority(p)),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _priority = value!),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _showImagePickerOptions,
                icon: const Icon(Icons.image_outlined, size: 18),
                label: Text(
                  _selectedImage != null
                      ? _selectedImage!.name
                      : 'Add Image (optional)',
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: provider.isLoading || _isSubmitting ? null : _submit,
                child: provider.isLoading || _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Submit'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:my_adkar/features/adkar/domain/entities/zekr.dart';

/// Page allowing the user to add a new custom Zekr.
class AddZekrPage extends StatefulWidget {
  const AddZekrPage({super.key});

  @override
  State<AddZekrPage> createState() => _AddZekrPageState();
}

class _AddZekrPageState extends State<AddZekrPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _zekrController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _referenceController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Zekr'),
        centerTitle: true,
        elevation: 8,
        backgroundColor: theme.colorScheme.surface,
        shadowColor: theme.colorScheme.primary.withOpacity(0.12),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(18)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          child: Material(
            elevation: 10,
            borderRadius: BorderRadius.circular(20),
            color: theme.colorScheme.surface,
            shadowColor: theme.colorScheme.primary.withOpacity(0.10),
            child: Padding(
              padding: const EdgeInsets.all(22.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Enter your custom Zekr',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _zekrController,
                      decoration: InputDecoration(
                        labelText: 'Zekr',
                        filled: true,
                        fillColor: theme.colorScheme.primary.withOpacity(0.04),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon: const Icon(Icons.edit_note_rounded),
                      ),
                      maxLines: 4,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter the Zekr';
                        }
                        return null;
                      },
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        labelText: 'Description',
                        filled: true,
                        fillColor: theme.colorScheme.primary.withOpacity(0.03),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon: const Icon(Icons.description_outlined),
                      ),
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _referenceController,
                      decoration: InputDecoration(
                        labelText: 'Reference',
                        filled: true,
                        fillColor: theme.colorScheme.primary.withOpacity(0.03),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon: const Icon(Icons.bookmark_border),
                      ),
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 28),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.add_circle_outline),
                      style: ElevatedButton.styleFrom(
                        elevation: 6,
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: theme.colorScheme.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          final newZekr = Zekr(
                            id: const Uuid().v4(),
                            description: _descriptionController.text,
                            reference: _referenceController.text,
                            zekrText: _zekrController.text,
                            isCustom: true,
                          );
                          Navigator.pop(context, newZekr);
                        }
                      },
                      label: const Text('Add Zekr'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

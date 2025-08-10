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
    return Scaffold(
      appBar: AppBar(title: const Text('Add Zekr'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Enter your custom Zekr',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _zekrController,
                    decoration: const InputDecoration(labelText: 'Zekr'),
                    maxLines: 4,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter the Zekr';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _referenceController,
                    decoration: const InputDecoration(labelText: 'Reference'),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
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
                    child: const Text('Add Zekr'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

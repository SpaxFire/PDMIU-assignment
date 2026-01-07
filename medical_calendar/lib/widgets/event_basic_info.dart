import 'package:flutter/material.dart';

class EventBasicInfo extends StatelessWidget {
  final TextEditingController titleController;
  final TextEditingController descriptionController;

  const EventBasicInfo({super.key, required this.titleController, required this.descriptionController});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          controller: titleController,
          decoration: const InputDecoration(labelText: 'Titolo'),
          validator: (v) => v == null || v.isEmpty ? 'Richiesto' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: descriptionController,
          decoration: const InputDecoration(labelText: 'Descrizione', alignLabelWithHint: true),
          maxLines: 5,
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Dialog for creating/editing deck
class DeckDialog extends StatefulWidget {
  final bool isEdit;
  final String? initialName;
  final String? initialDescription;

  const DeckDialog({
    super.key,
    required this.isEdit,
    this.initialName,
    this.initialDescription,
  });

  @override
  State<DeckDialog> createState() => _DeckDialogState();
}

class _DeckDialogState extends State<DeckDialog> {
  late TextEditingController nameController;
  late TextEditingController descriptionController;
  late FocusNode nameFocus;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.initialName ?? '');
    descriptionController =
        TextEditingController(text: widget.initialDescription ?? '');
    nameFocus = FocusNode();

    // Request focus after widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      nameFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    nameFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.isEdit ? 'edit_deck'.tr : 'create_deck'.tr),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              focusNode: nameFocus,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'deck_name'.tr,
                hintText: 'example_deck_name'.tr,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descriptionController,
              maxLines: 2,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: 'description_optional'.tr,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, null),
          child: Text('cancel'.tr),
        ),
        ElevatedButton(
          onPressed: () {
            if (nameController.text.isNotEmpty) {
              Navigator.pop(context, {
                'name': nameController.text.trim(),
                'description': descriptionController.text.trim(),
              });
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('enter_deck_name'.tr)),
              );
            }
          },
          child: Text(widget.isEdit ? 'save'.tr : 'create'.tr),
        ),
      ],
    );
  }
}

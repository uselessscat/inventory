import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory/gen/strings.g.dart';
import 'package:inventory/presentation/create_inventory/create_inventory_controller.dart';

class CreateInventoryPage extends ConsumerStatefulWidget {
  const CreateInventoryPage({super.key});

  @override
  ConsumerState<CreateInventoryPage> createState() => _CreateInventoryPageState();
}

class _CreateInventoryPageState extends ConsumerState<CreateInventoryPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.t.inventory.createDialog.title)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: context.t.inventory.fields.nameLabel,
                hintText: context.t.inventory.fields.nameHint,
              ),
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return context.t.inventory.createDialog.nameRequired;
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: context.t.inventory.fields.descriptionLabel,
                hintText: context.t.inventory.fields.descriptionHint,
              ),
              minLines: 2,
              maxLines: 4,
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: _isSaving ? null : () => context.pop(), child: Text(context.t.common.cancel)),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _isSaving ? null : _submit,
                child: _isSaving
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(context.t.common.save),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await ref
          .read(createInventoryControllerProvider.notifier)
          .create(name: _nameController.text, description: _descriptionController.text);
      if (mounted) {
        context.pop();
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.t.inventory.createDialog.createError(details: error.toString()))));
      setState(() {
        _isSaving = false;
      });
    }
  }
}

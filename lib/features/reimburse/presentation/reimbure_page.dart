import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:reimbursement_form_app/core/constants/app_constants.dart';
import 'package:reimbursement_form_app/core/di/app_dependencies.dart';
import 'package:reimbursement_form_app/features/reimburse/data/reimburse_model.dart';

class ReimbursePage extends StatefulWidget {
  const ReimbursePage({super.key});

  @override
  State<ReimbursePage> createState() => _ReimbursePageState();
}

class _ReimbursePageState extends State<ReimbursePage> {
  final _formKey = GlobalKey<FormState>();
  final _placeController = TextEditingController();
  final _costController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _date;
  bool _saving = false;

  @override
  void dispose() {
    _placeController.dispose();
    _costController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (_date == null) {
      _showMessage('Tanggal reimbursement wajib dipilih.');
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    final cost = int.parse(
      _costController.text.replaceAll(RegExp(r'[^0-9]'), ''),
    );
    try {
      final status = await AppDependencies.reimbursementSubmitService.submit(
        date: _date!,
        placeName: _placeController.text,
        totalCost: cost,
        notes: _notesController.text,
      );
      if (!mounted) return;
      _showMessage(
        status == SyncStatus.synced
            ? 'Reimbursement berhasil dikirim.'
            : 'Data tersimpan dan akan disinkronkan otomatis.',
      );
      _placeController.clear();
      _costController.clear();
      _notesController.clear();
      setState(() => _date = null);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 32,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Row(
          children: [
            const Text(
              'Meal Reimbursement',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ],
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xffdddddd)),
              ),
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Icon(Icons.playlist_add_check, color: primaryOrange),
                        SizedBox(width: 12),
                        Text(
                          'Expense Details',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _FieldLabel('REIMBURSEMENT DATE *'),
                        const SizedBox(height: 10),
                        InkWell(
                          onTap: _pickDate,
                          borderRadius: BorderRadius.circular(16),
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              suffixIcon: Icon(
                                Icons.calendar_today,
                                color: Colors.white,
                              ),
                            ),
                            child: Text(
                              _date == null ? 'mm/dd/yyyy' : _dateText(_date!),
                              style: TextStyle(
                                fontSize: 18,
                                color: _date == null
                                    ? darkGrey
                                    : const Color(0xff252525),
                              ),
                            ),
                          ),
                        ),
                        const _SectionDivider(),
                        const _FieldLabel('RESTAURANT / PLACE NAME *'),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _placeController,
                          decoration: const InputDecoration(
                            hintText: 'e.g. Sushi Tei, Grand Indonesia',
                          ),
                          validator: (value) =>
                              (value == null || value.trim().length < 2)
                              ? 'Nama tempat minimal 2 karakter'
                              : null,
                        ),
                        const _SectionDivider(),
                        const _FieldLabel('TOTAL COST (IDR) *'),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _costController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: const InputDecoration(
                            prefixText: 'Rp  ',
                            hintText: '0',
                          ),
                          validator: (value) {
                            final parsed = int.tryParse((value ?? ''));
                            if (parsed == null || parsed <= 0) {
                              return 'Total biaya wajib lebih dari 0';
                            }
                            return null;
                          },
                        ),
                        const _SectionDivider(),
                        const _FieldLabel('NOTES (OPTIONAL)'),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _notesController,
                          minLines: 4,
                          maxLines: 6,
                          decoration: const InputDecoration(
                            hintText: 'Add any additional notes...',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: primaryOrange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save),
              label: Text(
                _saving ? 'Saving...' : 'Save Reimbursement',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: darkGrey,
        fontWeight: FontWeight.w900,
        letterSpacing: .4,
      ),
    );
  }
}

class _SectionDivider extends StatelessWidget {
  const _SectionDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 22),
      child: Divider(color: Color(0xffdddddd), height: 1),
    );
  }
}

String _dateText(DateTime date) {
  return '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}';
}

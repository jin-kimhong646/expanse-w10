import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/expense.dart';

class ExpenseForm extends StatefulWidget {
  const ExpenseForm({super.key, required this.onCreate});
  final void Function(Expense) onCreate;

  @override
  State<ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends State<ExpenseForm> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  Category _category = Category.work;
  DateTime? _date;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void onCreate() {
    final String title = _titleController.text;
    final double amount = double.tryParse(_amountController.text) ?? 0;
    final Category category = _category;
    final DateTime date = _date ?? DateTime.now();

    final Expense newExpense = Expense(
      title: title,
      amount: amount,
      date: date,
      category: category,
    );

    widget.onCreate(newExpense);
    Navigator.pop(context);
  }

  void changeCategory(Category value) {
    setState(() {
      _category = value;
    });
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _date = picked;
      });
    }
  }

  void onCancel() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: "Title"),
            maxLength: 50,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,2}'),
                    ),
                  ],
                  decoration: const InputDecoration(
                    labelText: "Amount",
                    prefixText: "\$ ",
                  ),
                  maxLength: 12,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                _date == null
                    ? "Not yet selected"
                    : "${_date!.day}/${_date!.month}/${_date!.year}",
              ),
              IconButton(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today),
              ),
            ],
          ),
          const SizedBox(height: 20),

          Expanded(
            flex: 1,
            child: DropdownButton<Category>(
              value: _category,
              items: Category.values.map((c) {
                return DropdownMenuItem<Category>(
                  value: c,
                  child: Text(c.name.toUpperCase()),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) changeCategory(value);
              },
            ),
          ),
          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: onCancel,
                  child: const Text("Cancel"),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: onCreate,
                  child: const Text("Create"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
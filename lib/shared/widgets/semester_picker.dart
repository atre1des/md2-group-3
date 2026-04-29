import 'package:flutter/material.dart';

/// Semester picker: season dropdown + year dropdown → "Spring 2026"
class SemesterPicker extends StatefulWidget {
  const SemesterPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final String? value;
  final ValueChanged<String?> onChanged;

  static const seasons = ['Spring', 'Summer', 'Fall', 'Winter'];
  static final int _currentYear = DateTime.now().year;
  static final List<int> years =
      List.generate(_currentYear - 2019, (i) => _currentYear - i);

  @override
  State<SemesterPicker> createState() => _SemesterPickerState();
}

class _SemesterPickerState extends State<SemesterPicker> {
  String? _season;
  int? _year;

  void _notify() {
    if (_season != null && _year != null) {
      widget.onChanged('$_season $_year');
    } else {
      widget.onChanged(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<String>(
            value: _season,
            decoration: const InputDecoration(
              labelText: 'Season',
              prefixIcon: Icon(Icons.wb_sunny_outlined),
              border: OutlineInputBorder(),
              isDense: true,
            ),
            items: SemesterPicker.seasons
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (v) {
              setState(() => _season = v);
              _notify();
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DropdownButtonFormField<int>(
            value: _year,
            decoration: const InputDecoration(
              labelText: 'Year',
              prefixIcon: Icon(Icons.calendar_today_outlined),
              border: OutlineInputBorder(),
              isDense: true,
            ),
            items: SemesterPicker.years
                .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                .toList(),
            onChanged: (v) {
              setState(() => _year = v);
              _notify();
            },
          ),
        ),
      ],
    );
  }
}

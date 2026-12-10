import 'package:flutter/material.dart';

class GpaWhatIfScreen extends StatefulWidget {
  const GpaWhatIfScreen({super.key});

  @override
  State<GpaWhatIfScreen> createState() => _GpaWhatIfScreenState();
}

class _GpaWhatIfScreenState extends State<GpaWhatIfScreen> {
  final _grades = <double>[3, 3, 3];
  final _credits = <double>[3, 3, 3];

  @override
  void dispose() {
    super.dispose();
  }

  double get _gpa {
    var credits = 0.0;
    var points = 0.0;
    for (var index = 0; index < _grades.length; index++) {
      credits += _credits[index];
      points += _credits[index] * _grades[index];
    }
    return credits == 0 ? 0 : points / credits;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('GPA Prediction')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Simulation only. Predicted grades are not saved as official academic records.'),
            ),
          ),
          const SizedBox(height: 12),
          ...List.generate(_grades.length, (index) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        initialValue: _grades[index].toStringAsFixed(1),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(labelText: 'Grade point - course ${index + 1}'),
                        onChanged: (value) {
                          final parsed = double.tryParse(value);
                          if (parsed != null && parsed >= 0) {
                            setState(() => _grades[index] = parsed);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 90,
                      child: TextFormField(
                        initialValue: _credits[index].toStringAsFixed(0),
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Credits'),
                        onChanged: (value) {
                          final parsed = double.tryParse(value);
                          if (parsed != null && parsed > 0) {
                            setState(() => _credits[index] = parsed);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Predicted GPA'),
                  Text(
                    _gpa.toStringAsFixed(2),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

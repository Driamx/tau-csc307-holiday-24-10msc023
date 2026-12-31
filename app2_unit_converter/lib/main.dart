import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const SmartUtilityApp());
}

class SmartUtilityApp extends StatelessWidget {
  const SmartUtilityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Unit & CGPA Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F766E),
          primary: const Color(0xFF0F766E),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F7F9),
      ),
      home: const UtilityDashboard(),
    );
  }
}

class UtilityDashboard extends StatefulWidget {
  const UtilityDashboard({super.key});

  @override
  State<UtilityDashboard> createState() => _UtilityDashboardState();
}

class _UtilityDashboardState extends State<UtilityDashboard> {
  static const Color primaryTeal = Color(0xFF0F766E);
  static const Color darkSlate = Color(0xFF0F172A);
  static const Color mutedSlate = Color(0xFF64748B);
  static const Color borderLight = Color(0xFFE2E8F0);

  int _activeTab = 0; // 0 = Unit Converter, 1 = CGPA Calculator

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: borderLight, height: 1),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: primaryTeal,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.calculate_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Smart Utility Suite',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: darkSlate,
                  ),
                ),
                Text(
                  'Unit Converter & CGPA Calculator',
                  style: TextStyle(fontSize: 11, color: mutedSlate),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Modern Segmented Tab Switcher
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: borderLight),
                  ),
                  child: Row(
                    children: [
                      _tabButton(0, Icons.swap_horiz_rounded, 'Unit Converter'),
                      const SizedBox(width: 6),
                      _tabButton(1, Icons.school_rounded, 'CGPA Calculator'),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: _activeTab == 0
                      ? const UnitConverterView(key: ValueKey('unit'))
                      : const CgpaCalculatorView(key: ValueKey('cgpa')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabButton(int index, IconData icon, String label) {
    final selected = _activeTab == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _activeTab = index),
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? primaryTeal : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? Colors.white : mutedSlate,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : mutedSlate,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ======================= TAB 1: UNIT CONVERTER =======================
class UnitConverterView extends StatefulWidget {
  const UnitConverterView({super.key});

  @override
  State<UnitConverterView> createState() => _UnitConverterViewState();
}

class _UnitConverterViewState extends State<UnitConverterView> {
  static const Color primaryTeal = Color(0xFF0F766E);
  static const Color darkSlate = Color(0xFF0F172A);
  static const Color mutedSlate = Color(0xFF64748B);
  static const Color borderLight = Color(0xFFE2E8F0);

  String _category = 'Temperature';
  late String _fromUnit;
  late String _toUnit;
  final TextEditingController _inputCtrl = TextEditingController(text: '100');

  final Map<String, List<String>> _unitsByCategory = {
    'Temperature': ['Celsius (°C)', 'Fahrenheit (°F)', 'Kelvin (K)'],
    'Length': ['Meters (m)', 'Kilometers (km)', 'Feet (ft)', 'Miles (mi)'],
    'Weight': ['Kilograms (kg)', 'Grams (g)', 'Pounds (lb)', 'Ounces (oz)'],
  };

  @override
  void initState() {
    super.initState();
    _fromUnit = _unitsByCategory[_category]![0];
    _toUnit = _unitsByCategory[_category]![1];
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  void _selectCategory(String cat) {
    setState(() {
      _category = cat;
      _fromUnit = _unitsByCategory[cat]![0];
      _toUnit = _unitsByCategory[cat]![1];
    });
  }

  void _swapUnits() {
    setState(() {
      final temp = _fromUnit;
      _fromUnit = _toUnit;
      _toUnit = temp;
    });
  }

  double? _convert(double value) {
    if (_fromUnit == _toUnit) return value;

    if (_category == 'Temperature') {
      double celsius;
      if (_fromUnit.startsWith('Celsius')) {
        celsius = value;
      } else if (_fromUnit.startsWith('Fahrenheit')) {
        celsius = (value - 32) * 5 / 9;
      } else {
        celsius = value - 273.15;
      }
      if (_toUnit.startsWith('Celsius')) return celsius;
      if (_toUnit.startsWith('Fahrenheit')) return (celsius * 9 / 5) + 32;
      return celsius + 273.15;
    }

    if (_category == 'Length') {
      final toMeters = {
        'Meters (m)': 1.0,
        'Kilometers (km)': 1000.0,
        'Feet (ft)': 0.3048,
        'Miles (mi)': 1609.344,
      };
      return (value * toMeters[_fromUnit]!) / toMeters[_toUnit]!;
    }

    final toKg = {
      'Kilograms (kg)': 1.0,
      'Grams (g)': 0.001,
      'Pounds (lb)': 0.45359237,
      'Ounces (oz)': 0.02834952,
    };
    return (value * toKg[_fromUnit]!) / toKg[_toUnit]!;
  }

  @override
  Widget build(BuildContext context) {
    final parsed = double.tryParse(_inputCtrl.text.trim());
    final result = parsed != null ? _convert(parsed) : null;
    final units = _unitsByCategory[_category]!;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category Chips
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _unitsByCategory.keys.map((cat) {
              final selected = cat == _category;
              return ChoiceChip(
                label: Text(cat),
                selected: selected,
                onSelected: (_) => _selectCategory(cat),
                selectedColor: const Color(0xFFCCFBF1),
                backgroundColor: const Color(0xFFF8FAFC),
                labelStyle: TextStyle(
                  color: selected ? primaryTeal : mutedSlate,
                  fontWeight: FontWeight.w600,
                ),
                side: BorderSide(
                  color: selected ? primaryTeal : borderLight,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 22),

          // Input Value
          const Text(
            'Enter Value',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: mutedSlate),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _inputCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
            onChanged: (_) => setState(() {}),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: darkSlate),
            decoration: InputDecoration(
              hintText: '0.00',
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: borderLight),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: borderLight),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: primaryTeal, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // From -> Swap -> To
          Row(
            children: [
              Expanded(
                child: _unitDropdown('From', _fromUnit, units, (v) {
                  if (v != null) setState(() => _fromUnit = v);
                }),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 22, left: 10, right: 10),
                child: IconButton.filledTonal(
                  onPressed: _swapUnits,
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFCCFBF1),
                    foregroundColor: primaryTeal,
                  ),
                  icon: const Icon(Icons.swap_horiz_rounded),
                ),
              ),
              Expanded(
                child: _unitDropdown('To', _toUnit, units, (v) {
                  if (v != null) setState(() => _toUnit = v);
                }),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Result Hero Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [Color(0xFF0F766E), Color(0xFF115E59)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CONVERTED RESULT',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  result == null
                      ? 'Enter a valid number'
                      : '${result.toStringAsFixed(result.abs() >= 100 ? 2 : 4)} $_toUnit',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (parsed != null && result != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    '$parsed $_fromUnit  =  ${result.toStringAsFixed(2)} $_toUnit',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _unitDropdown(
    String label,
    String value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: mutedSlate),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderLight),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              items: items
                  .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}

// ======================= TAB 2: CGPA CALCULATOR =======================
class CourseRow {
  final TextEditingController codeCtrl;
  final TextEditingController unitsCtrl;
  String grade;

  CourseRow({String code = '', String units = '3', this.grade = 'A'})
      : codeCtrl = TextEditingController(text: code),
        unitsCtrl = TextEditingController(text: units);

  void dispose() {
    codeCtrl.dispose();
    unitsCtrl.dispose();
  }
}

class CgpaCalculatorView extends StatefulWidget {
  const CgpaCalculatorView({super.key});

  @override
  State<CgpaCalculatorView> createState() => _CgpaCalculatorViewState();
}

class _CgpaCalculatorViewState extends State<CgpaCalculatorView> {
  static const Color primaryTeal = Color(0xFF0F766E);
  static const Color darkSlate = Color(0xFF0F172A);
  static const Color mutedSlate = Color(0xFF64748B);
  static const Color borderLight = Color(0xFFE2E8F0);

  static const Map<String, double> _gradePoints = {
    'A': 5.0,
    'B': 4.0,
    'C': 3.0,
    'D': 2.0,
    'E': 1.0,
    'F': 0.0,
  };

  final List<CourseRow> _courses = [
    CourseRow(code: 'CSC 307', units: '3', grade: 'A'),
    CourseRow(code: 'CSC 301', units: '3', grade: 'A'),
    CourseRow(code: 'MTH 305', units: '3', grade: 'B'),
  ];

  @override
  void dispose() {
    for (final c in _courses) {
      c.dispose();
    }
    super.dispose();
  }

  void _addCourse() {
    setState(() => _courses.add(CourseRow(units: '3', grade: 'A')));
  }

  void _removeCourse(int index) {
    if (_courses.length <= 1) return;
    setState(() {
      _courses[index].dispose();
      _courses.removeAt(index);
    });
  }

  String _classification(double gpa) {
    if (gpa >= 4.5) return 'First Class';
    if (gpa >= 3.5) return 'Second Class Upper';
    if (gpa >= 2.4) return 'Second Class Lower';
    if (gpa >= 1.5) return 'Third Class';
    return 'Pass / Probation';
  }

  @override
  Widget build(BuildContext context) {
    int totalUnits = 0;
    double totalPoints = 0;

    for (final row in _courses) {
      final units = int.tryParse(row.unitsCtrl.text.trim()) ?? 0;
      final gp = _gradePoints[row.grade] ?? 0;
      if (units > 0) {
        totalUnits += units;
        totalPoints += units * gp;
      }
    }
    final cgpa = totalUnits > 0 ? totalPoints / totalUnits : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Live CGPA Summary Banner
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: [Color(0xFF0F172A), Color(0xFF0F766E)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'CURRENT CGPA (5.0 SCALE)',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      cgpa.toStringAsFixed(2),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _classification(cgpa),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _statPill('Total Units', '$totalUnits'),
                  const SizedBox(height: 10),
                  _statPill('Quality Points', totalPoints.toStringAsFixed(1)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Courses Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Courses',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: darkSlate,
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: _addCourse,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add Course'),
                    style: FilledButton.styleFrom(
                      backgroundColor: primaryTeal,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...List.generate(_courses.length, (i) {
                final row = _courses[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: row.codeCtrl,
                          decoration: _fieldDeco('Course Code'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: row.unitsCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          onChanged: (_) => setState(() {}),
                          decoration: _fieldDeco('Units'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: borderLight),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: row.grade,
                              isExpanded: true,
                              items: _gradePoints.keys
                                  .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => row.grade = val);
                              },
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _courses.length > 1 ? () => _removeCourse(i) : null,
                        icon: const Icon(Icons.delete_outline, color: mutedSlate),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _statPill(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _fieldDeco(String label) => InputDecoration(
        labelText: label,
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: primaryTeal),
        ),
      );
}
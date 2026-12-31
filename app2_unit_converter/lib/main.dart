import 'package:material_ui/material_ui.dart';

void main() => runApp(const App2());

class App2 extends StatelessWidget {
  const App2({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Converter & CGPA',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF3949AB),
        scaffoldBackgroundColor: const Color(0xFFF4F6FB),
      ),
      home: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: const Text(
              'Unit Converter & CGPA',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            bottom: const TabBar(
              indicatorWeight: 3,
              tabs: [
                Tab(icon: Icon(Icons.swap_horiz_rounded), text: 'Converter'),
                Tab(icon: Icon(Icons.school_rounded), text: 'CGPA'),
              ],
            ),
          ),
         body: Center(
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 600),
    child: const TabBarView(
      children: [
        UnitConverterTab(),
        CgpaCalculatorTab(),
      ],
    ),
  ),
),
        ),
      ),
    );
  }
}

// ---------------- TAB 1: UNIT CONVERTER ----------------
class UnitConverterTab extends StatefulWidget {
  const UnitConverterTab({super.key});

  @override
  State<UnitConverterTab> createState() => _UnitConverterTabState();
}

class _UnitConverterTabState extends State<UnitConverterTab> {
  final TextEditingController _inputController = TextEditingController();
  String _category = 'Length';
  String _fromUnit = 'Meters';
  String _toUnit = 'Kilometers';
  String _resultValue = '';
  String _resultLabel = '';
  String? _error;

  final Map<String, List<String>> _units = {
    'Length': ['Meters', 'Kilometers', 'Centimeters', 'Feet', 'Miles'],
    'Weight': ['Kilograms', 'Grams', 'Pounds'],
    'Temperature': ['Celsius', 'Fahrenheit', 'Kelvin'],
  };

  final Map<String, IconData> _categoryIcons = {
    'Length': Icons.straighten_rounded,
    'Weight': Icons.monitor_weight_outlined,
    'Temperature': Icons.thermostat_rounded,
  };

  void _changeCategory(String newCategory) {
    setState(() {
      _category = newCategory;
      _fromUnit = _units[newCategory]![0];
      _toUnit = _units[newCategory]![1];
      _resultValue = '';
      _resultLabel = '';
      _error = null;
    });
  }

  void _swapUnits() {
    setState(() {
      final temp = _fromUnit;
      _fromUnit = _toUnit;
      _toUnit = temp;
      if (_inputController.text.trim().isNotEmpty) {
        _convert();
      }
    });
  }

  void _convert() {
    final text = _inputController.text.trim();
    final value = double.tryParse(text);

    if (value == null) {
      setState(() {
        _error = 'Please enter a valid number';
        _resultValue = '';
        _resultLabel = '';
      });
      return;
    }

    double output = value;

    if (_category == 'Length') {
      final toMeters = {
        'Meters': 1.0,
        'Kilometers': 1000.0,
        'Centimeters': 0.01,
        'Feet': 0.3048,
        'Miles': 1609.344,
      };
      final meters = value * toMeters[_fromUnit]!;
      output = meters / toMeters[_toUnit]!;
    } else if (_category == 'Weight') {
      final toKg = {
        'Kilograms': 1.0,
        'Grams': 0.001,
        'Pounds': 0.45359237,
      };
      final kg = value * toKg[_fromUnit]!;
      output = kg / toKg[_toUnit]!;
    } else if (_category == 'Temperature') {
      double celsius = value;
      if (_fromUnit == 'Fahrenheit') celsius = (value - 32) * 5 / 9;
      if (_fromUnit == 'Kelvin') celsius = value - 273.15;

      if (_toUnit == 'Celsius') output = celsius;
      if (_toUnit == 'Fahrenheit') output = (celsius * 9 / 5) + 32;
      if (_toUnit == 'Kelvin') output = celsius + 273.15;
    }

    setState(() {
      _error = null;
      _resultValue = output.toStringAsFixed(4);
      _resultLabel = '${value.toStringAsFixed(2)} $_fromUnit equals';
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unitList = _units[_category]!;
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _units.keys.map((cat) {
                final selected = _category == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    avatar: Icon(
                      _categoryIcons[cat],
                      size: 18,
                      color: selected ? colorScheme.onPrimary : colorScheme.primary,
                    ),
                    label: Text(cat),
                    selected: selected,
                    selectedColor: colorScheme.primary,
                    labelStyle: TextStyle(
                      color: selected ? colorScheme.onPrimary : Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                    showCheckmark: false,
                    onSelected: (_) => _changeCategory(cat),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: Colors.grey.shade200),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _inputController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                    decoration: InputDecoration(
                      labelText: 'Value to convert',
                      hintText: 'e.g. 100',
                      errorText: _error,
                      filled: true,
                      fillColor: const Color(0xFFF4F6FB),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _fromUnit,
                          decoration: InputDecoration(
                            labelText: 'From',
                            filled: true,
                            fillColor: const Color(0xFFF4F6FB),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: unitList
                              .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                              .toList(),
                          onChanged: (val) => setState(() => _fromUnit = val!),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: IconButton.filledTonal(
                          onPressed: _swapUnits,
                          tooltip: 'Swap units',
                          icon: const Icon(Icons.swap_horiz_rounded),
                        ),
                      ),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _toUnit,
                          decoration: InputDecoration(
                            labelText: 'To',
                            filled: true,
                            fillColor: const Color(0xFFF4F6FB),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: unitList
                              .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                              .toList(),
                          onChanged: (val) => setState(() => _toUnit = val!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _convert,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.calculate_rounded),
                    label: const Text(
                      'Convert Now',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_resultValue.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF3949AB), Color(0xFF5C6BC0)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Text(
                    _resultLabel,
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$_resultValue $_toUnit',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------- TAB 2: CGPA CALCULATOR ----------------
class CourseItem {
  final String code;
  final int units;
  final String grade;
  CourseItem({required this.code, required this.units, required this.grade});
}

class CgpaCalculatorTab extends StatefulWidget {
  const CgpaCalculatorTab({super.key});

  @override
  State<CgpaCalculatorTab> createState() => _CgpaCalculatorTabState();
}

class _CgpaCalculatorTabState extends State<CgpaCalculatorTab> {
  final _codeController = TextEditingController();
  final _unitsController = TextEditingController();
  String _selectedGrade = 'A';
  String? _formError;

  final Map<String, int> _gradePoints = {
    'A': 5,
    'B': 4,
    'C': 3,
    'D': 2,
    'E': 1,
    'F': 0,
  };

  final Map<String, Color> _gradeColors = {
    'A': Colors.green,
    'B': Colors.blue,
    'C': Colors.teal,
    'D': Colors.orange,
    'E': Colors.deepOrange,
    'F': Colors.red,
  };

  final List<CourseItem> _courses = [];

  int get _totalUnits => _courses.fold(0, (sum, c) => sum + c.units);

  double get _cgpa {
    if (_courses.isEmpty) return 0.0;
    int totalPoints = 0;
    for (final c in _courses) {
      totalPoints += c.units * _gradePoints[c.grade]!;
    }
    return _totalUnits == 0 ? 0.0 : totalPoints / _totalUnits;
  }

  void _addCourse() {
    final code = _codeController.text.trim().toUpperCase();
    final units = int.tryParse(_unitsController.text.trim());

    if (code.isEmpty) {
      setState(() => _formError = 'Enter a course code (e.g. CSC 307)');
      return;
    }
    if (units == null || units <= 0) {
      setState(() => _formError = 'Enter valid positive credit units');
      return;
    }

    setState(() {
      _formError = null;
      _courses.add(CourseItem(code: code, units: units, grade: _selectedGrade));
      _codeController.clear();
      _unitsController.clear();
    });
  }

  @override
  void dispose() {
    _codeController.dispose();
    _unitsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF3949AB), Color(0xFF5C6BC0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'CURRENT CGPA',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _cgpa.toStringAsFixed(2),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    _MiniStat(label: 'Courses', value: '${_courses.length}'),
                    const SizedBox(width: 16),
                    _MiniStat(label: 'Units', value: '$_totalUnits'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: Colors.grey.shade200),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _codeController,
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(
                            labelText: 'Course',
                            hintText: 'CSC 307',
                            filled: true,
                            fillColor: const Color(0xFFF4F6FB),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _unitsController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Units',
                            hintText: '3',
                            filled: true,
                            fillColor: const Color(0xFFF4F6FB),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedGrade,
                          decoration: InputDecoration(
                            labelText: 'Grade',
                            filled: true,
                            fillColor: const Color(0xFFF4F6FB),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: _gradePoints.keys
                              .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                              .toList(),
                          onChanged: (val) => setState(() => _selectedGrade = val!),
                        ),
                      ),
                    ],
                  ),
                  if (_formError != null) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _formError!,
                        style: const TextStyle(color: Colors.red, fontSize: 13),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _addCourse,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add Course'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: _courses.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.menu_book_rounded, size: 48, color: Colors.grey.shade400),
                        const SizedBox(height: 8),
                        Text(
                          'No courses added yet',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _courses.length,
                    itemBuilder: (context, index) {
                      final c = _courses[index];
                      final badgeColor = _gradeColors[c.grade]!;
                      return Card(
                        elevation: 0,
                        color: Colors.white,
                        margin: const EdgeInsets.only(bottom: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: badgeColor.withValues(alpha: 0.15),
                            child: Text(
                              c.grade,
                              style: TextStyle(
                                color: badgeColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            c.code,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text('${c.units} Credit Units'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                            onPressed: () => setState(() => _courses.removeAt(index)),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
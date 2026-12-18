import 'dart:async';

import 'package:flutter/material.dart';

import '../services/auth_service.dart';

const Color navy = Color(0xFF173451);
const Color blue = Color(0xFF315CE8);
const Color pageColor = Color(0xFFF4F7FB);

const double electricityRate = 8.0;

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class ApplianceType {
  final String name;
  final int watts;
  final IconData icon;

  const ApplianceType(this.name, this.watts, this.icon);
}

const applianceTypes = <ApplianceType>[
  ApplianceType('Ceiling Fan', 75, Icons.toys_outlined),
  ApplianceType('LED Light', 12, Icons.lightbulb_outline),
  ApplianceType('Air Conditioner', 1500, Icons.ac_unit),
  ApplianceType('Television', 100, Icons.tv_outlined),
  ApplianceType('Refrigerator', 200, Icons.kitchen_outlined),
  ApplianceType('Washing Machine', 500, Icons.local_laundry_service_outlined),
  ApplianceType('Water Heater', 2000, Icons.water_drop_outlined),
  ApplianceType('Computer', 150, Icons.computer_outlined),
  ApplianceType('Water Pump', 750, Icons.water_outlined),
  ApplianceType('Microwave', 1200, Icons.microwave_outlined),
];

class ApplianceUnit {
  ApplianceUnit({
    required this.id,
    required this.name,
    required this.watts,
    required this.icon,
  });

  final String id;
  final String name;
  final int watts;
  final IconData icon;

  bool isOn = false;
  DateTime? startedAt;
}

class UsageSession {
  UsageSession({
    required this.applianceName,
    required this.watts,
    required this.startedAt,
    required this.endedAt,
  });

  final String applianceName;
  final int watts;
  final DateTime startedAt;
  final DateTime endedAt;

  double get hours => endedAt.difference(startedAt).inMilliseconds / 3600000.0;

  double get energy => watts * hours / 1000.0;
}

class _DashboardScreenState extends State<DashboardScreen> {
  final AuthService _auth = AuthService();
  final Map<String, int> quantities = {
    for (final a in applianceTypes) a.name: 0,
  };

  final List<ApplianceUnit> appliances = [];
  final List<UsageSession> sessions = [];

  Timer? timer;
  String? buildingType;
  int page = 0;
  int nextId = 0;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && page == 2) setState(() {});
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  double unitHours(ApplianceUnit a) {
    if (!a.isOn || a.startedAt == null) return 0;
    return DateTime.now().difference(a.startedAt!).inMilliseconds / 3600000.0;
  }

  double get activeEnergy =>
      appliances.fold(0, (sum, a) => sum + a.watts * unitHours(a) / 1000.0);

  double energyForDay(DateTime day) {
    double total = 0;

    for (final s in sessions) {
      if (_sameDay(s.startedAt, day)) total += s.energy;
    }

    for (final a in appliances) {
      if (a.isOn && a.startedAt != null && _sameDay(a.startedAt!, day)) {
        total += a.watts * unitHours(a) / 1000.0;
      }
    }

    return total;
  }

  double energyForMonth(DateTime month) {
    double total = 0;

    for (final s in sessions) {
      if (_sameMonth(s.startedAt, month)) total += s.energy;
    }

    for (final a in appliances) {
      if (a.isOn && a.startedAt != null && _sameMonth(a.startedAt!, month)) {
        total += a.watts * unitHours(a) / 1000.0;
      }
    }

    return total;
  }

  double get todayEnergy => energyForDay(DateTime.now());
  double get monthEnergy => energyForMonth(DateTime.now());

  double get todayCost => todayEnergy * electricityRate;
  int get runningCount => appliances.where((a) => a.isOn).length;

  int get activePower =>
      appliances.where((a) => a.isOn).fold(0, (sum, a) => sum + a.watts);

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _sameMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;

  String _duration(double hours) {
    final seconds = (hours * 3600).floor();
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    return '${h.toString().padLeft(2, '0')}:'
        '${m.toString().padLeft(2, '0')}:'
        '${s.toString().padLeft(2, '0')}';
  }

  String _money(double value) => '₹${value.toStringAsFixed(2)}';

  void _startDashboard() {
    appliances.clear();

    for (final type in applianceTypes) {
      final count = quantities[type.name] ?? 0;
      for (int i = 0; i < count; i++) {
        appliances.add(
          ApplianceUnit(
            id: '${++nextId}',
            name: count == 1 ? type.name : '${type.name} ${i + 1}',
            watts: type.watts,
            icon: type.icon,
          ),
        );
      }
    }

    if (appliances.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one appliance.')),
      );
      return;
    }

    setState(() => page = 2);
  }

  void _toggle(ApplianceUnit a, bool turnOn) {
    setState(() {
      if (turnOn) {
        a.startedAt = DateTime.now();
        a.isOn = true;
      } else {
        final start = a.startedAt;
        if (start != null) {
          sessions.add(
            UsageSession(
              applianceName: a.name,
              watts: a.watts,
              startedAt: start,
              endedAt: DateTime.now(),
            ),
          );
        }
        a.startedAt = null;
        a.isOn = false;
      }
    });
  }

  Future<void> _logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Logout failed: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageColor,
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        title: const Text(
          'AI Smart Energy',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (page > 0)
            IconButton(
              tooltip: 'Back',
              onPressed: () => setState(() => page--),
              icon: const Icon(Icons.arrow_back),
            ),
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: page == 0
              ? _buildingPage()
              : page == 1
              ? _applianceSelectionPage()
              : _dashboardPage(),
        ),
      ),
    );
  }

  Widget _buildingPage() {
    const types = [
      ('House', Icons.home_outlined, 'Home energy monitoring'),
      ('Shop', Icons.store_outlined, 'Track shop electricity usage'),
      ('College', Icons.school_outlined, 'Monitor a college building'),
      ('Institute', Icons.business_outlined, 'Monitor an institute'),
    ];

    return ListView(
      key: const ValueKey('building'),
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 12),
        const Icon(Icons.bolt, size: 52, color: blue),
        const SizedBox(height: 12),
        const Text(
          'Welcome to Smart Energy',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'First, select the type of building you want to monitor.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 24),
        for (final type in types)
          Card(
            color: Colors.white,
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: CircleAvatar(
                backgroundColor: const Color(0xFFE6EDFF),
                child: Icon(type.$2, color: blue),
              ),
              title: Text(
                type.$1,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(type.$3),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                setState(() {
                  buildingType = type.$1;
                  page = 1;
                });
              },
            ),
          ),
      ],
    );
  }

  Widget _applianceSelectionPage() {
    return Column(
      key: const ValueKey('selection'),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$buildingType appliances',
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Choose each appliance and set its quantity.',
                style: TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: applianceTypes.length,
            itemBuilder: (context, index) {
              final type = applianceTypes[index];
              final count = quantities[type.name] ?? 0;

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: const Color(0xFFE6EDFF),
                        child: Icon(type.icon, color: blue),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              type.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${type.watts} W each',
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: count == 0
                            ? null
                            : () => setState(
                                () => quantities[type.name] = count - 1,
                              ),
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text(
                        '$count',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      IconButton(
                        onPressed: () =>
                            setState(() => quantities[type.name] = count + 1),
                        icon: const Icon(Icons.add_circle_outline, color: blue),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.white,
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: navy),
              onPressed: _startDashboard,
              icon: const Icon(Icons.dashboard_outlined),
              label: const Text('Create My Dashboard'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _dashboardPage() {
    return ListView(
      key: const ValueKey('dashboard'),
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          '$buildingType Energy Dashboard',
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Switch appliances ON or OFF. Usage is calculated automatically.',
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 18),

        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _summaryCard(
              'Today',
              '${todayEnergy.toStringAsFixed(3)} kWh',
              Icons.bolt,
              Colors.orange,
            ),
            _summaryCard(
              'Today cost',
              _money(todayCost),
              Icons.currency_rupee,
              Colors.green,
            ),
            _summaryCard(
              'Appliances ON',
              '$runningCount / ${appliances.length}',
              Icons.power,
              blue,
            ),
            _summaryCard(
              'Current rated power',
              '$activePower W',
              Icons.electric_bolt,
              Colors.purple,
            ),
          ],
        ),

        const SizedBox(height: 24),
        _sectionTitle('Your Appliances'),
        const SizedBox(height: 8),

        for (final a in appliances)
          Card(
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: a.isOn
                            ? Colors.green.withValues(alpha: 0.12)
                            : const Color(0xFFE6EDFF),
                        child: Icon(
                          a.icon,
                          color: a.isOn ? Colors.green : blue,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              a.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${a.watts} W rated power',
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: a.isOn,
                        activeThumbColor: Colors.green,
                        onChanged: (value) => _toggle(a, value),
                      ),
                    ],
                  ),
                  const Divider(),
                  Row(
                    children: [
                      Expanded(
                        child: _metric('Running time', _duration(unitHours(a))),
                      ),
                      Expanded(
                        child: _metric(
                          'Energy',
                          '${(a.watts * unitHours(a) / 1000).toStringAsFixed(4)} kWh',
                        ),
                      ),
                      Expanded(
                        child: _metric(
                          'Cost',
                          _money(
                            a.watts * unitHours(a) / 1000 * electricityRate,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

        const SizedBox(height: 20),
        _sectionTitle('Daily Energy Usage'),
        const SizedBox(height: 4),
        const Text(
          'Energy recorded for the last 7 days',
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 12),
        _chartCard(_dailyBars()),

        const SizedBox(height: 20),
        _sectionTitle('Monthly Energy Usage'),
        const SizedBox(height: 4),
        const Text(
          'Energy recorded for the last 6 months',
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 12),
        _chartCard(_monthlyBars()),

        const SizedBox(height: 20),
        _sectionTitle('Usage History'),
        const SizedBox(height: 8),
        if (sessions.isEmpty)
          const Card(
            color: Colors.white,
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Text(
                'No completed sessions yet. Turn an appliance ON, then OFF to record a session.',
              ),
            ),
          )
        else
          ...sessions.reversed
              .take(20)
              .map(
                (s) => Card(
                  color: Colors.white,
                  child: ListTile(
                    leading: const Icon(Icons.history, color: blue),
                    title: Text(s.applianceName),
                    subtitle: Text(
                      '${s.startedAt.toLocal()}'
                      '\nDuration: ${_duration(s.hours)}',
                    ),
                    isThreeLine: true,
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('${s.energy.toStringAsFixed(4)} kWh'),
                        Text(
                          _money(s.energy * electricityRate),
                          style: const TextStyle(color: Colors.green),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

        const SizedBox(height: 20),
        Card(
          color: const Color(0xFFE8F3FF),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Building: $buildingType\n'
              'Electricity rate: ${_money(electricityRate)} per unit\n'
              'Energy = Watts × Running hours ÷ 1000\n'
              'Cost = Energy in kWh × Electricity rate\n\n'
              'Readings are estimates based on rated power.',
              style: const TextStyle(height: 1.6),
            ),
          ),
        ),
      ],
    );
  }

  Widget _dailyBars() {
    final now = DateTime.now();
    final days = List.generate(
      7,
      (i) => DateTime(now.year, now.month, now.day - 6 + i),
    );
    final values = days.map(energyForDay).toList();
    final maxValue = values.fold<double>(0, (m, v) => v > m ? v : m);

    return Column(
      children: [
        for (int i = 0; i < days.length; i++)
          _barRow('${days[i].day}/${days[i].month}', values[i], maxValue),
      ],
    );
  }

  Widget _monthlyBars() {
    final now = DateTime.now();
    final months = List.generate(
      6,
      (i) => DateTime(now.year, now.month - 5 + i, 1),
    );
    final values = months.map(energyForMonth).toList();
    final maxValue = values.fold<double>(0, (m, v) => v > m ? v : m);

    return Column(
      children: [
        for (int i = 0; i < months.length; i++)
          _barRow('${months[i].month}/${months[i].year}', values[i], maxValue),
      ],
    );
  }

  Widget _barRow(String label, double value, double maxValue) {
    final fraction = maxValue == 0 ? 0.0 : value / maxValue;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          SizedBox(
            width: 82,
            child: Text(label, style: const TextStyle(fontSize: 12)),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 18,
                backgroundColor: const Color(0xFFE7EBF3),
                color: blue,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 76,
            child: Text(
              '${value.toStringAsFixed(3)} kWh',
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chartCard(Widget child) {
    return Card(
      color: Colors.white,
      child: Padding(padding: const EdgeInsets.all(14), child: child),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: navy,
      ),
    );
  }

  Widget _summaryCard(String title, String value, IconData icon, Color color) {
    return SizedBox(
      width: 230,
      child: Card(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 27),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(color: Colors.black54, fontSize: 12),
              ),
              const SizedBox(height: 5),
              Text(
                value,
                style: const TextStyle(
                  color: navy,
                  fontWeight: FontWeight.bold,
                  fontSize: 19,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metric(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(color: Colors.black54, fontSize: 11),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

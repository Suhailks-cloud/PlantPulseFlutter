import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/routes/app_route_constants.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../application/garden_provider.dart';
import '../../domain/garden_models.dart';

class GardenCalendarScreen extends ConsumerStatefulWidget {
  const GardenCalendarScreen({super.key});

  @override
  ConsumerState<GardenCalendarScreen> createState() =>
      _GardenCalendarScreenState();
}

class _GardenCalendarScreenState extends ConsumerState<GardenCalendarScreen> {
  late int _currentYear;
  late int _currentMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _currentYear = now.year;
    _currentMonth = now.month;
  }

  void _prevMonth() {
    setState(() {
      if (_currentMonth == 1) {
        _currentMonth = 12;
        _currentYear--;
      } else {
        _currentMonth--;
      }
    });
  }

  void _nextMonth() {
    setState(() {
      if (_currentMonth == 12) {
        _currentMonth = 1;
        _currentYear++;
      } else {
        _currentMonth++;
      }
    });
  }

  int _getWeekdayOffset(int year, int month) {
    final firstDay = DateTime(year, month, 1);
    // weekday returns 1 for Monday, 7 for Sunday
    return firstDay.weekday - 1;
  }

  void _showAddTaskDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (context) => _AddCareTaskDialog(
        currentDate: DateTime.now(),
        onTaskAdded: () {
          ref.invalidate(gardenCareTasksProvider);
        },
      ),
    );
  }

  List<CareTaskModel> _tasksForDay(
    List<CareTaskModel> tasks,
    DateTime cellDate,
  ) {
    return tasks.where((task) => _taskOccursOn(task, cellDate)).toList();
  }

  bool _taskOccursOn(CareTaskModel task, DateTime cellDate) {
    final nextDue = task.nextDue;
    if (nextDue == null || task.frequencyDays <= 0) return false;

    final dueDay = DateUtils.dateOnly(nextDue.toLocal());
    final targetDay = DateUtils.dateOnly(cellDate);
    if (targetDay.isBefore(dueDay)) return false;

    final daysFromDue = targetDay.difference(dueDay).inDays;
    return daysFromDue % task.frequencyDays == 0;
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final daysInMonth = DateUtils.getDaysInMonth(_currentYear, _currentMonth);
    final offset = _getWeekdayOffset(_currentYear, _currentMonth);
    final totalCells = offset + daysInMonth;

    final state = ref.watch(gardenCareTasksProvider);
    final plantsState = ref.watch(gardenPlantsProvider);
    final plantsList = plantsState.maybeWhen(
      data: (plants) => plants,
      orElse: () => <UserPlantModel>[],
    );

    final currentMonthDate = DateTime(_currentYear, _currentMonth);
    final monthName = DateFormat.yMMMM().format(currentMonthDate);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Care Calendar',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF0D4D33),
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Background Mesh Gradient
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFF2F7F4),
                    Color(0xFFEBF3EF),
                    Color(0xFFE4EDE9),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: -50,
            right: -50,
            width: 250,
            height: 250,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF00B171).withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            bottom: 50,
            left: -100,
            width: 300,
            height: 300,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF88D49E).withValues(alpha: 0.12),
              ),
            ),
          ),
          SafeArea(
            child: state.when(
              data: (tasks) => Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Top Headers & Buttons
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text(
                          'Care Calendar',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0D4D33),
                          ),
                        ),
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () =>
                                  context.push(RoutePaths.careSchedule),
                              icon: const Icon(Icons.checklist_outlined,
                                  size: 18),
                              label: const Text('View Schedule',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF00B171),
                                side: const BorderSide(
                                    color: Color(0xFF00B171), width: 1.5),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 10),
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: _showAddTaskDialog,
                              icon: const Icon(Icons.add, size: 18),
                              label: const Text('Add Task',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF00B171),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 10),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Main Calendar Card
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.5),
                              width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              children: [
                                // Month navigation row
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      monthName,
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF0D4D33),
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        OutlinedButton(
                                          onPressed: _prevMonth,
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor:
                                                const Color(0xFF00B171),
                                            side: const BorderSide(
                                                color: Color(0xFF00B171)),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                          ),
                                          child: const Text('Prev'),
                                        ),
                                        const SizedBox(width: 8),
                                        OutlinedButton(
                                          onPressed: _nextMonth,
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor:
                                                const Color(0xFF00B171),
                                            side: const BorderSide(
                                                color: Color(0xFF00B171)),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                          ),
                                          child: const Text('Next'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 24),
                                const Row(
                                  children: [
                                    Expanded(
                                        child: Center(
                                            child: Text('MON',
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.grey,
                                                    fontSize: 12)))),
                                    Expanded(
                                        child: Center(
                                            child: Text('TUE',
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.grey,
                                                    fontSize: 12)))),
                                    Expanded(
                                        child: Center(
                                            child: Text('WED',
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.grey,
                                                    fontSize: 12)))),
                                    Expanded(
                                        child: Center(
                                            child: Text('THU',
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.grey,
                                                    fontSize: 12)))),
                                    Expanded(
                                        child: Center(
                                            child: Text('FRI',
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.grey,
                                                    fontSize: 12)))),
                                    Expanded(
                                        child: Center(
                                            child: Text('SAT',
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.grey,
                                                    fontSize: 12)))),
                                    Expanded(
                                        child: Center(
                                            child: Text('SUN',
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.grey,
                                                    fontSize: 12)))),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                // Calendar Days Grid
                                Expanded(
                                  child: GridView.builder(
                                    itemCount: totalCells,
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 7,
                                      crossAxisSpacing: 8,
                                      mainAxisSpacing: 8,
                                      childAspectRatio: 0.85,
                                    ),
                                    itemBuilder: (context, index) {
                                      if (index < offset) {
                                        return const SizedBox.shrink();
                                      }
                                      final day = index - offset + 1;
                                      final cellDate = DateTime(
                                          _currentYear, _currentMonth, day);
                                      final isToday = day == today.day &&
                                          _currentMonth == today.month &&
                                          _currentYear == today.year;

                                      final dayTasks =
                                          _tasksForDay(tasks, cellDate);

                                      return Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white
                                              .withValues(alpha: 0.8),
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          border: isToday
                                              ? Border.all(
                                                  color:
                                                      const Color(0xFF00B171),
                                                  width: 1.5)
                                              : Border.all(
                                                  color: Colors.grey.shade100,
                                                  width: 1),
                                        ),
                                        padding: const EdgeInsets.all(4),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                  left: 4, top: 4),
                                              child: Text(
                                                day.toString(),
                                                style: TextStyle(
                                                  fontWeight: isToday
                                                      ? FontWeight.bold
                                                      : FontWeight.normal,
                                                  color: isToday
                                                      ? const Color(0xFF00B171)
                                                      : Colors.black,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: ListView.builder(
                                                itemCount: dayTasks.length,
                                                padding: EdgeInsets.zero,
                                                itemBuilder: (context, tIndex) {
                                                  final task = dayTasks[tIndex];
                                                  final plant =
                                                      plantsList.firstWhere(
                                                    (p) =>
                                                        p.id ==
                                                        task.userPlantId,
                                                    orElse: () =>
                                                        UserPlantModel(
                                                            id: '',
                                                            nickname: 'Plant',
                                                            notes: '',
                                                            dateAdded:
                                                                DateTime.now()),
                                                  );
                                                  return Container(
                                                    margin:
                                                        const EdgeInsets.only(
                                                            top: 4),
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 4,
                                                        vertical: 3),
                                                    decoration: BoxDecoration(
                                                      color: const Color(
                                                          0xFFE8F6F0),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              6),
                                                      border: Border.all(
                                                          color: const Color(
                                                              0xFFC7EADA),
                                                          width: 0.5),
                                                    ),
                                                    child: Text(
                                                      '${task.taskType}: ${plant.nickname}',
                                                      style: const TextStyle(
                                                        fontSize: 9,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color:
                                                            Color(0xFF008F5A),
                                                      ),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              loading: () => const LoadingView(),
              error: (error, stack) => ErrorView(
                message: error.toString(),
                onRetry: () => ref.refresh(gardenCareTasksProvider),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddCareTaskDialog extends ConsumerStatefulWidget {
  final DateTime currentDate;
  final VoidCallback onTaskAdded;

  const _AddCareTaskDialog(
      {required this.currentDate, required this.onTaskAdded});

  @override
  ConsumerState<_AddCareTaskDialog> createState() => _AddCareTaskDialogState();
}

class _AddCareTaskDialogState extends ConsumerState<_AddCareTaskDialog> {
  final _formKey = GlobalKey<FormState>();
  final _frequencyController = TextEditingController(text: '7');
  String? _selectedUserPlantId;
  String _selectedTaskType = 'Water';
  late DateTime _selectedDate;
  bool _isLoading = false;

  final List<String> _taskTypes = [
    'Water',
    'Fertilize',
    'Prune',
    'Repot',
    'Other'
  ];

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.currentDate;
  }

  @override
  void dispose() {
    _frequencyController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF00B171),
              onPrimary: Colors.white,
              onSurface: Color(0xFF0D4D33),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    final plants = ref.read(gardenPlantsProvider).maybeWhen(
          data: (data) => data,
          orElse: () => <UserPlantModel>[],
        );
    if (plants.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a plant')),
      );
      return;
    }

    final plantId = _selectedUserPlantId ?? plants.first.id;

    setState(() => _isLoading = true);
    try {
      final frequency = int.parse(_frequencyController.text.trim());
      await ref.read(gardenCareTasksProvider.notifier).addTask(
            userPlantId: plantId,
            taskType: _selectedTaskType.toUpperCase(),
            frequencyDays: frequency,
            dueDate: _selectedDate,
          );
      widget.onTaskAdded();
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Care task added successfully!'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Color(0xFF0D4D33),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save task: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final plantsState = ref.watch(gardenPlantsProvider);

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 380,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Add Care Task',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0D4D33),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Plant',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0D4D33)),
                  ),
                  const SizedBox(height: 8),
                  plantsState.when(
                    data: (plants) {
                      if (plants.isEmpty) {
                        return const Text('No plants available in your garden.',
                            style: TextStyle(color: Colors.red));
                      }
                      final currentValue =
                          _selectedUserPlantId ?? plants.first.id;
                      return DropdownButtonFormField<String>(
                        initialValue: currentValue,
                        items: plants.map((p) {
                          return DropdownMenuItem(
                            value: p.id,
                            child: Text(p.nickname),
                          );
                        }).toList(),
                        onChanged: (val) =>
                            setState(() => _selectedUserPlantId = val),
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: Color(0xFF00B171), width: 1.5),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      );
                    },
                    loading: () => const SizedBox(
                        height: 50,
                        child: Center(child: CircularProgressIndicator())),
                    error: (_, __) => const Text('Error loading plants'),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Task Type',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0D4D33)),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedTaskType,
                    items: _taskTypes.map((type) {
                      return DropdownMenuItem(value: type, child: Text(type));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedTaskType = val);
                    },
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: Color(0xFF00B171), width: 1.5),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Due Date',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0D4D33)),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: _selectDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.white,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            DateFormat('dd - MM - yyyy').format(_selectedDate),
                            style: const TextStyle(fontSize: 15),
                          ),
                          const Icon(Icons.calendar_today_outlined,
                              color: Colors.grey, size: 20),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Frequency (Days)',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0D4D33)),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _frequencyController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: Color(0xFF00B171), width: 1.5),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Frequency is required';
                      }
                      final parsed = int.tryParse(value.trim());
                      if (parsed == null) {
                        return 'Enter a valid number';
                      }
                      if (parsed <= 0) {
                        return 'Frequency must be greater than 0';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: _isLoading
                            ? null
                            : () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF00B171),
                          side: const BorderSide(
                              color: Color(0xFF00B171), width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                        ),
                        child: const Text('Cancel',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: _isLoading ? null : _saveTask,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00B171),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2))
                            : const Text('Save Task',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

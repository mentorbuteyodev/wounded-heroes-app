// lib/src/features/home/presentation/home_screen.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:async/async.dart';
import 'package:wounded_heroes_app/src/features/authentication/data/auth_repository.dart';
import 'package:wounded_heroes_app/src/features/authentication/data/user_repository.dart';
import 'package:wounded_heroes_app/src/features/authentication/domain/user_model.dart';
import 'package:wounded_heroes_app/src/features/bookings/data/program_repository.dart';
import 'package:wounded_heroes_app/src/features/bookings/domain/program_model.dart';
import 'package:wounded_heroes_app/src/routing/app_router.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthRepository _authRepo = AuthRepository();
  final UserRepository _userRepo = UserRepository();

  late final Future<UserProfile?> _userProfileFuture;

  @override
  void initState() {
    super.initState();
    _userProfileFuture = _userRepo.getUserProfile(_authRepo.currentUser!.uid);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserProfile?>(
      future: _userProfileFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final userProfile = snapshot.data!;

        final Color primaryColor = Theme.of(context).colorScheme.primary;
        final Color backgroundColor = Colors.grey.shade50;

        return Scaffold(
          backgroundColor: backgroundColor,
          body: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 16.0,
                  right: 16.0,
                  bottom: 16.0,
                  top: 8.0,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context, userProfile, primaryColor),
                    const SizedBox(height: 16),
                    _buildWelcomeMessage(context, userProfile.serviceType),
                    const SizedBox(height: 32),

                    _buildUpcomingSessions(
                      context,
                      userProfile.uid,
                      primaryColor,
                    ),
                    const SizedBox(height: 32),

                    _MilestoneBarChart(userId: userProfile.uid),
                    const SizedBox(height: 32),

                    _buildProgramsQuickAction(context, primaryColor),
                    const SizedBox(height: 32),

                    _buildBookingOverviewCard(
                      context,
                      userProfile,
                      primaryColor,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(
    BuildContext context,
    UserProfile userProfile,
    Color primaryColor,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 10.0, bottom: 2.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome Back,',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              userProfile.name,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w900,
                color: primaryColor,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeMessage(BuildContext context, String serviceType) {
    String role = serviceType == 'Veteran' ? 'Veteran' : 'First Responder';

    return Text(
      'As a $role, this hub helps you track your journey and manage program bookings effortlessly.',
      style: Theme.of(
        context,
      ).textTheme.bodyLarge?.copyWith(color: Colors.black87.withOpacity(0.7)),
    );
  }

  Widget _buildUpcomingSessions(
    BuildContext context,
    String userId,
    Color primaryColor,
  ) {
    final programRepo = ProgramRepository();

    return Card(
      elevation: 6,
      shadowColor: primaryColor.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: primaryColor,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Upcoming Sessions',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            StreamBuilder<List<Program>>(
              stream: programRepo.getMyBookingsStream(userId),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Text(
                    'Error loading sessions.',
                    style: TextStyle(color: Colors.white),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  );
                }

                final futurePrograms = snapshot.data!
                    .where((p) => p.programDate.isAfter(DateTime.now()))
                    .toList();
                futurePrograms.sort(
                  (a, b) => a.programDate.compareTo(b.programDate),
                );

                if (futurePrograms.isEmpty) {
                  return const Text(
                    'No upcoming sessions booked.',
                    style: TextStyle(color: Colors.white70),
                  );
                }

                return Column(
                  children: futurePrograms.take(2).map((program) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_month,
                            color: Colors.white.withOpacity(0.8),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  program.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  DateFormat.yMMMMd().format(
                                    program.programDate,
                                  ),
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.goNamed(
                              AppRoute.programDetail,
                              pathParameters: {'id': program.id},
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withOpacity(0.5),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text('DETAILS'),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgramsQuickAction(BuildContext context, Color primaryColor) {
    final Color textColor = Colors.white;
    final Color arrowColor = Colors.white.withOpacity(0.7);

    return Card(
      color: primaryColor,
      elevation: 4,
      shadowColor: primaryColor.withOpacity(0.4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => context.goNamed(AppRoute.programs),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.event_note_outlined,
                  color: textColor,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Browse Programs',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: textColor, // Text color changed to white
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Explore available retreats and sessions.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: textColor.withOpacity(0.8),
                      ), // Subtitle color adjusted
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 18,
                color: arrowColor,
              ), // Arrow color adjusted
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBookingOverviewCard(
    BuildContext context,
    UserProfile userProfile,
    Color primaryColor,
  ) {
    final programRepo = ProgramRepository();
    final combinedStream = StreamZip([
      programRepo.getMyBookingsStream(userProfile.uid),
      programRepo.getAvailableProgramsStream(userProfile.serviceType),
    ]);

    return Card(
      elevation: 4,
      shadowColor: Colors.grey.shade400.withOpacity(0.4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Booking Snapshot',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 24),
            StreamBuilder<List<dynamic>>(
              stream: combinedStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const SizedBox(
                    height: 150,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final myBookings = snapshot.data![0] as List<Program>;
                final availablePrograms = snapshot.data![1] as List<Program>;

                final uniqueAvailableCount = availablePrograms
                    .where((p) => !myBookings.any((b) => b.id == p.id))
                    .length;
                final bookedCount = myBookings.length;

                if (bookedCount == 0 && uniqueAvailableCount == 0) {
                  return const SizedBox(
                    height: 150,
                    child: Center(child: Text('No programs available.')),
                  );
                }

                return SizedBox(
                  height: 150,
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(
                            bottom: 20.0,
                            top: 10.0,
                          ),
                          child: PieChart(
                            PieChartData(
                              sections: [
                                PieChartSectionData(
                                  value: bookedCount.toDouble(),
                                  color: primaryColor,
                                  title: '$bookedCount',
                                  radius: 55,
                                  titleStyle: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                PieChartSectionData(
                                  value: uniqueAvailableCount.toDouble(),
                                  color: Colors.grey.shade300,
                                  title: '$uniqueAvailableCount',
                                  radius: 55,
                                  titleStyle: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                              sectionsSpace: 2,
                              centerSpaceRadius: 40,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 24),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLegendItem(
                            color: primaryColor,
                            text: 'My Bookings',
                          ),
                          const SizedBox(height: 8),
                          _buildLegendItem(
                            color: Colors.grey.shade300,
                            text: 'Available',
                          ),
                          const SizedBox(height: 8),
                          _buildLegendItem(
                            color: Colors.grey.shade700,
                            text:
                                'Total Programs: ${bookedCount + uniqueAvailableCount}',
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem({required Color color, required String text}) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Text(text, style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
      ],
    );
  }
}

class _MilestoneBarChart extends StatelessWidget {
  final String userId;

  const _MilestoneBarChart({required this.userId});

  String _toInitials(String title) {
    return title
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map((word) => word[0].toUpperCase())
        .join();
  }

  @override
  Widget build(BuildContext context) {
    final programRepo = ProgramRepository();
    final Color primaryColor = Theme.of(context).colorScheme.primary;
    final Color secondaryColor = Colors.grey.shade300;

    return Card(
      elevation: 4,
      shadowColor: Colors.grey.shade400.withOpacity(0.4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Program Milestones',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            StreamBuilder<List<Program>>(
              stream: programRepo.getMyBookingsStream(userId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SizedBox(
                    height: 150,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const SizedBox(
                    height: 150,
                    child: Center(
                      child: Text('No programs to track milestones for.'),
                    ),
                  );
                }

                final bookedPrograms = snapshot.data!;
                final barGroups = <BarChartGroupData>[];
                double maxMilestones = 0;

                // 1. Prepare data for the bar chart
                for (int i = 0; i < bookedPrograms.length; i++) {
                  final program = bookedPrograms[i];
                  final totalMilestones = program.totalMilestones.toDouble();
                  final completedMilestones = totalMilestones * 0.5;

                  if (totalMilestones > maxMilestones) {
                    maxMilestones = totalMilestones;
                  }

                  barGroups.add(
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: totalMilestones,
                          color: secondaryColor,
                          width: 14,
                          borderRadius: BorderRadius.circular(4),
                          rodStackItems: [
                            BarChartRodStackItem(
                              0,
                              completedMilestones,
                              primaryColor,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }

                maxMilestones = (maxMilestones * 1.2).ceilToDouble();

                return SizedBox(
                  height: 200,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: maxMilestones,
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final title = bookedPrograms[value.toInt()].title;
                              final initials = _toInitials(title);
                              return SideTitleWidget(
                                meta: meta,
                                space: 4,
                                child: Text(
                                  initials,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.grey.shade700,
                                      ),
                                ),
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: (maxMilestones / 4).floorToDouble(),
                            reservedSize: 30,
                            getTitlesWidget: (value, meta) => Text(
                              value.toInt().toString(),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      gridData: const FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: 1,
                      ),
                      borderData: FlBorderData(show: false),
                      barGroups: barGroups,
                      barTouchData: BarTouchData(enabled: false),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegendItem(
                  color: primaryColor,
                  text: 'Completed Milestones',
                ),
                const SizedBox(width: 16),
                _buildLegendItem(
                  color: secondaryColor,
                  text: 'Total Milestones',
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem({required Color color, required String text}) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Text(text, style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
      ],
    );
  }
}

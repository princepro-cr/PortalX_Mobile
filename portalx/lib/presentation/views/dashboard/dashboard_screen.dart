import 'package:flutter/material.dart';
import 'package:portalx/data/models/student_model.dart';
import 'package:portalx/presentation/view_models/auth_viewmodel.dart';
import 'package:portalx/presentation/view_models/dashboard_viewmodel.dart';
import 'package:portalx/routes/app_routes.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
      final dashboardViewModel = Provider.of<DashboardViewModel>(context, listen: false);
      
      if (authViewModel.currentUser != null) {
        dashboardViewModel.loadStudentData(authViewModel.currentUser!.id);
      }
    });
  }

  void _showBiometricSettings() {
    final viewModel = Provider.of<AuthViewModel>(context, listen: false);
    
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Biometric Login',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Enable fingerprint or face ID for quick login',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 20),
              
              SwitchListTile(
                title: const Text('Enable Biometric Login'),
                subtitle: const Text('Use fingerprint/face ID to login quickly'),
                value: viewModel.biometricAvailable,
                onChanged: (value) async {
                  if (value) {
                    // Show dialog to enter password to enable biometric
                    _showEnableBiometricDialog();
                  } else {
                    await viewModel.disableBiometric();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Biometric login disabled'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                    Navigator.pop(context);
                  }
                },
              ),
              
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showEnableBiometricDialog() {
    final passwordController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Enable Biometric Login'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Enter your password to enable biometric login:'),
              const SizedBox(height: 20),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final viewModel = Provider.of<AuthViewModel>(context, listen: false);
                final user = viewModel.currentUser;
                
                if (user != null && passwordController.text.isNotEmpty) {
                  final success = await viewModel.enableBiometric(
                    user.email,
                    passwordController.text,
                  );
                  
                  Navigator.pop(context); // Close dialog
                  
                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Biometric login enabled successfully!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                    _showBiometricSettings(); // Re-open settings
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(viewModel.errorMessage),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              child: const Text('Enable'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = Provider.of<AuthViewModel>(context);
    final dashboardViewModel = Provider.of<DashboardViewModel>(context);
    final student = authViewModel.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Dashboard'),
        actions: [
          // Add settings/options menu
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'biometric') {
                _showBiometricSettings();
              } else if (value == 'logout') {
                authViewModel.logout();
                Navigator.pushReplacementNamed(context, AppRoutes.login);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'biometric',
                child: Row(
                  children: [
                    Icon(Icons.fingerprint, size: 20),
                    SizedBox(width: 10),
                    Text('Biometric Settings'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 20),
                    SizedBox(width: 10),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      drawer: _buildDrawer(student, authViewModel),
      body: dashboardViewModel.isLoading
          ? const Center(child: CircularProgressIndicator())
          : student == null
              ? const Center(child: Text('No student data found'))
              : _buildDashboard(student, dashboardViewModel),
    );
  }

  Widget _buildDrawer(StudentModel? student, AuthViewModel authViewModel) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Drawer Header
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Colors.blue,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundImage: student?.avatarUrl != null
                      ? NetworkImage(student!.avatarUrl!)
                      : const AssetImage('assets/images/default_avatar.png')
                          as ImageProvider,
                ),
                const SizedBox(height: 10),
                Text(
                  student?.fullName ?? 'Student',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  student?.email ?? 'student@school.edu',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          
          // Drawer Items
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('My Profile'),
            onTap: () {
              // Navigate to profile screen
              Navigator.pop(context);
            },
          ),
          
          ListTile(
            leading: const Icon(Icons.grade),
            title: const Text('Grades'),
            onTap: () {
              // Navigate to grades screen
              Navigator.pop(context);
            },
          ),
          
          ListTile(
            leading: const Icon(Icons.calendar_today),
            title: const Text('Attendance'),
            onTap: () {
              // Navigate to attendance screen
              Navigator.pop(context);
            },
          ),
          
          ListTile(
            leading: const Icon(Icons.schedule),
            title: const Text('Schedule'),
            onTap: () {
              // Navigate to schedule screen
              Navigator.pop(context);
            },
          ),
          
          const Divider(),
          
          // BIOMETRIC SETTINGS - ADDED HERE
          ListTile(
            leading: const Icon(Icons.fingerprint),
            title: const Text('Biometric Login'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.pop(context);
              _showBiometricSettings();
            },
          ),
          
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              // Navigate to settings screen
              Navigator.pop(context);
            },
          ),
          
          const Divider(),
          
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () {
              authViewModel.logout();
              Navigator.pushReplacementNamed(context, AppRoutes.login);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDashboard(StudentModel student, DashboardViewModel viewModel) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Card
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundImage: student.avatarUrl != null
                        ? NetworkImage(student.avatarUrl!)
                        : const AssetImage('assets/images/default_avatar.png')
                            as ImageProvider,
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back, ${student.fullName}!',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Student ID: ${student.studentId}',
                          style: const TextStyle(color: Colors.grey),
                        ),
                        Text(
                          'Grade ${student.gradeLevel}',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Statistics Cards
          const Text(
            'Academic Overview',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'GPA',
                  value: student.gpa.toStringAsFixed(2),
                  icon: Icons.grade,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatCard(
                  title: 'Attendance',
                  value: '${student.attendancePercentage}%',
                  icon: Icons.check_circle,
                  color: Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Subjects',
                  value: student.enrolledSubjects.length.toString(),
                  icon: Icons.book,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatCard(
                  title: 'Average',
                  value: viewModel.averageGrade.toStringAsFixed(1),
                  icon: Icons.trending_up,
                  color: Colors.purple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Recent Grades
          _buildSection(
            title: 'Recent Grades',
            icon: Icons.grade,
            child: viewModel.grades.isEmpty
                ? const Center(child: Text('No grades available'))
                : Column(
                    children: viewModel.grades.take(5).map((grade) {
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _getGradeColor(grade['totalScore'] ?? 0),
                          child: Text(
                            _getGradeLetter(grade['totalScore'] ?? 0),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Text(grade['subject'] ?? 'Unknown Subject'),
                        subtitle: Text('Term: ${grade['term']}'),
                        trailing: Text(
                          '${grade['totalScore']?.toStringAsFixed(1) ?? '0'}%',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
          ),
          const SizedBox(height: 20),

          // Recent Attendance
          _buildSection(
            title: 'Recent Attendance',
            icon: Icons.calendar_today,
            child: viewModel.attendance.isEmpty
                ? const Center(child: Text('No attendance records'))
                : Column(
                    children: viewModel.attendance.take(5).map((record) {
                      return ListTile(
                        leading: Icon(
                          Icons.circle,
                          color: record['status'] == 'Present'
                              ? Colors.green
                              : Colors.red,
                        ),
                        title: Text(record['date'] != null
                            ? DateTime.parse(record['date']).toString()
                            : 'Unknown Date'),
                        subtitle: Text(record['className'] ?? ''),
                        trailing: Chip(
                          label: Text(record['status'] ?? ''),
                          backgroundColor: record['status'] == 'Present'
                              ? Colors.green.shade100
                              : Colors.red.shade100,
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.blue),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }

  Color _getGradeColor(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 70) return Colors.blue;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }

  String _getGradeLetter(double score) {
    if (score >= 90) return 'A';
    if (score >= 80) return 'B';
    if (score >= 70) return 'C';
    if (score >= 60) return 'D';
    return 'F';
  }
}
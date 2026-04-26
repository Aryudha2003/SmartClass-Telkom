import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() {
  runApp(const Inst4ClassApp());
}

class Inst4ClassApp extends StatelessWidget {
  const Inst4ClassApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Inst4Class',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF7F8FC),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF166C5D),
          primary: const Color(0xFF166C5D),
          secondary: const Color(0xFFF2B84B),
          tertiary: const Color(0xFFDB4D66),
          surface: Colors.white,
        ),
        fontFamily: 'Arial',
      ),
      home: const AuthGate(),
    );
  }
}

class UserSession {
  const UserSession({
    required this.identifier,
    required this.displayName,
    required this.role,
    this.whatsapp = '',
    this.studyProgram = '',
    this.faculty = '',
    this.preferredRoom = '',
    this.bio = '',
  });

  final String identifier;
  final String displayName;
  final String role;
  final String whatsapp;
  final String studyProgram;
  final String faculty;
  final String preferredRoom;
  final String bio;

  UserSession copyWith({
    String? identifier,
    String? displayName,
    String? role,
    String? whatsapp,
    String? studyProgram,
    String? faculty,
    String? preferredRoom,
    String? bio,
  }) {
    return UserSession(
      identifier: identifier ?? this.identifier,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      whatsapp: whatsapp ?? this.whatsapp,
      studyProgram: studyProgram ?? this.studyProgram,
      faculty: faculty ?? this.faculty,
      preferredRoom: preferredRoom ?? this.preferredRoom,
      bio: bio ?? this.bio,
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  UserSession? _session;

  @override
  Widget build(BuildContext context) {
    final session = _session;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 420),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: session == null
          ? LoginScreen(
              key: const ValueKey('login'),
              onLogin: (newSession) => setState(() => _session = newSession),
            )
          : Inst4ClassHome(
              key: const ValueKey('home'),
              session: session,
              onSessionChanged: (updated) => setState(() => _session = updated),
              onLogout: () => setState(() => _session = null),
            ),
    );
  }
}

enum RoomStatus { available, booked, cleaning }

class RoomInfo {
  const RoomInfo({
    required this.code,
    required this.building,
    required this.floor,
    required this.capacity,
    required this.nextAgenda,
    required this.idleMinutes,
    required this.status,
    required this.facilities,
  });

  final String code;
  final String building;
  final String floor;
  final int capacity;
  final String nextAgenda;
  final int idleMinutes;
  final RoomStatus status;
  final List<String> facilities;
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.onLogin});

  final ValueChanged<UserSession> onLogin;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _backgroundController;
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _isLoading = false;
  String _role = 'Mahasiswa';

  @override
  void initState() {
    super.initState();
    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _backgroundController.dispose();
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    final identifier = _identifierController.text.trim();
    widget.onLogin(
      UserSession(
        identifier: identifier,
        displayName: _nameFromIdentifier(identifier),
        role: _role,
      ),
    );
  }

  void _fillDemo() {
    setState(() {
      _identifierController.text = '1202230060@student.telkomuniversity.ac.id';
      _passwordController.text = 'inst4class';
      _role = 'Mahasiswa';
      _rememberMe = true;
    });
  }

  String _nameFromIdentifier(String value) {
    final raw = value.contains('@') ? value.split('@').first : value;
    if (RegExp(r'^\d+$').hasMatch(raw)) return 'Mahasiswa $raw';
    return raw
        .split(RegExp(r'[._-]+'))
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 880;

    return Scaffold(
      body: AnimatedBuilder(
        animation: _backgroundController,
        builder: (context, _) {
          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _SignalBackgroundPainter(
                    _backgroundController.value,
                  ),
                ),
              ),
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide ? 42 : 18,
                      vertical: 24,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1080),
                      child: isWide
                          ? Row(
                              children: [
                                const Expanded(child: _LoginIntroPanel()),
                                const SizedBox(width: 28),
                                Expanded(child: _loginFormCard()),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const _LoginIntroPanel(),
                                const SizedBox(height: 20),
                                _loginFormCard(),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _loginFormCard() {
    return _GlassPanel(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFF166C5D),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.lock_open_outlined,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Masuk Inst4Class',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'Gunakan akun kampus untuk mulai booking ruangan.',
                        style: TextStyle(color: Color(0xFF667083)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _identifierController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: _inputDecoration(
                label: 'Email kampus atau NIM',
                icon: Icons.alternate_email_outlined,
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return 'Email atau NIM wajib diisi';
                final isNim = RegExp(r'^\d{8,12}$').hasMatch(text);
                final isEmail = RegExp(
                  r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                ).hasMatch(text);
                if (!isNim && !isEmail) {
                  return 'Masukkan NIM atau email kampus yang valid';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: _inputDecoration(
                label: 'Password',
                icon: Icons.password_outlined,
                suffix: IconButton(
                  tooltip: _obscurePassword
                      ? 'Tampilkan password'
                      : 'Sembunyikan password',
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              validator: (value) {
                if ((value ?? '').length < 6) {
                  return 'Password minimal 6 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'Mahasiswa',
                  label: Text('Mahasiswa'),
                  icon: Icon(Icons.school_outlined),
                ),
                ButtonSegment(
                  value: 'Admin Logistik',
                  label: Text('Admin'),
                  icon: Icon(Icons.admin_panel_settings_outlined),
                ),
              ],
              selected: {_role},
              onSelectionChanged: (selection) {
                setState(() => _role = selection.first);
              },
            ),
            const SizedBox(height: 10),
            CheckboxListTile(
              value: _rememberMe,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text('Ingat sesi login di perangkat ini'),
              onChanged: (value) {
                setState(() => _rememberMe = value ?? false);
              },
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _isLoading ? null : _submit,
              icon: _isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.login_outlined),
              label: Text(_isLoading ? 'Memvalidasi...' : 'Masuk dashboard'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF166C5D),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFF9BC8BD),
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _isLoading ? null : _fillDemo,
              icon: const Icon(Icons.auto_fix_high_outlined),
              label: const Text('Isi akun demo'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF166C5D),
                side: const BorderSide(color: Color(0xFF166C5D)),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFDCE3EA)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF166C5D), width: 2),
      ),
    );
  }
}

class _LoginIntroPanel extends StatelessWidget {
  const _LoginIntroPanel();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: const Color(0xFF166C5D),
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33166C5D),
                blurRadius: 24,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: const Icon(
            Icons.meeting_room_outlined,
            color: Colors.white,
            size: 30,
          ),
        ),
        const SizedBox(height: 22),
        const _Eyebrow(text: 'Secure campus access'),
        const SizedBox(height: 12),
        const Text(
          'Login dulu, baru booking ruang kosong.',
          style: TextStyle(
            fontSize: 48,
            height: 1.04,
            fontWeight: FontWeight.w900,
            color: Color(0xFF141C28),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Fitur login ini disiapkan untuk alur SSO Telkom University. Pada versi demo, validasi berjalan di sisi Flutter agar presentasi website tetap interaktif.',
          style: TextStyle(
            fontSize: 17,
            height: 1.55,
            color: Color(0xFF4C5565),
          ),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: const [
            _LoginFeaturePill(
              icon: Icons.verified_user_outlined,
              label: 'Validasi NIM/email',
            ),
            _LoginFeaturePill(
              icon: Icons.admin_panel_settings_outlined,
              label: 'Role pengguna',
            ),
            _LoginFeaturePill(
              icon: Icons.logout_outlined,
              label: 'Logout aman',
            ),
          ],
        ),
      ],
    );
  }
}

class _LoginFeaturePill extends StatelessWidget {
  const _LoginFeaturePill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .82),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFE1E7EE)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFF166C5D), size: 18),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}

class Inst4ClassHome extends StatefulWidget {
  const Inst4ClassHome({
    super.key,
    required this.session,
    required this.onSessionChanged,
    required this.onLogout,
  });

  final UserSession session;
  final ValueChanged<UserSession> onSessionChanged;
  final VoidCallback onLogout;

  @override
  State<Inst4ClassHome> createState() => _Inst4ClassHomeState();
}

class _Inst4ClassHomeState extends State<Inst4ClassHome>
    with TickerProviderStateMixin {
  late final AnimationController _heroController;
  late final AnimationController _pulseController;
  late final Timer _timer;

  int _seconds = 0;
  int _minCapacity = 20;
  int _selectedRoom = 0;
  int _bookingStep = 0;
  bool _cleaningMode = false;
  bool _showOnlyFavorites = false;
  bool _compactCards = false;
  String _selectedBuilding = 'Semua';
  String? _lastBookingCode;
  DateTime? _celebrationStartedAt;
  final Set<String> _favoriteRooms = {};

  final List<RoomInfo> _rooms = const [
    RoomInfo(
      code: 'TULT-0601',
      building: 'Tower A',
      floor: 'Lantai 6',
      capacity: 42,
      nextAgenda: 'Kosong 94 menit',
      idleMinutes: 94,
      status: RoomStatus.available,
      facilities: ['Projector', 'AC', 'Whiteboard'],
    ),
    RoomInfo(
      code: 'TULT-0403',
      building: 'Tower A',
      floor: 'Lantai 4',
      capacity: 28,
      nextAgenda: 'Cleaning buffer',
      idleMinutes: 15,
      status: RoomStatus.cleaning,
      facilities: ['Smart TV', 'AC', 'HDMI'],
    ),
    RoomInfo(
      code: 'Kampus-B203',
      building: 'Gedung B',
      floor: 'Lantai 2',
      capacity: 36,
      nextAgenda: 'Kelas reguler 13.30',
      idleMinutes: 52,
      status: RoomStatus.available,
      facilities: ['Projector', 'Speaker', 'AC'],
    ),
    RoomInfo(
      code: 'Lab-Digital-02',
      building: 'Lab Digital',
      floor: 'Lantai 1',
      capacity: 24,
      nextAgenda: 'Sedang dipakai',
      idleMinutes: 0,
      status: RoomStatus.booked,
      facilities: ['PC Lab', 'LAN', 'AC'],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _heroController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _seconds++);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _heroController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  List<RoomInfo> get _visibleRooms {
    return _rooms.where((room) {
      final matchBuilding =
          _selectedBuilding == 'Semua' || room.building == _selectedBuilding;
      final matchFavorite =
          !_showOnlyFavorites || _favoriteRooms.contains(room.code);
      return matchBuilding && matchFavorite && room.capacity >= _minCapacity;
    }).toList();
  }

  RoomInfo get _activeRoom {
    final rooms = _visibleRooms;
    if (rooms.isEmpty) return _rooms.first;
    return rooms[_selectedRoom.clamp(0, rooms.length - 1)];
  }

  void _simulateBooking() {
    setState(() {
      _bookingStep = (_bookingStep + 1) % 4;
      _cleaningMode = _bookingStep == 3;
    });
  }

  void _toggleFavorite(RoomInfo room) {
    setState(() {
      if (_favoriteRooms.contains(room.code)) {
        _favoriteRooms.remove(room.code);
        if (_favoriteRooms.isEmpty) _showOnlyFavorites = false;
      } else {
        _favoriteRooms.add(room.code);
      }
    });
  }

  Future<void> _openQuickBooking(RoomInfo room) async {
    final result = await showDialog<_BookingResult>(
      context: context,
      builder: (context) =>
          QuickBookingDialog(room: room, session: widget.session),
    );
    if (result == null) return;
    setState(() {
      _bookingStep = 2;
      _cleaningMode = false;
      _lastBookingCode = room.code;
      _celebrationStartedAt = DateTime.now();
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Reservasi ${room.code} tersimpan untuk ${result.durationLabel}',
        ),
        action: SnackBarAction(
          label: 'Buffer',
          onPressed: () {
            setState(() {
              _bookingStep = 3;
              _cleaningMode = true;
            });
          },
        ),
      ),
    );
  }

  Future<void> _openProfileEditor() async {
    final updated = await showDialog<UserSession>(
      context: context,
      builder: (context) => ProfileEditorDialog(session: widget.session),
    );
    if (updated == null) return;
    widget.onSessionChanged(updated);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Profil berhasil disimpan')));
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 980;

    return Scaffold(
      body: AnimatedBuilder(
        animation: Listenable.merge([_heroController, _pulseController]),
        builder: (context, _) {
          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _SignalBackgroundPainter(_heroController.value),
                ),
              ),
              if (_celebrationStartedAt != null &&
                  DateTime.now().difference(_celebrationStartedAt!).inSeconds <
                      3)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _CelebrationPainter(_heroController.value),
                    ),
                  ),
                ),
              SafeArea(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isWide ? 42 : 18,
                    vertical: 18,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1220),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _TopBar(
                            isCompact: !isWide,
                            session: widget.session,
                            onEditProfile: _openProfileEditor,
                            onLogout: widget.onLogout,
                          ),
                          const SizedBox(height: 28),
                          _HeroSection(
                            isWide: isWide,
                            pulse: _pulseController.value,
                            activeRoom: _activeRoom,
                            cleaningMode: _cleaningMode,
                            bookingStep: _bookingStep,
                            seconds: _seconds,
                            onBook: _simulateBooking,
                          ),
                          const SizedBox(height: 26),
                          _StatsStrip(seconds: _seconds),
                          const SizedBox(height: 26),
                          InteractionDock(
                            activeRoom: _activeRoom,
                            lastBookingCode: _lastBookingCode,
                            favoriteCount: _favoriteRooms.length,
                            showOnlyFavorites: _showOnlyFavorites,
                            compactCards: _compactCards,
                            onQuickBook: () => _openQuickBooking(_activeRoom),
                            onToggleFavoriteFilter: () {
                              setState(() {
                                _showOnlyFavorites = !_showOnlyFavorites;
                                _selectedRoom = 0;
                              });
                            },
                            onToggleCompactCards: () {
                              setState(() => _compactCards = !_compactCards);
                            },
                          ),
                          const SizedBox(height: 26),
                          ProfileSummaryCard(
                            session: widget.session,
                            onEditProfile: _openProfileEditor,
                          ),
                          const SizedBox(height: 26),
                          _RoomFinder(
                            rooms: _visibleRooms,
                            selectedRoom: _selectedRoom,
                            minCapacity: _minCapacity,
                            selectedBuilding: _selectedBuilding,
                            favoriteRooms: _favoriteRooms,
                            showOnlyFavorites: _showOnlyFavorites,
                            compactCards: _compactCards,
                            onCapacityChanged: (value) {
                              setState(() {
                                _minCapacity = value.round();
                                _selectedRoom = 0;
                              });
                            },
                            onBuildingChanged: (value) {
                              setState(() {
                                _selectedBuilding = value;
                                _selectedRoom = 0;
                              });
                            },
                            onRoomSelected: (index) {
                              setState(() => _selectedRoom = index);
                            },
                            onFavoriteToggled: _toggleFavorite,
                            onQuickBook: _openQuickBooking,
                          ),
                          const SizedBox(height: 26),
                          const _FooterNote(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.isCompact,
    required this.session,
    required this.onEditProfile,
    required this.onLogout,
  });

  final bool isCompact;
  final UserSession session;
  final VoidCallback onEditProfile;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: const Color(0xFF166C5D),
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33166C5D),
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(Icons.meeting_room_outlined, color: Colors.white),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Inst4Class',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
              ),
              Text(
                'On-demand room booking for Telkom University Surabaya',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Color(0xFF5A6373)),
              ),
            ],
          ),
        ),
        if (!isCompact) ...[
          _NavPill(label: 'Real-time', icon: Icons.radar_outlined),
          _NavPill(label: 'Idle time', icon: Icons.schedule_outlined),
          _NavPill(label: 'Buffer 15m', icon: Icons.cleaning_services_outlined),
        ],
        const SizedBox(width: 10),
        _UserMenu(
          session: session,
          onEditProfile: onEditProfile,
          onLogout: onLogout,
        ),
      ],
    );
  }
}

class _UserMenu extends StatelessWidget {
  const _UserMenu({
    required this.session,
    required this.onEditProfile,
    required this.onLogout,
  });

  final UserSession session;
  final VoidCallback onEditProfile;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Menu akun',
      onSelected: (value) {
        if (value == 'profile') onEditProfile();
        if (value == 'logout') onLogout();
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                session.displayName,
                style: const TextStyle(
                  color: Color(0xFF141C28),
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                session.role,
                style: const TextStyle(color: Color(0xFF667083)),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'profile',
          child: Row(
            children: [
              Icon(Icons.person_outline),
              SizedBox(width: 10),
              Text('Edit profil'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout_outlined),
              SizedBox(width: 10),
              Text('Logout'),
            ],
          ),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .9),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFFE4E8EF)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 15,
              backgroundColor: const Color(0xFFEAF8F3),
              child: Text(
                session.displayName.isEmpty
                    ? 'U'
                    : session.displayName.substring(0, 1).toUpperCase(),
                style: const TextStyle(
                  color: Color(0xFF166C5D),
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 118),
              child: Text(
                session.displayName,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.expand_more, size: 18),
          ],
        ),
      ),
    );
  }
}

class _NavPill extends StatelessWidget {
  const _NavPill({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .82),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFFE4E8EF)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Icon(icon, size: 17, color: const Color(0xFF166C5D)),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileSummaryCard extends StatelessWidget {
  const ProfileSummaryCard({
    super.key,
    required this.session,
    required this.onEditProfile,
  });

  final UserSession session;
  final VoidCallback onEditProfile;

  bool get _isComplete {
    return session.whatsapp.isNotEmpty &&
        session.studyProgram.isNotEmpty &&
        session.preferredRoom.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final completeness =
        [
          session.displayName,
          session.identifier,
          session.whatsapp,
          session.studyProgram,
          session.preferredRoom,
        ].where((value) => value.trim().isNotEmpty).length /
        5;

    return _GlassPanel(
      padding: const EdgeInsets.all(20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 760;
          final header = Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: const Color(0xFF166C5D),
                child: Text(
                  session.displayName.isEmpty
                      ? 'U'
                      : session.displayName.substring(0, 1).toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Eyebrow(text: 'Profil pengguna'),
                    const SizedBox(height: 4),
                    Text(
                      session.displayName,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '${session.role} - ${session.identifier}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Color(0xFF667083)),
                    ),
                  ],
                ),
              ),
            ],
          );

          final details = Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _ProfileChip(
                icon: Icons.call_outlined,
                label: session.whatsapp.isEmpty
                    ? 'WhatsApp belum diisi'
                    : session.whatsapp,
              ),
              _ProfileChip(
                icon: Icons.menu_book_outlined,
                label: session.studyProgram.isEmpty
                    ? 'Program studi belum diisi'
                    : session.studyProgram,
              ),
              _ProfileChip(
                icon: Icons.meeting_room_outlined,
                label: session.preferredRoom.isEmpty
                    ? 'Preferensi ruang belum diisi'
                    : session.preferredRoom,
              ),
            ],
          );

          final action = Column(
            crossAxisAlignment: isWide
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.stretch,
            children: [
              _ProfileCompletenessBadge(isComplete: _isComplete),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: completeness,
                  minHeight: 9,
                  backgroundColor: const Color(0xFFE7ECF2),
                  color: const Color(0xFF166C5D),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: onEditProfile,
                icon: const Icon(Icons.edit_outlined),
                label: Text(_isComplete ? 'Edit profil' : 'Lengkapi profil'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF166C5D),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          );

          return isWide
              ? Row(
                  children: [
                    Expanded(flex: 5, child: header),
                    const SizedBox(width: 20),
                    Expanded(flex: 5, child: details),
                    const SizedBox(width: 20),
                    SizedBox(width: 190, child: action),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    header,
                    const SizedBox(height: 16),
                    details,
                    const SizedBox(height: 16),
                    action,
                  ],
                );
        },
      ),
    );
  }
}

class _ProfileChip extends StatelessWidget {
  const _ProfileChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F5F8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E7EF)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: const Color(0xFF166C5D)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileCompletenessBadge extends StatelessWidget {
  const _ProfileCompletenessBadge({required this.isComplete});

  final bool isComplete;

  @override
  Widget build(BuildContext context) {
    final color = isComplete
        ? const Color(0xFF166C5D)
        : const Color(0xFFC78716);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isComplete ? Icons.verified_outlined : Icons.info_outline,
            size: 15,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            isComplete ? 'Profil lengkap' : 'Belum lengkap',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileEditorDialog extends StatefulWidget {
  const ProfileEditorDialog({super.key, required this.session});

  final UserSession session;

  @override
  State<ProfileEditorDialog> createState() => _ProfileEditorDialogState();
}

class _ProfileEditorDialogState extends State<ProfileEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _identifierController;
  late final TextEditingController _whatsappController;
  late final TextEditingController _studyProgramController;
  late final TextEditingController _facultyController;
  late final TextEditingController _preferredRoomController;
  late final TextEditingController _bioController;
  late String _role;

  @override
  void initState() {
    super.initState();
    final session = widget.session;
    _nameController = TextEditingController(text: session.displayName);
    _identifierController = TextEditingController(text: session.identifier);
    _whatsappController = TextEditingController(text: session.whatsapp);
    _studyProgramController = TextEditingController(text: session.studyProgram);
    _facultyController = TextEditingController(text: session.faculty);
    _preferredRoomController = TextEditingController(
      text: session.preferredRoom,
    );
    _bioController = TextEditingController(text: session.bio);
    _role = session.role;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _identifierController.dispose();
    _whatsappController.dispose();
    _studyProgramController.dispose();
    _facultyController.dispose();
    _preferredRoomController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      widget.session.copyWith(
        displayName: _nameController.text.trim(),
        identifier: _identifierController.text.trim(),
        role: _role,
        whatsapp: _whatsappController.text.trim(),
        studyProgram: _studyProgramController.text.trim(),
        faculty: _facultyController.text.trim(),
        preferredRoom: _preferredRoomController.text.trim(),
        bio: _bioController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF8F3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.person_outline,
                        color: Color(0xFF166C5D),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Edit profil',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'Lengkapi data untuk kebutuhan reservasi ruangan.',
                            style: TextStyle(color: Color(0xFF667083)),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Tutup',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _ProfileTextField(
                  controller: _nameController,
                  label: 'Nama lengkap',
                  icon: Icons.badge_outlined,
                  validator: (value) =>
                      (value ?? '').trim().isEmpty ? 'Nama wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                _ProfileTextField(
                  controller: _identifierController,
                  label: 'Email kampus atau NIM',
                  icon: Icons.alternate_email_outlined,
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? 'Email atau NIM wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'Mahasiswa',
                      label: Text('Mahasiswa'),
                      icon: Icon(Icons.school_outlined),
                    ),
                    ButtonSegment(
                      value: 'Admin Logistik',
                      label: Text('Admin'),
                      icon: Icon(Icons.admin_panel_settings_outlined),
                    ),
                  ],
                  selected: {_role},
                  onSelectionChanged: (selection) {
                    setState(() => _role = selection.first);
                  },
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth > 560;
                    final fields = [
                      _ProfileTextField(
                        controller: _whatsappController,
                        label: 'Nomor WhatsApp',
                        icon: Icons.call_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                      _ProfileTextField(
                        controller: _studyProgramController,
                        label: 'Program studi',
                        icon: Icons.menu_book_outlined,
                      ),
                      _ProfileTextField(
                        controller: _facultyController,
                        label: 'Fakultas',
                        icon: Icons.apartment_outlined,
                      ),
                      _ProfileTextField(
                        controller: _preferredRoomController,
                        label: 'Preferensi ruang',
                        icon: Icons.meeting_room_outlined,
                      ),
                    ];
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: fields
                          .map(
                            (field) => SizedBox(
                              width: isWide
                                  ? (constraints.maxWidth - 12) / 2
                                  : constraints.maxWidth,
                              child: field,
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
                const SizedBox(height: 12),
                _ProfileTextField(
                  controller: _bioController,
                  label: 'Catatan kebutuhan ruangan',
                  icon: Icons.notes_outlined,
                  maxLines: 3,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Batal'),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Simpan profil'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF166C5D),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 15,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileTextField extends StatelessWidget {
  const _ProfileTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.maxLines = 1,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFDCE3EA)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF166C5D), width: 2),
        ),
      ),
    );
  }
}

class InteractionDock extends StatelessWidget {
  const InteractionDock({
    super.key,
    required this.activeRoom,
    required this.lastBookingCode,
    required this.favoriteCount,
    required this.showOnlyFavorites,
    required this.compactCards,
    required this.onQuickBook,
    required this.onToggleFavoriteFilter,
    required this.onToggleCompactCards,
  });

  final RoomInfo activeRoom;
  final String? lastBookingCode;
  final int favoriteCount;
  final bool showOnlyFavorites;
  final bool compactCards;
  final VoidCallback onQuickBook;
  final VoidCallback onToggleFavoriteFilter;
  final VoidCallback onToggleCompactCards;

  @override
  Widget build(BuildContext context) {
    return _GlassPanel(
      padding: const EdgeInsets.all(18),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 760;
          final statusText = lastBookingCode == null
              ? 'Belum ada booking aktif'
              : 'Booking terakhir: $lastBookingCode';
          final summary = Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF8F3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.bolt_outlined,
                  color: Color(0xFF166C5D),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Eyebrow(text: 'Interactive control'),
                    const SizedBox(height: 4),
                    Text(
                      'Ruangan aktif: ${activeRoom.code}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '$statusText - $favoriteCount favorit',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Color(0xFF667083)),
                    ),
                  ],
                ),
              ),
            ],
          );

          final actions = Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: isWide ? WrapAlignment.end : WrapAlignment.start,
            children: [
              FilledButton.icon(
                onPressed: activeRoom.status == RoomStatus.booked
                    ? null
                    : onQuickBook,
                icon: const Icon(Icons.flash_on_outlined),
                label: const Text('Booking cepat'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF166C5D),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFF9BC8BD),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              FilterChip(
                selected: showOnlyFavorites,
                avatar: Icon(
                  showOnlyFavorites ? Icons.star : Icons.star_border,
                  size: 18,
                ),
                label: const Text('Favorit saja'),
                onSelected: (_) => onToggleFavoriteFilter(),
                selectedColor: const Color(0xFFFFF7E8),
                checkmarkColor: const Color(0xFFC78716),
              ),
              FilterChip(
                selected: compactCards,
                avatar: Icon(
                  compactCards
                      ? Icons.view_stream_outlined
                      : Icons.dashboard_customize_outlined,
                  size: 18,
                ),
                label: Text(compactCards ? 'Mode detail' : 'Mode ringkas'),
                onSelected: (_) => onToggleCompactCards(),
                selectedColor: const Color(0xFFDDF3EB),
                checkmarkColor: const Color(0xFF166C5D),
              ),
            ],
          );

          return isWide
              ? Row(
                  children: [
                    Expanded(child: summary),
                    const SizedBox(width: 16),
                    actions,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [summary, const SizedBox(height: 16), actions],
                );
        },
      ),
    );
  }
}

class _BookingResult {
  const _BookingResult({required this.durationLabel});

  final String durationLabel;
}

class QuickBookingDialog extends StatefulWidget {
  const QuickBookingDialog({
    super.key,
    required this.room,
    required this.session,
  });

  final RoomInfo room;
  final UserSession session;

  @override
  State<QuickBookingDialog> createState() => _QuickBookingDialogState();
}

class _QuickBookingDialogState extends State<QuickBookingDialog> {
  double _duration = 45;
  bool _needProjector = true;
  bool _needQuietRoom = false;
  int _participants = 6;

  @override
  Widget build(BuildContext context) {
    final finishMinute = _duration.round() + 15;
    return Dialog(
      insetPadding: const EdgeInsets.all(18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF8F3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.flash_on_outlined,
                      color: Color(0xFF166C5D),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Booking cepat ${widget.room.code}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          '${widget.room.building} - kapasitas ${widget.room.capacity} orang',
                          style: const TextStyle(color: Color(0xFF667083)),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(Icons.groups_2_outlined, color: Color(0xFF166C5D)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Jumlah peserta: $_participants',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Kurangi peserta',
                    onPressed: _participants <= 1
                        ? null
                        : () => setState(() => _participants--),
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  IconButton(
                    tooltip: 'Tambah peserta',
                    onPressed: _participants >= widget.room.capacity
                        ? null
                        : () => setState(() => _participants++),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.timer_outlined, color: Color(0xFF166C5D)),
                  const SizedBox(width: 10),
                  Text(
                    'Durasi diskusi: ${_duration.round()} menit',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ],
              ),
              Slider(
                value: _duration,
                min: 30,
                max: 120,
                divisions: 6,
                label: '${_duration.round()} menit',
                activeColor: const Color(0xFF166C5D),
                onChanged: (value) => setState(() => _duration = value),
              ),
              SwitchListTile(
                value: _needProjector,
                contentPadding: EdgeInsets.zero,
                title: const Text('Butuh projector'),
                secondary: const Icon(Icons.cast_connected_outlined),
                onChanged: (value) => setState(() => _needProjector = value),
              ),
              SwitchListTile(
                value: _needQuietRoom,
                contentPadding: EdgeInsets.zero,
                title: const Text('Prioritaskan ruang tenang'),
                secondary: const Icon(Icons.volume_off_outlined),
                onChanged: (value) => setState(() => _needQuietRoom = value),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7E8),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFF8D795)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.cleaning_services_outlined,
                      color: Color(0xFFC78716),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Sistem menambahkan cleaning buffer. Ruangan terkunci total $finishMinute menit.',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).pop(
                    _BookingResult(
                      durationLabel:
                          '${_duration.round()} menit + buffer 15 menit',
                    ),
                  );
                },
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Konfirmasi booking'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF166C5D),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({
    required this.isWide,
    required this.pulse,
    required this.activeRoom,
    required this.cleaningMode,
    required this.bookingStep,
    required this.seconds,
    required this.onBook,
  });

  final bool isWide;
  final double pulse;
  final RoomInfo activeRoom;
  final bool cleaningMode;
  final int bookingStep;
  final int seconds;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final heroCopy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Eyebrow(text: 'Smart campus facility management'),
        const SizedBox(height: 14),
        Text(
          'Booking ruang kosong kampus dalam hitungan detik.',
          style: TextStyle(
            fontSize: isWide ? 58 : 38,
            height: 1.02,
            fontWeight: FontWeight.w900,
            color: const Color(0xFF141C28),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Inst4Class memanfaatkan idle time antar jadwal akademik, menyinkronkan data Unit Logistik, dan menambahkan mandatory cleaning buffer 15 menit setelah reservasi.',
          style: TextStyle(
            fontSize: 17,
            height: 1.55,
            color: Color(0xFF4C5565),
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              onPressed: onBook,
              icon: Icon(_stepIcon(bookingStep)),
              label: Text(_stepAction(bookingStep)),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF166C5D),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 18,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: onBook,
              icon: const Icon(Icons.auto_awesome_motion_outlined),
              label: const Text('Jalankan simulasi'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF166C5D),
                side: const BorderSide(color: Color(0xFF166C5D)),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 18,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ],
    );

    final livePanel = _LiveRoomPanel(
      activeRoom: activeRoom,
      pulse: pulse,
      cleaningMode: cleaningMode,
      bookingStep: bookingStep,
      seconds: seconds,
    );

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 11, child: heroCopy),
                const SizedBox(width: 34),
                Expanded(flex: 9, child: livePanel),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [heroCopy, const SizedBox(height: 24), livePanel],
            ),
    );
  }

  static String _stepAction(int step) {
    return switch (step) {
      0 => 'Pilih ruangan',
      1 => 'Kirim reservasi',
      2 => 'Mulai sesi',
      _ => 'Masuk buffer',
    };
  }

  static IconData _stepIcon(int step) {
    return switch (step) {
      0 => Icons.touch_app_outlined,
      1 => Icons.send_outlined,
      2 => Icons.play_circle_outline,
      _ => Icons.cleaning_services_outlined,
    };
  }
}

class _LiveRoomPanel extends StatelessWidget {
  const _LiveRoomPanel({
    required this.activeRoom,
    required this.pulse,
    required this.cleaningMode,
    required this.bookingStep,
    required this.seconds,
  });

  final RoomInfo activeRoom;
  final double pulse;
  final bool cleaningMode;
  final int bookingStep;
  final int seconds;

  @override
  Widget build(BuildContext context) {
    final cleaningRemaining = 15 - (seconds % 15);
    final progress = cleaningMode ? (seconds % 15) / 15 : (bookingStep + 1) / 4;

    return _GlassPanel(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _LiveDot(pulse: pulse),
              const SizedBox(width: 10),
              const Text(
                'Live availability engine',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
              ),
              const Spacer(),
              Text(
                '${seconds.toString().padLeft(2, '0')}s',
                style: const TextStyle(
                  color: Color(0xFF5A6373),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            child: Container(
              key: ValueKey('${activeRoom.code}-$cleaningMode-$bookingStep'),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF101820),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        cleaningMode
                            ? Icons.cleaning_services_outlined
                            : Icons.meeting_room_outlined,
                        color: const Color(0xFFF2B84B),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          activeRoom.code,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      _StatusBadge(
                        status: cleaningMode
                            ? RoomStatus.cleaning
                            : activeRoom.status,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '${activeRoom.building} - ${activeRoom.floor}',
                    style: const TextStyle(color: Color(0xFFC8D2DE)),
                  ),
                  const SizedBox(height: 18),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      minHeight: 12,
                      value: progress,
                      backgroundColor: const Color(0xFF263545),
                      color: cleaningMode
                          ? const Color(0xFFF2B84B)
                          : const Color(0xFF35D0A2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _MiniMetric(
                        label: 'Kapasitas',
                        value: '${activeRoom.capacity}',
                        icon: Icons.groups_2_outlined,
                      ),
                      const SizedBox(width: 10),
                      _MiniMetric(
                        label: cleaningMode ? 'Buffer' : 'Idle',
                        value: cleaningMode
                            ? '${cleaningRemaining}m'
                            : '${activeRoom.idleMinutes}m',
                        icon: Icons.timer_outlined,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          _AnimatedChecklist(step: bookingStep, cleaningMode: cleaningMode),
        ],
      ),
    );
  }
}

class _LiveDot extends StatelessWidget {
  const _LiveDot({required this.pulse});

  final double pulse;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16 + pulse * 8,
      height: 16 + pulse * 8,
      decoration: BoxDecoration(
        color: const Color(0xFF35D0A2).withValues(alpha: .24),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Container(
        width: 9,
        height: 9,
        decoration: const BoxDecoration(
          color: Color(0xFF35D0A2),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white.withValues(alpha: .12)),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFF2B84B), size: 20),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFFAAB7C5),
                    fontSize: 12,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedChecklist extends StatelessWidget {
  const _AnimatedChecklist({required this.step, required this.cleaningMode});

  final int step;
  final bool cleaningMode;

  @override
  Widget build(BuildContext context) {
    final labels = [
      'SSO mahasiswa tervalidasi',
      'Idle time dicek ke jadwal reguler',
      'Reservasi tercatat ke Laravel API',
      'Cleaning buffer 15 menit aktif',
    ];
    return Column(
      children: List.generate(labels.length, (index) {
        final active = index <= step;
        return AnimatedContainer(
          duration: Duration(milliseconds: 220 + index * 80),
          margin: const EdgeInsets.only(bottom: 9),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: active ? const Color(0xFFEAF8F3) : const Color(0xFFF3F5F8),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: active ? const Color(0xFFB7E8D8) : const Color(0xFFE1E5EB),
            ),
          ),
          child: Row(
            children: [
              Icon(
                active ? Icons.check_circle : Icons.radio_button_unchecked,
                color: active
                    ? const Color(0xFF166C5D)
                    : const Color(0xFF9AA4B2),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  labels[index],
                  style: TextStyle(
                    fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                    color: const Color(0xFF263240),
                  ),
                ),
              ),
              if (cleaningMode && index == 3)
                const Icon(Icons.auto_awesome, color: Color(0xFFF2B84B)),
            ],
          ),
        );
      }),
    );
  }
}

class _StatsStrip extends StatelessWidget {
  const _StatsStrip({required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    final sync = 97 + (seconds % 3);
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 800;
        final cards = [
          _StatCard(
            label: 'Sinkronisasi logistik',
            value: '$sync%',
            icon: Icons.sync_outlined,
            color: const Color(0xFF166C5D),
          ),
          const _StatCard(
            label: 'Cleaning buffer',
            value: '15m',
            icon: Icons.cleaning_services_outlined,
            color: Color(0xFFF2B84B),
          ),
          const _StatCard(
            label: 'Stack project',
            value: 'Flutter',
            icon: Icons.flutter_dash_outlined,
            color: Color(0xFF289AD6),
          ),
        ];
        return isWide
            ? Row(children: cards.map((card) => Expanded(child: card)).toList())
            : Wrap(
                spacing: 12,
                runSpacing: 12,
                children: cards
                    .map(
                      (card) => SizedBox(
                        width: (constraints.maxWidth - 12) / 2,
                        child: card,
                      ),
                    )
                    .toList(),
              );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: _GlassPanel(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Color(0xFF667083)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoomFinder extends StatelessWidget {
  const _RoomFinder({
    required this.rooms,
    required this.selectedRoom,
    required this.minCapacity,
    required this.selectedBuilding,
    required this.favoriteRooms,
    required this.showOnlyFavorites,
    required this.compactCards,
    required this.onCapacityChanged,
    required this.onBuildingChanged,
    required this.onRoomSelected,
    required this.onFavoriteToggled,
    required this.onQuickBook,
  });

  final List<RoomInfo> rooms;
  final int selectedRoom;
  final int minCapacity;
  final String selectedBuilding;
  final Set<String> favoriteRooms;
  final bool showOnlyFavorites;
  final bool compactCards;
  final ValueChanged<double> onCapacityChanged;
  final ValueChanged<String> onBuildingChanged;
  final ValueChanged<int> onRoomSelected;
  final ValueChanged<RoomInfo> onFavoriteToggled;
  final ValueChanged<RoomInfo> onQuickBook;

  @override
  Widget build(BuildContext context) {
    return _GlassPanel(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(
            eyebrow: 'Room finder',
            title: 'Pilih ruang berdasarkan kebutuhan diskusi',
            icon: Icons.tune_outlined,
          ),
          if (showOnlyFavorites) ...[
            const SizedBox(height: 12),
            const _InlineNotice(
              icon: Icons.star_outline,
              text:
                  'Filter favorit aktif. Klik chip Favorit saja untuk melihat semua ruangan.',
            ),
          ],
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: ['Semua', 'Tower A', 'Gedung B', 'Lab Digital'].map((
              item,
            ) {
              final selected = selectedBuilding == item;
              return ChoiceChip(
                selected: selected,
                label: Text(item),
                avatar: Icon(
                  selected ? Icons.check : Icons.apartment_outlined,
                  size: 18,
                ),
                onSelected: (_) => onBuildingChanged(item),
                selectedColor: const Color(0xFFDDF3EB),
                labelStyle: TextStyle(
                  color: selected ? const Color(0xFF166C5D) : null,
                  fontWeight: FontWeight.w800,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: Color(0xFFDDE3EA)),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.groups_2_outlined, color: Color(0xFF166C5D)),
              const SizedBox(width: 10),
              Text(
                'Minimal kapasitas: $minCapacity orang',
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ],
          ),
          Slider(
            value: minCapacity.toDouble(),
            min: 10,
            max: 45,
            divisions: 7,
            label: '$minCapacity',
            activeColor: const Color(0xFF166C5D),
            onChanged: onCapacityChanged,
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 760;
              if (rooms.isEmpty) {
                return const _EmptyRooms();
              }
              return Wrap(
                spacing: 14,
                runSpacing: 14,
                children: List.generate(rooms.length, (index) {
                  final width = isWide
                      ? (constraints.maxWidth - 28) / 3
                      : constraints.maxWidth;
                  return SizedBox(
                    width: width,
                    child: _RoomCard(
                      room: rooms[index],
                      selected: selectedRoom == index,
                      isFavorite: favoriteRooms.contains(rooms[index].code),
                      compact: compactCards,
                      onTap: () => onRoomSelected(index),
                      onFavorite: () => onFavoriteToggled(rooms[index]),
                      onQuickBook: () => onQuickBook(rooms[index]),
                    ),
                  );
                }),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _InlineNotice extends StatelessWidget {
  const _InlineNotice({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7E8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFF8D795)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFC78716), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyRooms extends StatelessWidget {
  const _EmptyRooms();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7E8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFF8D795)),
      ),
      child: const Row(
        children: [
          Icon(Icons.search_off_outlined, color: Color(0xFFC78716)),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Tidak ada ruangan yang cocok. Turunkan kapasitas atau pilih gedung lain.',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  const _RoomCard({
    required this.room,
    required this.selected,
    required this.isFavorite,
    required this.compact,
    required this.onTap,
    required this.onFavorite,
    required this.onQuickBook,
  });

  final RoomInfo room;
  final bool selected;
  final bool isFavorite;
  final bool compact;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  final VoidCallback onQuickBook;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEAF8F3) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? const Color(0xFF166C5D) : const Color(0xFFE0E5EC),
            width: selected ? 2 : 1,
          ),
          boxShadow: [
            if (selected)
              const BoxShadow(
                color: Color(0x22166C5D),
                blurRadius: 18,
                offset: Offset(0, 10),
              ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    room.code,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: isFavorite ? 'Hapus favorit' : 'Tambah favorit',
                  onPressed: onFavorite,
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: Icon(
                      isFavorite ? Icons.star : Icons.star_border,
                      key: ValueKey(isFavorite),
                      color: isFavorite
                          ? const Color(0xFFF2B84B)
                          : const Color(0xFF667083),
                    ),
                  ),
                ),
                _StatusBadge(status: room.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${room.building} - ${room.floor}',
              style: const TextStyle(color: Color(0xFF687386)),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.groups_2_outlined, size: 18),
                const SizedBox(width: 7),
                Text('${room.capacity} orang'),
                const SizedBox(width: 14),
                const Icon(Icons.timer_outlined, size: 18),
                const SizedBox(width: 7),
                Expanded(child: Text(room.nextAgenda)),
              ],
            ),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 260),
              crossFadeState: compact
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              firstChild: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: room.facilities
                        .map(
                          (item) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F5F8),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              item,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: room.status == RoomStatus.booked
                          ? null
                          : onQuickBook,
                      icon: const Icon(Icons.flash_on_outlined),
                      label: const Text('Booking ruangan ini'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF166C5D),
                        side: const BorderSide(color: Color(0xFF166C5D)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              secondChild: const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final RoomStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = switch (status) {
      RoomStatus.available => (
        'Available',
        const Color(0xFF166C5D),
        Icons.check,
      ),
      RoomStatus.booked => (
        'Booked',
        const Color(0xFFDB4D66),
        Icons.lock_clock,
      ),
      RoomStatus.cleaning => (
        'Cleaning',
        const Color(0xFFC78716),
        Icons.cleaning_services,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterNote extends StatelessWidget {
  const _FooterNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF101820),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        children: [
          Icon(Icons.school_outlined, color: Color(0xFFF2B84B)),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Dibangun sebagai website Flutter untuk memvisualisasikan rancangan Inst4Class: Flutter frontend, Laravel API, MySQL, sinkronisasi real-time, dan buffer pembersihan otomatis.',
              style: TextStyle(color: Color(0xFFD8E1EA), height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.eyebrow,
    required this.title,
    required this.icon,
  });

  final String eyebrow;
  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF8F3),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: const Color(0xFF166C5D)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Eyebrow(text: eyebrow),
              const SizedBox(height: 4),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        color: Color(0xFF166C5D),
        fontSize: 12,
        fontWeight: FontWeight.w900,
        letterSpacing: 0,
      ),
    );
  }
}

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({required this.child, required this.padding});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .88),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: .72)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140B1520),
            blurRadius: 30,
            offset: Offset(0, 18),
          ),
        ],
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class _SignalBackgroundPainter extends CustomPainter {
  const _SignalBackgroundPainter(this.value);

  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final rect = Offset.zero & size;
    paint.shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFFF7F8FC),
        Color(0xFFEAF8F3),
        Color(0xFFFFF7E8),
        Color(0xFFF7F8FC),
      ],
    ).createShader(rect);
    canvas.drawRect(rect, paint);

    final linePaint = Paint()
      ..color = const Color(0x20166C5D)
      ..strokeWidth = 1;
    for (var i = 0; i < 11; i++) {
      final y = size.height * (i / 10);
      final wave = math.sin(value * math.pi * 2 + i) * 20;
      canvas.drawLine(
        Offset(0, y + wave),
        Offset(size.width, y - wave),
        linePaint,
      );
    }

    final dotPaint = Paint()..color = const Color(0x25166C5D);
    for (var i = 0; i < 20; i++) {
      final x =
          (size.width * ((i * 37) % 100) / 100) +
          math.sin(value * math.pi * 2 + i) * 16;
      final y =
          (size.height * ((i * 61) % 100) / 100) +
          math.cos(value * math.pi * 2 + i) * 16;
      canvas.drawCircle(Offset(x, y), 2.2 + (i % 4), dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SignalBackgroundPainter oldDelegate) {
    return oldDelegate.value != value;
  }
}

class _CelebrationPainter extends CustomPainter {
  const _CelebrationPainter(this.value);

  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    final colors = [
      const Color(0xFF166C5D),
      const Color(0xFFF2B84B),
      const Color(0xFFDB4D66),
      const Color(0xFF289AD6),
    ];
    for (var i = 0; i < 38; i++) {
      final progress = (value + i * .037) % 1;
      final x =
          size.width * ((i * 29) % 100) / 100 +
          math.sin(progress * math.pi * 2 + i) * 26;
      final y = size.height * progress * .72 + 28;
      final paint = Paint()
        ..color = colors[i % colors.length].withValues(alpha: 1 - progress)
        ..style = PaintingStyle.fill;
      final rect = Rect.fromCenter(
        center: Offset(x, y),
        width: 6 + (i % 3) * 3,
        height: 10 + (i % 4) * 2,
      );
      canvas.save();
      canvas.translate(rect.center.dx, rect.center.dy);
      canvas.rotate(progress * math.pi * 2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: rect.width,
            height: rect.height,
          ),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _CelebrationPainter oldDelegate) {
    return oldDelegate.value != value;
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../data/models/kos_model.dart';
import '../../data/repositories/kos_repository.dart';

/// Layar utama awal aplikasi KosFinder (shell T05).
///
/// Berfungsi sebagai kerangka navigasi utama dengan akses ke [AboutScreen],
/// serta menyediakan indikator pengujian koneksi awal dan fetch data kos dari Supabase.
class KosListScreen extends StatefulWidget {
  final KosRepository? kosRepository;

  const KosListScreen({super.key, this.kosRepository});

  @override
  State<KosListScreen> createState() => _KosListScreenState();
}

class _KosListScreenState extends State<KosListScreen> {
  bool _isLoading = false;
  bool _isConnected = false;
  String? _errorMessage;
  List<Kos> _kosList = [];

  KosRepository get _repository {
    if (widget.kosRepository != null) {
      return widget.kosRepository!;
    }
    try {
      return Provider.of<KosRepository>(context, listen: false);
    } catch (_) {
      return KosRepository();
    }
  }

  bool _canAttemptConnection(KosRepository repo) {
    if (AppConfig.isConfigured) return true;
    if (widget.kosRepository != null) return true;
    if (repo.client != null) return true;
    if (repo.runtimeType != KosRepository) return true;
    return false;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _testConnection();
    });
  }

  Future<void> _testConnection() async {
    final repo = _repository;

    if (!_canAttemptConnection(repo)) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isConnected = false;
        _errorMessage =
            'Supabase belum terkonfigurasi. Jalankan aplikasi dengan parameter --dart-define=SUPABASE_URL=... dan --dart-define=SUPABASE_ANON_KEY=...';
        _kosList = [];
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await repo.getAllKos();
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isConnected = true;
        _errorMessage = null;
        _kosList = list;
      });
    } catch (e) {
      if (!mounted) return;
      final message = e.toString().replaceFirst('KosRepositoryException: ', '');
      setState(() {
        _isLoading = false;
        _isConnected = false;
        _errorMessage = message;
        _kosList = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('KosFinder'),
        actions: [
          IconButton(
            key: const Key('about_screen_action_button'),
            icon: const Icon(Icons.info_outline),
            tooltip: 'Tentang Aplikasi',
            onPressed: () {
              Navigator.pushNamed(context, '/about');
            },
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _testConnection,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildConnectionStatusCard(theme),
                const SizedBox(height: 16),
                _buildConfigInfoCard(theme),
                const SizedBox(height: 16),
                _buildDataPreviewSection(theme),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConnectionStatusCard(ThemeData theme) {
    if (_isLoading) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                'Menguji koneksi ke Supabase...',
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_isConnected) {
      return Card(
        color: Colors.green.shade50,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: Colors.green.shade300),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    color: Colors.green.shade700,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Koneksi Supabase Berhasil',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.green.shade900,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Berhasil terhubung ke Supabase. Ditemukan ${_kosList.length} data kos dari database.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.green.shade800,
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                key: const Key('retest_connection_button'),
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Uji Ulang Koneksi'),
                onPressed: _testConnection,
              ),
            ],
          ),
        ),
      );
    }

    final isNotConfigured = !AppConfig.isConfigured &&
        widget.kosRepository == null &&
        _repository.client == null &&
        _repository.runtimeType == KosRepository;

    return Card(
      color: isNotConfigured ? Colors.amber.shade50 : theme.colorScheme.errorContainer,
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: isNotConfigured ? Colors.amber.shade300 : theme.colorScheme.error,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isNotConfigured ? Icons.warning_amber_rounded : Icons.error_outline_rounded,
                  color: isNotConfigured ? Colors.amber.shade900 : theme.colorScheme.onErrorContainer,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isNotConfigured ? 'Supabase Belum Dikonfigurasi' : 'Koneksi Gagal',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: isNotConfigured
                          ? Colors.amber.shade900
                          : theme.colorScheme.onErrorContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? 'Terjadi kesalahan saat menguji koneksi.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isNotConfigured
                    ? Colors.amber.shade900
                    : theme.colorScheme.onErrorContainer,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              key: const Key('retry_connection_button'),
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Coba Lagi'),
              onPressed: _testConnection,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfigInfoCard(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Informasi Konfigurasi Lingkungan',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Status Konfigurasi',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  AppConfig.isConfigured ? 'Terkonfigurasi' : 'Belum Dikonfigurasi',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppConfig.isConfigured ? Colors.green : Colors.orange,
                  ),
                ),
              ],
            ),
            const Divider(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Supabase URL',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    AppConfig.supabaseUrl.isNotEmpty
                        ? AppConfig.supabaseUrl
                        : '(Belum disetel)',
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataPreviewSection(ThemeData theme) {
    if (!_isConnected) {
      return const SizedBox.shrink();
    }

    if (_kosList.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Icon(
                Icons.folder_open_rounded,
                size: 40,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 8),
              Text(
                'Tabel Kos Masih Kosong',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Koneksi berhasil tetapi belum ada baris data pada tabel kos Supabase.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Daftar Kos (${_kosList.length} properti ditemukan)',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _kosList.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final kos = _kosList[index];
            return Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(
                    Icons.home_rounded,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                title: Text(
                  kos.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${kos.area} • Tipe: ${kos.type} • Kamar: ${kos.availableRooms}',
                ),
                trailing: Text(
                  'Rp${kos.pricePerMonth.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

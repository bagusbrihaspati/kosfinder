import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/kos_repository.dart';
import '../providers/auth_provider.dart';
import '../providers/owner_kos_provider.dart';
import '../widgets/kos_card.dart';
import 'kos_detail_screen.dart';

/// Layar Daftar Kos Milik Pemilik (T16).
///
/// Menampilkan hanya kos milik pemilik yang sedang login, state kosong jika
/// belum punya properti terdaftar, tombol logout di AppBar, serta tombol aksi
/// tambah kos (FAB).
class OwnerKosListScreen extends StatelessWidget {
  final OwnerKosProvider? ownerKosProvider;
  final AuthProvider? authProvider;
  final KosRepository? kosRepository;

  const OwnerKosListScreen({
    super.key,
    this.ownerKosProvider,
    this.authProvider,
    this.kosRepository,
  });

  @override
  Widget build(BuildContext context) {
    if (ownerKosProvider != null) {
      return ChangeNotifierProvider<OwnerKosProvider>.value(
        value: ownerKosProvider!,
        child: _OwnerKosListView(
          authProvider: authProvider,
        ),
      );
    }

    try {
      Provider.of<OwnerKosProvider>(context, listen: false);
      return _OwnerKosListView(
        authProvider: authProvider,
      );
    } catch (_) {
      // OwnerKosProvider belum tersedia di context induk
    }

    return ChangeNotifierProvider<OwnerKosProvider>(
      create: (ctx) {
        final repo = kosRepository ??
            () {
              try {
                return Provider.of<KosRepository>(ctx, listen: false);
              } catch (_) {
                return KosRepository();
              }
            }();
        return OwnerKosProvider(repository: repo);
      },
      child: _OwnerKosListView(
        authProvider: authProvider,
      ),
    );
  }
}

class _OwnerKosListView extends StatefulWidget {
  final AuthProvider? authProvider;

  const _OwnerKosListView({this.authProvider});

  @override
  State<_OwnerKosListView> createState() => _OwnerKosListViewState();
}

class _OwnerKosListViewState extends State<_OwnerKosListView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final auth = widget.authProvider ??
        () {
          try {
            return Provider.of<AuthProvider>(context, listen: false);
          } catch (_) {
            return null;
          }
        }();

    final userId = auth?.currentUserId ?? '';
    final provider = Provider.of<OwnerKosProvider>(context, listen: false);
    if (provider.isInitial) {
      provider.fetchOwnerKos(userId);
    }
  }

  Future<void> _handleLogout() async {
    final auth = widget.authProvider ??
        () {
          try {
            return Provider.of<AuthProvider>(context, listen: false);
          } catch (_) {
            return null;
          }
        }();

    if (auth != null) {
      await auth.logout();
    }

    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<OwnerKosProvider>();
    final auth = widget.authProvider ??
        () {
          try {
            return Provider.of<AuthProvider>(context, listen: false);
          } catch (_) {
            return null;
          }
        }();
    final userId = auth?.currentUserId ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kos Saya'),
        actions: [
          IconButton(
            key: const Key('owner_logout_button'),
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _handleLogout,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_kos_fab'),
        onPressed: () {
          // Navigasi ke form tambah kos pada Slice 5
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Fitur tambah kos segera hadir pada pembaruan berikutnya.'),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah Kos'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => provider.fetchOwnerKos(userId),
          child: _buildBody(context, provider, theme, userId),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    OwnerKosProvider provider,
    ThemeData theme,
    String userId,
  ) {
    if (provider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          key: Key('owner_kos_loading_indicator'),
        ),
      );
    }

    if (provider.isError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.cloud_off_outlined,
                size: 64,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                'Terjadi Kesalahan',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                provider.errorMessage ?? 'Gagal memuat data kos milik Anda.',
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.colorScheme.error),
              ),
              const SizedBox(height: 16),
              FilledButton.tonalIcon(
                key: const Key('owner_kos_retry_button'),
                onPressed: () => provider.fetchOwnerKos(userId),
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.isEmpty || provider.kosList.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(32.0),
          child: Column(
            key: const Key('owner_kos_empty_state'),
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.home_work_outlined,
                size: 80,
                color: theme.colorScheme.outline,
              ),
              const SizedBox(height: 16),
              Text(
                'Belum ada kos yang didaftarkan',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Daftarkan properti kos Anda sekarang agar dapat ditemukan oleh pencari kos.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16.0),
      itemCount: provider.kosList.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final kos = provider.kosList[index];
        return KosCard(
          key: Key('owner_kos_card_${kos.id}'),
          kos: kos,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => KosDetailScreen(kos: kos),
              ),
            );
          },
        );
      },
    );
  }
}

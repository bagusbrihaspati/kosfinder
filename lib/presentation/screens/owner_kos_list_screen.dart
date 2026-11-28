import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/kos_model.dart';
import '../../data/repositories/kos_repository.dart';
import '../providers/auth_provider.dart';
import '../providers/kos_list_provider.dart';
import '../providers/owner_kos_provider.dart';
import '../widgets/kos_card.dart';
import 'kos_detail_screen.dart';
import 'kos_form_screen.dart';

/// Layar Daftar Kos Milik Pemilik (T16, T19, T20).
///
/// Menampilkan hanya kos milik pemilik yang sedang login, state kosong jika
/// belum punya properti terdaftar, tombol logout di AppBar, tombol FAB tambah kos,
/// aksi edit menuju [KosFormScreen], serta aksi hapus permanen dengan konfirmasi [AlertDialog].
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
          kosRepository: kosRepository,
        ),
      );
    }

    try {
      Provider.of<OwnerKosProvider>(context, listen: false);
      return _OwnerKosListView(
        authProvider: authProvider,
        kosRepository: kosRepository,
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
        kosRepository: kosRepository,
      ),
    );
  }
}

class _OwnerKosListView extends StatefulWidget {
  final AuthProvider? authProvider;
  final KosRepository? kosRepository;

  const _OwnerKosListView({
    this.authProvider,
    this.kosRepository,
  });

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

  Future<void> _navigateToCreate(OwnerKosProvider provider, String userId) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => KosFormScreen(
          ownerKosProvider: provider,
          kosRepository: widget.kosRepository,
          ownerId: userId,
        ),
      ),
    );

    if (result == true && mounted) {
      try {
        context.read<KosListProvider>().fetchAllKos();
      } catch (_) {}
    }
  }

  Future<void> _navigateToEdit(Kos kos, OwnerKosProvider provider, String userId) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => KosFormScreen(
          kos: kos,
          ownerKosProvider: provider,
          kosRepository: widget.kosRepository,
          ownerId: userId,
        ),
      ),
    );

    if (result == true && mounted) {
      try {
        context.read<KosListProvider>().fetchAllKos();
      } catch (_) {}
    }
  }

  Future<void> _confirmDelete(Kos kos, OwnerKosProvider provider) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const Key('delete_confirmation_dialog'),
        title: const Text('Konfirmasi Hapus'),
        content: Text(
          'Apakah Anda yakin ingin menghapus kos "${kos.name}" secara permanen? Data yang dihapus tidak dapat dipulihkan.',
        ),
        actions: [
          TextButton(
            key: const Key('cancel_delete_button'),
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            key: const Key('confirm_delete_button'),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final success = await provider.deleteKos(kos.id);
      if (!mounted) return;

      if (success) {
        try {
          context.read<KosListProvider>().fetchAllKos();
        } catch (_) {}
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Kos "${kos.name}" berhasil dihapus.'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              provider.errorMessage ?? 'Gagal menghapus kos karena masalah jaringan.',
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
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
        onPressed: () => _navigateToCreate(provider, userId),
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
        return Card(
          clipBehavior: Clip.antiAlias,
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              KosCard(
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
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      key: Key('edit_kos_button_${kos.id}'),
                      onPressed: () => _navigateToEdit(kos, provider, userId),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Ubah'),
                    ),
                    const SizedBox(width: 8),
                    TextButton.icon(
                      key: Key('delete_kos_button_${kos.id}'),
                      style: TextButton.styleFrom(
                        foregroundColor: theme.colorScheme.error,
                      ),
                      onPressed: () => _confirmDelete(kos, provider),
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: const Text('Hapus'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

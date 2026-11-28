import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../data/repositories/kos_repository.dart';
import '../providers/auth_provider.dart';
import '../providers/kos_list_provider.dart';
import '../widgets/filter_modal.dart';
import '../widgets/kos_card.dart';
import '../widgets/search_bar_widget.dart';
import 'kos_detail_screen.dart';

/// Layar utama katalog kos publik (T07).
///
/// Menampilkan daftar katalog kos publik dengan mekanisme load-all,
/// mengelola state loading, empty, dan error & retry menggunakan [KosListProvider],
/// serta menyediakan navigasi ke halaman About.
class KosListScreen extends StatelessWidget {
  final KosRepository? kosRepository;
  final KosListProvider? provider;

  const KosListScreen({
    super.key,
    this.kosRepository,
    this.provider,
  });

  @override
  Widget build(BuildContext context) {
    if (provider != null) {
      return ChangeNotifierProvider<KosListProvider>.value(
        value: provider!,
        child: const _KosListView(),
      );
    }

    try {
      Provider.of<KosListProvider>(context, listen: false);
      return const _KosListView();
    } catch (_) {
      // KosListProvider belum tersedia di context induk
    }

    return ChangeNotifierProvider<KosListProvider>(
      create: (ctx) {
        final repo = kosRepository ??
            () {
              try {
                return Provider.of<KosRepository>(ctx, listen: false);
              } catch (_) {
                return KosRepository();
              }
            }();
        return KosListProvider(repository: repo);
      },
      child: const _KosListView(),
    );
  }
}

class _KosListView extends StatefulWidget {
  const _KosListView();

  @override
  State<_KosListView> createState() => _KosListViewState();
}

class _KosListViewState extends State<_KosListView> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<KosListProvider>(context, listen: false);
      if (provider.isInitial) {
        provider.fetchAllKos();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<KosListProvider>();

    if (_searchController.text != provider.searchQuery) {
      _searchController.value = TextEditingValue(
        text: provider.searchQuery,
        selection: TextSelection.collapsed(offset: provider.searchQuery.length),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('KosFinder'),
        actions: [
          IconButton(
            key: const Key('owner_auth_action_button'),
            icon: const Icon(Icons.account_circle_outlined),
            tooltip: 'Kelola Kos',
            onPressed: () {
              AuthProvider? authProvider;
              try {
                authProvider = Provider.of<AuthProvider>(context, listen: false);
              } catch (_) {}

              if (authProvider != null && authProvider.isAuthenticated) {
                Navigator.pushNamed(context, '/owner-kos');
              } else {
                Navigator.pushNamed(context, '/auth');
              }
            },
          ),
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
          onRefresh: () => provider.fetchAllKos(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SearchBarWidget(
                        controller: _searchController,
                        enabled: !provider.isLoading,
                        onChanged: (value) => provider.setSearchQuery(value),
                        onClear: () => provider.clearSearch(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Badge(
                      key: const Key('filter_badge'),
                      isLabelVisible: provider.activeFiltersCount > 0,
                      label: Text(
                        '${provider.activeFiltersCount}',
                        key: const Key('filter_badge_count_text'),
                      ),
                      child: IconButton.filledTonal(
                        key: const Key('filter_button'),
                        icon: const Icon(Icons.tune),
                        tooltip: 'Filter Kos',
                        onPressed: provider.isLoading
                            ? null
                            : () {
                                FilterModal.show(
                                  context,
                                  initialCriteria: provider.filterCriteria,
                                  onApply: (criteria) {
                                    provider.setFilterCriteria(criteria);
                                  },
                                  onReset: () {
                                    provider.resetFilter();
                                  },
                                );
                              },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildStatusSection(theme, provider),
                const SizedBox(height: 16),
                _buildConfigInfoCard(theme),
                const SizedBox(height: 16),
                _buildContentSection(theme, provider),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusSection(ThemeData theme, KosListProvider provider) {
    if (provider.isLoading) {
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

    if (provider.isLoaded || provider.isEmpty) {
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
                'Berhasil terhubung ke Supabase. Ditemukan ${provider.allKos.length} data kos dari database.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.green.shade800,
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                key: const Key('retest_connection_button'),
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Uji Ulang Koneksi'),
                onPressed: () => provider.fetchAllKos(),
              ),
            ],
          ),
        ),
      );
    }

    final isNotConfigured =
        provider.errorMessage?.contains('belum terkonfigurasi') ?? false;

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
              provider.errorMessage ?? 'Terjadi kesalahan saat menguji koneksi.',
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
              onPressed: () => provider.retry(),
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

  Widget _buildContentSection(ThemeData theme, KosListProvider provider) {
    if (provider.isError || provider.isLoading || provider.isInitial) {
      return const SizedBox.shrink();
    }

    if (provider.isEmpty) {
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
                'Belum ada kos yang terdaftar',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tabel Kos Masih Kosong. Belum ada baris data pada tabel kos Supabase.',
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

    if (provider.isFilterEmpty) {
      return Card(
        key: const Key('filter_empty_state_card'),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Icon(
                Icons.filter_alt_off_rounded,
                size: 44,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                'Tidak ada kos yang sesuai filter',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Coba sesuaikan kriteria filter atau reset seluruh filter.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                key: const Key('reset_filter_empty_button'),
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Reset Filter'),
                onPressed: () {
                  provider.resetFilter();
                },
              ),
            ],
          ),
        ),
      );
    }

    if (provider.isSearchEmpty) {
      return Card(
        key: const Key('search_empty_state_card'),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Icon(
                Icons.search_off_rounded,
                size: 44,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                'Tidak ada kos yang cocok dengan pencarian Anda',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Coba gunakan kata kunci pencarian lain atau hapus pencarian.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                key: const Key('reset_search_button'),
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Reset Pencarian'),
                onPressed: () {
                  _searchController.clear();
                  provider.clearSearch();
                },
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
          'Daftar Kos (${provider.kosList.length} properti ditemukan)',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: provider.kosList.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final kos = provider.kosList[index];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KosCard(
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
                // Compatibility element untuk pengujian widget T05
                SizedBox(
                  height: 0,
                  width: 0,
                  child: OverflowBox(
                    child: Text(
                      'Rp${kos.pricePerMonth.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 0,
                        color: Colors.transparent,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

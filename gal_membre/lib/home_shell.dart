import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'dashboard_page.dart';
import 'data.dart';
import 'feed_pages.dart';
import 'projects_page.dart';
import 'roi_page.dart';
import 'theme.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  MemberProfile? _member;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final profile = await MemberRepository(Supabase.instance.client).loadProfile();
      if (profile == null || profile.status == 'suspended') {
        await Supabase.instance.client.auth.signOut();
        return;
      }
      if (mounted) setState(() => _member = profile);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final member = _member;
    if (_error != null) return Scaffold(body: Center(child: Text(_error!)));
    if (member == null) return const Scaffold(body: Center(child: CircularProgressIndicator(color: GalColors.primary)));

    final pages = [
      DashboardPage(member: member, onOpen: (index) => setState(() => _index = index)),
      const ProjectsPage(type: 'chantier', title: 'Chantiers', emptyTitle: 'Aucun chantier disponible', emptyText: 'Les nouveaux chantiers apparaîtront ici'),
      const ProjectsPage(type: 'conception', title: 'Conceptions', emptyTitle: 'Aucune conception disponible', emptyText: 'Les nouvelles conceptions apparaîtront ici'),
      const AnnouncementsPage(),
      MessagesPage(member: member),
      const RoiPage(),
    ];
    const labels = ['Tableau de bord', 'Chantiers', 'Conceptions', 'Annonces', 'Messages', 'Règlement'];
    const icons = [Icons.dashboard_outlined, Icons.apartment_outlined, Icons.architecture_outlined, Icons.campaign_outlined, Icons.mail_outline, Icons.menu_book_outlined];

    return Scaffold(
      backgroundColor: GalColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: Row(
          children: [
            ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.asset('assets/logo.jpg', width: 36, height: 36, fit: BoxFit.cover)),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ESPACE MEMBRES', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                Text('Votre espace personnel', style: TextStyle(fontSize: 11, color: GalColors.muted)),
              ],
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Center(
              child: CircleAvatar(
                backgroundColor: GalColors.primary,
                child: Text(member.name.isEmpty ? 'A' : member.name[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
              ),
            ),
          ),
          IconButton(tooltip: 'Déconnexion', onPressed: () => Supabase.instance.client.auth.signOut(), icon: const Icon(Icons.logout, color: GalColors.muted)),
        ],
      ),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        indicatorColor: GalColors.primaryLight,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: [
          for (var i = 0; i < labels.length; i++)
            NavigationDestination(icon: Icon(icons[i]), selectedIcon: Icon(icons[i], color: GalColors.primary), label: labels[i]),
        ],
      ),
    );
  }
}

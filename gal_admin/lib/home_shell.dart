import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'analytics_page.dart';
import 'dashboard_page.dart';
import 'models.dart';
import 'resource_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  late final List<_Destination> _destinations = [
    _Destination('Tableau de bord', Icons.dashboard_outlined, DashboardPage(leading: _menu)),
    _Destination('Visites', Icons.insights_outlined, AnalyticsPage(leading: _menu)),
    _Destination('Vidéos', Icons.smart_display_outlined, ResourcePage(leading: _menu, section: const SectionDef(label: 'Vidéos', icon: Icons.smart_display_outlined, table: 'videos', fields: videoFields))),
    _Destination('Formations', Icons.school_outlined, ResourcePage(leading: _menu, section: const SectionDef(label: 'Formations', icon: Icons.school_outlined, table: 'formations', fields: formationFields))),
    _Destination('Machines', Icons.precision_manufacturing_outlined, ResourcePage(leading: _menu, section: const SectionDef(label: 'Machines', icon: Icons.precision_manufacturing_outlined, table: 'machines', fields: machineFields, titleKey: 'name'))),
    _Destination('Chantiers', Icons.apartment_outlined, ResourcePage(leading: _menu, section: const SectionDef(label: 'Chantiers', icon: Icons.apartment_outlined, table: 'projects', fields: projectFields, fixedColumn: 'type', fixedValue: 'chantier'))),
    _Destination('Conceptions', Icons.architecture_outlined, ResourcePage(leading: _menu, section: const SectionDef(label: 'Conceptions', icon: Icons.architecture_outlined, table: 'projects', fields: projectFields, fixedColumn: 'type', fixedValue: 'conception'))),
    _Destination('Blog', Icons.article_outlined, ResourcePage(leading: _menu, section: const SectionDef(label: 'Blog', icon: Icons.article_outlined, table: 'blog_posts', fields: blogFields, orderBy: 'date'))),
    _Destination('Inscriptions', Icons.how_to_reg_outlined, ResourcePage(leading: _menu, section: const SectionDef(label: 'Inscriptions formations', icon: Icons.how_to_reg_outlined, table: 'formation_reservations', fields: statusFields, canCreate: false, titleKey: 'name'))),
    _Destination('Réservations', Icons.event_outlined, ResourcePage(leading: _menu, section: const SectionDef(label: 'Réservations machines', icon: Icons.event_outlined, table: 'machine_reservations', fields: statusFields, canCreate: false, titleKey: 'user_name'))),
    _Destination('Membres', Icons.groups_outlined, ResourcePage(leading: _menu, section: const SectionDef(label: 'Membres', icon: Icons.groups_outlined, table: 'members', fields: memberFields, orderBy: 'name', titleKey: 'name'), customSave: (values, id) => saveMember(Supabase.instance.client, values, id))),
    _Destination('Messages', Icons.mail_outline, ResourcePage(leading: _menu, section: const SectionDef(label: 'Messages', icon: Icons.mail_outline, table: 'messages', fields: messageFields, orderBy: 'sent_at', titleKey: 'subject'))),
    _Destination('Annonces', Icons.campaign_outlined, ResourcePage(leading: _menu, section: const SectionDef(label: 'Annonces', icon: Icons.campaign_outlined, table: 'announcements', fields: announcementFields, orderBy: 'sent_at'))),
    _Destination('Newsletter', Icons.mark_email_read_outlined, ResourcePage(leading: _menu, section: const SectionDef(label: 'Newsletter', icon: Icons.mark_email_read_outlined, table: 'newsletter_subscribers', fields: [FieldSpec('email', 'Email', required: true)], orderBy: 'subscribed_at', canEdit: false, titleKey: 'email'))),
    _Destination('Contacts', Icons.contact_mail_outlined, ResourcePage(leading: _menu, section: const SectionDef(label: 'Contacts', icon: Icons.contact_mail_outlined, table: 'contact_messages', fields: contactFields, canCreate: false, titleKey: 'name'))),
  ];

  Widget get _menu => _MenuButton(_scaffoldKey);

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final page = _destinations[_index].page;

    if (wide) {
      final extended = MediaQuery.sizeOf(context).width >= 1200;
      return Scaffold(
        body: Row(
          children: [
            SizedBox(
              width: extended ? 250 : 76,
              child: Material(
                color: Theme.of(context).colorScheme.surfaceContainer,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset('assets/logo.jpg', width: 40, height: 40, fit: BoxFit.cover),
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        children: [
                          for (var i = 0; i < _destinations.length; i++)
                            ListTile(
                              selected: i == _index,
                              leading: Icon(_destinations[i].icon),
                              title: extended ? Text(_destinations[i].label) : null,
                              onTap: () => setState(() => _index = i),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Quitter',
                      onPressed: () => Supabase.instance.client.auth.signOut(),
                      icon: const Icon(Icons.logout),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: page),
          ],
        ),
      );
    }

    return Scaffold(
      key: _scaffoldKey,
      body: page,
      drawer: NavigationDrawer(
        selectedIndex: _index,
        onDestinationSelected: (index) {
          setState(() => _index = index);
          Navigator.pop(context);
        },
        children: [
          DrawerHeader(
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset('assets/logo.jpg', width: 48, height: 48, fit: BoxFit.cover),
                ),
                const SizedBox(width: 12),
                const Text('GAL Admin'),
              ],
            ),
          ),
          for (var i = 0; i < _destinations.length; i++)
            NavigationDrawerDestination(
              icon: Icon(_destinations[i].icon),
              label: Text(_destinations[i].label),
            ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Quitter'),
            onTap: () => Supabase.instance.client.auth.signOut(),
          ),
        ],
      ),
    );
  }
}

class _Destination {
  const _Destination(this.label, this.icon, this.page);
  final String label;
  final IconData icon;
  final Widget page;
}

class _MenuButton extends StatelessWidget {
  const _MenuButton(this.scaffoldKey);

  final GlobalKey<ScaffoldState> scaffoldKey;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width >= 900) return const SizedBox.shrink();
    return IconButton(
      icon: const Icon(Icons.menu),
      onPressed: () => scaffoldKey.currentState?.openDrawer(),
    );
  }
}

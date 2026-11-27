import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'analytics_page.dart';
import 'dashboard_page.dart';
import 'models.dart';
import 'resource_page.dart';
import 'theme.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  late final List<_Destination> _destinations = [
    _Destination('Pilotage', 'Tableau de bord', Icons.dashboard_outlined, (open) => DashboardPage(onOpen: open)),
    _Destination('Pilotage', 'Visites', Icons.insights_outlined, (_) => const AnalyticsPage()),
    _Destination('Contenu', 'Vidéos', Icons.smart_display_outlined, (_) => const ResourcePage(section: _videos)),
    _Destination('Contenu', 'Formations', Icons.school_outlined, (_) => const ResourcePage(section: _formations)),
    _Destination('Contenu', 'Machines', Icons.precision_manufacturing_outlined, (_) => const ResourcePage(section: _machines)),
    _Destination('Contenu', 'Chantiers', Icons.apartment_outlined, (_) => const ResourcePage(section: _chantiers)),
    _Destination('Contenu', 'Conceptions', Icons.architecture_outlined, (_) => const ResourcePage(section: _conceptions)),
    _Destination('Contenu', 'Blog', Icons.article_outlined, (_) => const ResourcePage(section: _blog)),
    _Destination('Demandes', 'Inscriptions', Icons.how_to_reg_outlined, (_) => const ResourcePage(section: _inscriptions)),
    _Destination('Demandes', 'Réservations', Icons.event_outlined, (_) => const ResourcePage(section: _reservations)),
    _Destination('Communauté', 'Membres', Icons.groups_outlined, (_) => ResourcePage(section: _members, customSave: (values, id) => saveMember(Supabase.instance.client, values, id))),
    _Destination('Communauté', 'Messages', Icons.mail_outline, (_) => const ResourcePage(section: _messages)),
    _Destination('Communauté', 'Annonces', Icons.campaign_outlined, (_) => const ResourcePage(section: _announcements)),
    _Destination('Communauté', 'Newsletter', Icons.mark_email_read_outlined, (_) => const ResourcePage(section: _newsletter)),
    _Destination('Communauté', 'Contacts', Icons.contact_mail_outlined, (_) => const ResourcePage(section: _contacts)),
  ];

  void _open(String label) {
    final index = _destinations.indexWhere((item) => item.label == label);
    if (index >= 0) setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 980;
    final current = _destinations[_index];
    final email = Supabase.instance.client.auth.currentUser?.email ?? 'Admin';

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: GalColors.bg,
      drawer: wide ? null : Drawer(child: _Sidebar(destinations: _destinations, index: _index, email: email, onSelect: (index) {
        setState(() => _index = index);
        Navigator.pop(context);
      })),
      body: Row(
        children: [
          if (wide)
            SizedBox(
              width: 280,
              child: _Sidebar(destinations: _destinations, index: _index, email: email, onSelect: (index) => setState(() => _index = index)),
            ),
          Expanded(
            child: Column(
              children: [
                _TopBar(
                  title: current.label,
                  email: email,
                  showMenu: !wide,
                  onMenu: () => _scaffoldKey.currentState?.openDrawer(),
                ),
                Expanded(child: current.page(_open)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Destination {
  const _Destination(this.group, this.label, this.icon, this.page);
  final String group;
  final String label;
  final IconData icon;
  final Widget Function(void Function(String label) open) page;
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.destinations, required this.index, required this.email, required this.onSelect});

  final List<_Destination> destinations;
  final int index;
  final String email;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<int>>{};
    for (var i = 0; i < destinations.length; i++) {
      groups.putIfAbsent(destinations[i].group, () => []).add(i);
    }
    return Material(
      color: Colors.white,
      child: DecoratedBox(
        decoration: const BoxDecoration(border: Border(right: BorderSide(color: GalColors.border))),
        child: Column(
          children: [
            Container(
              height: 70,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: GalColors.border))),
              child: Row(
                children: [
                  ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.asset('assets/logo.jpg', width: 36, height: 36, fit: BoxFit.cover)),
                  const SizedBox(width: 12),
                  const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('GAL Admin', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: GalColors.text, height: 1.1)),
                      Text('ADMINISTRATION', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: GalColors.muted, letterSpacing: 0.8)),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
                children: [
                  for (final group in groups.entries) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 12, 10, 6),
                      child: Text(group.key.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF94A3B8), letterSpacing: 0.8)),
                    ),
                    for (final i in group.value)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Material(
                          color: i == index ? GalColors.primaryLight : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          child: ListTile(
                            dense: true,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            leading: Icon(destinations[i].icon, size: 20, color: i == index ? GalColors.primary : const Color(0xFF94A3B8)),
                            title: Text(
                              destinations[i].label,
                              style: TextStyle(fontSize: 14, fontWeight: i == index ? FontWeight.w600 : FontWeight.w500, color: i == index ? GalColors.primaryDark : GalColors.muted),
                            ),
                            onTap: () => onSelect(i),
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(color: GalColors.bg, border: Border(top: BorderSide(color: GalColors.border))),
              child: Row(
                children: [
                  Expanded(child: Text(email, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: GalColors.muted))),
                  IconButton(tooltip: 'Quitter', onPressed: () => Supabase.instance.client.auth.signOut(), icon: const Icon(Icons.logout, color: GalColors.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title, required this.email, required this.showMenu, required this.onMenu});

  final String title;
  final String email;
  final bool showMenu;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: GalColors.border))),
      child: Row(
        children: [
          if (showMenu) IconButton(onPressed: onMenu, icon: const Icon(Icons.menu, color: GalColors.muted)),
          const Text('Admin', style: TextStyle(color: GalColors.muted, fontWeight: FontWeight.w500)),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('/', style: TextStyle(color: Color(0xFFCBD5E1)))),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600, color: GalColors.text)),
          const Spacer(),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(email, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const Text('Administrateur', style: TextStyle(fontSize: 12, color: GalColors.muted)),
            ],
          ),
        ],
      ),
    );
  }
}

const _videos = SectionDef(
  label: 'Gestion des vidéos',
  subtitle: 'Gérez les tutoriels et vidéos de formation de la plateforme.',
  icon: Icons.smart_display_outlined,
  table: 'videos',
  fields: videoFields,
  columns: [
    ColumnSpec('Miniature', ['thumbnail'], image: true),
    ColumnSpec('Titre', ['title']),
    ColumnSpec('Catégorie', ['category']),
    ColumnSpec('Durée', ['durationSeconds'], duration: true),
  ],
);

const _formations = SectionDef(
  label: 'Gestion des formations',
  subtitle: 'Programmes, niveaux, durées et tarifs proposés par le GAL.',
  icon: Icons.school_outlined,
  table: 'formations',
  fields: formationFields,
  columns: [
    ColumnSpec('Titre', ['title']),
    ColumnSpec('Niveau', ['level']),
    ColumnSpec('Durée', ['duration']),
    ColumnSpec('Prix', ['price']),
  ],
);

const _machines = SectionDef(
  label: 'Catalogue machines',
  subtitle: 'Location et vente des équipements.',
  icon: Icons.precision_manufacturing_outlined,
  table: 'machines',
  fields: machineFields,
  titleKey: 'name',
  columns: [
    ColumnSpec('Image', ['image'], image: true),
    ColumnSpec('Nom', ['name']),
    ColumnSpec('Catégorie', ['category']),
    ColumnSpec('Prix', ['priceRange']),
    ColumnSpec('Statut', ['status']),
  ],
);

const _chantiers = SectionDef(
  label: 'Chantiers',
  subtitle: 'Projets de type chantier enregistrés dans projects.',
  icon: Icons.apartment_outlined,
  table: 'projects',
  fields: projectFields,
  fixedColumn: 'type',
  fixedValue: 'chantier',
  columns: [
    ColumnSpec('Aperçu', ['image'], image: true),
    ColumnSpec('Titre', ['title']),
    ColumnSpec('Description', ['description']),
    ColumnSpec('Date', ['date_debut', 'created_at'], date: true),
  ],
);

const _conceptions = SectionDef(
  label: 'Conceptions',
  subtitle: 'Projets de type conception enregistrés dans projects.',
  icon: Icons.architecture_outlined,
  table: 'projects',
  fields: projectFields,
  fixedColumn: 'type',
  fixedValue: 'conception',
  columns: [
    ColumnSpec('Aperçu', ['image'], image: true),
    ColumnSpec('Titre', ['title']),
    ColumnSpec('Description', ['description']),
    ColumnSpec('Date', ['date_debut', 'created_at'], date: true),
  ],
);

const _blog = SectionDef(
  label: 'Blog',
  subtitle: 'Articles et actualités publiés sur le site.',
  icon: Icons.article_outlined,
  table: 'blog_posts',
  fields: blogFields,
  orderBy: 'date',
  columns: [
    ColumnSpec('Image', ['image'], image: true),
    ColumnSpec('Titre', ['title']),
    ColumnSpec('Catégorie', ['category']),
    ColumnSpec('Auteur', ['author']),
    ColumnSpec('Date', ['date', 'created_at'], date: true),
  ],
);

const _inscriptions = SectionDef(
  label: 'Inscriptions formations',
  subtitle: 'Demandes de participation lues dans formation_reservations.',
  icon: Icons.how_to_reg_outlined,
  table: 'formation_reservations',
  fields: statusFields,
  canCreate: false,
  canConfirm: true,
  titleKey: 'name',
  columns: [
    ColumnSpec('Date', ['created_at'], date: true),
    ColumnSpec('Participant', ['name']),
    ColumnSpec('Formation', ['formation_title']),
    ColumnSpec('Contact', ['email', 'phone']),
    ColumnSpec('Niveau', ['level']),
    ColumnSpec('Statut', ['status']),
  ],
);

const _reservations = SectionDef(
  label: 'Réservations machines',
  subtitle: 'Demandes de réservation lues dans machine_reservations.',
  icon: Icons.event_outlined,
  table: 'machine_reservations',
  fields: statusFields,
  canCreate: false,
  canConfirm: true,
  titleKey: 'user_name',
  columns: [
    ColumnSpec('Date', ['reservation_date', 'created_at'], date: true),
    ColumnSpec('Client', ['user_name']),
    ColumnSpec('Machine', ['machine_name']),
    ColumnSpec('Contact', ['user_email', 'user_phone']),
    ColumnSpec('Statut', ['status']),
  ],
);

const _members = SectionDef(
  label: 'Membres',
  subtitle: 'Artisans enregistrés dans members. Le mot de passe passe par Supabase Auth.',
  icon: Icons.groups_outlined,
  table: 'members',
  fields: memberFields,
  orderBy: 'name',
  titleKey: 'name',
  columns: [
    ColumnSpec('Nom', ['name']),
    ColumnSpec('Email', ['email']),
    ColumnSpec('Téléphone', ['phone']),
    ColumnSpec('Date', ['created_at'], date: true),
    ColumnSpec('Statut', ['status']),
  ],
);

const _messages = SectionDef(
  label: 'Messages',
  subtitle: 'Messages privés envoyés aux membres.',
  icon: Icons.mail_outline,
  table: 'messages',
  fields: messageFields,
  orderBy: 'sent_at',
  titleKey: 'subject',
  columns: [
    ColumnSpec('Date', ['sent_at'], date: true),
    ColumnSpec('Destinataire', ['recipient_id']),
    ColumnSpec('Sujet', ['subject']),
    ColumnSpec('Message', ['content']),
  ],
);

const _announcements = SectionDef(
  label: 'Annonces',
  subtitle: 'Annonces visibles par les membres.',
  icon: Icons.campaign_outlined,
  table: 'announcements',
  fields: announcementFields,
  orderBy: 'sent_at',
  columns: [
    ColumnSpec('Date', ['sent_at'], date: true),
    ColumnSpec('Sujet', ['title']),
    ColumnSpec('Message', ['content']),
    ColumnSpec('Priorité', ['priority']),
  ],
);

const _newsletter = SectionDef(
  label: 'Newsletter',
  subtitle: 'Adresses enregistrées dans newsletter_subscribers.',
  icon: Icons.mark_email_read_outlined,
  table: 'newsletter_subscribers',
  fields: [FieldSpec('email', 'Email', required: true)],
  orderBy: 'subscribed_at',
  canEdit: false,
  titleKey: 'email',
  columns: [
    ColumnSpec('Email', ['email']),
    ColumnSpec('Date', ['subscribed_at'], date: true),
    ColumnSpec('Statut', ['active']),
  ],
);

const _contacts = SectionDef(
  label: 'Contacts',
  subtitle: 'Messages reçus depuis le formulaire du site.',
  icon: Icons.contact_mail_outlined,
  table: 'contact_messages',
  fields: contactFields,
  canCreate: false,
  titleKey: 'name',
  columns: [
    ColumnSpec('Expéditeur', ['name']),
    ColumnSpec('Sujet', ['subject']),
    ColumnSpec('Date', ['created_at'], date: true),
    ColumnSpec('Statut', ['status']),
  ],
);

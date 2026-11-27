import 'package:flutter/material.dart';

import 'theme.dart';

class RoiPage extends StatelessWidget {
  const RoiPage({super.key});

  static const chapters = [
    (
      'Chapitre I : Dispositions générales',
      [
        ('Article 1 : Nature et Autorité', 'Le présent règlement définit les règles de fonctionnement, de discipline, de sécurité et de répartition financière au sein du G.A.L. L\'adhésion au Groupement en tant qu\'artisan partenaire ou technicien implique l\'acceptation totale de ce ROI. Le G.A.L. fonctionne comme une entreprise commerciale : la hiérarchie et les procédures doivent être respectées.'),
        ('Article 2 : Champ d\'application', 'Ce règlement s\'applique à tous les chantiers, ateliers et bureaux gérés par le Groupement, ainsi qu\'aux comportements des artisans vis-à-vis des clients publics et privés.'),
      ],
    ),
    (
      'Chapitre II : Organisation financière',
      [
        ('Article 3 : Modèle économique (règle des 30 %)', 'Aucun droit d\'entrée ou cotisation mensuelle n\'est exigé. Sur chaque facture payée par le client (hors matériaux), une retenue de 30 % est effectuée par le G.A.L. Les 70 % restants sont versés aux techniciens. Ces 30 % financent le marketing, l\'outillage lourd commun, les taxes étatiques et la réserve de garantie.'),
        ('Article 4 : Intégrité financière', 'Il est strictement interdit à un artisan d\'encaisser directement des fonds du client. Toutes les transactions doivent transiter par la Caisse Centrale. Toute fraude entraîne une exclusion définitive sans préavis.'),
      ],
    ),
    (
      'Chapitre III : Qualité et opérations',
      [
        ('Article 5 : Hiérarchie de chantier', 'Le Chef de Chantier désigné par la Direction est le seul décisionnaire technique sur site. Ses instructions opérationnelles sont impératives pour garantir la synchronisation des corps de métiers.'),
        ('Article 6 : Garantie de résultat', 'Toute malfaçon constatée relevant d\'une négligence manifeste sera corrigée aux frais exclusifs de l\'artisan responsable (main d\'œuvre et matériaux de remplacement).'),
      ],
    ),
    (
      'Chapitre IV : Éthique et sécurité',
      [
        ('Article 8 : Standards HSE', 'Le port des EPI (Équipements de Protection Individuelle) floqués GAL est obligatoire. L\'image de marque du Groupement repose sur le professionnalisme visuel de ses membres.'),
        ('Article 9 : Discipline', 'Tolérance zéro concernant la consommation de substances psychotropes sur les chantiers. Respect absolu de la vie privée du client et discrétion professionnelle totale.'),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('RÉPUBLIQUE DÉMOCRATIQUE DU CONGO', style: TextStyle(letterSpacing: 1.2, fontSize: 12, color: GalColors.muted, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        const Text('Règlement d\'ordre intérieur', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        const Text('Groupement des Artisans de Lubumbashi', style: TextStyle(color: GalColors.muted)),
        const SizedBox(height: 8),
        const Text('« L\'excellence par la discipline »', style: TextStyle(fontStyle: FontStyle.italic, color: GalColors.muted)),
        const SizedBox(height: 20),
        for (final chapter in chapters) ...[
          Text(chapter.$1, style: const TextStyle(fontWeight: FontWeight.w800, color: GalColors.primary)),
          const SizedBox(height: 10),
          for (final article in chapter.$2)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: const Color(0xFFFDFBF7), borderRadius: BorderRadius.circular(16), border: Border.all(color: GalColors.border)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(article.$1, style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text(article.$2, style: const TextStyle(height: 1.5)),
                ],
              ),
            ),
          const SizedBox(height: 8),
        ],
        const Text('Document certifié conforme — Le Comité de Direction', style: TextStyle(color: GalColors.muted, fontSize: 12)),
      ],
    );
  }
}

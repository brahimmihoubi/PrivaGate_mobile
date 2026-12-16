import 'package:equatable/equatable.dart';
import 'package:privagate_mobile/features/protection/domain/entities/protection_result.dart';

/// 4 one-click 100% synthetic Algerian banking presets (SRS FR-1).
class SyntheticPreset extends Equatable {
  final String id;
  final String title;
  final String subtitle;
  final String docCategory;
  final ProtectionMode recommendedMode;
  final String text;

  const SyntheticPreset({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.docCategory,
    required this.recommendedMode,
    required this.text,
  });

  static const List<SyntheticPreset> presets = [
    SyntheticPreset(
      id: 'plainte_ar',
      title: 'Plainte AR',
      subtitle: 'Arabic transfer dispute (Canonical Demo)',
      docCategory: 'text',
      recommendedMode: ProtectionMode.financial,
      text:
          'شكوى من السيد كريم بن علي (RIB: 007 99999 0012345678 97، الهاتف: 0551 23 45 67) حول رفض تحويل بقيمة 450,000 دج من حساب كريم بن علي (00799999001234567897) بتاريخ 12/12/2026.',
    ),
    SyntheticPreset(
      id: 'releve_fr',
      title: 'Relevé FR',
      subtitle: 'French statement with RIB, NIF & Email',
      docCategory: 'releve',
      recommendedMode: ProtectionMode.financial,
      text:
          'Relevé de compte — Titulaire: Mme Nadia Meziane, né(e) le 14/05/1988. RIB: 001 00605 0300001234 55, NIF: 099816012345678, Email: nadia.meziane@demo-dz.com, Tél: +213 661 88 99 10. Virement BNA reçu le 10/12/2026 pour 185,500 DZD.',
    ),
    SyntheticPreset(
      id: 'litige_mixte',
      title: 'Litige Mixte FR/AR',
      subtitle: 'Bilingual CCP, CIB Card & repeated RIB',
      docCategory: 'cheque',
      recommendedMode: ProtectionMode.financial,
      text:
          'Dossier litige chèque — Client: M. Walid Mansouri (CCP: 00123456/78, Carte CIB: 4532 1488 0343 6467). السيد وليد منصوري يطلب مراجعة اقتطاع 92,000 دج على حساب 007 99999 0012345678 97 (نفس الحساب 00799999001234567897) بتاريخ 11/12/2026.',
    ),
    SyntheticPreset(
      id: 'overmask_stress',
      title: 'Over-Mask Stress Test',
      subtitle: 'Compare Balanced vs. Strict utility loss',
      docCategory: 'versement',
      recommendedMode: ProtectionMode.strict,
      text:
          'Bon de versement urgent — Client: SARL Atlas Import (NIF: 001916098765432), gérant M. Samir Haddad, NIN: 109850123456789012, Tél: 0770 11 22 33. Montant: 1,250,000 DZD déposé le 13/12/2026 à l\'agence CPA Constantine.',
    ),
    SyntheticPreset(
      id: 'web_dz_banking',
      title: 'DZ Banking (Web)',
      subtitle: 'Arabic/French CCP, NIN, NIF, RIB & Email',
      docCategory: 'text',
      recommendedMode: ProtectionMode.financial,
      text:
          'محمد بن علي — compte CCP : 12345 67890 12345 67890\nNuméro national : 198742006531\nTéléphone : +213 555 01 23 45\nEmail : m.benali@example.dz\nAdresse : 12 Rue Didouche Mourad, Sétif\nNIF : 001 234 567 890 123\nRIB : 0079999900000123456789',
    ),
    SyntheticPreset(
      id: 'web_fr_statement',
      title: 'Financial FR (Web)',
      subtitle: 'Titulaire, CCP, RIP, Card & Account',
      docCategory: 'releve',
      recommendedMode: ProtectionMode.financial,
      text:
          'Titulaire : Amel Kaci\nDate de naissance : 14/02/1987\nAdresse : 25 avenue Mustapha Ishak Bacha, Alger\nTéléphone : 0555 12 34 56\nCourriel : amel.kaci@example.dz\nNuméro CCP : 98765 43210 98765 43210\nRIP : 007 999 99 00000123456789 12\nCarte : 4242 4242 4242 4242\nCompte : 0079999900000123456789',
    ),
  ];

  @override
  List<Object?> get props => [id, title, subtitle, docCategory, recommendedMode, text];
}

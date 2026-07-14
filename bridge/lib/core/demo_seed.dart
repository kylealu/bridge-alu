import 'enums.dart';
import '../models/opportunity.dart';
import '../models/startup.dart';
import '../repositories/opportunity_repository.dart';

// Dev-only demo helper: inserts a spread of realistic opportunities for [s] so
// the discovery feed looks populated during a demo. Triggered from a button
// that only appears in debug builds (see MyPostingsScreen). Not for production.
Future<void> seedDemoOpportunities(OpportunityRepository repo, Startup s) async {
  final samples = <Opportunity>[
    Opportunity(
      id: '', startupId: s.id, startupName: s.name, startupLogoUrl: s.logoUrl,
      title: 'Flutter Developer',
      description: 'Help build our mobile app screens and wire them to Firebase. You will ship real features that students use, and learn our state-management approach along the way.',
      category: 'Engineering', skillsRequired: ['Flutter', 'Dart', 'Firebase'],
      commitmentHrsPerWeek: 8, locationType: LocationType.onCampus, compensationType: CompensationType.stipend,
    ),
    Opportunity(
      id: '', startupId: s.id, startupName: s.name, startupLogoUrl: s.logoUrl,
      title: 'UX/UI Designer',
      description: 'Design clean, usable screens for our product. Work from user problems to wireframes to a polished Figma prototype our developers can build from.',
      category: 'Design', skillsRequired: ['Figma', 'UI', 'Prototyping'],
      commitmentHrsPerWeek: 6, locationType: LocationType.remote, compensationType: CompensationType.unpaid,
    ),
    Opportunity(
      id: '', startupId: s.id, startupName: s.name, startupLogoUrl: s.logoUrl,
      title: 'Growth Marketing Assistant',
      description: 'Grow our early user base on campus. Plan simple campaigns, write posts, and track what works so we can double down on it.',
      category: 'Marketing', skillsRequired: ['Social media', 'Copywriting'],
      commitmentHrsPerWeek: 5, locationType: LocationType.hybrid, compensationType: CompensationType.equity,
    ),
    Opportunity(
      id: '', startupId: s.id, startupName: s.name, startupLogoUrl: s.logoUrl,
      title: 'Data Analyst',
      description: 'Turn our raw usage data into clear insights. Build a few dashboards and help the team make decisions from real numbers rather than guesses.',
      category: 'Data', skillsRequired: ['Python', 'SQL', 'Analysis'],
      commitmentHrsPerWeek: 7, locationType: LocationType.remote, compensationType: CompensationType.stipend,
    ),
    Opportunity(
      id: '', startupId: s.id, startupName: s.name, startupLogoUrl: s.logoUrl,
      title: 'Content Writer',
      description: 'Write short, clear articles and product copy that explain what we do. Strong writing matters more than experience here.',
      category: 'Other', skillsRequired: ['Writing', 'Editing'],
      commitmentHrsPerWeek: 4, locationType: LocationType.remote, compensationType: CompensationType.unpaid,
    ),
    Opportunity(
      id: '', startupId: s.id, startupName: s.name, startupLogoUrl: s.logoUrl,
      title: 'Community Manager',
      description: 'Be the voice of our community. Answer questions, run a small events calendar, and keep early users engaged and heard.',
      category: 'Other', skillsRequired: ['Communication', 'Community'],
      commitmentHrsPerWeek: 5, locationType: LocationType.onCampus, compensationType: CompensationType.stipend,
    ),
  ];
  for (final o in samples) {
    await repo.create(o);
  }
}

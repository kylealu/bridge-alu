// Pure unit test of the client-side discovery filter. No Firebase, no mocks:
// the filter is a deterministic function of state, which is exactly why it is
// worth testing.
import 'package:flutter_test/flutter_test.dart';
import 'package:bridge/features/opportunities/discovery_cubit.dart';
import 'package:bridge/models/opportunity.dart';

Opportunity opp(String title, String category, List<String> skills) => Opportunity(
      id: title,
      startupId: 's',
      startupName: 'Acme',
      title: title,
      description: '',
      category: category,
      skillsRequired: skills,
    );

void main() {
  final all = [
    opp('Flutter Developer', 'Engineering', ['Flutter', 'Dart']),
    opp('Brand Designer', 'Design', ['Figma']),
    opp('Growth Marketer', 'Marketing', ['SEO']),
  ];

  test('category filter narrows the list', () {
    final state = DiscoveryState(loading: false, category: 'Design', all: all);
    expect(state.visible.length, 1);
    expect(state.visible.first.title, 'Brand Designer');
  });

  test('text query matches title, startup, or skill', () {
    final state = DiscoveryState(loading: false, query: 'flutter', all: all);
    expect(state.visible.length, 1);
    expect(state.visible.first.title, 'Flutter Developer');
  });

  test('no filters returns everything', () {
    final state = DiscoveryState(loading: false, all: all);
    expect(state.visible.length, 3);
  });
}

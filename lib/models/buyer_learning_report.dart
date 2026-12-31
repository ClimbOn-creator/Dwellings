import '../services/learning_profile_service.dart';
import '../services/site_content_service.dart';
import 'buyer_question_journey.dart';
import 'discover_question_journey.dart';
import 'learning_curriculum.dart';

enum BuyerReportSection {
  discover(
    'Discover',
    'Your ownership brief',
    'ownership-brief',
    'Bring these priorities into Prepare when you narrow down your target business.',
  ),
  prepare(
    'Prepare',
    'Your Buyer Blueprint',
    'buyer-blueprint',
    'Use these criteria to decide which listings deserve a closer look.',
  ),
  search(
    'Search and screen',
    'Your search brief',
    'search-brief',
    'Keep this brief handy when screening listings and contacting sellers.',
  );

  const BuyerReportSection(
    this.label,
    this.title,
    this.fileSlug,
    this.nextStep,
  );
  final String label, title, fileSlug, nextStep;
}

typedef BuyerReportGroup = ({
  String label,
  int total,
  List<({String label, String value})> responses,
});
typedef BuyerReportPriceBand = ({String label, bool selected});

/// A snapshot built from private Learning answers for both screen and PDF.
class BuyerReportData {
  BuyerReportData.fromProfile(this.section, LearningProfile profile)
    : groups = [
        for (final topic in switch (section) {
          BuyerReportSection.discover => _discoverTopics,
          BuyerReportSection.prepare => _prepareTopics,
          BuyerReportSection.search => _searchTopics,
        })
          (
            label: topic.label,
            total: topic.fields.length,
            responses: [
              for (final field in topic.fields)
                if (_response(profile, field) case final value?)
                  (label: field.label, value: value),
            ],
          ),
      ],
      priceBands = section == BuyerReportSection.prepare
          ? _priceBands(profile)
          : const [],
      completed = profile.completed.contains('${section.name}.journey.summary');

  final BuyerReportSection section;
  final List<BuyerReportGroup> groups;
  final List<BuyerReportPriceBand> priceBands;
  final bool completed;

  bool get hasResponses => groups.any((group) => group.responses.isNotEmpty);
  bool get available => hasResponses || completed;
  String get introduction => hasResponses
      ? section.nextStep
      : 'Your brief will take shape as you add responses. You can return and edit them anytime.';
}

List<BuyerReportPriceBand> _priceBands(LearningProfile profile) {
  const id = 'prepare.price-range';
  final selected = profile.choices(id).firstOrNull;
  final bands = _choicePrompts[id]!.choices.where(
    (choice) => choice.id != 'unsure',
  );
  if (!bands.any((band) => band.id == selected)) return const [];

  return [
    for (final band in bands)
      (
        label: SiteContentService.text(
          'learning.question.$id.option.${band.id}',
          band.label,
        ),
        selected: band.id == selected,
      ),
  ];
}

typedef _ReportField = ({String label, String id, String? previousNoteId});
typedef _ReportTopic = ({String label, List<_ReportField> fields});

_ReportField _field(String label, String id, {String? previousNoteId}) =>
    (label: label, id: id, previousNoteId: previousNoteId);

final _discoverTopics = <_ReportTopic>[
  (
    label: 'Why you want to buy',
    fields: [
      _field('Ownership goals', 'discover.ownership_goals'),
      _field('What matters in daily life', 'discover.life_priorities'),
      _field(
        'Your three-year picture',
        'discover.three_year_picture_choices',
        previousNoteId: 'discover.three_year_picture',
      ),
    ],
  ),
  (
    label: 'What would fit you',
    fields: [
      _field('Ownership model', 'discover.ownership_models'),
      _field('Role you’d like', 'discover.desired_roles'),
      _field('Business types to explore', 'discover.opportunity_styles'),
      _field('Features you value', 'discover.business_fit_factors'),
      _field(
        'Personal boundaries',
        'discover.personal_limit_choices',
        previousNoteId: 'discover.personal_limits',
      ),
    ],
  ),
  (
    label: 'Experience and support',
    fields: [
      _field('Strengths you bring', 'discover.self_reported_experience'),
      _field('Ways you’d consider buying', 'discover.acquisition_paths'),
      _field('Advisers you’d like on your team', 'discover.advisor_needs'),
    ],
  ),
];

final _prepareTopics = <_ReportTopic>[
  (
    label: 'Your target business',
    fields: [
      _field('Industries to explore', 'prepare.industry-shortlist'),
      _field('Search area', 'prepare.search-area'),
      _field('Geographic boundaries', 'prepare.location-boundary'),
      _field('Goals for the business', 'prepare.business-goal'),
      _field('Deal-breakers', 'prepare.deal-breakers'),
      _field('How you’ll test a deal-breaker', 'prepare.test-a-boundary'),
    ],
  ),
  (
    label: 'Your financial ranges',
    fields: [
      _field('Asking-price range', 'prepare.price-range'),
      _field('Yearly income you need', 'prepare.income-range'),
      _field('Cash you could contribute', 'prepare.equity-range'),
    ],
  ),
  (
    label: 'Your preparation plan',
    fields: [
      _field('Target timeline', 'prepare.target-date'),
      _field('Weekly time available', 'prepare.weekly-time'),
      _field('Gaps to close', 'prepare.obstacles'),
      _field('Your first action', 'prepare.first-action'),
    ],
  ),
];

final _searchTopics = <_ReportTopic>[
  (
    label: 'Where and when to look',
    fields: [
      _field('Places to find deals', 'search.search-routes'),
      _field('Your weekly routine', 'search.weekly-routine'),
    ],
  ),
  (
    label: 'What earns a closer look',
    fields: [
      _field('Fit, price and deal-breakers', 'search.fit-and-limits'),
      _field('Financial screening rules', 'search.financial-rules'),
    ],
  ),
  (
    label: 'How to start a conversation',
    fields: [_field('Your buyer introduction', 'search.buyer-introduction')],
  ),
];

final _choicePrompts = <String, LearningPrompt>{
  for (final question in discoverQuestions)
    if (question.profileKey case final key?) key: question.prompt,
  for (final page in discoverPromptPages) page.prompt.id: page.prompt,
  for (final prompt in discoverLimitsPrompts) prompt.id: prompt,
  for (final stage in [prepareQuestionStage, searchQuestionStage])
    for (final question in stage.questions)
      if (question.profileKey != null &&
          question.kind == DiscoverQuestionKind.profile)
        question.profileKey!: question.prompt,
};

String? _response(LearningProfile profile, _ReportField field) {
  final choices = profile.choices(field.id).toSet();
  final prompt = _choicePrompts[field.id];
  final labels = [
    if (prompt != null)
      for (final choice in prompt.choices)
        if (choices.contains(choice.id))
          SiteContentService.text(
            'learning.question.${prompt.id}.option.${choice.id}',
            choice.label,
          ),
  ].where((label) => label.trim().isNotEmpty);
  final note = profile.note(field.previousNoteId ?? field.id).trim();
  final parts = [
    if (labels.isNotEmpty) labels.join(', '),
    if (note.isNotEmpty) note,
  ];
  return parts.isEmpty ? null : parts.join('\n');
}

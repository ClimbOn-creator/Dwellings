import 'learning_track_content.dart';

class LearningChoice {
  const LearningChoice(this.id, this.label, {this.exclusive = false});
  final String id;
  final String label;
  final bool exclusive;
}

class LearningPrompt {
  const LearningPrompt(this.id, this.title, this.choices, {this.limit = 1});
  final String id;
  final String title;
  final List<LearningChoice> choices;
  final int limit;
  int get version => 1;
  String get signal => id.split('.').last;

  List<String> toggle(List<String> current, String id) {
    final choice = choices.firstWhere((c) => c.id == id);
    if (current.contains(id)) return current.where((v) => v != id).toList();
    if (limit == 1 || choice.exclusive) return [id];
    final next = current
        .where((v) => !choices.any((c) => c.id == v && c.exclusive))
        .toList();
    return next.length >= limit ? next : [...next, id];
  }
}

class LearningLesson {
  const LearningLesson(
    this.id,
    this.title,
    this.body,
    this.nextStep, {
    this.prompts = const [],
    this.steps = const [],
    this.example,
    this.overview = false,
  });
  final String id, title, body, nextStep;
  final List<LearningPrompt> prompts;
  final List<String> steps;
  final String? example;
  final bool overview;
}

// These IDs are permanent identities, independent of displayed wording.
const discoverLessons = <LearningLesson>[
  LearningLesson(
    'ownership-pathways',
    'Many ways into ownership',
    'You can start a business, buy an existing one, join a franchise, take over a family company, participate in a management or employee buyout, or buy a share of an existing business. Entrepreneurship through acquisition means buying an existing business to operate and develop. The right route depends on your goals, experience and resources.',
    'Start with the life you want ownership to support.',
    overview: true,
    steps: [
      'Start a business',
      'Buy an existing business',
      'Franchise',
      'Family succession',
      'Management or employee buyout',
      'Buy a share',
    ],
    example:
        'Johnny is an experienced plumber considering a company with an existing team and customers. Sarah, a digital marketer, values flexibility but needs to investigate supplier dependence. David brings management experience and may explore a partner. These are examples to reflect on, not profiles assigned to you.',
  ),
  LearningLesson(
    'motivations',
    'Start with your reasons',
    'Ownership can support different ambitions: independence, meaningful work, growth or a different way of living. There is no single correct reason. Your answers can change as you learn.',
    'Choose the priorities that matter today. You can return and change them.',
    prompts: [
      LearningPrompt(
        'discover.ownership_goals',
        'What motivates you to explore business ownership?',
        [
          LearningChoice(
            'improve_financial_situation',
            'Improve my financial situation',
          ),
          LearningChoice('build_long_term_wealth', 'Build long-term wealth'),
          LearningChoice('independence_control', 'Independence and control'),
          LearningChoice('flexibility', 'More flexibility'),
          LearningChoice('passion', 'Pursue a passion'),
          LearningChoice('apply_skills', 'Apply my skills'),
          LearningChoice('community_impact', 'Make a community impact'),
          LearningChoice('challenge', 'Take on a new challenge'),
          LearningChoice('grow_existing_business', 'Grow an existing business'),
          LearningChoice(
            'exploring_unsure',
            'Still exploring',
            exclusive: true,
          ),
        ],
        limit: 9,
      ),
      LearningPrompt(
        'discover.life_priorities',
        'What would you like ownership to bring to your life?',
        [
          LearningChoice('financial_security', 'Financial security'),
          LearningChoice('quality_of_life', 'Quality of life'),
          LearningChoice('decision_freedom', 'Freedom to make decisions'),
          LearningChoice('purpose_fulfilment', 'Purpose and fulfilment'),
          LearningChoice('family_legacy', 'A family legacy'),
          LearningChoice(
            'personal_professional_growth',
            'Personal and professional growth',
          ),
          LearningChoice('still_exploring', 'Still exploring', exclusive: true),
        ],
        limit: 3,
      ),
      LearningPrompt(
        'discover.stated_exploration_stage',
        'What best describes your interest in buying today?',
        [
          LearningChoice('curiosity', 'I am curious'),
          LearningChoice('career_change', 'I am exploring a career change'),
          LearningChoice('decided_to_buy', 'I have decided to buy a business'),
          LearningChoice(
            'specific_business_or_industry',
            'I have a business or industry in mind',
          ),
          LearningChoice(
            'expand_existing_business',
            'I want to expand an existing business',
          ),
        ],
      ),
    ],
  ),
  LearningLesson(
    'readiness-and-skills',
    'Recognize your experience',
    'Being good at a trade or profession is different from running a company. Ownership can involve customers, people, costs and decisions beyond your current role. Identify transferable skills and where a team, partner or professional could help.',
    'Note one skill you bring and one area you would like to develop.',
    prompts: [
      LearningPrompt(
        'discover.self_reported_experience',
        'What experience could you bring to ownership?',
        [
          LearningChoice(
            'technical_professional',
            'Technical or professional skills',
          ),
          LearningChoice('managing_people', 'Managing people'),
          LearningChoice('sales_relationships', 'Sales and relationships'),
          LearningChoice('managing_finances', 'Managing finances'),
          LearningChoice('managing_operations', 'Managing operations'),
          LearningChoice('industry_knowledge', 'Industry knowledge'),
          LearningChoice(
            'starting_growing_business',
            'Starting or growing a business',
          ),
          LearningChoice('transferable_skills', 'Other transferable skills'),
          LearningChoice(
            'still_discovering',
            'Still discovering my strengths',
            exclusive: true,
          ),
        ],
        limit: 8,
      ),
    ],
  ),
  LearningLesson(
    'ownership-models',
    'Choose your role',
    'An owner-operator works directly in the business. An owner-manager leads through a team. Semi-absentee and absentee models rely more heavily on capable management, systems and oversight; they do not guarantee passive income. Separate how you own the business from the work you want to do.',
    'Picture an ordinary working week, not just the day you buy.',
    steps: [
      'Owner-operator: hands-on',
      'Owner-manager: lead a team',
      'Semi-absentee: limited daily involvement',
      'Absentee: management-led operations',
    ],
    prompts: [
      LearningPrompt(
        'discover.ownership_models',
        'Which ownership models interest you?',
        [
          LearningChoice('owner_operator', 'Owner-operator'),
          LearningChoice('owner_manager', 'Owner-manager'),
          LearningChoice('semi_absentee', 'Semi-absentee'),
          LearningChoice('absentee', 'Absentee'),
          LearningChoice('unsure', 'Not sure yet', exclusive: true),
        ],
        limit: 4,
      ),
      LearningPrompt(
        'discover.desired_roles',
        'Which roles would you like to take on?',
        [
          LearningChoice('any_role', 'Open to any role', exclusive: true),
          LearningChoice('administrative', 'Administrative'),
          LearningChoice('hands_on', 'Hands-on delivery'),
          LearningChoice('sales_marketing', 'Sales and marketing'),
          LearningChoice(
            'ownership_management_only',
            'Ownership and management only',
          ),
          LearningChoice('unsure', 'Not sure yet', exclusive: true),
        ],
        limit: 4,
      ),
    ],
  ),
  LearningLesson(
    'opportunity-fit',
    'Find the kind of opportunity that fits',
    'An existing company can bring customers, employees, suppliers and a reputation. It can also bring outdated systems, falling demand or dependence on the seller. A stable business, a growth opportunity and a turnaround ask different things of a buyer. Look for fit before treating every listing as an opportunity.',
    'Describe the type of challenge you would want to take on.',
    prompts: [
      LearningPrompt(
        'discover.opportunity_styles',
        'Which opportunities would you like to explore?',
        [
          LearningChoice(
            'stable_income',
            'An established business with stable income',
          ),
          LearningChoice(
            'successful_growth',
            'A successful business with room to grow',
          ),
          LearningChoice(
            'operational_improvement',
            'A business I can improve operationally',
          ),
          LearningChoice('turnaround', 'A turnaround challenge'),
          LearningChoice(
            'open_to_different',
            'Open to different opportunities',
            exclusive: true,
          ),
          LearningChoice('unsure', 'Not sure yet', exclusive: true),
        ],
        limit: 4,
      ),
    ],
  ),
  LearningLesson(
    'acquisition-journey',
    'See the journey ahead',
    'Buying is a sequence of learning and decisions. You may revisit earlier stages as new evidence appears. Completing lessons records your progress; it does not verify your readiness or approve a purchase.',
    'Move to Prepare when you are ready to develop your criteria.',
    steps: [
      'Discover your goals',
      'Prepare your criteria and team',
      'Search and screen',
      'Evaluate the opportunity',
      'Validate the evidence',
      'Acquire and plan the handover',
      'Manage and grow',
    ],
  ),
  LearningLesson(
    'seller-perspective',
    'Understand the seller',
    'Owners may sell because of retirement, family plans, lifestyle changes, growth limits or a wish to realize value. Employees, customers and legacy may matter alongside price. Build trust through listening and follow-through, while verifying claims. Confidential information and agreements deserve careful handling with appropriate professional advice.',
    'Write down what you would want to understand about a seller’s goals.',
  ),
  LearningLesson(
    'acquisition-pathways',
    'Explore how you could buy',
    'You might pursue a purchase independently, with partners, with investors or through a search fund. These are acquisition pathways, not day-to-day operating roles. Buying independently does not necessarily mean funding the entire purchase yourself. Each route has different responsibilities and expectations.',
    'Identify a pathway to learn about before deciding on a funding approach.',
    prompts: [
      LearningPrompt(
        'discover.acquisition_paths',
        'Which acquisition pathways interest you?',
        [
          LearningChoice('independent', 'Buying independently'),
          LearningChoice('partners', 'Buying with partners'),
          LearningChoice('investors', 'Buying with investors'),
          LearningChoice('search_fund', 'A search fund'),
          LearningChoice('unsure', 'Not sure yet', exclusive: true),
        ],
        limit: 4,
      ),
    ],
  ),
  LearningLesson(
    'personal-transition',
    'Make room for the transition',
    'Consider how ownership would fit your current work, location, family commitments and available time. Your transition can evolve as you understand the opportunity. Keeping a career alongside ownership requires a business and management structure that can support that choice.',
    'Think about the time you could realistically commit during a handover.',
    prompts: [
      LearningPrompt(
        'discover.transition_preference',
        'How would you approach the transition?',
        [
          LearningChoice('leave_current_job', 'Leave my current job'),
          LearningChoice('gradual_transition', 'Transition gradually'),
          LearningChoice('keep_career', 'Keep my current career'),
          LearningChoice('not_employed', 'I am not currently employed'),
          LearningChoice('unsure', 'Not sure yet'),
        ],
      ),
    ],
  ),
  LearningLesson(
    'ecosystem-and-team',
    'Know who is on your side',
    'Opportunities can be publicly listed, brokered confidentially or found off-market. Limited information is not proof of quality. Ask every professional who they represent, how they are paid and whether they benefit if a transaction closes. Confirm the scope of each engagement. Pactus helps you connect; it does not replace independent advice. You can use your existing professionals or choose someone outside Pactus. Membership does not guarantee referrals or preferred ranking.',
    'Choose the expertise you need next, then confirm role, scope and incentives.',
    steps: [
      'Business broker: often engaged by the seller',
      'Acquisition advisor: buyer search and transaction support',
      'Lender or loan broker: financing; confirm fees and representation',
      'Equity investor: capital with investment expectations',
      'Accountant: financial review and advice',
      'Lawyer: legal review and advice',
      'Valuation or industry specialist: focused expertise',
      'Community and enterprise programs: support within their mandate',
      'Listing platforms: advertising and discovery; understand their commercial model',
      'Financial planners and insurance professionals: confirm scope and compensation',
    ],
  ),
];

List<LearningLesson> lessonsFor(LearningTrack track, String section) {
  if (track == LearningTrack.buying && section == 'discover') {
    return discoverLessons;
  }
  final prefix = 'learning.track.${track.name}.$section';
  return [
    LearningLesson(
      'overview',
      learningTrackCopy['$prefix.title'] ?? section,
      learningTrackCopy['$prefix.body'] ??
          'Explore this stage at your own pace.',
      'Identify one question to explore before your next decision.',
      overview: true,
    ),
    const LearningLesson(
      'reflection',
      'Reflect and plan',
      'Use what you have learned to separate confirmed facts, open questions and the support you need. Return to earlier lessons whenever your plans change.',
      'Save a manageable next action. You can revise it later.',
    ),
  ];
}

// Helpful bridges between reading and each optional pause, independently editable.
const learningQuestionContext = <String, String>{
  'discover.ownership_goals':
      'Start with what is drawing you towards ownership. Select the reasons that feel relevant today.',
  'discover.life_priorities':
      'Now picture what you want your everyday life to look like. Choose the three priorities that matter most.',
  'discover.stated_exploration_stage':
      'There is no need to be further along than you are. Your starting point helps you choose a useful next step.',
  'discover.self_reported_experience':
      'Consider skills from employment, self-employment and other responsibilities. Which would you bring with you?',
  'discover.ownership_models':
      'Imagine an ordinary week in the business. How involved would you want to be?',
  'discover.desired_roles':
      'An ownership model and a working role are different choices. Think about the responsibilities you would actually enjoy.',
  'discover.opportunity_styles':
      'Different businesses bring different challenges. Pause here to consider which kind you would like to explore.',
  'discover.acquisition_paths':
      'Think about who might share the journey with you. You can explore more than one pathway before deciding.',
  'discover.transition_preference':
      'Picture how ownership could fit alongside your current commitments. What transition feels worth exploring?',
};

final learningCurriculumCopy = <String, String>{
  for (final entry in learningQuestionContext.entries)
    'learning.question.${entry.key}.context': entry.value,
  'learning.template.reflect': 'Make it yours',
  'learning.template.privacy':
      'Your answers are private to your account. Every question is optional. Save to return later; you can change your answers at any time.',
  'learning.template.next': 'Your next step',
  for (final track in LearningTrack.values)
    for (final section in [
      'discover',
      'prepare',
      'search',
      'evaluate',
      'validate',
      'acquire',
      'manageAndGrow',
    ])
      if (track != LearningTrack.buying || section != 'discover')
        for (final lesson in lessonsFor(track, section)) ...{
          'learning.curriculum.${track.name}.$section.${lesson.id}.title':
              lesson.title,
          'learning.curriculum.${track.name}.$section.${lesson.id}.body':
              lesson.body,
          'learning.curriculum.${track.name}.$section.${lesson.id}.next':
              lesson.nextStep,
        },
  for (final lesson in discoverLessons) ...{
    'learning.curriculum.buying.discover.${lesson.id}.title': lesson.title,
    'learning.curriculum.buying.discover.${lesson.id}.body': lesson.body,
    'learning.curriculum.buying.discover.${lesson.id}.next': lesson.nextStep,
    if (lesson.example != null)
      'learning.curriculum.buying.discover.${lesson.id}.example':
          lesson.example!,
    for (var i = 0; i < lesson.steps.length; i++)
      'learning.curriculum.buying.discover.${lesson.id}.step.$i':
          lesson.steps[i],
    for (final prompt in lesson.prompts) ...{
      'learning.question.${prompt.id}.title': prompt.title,
      for (final choice in prompt.choices)
        'learning.question.${prompt.id}.option.${choice.id}': choice.label,
    },
  },
};

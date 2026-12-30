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
    "There are several ways to become a business owner. You can start from scratch, acquire an existing company, become a franchisee, take over a family business, participate in a management or employee buyout, or buy a share of an existing business. Each route brings different opportunities, responsibilities and risks. Buying an established company can be a way to move into entrepreneurship or expand a business you already run.\n\nEntrepreneurship through acquisition, often shortened to ETA, means buying an existing business with the intention of operating, developing and growing it. Instead of building every customer relationship and operating system from the beginning, you look for a business whose existing foundations fit your capabilities, resources and ownership goals. You still need to understand what works, what depends on the current owner and what could change after a sale.\n\nA business with customers, employees and a track record may offer a useful starting point. Those same foundations can contain challenges: equipment may need replacing, processes may be outdated, or important relationships may belong to the seller rather than the company. The opportunity is to understand both the strengths you would acquire and the responsibilities you would take on.\n\nYour route may involve partners, investors or financing, depending on the business and your circumstances. None of these options is automatic or an approval to borrow. Discover is a place to explore the possibilities before setting firm criteria. Pactus helps you build knowledge and prepare questions as you work towards a route that fits you.",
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
        'Johnny has worked as a plumber for ten years and cannot go without income for long. An existing plumbing company may bring customers, employees and a trading history, but he needs to investigate whether its operations can support its commitments and his needs. Aging equipment and reliance on the seller’s relationships are questions to examine.\n\nSarah brings digital marketing experience and wants flexibility. An online business may appeal to her, but dependence on one supplier could be important to understand. David brings corporate management experience and is considering a manufacturing or service company. His resources and the business’s investment needs may lead him to explore a partner. These fictional examples illustrate different questions, not profiles assigned to you or recommendations to buy.',
  ),
  LearningLesson(
    'motivations',
    'Start with your reasons',
    "People pursue ownership for different reasons. You may want more control over your income and career, the chance to apply your skills, a meaningful challenge or an opportunity to expand what you already do. Johnny is interested in ownership that can support a steady income. Sarah values flexibility. David is exploring how his management experience could help him grow a company. Understanding what draws you towards ownership helps you decide which opportunities deserve your attention.\n\nThe business you buy should also support the life you want to build. The appeal of being an owner can mean different things: freedom to make decisions, a stronger sense of purpose, better quality of life or something meaningful to pass on to family. These priorities can pull in different directions. A business that needs your presence every day may offer a different experience from one led by an established management team. Think about the outcome you want alongside the work you would actually be doing.\n\nYou do not need to have decided to buy before you start learning. Curiosity, a possible career change, a particular business that caught your attention and plans to expand an existing company are all different starting points. Being clear about where you are today makes it easier to choose a useful next step rather than rush towards a decision that belongs later in the journey.\n\nYour Buyer Profile grows through short questions throughout Learning; it is not one long questionnaire you must finish at the beginning. You can revise your answers as your understanding develops. They capture your stated preferences, not a verdict about whether you are ready to buy. Skipping a question or choosing that you are still exploring is a valid response.",
    'Choose the priorities that matter today. You can return and change them.',
    prompts: [
      LearningPrompt(
        'discover.ownership_goals',
        "What motivates you to explore business ownership?",
        [
          LearningChoice(
            'improve_financial_situation',
            "Improve my financial situation",
          ),
          LearningChoice('build_long_term_wealth', "Build long-term wealth"),
          LearningChoice('independence_control', "Independence and control"),
          LearningChoice('flexibility', "Flexibility"),
          LearningChoice('passion', "Pursue a passion"),
          LearningChoice('apply_skills', "Apply my skills"),
          LearningChoice('community_impact', "Make an impact in my community"),
          LearningChoice('challenge', "Take on a new challenge"),
          LearningChoice('grow_existing_business', "Grow my existing business"),
          LearningChoice(
            'exploring_unsure',
            "I’m exploring, not sure yet",
            exclusive: true,
          ),
        ],
        limit: 9,
      ),
      LearningPrompt(
        'discover.life_priorities',
        "What would you like business ownership to bring to your life?",
        [
          LearningChoice('financial_security', "Greater financial security"),
          LearningChoice('quality_of_life', "Better quality of life"),
          LearningChoice('decision_freedom', "More freedom to make decisions"),
          LearningChoice(
            'purpose_fulfilment',
            "A stronger sense of purpose and fulfillment",
          ),
          LearningChoice(
            'family_legacy',
            "Something meaningful to pass on to my family",
          ),
          LearningChoice(
            'personal_professional_growth',
            "An opportunity to grow personally and professionally",
          ),
          LearningChoice(
            'still_exploring',
            "I’m still exploring what is possible",
            exclusive: true,
          ),
        ],
        limit: 3,
      ),
      LearningPrompt(
        'discover.stated_exploration_stage',
        "What best describes your interest in buying a business today?",
        [
          LearningChoice('curiosity', "Curiosity"),
          LearningChoice('career_change', "Exploring a career change"),
          LearningChoice('decided_to_buy', "Decided to buy"),
          LearningChoice(
            'specific_business_or_industry',
            "Have a specific business or industry in mind",
          ),
          LearningChoice(
            'expand_existing_business',
            "Looking to expand an existing business",
          ),
        ],
      ),
    ],
  ),
  LearningLesson(
    'readiness-and-skills',
    'Recognize your experience',
    "Owning a business can give you more control over your career, but it can also introduce responsibilities you have not held as an employee. Being an excellent plumber does not automatically mean you have experience running a plumbing company. Alongside technical work, an owner may need to manage employees, customers, costs, suppliers and decisions about how the business operates.\n\nYour responsibilities may change over time. You might begin with hands-on work and later spend more of your week on administration, sales or managing a team. Experience from employment, self-employment and other responsibilities can transfer into ownership. Think about managing people, building customer relationships, organizing operations, understanding an industry or helping something grow, as well as any formal professional skills.\n\nYou do not have to master everything before you begin exploring. A partner, experienced employees and appropriately engaged professionals may help with areas outside your strengths. The important task is to recognize what you bring, where you would need support and whether a particular business could realistically provide that support. A business that relies on skills you do not want to use may be a poor fit even if the opportunity looks attractive on paper.\n\nTake time to consider what you are not willing or able to contribute, as well as what you would enjoy doing. Picture your working life three years from now. That reflection can help you connect your experience to an ownership role and identify practical learning needs. Your answers here are self-reported experience; they do not certify qualifications or establish acquisition readiness.",
    'Note one skill you bring and one area you would like to develop.',
    prompts: [
      LearningPrompt(
        'discover.self_reported_experience',
        "What kinds of experience would you bring to a business?",
        [
          LearningChoice(
            'technical_professional',
            "Technical or professional skills",
          ),
          LearningChoice('managing_people', "Managing people"),
          LearningChoice(
            'sales_relationships',
            "Sales and customer relationships",
          ),
          LearningChoice('managing_finances', "Managing finances"),
          LearningChoice('managing_operations', "Managing operations"),
          LearningChoice('industry_knowledge', "Industry knowledge"),
          LearningChoice(
            'starting_growing_business',
            "Starting or growing a business",
          ),
          LearningChoice('transferable_skills', "Other transferable skills"),
          LearningChoice(
            'still_discovering',
            "I’m still discovering what I bring",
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
    "Not every owner runs a business in the same way. An owner-operator is directly involved in delivering the work or service. An owner-manager leads the company through a team without necessarily doing the technical work personally. Some owners delegate most daily operations to a manager while keeping strategic oversight. Others consider businesses with an established management team and little day-to-day owner involvement.\n\nSemi-absentee and absentee ownership require more than a preference for spending less time in the business. The company needs capable management, reliable systems and enough resources to support that structure. The owner still has responsibilities and oversight needs. Absentee ownership is not a promise of passive income. Consider what would happen if a key manager left or a problem needed your attention.\n\nFor some buyers, ownership creates employment and a way to apply existing skills. For others, it is an opportunity to develop a business that can operate with less of their daily involvement. You may grow one company over time or eventually explore additional acquisitions. Your role can evolve, so choosing a model to explore today does not lock you into it permanently.\n\nYour ownership model and your working role are related but separate decisions. You might enjoy administration, hands-on delivery, sales and marketing, or ownership and management responsibilities. Think about an ordinary week, including tasks you would prefer to delegate. Compare that picture with what the business actually needs, rather than assuming the current owner’s job is the role you must take on.",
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
        "Which ownership models would you be open to exploring?",
        [
          LearningChoice('owner_operator', "Owner-operator"),
          LearningChoice('owner_manager', "Owner-manager"),
          LearningChoice('semi_absentee', "Semi-absentee"),
          LearningChoice('absentee', "Absentee"),
          LearningChoice('unsure', "Not sure yet", exclusive: true),
        ],
        limit: 4,
      ),
      LearningPrompt(
        'discover.desired_roles',
        "What type of roles do you see yourself playing in an acquired company?",
        [
          LearningChoice('any_role', "Any role depending on need"),
          LearningChoice('administrative', "Administrative"),
          LearningChoice('hands_on', "Hands on"),
          LearningChoice('sales_marketing', "Sales & Marketing"),
          LearningChoice(
            'ownership_management_only',
            "Ownership management only",
          ),
          LearningChoice('unsure', "Not sure yet", exclusive: true),
        ],
        limit: 5,
      ),
    ],
  ),
  LearningLesson(
    'opportunity-fit',
    'Find the kind of opportunity that fits',
    "Buying an existing company does not necessarily mean starting from zero. You may gain an established customer base, experienced employees, existing revenue, supplier relationships and a reputation in the market. Those foundations can give you something to develop, improve and grow. Your experience may be especially useful where it addresses a specific need in the business.\n\nYou may also inherit challenges. Systems could be outdated, sales could be declining, or customers and employees could depend heavily on the current owner. Keeping important relationships after a handover can require attention. A challenge may represent an opportunity for one buyer and a poor fit for another. The aim is to understand what you would be taking on, rather than search for a business with no weaknesses at all.\n\nAn established business with steady operations, a successful company with growth potential, an opportunity for operational improvement and a turnaround are different kinds of projects. They can ask different things of your time, skills, team and resources. Interest in an opportunity type is a starting point for investigation; it does not establish that the business is suitable or that its claims are accurate.\n\nUse your preferred role, motivations and circumstances to guide the questions you ask next. For example, an operational improvement project may be more interesting if you enjoy building processes and managing change. If you are open to several types of business, keep that openness visible rather than choosing a category just to complete the profile. You can refine your criteria as you learn.",
    'Describe the type of challenge you would want to take on.',
    prompts: [
      LearningPrompt(
        'discover.opportunity_styles',
        "What types of businesses are you most interested in exploring?",
        [
          LearningChoice(
            'stable_income',
            "Established, stable businesses that generate consistent income",
          ),
          LearningChoice(
            'successful_growth',
            "Successful businesses with significant growth potential",
          ),
          LearningChoice(
            'operational_improvement',
            "Businesses with opportunities for operational improvements",
          ),
          LearningChoice(
            'turnaround',
            "Underperforming or struggling businesses that could be turned around",
          ),
          LearningChoice(
            'open_to_different',
            "I’m open to different types of opportunities",
          ),
          LearningChoice('unsure', "I’m not sure yet", exclusive: true),
        ],
        limit: 5,
      ),
    ],
  ),
  LearningLesson(
    'acquisition-journey',
    'See the journey ahead',
    "The acquisition journey begins before you start browsing businesses for sale. It involves understanding your objectives, considering the resources and support available to you, identifying suitable opportunities and deciding whether a particular company is right for your circumstances. You do not need every answer, skill or professional relationship in place before you begin learning.\n\nDiscover helps you explore motivations, experience and possible ownership roles. Prepare turns those reflections into clearer criteria and practical preparation. Search and screen helps you identify opportunities and decide which deserve closer attention. Evaluate looks at how a particular business works and the questions its operations, customers, people and proposed terms raise.\n\nValidate is where you organize and check the evidence with appropriate expertise. Acquire brings together the decisions and arrangements involved in a purchase and handover. Manage and grow looks beyond the transaction to your responsibilities as an owner. Financing, negotiation and transition questions may develop across several stages rather than appear once in a perfectly straight sequence.\n\nYou can revisit earlier work as new information changes your understanding. A promising opportunity may reveal a gap in your criteria or a need for a different specialist. Pactus helps you organize questions, develop knowledge and identify support throughout that process. Marking a lesson complete records learning progress; it does not verify your readiness, approve financing or recommend that you proceed with a particular purchase.",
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
    "Understanding why someone might sell is as important as understanding why you want to buy. Owners may be planning retirement without a successor, responding to changing family circumstances, seeking a different lifestyle, reaching limits on growth or looking to realize the value they have built. A business being for sale does not automatically mean it is struggling. Some successful companies need new energy, resources or skills for their next chapter.\n\nSellers may care about much more than price. Employees, customers, reputation and legacy can be important to someone who has spent years building a company. Some owners are only exploring their options; others are ready to leave. A seller may want a clean exit, a temporary role during the handover or a chance to mentor a new owner. Ask what they want from the sale and what they hope to see in a buyer.\n\nBuying a business transfers responsibility and relationships as well as ownership. Sellers need to picture themselves stepping away, just as buyers need to picture themselves taking over. Curiosity, careful listening, respect for what has been built and following through on commitments can help establish credibility. The seller may be choosing the next owner as much as you are choosing a business. Trust and verification belong together; a positive relationship does not replace due diligence.\n\nConfidentiality matters when sensitive information is shared. An owner may be concerned about competitors, employees or customers hearing about a possible sale too early. Treat information carefully and get appropriate legal advice about confidentiality agreements and other documents before making commitments. Understand what you are being asked to do and who may receive the information.\n\nReadiness is a two-way assessment. Organized records and an asking price do not necessarily mean a seller is ready to let go. Equally, buyers should be able to explain their motivations, what they bring, what remains uncertain and which constraints they need to understand. Timing, willingness to share information and consistent follow-through can help you decide what to explore, but no single signal proves readiness. An attractive company is not always an actionable opportunity at that moment.",
    'Write down what you would want to understand about a seller’s goals.',
  ),
  LearningLesson(
    'acquisition-pathways',
    'Explore how you could buy',
    "You do not have to assume that becoming an owner means bringing every skill and resource yourself. You might pursue an acquisition independently, work with partners, bring in investors or explore a search fund. Each route can involve different expectations about control, responsibility, commitment and returns. Learning about the options can help you see pathways you might otherwise dismiss too early.\n\nIndependent acquisition describes a route to ownership; it does not necessarily mean paying the full purchase price from your own savings. External financing may be part of an independent purchase, subject to the circumstances and relevant approvals. Working with partners can combine skills or resources, while also creating decisions about roles, authority and how the relationship will work.\n\nInvestors can bring capital and their own expectations about involvement, oversight and returns. A search fund is another pathway to understand before deciding whether its structure fits your objectives. An interest in any of these routes is a reason to learn more, not evidence that the necessary partners, investment or financing will be available.\n\nKeep the acquisition pathway separate from the operating model. How you buy a company and how you work in it afterward are different questions. You might explore several routes before deciding. Consider which arrangements would support your goals, what responsibilities you would accept and which issues need specialist advice before you make commitments.",
    'Identify a pathway to learn about before deciding on a funding approach.',
    prompts: [
      LearningPrompt(
        'discover.acquisition_paths',
        "Which acquisition pathways would you be open to exploring?",
        [
          LearningChoice('independent', "Independent"),
          LearningChoice('partners', "With partners"),
          LearningChoice('investors', "With investors"),
          LearningChoice('search_fund', "Search fund"),
          LearningChoice('unsure', "Not sure yet", exclusive: true),
        ],
        limit: 4,
      ),
    ],
  ),
  LearningLesson(
    'personal-transition',
    'Make room for the transition',
    "Business ownership should support the life you want to build. Before pursuing a particular company, consider what you want ownership to make possible: income, flexibility, a challenge, meaningful work or long-term growth. Personal and family circumstances can shape your criteria just as much as your professional experience.\n\nThink about your available time, location, existing work commitments and the day-to-day involvement you would want. These considerations help you ask whether a business could support the transition you have in mind. Wanting to keep a career alongside ownership, for example, means investigating the management, duties and oversight a company would require; the label on a listing is not enough.\n\nA transition may look different from what you first imagined. Some buyers plan to leave a job, some move gradually, and others hope to remain in their current career. A business’s operations, resources, structure and handover needs can affect what is practical. Evaluate those questions before committing to a plan, rather than assuming every company can accommodate the same arrangement.\n\nTake this opportunity to reflect on aspirations and limitations without treating them as permanent. Capture where you are today, and return when your circumstances or understanding change. If you are not currently employed or do not yet know what transition you want, those are useful answers too. The profile should represent your situation, not pressure you into a particular route.",
    'Think about the time you could realistically commit during a handover.',
    prompts: [
      LearningPrompt(
        'discover.transition_preference',
        "At this stage, how would you ideally like to transition into ownership?",
        [
          LearningChoice('leave_current_job', "Leave current job"),
          LearningChoice('gradual_transition', "Gradual transition"),
          LearningChoice('keep_career', "Keep your career"),
          LearningChoice('not_employed', "Not employed yet"),
          LearningChoice('unsure', "Not sure"),
        ],
      ),
    ],
  ),
  LearningLesson(
    'ecosystem-and-team',
    'Know who is on your side',
    "There is no single place where you can see every business for sale. Some opportunities are publicly listed. Others are listed confidentially, often through a broker, with limited information until the seller is comfortable sharing more. Privately marketed or off-market opportunities may emerge through networks and direct conversations while an owner quietly explores their options. Limited information can reflect confidentiality; it is not proof of quality.\n\nYou will encounter people whose roles and incentives differ. A business broker commonly markets a company for a seller. An acquisition advisor may support a buyer’s search, screening or negotiations. Listing platforms provide advertising and discovery through their own commercial models. Lenders, loan brokers and equity investors have different responsibilities and financial interests. Confirm each person’s actual engagement instead of assuming everyone involved is acting as your independent advisor.\n\nAsk three questions when considering information or a recommendation: whose interests does this person represent, how are they compensated, and do they benefit if the deal goes ahead? Useful information and independent advice are not always the same thing. These questions are a way to understand relationships, not a reason to distrust everyone. You remain responsible for deciding whether an acquisition fits your objectives and circumstances.\n\nYour acquisition team may include accountants, lawyers, lenders, valuation specialists, consultants and people with relevant industry knowledge. Financial planners and insurance advisors may help with their areas of practice. Economic development organizations, Community Futures and entrepreneurship programs can offer support within their mandates. The right support depends on the task, timing and scope of the engagement. Prepare clear questions and relevant information so you can make effective use of each professional’s expertise.\n\nPactus helps you prepare for conversations and discover connections; it does not replace independent professional advice. You choose whom to engage, when to involve them and how to work together. Membership does not guarantee referrals or preferential recommendations. You are free to work with professionals outside Pactus and to continue relationships with advisors you already trust. Your team should reflect your needs and existing relationships, rather than only the people in a platform’s network.",
    'Choose the expertise you need next, then confirm role, scope and incentives.',
    steps: [
      'Business broker: markets a business, commonly for the seller, who may pay a success fee. Confirm whose interests are represented.',
      'Acquisition advisor: supports search, screening and negotiations for a buyer. Confirm the buyer engagement, fees and scope.',
      'Lender or loan broker: lenders receive borrower interest and fees; a loan broker may be paid by a borrower or lender. Confirm the arrangement and whose interests it serves.',
      'Equity investor: provides capital in pursuit of investment returns. Understand the investor’s own interests and expectations.',
      'Accountant: provides financial review and advice within an agreed engagement, generally paid by the client who hires them.',
      'Lawyer: provides legal advice within an agreed engagement. Confirm who the client is, what work is included and how fees are charged.',
      'Valuation or industry specialist: provides focused expertise to the hiring client. Confirm scope, fees and the role of independent professional judgment.',
      'Community and enterprise programs: offer support and guidance within an organizational mandate; funding may come from governments, sponsors or members.',
      'Listing platforms: publish advertisements and listings, with revenue potentially from sellers, brokers or subscribers. Understand the platform’s commercial model.',
      'Financial planners and insurance professionals: may receive compensation from clients, insurers or product providers. Confirm the engagement and any relevant incentives.',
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

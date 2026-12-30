import 'discover_question_references.dart';
import 'learning_curriculum.dart';

enum DiscoverQuestionKind {
  profile,
  quickCheck,
  explore,
  sort,
  reflection,
  planning,
  summary,
}

class DiscoverAnswer {
  const DiscoverAnswer(
    this.id,
    this.label,
    this.explanation, {
    this.correct = false,
    this.exclusive = false,
    this.sort,
  });
  final String id, label, explanation;
  final bool correct, exclusive;
  final String? sort;
}

class DiscoverStop {
  const DiscoverStop(this.id, this.title, this.prompt);
  final String id, title, prompt;

  String get copyPrefix => 'learning.discover.stop.$id';
}

class DiscoverQuestion {
  const DiscoverQuestion({
    required this.id,
    required this.number,
    required this.stopId,
    required this.title,
    required this.question,
    required this.kind,
    required this.articleId,
    this.answers = const [],
    this.snippets = const [],
    this.helper = '',
    this.always = '',
    this.profileKey,
    this.profileLabel = '',
    this.limit = 1,
    this.section = 'discover',
    this.sortLabels = const {'strength': 'Strength', 'challenge': 'Challenge'},
  });
  final String id,
      number,
      stopId,
      title,
      question,
      articleId,
      helper,
      always,
      profileLabel,
      section;
  final Map<String, String> sortLabels;
  final DiscoverQuestionKind kind;
  final String? profileKey;
  final List<DiscoverAnswer> answers;
  final List<String> snippets;
  final int limit;
  String get copyPrefix => 'learning.discover.question.$id';
  String get questionCopyKey => profileKey == null
      ? '$copyPrefix.title'
      : 'learning.question.$profileKey.title';
  String choiceCopyKey(DiscoverAnswer a) => profileKey == null
      ? '$copyPrefix.option.${a.id}'
      : 'learning.question.$profileKey.option.${a.id}';
  LearningPrompt get prompt => LearningPrompt(profileKey!, question, [
    for (final a in answers)
      LearningChoice(a.id, a.label, exclusive: a.exclusive),
  ], limit: limit);
  String get sourceLesson {
    if (section != 'discover') return '\$section.journey.\$id';
    for (final lesson in discoverLessons) {
      if (lesson.prompts.any((p) => p.id == profileKey)) {
        return 'discover.${lesson.id}';
      }
    }
    return 'discover.journey.$id';
  }

  LearningLesson get article =>
      discoverLessons.firstWhere((l) => l.id == articleId);
}

const discoverStops = <DiscoverStop>[
  DiscoverStop(
    'why-own',
    'Why own a business?',
    'What’s drawing you to business ownership, and what would you want it to change about your life?',
  ),
  DiscoverStop(
    'ownership-reality',
    'What owning is really like',
    'What skills would you bring to a business, and what work would you want to do yourself or delegate?',
  ),
  DiscoverStop(
    'business-fit',
    'Which business fits you?',
    'What kind of business would you look for, and which strengths and challenges would make it a good fit for you?',
  ),
  DiscoverStop(
    'seller-side',
    'The seller’s side',
    'What would you want to understand about why the owner is selling, how ready they are, and what they want after the sale?',
  ),
  DiscoverStop(
    'buying-route',
    'How you would buy?',
    'Would you explore buying independently, with partners, or with investors, and how would you make the transition from your current work?',
  ),
  DiscoverStop(
    'support-team',
    'Who can help?',
    'Where would you look for businesses, who would you want advising you, and how would you check whose interests they represent?',
  ),
];
// IDs and canonical profile keys survive changes to the presentation.
const discoverQuestions = <DiscoverQuestion>[
  DiscoverQuestion(
    id: "meet-buyers",
    number: "1.1",
    stopId: "why-own",
    title: "Meet three buyers",
    question:
        "Three people are thinking about buying a business. Who sounds most like you?",
    kind: DiscoverQuestionKind.profile,
    articleId: "ownership-pathways",
    profileKey: "discover.buyer_example",
    profileLabel: "Sounds most like",
    limit: 1,
    answers: [
      DiscoverAnswer(
        "johnny",
        "Johnny: a plumber for ten years who earns a steady wage and cannot go long without income",
        "Buying an existing plumbing business with revenue and employees could let Johnny earn from the start. He might also gain customers, experienced staff and a track record that helps with financing. He needs to check that the business covers its operating costs, any loans and his own income, and watch for aging equipment or customers who are loyal to the current owner.",
      ),
      DiscoverAnswer(
        "sarah",
        "Sarah: has digital marketing experience, wants flexibility and is exploring an online business",
        "Sarah can look for a business that uses the skills she already has. Her main caution is dependence: an online business might rely on a single supplier, so she needs to know what happens if that supplier changes its terms or leaves.",
      ),
      DiscoverAnswer(
        "david",
        "David: is moving from corporate management and looking at manufacturing or service businesses",
        "David brings strong management experience but has limited funds, and a manufacturing company might need major investment. Partnering with someone could make viable options possible.",
      ),
      DiscoverAnswer(
        "none",
        "None of these yet",
        "That is fine. These are only examples. You can start from scratch, buy a business, become a franchisee, take over a family business, join a management or employee buyout, or buy into an existing business.",
      ),
    ],
    snippets: [
      "More than one way in. You can start from scratch, acquire a business, become a franchisee, take over a family business, take part in a management or employee buyout, or buy into an existing one.",
      "Each path is different. Each one presents different opportunities, risks, and obligations. Buying can be a great way to become an entrepreneur, or to expand what you already do.",
    ],
  ),
  DiscoverQuestion(
    id: "motivation",
    number: "1.2",
    stopId: "why-own",
    title: "Your motivation",
    question: "What motivates you to explore business ownership?",
    kind: DiscoverQuestionKind.profile,
    articleId: "motivations",
    helper: "Choose as many as you like.",
    profileKey: "discover.ownership_goals",
    profileLabel: "Motivation",
    limit: 9,
    answers: [
      DiscoverAnswer(
        "improve_financial_situation",
        "Improve my financial situation",
        "Like Johnny, you will want to check that a business brings in enough to cover operating costs, any loans, and your own income.",
      ),
      DiscoverAnswer(
        "build_long_term_wealth",
        "Build long-term wealth",
        "Some owners build wealth by growing businesses that can operate without their daily involvement. You might grow one business over time or acquire more than one.",
      ),
      DiscoverAnswer(
        "independence_control",
        "Independence and control",
        "Owning a business can give you more control over your career and income. It also comes with responsibilities you might not have had as an employee.",
      ),
      DiscoverAnswer(
        "flexibility",
        "Flexibility",
        "Like Sarah, you may care as much about how you run a business as which one you buy. The next stop looks at ownership models, from hands-on every day to strategic oversight.",
      ),
      DiscoverAnswer(
        "passion",
        "Pursue a passion",
        "Keep it in view as you search. The goal is not a perfect business but one that fits you, and it still needs to support the life you want.",
      ),
      DiscoverAnswer(
        "apply_skills",
        "Apply my skills",
        "Your skills are a real asset. Remember that being great at the work doesn’t automatically mean you’re ready to run the company. You’ll also manage employees, costs, customers and financial decisions.",
      ),
      DiscoverAnswer(
        "community_impact",
        "Make an impact in my community",
        "Buying an existing business can preserve jobs and create economic opportunity. Some sellers care about employees, customers and legacy too, so this can matter to them.",
      ),
      DiscoverAnswer(
        "challenge",
        "Take on a new challenge",
        "Some businesses come with challenges such as outdated systems or declining sales. For the right buyer, those challenges can be opportunities.",
      ),
      DiscoverAnswer(
        "grow_existing_business",
        "Grow my existing business",
        "Entrepreneurship through acquisition is not only for first-time owners. It also covers expanding what you already run or building a group of businesses.",
      ),
      DiscoverAnswer(
        "exploring_unsure",
        "I’m exploring, not sure yet",
        "That is a fine place to start. Your answers reflect where you are today and can evolve as you explore.",
        exclusive: true,
      ),
    ],
    snippets: [
      "Why we ask. Being clear on your motivation helps you decide what type of business to pursue.",
      "Three buyers, three reasons. Johnny wants ownership with steady income. Sarah prioritizes flexibility. David may be thinking about growth and eventually buying additional companies.",
      "Your profile builds in pieces. There is no long questionnaire up front. Each stage adds another piece, you can review and update your private Buyer Profile as you learn.",
    ],
  ),
  DiscoverQuestion(
    id: "paying-for-business",
    number: "1.3",
    stopId: "why-own",
    title: "Paying for a business",
    question:
        "True or false: you need the full purchase price in your bank account.",
    kind: DiscoverQuestionKind.quickCheck,
    articleId: "ownership-pathways",
    answers: [
      DiscoverAnswer(
        "true",
        "True",
        "This is a common worry, but you do not need the full purchase price in your bank account. Depending on your situation, you may be able to bring in a partner or investors, or access financing.",
      ),
      DiscoverAnswer(
        "false",
        "False",
        "You do not need the full purchase price up front. Depending on your situation, you may be able to bring in a partner or investors, or access financing.",
        correct: true,
      ),
    ],
  ),
  DiscoverQuestion(
    id: "life-priorities",
    number: "1.4",
    stopId: "why-own",
    title: "What ownership should bring",
    question: "What would you like business ownership to bring to your life?",
    kind: DiscoverQuestionKind.profile,
    articleId: "personal-transition",
    helper: "Choose up to three.",
    profileKey: "discover.life_priorities",
    profileLabel: "What ownership should bring",
    limit: 3,
    answers: [
      DiscoverAnswer(
        "financial_security",
        "Greater financial security",
        "Start with your income needs. Knowing what you must earn helps you judge whether a business can support you before you commit.",
      ),
      DiscoverAnswer(
        "quality_of_life",
        "Better quality of life",
        "Think about time involvement, location and lifestyle. These become part of your criteria for choosing a business.",
      ),
      DiscoverAnswer(
        "decision_freedom",
        "More freedom to make decisions",
        "Ownership gives you more control, and the decisions become yours to carry. Consider how much daily responsibility you want along with that freedom.",
      ),
      DiscoverAnswer(
        "purpose_fulfilment",
        "A stronger sense of purpose and fulfillment",
        "Name what makes work meaningful to you. It will help you recognize a business that fits you, not just one that is for sale.",
      ),
      DiscoverAnswer(
        "family_legacy",
        "Something meaningful to pass on to my family",
        "This points to long-term value. Reflect on your family circumstances and aspirations as you decide what kind of business to build toward.",
      ),
      DiscoverAnswer(
        "personal_professional_growth",
        "An opportunity to grow personally and professionally",
        "Your role as an owner can evolve as your business grows. You can build knowledge, experience and connections throughout the journey.",
      ),
      DiscoverAnswer(
        "still_exploring",
        "I’m still exploring what is possible",
        "You don’t need the full picture yet. As you see more options, you can return and update this answer.",
        exclusive: true,
      ),
    ],
    snippets: [
      "Start with your life. Business ownership should support the life you want to build: income, flexibility, challenge, or long-term wealth.",
      "This becomes your filter. Your circumstances set your acquisition criteria: income needs, time involvement, location, and lifestyle. You can then judge whether a business supports them before you commit.",
    ],
  ),
  DiscoverQuestion(
    id: "interest-today",
    number: "1.5",
    stopId: "why-own",
    title: "Your interest today",
    question: "What best describes your interest in buying a business today?",
    kind: DiscoverQuestionKind.profile,
    articleId: "ownership-pathways",
    profileKey: "discover.stated_exploration_stage",
    profileLabel: "Interest today",
    limit: 1,
    answers: [
      DiscoverAnswer(
        "curiosity",
        "Curiosity",
        "A good starting point. You don’t need all the knowledge, experience, or connections in place before you begin.",
      ),
      DiscoverAnswer(
        "career_change",
        "Exploring a career change",
        "Moving from employment into ownership is one of the pathways that entrepreneurship through acquisition, or ETA, offers. Think about how your income would carry you through the change.",
      ),
      DiscoverAnswer(
        "decided_to_buy",
        "Decided to buy",
        "Your challenge now is to find a viable business that aligns with your capabilities, financial resources, and ownership goals. The process starts with you, before you look at listings.",
      ),
      DiscoverAnswer(
        "specific_business_or_industry",
        "Have a specific business or industry in mind",
        "That gives you focus. The next step is to determine whether that particular business is right for you, not only whether it is for sale.",
      ),
      DiscoverAnswer(
        "expand_existing_business",
        "Looking to expand an existing business",
        "ETA covers this too. You may be expanding what you already run, or building a group of businesses.",
      ),
    ],
    snippets: [
      "There is a name for this. Entrepreneurship through acquisition, or ETA, means buying an existing business with the intention of operating, developing, and growing it.",
      "A different challenge. Unlike starting from scratch, you are not necessarily establishing a market. You are finding a viable business that fits your capabilities, finances and goals.",
    ],
  ),
  DiscoverQuestion(
    id: "journey-begins",
    number: "1.6",
    stopId: "why-own",
    title: "Where the journey begins",
    question: "When does the process of buying a business begin?",
    kind: DiscoverQuestionKind.quickCheck,
    articleId: "acquisition-journey",
    answers: [
      DiscoverAnswer(
        "when-you-find-a-business-for-sale",
        "When you find a business for sale",
        "It starts earlier than that. Before looking at listings, you work out your objectives and assess your resources, so you can recognize a suitable opportunity.",
      ),
      DiscoverAnswer(
        "well-before-you-look-at-businesses-for-sale",
        "Well before you look at businesses for sale",
        "It begins with understanding your objectives and assessing your resources. From there you identify opportunities and decide whether a particular business is right for you.",
        correct: true,
      ),
      DiscoverAnswer(
        "when-you-make-an-offer",
        "When you make an offer",
        "By then, much of the work is done. Preparing yourself, and identifying and evaluating businesses, come before negotiating with a seller.",
      ),
    ],
  ),
  DiscoverQuestion(
    id: "seven-stages",
    number: "1.7",
    stopId: "why-own",
    title: "The seven stages",
    question:
        "What happens at each stage of buying a business? Tap to find out.",
    kind: DiscoverQuestionKind.explore,
    articleId: "acquisition-journey",
    always:
        "You don’t need all the knowledge, experience, or connections before you begin. You can build these along the way.",
    answers: [
      DiscoverAnswer(
        "discover",
        "Discover",
        "You are here. You work out why you want to own a business, what ownership is really like, and what might fit you.",
      ),
      DiscoverAnswer(
        "prepare",
        "Prepare",
        "You get yourself ready for ownership: assessing your resources, considering financing, and working out what you still need to learn.",
      ),
      DiscoverAnswer(
        "search-and-screen",
        "Search and screen",
        "You look for suitable opportunities and set aside the ones that don’t fit your criteria.",
      ),
      DiscoverAnswer(
        "evaluate",
        "Evaluate",
        "You look more closely at a business to determine whether it is right for you.",
      ),
      DiscoverAnswer(
        "validate",
        "Validate",
        "You check that what you have been told is true. This is where due diligence, or checking the facts before you buy, does most of its work.",
      ),
      DiscoverAnswer(
        "acquire",
        "Acquire",
        "You settle the terms with the seller and complete the purchase.",
      ),
      DiscoverAnswer(
        "manage-and-grow",
        "Manage and grow",
        "You transition into ownership, run the business and develop it.",
      ),
    ],
  ),
  DiscoverQuestion(
    id: "experience",
    number: "2.1",
    stopId: "ownership-reality",
    title: "Your experience",
    question: "What kinds of experience would you bring to a business?",
    kind: DiscoverQuestionKind.profile,
    articleId: "readiness-and-skills",
    helper: "Choose as many as you like.",
    profileKey: "discover.self_reported_experience",
    profileLabel: "Experience",
    limit: 8,
    answers: [
      DiscoverAnswer(
        "technical_professional",
        "Technical or professional skills",
        "You understand the work itself. Running the company also means managing employees, costs, customers and financial decisions, so plan for those too.",
      ),
      DiscoverAnswer(
        "managing_people",
        "Managing people",
        "Useful from the first day, because employees are often part of what you acquire. Keeping them is one of the challenges a new owner may face.",
      ),
      DiscoverAnswer(
        "sales_relationships",
        "Sales and customer relationships",
        "This can help you keep the customers you inherit. An owner’s role can move toward sales over time, so you may already be ready for that shift.",
      ),
      DiscoverAnswer(
        "managing_finances",
        "Managing finances",
        "This helps you judge whether a business can cover its operating costs, any loans and your income. You will still want independent advice from an accountant.",
      ),
      DiscoverAnswer(
        "managing_operations",
        "Managing operations",
        "You may be well placed to improve a business with outdated systems, or to run the day-to-day side while others do the technical work.",
      ),
      DiscoverAnswer(
        "industry_knowledge",
        "Industry knowledge",
        "Knowing the industry can help you ask better questions about a business. It may also help a seller see you as a credible next owner.",
      ),
      DiscoverAnswer(
        "starting_growing_business",
        "Starting or growing a business",
        "You have already carried an owner’s responsibilities. Buying is a different challenge: you are finding a viable business, not necessarily establishing a market.",
      ),
      DiscoverAnswer(
        "transferable_skills",
        "Other transferable skills",
        "Skills from other work can count for more than you expect. Be ready to explain to a seller what you bring.",
      ),
      DiscoverAnswer(
        "still_discovering",
        "I’m still discovering what I bring",
        "You don’t have to master everything before you buy. You might bring in a partner, rely on experienced employees, or get professional support.",
        exclusive: true,
      ),
    ],
    snippets: [
      "Doing the work and running it. Being a great plumber doesn’t automatically mean you’re ready to run a plumbing company. You’ll also manage employees, costs, customers, and financial decisions.",
      "You don’t need every skill. You might bring in a partner, rely on experienced employees, or get professional support.",
      "Your job may change. As an owner, you may move from on-the-ground work to a more administrative or sales role.",
    ],
  ),
  DiscoverQuestion(
    id: "limits-future",
    number: "2.2",
    stopId: "ownership-reality",
    title: "Your limits and your future",
    question: "Take a moment to think about your limits and your future",
    kind: DiscoverQuestionKind.reflection,
    articleId: "readiness-and-skills",
    helper: "A few words is enough. You can come back to it.",
    snippets: [
      "Start with what you won’t do. Think through what you are not willing to contribute to a business. It is a good starting point for deciding what to buy.",
      "You shape the fit. You can shape what you buy and how you will run it. It may be different from what you do right now.",
    ],
  ),
  DiscoverQuestion(
    id: "ownership-models",
    number: "2.3",
    stopId: "ownership-reality",
    title: "Ownership models",
    question: "Which ownership models would you be open to exploring?",
    kind: DiscoverQuestionKind.profile,
    articleId: "ownership-models",
    helper: "Tap one to see what it means.",
    profileKey: "discover.ownership_models",
    profileLabel: "Ownership model",
    limit: 4,
    answers: [
      DiscoverAnswer(
        "owner_operator",
        "Owner-operator",
        "You are involved in day-to-day operations. For some people, this is a way to create employment and stable income for themselves.",
      ),
      DiscoverAnswer(
        "owner_manager",
        "Owner-manager",
        "You manage the business without doing the technical work yourself. Your time goes to people, customers, costs and decisions.",
      ),
      DiscoverAnswer(
        "semi_absentee",
        "Semi-absentee",
        "You delegate most daily operations to a manager while keeping strategic oversight. You depend on having a capable manager in place.",
      ),
      DiscoverAnswer(
        "absentee",
        "Absentee",
        "The business has a strong management team and you aren’t involved in daily activities. This is not passive income: you still carry financial responsibility, and the business must earn enough to pay for capable management.",
      ),
      DiscoverAnswer(
        "unsure",
        "Not sure yet",
        "You don’t need to decide now which model fits you. PACTUS will help you explore these options as you go.",
        exclusive: true,
      ),
    ],
    snippets: [
      "Four ways to own. Owners differ in how close they are to daily work, from hands-on every day to strategic oversight only.",
      "Your role can evolve. For some people, a business creates employment and stable income. For others, it builds wealth without their daily involvement. You don’t need to decide now.",
    ],
  ),
  DiscoverQuestion(
    id: "absentee-passive",
    number: "2.4",
    stopId: "ownership-reality",
    title: "Is absentee ownership passive?",
    question: "True or false: absentee ownership means passive income.",
    kind: DiscoverQuestionKind.quickCheck,
    articleId: "ownership-models",
    answers: [
      DiscoverAnswer(
        "true",
        "True",
        "It can sound that way, but the owner still has financial responsibility. The business also needs to generate enough reliable income to support capable management.",
      ),
      DiscoverAnswer(
        "false",
        "False",
        "The owner still has financial responsibility, and the business needs to generate enough reliable income to support capable management.",
        correct: true,
      ),
    ],
  ),
  DiscoverQuestion(
    id: "working-role",
    number: "2.5",
    stopId: "ownership-reality",
    title: "Your role",
    question:
        "What type of roles do you see yourself playing in an acquired company?",
    kind: DiscoverQuestionKind.profile,
    articleId: "ownership-models",
    helper: "Choose as many as you like.",
    profileKey: "discover.desired_roles",
    profileLabel: "My role",
    limit: 5,
    answers: [
      DiscoverAnswer(
        "any_role",
        "Any role depending on need",
        "That flexibility helps, especially early on. Still note what you are not willing to do, so the business does not end up deciding your role for you.",
      ),
      DiscoverAnswer(
        "administrative",
        "Administrative",
        "An owner’s role can move this way over time, from on-the-ground work to running the business behind the scenes.",
      ),
      DiscoverAnswer(
        "hands_on",
        "Hands on",
        "You would be close to the daily work, much like an owner-operator. Your responsibilities may still shift toward administration or sales as the business evolves.",
      ),
      DiscoverAnswer(
        "sales_marketing",
        "Sales & Marketing",
        "An owner’s role can shift toward sales. It can also help you build your own relationships with customers who are used to the previous owner.",
      ),
      DiscoverAnswer(
        "ownership_management_only",
        "Ownership management only",
        "You would focus on oversight and leave daily work to others. Look for a business with a strong team and enough income to pay for capable management.",
      ),
      DiscoverAnswer(
        "unsure",
        "Not sure yet",
        "Your role can evolve as your business grows. Thinking about what you would not want to do is a good way to start.",
        exclusive: true,
      ),
    ],
    snippets: [
      "Picture an ordinary Tuesday. Your responsibilities may evolve from an on-the-ground job to a more administrative or sales role. Note what fits you, then look for a business that matches.",
    ],
  ),
  DiscoverQuestion(
    id: "what-you-inherit",
    number: "3.1",
    stopId: "business-fit",
    title: "What you inherit",
    question:
        "When you buy a business, you inherit what comes with it. Sort these.",
    kind: DiscoverQuestionKind.sort,
    articleId: "opportunity-fit",
    helper: "Strength you gain, or challenge you take on?",
    always:
        "The goal is not necessarily to find a perfect business, but to find an opportunity that fits you.",
    answers: [
      DiscoverAnswer(
        "an-established-customer-base",
        "An established customer base",
        "Customers who already buy from the business give you a foundation to generate income.",
        sort: "strength",
      ),
      DiscoverAnswer(
        "outdated-systems",
        "Outdated systems",
        "You may need to spend time or money to update them. For the right buyer, that is also a chance to improve the business.",
        sort: "challenge",
      ),
      DiscoverAnswer(
        "experienced-employees",
        "Experienced employees",
        "They know the work and can cover skills you don’t have. Keeping them after the sale matters.",
        sort: "strength",
      ),
      DiscoverAnswer(
        "dependence-on-the-previous-owner",
        "Dependence on the previous owner",
        "If customers or know-how are tied to the owner, they may leave when the owner does.",
        sort: "challenge",
      ),
      DiscoverAnswer(
        "supplier-relationships",
        "Supplier relationships",
        "Working relationships are already in place. Check that the business does not depend on a single supplier.",
        sort: "strength",
      ),
      DiscoverAnswer(
        "declining-sales",
        "Declining sales",
        "Find out why sales are falling before you decide whether you could turn them around.",
        sort: "challenge",
      ),
      DiscoverAnswer(
        "a-reputation-in-the-marketplace",
        "A reputation in the marketplace",
        "People already know the business, so you are not necessarily starting from zero.",
        sort: "strength",
      ),
    ],
    snippets: [
      "Not starting from zero. What you inherit can give you a foundation to generate income, introduce improvements, and pursue new growth.",
      "Challenges can be openings. Sometimes those challenges are opportunities for the right buyer.",
    ],
  ),
  DiscoverQuestion(
    id: "business-type",
    number: "3.2",
    stopId: "business-fit",
    title: "Type of business",
    question: "What types of businesses are you most interested in exploring?",
    kind: DiscoverQuestionKind.profile,
    articleId: "opportunity-fit",
    helper: "Select all that apply.",
    profileKey: "discover.opportunity_styles",
    profileLabel: "Type of business",
    limit: 5,
    answers: [
      DiscoverAnswer(
        "stable_income",
        "Established, stable businesses that generate consistent income",
        "You may be acquiring customers, employees, revenue and a reputation from the start. Check that the income does not depend on the current owner’s relationships.",
      ),
      DiscoverAnswer(
        "successful_growth",
        "Successful businesses with significant growth potential",
        "Some owners sell because they have limited resources to grow. New energy or skills could be what the business needs.",
      ),
      DiscoverAnswer(
        "operational_improvement",
        "Businesses with opportunities for operational improvements",
        "Outdated systems are a challenge you inherit, and one you may be able to fix. This can suit buyers with experience in operations.",
      ),
      DiscoverAnswer(
        "turnaround",
        "Underperforming or struggling businesses that could be turned around",
        "The right buyer may see an opportunity here. Look closely at why the business is struggling, and whether you have the skills, funds and time it needs.",
      ),
      DiscoverAnswer(
        "open_to_different",
        "I’m open to different types of opportunities",
        "That keeps your options wide. Your income needs, time, location and preferred role will help narrow them down.",
      ),
      DiscoverAnswer(
        "unsure",
        "I’m not sure yet",
        "That’s fine. As you learn what you bring and what you want, the right type of business will become clearer. You can come back to this.",
        exclusive: true,
      ),
    ],
    snippets: [
      "Fit beats perfect. Just as you inherit the strengths of a business, you may also inherit its challenges.",
      "What to look out for. Outdated systems, declining sales, dependence on the previous owner, or difficulties retaining employees and customers.",
    ],
  ),
  DiscoverQuestion(
    id: "why-owners-sell",
    number: "4.1",
    stopId: "seller-side",
    title: "Why owners sell",
    question:
        "A profitable, successful business is up for sale. What does that tell you?",
    kind: DiscoverQuestionKind.quickCheck,
    articleId: "seller-perspective",
    answers: [
      DiscoverAnswer(
        "something-must-be-wrong-with-it",
        "Something must be wrong with it",
        "Not every sale means the business is struggling. Owners also sell because they are retiring with no successor, their family situation has changed, or they want a different lifestyle.",
      ),
      DiscoverAnswer(
        "very-little-until-you-know-why-they-are-selling",
        "Very little until you know why they are selling",
        "Common reasons include retirement, family changes, a different lifestyle, limited resources to grow, or wanting to realize value. Ask why they are selling, what they want from the sale, and what they want in a buyer.",
        correct: true,
      ),
      DiscoverAnswer(
        "the-owner-just-wants-the-highest-price",
        "The owner just wants the highest price",
        "Sellers aren’t always motivated only by price. Some care deeply about employees, legacy, or customers, which can create openings for good-fit buyers.",
      ),
    ],
  ),
  DiscoverQuestion(
    id: "confidentiality",
    number: "4.2",
    stopId: "seller-side",
    title: "Non-disclosure agreements",
    question:
        "A seller asks you to sign a non-disclosure agreement. What does signing mean?",
    kind: DiscoverQuestionKind.quickCheck,
    articleId: "seller-perspective",
    answers: [
      DiscoverAnswer(
        "you-are-committing-to-buy",
        "You are committing to buy",
        "Signing an NDA doesn’t mean you’re committing to buy. It protects sensitive information while you learn more, and it does create legal obligations.",
      ),
      DiscoverAnswer(
        "you-take-on-legal-obligations-but-no-commitment-to-buy",
        "You take on legal obligations, but no commitment to buy",
        "A confidentiality agreement can create obligations about sensitive information without itself being a commitment to buy. Read the terms carefully and get legal advice about the agreement you are asked to sign.",
        correct: true,
      ),
      DiscoverAnswer(
        "nothing-it-is-a-formality",
        "Nothing, it is a formality",
        "NDAs are common, but signing one creates legal obligations. Read it carefully, and ask a lawyer if anything is unclear.",
      ),
    ],
  ),
  DiscoverQuestion(
    id: "seller-readiness",
    number: "4.3",
    stopId: "seller-side",
    title: "Is the seller ready?",
    question:
        "The seller has tidy financials and a valuation. Are they ready to sell?",
    kind: DiscoverQuestionKind.quickCheck,
    articleId: "seller-perspective",
    answers: [
      DiscoverAnswer(
        "yes-the-paperwork-is-done",
        "Yes, the paperwork is done",
        "Paperwork is only part of it. A seller can have tidy financials and a valuation, which is an estimate of what the business is worth, and still not be emotionally ready to let go.",
      ),
      DiscoverAnswer(
        "not-necessarily",
        "Not necessarily",
        "They may not be emotionally ready to let go. Timeline, asking price, motivation, willingness to share information and follow through can all hint at readiness, but none alone prove anything.",
        correct: true,
      ),
    ],
  ),
  DiscoverQuestion(
    id: "buyer-credibility",
    number: "4.4",
    stopId: "seller-side",
    title: "Are you ready in the seller’s eyes?",
    question:
        "Sellers assess buyers too. What helps you come across as a credible buyer?",
    kind: DiscoverQuestionKind.quickCheck,
    articleId: "seller-perspective",
    answers: [
      DiscoverAnswer(
        "saying-you-are-ready-for-anything",
        "Saying you are ready for anything",
        "Being open about what you’re not ready for yet is part of being credible. Sellers want a clear picture of who may take over their business.",
      ),
      DiscoverAnswer(
        "clearly-explaining-your-motivations-what-you-bring-what-you-can-afford-and-what-you-re-not-ready-for",
        "Clearly explaining your motivations, what you bring, what you can afford, and what you’re not ready for yet",
        "Readiness is a two-way assessment. Being clear on these points shapes negotiations and how credible you seem to the seller.",
        correct: true,
      ),
      DiscoverAnswer(
        "offering-the-highest-price",
        "Offering the highest price",
        "Price matters, but it is not everything. Sellers may also be choosing the next owner, and may want to know who you are and what you would do with the business.",
      ),
    ],
  ),
  DiscoverQuestion(
    id: "trust-and-checking",
    number: "4.5",
    stopId: "seller-side",
    title: "Trust and checking",
    question:
        "You and the seller trust each other. Can you skip checking the details?",
    kind: DiscoverQuestionKind.quickCheck,
    articleId: "seller-perspective",
    answers: [
      DiscoverAnswer(
        "yes-trust-is-what-matters",
        "Yes, trust is what matters",
        "Trust matters, but it doesn’t mean skipping verification. You need the relationship and the due diligence.",
      ),
      DiscoverAnswer(
        "no-you-need-both",
        "No, you need both",
        "Trust is relationship plus due diligence. Due diligence means checking the facts about a business before you buy it. Curiosity, listening, respecting what they’ve built, and following through all build credibility. The seller may also be selecting the next owner.",
        correct: true,
      ),
    ],
  ),
  DiscoverQuestion(
    id: "seller-after-sale",
    number: "4.6",
    stopId: "seller-side",
    title: "The seller after the sale",
    question:
        "The seller would like to stay involved for a while after the sale. How should you see this?",
    kind: DiscoverQuestionKind.quickCheck,
    articleId: "seller-perspective",
    answers: [
      DiscoverAnswer(
        "as-a-sign-they-don-t-trust-you",
        "As a sign they don’t trust you",
        "Not necessarily. For many owners, selling is emotional, not just a transaction. Some want to walk away, and others want to stay involved temporarily or mentor.",
      ),
      DiscoverAnswer(
        "as-something-to-talk-through-because-owners-want-different-things-from-a-sale",
        "As something to talk through, because owners want different things from a sale",
        "Some owners want a clean break, and others want to stay for a time or mentor the buyer. Ask what they want, then decide together whether it suits you both.",
        correct: true,
      ),
      DiscoverAnswer(
        "as-a-reason-to-walk-away",
        "As a reason to walk away",
        "It can be helpful, especially if customers or know-how depend on the owner. Find out what they have in mind before you decide.",
      ),
    ],
  ),
  DiscoverQuestion(
    id: "timing",
    number: "4.7",
    stopId: "seller-side",
    title: "When the timing isn’t right",
    question:
        "A business looks like a great fit, but the seller keeps delaying and shares very little. What should you do?",
    kind: DiscoverQuestionKind.quickCheck,
    articleId: "seller-perspective",
    answers: [
      DiscoverAnswer(
        "keep-going-because-the-business-is-attractive",
        "Keep going, because the business is attractive",
        "An attractive business isn’t always an actionable opportunity. Timing matters, and the seller may not be ready.",
      ),
      DiscoverAnswer(
        "weigh-the-signs-together-and-decide-whether-to-invest-more-time",
        "Weigh the signs together and decide whether to invest more time",
        "Timeline, asking price, motivation, willingness to share information and follow through are all hints. None alone prove anything, but together they help you decide.",
        correct: true,
      ),
      DiscoverAnswer(
        "assume-the-seller-is-hiding-something",
        "Assume the seller is hiding something",
        "One sign doesn’t prove anything. They may be worried about confidentiality, or not emotionally ready to let go. Ask, listen, and look at the whole picture.",
      ),
    ],
  ),
  DiscoverQuestion(
    id: "buying-pathways",
    number: "5.1",
    stopId: "buying-route",
    title: "Buying pathways",
    question: "Which acquisition pathways would you be open to exploring?",
    kind: DiscoverQuestionKind.profile,
    articleId: "acquisition-pathways",
    helper: "Choose as many as you like.",
    profileKey: "discover.acquisition_paths",
    profileLabel: "Buying pathway",
    limit: 4,
    answers: [
      DiscoverAnswer(
        "independent",
        "Independent",
        "You acquire the business yourself. Independent does not mean self-financed: external financing still fits.",
      ),
      DiscoverAnswer(
        "partners",
        "With partners",
        "You share the purchase with others. David has strong management experience but limited funds, and partnering could make viable options possible. Partners also share control and responsibility.",
      ),
      DiscoverAnswer(
        "investors",
        "With investors",
        "Investors provide capital in exchange for returns. They look after their own investment interests, so be clear about how control and returns would be shared.",
      ),
      DiscoverAnswer(
        "search_fund",
        "Search fund",
        "A pathway involving investors and shared ownership. Explore its structure, responsibilities and expectations before deciding whether it fits you.",
      ),
      DiscoverAnswer(
        "unsure",
        "Not sure yet",
        "Knowing the options helps you see opportunities you might otherwise dismiss. You can decide later.",
        exclusive: true,
      ),
    ],
    snippets: [
      "You don’t have to go it alone. Many people assume becoming an owner means having all the money and expertise yourself. There are several pathways.",
      "What changes between them. Each involves different levels of commitment, control, responsibility, and potential returns.",
      "Buying and running are separate. How you acquire a business is separate from how you operate it.",
    ],
  ),
  DiscoverQuestion(
    id: "transition",
    number: "5.2",
    stopId: "buying-route",
    title: "Your transition",
    question:
        "At this stage, how would you ideally like to transition into ownership?",
    kind: DiscoverQuestionKind.profile,
    articleId: "personal-transition",
    profileKey: "discover.transition_preference",
    profileLabel: "Transition",
    limit: 1,
    answers: [
      DiscoverAnswer(
        "leave_current_job",
        "Leave current job",
        "Know your income needs first, so you can judge whether a business can support the move before you commit.",
      ),
      DiscoverAnswer(
        "gradual_transition",
        "Gradual transition",
        "Some people keep their income while ramping up. What is possible depends on finances, structure, duties and cash flow, which is the money moving in and out of the business.",
      ),
      DiscoverAnswer(
        "keep_career",
        "Keep your career",
        "You would need a business that can run without you each day. It must generate enough income to support capable management.",
      ),
      DiscoverAnswer(
        "not_employed",
        "Not employed yet",
        "Start with your income needs and the time you can give. These help you set criteria for the kind of business to look for.",
      ),
      DiscoverAnswer(
        "unsure",
        "Not sure",
        "That’s okay. Your transition may look different than you first imagined, and plans can evolve.",
      ),
    ],
    snippets: [
      "It may not go as first imagined. Transition depends on finances, cash flow, structure, and duties. It’s okay for plans to evolve.",
      "Think about home, too. Reflect on your personal and family circumstances, your aspirations, and anything that may shape your path.",
    ],
  ),
  DiscoverQuestion(
    id: "finding-businesses",
    number: "6.1",
    stopId: "support-team",
    title: "Finding businesses for sale",
    question:
        "You find a listing with almost no details. What is the likely reason?",
    kind: DiscoverQuestionKind.quickCheck,
    articleId: "ecosystem-and-team",
    answers: [
      DiscoverAnswer(
        "it-is-a-poor-quality-business",
        "It is a poor-quality business",
        "Limited information usually reflects confidentiality, not necessarily quality. You may learn more once you show you are a credible buyer and sign an NDA.",
      ),
      DiscoverAnswer(
        "the-owner-wants-it-kept-confidential",
        "The owner wants it kept confidential",
        "Confidential listings, often through a broker, share little until you demonstrate credibility and sign an NDA. Other businesses are listed publicly, and some are only shared quietly through networks and conversations.",
        correct: true,
      ),
      DiscoverAnswer(
        "it-has-already-been-sold",
        "It has already been sold",
        "That is not the usual reason. Limited information usually means the owner wants to protect the business while it is for sale.",
      ),
    ],
  ),
  DiscoverQuestion(
    id: "professional-roles",
    number: "6.2",
    stopId: "support-team",
    title: "Who is on whose side",
    question: "Whose side is each person on? Tap to find out.",
    kind: DiscoverQuestionKind.explore,
    articleId: "ecosystem-and-team",
    always:
        "Three questions to ask anyone who advises you: whose interests does this person represent, how are they compensated, and do they benefit if this deal goes ahead?",
    answers: [
      DiscoverAnswer(
        "business-brokers",
        "Business brokers",
        "They market businesses. The seller pays them, typically a success fee, which is paid when a sale goes through. They usually represent the seller, so their information is useful but is not independent advice for you.",
      ),
      DiscoverAnswer(
        "acquisition-advisors",
        "Acquisition advisors",
        "They help with search, screening and negotiations. The buyer pays them, and they work in the buyer’s interests.",
      ),
      DiscoverAnswer(
        "listing-platforms",
        "Listing platforms",
        "They provide ads and listings. Sellers, brokers and subscribers pay them. They serve their own commercial model, not you or the seller.",
      ),
      DiscoverAnswer(
        "commercial-banks-credit-unions-alternative-lenders",
        "Commercial banks, credit unions, alternative lenders",
        "They arrange loans. The borrower pays interest and fees. They look after the lending institution’s interests, so a loan approval is not advice to buy.",
      ),
      DiscoverAnswer(
        "loan-brokers",
        "Loan brokers",
        "They connect borrowers and lenders. Either the lender or the borrower pays them. Whose interests they serve depends on the engagement, so ask.",
      ),
      DiscoverAnswer(
        "equity-investors",
        "Equity investors",
        "They provide capital for returns, and are rewarded through investment returns. They look after their own investment interests.",
      ),
      DiscoverAnswer(
        "accountants",
        "Accountants",
        "They give financial advice. Whoever hires them pays them, and they work for that client. Make sure you have one working for you.",
      ),
      DiscoverAnswer(
        "lawyers",
        "Lawyers",
        "They give legal advice. Whoever hires them pays them, and they work for that client. The seller’s lawyer does not represent you.",
      ),
      DiscoverAnswer(
        "valuation-specialists",
        "Valuation specialists",
        "They value businesses. Whoever hires them pays them. They serve their client while applying their own professional judgment, so ask who ordered the valuation.",
      ),
      DiscoverAnswer(
        "consultants-and-industry-specialists",
        "Consultants and industry specialists",
        "They give specialist advice. Whoever hires them pays them, and they work for that client.",
      ),
      DiscoverAnswer(
        "financial-planners-and-insurance-advisors",
        "Financial planners and insurance advisors",
        "They give financial and insurance advice. Clients, insurers or product providers may pay them, so confirm the engagement and whose interests they serve.",
      ),
      DiscoverAnswer(
        "economic-development-community-futures-entrepreneurship-programs",
        "Economic development, Community Futures, entrepreneurship programs",
        "They offer support and guidance. Governments, sponsors or members fund them, and they follow their organization’s mandate.",
      ),
    ],
    snippets: [
      "Ask three questions. Whose interests does this person represent, how are they compensated, and do they benefit if this deal goes ahead?",
      "Useful is not independent. You don’t need to distrust everyone. Just recognize that valuable information is not the same as independent advice.",
    ],
  ),
  DiscoverQuestion(
    id: "your-team",
    number: "6.3",
    stopId: "support-team",
    title: "Your team",
    question: "Who do you already have on your side?",
    kind: DiscoverQuestionKind.profile,
    articleId: "ecosystem-and-team",
    helper: "You can add your own people to your PACTUS team.",
    profileKey: "discover.existing_team",
    profileLabel: "Already on my team",
    limit: 5,
    answers: [
      DiscoverAnswer(
        "accountant",
        "Accountant",
        "An accountant gives you financial advice and works for you as the client. Ask early what information they will need from you and from the seller.",
      ),
      DiscoverAnswer(
        "lawyer",
        "Lawyer",
        "A lawyer gives you legal advice and works for you as the client. It helps to have one before you sign documents that create legal obligations.",
      ),
      DiscoverAnswer(
        "lender",
        "Lender",
        "A lender can arrange a loan. Remember that they represent the lending institution, so pair them with independent advice.",
      ),
      DiscoverAnswer(
        "acquisition_advisor",
        "Acquisition advisor",
        "They can support your search, screening and negotiations, and are paid by you to work in your interests.",
      ),
      DiscoverAnswer(
        "other_specialist",
        "Another specialist",
        "Valuation, industry, insurance and other specialists can all play a part. Knowing when to engage them can save you time, effort and money.",
      ),
      DiscoverAnswer(
        "no_one",
        "No one yet",
        "You don’t have to navigate this alone. You can build your team as you progress, and choose whom to engage, when, and how.",
        exclusive: true,
      ),
    ],
    snippets: [
      "Your team, your choice. You’re never required to use a PACTUS member. You’re free to choose your own advisors, and you can ask to add them to your team.",
      "How PACTUS is paid. Professionals pay PACTUS a membership fee. It does not guarantee referrals. Suggestions are based on fit for your needs, not on fees paid.",
      "What PACTUS does. PACTUS does not replace these professionals. It helps you prepare, connect with the right experts at the right time, and make the most of their support.",
    ],
  ),
  DiscoverQuestion(
    id: "pactus-choice",
    number: "6.4",
    stopId: "support-team",
    title: "PACTUS and your choices",
    question:
        "PACTUS suggests a lawyer who is a PACTUS member. What does that mean for you?",
    kind: DiscoverQuestionKind.quickCheck,
    articleId: "ecosystem-and-team",
    answers: [
      DiscoverAnswer(
        "you-need-to-use-that-lawyer",
        "You need to use that lawyer",
        "You’re never required to use a PACTUS member. You’re free to choose your own advisors, whether or not they’re part of PACTUS.",
      ),
      DiscoverAnswer(
        "the-lawyer-paid-to-be-recommended",
        "The lawyer paid to be recommended",
        "Professionals pay a membership fee to participate, but it does not guarantee referrals or preferential recommendations. Suggestions are based on fit for your needs.",
      ),
      DiscoverAnswer(
        "it-is-a-suggestion-based-on-fit-and-the-choice-is-yours",
        "It is a suggestion based on fit, and the choice is yours",
        "PACTUS suggests professionals based on your needs and the nature of your acquisition, not on fees paid. PACTUS makes introductions, but your relationships and decisions are your own.",
        correct: true,
      ),
    ],
  ),
  DiscoverQuestion(
    id: "opportunity-channels",
    number: "6.5",
    stopId: "support-team",
    title: "Three kinds of opportunity",
    question: "Where do buyers find businesses for sale? Tap each one.",
    kind: DiscoverQuestionKind.explore,
    articleId: "ecosystem-and-team",
    always:
        "Unlike buying a home, there’s no single place with every business for sale.",
    answers: [
      DiscoverAnswer(
        "publicly-listed",
        "Publicly listed",
        "Anyone can see the details and pricing. This is the easiest place to start looking.",
      ),
      DiscoverAnswer(
        "confidentially-listed",
        "Confidentially listed",
        "Often offered through a broker. You see limited information until you demonstrate credibility and sign an NDA.",
      ),
      DiscoverAnswer(
        "privately-marketed-or-off-market",
        "Privately marketed or off-market",
        "Owners quietly explore their options through networks and direct conversations. Being prepared and credible can open these doors.",
      ),
    ],
  ),
  DiscoverQuestion(
    id: "your-decision",
    number: "6.6",
    stopId: "support-team",
    title: "Who makes the decision",
    question:
        "The broker, the lender and your accountant all like the deal. Who is responsible for deciding if it is right for you?",
    kind: DiscoverQuestionKind.quickCheck,
    articleId: "ecosystem-and-team",
    answers: [
      DiscoverAnswer(
        "the-professionals-because-they-are-the-experts",
        "The professionals, because they are the experts",
        "Their information is valuable, but not all of it is independent advice. The broker usually represents the seller, and the lender looks after the lending institution.",
      ),
      DiscoverAnswer(
        "my-accountant-because-they-work-for-me",
        "My accountant, because they work for me",
        "Your accountant’s advice is important, and they work for you as their client. The decision still rests with you.",
      ),
      DiscoverAnswer(
        "i-am",
        "I am",
        "Ultimately, you’re responsible for deciding whether an acquisition fits your objectives, circumstances, and finances. Good advice helps you decide well.",
        correct: true,
      ),
    ],
  ),
  DiscoverQuestion(
    id: "summary",
    number: "6.7",
    stopId: "support-team",
    title: "Discover complete",
    question: "",
    kind: DiscoverQuestionKind.summary,
    articleId: "motivations",
    helper: "Tap any line to change it. Next comes Prepare.",
  ),
];

DiscoverQuestion discoverQuestion(String id) => discoverQuestions.firstWhere(
  (q) => q.id == id,
  orElse: () => discoverQuestions.first,
);

// Reuse existing profile keys where a stop asks for the same signal.
final discoverStopPrompts = <String, List<LearningPrompt>>{
  'why-own': [
    discoverQuestion('motivation').prompt,
    discoverQuestion('life-priorities').prompt,
  ],
  'ownership-reality': [
    discoverQuestion('experience').prompt,
    discoverQuestion('working-role').prompt,
    discoverQuestion('ownership-models').prompt,
  ],
  'business-fit': [
    discoverQuestion('business-type').prompt,
    const LearningPrompt(
      'discover.business_fit_factors',
      'What would make a business a good fit?',
      [
        LearningChoice('established_customers', 'Established customers'),
        LearningChoice('experienced_team', 'Experienced team'),
        LearningChoice(
          'limited_owner_dependence',
          'Limited dependence on the current owner',
        ),
        LearningChoice(
          'opportunity_to_improve_systems',
          'Room to improve systems',
        ),
        LearningChoice('growth_opportunity', 'Room to grow sales'),
        LearningChoice('manageable_turnaround', 'A turnaround I can take on'),
        LearningChoice('unsure', 'Not sure yet', exclusive: true),
      ],
      limit: 6,
    ),
  ],
  'seller-side': [
    const LearningPrompt(
      'discover.seller_priorities',
      'What would you want to clarify with the seller?',
      [
        LearningChoice('sale_reason', 'Why they’re selling'),
        LearningChoice(
          'timing_and_readiness',
          'How ready they are and their preferred timeline',
        ),
        LearningChoice(
          'employee_customer_legacy',
          'What matters to them about employees, customers or the business’s legacy',
        ),
        LearningChoice(
          'handover_role',
          'Whether they want a role after the sale',
        ),
        LearningChoice('verification', 'What information I’d need to verify'),
        LearningChoice('unsure', 'Not sure yet', exclusive: true),
      ],
      limit: 5,
    ),
  ],
  'buying-route': [
    discoverQuestion('buying-pathways').prompt,
    discoverQuestion('transition').prompt,
  ],
  'support-team': [
    const LearningPrompt('discover.search_channels', 'Where would you look?', [
      LearningChoice('public_listings', 'Public listings'),
      LearningChoice(
        'confidential_listings',
        'Confidential listings through a broker',
      ),
      LearningChoice(
        'private_network',
        'Private referrals or direct conversations',
      ),
      LearningChoice('unsure', 'Not sure yet', exclusive: true),
    ], limit: 3),
    const LearningPrompt(
      'discover.advisor_needs',
      'Who would you want on your team?',
      [
        LearningChoice('accountant', 'Accountant'),
        LearningChoice('lawyer', 'Lawyer'),
        LearningChoice('lender', 'Lender'),
        LearningChoice('acquisition_advisor', 'Acquisition advisor'),
        LearningChoice(
          'industry_specialist',
          'Industry or valuation specialist',
        ),
        LearningChoice('unsure', 'Not sure yet', exclusive: true),
      ],
      limit: 5,
    ),
    const LearningPrompt(
      'discover.advisor_interest_checks',
      'What would you ask an advisor about?',
      [
        LearningChoice('representation', 'Who they represent'),
        LearningChoice('compensation', 'How they’re paid'),
        LearningChoice(
          'deal_incentive',
          'Whether they benefit if the deal closes',
        ),
        LearningChoice('unsure', 'Not sure yet', exclusive: true),
      ],
      limit: 3,
    ),
  ],
};

class DiscoverPromptPage {
  const DiscoverPromptPage(this.id, this.stop, this.prompt);

  final String id;
  final DiscoverStop stop;
  final LearningPrompt prompt;
}

final discoverPromptPages = <DiscoverPromptPage>[
  for (final stop in discoverStops)
    for (final (index, prompt) in discoverStopPrompts[stop.id]!.indexed)
      DiscoverPromptPage(
        index == 0 ? stop.id : '${stop.id}.${prompt.id}',
        stop,
        prompt,
      ),
];

final discoverPromptPageById = {
  for (final page in discoverPromptPages) page.id: page,
};

const discoverLimitsPrompts = [
  LearningPrompt(
    'discover.personal_limit_choices',
    'What are you not willing to contribute to a business?',
    [
      LearningChoice('relocation', 'Relocating'),
      LearningChoice('weekends', 'Regular weekend work'),
      LearningChoice('travel', 'Frequent travel'),
      LearningChoice('daily_operations', 'Running daily operations'),
      LearningChoice('unsure', 'Not sure yet', exclusive: true),
    ],
    limit: 4,
  ),
  LearningPrompt(
    'discover.three_year_picture_choices',
    'How do you see yourself 3 years from now?',
    [
      LearningChoice('hands_on', 'Working in the business day to day'),
      LearningChoice('managing_team', 'Leading a team that runs the business'),
      LearningChoice('strategic_oversight', 'Providing strategic oversight'),
      LearningChoice(
        'growing_business',
        'Growing the business or buying another',
      ),
      LearningChoice('unsure', 'Not sure yet'),
    ],
    limit: 1,
  ),
];

String discoverPromptTitleKey(LearningPrompt prompt) => switch (prompt.id) {
  'discover.personal_limit_choices' =>
    'learning.discover.reflection.limits.title',
  'discover.three_year_picture_choices' =>
    'learning.discover.reflection.future.title',
  _ => 'learning.question.${prompt.id}.title',
};

final discoverJourneyCopy = <String, String>{
  for (final stop in discoverStops) ...{
    '${stop.copyPrefix}.title': stop.title,
    '${stop.copyPrefix}.prompt': stop.prompt,
  },
  for (final prompt in [
    ...discoverStopPrompts.values.expand((p) => p),
    ...discoverLimitsPrompts,
  ]) ...{
    discoverPromptTitleKey(prompt): prompt.title,
    for (final choice in prompt.choices)
      'learning.question.${prompt.id}.option.${choice.id}': choice.label,
  },
  // Retired copy slots remain registered for published owner content.
  'learning.discover.stop.why-own.check.question':
      'Before you start looking at listings, what would you need to prepare, and what options could you explore if you don’t have the full purchase price in cash?',
  'learning.discover.stop.why-own.check.feedback':
      'Start with your goals, resources, buying criteria and the skills or support you’ll need. Then consider financing, partners or investors. Those are options to explore as you prepare, before you move into search and screening.',
  'learning.discover.stop.seller-side.check.question':
      'A seller asks you to sign a confidentiality agreement and offers to help after the sale. What would you clarify before signing, and what would you still need to verify before buying?',
  'learning.discover.stop.seller-side.check.feedback':
      'Clarify what the agreement covers, who may see the information and what obligations you would take on. Talk through the seller’s proposed role and how long it would last. Verify the claims about the business through due diligence before deciding whether to buy.',
  for (final q in discoverQuestions) ...{
    '${q.copyPrefix}.screenTitle': q.title,
    '${q.copyPrefix}.profileLabel': q.profileLabel,
    q.questionCopyKey: q.question,
    if (discoverQuestionReferences[q.id] case final reference?)
      '${q.copyPrefix}.reference': reference,
    '${q.copyPrefix}.helper': q.helper,
    '${q.copyPrefix}.always': q.always,
    for (var i = 0; i < q.snippets.length; i++)
      '${q.copyPrefix}.snippet.$i': q.snippets[i],
    for (final a in q.answers) ...{
      q.choiceCopyKey(a): a.label,
      '${q.copyPrefix}.explanation.${a.id}': a.explanation,
    },
  },
  'learning.discover.reflection.limits.title':
      'What are you not willing to contribute to a business?',
  'learning.discover.reflection.limits.hint':
      'For example: weekends, or relocating my family.',
  'learning.discover.reflection.future.title':
      'How do you see yourself 3 years from now?',
  'learning.discover.reflection.future.hint': 'A sentence is enough.',
  'learning.discover.reflection.limits.feedback':
      'Knowing your limits is a good starting point. Use them to rule out businesses that would not fit you.',
  'learning.discover.reflection.future.feedback':
      'Keep this picture in mind. You can shape what you buy and how you run it so that it moves you in this direction.',
  'learning.discover.summary.title':
      'That’s Discover. Here is what you know about yourself so far.',
};

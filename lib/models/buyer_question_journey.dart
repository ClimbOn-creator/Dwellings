import 'buyer_learning_articles.dart';
import 'discover_question_journey.dart';

class BuyerQuestionGroup {
  const BuyerQuestionGroup(this.id, this.title, this.questions);

  final String id, title;
  final List<DiscoverQuestion> questions;
}

class BuyerQuestionStage {
  BuyerQuestionStage(
    this.id,
    this.groups,
    this.article,
    this.summaryTitle,
    this.continueLabel,
  ) {
    questions = [
      for (final group in groups) ...group.questions,
      DiscoverQuestion(
        id: 'summary',
        section: id,
        number: '',
        stopId: groups.last.id,
        title: 'Review your answers',
        question: summaryTitle,
        kind: DiscoverQuestionKind.summary,
        articleId: '',
      ),
    ];
    questionById = {for (final question in questions) question.id: question};
  }

  final String id, summaryTitle, continueLabel;
  final List<BuyerQuestionGroup> groups;
  final List<BuyerArticleSection> article;
  late final List<DiscoverQuestion> questions;
  late final Map<String, DiscoverQuestion> questionById;

  String groupTitleKey(String groupId) => 'learning.$id.group.$groupId.title';
  String articleKey(String articleId) => 'learning.$id.article.$articleId';

  String firstQuestion(String? groupId) => groups
      .firstWhere((group) => group.id == groupId, orElse: () => groups.first)
      .questions
      .first
      .id;
}

// Questions and answers use stable IDs independently of display wording.
class _Questions {
  const _Questions(this.stage, this.group);

  final String stage, group;

  DiscoverQuestion check(
    String id,
    String article,
    String question,
    List<DiscoverAnswer> answers, {
    String context = '',
  }) => _question(
    id,
    article,
    question,
    DiscoverQuestionKind.quickCheck,
    answers: answers,
    helper: context,
  );

  DiscoverQuestion choose(
    String id,
    String article,
    String question,
    List<DiscoverAnswer> answers, {
    int limit = 1,
    String context = '',
  }) => _question(
    id,
    article,
    question,
    DiscoverQuestionKind.profile,
    answers: answers,
    profileKey: '$stage.$id',
    limit: limit,
    helper: context,
  );

  DiscoverQuestion plan(
    String id,
    String article,
    String question,
    String guidance,
  ) => _question(
    id,
    article,
    question,
    DiscoverQuestionKind.planning,
    profileKey: '$stage.$id',
    helper: guidance,
  );

  DiscoverQuestion sort(
    String id,
    String article,
    String question,
    Map<String, String> labels,
    List<DiscoverAnswer> answers,
  ) => _question(
    id,
    article,
    question,
    DiscoverQuestionKind.sort,
    sortLabels: labels,
    answers: answers,
  );

  DiscoverQuestion _question(
    String id,
    String article,
    String question,
    DiscoverQuestionKind kind, {
    List<DiscoverAnswer> answers = const [],
    String? profileKey,
    int limit = 1,
    String helper = '',
    Map<String, String> sortLabels = const {},
  }) => DiscoverQuestion(
    id: id,
    section: stage,
    number: '',
    stopId: group,
    title: question,
    question: question,
    articleId: article,
    kind: kind,
    answers: answers,
    profileKey: profileKey,
    limit: limit,
    helper: helper,
    sortLabels: sortLabels,
  );
}

final prepareQuestionStage = BuyerQuestionStage(
  "prepare",
  [
    BuyerQuestionGroup("starting-point", "Where are you now?", [
      const _Questions("prepare", "starting-point").choose(
        "target-date",
        "what-to-expect-how-long-it-can-take",
        "When would you like to buy, given the documents, financing and time you still need to line up?",
        const [
          DiscoverAnswer(
            "six-months",
            "Within six months",
            "Work on the documents and start a regular search in parallel. Allow time for a deal to close.",
          ),
          DiscoverAnswer(
            "one-year",
            "Six to twelve months",
            "Set a date to review your documents and financing plan while you learn the market.",
          ),
          DiscoverAnswer(
            "two-years",
            "One to two years",
            "Use the time to build savings, relevant experience and relationships.",
          ),
          DiscoverAnswer(
            "later",
            "Later or still exploring",
            "Set a review date and revisit the timeline when your circumstances change.",
          ),
        ],
      ),
      const _Questions("prepare", "starting-point").choose(
        "obstacles",
        "close-your-gaps",
        "Which two gaps could slow you down most, and where would you start?",
        const [
          DiscoverAnswer(
            "capital",
            "Capital or financing",
            "Build a net worth statement and separate buying funds from reserves.",
          ),
          DiscoverAnswer(
            "records",
            "Credit, tax records or documents",
            "List what is missing and what you need to request or correct.",
          ),
          DiscoverAnswer(
            "direction",
            "Finding a business that fits",
            "Write down your location, industries and ownership role, and test them in the market.",
          ),
          DiscoverAnswer(
            "capacity",
            "Time or keeping my current income",
            "Set a weekly time budget and decide when you could give up your current income.",
          ),
          DiscoverAnswer(
            "support",
            "Finding the right advice",
            "Decide which question needs a lender, accountant or lawyer first.",
          ),
        ],
        limit: 2,
      ),
    ]),
    BuyerQuestionGroup("location", "Where could you own?", [
      const _Questions("prepare", "location").choose(
        "search-area",
        "defining-where-you-want-to-own-a-business",
        "Which locations would let you be present as often as the business needs?",
        const [
          DiscoverAnswer(
            "local",
            "My community or a manageable commute",
            "Define a maximum door-to-door travel time, including busy periods.",
          ),
          DiscoverAnswer(
            "regional",
            "A wider region with regular trips",
            "Check how often you’d need to visit and who could lead when you are away.",
          ),
          DiscoverAnswer(
            "relocate",
            "Somewhere I could relocate",
            "Include the household decision, moving costs and the time you need to settle.",
          ),
          DiscoverAnswer(
            "remote",
            "A business I can operate remotely",
            "Verify local management, customer relationships and systems before relying on remote ownership.",
          ),
        ],
        limit: 3,
      ),
      const _Questions("prepare", "location").plan(
        "location-boundary",
        "defining-where-you-want-to-own-a-business",
        "What geographic boundary will you put in your Blueprint?",
        "Name a region, a maximum commute or the conditions under which you would relocate. A sentence is enough.",
      ),
    ]),
    BuyerQuestionGroup("industry-fit", "Which businesses fit?", [
      const _Questions("prepare", "industry-fit").plan(
        "industry-shortlist",
        "identifying-industries-of-interest",
        "Which two or three industries would you investigate first, and what experience transfers?",
        "For each industry, jot down one useful skill and one gap you would need to fill.",
      ),
      const _Questions("prepare", "industry-fit").check(
        "culture-fit",
        "understanding-your-preferred-company-culture",
        "You like a company’s industry, but the owner makes every decision. You prefer a team that works independently. What would you check?",
        const [
          DiscoverAnswer(
            "job-titles",
            "Check whether the company has managers on the org chart.",
            "Titles tell you little about who can make decisions.",
          ),
          DiscoverAnswer(
            "decision-example",
            "Ask for a recent example of a manager handling a problem without the owner.",
            "A concrete example reveals how decisions get made and what would need to change after handover.",
            correct: true,
          ),
          DiscoverAnswer(
            "assume",
            "Assume you can delegate as soon as you take over.",
            "The team may need authority, training and support before it can work that way.",
          ),
        ],
      ),
    ]),
    BuyerQuestionGroup("ambition", "What do you want to build?", [
      const _Questions("prepare", "ambition").choose(
        "business-goal",
        "defining-your-ambitions-for-the-business",
        "What would you want to accomplish in the first three to five years?",
        const [
          DiscoverAnswer(
            "maintain",
            "Keep the business steady",
            "Look for recurring customers, stable results and a team that wants to stay.",
          ),
          DiscoverAnswer(
            "improve",
            "Improve how it runs",
            "Find problems you know how to fix and set aside time and money to address them.",
          ),
          DiscoverAnswer(
            "grow",
            "Grow sales or enter new markets",
            "Budget for growth and ask how much the current team can take on.",
          ),
          DiscoverAnswer(
            "transform",
            "Change its direction or use it to make other acquisitions",
            "Test whether the business has steady enough cash flow and management to support the plan.",
          ),
        ],
        limit: 2,
      ),
      const _Questions("prepare", "ambition").check(
        "turnaround-cost",
        "buying-an-underperforming-business",
        "A struggling competitor costs less than a steady business. How would you compare their real cost?",
        const [
          DiscoverAnswer(
            "price",
            "Compare the asking prices.",
            "The price does not capture the costs of the first months of ownership.",
          ),
          DiscoverAnswer(
            "recovery",
            "Compare cash to close plus the investment and losses you may have to fund during recovery.",
            "Equipment, working capital and a recovery reserve may erase the price difference.",
            correct: true,
          ),
          DiscoverAnswer(
            "expected-growth",
            "Use the seller’s sales forecast as the base case.",
            "Understand why it underperformed and test what happens if sales recover more slowly.",
          ),
        ],
      ),
    ]),
    BuyerQuestionGroup("blueprint-numbers", "Your Blueprint numbers", [
      const _Questions("prepare", "blueprint-numbers").choose(
        "income-range",
        "turn-what-matters-to-you-into-numbers",
        "What yearly income would you need the business to provide for you before personal tax?",
        const [
          DiscoverAnswer(
            "under-75k",
            "Under \$75,000",
            "Check that the business can cover this after operating needs and debt payments.",
          ),
          DiscoverAnswer(
            "75k-to-99k",
            "\$75,000 to \$99,999",
            "Use your income target consistently when you compare businesses.",
          ),
          DiscoverAnswer(
            "100k-to-149k",
            "\$100,000 to \$149,999",
            "At \$100,000 of income and \$32,000 of annual debt payments, you need at least \$132,000 before a cushion.",
          ),
          DiscoverAnswer(
            "150k-plus",
            "\$150,000 or more",
            "Higher income needs may narrow the businesses that support both you and financing.",
          ),
          DiscoverAnswer(
            "private",
            "I’ll work it out privately",
            "Start with household costs and taxes, and allow for a change in income during the handover.",
          ),
        ],
      ),
      const _Questions("prepare", "blueprint-numbers").choose(
        "price-range",
        "what-goes-in-your-blueprint",
        "Which asking-price range would you explore first?",
        const [
          DiscoverAnswer(
            "under-250k",
            "Under \$250,000",
            "Check what work the owner does and whether earnings would meet your needs.",
          ),
          DiscoverAnswer(
            "250k-to-499k",
            "\$250,000 to \$499,999",
            "Estimate down payment, fees and working capital for businesses you shortlist.",
          ),
          DiscoverAnswer(
            "500k-to-999k",
            "\$500,000 to \$999,999",
            "Check debt payments and the cash needed alongside the earnings.",
          ),
          DiscoverAnswer(
            "1m-plus",
            "\$1 million or more",
            "Consider the team and financing you would need for a larger transaction.",
          ),
          DiscoverAnswer(
            "unsure",
            "I’ll set a range after comparing examples",
            "Start with your income need and look at how prices relate to earnings.",
          ),
        ],
      ),
    ]),
    BuyerQuestionGroup("deal-breakers", "Deal-breakers", [
      const _Questions("prepare", "deal-breakers").choose(
        "deal-breakers",
        "build-your-quick-screen",
        "Which conditions would rule out an otherwise attractive business for you?",
        const [
          DiscoverAnswer(
            "owner-dependence",
            "It depends heavily on the seller",
            "Ask what would happen to customers and operations when the seller leaves.",
          ),
          DiscoverAnswer(
            "concentration",
            "Too much revenue depends on one customer",
            "Set a threshold and check the customer’s contract and renewal history.",
          ),
          DiscoverAnswer(
            "decline",
            "Sales are in persistent decline",
            "If you would consider a turnaround, define the evidence and resources you would need.",
          ),
          DiscoverAnswer(
            "travel",
            "It requires relocation or more travel than I can give",
            "Make the location or travel boundary explicit in your Blueprint.",
          ),
          DiscoverAnswer(
            "staffing",
            "It requires hours or qualifications I cannot cover",
            "Ask who works those hours and which licences must be held after a sale.",
          ),
          DiscoverAnswer(
            "unsure",
            "I’m still deciding",
            "Test a few listings and notice which risks you consistently rule out.",
            exclusive: true,
          ),
        ],
        limit: 5,
      ),
      const _Questions("prepare", "deal-breakers").plan(
        "test-a-boundary",
        "write-it-down-and-expect-it-to-change",
        "How would you test one of your deal-breakers on a real listing?",
        "Turn it into a question you could ask a seller. For example, ask how much revenue came from the largest customer last year and when that contract renews.",
      ),
    ]),
    BuyerQuestionGroup("capital", "What cash can you use?", [
      const _Questions("prepare", "capital").choose(
        "equity-range",
        "allocate-your-acquisition-capital",
        "After setting aside living expenses and a reserve, what range could you put toward the acquisition?",
        const [
          DiscoverAnswer(
            "under-25k",
            "Under \$25,000",
            "Use the range to identify a gap you would need to close with structure, savings or partners.",
          ),
          DiscoverAnswer(
            "25k-to-99k",
            "\$25,000 to \$99,999",
            "Set aside closing costs and initial working capital before sizing the down payment.",
          ),
          DiscoverAnswer(
            "100k-to-249k",
            "\$100,000 to \$249,999",
            "Test the funding mix against the actual business’s ability to repay.",
          ),
          DiscoverAnswer(
            "250k-plus",
            "\$250,000 or more",
            "Check how much of that capital is liquid and what you want to keep in reserve.",
          ),
          DiscoverAnswer(
            "private",
            "I’ll work it out privately",
            "Use a personal net worth statement, then identify which assets are available as cash.",
          ),
        ],
      ),
      const _Questions("prepare", "capital").check(
        "document-your-funds",
        "folder-01-my-buyer-documents",
        "Your down payment would combine savings and money from a relative. What should your private records show?",
        const [
          DiscoverAnswer(
            "balance",
            "The current bank balance alone.",
            "A balance shows how much is there. It leaves the source and any repayment obligation open.",
          ),
          DiscoverAnswer(
            "paper-trail",
            "Savings records and whether the family money is a gift or a loan, with the supporting records.",
            "Keep a paper trail and make repayment obligations clear when you speak with a lender.",
            correct: true,
          ),
          DiscoverAnswer(
            "verbal",
            "A verbal estimate of both amounts.",
            "Estimates are useful for planning. Gather evidence and confirm when the money will be available.",
          ),
        ],
      ),
    ]),
    BuyerQuestionGroup("health-check", "Quick readiness check", [
      const _Questions("prepare", "health-check").choose(
        "readiness-gaps",
        "folder-01-my-buyer-documents",
        "Which items would you still need to review before a lender conversation?",
        const [
          DiscoverAnswer(
            "tax",
            "My filing status and any tax balance",
            "Confirm the current status and gather the records your lender requests.",
          ),
          DiscoverAnswer(
            "documents",
            "Identity, resume or proof of funds",
            "Gather them in a private buyer folder with restricted access.",
          ),
          DiscoverAnswer(
            "net-worth",
            "My net worth statement and supporting records",
            "List assets and liabilities, then check the amount actually available as cash.",
          ),
          DiscoverAnswer(
            "none",
            "I have reviewed these items",
            "Keep the records current and ask the lender for its deal-specific list.",
            exclusive: true,
          ),
        ],
        limit: 3,
      ),
      const _Questions("prepare", "health-check").check(
        "credit-report",
        "build-or-rebuild-credit-step-by-step",
        "One of your credit reports shows a late payment that you believe is wrong. What’s a good first move?",
        const [
          DiscoverAnswer(
            "ignore",
            "Ignore it because the other report looks fine.",
            "The reports can differ and a lender may look at the one with the error.",
          ),
          DiscoverAnswer(
            "correct",
            "Review both reports, find the payment record and dispute the error with the bureau that shows it.",
            "That gives the bureau evidence and helps you identify any separate overdue accounts to address.",
            correct: true,
          ),
          DiscoverAnswer(
            "new-debt",
            "Open several new credit accounts to improve the score quickly.",
            "New accounts do not correct a reporting error.",
          ),
        ],
      ),
    ]),
    BuyerQuestionGroup("build-a-deal", "Build Johnny’s deal", [
      const _Questions("prepare", "build-a-deal").check(
        "payment-cushion",
        "debt-service-coverage-explained-simply",
        "Johnny has \$40,000 left after paying himself. Which annual loan payment meets his 1.25 coverage target?",
        const [
          DiscoverAnswer(
            "40000",
            "\$40,000",
            "Coverage is 1.0. The full \$40,000 goes to payments.",
          ),
          DiscoverAnswer(
            "32000",
            "\$32,000",
            "\$40,000 ÷ \$32,000 is 1.25. The \$8,000 gap is Johnny’s annual cushion in this example.",
            correct: true,
          ),
          DiscoverAnswer(
            "50000",
            "\$50,000",
            "Coverage is 0.80. Cash after Johnny’s income falls short of the payments.",
          ),
        ],
      ),
      const _Questions("prepare", "build-a-deal").check(
        "seller-note-timing",
        "layer-3-seller-financing",
        "A seller note would reduce Johnny’s bank loan. What should he compare before deciding whether it improves cash flow?",
        const [
          DiscoverAnswer(
            "total-payments",
            "Total annual payments, when seller payments begin, and the obligations that remain later.",
            "A seller note can reduce today’s bank borrowing. Repaying it can still tighten cash flow, and deferred payments remain due.",
            correct: true,
          ),
          DiscoverAnswer(
            "bank-only",
            "The bank payment alone.",
            "Seller payments may come from the same cash flow.",
          ),
          DiscoverAnswer(
            "principal-only",
            "The dollar amount the seller will carry.",
            "Payment timing and terms change how the same principal affects available cash.",
          ),
        ],
      ),
    ]),
    BuyerQuestionGroup("first-screen", "Screen a listing", [
      const _Questions("prepare", "first-screen").check(
        "cleaning-multiple",
        "check-the-price-with-typical-multiples",
        "A fictional cleaning company asks \$360,000 and reports \$120,000 in discretionary earnings. How would you use those numbers?",
        const [
          DiscoverAnswer(
            "two-times",
            "Call it a 2× multiple and move on.",
            "\$360,000 divided by \$120,000 is 3.0×.",
          ),
          DiscoverAnswer(
            "three-times",
            "Calculate 3.0× and ask what supports that price on comparable earnings.",
            "A multiple gives you a question to investigate. Confirm the earnings and what the price includes before relying on it.",
            correct: true,
          ),
          DiscoverAnswer(
            "value",
            "Treat \$360,000 as its verified value.",
            "The asking price and the listing’s earnings are both claims to check.",
          ),
        ],
      ),
      const _Questions("prepare", "first-screen").check(
        "cleaning-risk",
        "a-first-look-at-risks-and-opportunities",
        "The same company has steady sales, but the owner personally manages a customer that makes up 40% of revenue. If that share is within your limits, what would you check first?",
        const [
          DiscoverAnswer(
            "renewal",
            "The customer’s renewal terms and how the relationship would transfer after the sale.",
            "Stable sales can still depend on one relationship. Check both the contract and who keeps it going.",
            correct: true,
          ),
          DiscoverAnswer(
            "ignore",
            "Skip the customer question because sales have been steady.",
            "A steady history says little about whether that customer will stay.",
          ),
          DiscoverAnswer(
            "offer",
            "Make an offer based on the listed earnings.",
            "The customer risk and earnings both need more evidence.",
          ),
        ],
      ),
    ]),
    BuyerQuestionGroup("support", "Who to call first", [
      const _Questions("prepare", "support").sort(
        "adviser-match",
        "who-you-may-need-and-when",
        "Match each situation with the specialist you would call first.",
        const {
          "accountant": "Accountant",
          "lawyer": "Lawyer",
          "lender": "Lender",
          "valuator": "Valuator",
        },
        const [
          DiscoverAnswer(
            "earnings",
            "I want help checking earnings and understanding the tax implications.",
            "An accountant can review financial records and the financial effects of the structure.",
            sort: "accountant",
          ),
          DiscoverAnswer(
            "terms",
            "I need someone to review binding terms before I sign.",
            "A lawyer can flag obligations before you sign.",
            sort: "lawyer",
          ),
          DiscoverAnswer(
            "loan",
            "I want to learn what documents and loan terms a lender would consider.",
            "An early lender conversation can clarify the process and what to prepare.",
            sort: "lender",
          ),
          DiscoverAnswer(
            "price",
            "I need an independent opinion on what the business is worth.",
            "A valuator can assess value using evidence and appropriate methods.",
            sort: "valuator",
          ),
        ],
      ),
      const _Questions("prepare", "support").check(
        "private-files",
        "how-to-keep-it-safe",
        "A broker you’ve just met asks for your full personal financial file. How would you respond?",
        const [
          DiscoverAnswer(
            "all",
            "Share an open link to your full private data room.",
            "An open link gives more access than the request needs.",
          ),
          DiscoverAnswer(
            "selective",
            "Ask why the information is needed and share only the relevant items through restricted access when appropriate.",
            "The private data room stays under your control. Share selectively and respect any confidentiality agreement.",
            correct: true,
          ),
          DiscoverAnswer(
            "dashboard",
            "Put the files in a public listing or note so the broker can find them.",
            "Private buyer and seller documents need controlled storage and access.",
          ),
        ],
      ),
    ]),
    BuyerQuestionGroup("readiness-plan", "Your next steps", [
      const _Questions("prepare", "readiness-plan").choose(
        "weekly-time",
        "7-timeline-and-commitment",
        "How much time can you set aside each week for preparation and search?",
        const [
          DiscoverAnswer(
            "under-5",
            "Under 5 hours",
            "Choose one preparation task and a short recurring listings review.",
          ),
          DiscoverAnswer(
            "5-to-10",
            "5 to 10 hours",
            "Make time for listings, one conversation and follow-ups.",
          ),
          DiscoverAnswer(
            "10-to-20",
            "10 to 20 hours",
            "Add industry research and outreach to your regular schedule.",
          ),
          DiscoverAnswer(
            "over-20",
            "Over 20 hours",
            "Block time to review your pipeline and decide which opportunities deserve attention.",
          ),
          DiscoverAnswer(
            "varies",
            "It varies",
            "Set a small weekly minimum you can keep even during a busy week.",
          ),
        ],
      ),
      const _Questions("prepare", "readiness-plan").plan(
        "first-action",
        "finalize-your-initial-acquisition-strategy",
        "What one action will you take before you start contacting sellers?",
        "Pick a gap you can close, say who or what you need, and set a date. For example, gather proof of funds or draft a brief buyer introduction.",
      ),
    ]),
  ],
  prepareArticle,
  "Review your Buyer Blueprint and preparation plan",
  "Continue to Search and screen",
);

final searchQuestionStage = BuyerQuestionStage(
  "search",
  [
    BuyerQuestionGroup("search-plan", "Your search plan", [
      const _Questions("search", "search-plan").choose(
        "search-routes",
        "1-establishing-your-search-process",
        "Where will you look for opportunities each week?",
        const [
          DiscoverAnswer(
            "marketplaces",
            "Marketplaces and saved alerts",
            "Save a broad search alongside your main filters so you see incomplete or oddly categorized listings.",
          ),
          DiscoverAnswer(
            "brokers",
            "Brokers who handle my target businesses",
            "Introduce yourself early and tell them what fits your Blueprint.",
          ),
          DiscoverAnswer(
            "owners",
            "Owners I contact directly",
            "Make a shortlist and ask whether they would be open to a confidential conversation.",
          ),
          DiscoverAnswer(
            "network",
            "Accountants, lenders and other professional contacts",
            "Ask them to pass on your interest or introduce you with the owner’s permission.",
          ),
          DiscoverAnswer(
            "advisor",
            "A buyer-side acquisition advisor",
            "Confirm whom they represent, what they do and how they’re paid.",
          ),
        ],
        limit: 5,
      ),
      const _Questions("search", "search-plan").plan(
        "weekly-routine",
        "establishing-a-search-routine",
        "What will you do each week with the time you have for your search?",
        "Choose days to check listings, contact owners or brokers, and follow up. Use the weekly time you set in Prepare if you already have one.",
      ),
    ]),
    BuyerQuestionGroup("read-a-listing", "Read a listing", [
      const _Questions("search", "read-a-listing").check(
        "cash-flow-claim",
        "reading-a-business-listing",
        "A fictional listing says “turnkey,” shows \$620,000 of sales and \$150,000 of cash flow, and mentions a building. What would you clarify before screening it?",
        const [
          DiscoverAnswer(
            "profit",
            "Assume the cash flow is net profit and the building is included.",
            "The listing leaves both open. Ask what the cash-flow figure measures and what the price covers.",
          ),
          DiscoverAnswer(
            "verify-labels",
            "Ask which earnings measure is being used, what the owner does, and whether the building is included or leased.",
            "Those details change the earnings comparison, your day-to-day role and what you’ll pay for.",
            correct: true,
          ),
          DiscoverAnswer(
            "sales",
            "Focus on sales to estimate what you could take home.",
            "Sales come before expenses and do not show what cash is available.",
          ),
        ],
      ),
      const _Questions("search", "read-a-listing").check(
        "missing-earnings",
        "when-the-listing-shows-only-revenue",
        "A listing fits your location and role but publishes revenue only. What comes next?",
        const [
          DiscoverAnswer(
            "reject",
            "Rule it out automatically.",
            "Missing information is something to resolve when the opportunity otherwise looks promising.",
          ),
          DiscoverAnswer(
            "count-as-pass",
            "Mark the earnings check as a pass based on revenue.",
            "Revenue does not show what the business can support after expenses.",
          ),
          DiscoverAnswer(
            "request",
            "Record earnings as unknown and request the earnings measure and supporting information.",
            "You can decide whether it’s worth a follow-up while keeping the earnings check open.",
            correct: true,
          ),
        ],
      ),
    ]),
    BuyerQuestionGroup("brokers", "Talk to a broker", [
      const _Questions("search", "brokers").sort(
        "broker-introduction",
        "working-with-business-brokers",
        "Decide what to share in an introductory call with a broker.",
        const {"share": "Share now", "hold": "Hold for later"},
        const [
          DiscoverAnswer(
            "experience",
            "Relevant experience and the role you want",
            "This helps the broker understand where you would fit.",
            sort: "share",
          ),
          DiscoverAnswer(
            "criteria",
            "Industries, location, size and timeline",
            "A short Blueprint lets the broker flag relevant opportunities.",
            sort: "share",
          ),
          DiscoverAnswer(
            "id",
            "Full bank statements and government ID",
            "Share sensitive records only when there is an appropriate reason and a secure way to do so.",
            sort: "hold",
          ),
          DiscoverAnswer(
            "exclusive",
            "An exclusive agreement you haven’t reviewed",
            "Understand the terms and get legal advice before deciding whether to sign.",
            sort: "hold",
          ),
        ],
      ),
      const _Questions("search", "brokers").check(
        "broker-numbers",
        "working-with-business-brokers",
        "A broker says their team has already checked the numbers. How do you use what they provide?",
        const [
          DiscoverAnswer(
            "skip",
            "Skip independent review.",
            "The broker’s work can help your first screen. You still need your own review.",
          ),
          DiscoverAnswer(
            "independent",
            "Ask how the figures were calculated and have your own advisers review them if the deal advances.",
            "The figures are a starting point. Confirm the broker’s role and verify the evidence independently.",
            correct: true,
          ),
          DiscoverAnswer(
            "ignore",
            "Discard the information and start over.",
            "Use it to identify questions and request supporting records.",
          ),
        ],
      ),
    ]),
    BuyerQuestionGroup("off-market", "Reach an owner", [
      const _Questions("search", "off-market").check(
        "owner-outreach",
        "approaching-business-owners-directly",
        "You have identified an owner whose business fits your Blueprint and is not advertised. Which introduction would you use?",
        const [
          DiscoverAnswer(
            "price",
            "“I want to buy your business. What would you take?”",
            "A price question can put an owner on the spot before they have considered a sale.",
          ),
          DiscoverAnswer(
            "private-chat",
            "“I’m interested in your business because of the work you do in this area. Would you be open to a confidential conversation about its future?”",
            "The message explains the interest, protects privacy and leaves room for the owner to decline.",
            correct: true,
          ),
          DiscoverAnswer(
            "retirement",
            "“I heard you’re retiring. Can I talk to your staff about taking over?”",
            "Avoid assuming the owner’s plans or approaching their staff without permission.",
          ),
        ],
      ),
      const _Questions("search", "off-market").check(
        "follow-up-later",
        "your-acquisition-pipeline",
        "An owner likes your introduction and says they may consider a sale next year. What goes in your pipeline?",
        const [
          DiscoverAnswer(
            "active",
            "Mark it as active and request financial statements now.",
            "The owner hasn’t agreed to explore a sale yet.",
          ),
          DiscoverAnswer(
            "hold",
            "Mark it on hold, record what you learned, and agree on when to check in.",
            "A dated next step keeps the relationship open while you search elsewhere.",
            correct: true,
          ),
          DiscoverAnswer(
            "offer",
            "Send an unsolicited offer before they lose interest.",
            "A price discussion is premature when both timing and information are open.",
          ),
        ],
      ),
    ]),
    BuyerQuestionGroup("screening-rules", "Your seven rules", [
      const _Questions("search", "screening-rules").plan(
        "fit-and-limits",
        "your-seven-screening-rules",
        "What fit, price range and deal-breakers will you use on every first screen?",
        "Use your Blueprint to list industries, locations and role. Add a price range and the few conditions that would make you move on.",
      ),
      const _Questions("search", "screening-rules").plan(
        "financial-rules",
        "setting-each-number",
        "What income need, highest multiple, coverage target and cash budget will you use to compare listings?",
        "Work out the four figures for yourself. You can record assumptions or ranges, or leave private figures in your own records.",
      ),
    ]),
    BuyerQuestionGroup("traffic-lights", "Green, yellow or red?", [
      const _Questions("search", "traffic-lights").sort(
        "screening-result",
        "understanding-your-screening-results",
        "Use these screening rules to classify each listing.",
        const {"green": "Green", "yellow": "Yellow", "red": "Red"},
        const [
          DiscoverAnswer(
            "all-pass",
            "All checks pass on the available information.",
            "Take a closer look and verify the seller’s claims as you learn more.",
            sort: "green",
          ),
          DiscoverAnswer(
            "short-cash",
            "The checks pass except for a cash gap.",
            "Identify what might close the gap and test how any extra debt changes the result.",
            sort: "yellow",
          ),
          DiscoverAnswer(
            "no-earnings",
            "The price fits, but the listing has no earnings figure.",
            "You need earnings to run the main checks.",
            sort: "yellow",
          ),
          DiscoverAnswer(
            "concentration",
            "One customer represents 40% of sales and your limit is 25%.",
            "The customer concentration violates a rule you set as a deal-breaker.",
            sort: "red",
          ),
        ],
      ),
      const _Questions("search", "traffic-lights").check(
        "log-a-yellow",
        "your-screening-log",
        "An opportunity is yellow because the owner’s hours and the listed earnings are unclear. What should you record?",
        const [
          DiscoverAnswer(
            "questions",
            "The missing information, your assumptions, who you’ll ask and a date to follow up.",
            "A dated next step turns an open question into something you can resolve.",
            correct: true,
          ),
          DiscoverAnswer(
            "favorite",
            "A favorite marker and nothing else.",
            "When you return to it, you’ll need to reconstruct why it was worth exploring.",
          ),
          DiscoverAnswer(
            "green",
            "A green light so it stays high in the list.",
            "The log should make it clear which checks still need evidence.",
          ),
        ],
      ),
    ]),
    BuyerQuestionGroup("two-minute-screen", "The two-minute screen", [
      const _Questions("search", "two-minute-screen").check(
        "quick-numbers",
        "putting-it-together-johnny-s-two-minute-screen",
        "Johnny’s fictional listing asks \$450,000 and reports \$180,000 in SDE. His income target is \$100,000. What do the multiple and the 15% cushion shortcut show?",
        const [
          DiscoverAnswer(
            "2-5-pass",
            "2.5× earnings. The listing clears the rough \$167,500 earnings hurdle.",
            "\$450,000 ÷ \$180,000 is 2.5×. The hurdle is \$100,000 plus \$67,500. The numbers are still preliminary.",
            correct: true,
          ),
          DiscoverAnswer(
            "2-5-fail",
            "2.5× earnings. The hurdle is \$180,000 plus 15% of asking price.",
            "Start the cushion calculation from Johnny’s income requirement, then add 15% of the price.",
          ),
          DiscoverAnswer(
            "4-5-pass",
            "4.5× earnings. The listing clears the hurdle.",
            "Use the business’s SDE as the denominator for the price multiple.",
          ),
        ],
      ),
      const _Questions("search", "two-minute-screen").check(
        "quick-cash",
        "check-4-cash-to-close",
        "Johnny has \$150,000 available for the same \$450,000 listing. What is a fair reading of the one-third cash shortcut?",
        const [
          DiscoverAnswer(
            "estimate",
            "Roughly \$150,000. It merits checking the actual down payment, fees and working capital.",
            "The shortcut puts him close to the estimate. Confirm actual needs and check for deal-breakers.",
            correct: true,
          ),
          DiscoverAnswer(
            "20-percent",
            "Exactly \$90,000, because the down payment is all he needs.",
            "Closing fees and working capital also need funding.",
          ),
          DiscoverAnswer(
            "no-cash",
            "The reported earnings mean he can assume there is no cash needed.",
            "A positive earnings estimate does not cover the cash-to-close test.",
          ),
        ],
      ),
    ]),
    BuyerQuestionGroup("earnings", "Check the earnings", [
      const _Questions("search", "earnings").sort(
        "add-back-evidence",
        "checking-the-add-backs",
        "Classify these adjustments before you rely on them in Johnny’s revised estimate.",
        const {
          "verify": "Verify before adding back",
          "keep": "Budget the ongoing cost",
          "reserve": "Allow for equipment replacement",
        },
        const [
          DiscoverAnswer(
            "personal",
            "Vehicle lease the seller says was for personal use",
            "Verify the personal use and whether the buyer will need a replacement vehicle.",
            sort: "verify",
          ),
          DiscoverAnswer(
            "repeat",
            "“One-time” repair that appears in each of the last three years",
            "Repeated repairs belong in ongoing costs unless you can explain why they will stop.",
            sort: "keep",
          ),
          DiscoverAnswer(
            "depreciation",
            "Depreciation on trucks that will still need replacement",
            "Depreciation is a noncash charge. Allow for real future replacement spending.",
            sort: "reserve",
          ),
          DiscoverAnswer(
            "owner-wage",
            "Owner’s salary when the buyer must hire a manager",
            "Model a replacement manager’s wage as a recurring operating cost.",
            sort: "keep",
          ),
        ],
      ),
      const _Questions("search", "earnings").check(
        "earnings-recheck",
        "using-the-quick-screen-with-full-finances",
        "Johnny’s reported SDE is \$180,000. He leaves out a \$9,000 unsupported add-back and sets aside \$15,000 for equipment. With \$100,000 of income and about \$53,000 of annual debt payments, what changes?",
        const [
          DiscoverAnswer(
            "still-green",
            "Earnings stay at \$180,000 and coverage stays at about 1.51.",
            "Remove the unsupported adjustment and allow for equipment before you assess debt payments.",
          ),
          DiscoverAnswer(
            "less-cushion",
            "He has \$156,000 before income and debt payments. Coverage drops to about 1.06.",
            "That is \$56,000 available for about \$53,000 of payments. The result falls short of his 1.25 target.",
            correct: true,
          ),
          DiscoverAnswer(
            "no-debt-service",
            "He has \$156,000 before income and debt payments. Coverage is below 1.0.",
            "\$156,000 minus \$100,000 leaves \$56,000, which is just above the debt payments in this example.",
          ),
        ],
      ),
    ]),
    BuyerQuestionGroup("second-look", "Take a second look", [
      const _Questions("search", "second-look").check(
        "three-year-pattern",
        "which-year-to-use",
        "Reported SDE was \$350,000, then \$325,000, then \$280,000. What would you use in your initial downside screen?",
        const [
          DiscoverAnswer(
            "peak",
            "Use \$350,000 because the business has earned it before.",
            "The peak masks a decline that might continue.",
          ),
          DiscoverAnswer(
            "base-case",
            "Use the latest or a lower supported figure and ask what caused the decline.",
            "That tests the deal against weaker earnings while you look for evidence of a recovery.",
            correct: true,
          ),
          DiscoverAnswer(
            "best-year",
            "Average the first two years and ignore the most recent one.",
            "That excludes the most relevant evidence of the decline.",
          ),
        ],
      ),
      const _Questions("search", "second-look").check(
        "concentration-and-financing",
        "customers-and-the-quality-of-the-revenue",
        "David’s largest customer accounts for 45% of sales, above his 30% deal-breaker. Seller financing could close the cash gap, but pushes coverage below 1.0. What’s his decision on the deal as presented?",
        const [
          DiscoverAnswer(
            "proceed",
            "Proceed because the cash gap is closed.",
            "There are two other issues. The loan payments fail the coverage check and the customer exceeds his limit.",
          ),
          DiscoverAnswer(
            "stop-current",
            "Stop as presented and record both the coverage miss and the customer concentration.",
            "Revisit only if something concrete changes. A funding source can close a cash gap while worsening cash flow.",
            correct: true,
          ),
          DiscoverAnswer(
            "negotiate",
            "Negotiate a longer loan term and ignore the customer share.",
            "A different term might change payments but won’t change the customer risk.",
          ),
        ],
      ),
    ]),
    BuyerQuestionGroup("first-contact", "Make first contact", [
      const _Questions("search", "first-contact").check(
        "contact-sequence",
        "how-first-contact-usually-flows",
        "An advertised business clears your initial screen. What is the usual next sequence?",
        const [
          DiscoverAnswer(
            "offer-first",
            "Make an offer and request the financials afterward.",
            "The first screen only establishes that a closer look may be worthwhile.",
          ),
          DiscoverAnswer(
            "enquire",
            "Introduce yourself, review any confidentiality agreement, request the information, then screen again.",
            "This protects the information and gives you a stronger basis for your first conversation and decision.",
            correct: true,
          ),
          DiscoverAnswer(
            "financial-demand",
            "Ask staff to send confidential statements directly.",
            "Go through the seller or their representative and use the agreed process.",
          ),
        ],
      ),
      const _Questions("search", "first-contact").plan(
        "buyer-introduction",
        "writing-your-introduction",
        "How would you introduce yourself to a broker or owner in three or four sentences?",
        "Explain what interests you, what relevant experience you bring and what information you’d like next. Draft it without names or confidential figures.",
      ),
    ]),
    BuyerQuestionGroup("seller-readiness", "Is the seller ready?", [
      const _Questions("search", "seller-readiness").sort(
        "seller-signals",
        "seller-readiness-checklist",
        "Which first-call signals give you confidence, and which need a follow-up?",
        const {"ready": "Encouraging sign", "slow": "Slow down"},
        const [
          DiscoverAnswer(
            "timeline",
            "The owner can explain their timeline and how long they can help with handover.",
            "Clear expectations give you a starting point for checking whether your timelines fit.",
            sort: "ready",
          ),
          DiscoverAnswer(
            "partner",
            "A co-owner has not been told they are considering a sale.",
            "Find out who has to agree and whether they are ready to have that conversation.",
            sort: "slow",
          ),
          DiscoverAnswer(
            "records",
            "The owner delivers the records they promised.",
            "Following through is a positive sign. You still need to review the records.",
            sort: "ready",
          ),
          DiscoverAnswer(
            "no-price",
            "The seller cannot explain their expectations and asks you to make the first offer.",
            "Understand expectations before committing time to negotiations.",
            sort: "slow",
          ),
        ],
      ),
      const _Questions("search", "seller-readiness").check(
        "first-call-question",
        "your-first-conversation-with-the-seller",
        "The owner says they work “very little.” Which question would tell you most about what you’d take over?",
        const [
          DiscoverAnswer(
            "weekly",
            "“Walk me through last week. Which customers, decisions or problems needed you directly?”",
            "Asking for a real week reveals responsibilities that a general claim can hide.",
            correct: true,
          ),
          DiscoverAnswer(
            "hours",
            "“Can you confirm it takes fewer than ten hours?”",
            "That suggests an answer and leaves out the responsibilities and who can take them on.",
          ),
          DiscoverAnswer(
            "discount",
            "“Will you reduce the price if the job takes longer?”",
            "Find out what the role requires before discussing a price adjustment.",
          ),
        ],
      ),
    ]),
    BuyerQuestionGroup("compare", "Compare and decide", [
      const _Questions("search", "compare").check(
        "compare-fairly",
        "compare-on-the-same-basis",
        "One broker quotes last year’s SDE. Another gives forecast EBITDA. You like both businesses. How would you compare them?",
        const [
          DiscoverAnswer(
            "bigger",
            "Rank the higher stated number first.",
            "The figures use different measures and periods.",
          ),
          DiscoverAnswer(
            "normalize",
            "Put both on the same earnings basis and period, use consistent financing assumptions, and mark estimates.",
            "Then you can see which differences come from the business and which come from how the numbers were calculated.",
            correct: true,
          ),
          DiscoverAnswer(
            "price-only",
            "Compare by asking price alone.",
            "The price needs context about earnings, ownership demands and what’s included.",
          ),
        ],
      ),
      const _Questions("search", "compare").sort(
        "next-decision",
        "what-to-have-in-hand",
        "Match each opportunity to what you would do next.",
        const {
          "proceed": "Proceed",
          "request": "Request information",
          "pause": "Pause",
          "discontinue": "Discontinue",
        },
        const [
          DiscoverAnswer(
            "good-fit",
            "The screen holds up, you know what is unresolved and there may be a credible financing path.",
            "Move into Evaluate for a deeper review.",
            sort: "proceed",
          ),
          DiscoverAnswer(
            "missing",
            "Two large add-backs could change the result and neither has evidence.",
            "Ask for supporting records before committing more time.",
            sort: "request",
          ),
          DiscoverAnswer(
            "later",
            "The owner would consider a sale next year.",
            "Keep the relationship and set a follow-up date.",
            sort: "pause",
          ),
          DiscoverAnswer(
            "hard-no",
            "The opportunity violates a fixed deal-breaker.",
            "Record the reason and move on.",
            sort: "discontinue",
          ),
        ],
      ),
    ]),
  ],
  searchArticle,
  "Review your search plan and screening rules",
  "Continue to Evaluate",
);

BuyerQuestionStage? buyerStageFor(String id) => switch (id) {
  'prepare' => prepareQuestionStage,
  'search' => searchQuestionStage,
  _ => null,
};

final buyerQuestionJourneyCopy = <String, String>{
  ..._stageCopy(prepareQuestionStage),
  ..._stageCopy(searchQuestionStage),
};

Map<String, String> _stageCopy(BuyerQuestionStage stage) => {
  for (final group in stage.groups) stage.groupTitleKey(group.id): group.title,
  for (final section in stage.article) ...{
    '${stage.articleKey(section.id)}.title': section.title,
    '${stage.articleKey(section.id)}.body': section.body,
  },
  for (final question in stage.questions) ...{
    question.questionCopyKey: question.question,
    if (question.helper.isNotEmpty)
      '${question.copyPrefix}.helper': question.helper,
    for (final answer in question.answers) ...{
      question.choiceCopyKey(answer): answer.label,
      '${question.copyPrefix}.explanation.${answer.id}': answer.explanation,
    },
    for (final label in question.sortLabels.entries)
      '${question.copyPrefix}.sort.${label.key}': label.value,
  },
};

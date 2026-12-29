/// Stable programme slots are editable marketing copy, not confirmed bookings.
const webinarProgrammeIds = [
  'first-acquisition',
  'getting-ready',
  'screening',
  'due-diligence',
  'handover',
  'first-90-days',
];
const webinarWorksheetIds = [
  'buying-criteria',
  'due-diligence-questions',
  'business-handover',
];

const webinarProgrammeCopy = <String, String>{
  'webinars.programme.updates.action': 'Get webinar updates',
  "webinars.programme.status": "PROPOSED 2027 PROGRAMME",
  "webinars.programme.title": "Six conversations. One ownership journey.",
  "webinars.programme.body":
      "Follow the ideas in the Learning dashboard, from discovering your fit to preparing a thoughtful handover and finding your feet as an owner.",
  "webinars.programme.note":
      "Proposed dates · 12–1 p.m. Pacific · Free, online. Dates and later speakers will be confirmed before registration opens.",
  "webinars.feature.takeaways": "Three things you’ll take away",
  "webinars.feature.speaker.pending": "Speaker to be announced",
  "webinars.feature.takeaways.pending":
      "The session outline and three key takeaways will be shared when the programme is confirmed.",
  "webinars.library.title": "Keep learning, at your own pace.",
  "webinars.library.body":
      "Put the ideas into practice with a worksheet, or revisit a conversation once its recording is available.",
  "webinars.library.worksheets": "Practical worksheets",
  "webinars.library.download": "Open worksheet · fillable PDF",
  "webinars.library.replays": "Session replays",
  "webinars.library.replays.pending":
      "Our replay library starts after the first live session. Approved recordings will appear here when they’re ready.",
  "webinars.library.watch": "Watch replay",
  "webinars.faq.title": "A few things you might be wondering.",
  "webinars.faq.0.question": "Are the webinars free?",
  "webinars.faq.0.answer":
      "Yes. The Pactus webinar programme is free to attend, with no purchase required.",
  "webinars.faq.1.question": "Who are they for?",
  "webinars.faq.1.answer":
      "People considering their first acquisition, owners exploring succession, and anyone involved in a business handover. You can start with the topic that fits your questions.",
  "webinars.faq.2.question": "How do I join a session?",
  "webinars.faq.2.answer":
      "Use the join button for a confirmed session. If dates are still being planned, you can request webinar updates when the announcements list opens. Updates are separate from a session registration.",
  "webinars.faq.3.question": "Can I watch later?",
  "webinars.faq.3.answer":
      "When a session has an approved recording, its replay will be listed here. A replay is not guaranteed for every session. The worksheets are available now.",
  "webinars.worksheet.buying-criteria.title": "Your buying brief",
  "webinars.worksheet.buying-criteria.body":
      "Explore your owner role, business fit, non-negotiables and next action.",
  "webinars.worksheet.due-diligence-questions.title":
      "Questions before decisions",
  "webinars.worksheet.due-diligence-questions.body":
      "Separate observations from assumptions, record sources and organise follow-up questions.",
  "webinars.worksheet.business-handover.title": "A thoughtful handover",
  "webinars.worksheet.business-handover.body":
      "Map the people, knowledge, responsibilities and review points involved in a transfer.",
  "webinars.programme.first-acquisition.title":
      "Your first acquisition: start with a clear purpose",
  "webinars.programme.first-acquisition.date": "21 January 2027",
  "webinars.programme.first-acquisition.stage": "Discover / Prepare",
  "webinars.programme.first-acquisition.speaker": "Daniela Fischer",
  "webinars.programme.first-acquisition.body":
      "Turn your goals and experience into a buying brief before you start searching.",
  "webinars.programme.first-acquisition.takeaway.0":
      "Define the role you want as an owner.",
  "webinars.programme.first-acquisition.takeaway.1":
      "Turn your non-negotiables into practical search criteria.",
  "webinars.programme.first-acquisition.takeaway.2":
      "Choose a manageable next step in your acquisition journey.",
  "webinars.programme.getting-ready.title": "Get ready for your search",
  "webinars.programme.getting-ready.date": "18 March 2027",
  "webinars.programme.getting-ready.stage": "Prepare / Search and screen",
  "webinars.programme.getting-ready.speaker": "Speaker to be announced",
  "webinars.programme.getting-ready.body":
      "Organise your preparation, questions and support before approaching opportunities.",
  "webinars.programme.screening.title":
      "Find the questions behind an opportunity",
  "webinars.programme.screening.date": "20 May 2027",
  "webinars.programme.screening.stage": "Search and screen / Evaluate",
  "webinars.programme.screening.speaker": "Speaker to be announced",
  "webinars.programme.screening.body":
      "Explore how a business works and compare what you know with what you still need to learn.",
  "webinars.programme.due-diligence.title":
      "Due diligence: move from assumptions to evidence",
  "webinars.programme.due-diligence.date": "15 July 2027",
  "webinars.programme.due-diligence.stage": "Evaluate / Validate",
  "webinars.programme.due-diligence.speaker": "Speaker to be announced",
  "webinars.programme.due-diligence.body":
      "Build an organised question list and identify the evidence and people who can help answer it.",
  "webinars.programme.handover.title":
      "Business handovers that keep people in the picture",
  "webinars.programme.handover.date": "16 September 2027",
  "webinars.programme.handover.stage": "Acquire / Transition",
  "webinars.programme.handover.speaker": "Speaker to be announced",
  "webinars.programme.handover.body":
      "Explore succession, ownership transfers and the practical work of sharing knowledge and responsibilities.",
  "webinars.programme.first-90-days.title": "Your first 90 days as an owner",
  "webinars.programme.first-90-days.date": "18 November 2027",
  "webinars.programme.first-90-days.stage": "Manage and grow",
  "webinars.programme.first-90-days.speaker": "Speaker to be announced",
  "webinars.programme.first-90-days.body":
      "Plan your early conversations, learning priorities and first review after taking over.",
  "webinars.replay.0.title": "",
  "webinars.replay.0.body": "",
  "webinars.replay.0.url": "",
  "webinars.replay.1.title": "",
  "webinars.replay.1.body": "",
  "webinars.replay.1.url": "",
  "webinars.replay.2.title": "",
  "webinars.replay.2.body": "",
  "webinars.replay.2.url": "",
};

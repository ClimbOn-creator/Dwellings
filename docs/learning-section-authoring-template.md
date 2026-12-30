# Pactus Learning section template

Use `lib/models/learning_curriculum.dart` to add lessons and prompts. The dashboard renders them through `LearningLessonTemplate`; desktop navigation expands each stage into lessons and scrolls independently, while compact screens have a lesson picker. This first implementation adapts the supplied eight-page Discover buyer document into ten lessons with nine structured questions. Other stages and tracks have an overview and a reflection scaffold for their own curriculum.

The desktop sidebar can collapse to a 72-pixel icon rail or resize between 216 pixels and the smaller of 360 pixels or 32% of the workspace width. A grey highlight identifies the selected lesson. Drag the divider, use the collapse/expand buttons, or double-click the divider to reset its width. The chosen width remains while browsing the current workspace.

The reading surface is white. Questions appear between passages of the lesson body inside still, scalable glass bubbles with varied rounded silhouettes. Account controls sit in the desktop sidebar rather than a full-width top strip. The reading layout divides the current published body for display only: it keeps its original permanent copy key and never writes fragments back to the database. Optional question bridges use `learning.question.<question-id>.context` copy slots.

## Copy this structure for each stage

| Field | What to supply |
| --- | --- |
| Track and stage | Buying, Succession or Transfer; Discover, Prepare, Search and screen, Evaluate, Validate, Acquire or Manage and grow |
| Permanent lesson ID | A stable identifier such as `ownership-models`; do not change when rewriting a heading |
| Title and learning outcome | One clear topic and what the learner should understand afterward |
| Short explanation | A focused explanation, ideally 100–200 words; split long topics into subsections |
| Visual learning | A sequence, comparison, diagram or worked example that explains the text; label examples as fictional |
| Reflect | One to three optional prompts at a natural pause; include “not sure” where appropriate |
| Next action | A concrete prompt, with an optional private note |
| Sources and review | Source document/pages, reviewer, review date and limitations; verify changing external facts before publication |
| Matching purpose | Exact explicit signal collected, how it helps, and what must not be inferred |

```dart
LearningLesson(
  'permanent-lesson-id',
  'A concise lesson title',
  'Explain one topic in plain language.',
  'Choose one manageable next step.',
  steps: ['A useful comparison or sequence', 'Another clear point'],
  example: 'An explicitly fictional example, if helpful.',
  prompts: [
    LearningPrompt('stage.permanent_signal', 'Your optional question?', [
      LearningChoice('stable_option', 'Displayed answer'),
      LearningChoice('unsure', 'Not sure yet', exclusive: true),
    ], limit: 1),
  ],
)
```

Register every new public sentence under its permanent copy ID in `learningCurriculumCopy`, including question labels, option labels, example and visual steps. Existing `learning.track.<track>.<stage>.title/body` slots remain the overview slots; published overrides win. Existing text/image records and media are never reset. Numbered visual step slots are also permanent: preserve their IDs when changing the order. New diagrams/media need new stable slot identities. Do not put answers in `site_content`, a public member bio or a shared bucket.

Questions in guided lessons and “My learning profile → Question library” use the same question/option IDs and answer record. A wording-only change keeps IDs and version. A changed meaning needs a new ID or an explicit version/migration plan; preserve the previous response. Do not reuse retired IDs.

## Discover question map

| Lesson | Question / signal ID | Format | Intended future use |
| --- | --- | --- | --- |
| Start with your reasons | `discover.ownership_goals` | Multiple, or exclusive still exploring | Learning priorities and stated goals |
| Start with your reasons | `discover.life_priorities` | Maximum three, or exclusive still exploring | Lifestyle priorities |
| Start with your reasons | `discover.stated_exploration_stage` | One | Self-described interest, not verified readiness |
| Recognize your experience | `discover.self_reported_experience` | Multiple, or exclusive unknown | Self-reported strengths and learning gaps |
| Choose your role | `discover.ownership_models` | Multiple, or exclusive unknown | Preferred operating involvement |
| Choose your role | `discover.desired_roles` | Multiple, or exclusive open/unknown | Desired responsibilities |
| Find the kind of opportunity that fits | `discover.opportunity_styles` | Multiple, or exclusive open/unknown | Stable, growth, improvement or turnaround interests |
| Explore how you could buy | `discover.acquisition_paths` | Multiple, or exclusive unknown | Independent, partner, investor or search-fund learning |
| Make room for the transition | `discover.transition_preference` | One | Work transition preference |

Blank, unsure and open to different options are distinct. Picking a fictional buyer story must never silently assign answers. Succession and Transfer keep separate records and must not inherit buyer questions without an appropriate curriculum review.

## Private persistence contract

`public.learning_profile_responses` has one row per `(user_id, track)`, owner-only row-level policies, no guest table or RPC access, `answers`, `completed_lessons`, `personalisation_enabled`, `revision` and server `updated_at`. It does not modify any public content or profile.

Each answer is `{question_version: 1, source_lesson: 'discover.motivations', value: ['stable_option'], updated_at: '<server timestamp>'}`. Next-action notes use a separate `<stage>.<lesson>.next_action` question ID, string value, maximum 800 characters. Treat notes as private reflection, not structured matching evidence. Preserve unedited keys when saving other lessons.

The `save_learning_profile_responses` SECURITY INVOKER RPC checks ownership through RLS, validates payload shape/size and saves against the expected revision. A stale revision fails instead of overwriting another tab. The app retains its draft on failure; explicit reload confirms replacement of unsaved work. Drafts stay in memory across lessons and tracks, not browser storage, and are cleared immediately on account change. Save before closing the workspace/browser. Profile controls allow answer review/edit, consent changes and clearing answers; clearing preserves lesson completion and requires saving to confirm.

The table and RPC enforce ownership and generic payload limits. Any future matching endpoint must independently validate recognized question versions, canonical option IDs, selection limits and source scope before consuming them; client answers are self-reported and not authorization or eligibility evidence. Restricting access in the UI is never a substitute for the database policies.

## Matching rollout

The current implementation collects the profile, provides a shared question library, and previews explainable learning suggestions. Personalization starts off. It does **not** activate deal or professional rankings, send private answers to third parties, or contact a professional. Users can browse the existing Resources catalogue.

For the next step, add explicit industry, geography, service need, desired timing and (only where needed) financial constraints in the relevant stages. Validate the current catalogue/listings against compatible fields before matching. Use:

- Deals: explicit search filters + required owner role + opportunity style, subject to listing visibility/status and sufficient listing data.
- Resources: stage, topic, region and verified current eligibility/intake. Explain why each resource is relevant; interest is not eligibility.
- Professionals: requested specialty, region, availability and verified service scope, with clear representation/fees. Paid membership must not silently improve rank or guarantee a referral.

Return reasons, missing criteria and unknowns; suppress unavailable or unauthorized candidates. Don’t infer budget, loan approval, qualifications, readiness or certainty from lesson completion, job title or answer count. Sharing a profile for an introduction needs its own explicit user action/permission. Opting out must stop personalized ranking and clear derived matching state. Define a retention policy and privacy notice before expanding use beyond private learning.

## Validation

Run `flutter test --no-pub`, the README mock-Supabase editor persistence test, and the web build. Database verification must cover anonymous rejection, account A/B isolation, owner save/reload, first insert and stale revision rejection, opt-out and clear behavior. Use transaction-scoped synthetic users and roll back all fixtures; never alter real profiles for testing.

Source adaptation: `1 PACT_Discover.docx (1).pdf` (supplied buyer curriculum, 8 pages). The supplied forecast was omitted pending verification. Existing saved owner content remains authoritative.

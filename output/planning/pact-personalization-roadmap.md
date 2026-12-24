# PACT learning-to-matching roadmap

Planning proposal only. This document does not create tracking, change app pages, migrate the database, publish profiles or activate a matching algorithm.

## 1. The product direction

Use the Learning dashboard both to help people understand ownership and to let them gradually tell PACT what matters to them. Save those confirmed answers against their account. Use that private record to recommend relevant professionals/members, learning and support resources, and market listings.

Keep the public profile uncluttered. The matching record should not appear in the public bio, profile cards, directory or member-facing documents. Give its owner a quiet Settings > Personalization entry to review, correct, reset or turn off personalization. Private is not the same as secret from the person concerned.

Suggested explanation at the first profiling prompt: “Your saved answers help tailor your learning and recommendations. They do not appear on your public profile. You can review or change your preferences in Settings.” Asking PACT to personalize recommendations and agreeing to share details with a member should be separate choices.

The previous guide contained four formats. This proposal keeps those four and adds a fifth: short scenario/decision exercises. All five are presentation methods feeding one shared question and answer system, not five separate profiles.

## 2. The shared information flow

Learning question or exercise -> learner saves an answer -> private account response -> structured preferences and learning needs -> matching engine -> recommendations with reasons -> optional feedback -> updated recommendations.

Progress and preferences are different records. Finishing a lesson says something about progress. A profile answer says something about what the learner wants. A scenario check can suggest a learning need. None alone proves acquisition readiness or verifies professional competence.

Use permanent question IDs and stable option IDs independent of the wording or format. For example, a question about the desired owner role has one ID whether opened from a question library, a lesson or a Buyer Profile flow. Show a previously saved answer rather than asking for it repeatedly. A newer explicit answer replaces an older preference; old screens must not silently overwrite it.

A saved preference should record its value, user/account ID, question version, source question ID, update time, whether it was directly stated or inferred, and its confidence. Keep unknown distinct from no, zero and not eligible. Retain answer history only for a defined purpose and period; resetting answers must also remove/rebuild derived preferences and recommendation caches.

## 3. How each of the five formats contributes

| Format | Learning experience | Useful input for matching | Guardrail |
| --- | --- | --- | --- |
| 1. Clickable question library | Open a topic, read its answer, optionally save a related preference | Saved answers are direct signals; a deliberately followed/saved topic can be an interest signal | Merely opening a page is weak context, not proof of intent, income, skill or expertise. Click tracking is optional, not required for the MVP. |
| 2. Guided short lessons | Learn one concept, then answer one relevant personal question or a short check | Confirmed goals, owner-role preferences, stage, and clearly identified learning needs | Do not manufacture a quiz on every slide. Separate personal preferences from factual checks. |
| 3. Follow a buyer story | Explore Johnny, Sarah or David and compare a situation with their own goals | A scenario can suggest a preference to confirm: “Would you prefer a gradual transition too?” | Choosing a character is not permission to inherit that character's finances, location or personality. Save the user's confirmation, not a fictional persona. |
| 4. Build my Buyer Profile | Add a small number of personal answers as each topic becomes relevant | Highest-priority direct preferences: goals, desired operating role and later explicit search criteria | Avoid another long intake form. Allow Not sure yet and later edits. Never silently turn private answers into a public profile. |
| 5. Short scenario/decision exercises | Compare two fictional opportunities or decide what information is missing | Separate learning gaps from explicitly confirmed tradeoffs and preferences | A wrong practice answer recommends learning, not a hidden negative score on the person. Fictional choices cannot establish real financial capacity or suitability. |

Prefer explicit saved answers first, then optional explicit feedback such as “less like this.” Treat browsing observations as weaker, revisable context only if the person has agreed to that use. No psychological or sensitive-trait inference is needed for this product.

## 4. What the Discover draft can tell us

The supplied buyer draft has nine profiling prompts. Proposed use:

| Existing prompt | Directly supported private field | Potential use |
| --- | --- | --- |
| Motivation for ownership | ownership_goals[] | Relevant learning and conversations; later listing fit only where listing evidence supports the goal |
| Desired life outcomes, up to three | life_priorities[] | Order explanatory resources; identify questions to clarify, without promising outcomes |
| Current interest in buying | stated_exploration_stage | Adjust the suggested next learning step; do not label this verified deal readiness |
| Experience brought to a business | self_reported_experience[] | Offer introductory or deeper resources, while preserving access to both |
| Ownership models to explore | ownership_models[] | Match to documented operating-role requirements where available |
| Desired company role | desired_roles[] | Match relevant roles and learning; distinguish preferences from experience |
| Business/opportunity preferences | opportunity_styles[] | Compare stable/growth/improvement preferences with explicitly tagged listing information |
| Acquisition pathways to explore | acquisition_paths[] | Surface relevant pathway explanations and appropriately tagged members |
| Preferred transition from current work | transition_preference | Recommend transition learning and flag compatibility questions; do not guess available hours or a purchase date |

These answers do not provide a target industry, location, transaction-size range, available capital, financing approval, exact timeline or specific service need. Add those questions later, when relevant, with clear optionality and units/currency. Do not invent them from this document or infer a budget from a job title. Examples of later fields: target industries in Prepare/Search; geography and must-haves in Search; support needed in Evaluate/Validate; handover priorities in Acquire; operating support in Manage and grow.

The draft is for buyers. Succession, transfer and member/professional tracks need role-appropriate questions and mappings before they share the same feature vocabulary. Completing buyer lessons must not create professional credentials or claims on a member profile.

## 5. A private profile without a cluttered profile page

Proposed logical records, linked to the existing account ID:

- Question catalogue: stable IDs, answer types, versions, source lessons, optionality and mapping to preferences.
- Private learning answers: validated direct responses and last-confirmed revisions.
- Private matching profile: current derived preferences, evidence sources, unknown fields and freshness; separate role-specific sections where needed.
- Learning progress: started/completed lessons, saved reading position and meaningful practice results; separate from preferences.
- Candidate metadata: tags and eligibility/visibility information for members, resources and listings.
- Recommendation results and feedback: candidate IDs, reasons, algorithm/profile/catalogue versions and explicit feedback. Avoid copying raw personal responses into analytics logs.

Use private database records and narrowly scoped authenticated access. The owner can retrieve their own preferences through Settings; other users and public-directory queries cannot. The matching service may read only what it needs. Limit staff access by purpose and log sensitive access. Do not put responses in `public.site_content`, editable public copy, public profile JSON or anonymous listing briefs. Do not treat a collapsed UI section as a privacy boundary.

The existing repository includes professional-background fields for services, industries, transaction types, jurisdictions, deal-size ranges and availability, as well as preference and explainable matching code. Reuse validated vocabulary and eligible candidate records where appropriate, after confirming the live deployment. The new learner-response layer is still proposed; the presence of repository migrations is not proof that a feature is active in production.

Before introducing new tables, inspect the existing schema and all profile/directory endpoints. Keep published owner content and immutable editor keys untouched. A private schema is useful isolation, but table grants, row-level security and server authorization still need explicit design and tests. Supabase documents these access controls and schema exposure separately: https://supabase.com/docs/guides/database/postgres/row-level-security and https://supabase.com/docs/guides/api/using-custom-schemas.

## 6. Start with explainable matching rules

Build three recommendation pipelines sharing the private profile, not one universal compatibility score. An appropriate starting architecture is candidate generation, scoring and re-ranking; Google describes this general pattern here: https://developers.google.com/machine-learning/recommendation/overview/types. The weights below are PACT design proposals, not validated predictive models.

First, restrict each candidate pool to content the user is authorized to see. Exclude inactive/unpublished records, respect mutual blocks and contact rules, and distinguish public listings, confidential opportunities and anonymous member briefs. Match eligibility is not permission to reveal an item.

Second, honor explicit hard requirements only when supported by known data. Do not turn every preference into an exclusion. For unknown fields, keep a broad set of possibilities, explain uncertainty and ask one useful follow-up question instead of assuming a mismatch.

Third, rank the remaining candidates using separate rules:

| Recommendation type | Proposed initial scoring factors, totaling 100 | Example explanation |
| --- | --- | --- |
| Members/professionals | Service need 40; service region 20; industry experience 15; relevant stage 15; availability 10 | “Offers the service you requested in your region, with relevant transaction experience.” |
| Resources | Current topic/need 35; stage 25; learning need 20; stated format preference 10; freshness 10 | “Explains the ownership models you are exploring.” |
| Listings | Target industry 25; geography 20; documented operating-role fit 20; stated search-price range 15; opportunity type 10; timing 10 | “Matches your selected industry and region; the owner role still needs clarification.” |

Use verified/quality and access requirements as gates where appropriate, not as claims inferred from a user bio. Resource funding eligibility remains something to check against official criteria; a recommendation does not establish approval. Listing-price preferences are not verified affordability or lending decisions. Compare amounts only with explicit currency and compatible units, and handle unavailable or stale information honestly.

Keep evidence coverage separate from ranking. A high rank supported by two known fields is not “95% compatible.” Missing values should not be converted into zeros. Compare candidates on common supported factors, require enough evidence for strong labels and show what is unknown. A human-readable reason is more useful than a precise-looking percentage in the first version.

Finally, re-rank for variety, freshness and complementary needs: for example, an explanatory resource, a practical checklist and a suitable professional rather than three near-duplicates. Membership payments, sponsorship and referral economics should not silently boost an organic compatibility score. Keep any sponsored placements distinct and disclosed, consistent with PACT's stated transparency and freedom of advisor choice.

## 7. How the system improves over time

Update the current profile after a confirmed answer changes. Recompute relevant recommendations when preferences, stage, candidate metadata or explicit feedback change. Version the rules and cached results so an old profile cannot keep serving stale recommendations after an edit or reset. On revocation/deletion, stop behavioral collection for that purpose and invalidate affected derived data according to the agreed retention rules.

Initially, “learning from users” means accumulating better directly stated preferences, useful learning checks and feedback. It does not require training a machine-learning model. Start with versioned rules that can be inspected and corrected. Consider statistical learning later only when enough representative, permissioned outcomes exist to compare against that baseline; there is no magic universal minimum sample count.

Useful feedback: relevant/not relevant, wrong region, different owner role, already know this topic, hide this item, interested in speaking with this member. A dismiss action should ask an optional reason rather than guessing why someone dismissed it. Saving a listing is evidence of interest, not proof of a compatible or successful acquisition.

Show an owner-facing “Why this was suggested” reason and let them correct a preference. Do not reveal their private budget, experience gaps or answers to the recommended member without a separate sharing action. The user chooses whom to contact; recommendations must not automatically send introductions, publish briefs or expose contact information.

## 8. Phased roadmap and release gates

| Phase | Work | What must be true before the next phase |
| --- | --- | --- |
| 1. Define the signals | Map the nine Discover prompts, canonical option IDs, required candidate tags, purpose/privacy text and the five format adapters. Identify questions not covered by the draft. | Each saved value has a clear meaning and recommendation use; no hidden assumptions. |
| 2. Save private responses | Build account-linked answer storage, owner-only Settings controls, validated saves, revision checks and reset/retention behavior. Preserve public profiles and editor content. | Cross-account access fails; stale/offline saves cannot overwrite newer confirmed answers; reset removes relevant derived state. |
| 3. Pilot Discover and resource recommendations | Use the guided-plus-question-library design. Collect only a few relevant prompts at each pause. Tag the current resource catalogue and add simple explanations/feedback. | The end-to-end flow works with a new account, unknown answers, returning users and every supported format. People can understand, finish, resume and correct it. |
| 4. Add member compatibility | Reuse suitable structured member fields; validate service, region, availability and verification data. Respect contact/visibility rules and existing team relationships. | Test cases produce sensible reasons; private answers never appear on counterpart/public endpoints; introductions stay user-initiated. |
| 5. Add listing compatibility | Structure listing industry, geography, role requirements, opportunity type, price/currency and availability. Add later explicit search preferences. | Only permitted/live candidates appear; stale/confidential records and missing data are handled; no implied financial approval. |
| 6. Refine and expand | Review explicit feedback, dismissal reasons, catalogue gaps and outcomes; tune versioned rules. Extend questions across later stages/tracks before considering learned ranking. | Each new ranking approach beats the baseline on agreed evaluation criteria without worsening privacy, relevance or coverage. |

Do not launch all five presentation formats at once. Make one shared answer service, start with formats 1 and 2, then add stories, the profile flow and scenario exercises as interfaces to that same service. This controls content maintenance and makes the evidence comparable.

## 9. What success should mean

Track the ability to finish a useful lesson, resume, correct a preference and explain a recommendation. Evaluate recommendation relevance through direct feedback and reviewed examples, not just clicks. Check no-result rates, stale/unavailable suggestions, unknown-field coverage and whether different needs receive appropriate results. Measure accepted conversations or useful next actions separately from exposures; an acquisition outcome is delayed and cannot be inferred from saving a listing.

Keep a reviewed test set covering: a brand-new account, unsure answers, changed goals, sparse candidate tags, an unavailable professional, an inaccessible listing, conflicting currencies, a previous dismissal, a profile reset, and two simultaneous edits to the same preference. Test public and cross-account endpoints explicitly. Evaluate the three target types separately and avoid optimizing only toward the most popular members or listings.

## Recommended first deliverable

A Discover prototype that saves its nine answers privately, shows a quiet Personalization settings entry and returns a small set of explainable resource suggestions. Demonstrate the same saved answer from the question library and guided lesson. Add one mock member match and one mock listing match to review the reasons and data gaps before enabling live matching. No real member contact, public profile update or listing publication is required for this prototype.

## Sources and scope

- Supplied `1 PACT_Discover.docx.pdf`, buyer curriculum dated 12 December 2026, for the nine prompts, examples and PACT transparency material. This plan reorganizes those inputs; it does not independently verify every claim in the curriculum.
- Existing repository files, inspected read-only: `lib/services/buyer_resources.dart`, `lib/services/member_deal_marketplace_service.dart`, `lib/services/marketplace_service.dart`, and the structured experience / professional matching migrations.
- Official Supabase and Google documentation linked above supports general architecture. Proposed PACT weights, phases, interface details and release gates are planning choices requiring validation.

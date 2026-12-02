# Lunara project plan

> The current scope uses Flutter and Dart for both mobile platforms and Python for the API. The original web boards are visual references. Subscription work is outside the current scope. See the [Flutter implementation report](lunara-implementation.md) for the delivered work and release gates. The historical plan follows below.

**Status** — Proposed implementation plan, based on the supplied references and the current Lunara checkout. Source review dated December 1, 2026.

## 1. Release goal and scope

Turn the Android and iOS prototype into a Vietnamese-first reflection app. A user should be able to finish onboarding, draw and revisit a real Tarot spread, and read the horoscope for their sign and local date. Add photo-based palm readings and contextual chat behind feature flags, then enable them only after their release criteria are met. Premium follows once purchase, restore, and access checks work end to end.

| Release | Included | Release evidence |
| --- | --- | --- |
| Core beta | Persistent onboarding and preferences, 78-card library, daily draw, one- and three-card spreads, reading history, Western sun-sign daily horoscopes | Primary journeys work on Android and iOS. The card library and recent saved readings work offline. |
| Full MVP | One-hand palm reading and retake, contextual Vietnamese chat, deletion controls, backend quotas | Real results appear on the default app entry point. Palm and chat each pass their device, quality, cost, and deletion gates. |
| Paid release | Store subscription, restore, server-owned entitlement, support for refunds and expiry | Store sandbox tests and server reconciliation pass on both platforms. |

Keep the remaining reference spread types visible only when they are functional. Defer full natal charts, palm comparison and PDFs, an in-house vision model, social features, and a public production web app. Position readings as interpretation for entertainment and reflection. Separate observable palm findings from their traditional meanings and avoid definitive predictions or health, financial, or legal advice in generated readings.

## 2. What the seven references contribute

| Source | Workflow, features, and architecture | Decision for Lunara |
| --- | --- | --- |
| [searge/tarot](https://github.com/searge/tarot) | Static Rider–Waite reference with English and Ukrainian entry points, card browsing and modal details. Stable card IDs join XML files for structure, metadata, and translations through XSLT. JavaScript handles UI and language navigation. | Use the separation of IDs, metadata, localization, and assets in a versioned JSON catalog the existing app can consume. GitHub labels the repo CC BY-SA 4.0 and the README describes the imagery as public domain. Record provenance and verify rights for the exact scans, text, and other assets before use. |
| [GitHub `tarot-readings` topic, HTML](https://github.com/topics/tarot-readings?l=html&o=desc&s=stars) | A discovery index sorted by stars. [wcnunes/tarot](https://github.com/wcnunes/tarot) illustrates the lightweight daily-draw experience. [TarotGuide](https://github.com/moonlightbab3/TarotGuide) illustrates a standalone offline guide with an HTML entry point, manifest, and service worker. The index also surfaces educational and booking sites. | Combine the daily draw and offline reference patterns. Bundle content in the mobile app and use the topic to benchmark UX. Each candidate has its own license and maintenance status. |
| [Vedika palmistry guide](https://vedika.io/blog/palmistry-api-guide) | Hosted API accepts a palm image and hand side, returns structured observations and a `readingId`, and supports follow-up questions, paired palms, chart synthesis, PDF, and deletion. Its sandbox returns a fixed sample. The guide describes retake hints for rejected images and vendor retention of derived readings and request identifiers. | Pilot the one-hand reading and deletion calls behind a server adapter. Validate live quality separately from the sandbox. Confirm Vietnamese support and output quality, vendor subprocessors, retention, and the deletion contract before public launch. [API reference](https://vedika.io/developers/reference/palmistry) |
| [Palm-Astro-Application](https://github.com/lakshay102/Palm-Astro-Application) | Python/PyTorch segmentation prototype with U-Net, a training pipeline for labeled masks, geometric feature extraction and rule-based labels, and a Gradio demo for result overlays. The documented training mask covers life, head, and heart lines plus background. The repo documents synthetic data and evaluation targets. | Use the staged pipeline as a design reference and show uncertain or missing observations explicitly. Treat its metrics as prototype evidence and verify real-image performance before considering self-hosting. The project page provides an educational-use notice, so verify code, weights, and dataset rights independently before reuse. [Evaluation notes](https://github.com/lakshay102/Palm-Astro-Application/blob/master/evaluation.md) |
| [zodiaceco/zodiac](https://github.com/zodiaceco/zodiac) | Composable DAO and smart-account tooling for Safe. Modules initiate actions, modifiers constrain them, and guards check them. The repo combines contract tooling with TypeScript packaging. | Exclude it from horoscope implementation. Its domain is on-chain governance. |
| [zodiaceco organization](https://github.com/zodiaceco) | The GitHub organization groups Safe account SDKs, permission presets, role and delay modifiers, and related EVM projects. | Exclude it from dependency selection. The organization catalog confirms the projects serve on-chain accounts. |
| [GitHub `horoscopes` topic](https://github.com/topics/horoscopes) | A discovery index covering sign/date calculators, daily horoscope APIs and wrappers, and full platforms. [TwinFlame](https://github.com/TwinFlame-Development/horoscopeAPI) documents licensed hosted daily and weekly content. [Zodiac Timeline examples](https://github.com/zodiactimeline/free-horoscope-api-examples) demonstrate daily XML feed ingestion, server caching, and attribution. [Tarot-YiYing-Horoscope-Platform](https://github.com/tuankaka-dev/Tarot-YiYing-Horoscope-Platform) uses Next.js, Supabase, Prisma and PayOS for readings, accounts, history, credits, administration, and payment events. | Start with Lunara-owned Vietnamese daily content keyed by sign and date. Use the feed examples to design caching and attribution and the platform example to model history and entitlement boundaries. Evaluate a hosted feed only after verifying Vietnamese coverage and commercial display, caching, and localization rights. |

## 3. Current Lunara baseline

| Area | Observed in the checkout | Work needed |
| --- | --- | --- |
| App entry point | Android and iOS default to a Flutter shell that loads 28 bundled HTML screens in a local WebView. The browser preview shares the client assets. A flag selects the older native Flutter UI. [`main.dart`](../lib/main.dart), [WebView shell](../lib/modules/reference/lunara_reference_app.dart), [README](../README.md) | Ship features through the default WebView path. Keep native code responsible for OS integrations and the browser preview useful with fixtures. |
| Profile and history | The reference app starts with in-memory profile and feature state. The older Flutter profile state is also a demo baseline. [`app.js`](../assets/lunara_reference/app.js), [profile state](../lib/modules/lunara_data/lunara_user_cubit.dart) | Persist onboarding, preferences and reading history. Remove sample values from the first-run production path. Validate profile dates before using them. |
| Tarot | There are spread, question, selection, result and library screens. WebView selection tracks positions, with a preselected position on the three-card demo; the result relies on reference content. The older Flutter result uses a seed-derived index. [`flows.js`](../assets/lunara_reference/flows.js), [native picker](../lib/modules/tarot/pages/tarot_pick_cards_screen.dart) | Make picked positions map to real card IDs, render every selected card into its spread slot, and persist the resulting reading. |
| Astrology | The app derives a sun sign and has zodiac detail and compatibility screens. Some content and scores are static or formula-based. [Current flows](../assets/lunara_reference/flows.js), [invariant audit](invariants.md) | Validate date input, add real date-specific content, and present compatibility as a qualitative editorial feature if retained. |
| Palm, chat and premium | Palm reaches results on a timer without an image. Chat renders a delayed template and decrements local quota. Premium toggles a demo boolean. [`flows.js`](../assets/lunara_reference/flows.js), [README](../README.md) | Replace each demo action with a real operation and explicit loading, retry, and unavailable states. Use server authority for metered access. |
| Integration surfaces | Flutter dependencies already include WebView, Dio, Firebase, camera and store billing packages. The alternate path has an API base URL and client scaffold. [Dependencies](../pubspec.yaml), [API client](../lib/core/services/api_service/api_service.dart) | Verify ownership and deployment of any existing backend and Firebase project. The package list and client scaffold alone do not establish a working Lunara reading service. |

## 4. Target architecture

```text
Bundled WebView screens and shared presentation logic
  -> Lunara client interface
     -> Browser preview fixture implementation
     -> Typed Flutter bridge on Android and iOS
        -> On-device catalog, settings, and offline Tarot history
        -> Native camera, image picker, and store purchase flows
        -> Lunara HTTPS API with authenticated metered operations
           -> Profile and history, quota ledger, subscription entitlements
           -> Published horoscope content and cache
           -> Palm job queue and Vedika adapter
           -> Chat model adapter and conversation context
```

- **Client boundary.** Define a small set of named, schema-validated bridge operations with request IDs. Accept calls from bundled UI only, preserve the shell's navigation restrictions, render provider text as text, and send typed results back to the active screen. Keep tokens, raw palm photos, vendor keys and billing proofs out of JavaScript. Use existing Flutter networking and platform packages where they fit.
- **Backend choice.** Confirm ownership and suitability of the existing API before adding infrastructure. If Lunara has no owned service to extend, start with one deployable backend using Firebase Auth, HTTPS Functions and Firestore, with a queue or worker for slow palm requests. Keep dev, staging and production credentials separate. Use authenticated users for cloud history, paid features and quotas. Allow a guest to browse bundled content and complete offline Tarot.
- **Data ownership.** Give readings and sessions stable IDs, timestamps, locale and schema or content versions. Account-owned records carry `userId`; derive that ID from the verified session. Store provider palm IDs only server-side. Keep private text out of analytics and platform request logging. Decide and test how guests can migrate local history at sign-in without duplicates.
- **Failure and metering.** Give every metered intent an idempotency key. Persist request state, reserve quota atomically, and settle once on accepted success or release on terminal failure. Reconcile ambiguous timeouts against the saved request and provider retry rules before resubmitting. Deduplicate store events and maintain server-owned entitlements with active, expired and revoked states. Add per-user and global spending limits.

### Initial data and API contracts

These names describe proposed contracts. Confirm them against the existing backend in the first milestone.

| Contract | Minimum fields and behavior |
| --- | --- |
| Tarot catalog and readings | Card `id`, arcana, suit/rank, image provenance, localized meanings and keywords. Reading `id`, `spreadId`, ordered `{slotId, cardId, orientation}`, optional question, locale, creation time and content version. |
| `GET /v1/horoscopes/daily` | `sign`, `date`, `locale` → published copy, source/version and attribution when needed. Cache by all three request fields. Resolve `date` from the user's selected time zone on the client and validate it at the API. |
| `POST /v1/palm/readings` and `GET/DELETE /v1/palm/readings/{id}` | An authenticated image submission with hand, locale and consent version returns an ID and pending status. Poll for `queued`, `processing`, `succeeded`, `retake_required` or `failed`; deletion removes access immediately and tracks provider cleanup. Return normalized observations and interpretation on success. |
| `POST /v1/chat/messages` | `conversationId`, bounded message, optional authorized `readingId`, locale and idempotency key → reply, message ID, request status and remaining quota. Include only the relevant reading summary as model context. |
| Profile, history and entitlements | API operations to read and update profile preferences, list or delete saved readings, verify platform purchases and read entitlements. Use cursor pagination for history and idempotent writes for syncing local readings. |

## 5. Feature implementation and acceptance

### Tarot and history

1. Establish one canonical, licensed 78-card catalog and a Vietnamese editorial review. Check the 22 major and 56 minor cards, unique IDs, locale coverage, image references and attribution. Keep UI labels independent of card IDs.
2. Let the user choose a spread, optionally enter a question according to the spread rules, and start with an empty selection. Shuffle once per session, map each visible position to a card, and persist the finalized ordered selection. Use the existing visual flow and replace demo result content with card and slot data. Start with upright cards, and introduce reversed cards only when their meanings are ready.
3. Save and reopen the same result after a restart. For a daily draw, persist one result per local date under the user's current identity or guest profile. A repeated tap, back navigation, reopening a result or a delayed callback after reshuffle must not create an extra reading or silently redraw cards.

**Accept when** a seeded fixture proves the selected positions determine the displayed cards, all planned slots render in order, and the library and saved readings work with networking disabled. Reconcile the browser reference fixture with production empty-selection behavior so visual baselines remain meaningful.

### Astrology and daily content

1. Validate birth dates and define what happens when a user skips birth details. Let users select a sign manually. Reuse the existing date-to-sign rules as the baseline for Western sun signs and test boundaries. Defer rising signs and charts until birth time, place and time zone have a calculation path.
2. Store reviewed daily content for all 12 signs, keyed by sign, local calendar date and locale. Add a repeatable import or publishing command with validation, a coverage report for upcoming dates and a publish state. If an external provider is adopted, map the provider's date and language semantics and preserve required attribution.
3. Show the date on each reading. If today's content is unavailable, show the last cached reading with its original date and an unavailable state for today. If compatibility is enabled, use reviewed qualitative copy and test pair-order consistency.

**Accept when** every sign has reviewed copy for the release window, sign boundary and leap-date tests pass, and date rollover and offline fallback are verified in `Asia/Ho_Chi_Minh` and another time zone.

### Palm reading

1. Present a capture guide and consent before upload. Use the native camera or picker, let users review the image and confirm hand side, and handle permission denial or cancellation. Normalize orientation, strip metadata, and check size, type and basic image quality before submission. Reject unusable captures with retake guidance.
2. Send the image over HTTPS using an authenticated native client. Use short-lived private image staging only if the queue needs it, and delete the staged image after processing with a cleanup deadline for failures. The worker maps provider outcomes to Lunara status codes and records the vendor ID for deletion. The app resumes polling after reconnect or app relaunch. Follow Vedika's documented timeout and idempotency window when configuring the worker. [Vedika API reference](https://vedika.io/developers/reference/palmistry)
3. Show observed lines separately from interpretation and make missing findings explicit. Accept saved readings and contextual follow-up only from the owning account. Keep share content free of raw images and identifying details by default. Verify cleanup and user-facing disclosures against the provider's deletion and retention terms. [Vedika retention policy as described in its guide](https://vedika.io/blog/palmistry-api-guide#privacy-and-retention)

**Accept when** camera and gallery work on physical Android and iOS devices, a bad photo reaches the retake flow, retry does not double-charge, and user deletion is verified through the backend and provider. A consented test set should include both hands, varied lighting and skin tones, plus blurred, partial and non-palm inputs. Use sample fixtures for contract tests and real consented samples for quality evaluation. If Vietnamese quality or the privacy agreement is unresolved, keep palm disabled for the public build.

### Chat and premium

1. Connect the existing chat send path to the API. Use one model at baseline with limited context and server-side rate limits. Add explicit handling for quota exhausted, timeout, offline, refusal, and retry. Ground reading follow-ups in structured Tarot or palm results and validate ownership of context IDs. Use output checks for expected format, locale and consistency with referenced card IDs or observations.
2. Evaluate a Vietnamese prompt set covering general reflection, Tarot follow-ups, palm follow-ups, and requests outside the app's scope. Track accepted replies, latency, cost per accepted reply and duplicate charges. Consider a lightweight rule-based route only after a cheaper model or lower effort passes a representative evaluation. Approve the baseline before adding fallback models.
3. Integrate native store purchase and restore. Verify transaction proofs server-side, handle pending and cancelled purchases, and reconcile renewal, expiration and refund notifications. Reflect the server entitlement in the existing Premium screen. Review policy and permitted purchase paths for the target storefronts before release. [Apple App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/#in-app-purchase), [Google Play Payments policy](https://support.google.com/googleplay/android-developer/answer/9858738)

**Accept when** concurrent sends cannot overspend quota, repeated requests produce one settled charge, and API failures have a recoverable UI state. For paid release, prove purchase, restore, renewal, expiry, refund and duplicate notification behavior in store test environments. The published quota promise and actual backend behavior must agree.

## 6. Delivery order and work packages

| Order | Deliverable | Depends on | Exit gate |
| --- | --- | --- | --- |
| 0 | Capture current default-path behavior, verify backend ownership, and decide content rights, locales and account policy | Repository and project access | Android and iOS staging targets identified, sources and licenses tracked, known demo flows recorded. |
| 1 | Client foundation and one real local Tarot vertical slice | 0 | Onboarding persists. A Vietnamese one-card draw resolves a real card ID and reopens after restart. Browser fixtures still run. |
| 2 | Core beta with full catalog, three-card spread, history and daily horoscope | 1; editorial work can start during 0 | Licensed content and core acceptance tests pass. Rollout can proceed without palm, chat or purchases. |
| 3 | Palm sandbox spike, then limited live pilot | 0 for spike; backend boundary and identity from 1 for integration | Verify the exact response, supported locale, billing and deletion contract. Approve quality and cost using a live pilot before exposing it publicly. |
| 4 | Contextual chat, quotas and in-app controls for saved data | 1 and authenticated history; 3 for palm follow-ups | Evaluate model responses, metering, retries and user deletion. Turn on Tarot follow-ups independently when ready. |
| 5 | Native purchases and full release preparation | 4 and approval of paid offer | Store test purchases and restore pass, privacy disclosures are accurate, and operational rollback is rehearsed. |

## 7. Verification and operations

- **Regression baseline.** Run `python tool/check_invariants.py` and `node tool/check_router_invariants.cjs`. Compare Python counterexamples with [the documented baseline](invariants.md). Run `node --test test/reference_ui.test.cjs` with the Chromium setup in the [README](../README.md). When the source HTML changes, regenerate screen assets and confirm expected visual differences. Run `flutter analyze` for Dart changes.
- **Targeted tests.** Add catalog and date validation tests, deterministic Tarot draw tests, provider adapter fixtures, account isolation tests, concurrent quota tests, and purchase-event replay tests. Run device tests for permission flows, process restart, airplane mode, slow networks, and native back navigation. Keep regression checks tied to the shipped WebView path.
- **Release operations.** Stage database and app migrations before enabling features. Verify older app versions can still read compatible responses. Enable palm, chat and billing separately, monitor failure and timeout rates, latency, repeat requests, and spend per completed operation, and disable a failing feature without disabling core offline reading. Keep saved data readable when new metered requests are paused.
- **Cost and privacy.** Set pilot budgets and release thresholds before live traffic. Vedika's guide lists $0.05 per initial reading, or $50 for 1,000 billable readings at that rate, before follow-ups and Lunara infrastructure. Recheck contract pricing before launch. Track rejected images and billed attempts separately. Before external beta, verify dashboard and request logs contain no raw photos, tokens, birth details or private questions, and test the account and reading deletion paths. [Vedika pricing in the guide](https://vedika.io/blog/palmistry-api-guide)

## 8. Decisions to make before external beta

| Decision | Working assumption | Evidence needed |
| --- | --- | --- |
| Backend ownership | Extend an owned service if suitable. Otherwise use the Firebase-based proposal. | Verify access, staging separation, migrations, secret ownership and deletion support. |
| Content ownership and language | Vietnamese first, with an original or licensed deck and editorial horoscope content. | Asset provenance inventory, editorial reviewer and publish schedule. Adopt English or a feed when content rights and review capacity are clear. |
| Palm data and vendor | Vedika is the first candidate and palm is feature-flagged. | Vendor terms, supported language probe, real-image quality review, deletion evidence and budget approval. |
| Account, quota and premium | Guest access for offline content. Authenticated accounts for cloud history and metered operations. | Approve guest migration behavior, retention periods, quota policy, launch markets, pricing and paid offering. |

**First implementation PR** — Replace the default WebView's daily Tarot demo with one real, persistable card draw. Add stable card IDs and one versioned catalog source, resolve the result from the selected card, and use a seeded test fixture to verify that reopening shows the same result after app restart. This slice tests the production entry point, content model and persistence before vendor access or store configuration becomes a dependency.

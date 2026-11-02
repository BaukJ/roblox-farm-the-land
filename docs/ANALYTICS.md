# Checking player engagement and purchases

Start in [Creator Dashboard](https://create.roblox.com/dashboard/creations), select Mining Valley, then use Analytics for Engagement/Retention and Monetization for Overview, Developer Products and Passes. Roblox collects session/return metrics and Robux sales without a custom reporting website. Some full KPI dashboards have traffic eligibility requirements, so a new experience with only a few visits may not yet show all reports.

Roblox can show where players stop progressing when the game sends funnel events. It cannot infer a person's subjective reason for leaving. A short visit could reflect confusion, loading/performance, distraction or lack of interest; one departure does not establish which. Check error/performance reports alongside engagement.

Implemented tutorial tracking:

Open Mining Valley → Analytics → Funnel and select the onboarding funnel once Roblox receives live events. Its four steps are **Profile ready → First pickaxe purchased → First ore mined → First ore sold**. Compare how many new players reach each step to see where tutorial participation falls away. The first step starts after a successful profile load; it does not measure failed loads or time before the game is ready. A missing later milestone is not a stated leave reason, and players can return to finish it later.

OnboardingAnalytics observes the existing server-owned successful purchase/mining/sale counters. No client analytics remote is exposed. It records ordered milestones only, so a sale before a qualifying purchase/mining sequence does not fabricate skipped completions. OnboardingAnalyticsStep is an additive saved cohort/milestone field: genuinely new profiles start at0; existing profiles without the field are excluded from the ordered funnel rather than inventing past events. Tracked newcomers continue across rejoins. Saved real milestones replay on rejoin for recovery; Roblox deduplicates its one-time funnel. Admin accounts, Studio emission and activity following an admin gameplay reset are excluded; reset retains the saved analytics milestone. Analytics calls run separately with protected retries and cannot reject a purchase or mining action.

Automatic tracking for every contextual tutorial:

Open Analytics → Custom and select **TutorialMessage**. Filter/break down **CustomField01** by tutorial name (for example Deposit, Bread, Energy, Warehouse or any future feature), **CustomField02** by Unlocked/Acknowledged, and **CustomField03** by Tracked newcomer/Existing player. Unlocked means the server made the message eligible; Acknowledged means the server accepted its dismissal. Neither is labelled as proof that a person read it.

The first warehouse automatic dropoff is **Deposit / Unlocked**, emitted when WarehouseDelivery actually deposits a positive amount and sets DepositTipTriggered. Deposit / Acknowledged records the associated message dismissal. These contextual events also work for existing players discovering features for the first time; their old saved tutorial history is not replayed as new activity.

Future messages using the established server attribute convention **FeatureTipTriggered / FeatureTipSeen** are tracked automatically, without adding an analytics registration. They must still use the normal validated tutorial acknowledgement and persistence paths. TutorialStep/TutorialSeenStep changes are tracked as MainStepN unlock/acknowledgement events too. Feature tips remain independent custom events because they can happen in any order; adding them as successive funnel steps would cause Roblox to count skipped earlier tips as complete. Duplicate flags in one session, resets and client-only attribute changes cannot create extra server events. Contextual custom events are best-effort protected sends, not an exactly-once delivery ledger; unlike the core funnel, saved historical flags are not replayed.

Events require the updated game to be published and players to join an updated server. Saving a Studio draft does not activate them. Studio and isolated tests verify event selection/order and failure handling, not live dashboard ingestion. New instrumentation cannot reconstruct unrecorded actions from the visitor who already left. The cosmetic residents are not Players and do not generate visits, progression or purchase events.

Future optional additions:

1. Economy events for actual coin sources/spending, with item identifiers. Roblox's Robux sales reports do not automatically record coin purchases of pickaxes, bread or upgrades. These are not included in tutorial tracking.
2. A short optional feedback mechanism if useful later. Exit/disconnection data and last completed milestones describe circumstances, not a player's opinion.

Use Roblox AnalyticsService and its built-in dashboards; no external analytics service or custom dashboard is required.

Official references:

- [Analytics dashboard and eligibility](https://create.roblox.com/docs/production/analytics/analytics-dashboard)
- [Monetization and product sales](https://create.roblox.com/docs/production/analytics/monetization)
- [Funnel events](https://create.roblox.com/docs/production/analytics/funnel-events)
- [Economy events](https://create.roblox.com/docs/production/analytics/economy-events)

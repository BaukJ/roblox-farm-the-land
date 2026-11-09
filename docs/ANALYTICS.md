# Checking player engagement and purchases

Start in [Creator Dashboard](https://create.roblox.com/dashboard/creations), select Mining Valley, then use Analytics for Engagement/Retention and Monetization for Overview, Developer Products and Passes. Roblox collects session/return metrics and Robux sales without a custom reporting website. Some full KPI dashboards have traffic eligibility requirements, so a new experience with only a few visits may not yet show all reports.

Roblox can show where players stop progressing when the game sends funnel events. It cannot infer a person's subjective reason for leaving. A short visit could reflect confusion, loading/performance, distraction or lack of interest; one departure does not establish which. Check error/performance reports alongside engagement.

Implemented tutorial tracking:

Open Mining Valley → Analytics → Funnel and select the onboarding funnel once Roblox receives live events. The first four steps are **Profile ready → First pickaxe purchased → First ore mined → First ore sold**. The first step starts after a successful profile load.

Steps 5–14 follow the starter checklist: mine 10 Clay, sell 10 Clay, buy Continuous Mining, mine 25 Clay, buy Run, sit on a bench, sell 25 Clay, mine and sell 50 Clay, buy the Copper pickaxe, then mine and sell 50 Copper to complete the tutorial. Each paired objective reports completion once both totals reach 50, in either order. Because the original funnel step numbers are preserved, the 10 Clay mining milestone appears after the first sale even when the player mined 10 Clay first.

OnboardingAnalytics observes server-owned purchase, mining and sale counters for steps 1–4 and the saved starter checklist for steps 5–14. Profiles without the saved onboarding marker are outside the ordered funnel. Tracked players can continue across rejoins, and their saved milestones are sent on rejoin for recovery. Roblox deduplicates its one-time funnel. Admin accounts, Studio emission and activity following an admin gameplay reset are excluded. Analytics calls run separately with protected retries.

Automatic tracking for every contextual tutorial:

Open Analytics → Custom and select **TutorialMessage**. Filter/break down **CustomField01** by tutorial name (for example Deposit, Bread, Energy, Warehouse or any future feature), **CustomField02** by Unlocked/Acknowledged, and **CustomField03** by Tracked newcomer/Existing player. Unlocked means the server made the message eligible; Acknowledged means the server accepted its dismissal. Neither is labelled as proof that a person read it.

The first warehouse automatic dropoff is **Deposit / Unlocked**, emitted when WarehouseDelivery actually deposits a positive amount and sets DepositTipTriggered. Deposit / Acknowledged records the associated message dismissal. These contextual events also work for existing players discovering features for the first time; their old saved tutorial history is not replayed as new activity.

Future messages using the established server attribute convention **FeatureTipTriggered / FeatureTipSeen** are tracked automatically, without adding an analytics registration. They must still use the normal validated tutorial acknowledgement and persistence paths. TutorialStep/TutorialSeenStep changes are tracked as MainStepN unlock/acknowledgement events too. Feature tips remain independent custom events because they can happen in any order; adding them as successive funnel steps would cause Roblox to count skipped earlier tips as complete. Duplicate flags in one session, resets and client-only attribute changes cannot create extra server events. Contextual custom events are best-effort protected sends, not an exactly-once delivery ledger; unlike the core funnel, saved historical flags are not replayed.

Events require the updated game to be published and players to join an updated server. For conversion comparisons, use cohorts that entered after publication. Players who never rejoin from older cohorts only have their previously reported steps. A returning tracked player can report saved checklist milestones, without recovering their original completion dates. The cosmetic residents do not generate visits, progression or purchase events.

Future optional additions:

1. Economy events for actual coin sources/spending, with item identifiers. Roblox's Robux sales reports do not automatically record coin purchases of pickaxes, bread or upgrades. These are not included in tutorial tracking.
2. A short optional feedback mechanism if useful later. Exit/disconnection data and last completed milestones describe circumstances, not a player's opinion.

Use Roblox AnalyticsService and its built-in dashboards; no external analytics service or custom dashboard is required.

Official references:

- [Analytics dashboard and eligibility](https://create.roblox.com/docs/production/analytics/analytics-dashboard)
- [Monetization and product sales](https://create.roblox.com/docs/production/analytics/monetization)
- [Funnel events](https://create.roblox.com/docs/production/analytics/funnel-events)
- [Economy events](https://create.roblox.com/docs/production/analytics/economy-events)

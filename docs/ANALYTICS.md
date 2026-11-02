# Checking player engagement and purchases

Start in [Creator Dashboard](https://create.roblox.com/dashboard/creations), select Mining Valley, then use Analytics for Engagement/Retention and Monetization for Overview, Developer Products and Passes. Roblox collects session/return metrics and Robux sales without a custom reporting website. Some full KPI dashboards have traffic eligibility requirements, so a new experience with only a few visits may not yet show all reports.

Roblox can show where players stop progressing when the game sends funnel events. It cannot infer a person's subjective reason for leaving. A short visit could reflect confusion, loading/performance, distraction or lack of interest; one departure does not establish which. Check error/performance reports alongside engagement.

Recommended next instrumentation, not implemented by the resident change:

1. A server-validated onboarding funnel: profile loaded → first pickaxe purchased → first ore successfully mined → first ore sale. Log a step only after the real action succeeds. Avoid pretending returning profiles completed actions during this session; one-time funnel design must account for existing saves.
2. Economy events for actual coin sources/spending, with item identifiers. Roblox's Robux sales reports do not automatically record our coin purchases of pickaxes, bread or upgrades.
3. If useful later, a short optional feedback mechanism. Exit/disconnection data and last completed milestone describe circumstances, not a player's opinion.

Use Roblox AnalyticsService and its built-in dashboards for these events; no external analytics service or custom dashboard is required. Funnel/economy events are sent by the server in published games; Studio cannot prove dashboard ingestion. New instrumentation cannot reconstruct unrecorded actions from the visitor who already left. The cosmetic residents are not Players and do not generate visits, progression or purchase events.

Official references:

- [Analytics dashboard and eligibility](https://create.roblox.com/docs/production/analytics/analytics-dashboard)
- [Monetization and product sales](https://create.roblox.com/docs/production/analytics/monetization)
- [Funnel events](https://create.roblox.com/docs/production/analytics/funnel-events)
- [Economy events](https://create.roblox.com/docs/production/analytics/economy-events)

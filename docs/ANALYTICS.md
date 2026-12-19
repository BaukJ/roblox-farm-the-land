# Checking player engagement and purchases

## Farm the Land progression analytics

**FarmTutorialV5** follows new players from profile readiness through opening Buy, buying Wheat and reaching their field. It measures the planting and harvest rounds, all three coin collections, and the first Wheat sale. The last planting step is replanting three Wheat. The final step is collecting the coins after selling the leftover Wheat. Entering the field counts after buying Wheat. A validated purchase or planting also proves the corresponding location was reached if its separate event was missed.

**FarmFirstBarley** and **FarmFirstExpansion** each start at the final coin collection. One ends at the first successful Barley planting, the other at the first successful plot purchase. These can happen in either order. The profile keeps each reached milestone and last submitted step so work can continue after a rejoin. Existing players who started under the previous funnel keep their historical data under **FarmTutorialShort** or **FarmTutorialV4**. All three new funnels use the same new-player cohort.

The **FarmGrainProgress**, **FarmGrainProgressLate**, **FarmBushProgress**, **FarmBushProgressLate**, **FarmTreeProgress**, **FarmTreeProgressLate**, and **FarmCandyProgress** journeys record each crop the player harvests for the first time after this instrumentation is published. The grain, bush and tree lists are split into early and late journeys because Roblox allows at most ten stages per journey. Existing profiles are recorded on their next harvest of each crop, marked **Already reached**; newly reached crops are marked **New**. Use Analytics → Journeys → Users to see crop milestones and churn by node. A crop journey records actual harvests; it does not infer that a player harvested earlier crops when they move directly to a later crop.

The **FarmRebirthProgression** journey has milestones at rebirths 1, 2, 3, 5, 10, 25, 50, 100 and 200. A **FarmRebirthProgress** custom event records the exact rebirth count after each successful rebirth. Existing profiles enter the journey at their highest configured milestone. Earnings milestones start at the first crop sale and continue at lifetime earned-coin values of 10, 100, 1,000 and each next power of ten through 1e33. The journeys are **FarmEarningsProgression** (first sale through 1e9), **FarmEarningsProgressionLate2** (1e10–1e18), **FarmEarningsProgressionLate3** (1e19–1e27) and **FarmEarningsProgressionLate4** (1e28–1e33), split to fit Roblox's ten-stage limit. Existing lifetime earnings are included as a baseline on the first updated join. These totals include player and farmer crop sales.

Successful Rebirth Shop purchases emit **Economy → Sink** events in the **RebirthTokens** currency, with the upgrade SKU, category, item and rank. Rebirth awards emit matching **Source** events. Review these in Analytics → Economy and break down by category, upgrade and rank.

### Farm energy and session exits

In Analytics → Custom, open **FarmEnergyMilestone**. CustomField01 names the milestone, CustomField02 shows its context, and CustomField03 splits first visits from returning profiles. Each milestone counts once per visit. The events cover the first observed dip below 20%, empty energy, 90 continuous seconds below 20%, a valid Plant, Harvest or Water blocked by energy, the 10% bench guide trigger, successful boost use, and the first recovery followed by a successful farm action. The recovery event value is seconds from low energy or the block to farming again. Its context describes the observed recovery route when energy crossed 20%. The guide trigger shows that the server offered the guide.

**FarmEnergyExit** counts one departure per observed farm session. CustomField01 shows a block in the prior 60 seconds with no farm action since, prolonged low energy, low energy, or energy at 20% or higher, in that order. CustomField02 shows bench rest, recent farming, or no recent farm action. CustomField03 uses the same visit cohorts. The value measures seconds in the final continuous spell below 20%, or zero if it had already ended. Compare counts within the same cohort and platform, using all exit categories as the denominator. These are best-effort departure events and describe the end of a session. Use Roblox Retention or a controlled experiment to measure changes in how often players return.

AnalyticsService sends from published game servers only. Studio play sessions do not produce dashboard events. Use updated live servers and fresh cohorts for evaluation. Journeys and custom events are server-authoritative and do not change gameplay or rewards.

Start in [Creator Dashboard](https://create.roblox.com/dashboard/creations), select **Farm the Land** for the tracking above or Mining Valley for the inherited mining analytics below. Use Analytics for Engagement/Retention and Monetization for Overview, Developer Products and Passes. Roblox collects session/return metrics and Robux sales without a custom reporting website. Some full KPI dashboards have traffic eligibility requirements, so a new experience with only a few visits may not yet show all reports.

Roblox can show where players stop progressing when the game sends funnel events. It cannot infer a person's subjective reason for leaving. A short visit could reflect confusion, loading/performance, distraction or lack of interest; one departure does not establish which. Check error/performance reports alongside engagement.

Mining Valley tutorial tracking (inherited):

Open Mining Valley → Analytics → Funnel and select the onboarding funnel once Roblox receives live events. The first four steps are **Profile ready → First pickaxe purchased → First ore mined → First ore sold**. The first step starts after a successful profile load.

Steps 5–14 follow the starter checklist: mine 6 Clay, sell 6 Clay, buy Continuous Mining, mine 25 Clay, buy Run, sit on a bench, sell 25 Clay, mine and sell 40 Clay, buy the Copper pickaxe, then mine and sell 40 Copper to complete the tutorial. Each paired objective reports completion once both totals reach 40, in either order. Because the original funnel step numbers are preserved, the 6 Clay mining milestone appears after the first sale even when the player mined 6 Clay first.

OnboardingAnalytics observes server-owned purchase, mining and sale counters for steps 1–4 and the saved starter checklist for steps 5–14. Profiles without the saved onboarding marker are outside the ordered funnel. Tracked players can continue across rejoins, and their saved milestones are sent on rejoin for recovery. Roblox deduplicates its one-time funnel. Admin accounts, Studio emission and activity following an admin gameplay reset are excluded. Analytics calls run separately with protected retries.

Automatic tracking for every contextual tutorial:

Open Analytics → Custom and select **TutorialMessage**. Filter/break down **CustomField01** by tutorial name (for example Deposit, Bread, Energy, Warehouse or any future feature), **CustomField02** by Unlocked/Acknowledged, and **CustomField03** by Tracked newcomer/Existing player. Unlocked means the server made the message eligible; Acknowledged means the server accepted its dismissal. Neither is labelled as proof that a person read it.

The first warehouse automatic dropoff is **Deposit / Unlocked**, emitted when WarehouseDelivery actually deposits a positive amount and sets DepositTipTriggered. Deposit / Acknowledged records the associated message dismissal. These contextual events also work for existing players discovering features for the first time; their old saved tutorial history is not replayed as new activity.

Future messages using the established server attribute convention **FeatureTipTriggered / FeatureTipSeen** are tracked automatically, without adding an analytics registration. They must still use the normal validated tutorial acknowledgement and persistence paths. TutorialStep/TutorialSeenStep changes are tracked as MainStepN unlock/acknowledgement events too. Feature tips remain independent custom events because they can happen in any order; adding them as successive funnel steps would cause Roblox to count skipped earlier tips as complete. Duplicate flags in one session, resets and client-only attribute changes cannot create extra server events. Contextual custom events are best-effort protected sends, not an exactly-once delivery ledger; unlike the core funnel, saved historical flags are not replayed.

Events require the updated game to be published and players to join an updated server. For conversion comparisons, use cohorts that entered after publication. Players who never rejoin from older cohorts only have their previously reported steps. A returning tracked player can report saved checklist milestones, without recovering their original completion dates. The cosmetic residents do not generate visits, progression or purchase events.

## Level progression and cumulative playtime

The server records `TotalPlayTime` in seconds in the existing locked profile. It adds elapsed server time after a successful load to the total read at load. `ProfileStore.GetTotalPlayTime(player)` includes time since the last save. Autosaves, reward saves, departure and shutdown share the same calculation. Departure and shutdown stop the clock before waiting for the final write. Old profiles without the field start at zero. Time before deployment and time offline are excluded.

**LevelProgression** is a one-time funnel with steps **Level 1** through **Level 20**. New profiles start at step 1. On first tracked join, an existing profile reports its loaded level, capped at 20, as its baseline. Roblox counts the earlier steps as complete. Break down the funnel by CustomField01 and select **New player** to measure conversion from the start of the game separately from **Existing player** baselines. The same one-time funnel continues across visits with a nil session ID.

**PlayerLevelUp** records confirmed earned levels, including levels above 20. Its numeric value is the cumulative playtime in seconds when the award confirmed the level. CustomField01 is the level label, such as `Level_5`. When an award crosses several thresholds, each level gets an event with the same playtime. Profile loading and direct debug XP grants do not emit level-up events. The saved `LevelAnalyticsReached` marker prevents replay on normal rejoins and after a gameplay reset.

After publishing, join a fresh live server with a new test account, reach Level 2, rejoin, and reach Level 3. In Creator Dashboard, select Mining Valley and use **Analytics → Funnel → View Events** to verify the three `LevelProgression` steps. Use **Analytics → Custom → View Events** to verify two `PlayerLevelUp` rows with `Level_2` and `Level_3` and increasing cumulative values. Filter by the test user and refresh the event list. In the Custom Explore chart, select **Average value** and break down by **CustomField01**. Roblox says charts typically take 24 hours to appear. [Event validation](https://create.roblox.com/docs/production/analytics/event-types#validate-your-event-tracking) · [Custom event aggregations](https://create.roblox.com/docs/production/analytics/custom-events#event-aggregations)

Use a rollout that retires older servers, whose profile snapshots do not include the new fields. Analytics emission is disabled in Studio. Delivery is best effort and independent of saves. Roblox deduplicates funnel steps. A crash before a successful save can roll back both XP and the local analytics marker, so a custom event can repeat if the player earns the same level again after rollback. Analytics failures can also leave gaps. For time-to-level comparisons from a true zero baseline, use players who started after deployment, since existing players' earlier playtime is unavailable.

## Future optional additions

1. Economy events for actual coin sources/spending, with item identifiers. Roblox's Robux sales reports do not automatically record coin purchases of pickaxes, bread or upgrades. These are not included in tutorial tracking.
2. A short optional feedback mechanism if useful later. Exit/disconnection data and last completed milestones describe circumstances, not a player's opinion.

Use Roblox AnalyticsService and its built-in dashboards; no external analytics service or custom dashboard is required.

Official references:

- [Analytics dashboard and eligibility](https://create.roblox.com/docs/production/analytics/analytics-dashboard)
- [Monetization and product sales](https://create.roblox.com/docs/production/analytics/monetization)
- [Funnel events](https://create.roblox.com/docs/production/analytics/funnel-events)
- [Economy events](https://create.roblox.com/docs/production/analytics/economy-events)

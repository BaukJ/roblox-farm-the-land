# Server load test

Test date: 28 October 2026. Results and interpretation below are for this local Studio machine, not a measured Roblox cloud-server capacity. CPU: AMD Ryzen 7 7840HS, 8 cores / 16 logical processors. Ten relevant loaded modules passed exact source equality checks against disk (normalizing CRLF).

## Initial scaling results

| Synthetic profiles | Placed miners | Service batch p95 | Miners alone p95 | Heartbeat gap p95 | Largest save-encode burst |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 0 | 0 | 0.01 ms | 0.00 ms | 18.14 ms | — |
| 10 | 430 | 5.94 ms | 5.23 ms | 18.06 ms | 1.47 ms |
| 25 | 1,075 | 13.28 ms | 11.94 ms | 18.09 ms | 3.74 ms |
| 50 | 2,150 | 25.29 ms | 22.40 ms | 27.03 ms | 7.83 ms |
| 75 | 3,225 | 41.09 ms | 34.42 ms | 41.12 ms | 13.36 ms |
| 100 | 4,300 | 48.99 ms | 41.22 ms | 53.23 ms | 21.01 ms |
| 150 | 6,450 | 75.41 ms | 63.55 ms | 78.51 ms | 27.64 ms |
| 200 | 8,600 | 97.17 ms | 82.98 ms | 104.50 ms | 33.25 ms |

Interpretation: 50 profiles exceed a 16.67 ms frame budget in the service batch alone. This does not mean every frame takes 25 ms, or that average server FPS is 40: the expensive batch occurs about five times per second. Average FPS conceals these regular stalls. Even 25 profiles leave little frame headroom for costs absent from this test. **20–25 players is a cautious initial planning range, conditional on real multiplayer testing; 50 is an optimization target, not verified capacity.** No universal maximum or cloud-equivalent user count can be derived from this machine.

The dominant measured cost is `MinersService.Tick`. `Start` synchronizes all profiles in the same Heartbeat callback. It repeatedly resolves each spot, parses builds, checks character range and reads/writes attributes for all records, including idle repair bays. First optimization candidates are distributing player updates across frames while preserving each player's elapsed live time, caching spot/build data with invalidation, and avoiding unnecessary range/attribute work. Separately, the actual ProfileStore autosave launches every session together at 60 seconds; stagger capture/save starts to avoid an additional synchronized spike. These are recommendations; production source and game balance were not changed in this task.

The 60-second repeat at 50 profiles measured **27.09 ms service p95**, 19.86 ms mean, 35.21 ms maximum; miners alone reached 24.06 ms p95. Heartbeat averaged 16.86 ms (about 59.3 steps/sec) but p99 was 33.04 ms, illustrating why the average hides stalls. The 50-profile production storm reached **30.64 ms service p95** and 34.11 ms maximum. These results independently reproduce the 50-profile frame-budget issue.

Completion was successful: 25,710 accepted mining hits, 10,010 sales, 2,002 repair calls and 1,920 profile capture/JSON encodes; all fixtures removed. The complete raw measurements are in [LoadResults-2026-10-28.json](../tests/LoadResults-2026-10-28.json). `tests/RunCore.ps1`, test-script Luau compilation and diff checks passed. No gameplay source was modified; rebuilding the production place was unnecessary.

Memory did not stabilize: total Studio-reported usage rose from about 2,380 MB at baseline to 3,557 MB by the end; the final 60-second phase alone rose about 235 MB. Synthetic fixture churn, transient tables, Studio retention and engine allocations are included. This is **not** sufficient evidence of a production leak, but also does not pass a memory-soak acceptance criterion. A longer isolated test with allocation categories/garbage-collection observation is still needed; memory-based capacity is unverified.

## Reproduce

1. Open the current game in the existing Studio window. Verify relevant loaded module sources match `src/` before testing.
2. Select **Run** in the testing dropdown and press Play (F8 when focus permits). This starts the server simulation without a player.
3. Paste the entire contents of `tests/StudioLoad.lua` into the **server Command Bar** and click its Run button.
4. Wait for `LOAD_DONE` with `ok:true` and `fixturesRemoved:true`. Capture the `LOAD_BEGIN`, `LOAD_RESULT` and `LOAD_DONE` JSON lines. Results also remain in `_G.MiningLoadResults` until stopping.
5. Stop the simulation. Do not save/publish test fixtures. The script is not included in the production build.

The test refuses to run outside Studio simulation, with connected players, or while another fixture root exists. Fixtures contain no real Player objects, never join Players, and cannot enter ProfileStore's live sessions. They are destroyed on completion/error. No DataStore calls, Marketplace requests, live profile mutations, or configuration changes are made by the test.

## Workload and limits

- Enumerates actual loaded pads: 43 placements per profile, including 41 producing pads (40 ore pads and Mud) and two idle repair bays. At 50 profiles this is 2,150 placements, 2,050 producing.
- Uses H22/E10/B10/F1 on every pad. H22 is deliberately beyond current purchase level gates so even the strongest deposits produce. This is a conservative hypothetical, not a grant or change to game progression.
- Actual `MinersService.Tick` at 5 Hz, two `SprintService.Step` calls per tick (10 Hz), and maximum-speed-rank level-100 profiles.
- Alternating player groups attempt real `MiningService.Mine` calls, followed by actual energy spending and tool wear on accepted hits. About 2.3-2.5 accepted hits per profile per second; this bypasses MiningController scheduling/remotes and does not test the full 4.29 hits/sec theoretical maximum.
- Every fifth tick, every profile sells five Clay and deposits/withdraws ore; one fifth of profiles also repairs a damaged miner. These are service calls, not complete character travel/shop UI journeys. Fixtures are repositioned to pass authoritative range checks.
- Every 25th tick, all profiles synchronously execute real `ProfileCodec.Capture` plus JSON encoding. This intentionally stresses synchronized CPU capture much more often than the real 60-second autosave. It does **not** exercise DataStore I/O, throttling, locks, retries, or join/leave saves. Position sampling is absent because synthetic profiles are not registered with PlayerPosition.
- Baskets are emptied and drill wear/energy restored on fixtures before each batch, outside timed service work, so the test does not become idle. Heartbeat measurements include fixture maintenance, encoding bursts and other Studio work; service measurements exclude them.
- The `storm` phase forces every production pad to complete a cycle on every tick, exceeding normal fastest-engine throughput.
- Synthetic characters consist of anchored invisible roots and Humanoids. No moving avatar physics, actual clients, replication recipients, client visuals/audio/UI, RemoteEvent delivery, or PlayerAdded bindings are simulated. In particular, inventory/tool listeners normally installed by setup are absent. Total memory is Studio process/engine memory, not a cloud-server allocation or per-player memory estimate.
- Samples: 8-second zero-profile baseline; 12 seconds each at 10/25/50/75/100/150/200 profiles; 20-second 50-profile production storm; 60-second 50-profile repeat. This is a short scaling test, not an hours-long leak test.

`service` measures one synchronized miners-plus-actions batch, not a whole server frame. `miners`, `actions`, `saveBurst` and `heartbeat` are separate distributions. Values are milliseconds; p95 means 95% of samples took no longer. Save bursts can overlap an expensive service frame and must not be interpreted as free time.

## Release validation

The local CPU threshold is a warning about synchronized work, not a universal player maximum. Roblox cloud hardware and real multiplayer costs can change the result substantially. A 60 Hz server has roughly 16.67 ms per frame, including all engine and game work, so keep comfortable spare capacity.

Before declaring 50-player support, use an unpublished/private test version and real connected clients at 10, 25, then 50, with full placements. Measure server MicroProfiler/heartbeat, network send/receive, ping, memory and action latency. Exercise maximum-speed mining, crowded movement, pickups/death chests, join/leave bursts and actual test-store autosaves/rejoins. Studio's built-in multi-client mode supports up to eight clients, so it cannot by itself validate 50 real connections.

Sources: [Roblox performance diagnosis](https://create.roblox.com/docs/performance-optimization/identify), [Studio testing modes](https://create.roblox.com/docs/studio/testing-modes).

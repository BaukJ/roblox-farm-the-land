# Native leaderboards

Register these ordered stores in Creator Hub. Only one native leaderboard can be active at a time.

| Field | Total coins | Rebirths |
|---|---|---|
| Name | Total Coins Earned | Rebirths |
| Ordered data store | `FarmTheLand_TotalCoinsEarned_v1` | `FarmTheLand_Rebirths_v1` |
| Key template | Leave blank | Leave blank |
| Scope | Leave blank (global) | Leave blank (global) |
| Unit | Coins | Rebirths |

The server writes each player's user ID as the key after a successful profile save. Existing players populate the new store on their next successful live save. Studio does not write to live leaderboard stores.

Total coins uses the saved lifetime earnings metric, which counts player and farmer crop sales across rebirths. The native score is rounded down to whole coins and capped at the largest representable Luau number below the signed 64-bit limit. Scores above that limit tie in the native leaderboard. The in-game board keeps its separate compressed index to rank the full range of lifetime earnings, and reads the full amount from the player profile for display.

Enable the desired leaderboard in Creator Hub after publishing the updated game and saving a live player profile. Verify the native display in a fresh live server.

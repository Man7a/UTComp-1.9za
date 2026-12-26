# UTComp 1.9za

Custom UT2004 build for Manta. Package: `UTCompv19za`.

## Victory showcase

Choose **Victory Showcase** in UTComp Settings or set `VictoryShowcaseMode` under `[UTCompv19za.MutUTComp]` in `UTComp19za.ini` on the server.

- `0` keeps the original ending.
- `1` (default) shows winners in standard free-for-all Deathmatch, classic 1v1, Golden Frag and Aim Arena.
- `2` enables the showcase in all modes. Larger teams feature two winners and rotating roster pages.

A winner can use existing `Taunt` or `RandomTaunt` binds to interrupt the automatic celebration or restart a gesture. Both featured teammates can do this independently. Spectators see the gestures too. Very rapid inputs can merge into the latest gesture on remote clients. The scoreboard and match lobby remain available. The server controls the time until the next map as usual.

## December 26, 2026 victory chat

- **Chat on the victory screen.** Use your normal chat key to type while the winner is shown. You can see what you type, and messages appear in the lower left corner for players and spectators. The scoreboard and match lobby key hints are now on the right.

## December 24, 2026 duel and voting update

- **Forfeits always count.** In Golden Frag and 1v1, **F5 → Match lobby → Forfeit and spectate** gives the opponent the win, even when the score is tied. The next player in the queue plays the next duel. Disconnecting during a live duel counts as a forfeit too.
- **No more empty duels.** If one player is left in a live duel while someone is waiting, the duel ends so the next one can start.
- **Spectators can still vote.** During a live duel only the two players can vote for a restart. A map or mode vote takes effect immediately if both players agree. Otherwise it waits until the duel ends. An admin can still pass a vote immediately.
- **Winner sits out.** Anyone can call this vote from **F5 → Match lobby → Queue / substitutions**. If it passes, the winner goes to the back of the queue after the current duel.

## December 20, 2026 spectator fix

- **F5 while spectating.** Open the match lobby, check the queue and navigate voting after joining as a spectator or stepping out of a match.
- **Spectator voting.** Human spectators can propose and vote in every mode. When people are playing, idle spectators do not count toward the majority. When everyone is watching, all eligible spectators count.
- **Duel warmup.** Spectate hands the slot to the next challenger. If nobody is waiting, you stay out until you choose to join. A full duel shows **Join playing queue**.
- **Local controls.** The install package includes the Configure Controls entry. Players joining through the server can still use the console instructions under F5 → Miscellaneous.

## December 15, 2026 stability update

- Network 1v1 and Golden Frag warmups wait for two players. If one leaves
  during the countdown, warmup resumes. Solo offline practice stays available.
- During duel map changes, returning players have up to 45 seconds to reclaim
  their places. A unique player ID can survive a name change. Players sharing
  an ID on a LAN should keep their names unchanged during travel.
- In F5, open **Match lobby** and **Queue / substitutions** to see who is
  playing, who is next and who is watching. Automatic duel rotation no longer
  saves spectating as the default for future sessions.
- Two separate pairs can request swaps at once in Aim Arena. Each recipient
  can accept or decline in F5. Auto Ready reapplies after team changes unless
  you chose Not Ready for the current warmup.
- With Keep teams enabled, Aim Arena allows up to 45 seconds for the rest of a
  returning group to reconnect. If a team empties between rounds, the next
  round waits for someone to fill it. A queued replacement can take the slot.
- After elimination, the automatic first-person camera follows your teammate's
  turns. F4 still switches spectator perspective.
- The lobby shows the next map in an approved cycle. The voting page lists
  the proposed rules and maps. Cycles allow up to 15 distinct maps and 900
  characters in the comma-separated list.
- Open **Miscellaneous** to restore one settings group. Choose a group,
  click **Restore defaults**, then **Confirm reset** within five seconds.
  This leaves your key bindings, saved crosshairs, names and favorites alone.
- The scoreboard and demo naming code tolerate a partially loaded roster
  during map changes.

## Playtest update

Older UTComp crosshair references load automatically from the existing
client UTComp.ini. Crosshair sizes, offsets, colors and alpha remain in
the original settings format.


- F5 opens after the client has received the match roster and vote state.
- A Golden Frag loser rotates to the back of the queue. New Duel spectators
  queue automatically and can select Leave queue to watch only. The server
  keeps the next playing seats and queue order through map travel.
- Spectator follow starts in first person. F4 switches between first and
  third person.
- Once a majority of active human players is ready, unready players see a
  reminder below the crosshair. Under F5 > Server Info, hosts and admins can
  set Warmup seconds. Zero is untimed. In Aim Arena the timer is advisory and
  the match still requires both teams and all active players ready.

## Empty dedicated server

After 60 seconds without a connected player or spectator, the server loads
DM-Rankin-FE as XGame.xDeathMatch with 16 player slots. A reconnect restarts
the grace period. Bots do not keep the server occupied. The return clears the
voted map cycle. An idle server already at its destination stays there.
The check also applies if the server starts empty on a different map.

The host can edit the following settings in System/UTComp19za.ini and restart
the server. Install the destination map and its usual dependencies on the host.
The supported player limit is 1 through 32, subject to the chosen mode.

```ini
[UTCompv19za.MutUTComp]
bResetEmptyServer=True
EmptyServerMap=DM-Rankin-FE
EmptyServerGame=XGame.xDeathMatch
EmptyServerMaxPlayers=16
EmptyServerDelay=60
```

Set bResetEmptyServer=False to disable the return. The delay is in seconds.
The separate ServerMaxPlayers setting controls the ceiling on player votes.

## Features carried forward from 1.8za

This release retains the match, HUD and voting changes from 1.8za.

- Spectators can join and leave Aim Arena warmup while a swap is pending.
  Players can respond to the request from the opponent's team panel.
- The winner stays in Golden Frag and the two-player 1v1 preset when a spectator
  queues. F5 shows queue position and asks for confirmation before a live Golden Frag forfeit.
- Match voting supports personal favorite maps and a voted cycle of up to fifteen maps.
  The match settings and vote summary use the name Weapon Balance.

- F5 opens the mode-aware Match lobby with a shared settings sidebar and
  Ready / Not Ready footer. Skins / models and Coloured names have separate
  buttons. Crosshairs and Team Overlay use grouped panels. The cursor stays
  a fixed size in these pages; closing restores the prior menu preference.

- Golden Frag uses a steady countdown from the configured match length for
  pickup timing; kills never move this ITEM CLOCK. After zero it wraps backwards
  through 59:59 and repeats every hour. The second clock uses a low-resolution
  golden trophy with the stock timer background and bitmap digits. It shows the score-dependent countdown, then the
  numeric TARGET during Golden Frag. Scoring and the frozen target are unchanged.
- F5 > Match lobby opens the Aim Arena lobby with red/blue rosters and ready
  states. Join an open team or select an opponent and request a direct swap.
  Human opponents accept; bot swaps happen immediately. Requests replicate
  player IDs, can be replaced by the requester, and clear fully after expiry.
  The Spectate button becomes Join match (or Join playing queue) for spectators. Host/admin controls
  can swap one selected player from each team or force a start for testing.
- Normal Aim Arena starts require at least one player on each team and every
  human ready. 1v1 and 1v2 starts are supported; teams still hold at most two
  players each. Bots count as ready. Roster changes clear readiness and cancel a pending
  countdown. The timed-warmup timeout cannot bypass this requirement.
- Keep teams next match defaults on and is controlled by the host/admin.
  Connected humans' team assignments are saved by player identity on map travel;
  same-map restarts retain the existing roster and return to ready-up warmup.
  This preference and the small remembered roster live in the server's
  UTComp19za.ini under UTCompv19za.ZA_AimTeamMemory.
- Live-match substitutions continue to use the existing playing queue at a
  round boundary. Direct lobby swaps are unavailable during the match.

## Included fixes and widescreen support

- Corrects the precise-field formatter's integer-to-string conversion so size
  and position fields show a single decimal point. The combined preview draws
  directly in pixels from the panel's actual bounds, with shared guide/layer
  centres and the HUD's 64x64 UVs and size calculation. Offsets use full-screen
  pixels; oversized layers are cropped rather than scaled down. Weapon-bar fill
  fractions are clamped to 0..1 so warmup ammo cannot sample neighbouring atlas
  images. The menu's upstream download prompt is removed for this custom fork.

- Crosshairs now has matching Layers, Appearance and Position panels. Position
  fields use signed screen percentages: 0.000 means centred, positive X moves
  right and positive Y moves down. Spinner arrows adjust by 0.010 percent;
  typed values support three decimal places. Centre selected layer and Centre
  all layers affect position only. Colour and size are retained. Size also has
  a precise numeric field, and the combined preview draws each saved layer.
- Golden Frag shows a gold-tinted stock-style timer beneath the main countdown,
  replaced by the numeric target when the Golden Frag phase starts.

- Keeps native 3374 weapon-icon and vehicle-widget defaults intact when using
  a newer client, including when connected to a 3369 server. Legacy offsets
  are applied only inside the 3369 drawing path. This addresses the reported
  weapon-bar spacing issue. The change compiles on 3369; live 3374 confirmation
  is pending.

- Repairs circular mover follower links before warmup and arena-round resets.
  This addresses the `Mover.SetResetStatus` recursion crash reported when
  readying up on DM-01-Acryptic-Light. Valid mover chains are left intact.
- Guards the arena's warmup reference during initial login and the match-vote
  menu's empty game-type selection during initialization.
- Embeds widescreen HUD corrections in all ten UTComp HUD variants, including
  the Golden Frag timer and UTComp crosshairs. No foxWSFix download is required.
- Supplies Hor+ FOV, zoom, and weapon-view correction for clients using stock
  input. Existing input mods, including foxWSFix, retain their own input handling.

This build supersedes the earlier private test packages. All players must
use this matching build. The release uses the normal UTComp 1.9za name
at Manta's request.

## Source and changes

Based on Deaod/UTComp's 1.8c development source, commit
`8c4a5dea8cd0273d26838ddecf6a2ca7013636ed` (2025-11-15).
Upstream: https://github.com/Deaod/UTComp

This is a custom fork, not an official upstream release. It includes upstream's
later netcode, security, and channel/memory leak fixes. The ModernPlayer and
ModernPawn classes were carried over from Manta's local UTComp 1.8b-K4 source.
The enhanced-netcode saved-move path also uses the larger saved-move pool.
These changes address known issues; no claim of superior ping or hit registration
on every server is made.

Changes in this build:

- Golden Frag Duel added beside ordinary 1v1 in UTComp's game-type vote menu.
- 2v2 Aim Arena added with two lives per player per round and a full loadout.
- Automatic spectator entry and a Queue / substitutions menu for the two custom modes.
- Weapon Balance checkbox added to that menu's Advanced Options.
- Server hit sounds default to Everywhere (mode 2). The lightweight damage-notify
  path now respects mode 2 when a victim is out of sight.
- Enhanced netcode enabled by default; the existing server setting and vote remain.
- Separate server configuration: `System/UTComp19za.ini`.

## Install on a server

1. Stop the server and copy this release's `System` files into its UT2004 `System`
   directory. On first installation copy all four files; when updating retain
   the existing `UTComp19za.ini` and replace the .u, .ucl and .int files.
2. In the server startup URL or map-vote presets, replace the previous UTComp
   mutator with `UTCompv19za.MutUTComp`. Run only one UTComp version per match.
3. If the server uses an explicit package list, add `ServerPackages=UTCompv19za`
   under `[Engine.GameEngine]` in its server INI.
4. If using HTTP redirect, run `UCC.exe compress UTCompv19za.u` from System
   and replace `UTCompv19za.u.uz2` on the redirect. It must match the new .u.
5. Start the server. Joining players need this matching package; normal UT2004
   server downloads or redirect can supply it.

The release includes all required custom textures, sounds, and the Forward
mini-health mesh inside `UTCompv19za.u`. No old UTComp package is required.

For local hosting, select **UTComp 1.9za** in the mutator list. Golden Frag Duel
also appears as a game type and automatically loads this UTComp mutator.

## Match settings

Open UTComp (normally F5), go to Voting > Game mode & match settings, select the game type and map,
enable **Advanced Options**, then tick or untick **Weapon Balance** and call
the vote. The setting applies after the vote passes and the map loads.

The server must allow advanced match votes (`bEnableAdvancedVotingOptions=True`).
The vote confirmation includes `Weapon Balance on` or `Weapon Balance off`.
The checkbox is available across the game-type presets. It controls the balance
rules included in this package, so do not additionally load the standalone
`AirborneBalance.MutAirborneBalance` mutator.

Weapon Balance:

- Grounded Shock Rifle primary beam: zero momentum. Airborne beam: normal momentum.
- Link primary bolts fizzle enemy Shock Cores within twice the usual hit radius and keep flying. The fizzle deals zero damage and applies zero momentum.
- Grounded Link Gun secondary beam: zero momentum, removing ground lockdown.
- Airborne Link beam: a directional velocity impulse of 300 per damage event.
  It pushes from the attacker toward the victim; it has no artificial upward lift.
- Unticking Weapon Balance restores the standard weapon behavior.

Configuration under `[UTCompv19za.MutUTComp]` in `UTComp19za.ini`:

```ini
bUseAirborneBalance=False
AirborneLinkPush=300.000000
EnableHitSoundsMode=2
bEnableEnhancedNetCode=True
bEnableAdvancedVotingOptions=True
```

An explicit match URL `?AirborneBalance=true` or `?AirborneBalance=false` overrides
the configured default for that match. Player-side hit-sound preferences can still
mute or change their own sounds.

## Widescreen and high-resolution displays

Widescreen HUD rendering is integrated: widgets and crosshairs use the screen's
vertical scale for both dimensions, preserving their proportions at 16:9 and
ultrawide aspect ratios. UTComp's usual HUD features remain available. Use the
normal UT2004 HUD-size controls to change overall HUD size. This does not replace
textures with higher-resolution artwork.

For clients without an input mod, the integrated Hor+ correction uses their
current FOV as the initial 4:3 reference, then increases horizontal view to match
their aspect ratio. Console `setfov 100` changes that reference FOV. This also
corrects weapon placement and zoom FOV; it does not change mouse sensitivity.
Clients already using foxWSFix keep its FOV preferences and input handling;
its old "no replacement specified" HUD log message is harmless because the
UTComp HUD already includes the correction.

Optional client preferences in `System/UTCompDisplay.ini`:

```ini
[UTCompv19za.ZA_DisplaySettings]
bCorrectHUD=True
bCorrectFOV=True
BaseFOV=0.000000
```

`BaseFOV=0` adopts the current FOV on first use of integrated input. A positive
value selects an explicit 4:3 reference. Restart the map after editing display
settings. `bCorrectFOV` controls the integrated input only; external input mods
retain their own settings. These preferences are local to each player.
On engine build 3374 or newer, this build defers to the engine's widescreen
support. The target and compiler for this package are build 3369.

The embedded adapters credit foxWSFix by Alex Strout, Azarael's HUD scaling,
and original Epic Games functions. See `LICENSE-foxWSFix.txt`,
`WIDESCREEN-CREDITS.txt`, and the notices in the adapter source.

## Golden Frag Duel

- Two active players, with spectators supported. Base time is 12 minutes; the
  match menu's time-limit setting changes this base.
- Before Golden Frag, remaining time is `base seconds - elapsed seconds -
  30 * absolute score difference`. A comeback restores time before the phase starts.
- When remaining time reaches zero, Golden Frag begins and stays active.
- The winning target freezes at the leading score plus one. For example, at 8-4,
  the target becomes 9: the leader needs one kill; the trailing player can catch
  up and win by reaching 9. A tie at expiry also needs one more frag.
- Suicides lose their usual point; they neither win the match nor lower the target.
- The ordinary frag-limit and timed-overtime controls are disabled for this mode.
- The HUD displays the gold target beneath the clock during Golden Frag. This build does not
  include Diabotical's announcer recordings or gold weapon skins.
- Clock progression waits for two players and pauses during UTComp warmup.
  Warmup completion/soft restart resets the phase. Leaving an active duel forfeits.

Direct server startup example (run from the UT2004 System directory):

```bat
UCC.exe server DM-Rankin?game=UTCompv19za.UTComp_GoldenDuel?TimeLimit=12?AirborneBalance=true?mutator=XWeapons.MutNoSuperWeapon,XGame.MutNoAdrenaline -log=UTComp19zaServer.log
```

Keep the existing server's other startup flags and configuration as appropriate.
For this custom mode, the Golden Frag rules control the ending rather than a
conventional score limit.

## 2v2 Aim Arena

Select **2v2 Aim Arena** from the UTComp match-vote list or the Host Game menu.
This adapts Diabotical Aim Arena's two-life format to UT weapons and existing DM
maps; it does not include Diabotical maps or automatic rotation among sub-arenas.

- Two players per team; four players maximum, plus spectators.
- Each player has two lives per round. The first death allows a respawn with a
  fresh loadout; the second eliminates that player until the next round.
- All nine standard UT weapons, 200 health, 100 shield, and no self damage.
  There are no health/weapon pickups. Rocket/shield jumps keep their impulse.
- Eliminate both opposing players' lives to win a round. First to four round
  wins by default; the menu's Goal Score control becomes **Rounds to Win**.
- Six-second weapon lock at round start; inherited Clan Arena time control
  defaults to two-minute rounds and health drain in overtime.
- Team changes use **F5 > Match lobby** or UT's usual controls.
  A full team cannot accept a third player. During a round, switching consumes
  the switching player's remaining lives and they return next round.
- Weapon Balance can be ticked or unticked for this mode too.

Game class: `UTCompv19za.UTComp_AimArenaDoubles`.

## Joining and swapping players

The two-player 1v1 preset, Golden Frag Duel and Aim Arena admit mid-match arrivals as spectators. Open F5, then Match lobby and Queue / substitutions to join, view your queue position or cancel. The console command is `mutate ZAJoin`.

When a duel ends with a waiting spectator, the winner stays and the first queued spectator takes the loser's slot. Other waiting duel spectators retain their order when reconnecting on the next duel map. In Aim Arena the outgoing player offers their slot and the substitution happens between rounds. A spectator joining or leaving during Aim warmup preserves outstanding team-swap requests and the players' ready states. Leaving a live Golden Frag Duel through the lobby asks for confirmation.

## Favorites and map cycles

Under F5, open Voting and Game mode & match settings. Save personal bookmarks with Favorite. Use Add to cycle to propose up to fifteen different maps for the selected mode. In Cycle, select a map and use Earlier or Later to order it. The first map starts when the vote passes. Each completed match advances the cycle, wrapping to the first map. Gametype choices that use the same maps share an ordered draft. Switching to a different map prefix shows its own draft. Reopening F5 during the match restores your edits, and each new map starts with the approved cycle. Remove all entries and pass a match-settings vote to return to normal rotation. A map-only vote for a cycle member jumps there and keeps the order. Voting for a map outside the cycle ends it. Weapon Balance uses the existing `AirborneBalance` URL option and `bUseAirborneBalance` configuration key.

## Earlier validation and limits

Compiled against UT2004 build 3369 with zero compiler errors/warnings.
The local build passed 38 dedicated-server lobby checks and 10 Golden Frag clock checks.
Three networked 3369 clients exercised spectator arrival and departure during a swap.
They also verified that the winner and queued challenger played after duel map travel,
with the loser spectating. The map-cycle test advanced, wrapped, and accepted a
replacement map vote.
The menu has been visually reviewed locally at 1920x1080 and
1280x800. The remote 3369-server/3374-client combination remains unverified
for this latest menu release. The original revision's 81 assertions are
historical baseline results, not an additional test run of this release.

The synthetic bot-swap fixture emits one stock TeamAI warning while its swap
assertion passes; the clock fixture logs that its synthetic HUD has no settings.
Skins and match-voting retain dense legacy layouts, and long sound asset names
can clip in the hitsound selectors.

The server admin should first try this on a test instance with two real clients
for Duel and four for Aim Arena.
Real-client visual layout, perceived hit registration, latency, live audio,
third-party mutator combinations, and a long multiplayer session are not covered
by the automated server checks.

## Source and rebuild

`Source/UTCompv19za` contains the complete modified source and original assets.
Copy that folder under a UT2004 installation, beside System, then run its
`Build-1.9za.ps1`. The supplied GPLv3 license and upstream credits apply.
This release uses the UTCompv19za package name. Everyone
with an older installed copy must replace it, and redirect files must be updated
together. Do not mix different builds with the same package name.


## Release credits

- The original UTComp team included Aaron “Lotus” Everitt, Joël “dnx3” Moffatt, Anthony “ono” Pilger, and Adam “Heywood” Booth. [Original UTComp credits](https://ut2.weba.ru/.ut2004_files/Help/utcomp_readme.htm)
- Lukas Bagaric (Deaod) and upstream contributors developed the UTComp 1.8c base. [Upstream source](https://github.com/Deaod/UTComp/tree/8c4a5dea8cd0273d26838ddecf6a2ca7013636ed)
- Manta directed and playtested the 1.9za update. Mira helped implement and test the changes.
- Ray generated the lobby artwork. The widescreen integration draws on Alex Strout’s foxWSFix and Azarael’s HUD scaling. [foxWSFix](https://github.com/alexstrout/foxWSFix-UT2k4)

This free community mod requires Unreal Tournament 2004. Epic Games, Atari, and Midway do not support or endorse this release.

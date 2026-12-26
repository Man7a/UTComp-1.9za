# UTComp 1.9za

An unofficial community build based on [UTComp 1.8c](https://github.com/Deaod/UTComp) for Unreal Tournament 2004. The December 26, 2026 update keeps the UTComp 1.9za name and settings.

[Download the install package and matching source](https://github.com/Man7a/UTComp-1.9za/releases/latest)

## December 26, 2026 victory chat

- **Chat on the victory screen.** Use your normal chat key to type while the winner is shown. You can see what you type, and messages appear in the lower left corner for players and spectators. The scoreboard and match lobby key hints are now on the right.

## December 24, 2026 duel and voting update

- **Forfeits always count.** In Golden Frag and 1v1, **F5 → Match lobby → Forfeit and spectate** gives the opponent the win, even when the score is tied. The next player in the queue plays the next duel. Disconnecting during a live duel counts as a forfeit too.
- **No more empty duels.** If one player is left in a live duel while someone is waiting, the duel ends so the next one can start.
- **Spectators can still vote.** During a live duel only the two players can vote for a restart. A map or mode vote takes effect immediately if both players agree. Otherwise it waits until the duel ends. An admin can still pass a vote immediately.
- **Winner sits out.** Anyone can call this vote from **F5 → Match lobby → Queue / substitutions**. If it passes, the winner goes to the back of the queue after the current duel.
- **Victory Showcase.** The winner's portrait turns into their character with a celebration and match stats. Set `VictoryShowcaseMode` to `0` in `[UTCompv19za.MutUTComp]` for the original endings, `1` (default) for free-for-all, 1v1, Golden Frag and Aim Arena, or `2` for all modes.

## December 20, 2026 spectator fix

- **F5 while spectating.** Open the match lobby, check the queue and navigate voting after joining as a spectator or stepping out of a match.
- **Spectator voting.** Human spectators can propose and vote in every mode. When people are playing, idle spectators do not count toward the majority. When everyone is watching, all eligible spectators count.
- **Duel warmup.** Spectate hands the slot to the next challenger. If nobody is waiting, you stay out until you choose to join. A full duel shows **Join playing queue**.
- **Local controls.** The install package includes the Configure Controls entry. Players joining through the server can still use the console instructions under F5 → Miscellaneous.

## December 15 update

- **Spectating.** After elimination in Aim Arena, the first-person camera follows your teammate’s turns automatically. F4 still changes perspective.
- **Duel.** Warmup waits for two players and pauses if an opponent leaves during the countdown. Automatic rotation keeps the loser in line without making spectator mode permanent.
- **Teams.** Two pairs can swap independently. Auto Ready responds to roster changes. Between rounds, an empty team can be filled from the queue. Returning players have up to 45 seconds to reconnect after map changes.
- **F5.** See who is playing, queued or watching, preview the next map and review the proposed rules before voting. Under Miscellaneous, you can reset one settings group with confirmation.
- **Stability.** Scoreboard and demo naming now handle partially loaded player lists during map changes.

**Updating a server?** Stop the server, replace the three UTCompv19za files listed in README.txt and keep your UTComp19za.ini. Refresh the compressed package on your download redirect if you use one. Players with a manually installed copy should update it to match the server. Keep your personal UTComp.ini.

## Other 1.9za features

- **Auto Ready** in the F5 match lobby. Selecting **Not Ready** overrides it for the current warmup.
- **Dodge Button** dodges forward from rest and can choose a nearby wall in midair. See **F5 → Miscellaneous** for the console bind.
- **Weapon Balance** lets Link primary bolts fizzle enemy Shock Cores within twice the usual hit radius and continue flying with normal player and wall collision.

The build also includes Golden Frag Duel, 2v2 Aim Arena, a spectator queue, and the updated match lobby.

Open README.txt in the install ZIP for server setup. [Source and build instructions](Source/UTCompv19za/README-1.9za.md)

## Credits

- The original UTComp team included Aaron “Lotus” Everitt, Joël “dnx3” Moffatt, Anthony “ono” Pilger, and Adam “Heywood” Booth. [Original UTComp credits](https://ut2.weba.ru/.ut2004_files/Help/utcomp_readme.htm)
- Lukas Bagaric (Deaod) and upstream contributors developed the UTComp 1.8c base. [Upstream source](https://github.com/Deaod/UTComp/tree/8c4a5dea8cd0273d26838ddecf6a2ca7013636ed)
- Manta directed and playtested the 1.9za update. Mira helped implement and test the changes.
- Ray generated the lobby artwork. The widescreen integration draws on Alex Strout’s foxWSFix and Azarael’s HUD scaling. [foxWSFix](https://github.com/alexstrout/foxWSFix-UT2k4)

The UTComp code is distributed under GPLv3. The source includes the original license, foxWSFix terms, and third-party notices. Unreal Tournament and its original game content belong to their respective rights holders.

This free community mod requires Unreal Tournament 2004. Epic Games, Atari, and Midway do not support or endorse this release.

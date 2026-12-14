# AskQuest (WoW: Forever)

Ask about quests in plain words and get a ranked list: best quest, most XP, most gold, most popular, here or in any zone.

## Install
Copy the `AskQuest` folder to `World of Warcraft\_forever_\Interface\AddOns\` and restart the game (or /reload).

## Examples
- `/aq best quest here`
- `/aq which quest gives the most gold in Arathi`
- `/aq most xp for me` (your level -3 to +4, all zones)
- `/aq most popular quests in Duskwood`
- `/aq best dungeon quests level 30-35`
- `/aq solo xp quests anywhere`, `/aq top 5 gold quests in stv`
- `/aq mackreel` (look up a quest by name)
- `/aq` opens the quest chart window: a table with Quest, Lvl, Zone, Quest giver (x, y), XP, Gold, Pop and Type columns. XP, gold and popularity have bars so the big rewards stand out. Click a column header to sort (click again to flip), scroll with the mouse wheel, hover a row for rewards and the verdict, click for details, right-click to pin the giver on your map, shift-click to put the name in chat. Quick buttons: Best here, Most XP here, Most gold here, Popular here, Most XP anywhere, Most gold anywhere, Popular anywhere, Best for me. The "anywhere" buttons search every zone for quests around your level (3 below to 4 above) that you can take and have not done.
- `/aq <question>` prints the top results in chat and opens the chart with all of them
- `/aq info off|on` turns off/on the reward panel at quest givers and in the quest log (the chart always shows it)
- `/aq minimap off|on` hides/shows the minimap button

## What it understands
- **Sort:** gold/money, xp/exp/experience, popular/common. Anything else ranks by **best** (55% XP, 25% gold, 20% popularity).
- **Where:** "here / this area / this zone" = your current zone; a zone or dungeon name (also short names like stv, wpl, epl, ungoro, 1k, brd, sm, zf, gnomer); "anywhere" = all zones.
- **Level:** "level 35", "30-35", "for me". With "here" or no zone it uses your level -3 to +4; with a named zone it shows all levels there.
- **Type:** dungeon, solo, elite. "new in forever" = only Forever-new quests.
- Quests you already finished are hidden (add "completed" to include them). "Done" means the game's completed list says so (read in full at login), you turned it in while AskQuest was running, or you've done or picked up a later step of its chain. With Questie installed, quests you can no longer take are hidden too: the other choice of a "pick one" quest, breadcrumbs to a quest you've already done or picked up, and quests that stop being offered once another is turned in. The chart refreshes the moment you turn a quest in (and again a second later), and when you pick up or abandon one. The header says how many were hidden, and a name search still shows done quests with a [Done] tag. Only quests your faction and class can take are shown.

## Chains that lead into a dungeon (new in 0.7.2)
A quest whose chain eventually leads to a dungeon quest is marked **important**: purple "IMPORTANT - leads to a dungeon quest" verdict and the dungeon quest's name in the reward panel, a purple "!" before its name and "Lead-in" as its type in the chart, an "Important: leads to The Deadmines" tag in chat answers, and it ranks higher for "best" questions. The chain view says "Important: it leads to a dungeon quest". "Dungeon quests" questions include these lead-in quests too. It stops being important once you've done the dungeon quest, or when the dungeon quest is more than 5 levels below you. Chain links come from QuestieDB's Forever data; with Questie installed, breadcrumb quests that point into such a chain count as well.

## Road to 60 (new in 0.9.0)
`/aq 60` (or `/aq route`) opens a step-by-step plan from 56 to 60 for an Alliance Protection Warrior on WoW: Forever: Mount Hyjal hub by hub, every dungeon quest and chain starter for BRD, LBRS, UBRS, Scholomance, Stratholme and Dire Maul, the Onyxia attunement (Drakefire Amulet), the UBRS Seal of Ascension and the Scholomance Skeleton Key, the Tier 0.5 chain, Alterac Valley, and the raids that opened Dec 9 (Onyxia, Barrow Deeps, Hyjal Summit). Molten Core and Blackwing Lair attunements are listed as optional because those raids are not open.
- Each step ticks itself from your completed quests; quests show [done], [in log] or [ ], with Forever XP, level and giver coordinates.
- Click a step or quest to pin it on your map (right-click a quest for its turn-in). Right-click a step to tick it by hand (for steps with no quest, like BiS drops).
- The header shows XP to 60 and how much quest XP the route still offers. "Next step" jumps to and pins the first open step; `/aq next` does the same in chat.
- Points no source confirms (Seal of Ascension still needed, Show Me the Money! reward, Watchers standing for the Barrow Deeps brooch) are marked "Not confirmed".

## Alterac Valley: fastest Stormpike Exalted (new window in 0.9.2)
`/aq av` opens a step-by-step guide in the same window as `/aq 60`: a Stormpike rep bar with games left to Exalted (from your own match average), four phases (set up once, first-game quest credit, the every-game objective route, rep milestones and rewards), and for each step a "Do this, in order" list with coordinates that pins on click and ticks itself. Quests, prerequisites, level and rep gates and every NPC position come from Forever's own QuestieDB data, so removed quests are left out and order-sensitive quests (The Sovereign Imperative before Proving Grounds, The Quartermaster before Capture a Mine) are in the right order. `/aq av plan` still shows the old one-page text.
Inside Alterac Valley a small timer shows how long the gates have been open and says when it's safe to kill Drek'Thar (after 21:00, so the 20-minute long-match bonus pays and his buff is gone). It also counts this match's rep, honor and XP. Drag it to move; right-click it for the guide; `/aq av bar off` hides it.
After each match AskQuest prints what you earned. `/aq av stats` shows averages, rep per hour counting queue time, and hours left to Honored, Revered and Exalted. These are your own measured Forever numbers, since Blizzard doesn't publish them.

`/aq bis` (0.9.11) opens the Prot Warrior pre-raid BiS guide in the same window: a bar with slots owned, Valor/Heroism pieces and Undermine Reals, then the pieces in the order you get them (BRD/LBRS, Scholomance, Stratholme, UBRS, Dire Maul, the four Tier 0.5 hand-ins, level-60 vendors and rep, crafted and AH options). Each piece gives the boss and wing, drop chance (Classic figures, labelled), quest giver and coordinates, vendor and price, recipe and mats, and whether it's BoE so you can buy it. Items tick when they're in your bags, bank or equipped; a Valor piece counts once its Tier 0.5 hand-in is done. Since 0.9.12 it also lists every quest behind a BiS piece, step by step: the Scholomance and UBRS key chains, the whole Tier 0.5 chain, the Horn of Ve'han chain in Hyjal (only the quests that lead to Work Well Done, worked out from Forever's prerequisite data) and Codex of Defense. These lines are taken from Road to 60, so the givers and coordinates are the same Forever data.

**Quest list** (0.9.13): the button at the top of the guide window switches the right side to one checklist of every quest the open guide uses (BiS, Road to 60, AV), laid out like AskAH's shopping list: a table per phase with the quest, who gives it, where, and its status (Pick up, Locked, In your log, Turn in, Done). Rows tick themselves; click a row to pin the giver (or the turn-in once it's in your log), right-click to open it in Questie. Hide done works here too. Click any step on the left to go back to the step view.

## Staying current with WoW: Forever (new in 0.7.5)
- **New quests appear on their own.** With the **QuestieDB** addon installed (CurseForge/WowUp, it updates several times a week from millions of Forever player traces), AskQuest reads it at login: quests added to Forever since AskQuest's list was built show up with giver, turn-in, zone, levels and real XP, and quest levels follow QuestieDB's latest fixes. Keep QuestieDB updated and AskQuest stays current without a new AskQuest version.
- **Gold, XP and reward items** come from Blizzard's own Forever data, refreshed by the cloud feed every day (Blizzard hotfixes rewards without a new game build, like the Nov 10 change that added gold to most quests level 48+). The feed now also looks up every quest QuestieDB knows, not only AskQuest's list.
- **Level-60 quests** show their real XP again. Blizzard's data lists them at about a ninth of what you actually get below 60 (e.g. "Alas, Andorhal" 925 instead of 8,300); AskQuest keeps the player-traced value.
- **Hotfixes the data hasn't caught up with** (`Forever.lua`): Water Pouch Bounty gives no XP (Nov 16), Agamaggan's Blood is no longer a dungeon quest (Nov 17), the Battle for Alterac Valley quests need level 58 (Nov 17), Summon Felsteed grants riding skill (Nov 9), and Judgment and Redemption, Justice and Retribution and Dreadsteed of Xoroth also teach Journeyman Riding (Nov 25), so they rank much higher. The reward panel shows a blue "Forever:" line for these, and Pix Xizzix's "In Demand" quests are marked weekly.
- `/aq data` says how many quests are loaded, how fresh Blizzard's data is, and how many quests QuestieDB added.

## The numbers
- **XP:** real Forever values: Blizzard's Forever data, checked against QuestieDB's player traces (they agree on over 3,200 quests); for level-60 quests the traced value. Dungeon quests give about twice Classic's XP in Forever, and that's what you see.
- **Gold and reward items:** Blizzard's own Forever quest data (`BlizzQuests.lua`, written by AskAH's feed: `AskAH\Feed\AskStatic.ps1`), so Forever-new quests have real gold too. Without it, gold comes from cMaNGOS Classic 1.12 and Forever-new quests show "? gold" until a quest giver shows it to you. Gold you see in game always wins (saved in `AskQuestDB`).
- **Reward upgrades:** with AskAH's Blizzard data, rewards the game hasn't loaded yet still get an upgrade check.
- **Popularity:** an estimate, 0-100. No public play counts exist for Forever, so it is scored from how busy the quest hub is, whether the quest is part of a story chain, whether it is solo, and whether it starts from a dropped item.

Red level in brackets = you can't take it yet.

## Minimap button
Left-click opens the chart, right-click shows the best quests here, drag it around the minimap edge (the spot is saved).

## Go to coordinates
**On the world map:** open the map (M). A "Go to:" box sits in its bottom-left corner. Click it, type `45 62` (or `Duskwood 45 62`) and press Enter: the map jumps there and pings the spot. Next to the box you see the coordinates under your mouse.

**Anywhere else:** type `/aq go` (or shift-click / middle-click the minimap button) to open a small box. Type coordinates like `45 62`, `45.2, 62.8` or `Duskwood 45 62` (short names like stv, epl work) and press Enter: the world map opens on that spot with a pulsing yellow ping and a star marker, the game's map pin is set (it shows on the minimap too), and TomTom gets a waypoint if you have it. An arrow in the box points the way with the distance in yards, and says "You're there!" when you arrive. With no zone typed it uses the zone open on the world map, otherwise the zone you're in. Shortcuts: `/aq 45 62`, `/aq go stv 30 40`, `/aq go clear`. `/way 45 62` works too unless another addon (TomTom) already owns `/way`. The box remembers where you dragged it and stays open after /reload if you left it open.

## Coordinates in the quest tracker (new in 0.7.1)
**Rewards on Questie's map icons.** Hover a Questie quest icon on the world map or minimap and hold **Shift**: under Questie's own details, an "AskQuest rewards" section lists each quest there with its XP, gold, every reward item (choose-one and always-given) with AskQuest's verdict and sale value, and the worth-it rating. Up to 8 quests per icon cluster. Turn it off in Esc > Options > AddOns > AskQuest.

With Questie's quest tracker on (it is by default), every objective you still need starts with the coordinates of the **nearest** spot for it, in blue: `[49, 36] Kobold Vermin slain: 3/10`. For items it's the nearest mob that drops it or object that holds it. It's worked out from Questie's spawn data and where you stand, and it updates every few seconds as you move. Dungeon objectives point to the dungeon entrance.

**Click the [49, 36] tag** to open the world map there with the pulsing ping and star marker; it also sets the game's map pin (minimap too), a TomTom waypoint if you have TomTom, and the "Go to" arrow box. Hover it to see the mob or object name, zone, exact coordinates and distance. Clicking the rest of the line still does Questie's usual thing (left-click opens the quest log, right-click the menu). Turn it off with `/aq tracker off` or in Esc > Options > AddOns > AskQuest.

## Rewards and "worth it?"
Hover a quest in the chart or the quest log, or talk to a quest giver, and a panel shows:
- the quest giver and turn-in NPC: name, zone, coordinates, and how far and which way they are from you (or "not in your zone")
- XP for your level (reduced if the quest is low for you) and as a % of your level
- gold, and every item reward: upgrade or not for your spec (Prot by default; uses AskAH's spec and auction prices when AskAH is installed), vendor or auction value, and which one to pick
- effort: elite, dungeon, turn-in in another zone, not in your zone
- a verdict (GREAT / Worth it / OK if nearby / Skip / Not yet) with the reasons
- the quest chain it belongs to (step X of Y) and where the chain starts: first quest, its giver, zone, coordinates and distance

Item rewards come from Blizzard's Forever quest data when the feed has run, otherwise cMaNGOS; rewards you see in game always win.

## Details panel and map pins
Click a quest in the chart for the full details: every quest step (pick up, what to kill or collect and how many, where the mobs are and what drops the items, your live progress if you have the quest, turn in), rewards, verdict, the whole quest chain (steps, total XP and gold, popularity, do it or skip and why). The **Show quest giver** button pins the giver on your map and minimap (and TomTom if installed) and opens the map there; **Show turn-in** does the same for the turn-in NPC, and **Show chain start** pins the giver of the chain's first quest. Right-click a quest in the chart to pin the giver straight away.

"Best for me" ranks quests from most to least valuable for you right now (the # column is the rank, the Value column is the score with Great / Worth it / OK / Skip) and has a "Why it's good for you" column (also shown for every other question).

## Settings
Esc > Options > AddOns > AskQuest (or `/aq options`) has the on/off switches for the reward panel and the minimap button. `/aq help` lists the commands by topic.

## Boats, zeppelins and the tram (new in 0.7.0)

- **World map:** every dock, zeppelin tower and tram has a coloured marker (B blue boat, Z orange zeppelin, T grey tram) with a label saying where it goes. Hover for the full route. Continent maps show the markers without labels.
- **In the world:** walk onto a dock and a banner pops up: "Menethil Harbor: Boat to Southshore, then Auberdine / Boat to Theramore". Drag it anywhere; X closes it.
- Includes the WoW Forever routes: Stormwind Harbor to Auberdine, the Menethil > Southshore > Auberdine loop, and Steamwheedle Port (Tanaris) to Powderfuse Port (Riverglades).
- A few spots are best guesses (Stormwind Harbor, Southshore dock, Rut'theran, Stormwind tram). Stand on the real dock and type `/aq dock here` to move the marker; it is saved.
- `/aq docks` lists this zone's docks. `/aq docks on|off`, `/aq docks banner on|off`, `/aq docks horde on|off`, `/aq dock add <text>`, `/aq dock reset`.

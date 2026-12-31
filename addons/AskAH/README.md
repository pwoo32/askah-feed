# AskAH (WoW: Forever)

Hover any item and AskAH adds to the tooltip:
- **Auction house price** (last seen) and **vendor price**
- **Auction it / vendor it / keep it** advice (accounts for the 5% AH cut and soulbound items)
- For gear: **can you wear it** (level, armor type, class) and **is it an upgrade** over what you have on, scored for your spec, with the stat changes (e.g. `+10 Str, -44 Armor`)

The tooltip is kept short: the first AskAH line gives the verdict (auction it, vendor it, keep it), then one line per price and a line or two for gear, professions and crafting. Hold **Shift** for the detail (listing counts, data age, guide steps, set bonuses, each ring/trinket compared). Switch sections on or off, or always show the detail, in **Esc > Options > AddOns > AskAH** (`/askah options`), or `/askah tooltip full|compact`.

Spec is detected automatically (Warrior with a shield = Prot, 2H = Arms, else Fury). Override with `/askah spec prot|arms|fury|auto`.
Prot weights follow your Gemini chat: 1 Str ~ 1 Sta, 1 Sta ~ 16 Armor, main-hand DPS matters most, Defense nearly worthless, 2-handers flagged as not for Prot.

Also included: in-game Q&A guide, AH scanner, stats/bags/bank snapshots.

## Install
Copy the `AskAH` folder to `World of Warcraft\_forever_\Interface\AddOns\` and restart the game.

## Item level

Gear shows its item level in three places (turn each off in Esc > Options > AddOns > AskAH):

- an "Item Level N" line on item tooltips, including the comparison tooltips
- a number on every slot of your character sheet and the inspect window, plus your average equipped item level under your name
- a number on gear in Bagnon bags and bank (other characters too)

## Commands
`/askah help` lists them grouped by topic. On/off switches are also in Esc > Options > AddOns > AskAH.
- `/askah` - open the window (search box + answers by topic)
- `/askah <words>` - print matching answers in chat, e.g. `/askah lucine`
- `/askah add Question? = Answer` - save your own entry
- `/askah mine` / `/askah remove <n>` - list / delete your entries
- `/askah ah on|off` - auto-open the guide next to the AH (off by default)
- `/askah tooltip on|off` - turn the tooltip info on/off
- `/askah spec <spec>` - which spec the upgrade check uses
- Opening the auction house scans it automatically (at most once per 15 min). `/askah autoscan on|off` to change.
- `/askah scan` - scan the whole auction house by hand
- The goblin (neutral) AH in Booty Bay / Gadgetzan / Everlook is scanned and stored separately; tooltips show both prices and which one pays more after cuts (5% faction, 15% neutral). `/askah ahtype neutral|faction|auto` if it guesses wrong. (stand at the AH; the server allows ~1 full scan per 15 min)
- `/askah sales` - your latest AH sales, newest first (see My sales below). `/askah sales chat` prints the last 10 in chat, `/askah sales unsold` lists auctions that didn't sell, `/askah sales clear` forgets them
- Minimap button (gold coin): left-click for a menu of everything AskAH does (sales, deals, scan, guide, stats, bags, prices), right-click for your sales, drag to move. `/askah minimap off|on` hides/shows it
- `/askah sales debug` - shows what your mailbox and Auctions tab look like to AskAH, if sales don't show up
- `/askah deposits on|off` - the deposit on each of your auctions in the AH Auctions tab, plus the total at risk
- `/askah auctions` - your auctions that are up right now, from anywhere in the world (as of your last AH visit). `/askah auctions chat` lists them in chat, `/askah auctions debug` shows what AskAH can see of them
- `/askah price <item>` - last-seen price, e.g. `/askah price copper ore`
- `/askah stats` / `/askah bags` - open the Character / Bags tab
- `/askah worth` - value of your bags at AH prices
- Item tooltips get an "AH (AskAH)" price line once a price is known

## Gear scoring from sims (0.20.0)

Arms and Fury gear advice (level 50+) uses stat weights from **WoWSims Forever** runs (Dec 16 2026, 20,000 iterations each), not guide numbers:

- **Arms** was simmed on your own saved gear, **Fury 2H** too, **Fury dual-wield** on Pre-BiS gear.
- **PvE** = level 63 boss with raid buffs. **PvP** = level 60 plate target (4000 armor), 30 second fights, no raid buffs. In PvP, Stamina and armor count as "damage you deal before you die", at half weight (a judgment call, not a sim result).
- **Hit** is valued at your current hit %: the sim's damage curve, so it fades out at the cap instead of dropping off a cliff.
- **Weapon skill**: a weapon type you haven't trained shows "Right now, with your weapon skills: X% total damage" and how much the gap costs (sim: 73 points short is about 48% less damage in PvE, 65% in PvP).
- **Prot at 58+** uses the sim's Prot EP (threat + survival, Stamina = 1).
- `/askah mode pvp|pve|auto` picks the main verdict; Shift shows the other one. Auto = PvP inside battlegrounds and arenas.
- **Your class's numbers only (0.21.0)**: warriors see warrior specs, scores, settings and guides; warlocks see warlock ones. A spec saved on one character is ignored on a character of another class. Warlocks are scored as Affliction, Demonology or Destruction (from talents, Affliction until you have 5 points) with Shadow and Fire damage, hit cap and wand damage counted. Under 58 the weights are Timesaver's Forever leveling weights (Dec 1); from 58 they come from WoWSims Forever (Dec 30). PvP warlock scoring follows the guides' stat order, because no tested numbers exist. The Guide tab's warlock entry is rewritten (Wrack at 40).
- **Destruction and Demonology gear (0.23.0)**: the level 60 tooltip list now follows your warlock spec, with its own list for each of the three.
- **Warlock level 60 gear (0.22.0)**: tooltips on a warlock say when an item is on the Affliction level 60 list, before raids or in them, and where it comes from. "of Shadow Wrath" items only count with that suffix, and Shadow or Fire damage from random suffixes now counts in the score. The list is WoWSims Forever rankings (Dec 30). The step-by-step version is AskQuest's /aq bis.
- **PvP trinket (0.20.3)**: the Insignia / Medallion of the Alliance (breaks stuns, fears and roots) has no stats, so a stat score puts it near zero. Arms and Fury PvP now always keep it in one trinket slot: other trinkets are compared only with your second trinket, and an Insignia you don't wear says "Must-have". Prot still scores it on stats. `/askah pvp-trinket off` or `/askah mode pve` turns this off for Arms.

Checked against full sims of 10 real item swaps on your gear: the new weights are off by 5 DPS on average (old weights: 11), and rank the swaps far closer to the sim. Not checked by that test: procs and Weaponmaster, which AskAH adds from the tooltip text.

## Live data it reads
- Auction house: full scan (C_AuctionHouse.ReplicateItems, or QueryAuctionItems getAll on classic-style clients) plus every search you do
- Character: level, health, primary stats, armor, attack power, defense, dodge/parry/block, block value, crit, gold, equipped gear
- Bags (incl. reagent bag) and bank (when you open it)

All of it is saved to `WTF\Account\<ACCOUNT>\SavedVariables\AskAH.lua` on /reload or logout.

## What an addon can't do
- Read the AH when you're not standing at it (no web/server access from addons)
- Make network calls or write files while you play
- Read some combat values during combat on the modern client (stats are read out of combat)

## Guide tab
Short and in this order: **Professions** (one card per profession you have), **Gold** for your level bracket, **Leveling** zones and dungeons, then **Commerce Authority** (fastest route to Honored, with your live standing and Merchant's Favor), then your next talents and class quests. Longer reference text (full talent build, rotation, XP tips, other brackets) is hidden until you search for it. Content is in `Knowledge.lua` and `ProfTips.lua`.

Each profession card (`ProfTips.lua`) shows:
- **Next / Then**: the cheapest route from your skill, built point by point from every guide in `Guides.lua` plus Forever-checked steps (Alchemy; Leatherworking to 250; Tailoring 1-230 for Mooncloth, Linen to Runecloth Belt), priced at your AH (feed + scans, vendor prices for vials and thread). The total to 300 is on the "Then" line.
- **Cooldown**: Arcanite, Legionite, Mooncloth and Refined Deeprock Salt with profit after the 5% cut, and READY or hours left, read from your profession window (open it once).
- **Sell**: your known recipes that make the most now (needs the window opened once), or for gathering professions the most valuable thing you can gather.
- **Train**: when you're at your rank cap, where the next Alliance trainer is.
- **Free slot / Planned**: with a free primary slot, which cooldown profession pays back fastest. `/askah plan tailoring` pins one.
The list is rebuilt from the client whenever your skills change, so an unlearned profession disappears and a new one shows up right away.

## Full guide and shopping list (0.19.0)
The Full guide window lists every guide down the left (0.19.3): every profession with a guide (yours first, then planned, then the rest from skill 1, each with its shopping list), the Guide tab's topics shown whole (Gold, Prot BiS, Commerce Authority, leveling, class), and AskQuest's Road to 60 and Alterac Valley, which open in AskQuest's own windows.

**Full guide** (button in the Guide window, "Shopping list" above the AH, the minimap menu, or `/askah route [profession]`) opens the whole route for a profession you have or planned: every step from your skill with its crafts, mats and cost, where to train at each cap, recipes to learn, the cooldown it leads to, and the shopping list (need, have in bags + bank, still to buy, price each, total). Vendor items (thread, dyes, vials) are marked "vendor".

At the AH the list buys for you, one click per purchase:
- Click an item (or **Start**) to search for it. The Buy button shows what one click buys.
- Commodities (cloth, herbs, ore): one click buys what you still need from the cheapest listings, stopping at a price wall (over 1.5x the cheapest and 1.25x AskAH's price). The server quotes the final price; AskAH confirms it for you only if it's within 5% of the button, otherwise the button turns into **Confirm**.
- Other items: one click buys the cheapest listing.
- Over 1.5x the usual price needs a Shift-click. When an item is done it searches the next one by itself. **Skip** moves on.
- Bought items come by mail; they count as "in the mail" (marked *) until they reach your bags.
- **Auctionator** makes an Auctionator shopping list if Auctionator is installed, or shows an import string to paste.
AskAH only uses the C_AuctionHouse API from its own window (never the AH window's code), so the AH's own Buy and Post keep working. Purchases only start from your click; searches wait for the AH throttle.

## Target client (from the Gemini brief)
- WoW: Forever, `## Interface: 16001` (modern client API, Lua 5.1)
- Use `C_*` namespaces; no combat-time automation; SavedVariables for storage
- If it shows as out of date: `/dump select(4, GetBuildInfo())` and update the .toc

## Professions
Tooltips say when an item is on a profession leveling path. Two WoW Forever guide sites are merged for each profession: wow-professions.com and Wowhead (Alchemy, Blacksmithing, Enchanting, Engineering, Leatherworking, Tailoring, First Aid, Cooking; Mining's smelting steps from wow-professions.com). Only items those guides use are flagged. Raw materials count too (bars -> ore, bolts -> cloth, powders -> stone, cured hides -> hide + salt). For professions you have, it shows how many you still need from your current skill to 300 on AskAH's cheapest route (the same one the Guide tab shows) and at which steps. Under that, "On the profession leveling guides" lists every profession whose guide uses the item, marked "yours" or "you're past this". Recipe items (Pattern:, Plans:, Schematic:, Formula:, Recipe:, Manual:) show whether the recipe they teach is a step on any of those guides: the profession, the skill range, about how many crafts, and which site uses it. They're marked "learn it now" or "keep it for skill N" when it's your profession and you haven't passed it yet, "past it", or "not your profession". `/askah guides [item]` checks that the guide data loaded and shows the skills AskAH read. Icy Veins' Forever guides couldn't be read, so they're not included. The guides are based on the Forever beta, so treat counts as estimates.

## Auction house deals window

When you open the auction house, a deals window pops up beside it. It is worked out from AskAH's own full scans. AskAH scans by itself when you open the AH, at most once every 15 minutes. Profit is counted after the AH cut (5% faction, 15% neutral) and an estimate of the deposit. A deal has to clear 20s profit and a 15% margin.

- **Sure profit:** listings cheaper than a vendor pays for the item. Buy them and sell them to a vendor.
- **Cheap vs the usual price:** listings at 70% or less of the item's usual price, a common flipping rule. The usual price is a running average of the scans' market price (the price at the cheapest quarter of the listed units). It only counts after 3 or more scans. Items that are suddenly flooded with listings and dropping are skipped.
- **Price gaps:** the cheapest few listings are far under the next ones, so you can buy them and relist just under the next price. It warns you when there is no price history yet.
- **Crafting profit:** your known recipes whose result sells here for more than the materials cost. Open each profession window once so AskAH learns what the recipes make.
- **Cheaper here than at the other AH:** faction vs neutral, using both AHs' recent scans.
- **Crazy prices:** items listed at 2x their usual price or more. It tells you if you have some in your bags or bank to sell.
- **Black Market note:** a note when Black Lotus or Arcane Crystal costs more than Mister Graphed's fixed 50g.

**Only deals that sell:** a deal is shown only if the relist would really sell. It is priced at what you could relist at, not the usual price: just under the cheapest listing you'd leave up, and never above the recent average (the usual price lags when prices fall, as they do on a new server, and deals that counted on it sat unsold). Then, at that price and that AH, it needs a measured sell rate of 1+ a day, a 50%+ chance each listing sells before it runs out (the same chance the tooltip shows), and your own auctions of it in the last 30 days must not have mostly come back unsold. It tells you how many to buy (about a day of sales there, since you're only the cheapest until the next undercut), and the profit is the expected profit after the cut, lost deposits and the chance it doesn't sell. A note at the bottom counts what was left out and why. Crafting and faction vs neutral deals get the same check.

**Will it sell, and where:** every full scan remembers the cheapest 40 listings of each item. On the next scan of the same AH (5 min to 6 h later), listings that are gone count as sold, after taking off the share that would have expired. This gives a sells-per-day estimate for each AH. Cancelled undercuts also look like sales, so treat it as an estimate. Under each deal, the window shows the chance each listing sells at the relist price and how many sell a day at this AH (see Only deals that sell above). Scan both the faction and neutral AH to compare them. Scans more than 6 h apart can't be compared (most listings would have expired anyway), which is why a sell rate often stayed unknown. Now AskAH rescans every 15 min while you stay at the AH (unless you searched in the last 2 min, or `/askah autoscan off`), and your own searches count as a look at that item too. The window says how many items have a measured rate. Where you've sold the item yourself, it also shows your own record from the last 30 days (sold vs didn't sell). The chance is corrected separately for each AH from your own settled posts: at the neutral AH, where your posts rated 70%+ sold only about half the time, no chance goes above what those posts really did (your own record with the item can still lift it), and one AH's expiries no longer lower the other AH's chance.

**Staying current:** deals come from the last full scan, but every time you search the AH (or click a deal, or buy one) AskAH checks the listings you see. Deals that are gone drop off, changed ones get updated and marked "Checked live", and new cheap listings it spots are added. The header shows how old the scan is and when the next one comes, and a scan older than 3 h gets a warning.

Each section lists deals in columns (quantity, buy price, sell price, profit) with the item's icon and quality color, and prices shown with gold, silver and copper icons. Hover a line to see the item's tooltip plus AskAH's numbers for it. Click a line to search the AH for it. Click a section heading to fold or unfold it (remembered). While you scroll, the heading and column labels of the section you're in stay pinned to the top. Drag the window to move it, or drag its bottom-right corner to resize it (size is remembered). Your own listings are left out. Use `/askah deals` to open or close the window, and `/askah deals off` or `on` to stop or restore the pop-up.

## My sales

`/askah sales` opens a window with your auction house sales, newest first: item, how many, what it sold for, what you got after the cut (deposit back included), when, which AH (faction or neutral) and the buyer. The top shows today's and the last 7 days' totals. It reads the game's own data, per character:
- the auction house sale mail (Sale Pending / Auction successful): price, buyer, cut and deposit, read when you open a mailbox. AH mail stays 30 days, so past sales still in your inbox show up the first time you open it. AskAH keeps them after you take the gold.
- your Auctions tab at the AH, where sold auctions show "Sold" until the gold is mailed

The game keeps no other sales history (there's no API for it, and no other sales-logging addon was installed), so sales older than the mail in your inbox can't be recovered. A sale seen only on the Auctions tab shows "cut and net come with the AH mail" until you visit a mailbox. Faction vs neutral is worked out from the cut on the mail (5% vs 15%).

**Kept current:** a sale or expiry shows the moment the game announces it ("A buyer has been found...", anywhere in the world), matched to the exact auction. While you're at the AH your auctions are re-read every minute. An auction whose time ran out with no sale shows as "probably expired" right away instead of waiting for the mail, and the sales window updates itself every 30 seconds while open. The hourly Blizzard feed's "probably sold / expired" comes in on /reload or login (addons can't read new files while you play).

**What didn't sell:** auctions that expire (or that you cancel) come back by mail as "Auction expired" / "Auction cancelled". AskAH records those too, marked "didn't sell" (red) or "cancelled", with which AH, how many, and the lowest price there now from your scans so you can relist. Use the All / Sold / Didn't sell buttons at the top of the window, or `/askah sales unsold` in chat.

**My auctions, from anywhere:** each time you're at the AH, AskAH saves the list of your auctions there (it asks the AH a moment after you open it, and again after you post or cancel), one list per AH (faction and neutral). `/askah auctions`, the "Up now" button in the sales window, or "My auctions" in the minimap menu shows them anywhere: buyout, current bid, time left counting down, and a yellow "undercut" note when your last scan saw it cheaper. When the sale or "Auction expired" mail comes in, the line is marked sold or didn't sell. Auctions on all your characters show (tagged with the character's name). Something you post shows at once as "just posted" until the AH's own list comes back. The hourly Blizzard feed follows each auction and marks it "probably sold" or "probably expired" between AH visits; listings without an auction ID are matched by item, stack size and buyout.

**Deposits in the Auctions tab:** at the AH, each of your auctions in the Auctions tab shows the deposit you paid for it, in grey at the right of the item name, and the total for all your auctions that haven't sold shows next to the Cancel Auction button. You get a deposit back when the auction sells and lose it when it expires or you cancel it, so the total is what's at risk. The game doesn't tell addons the deposit of an auction that's already up, so AskAH uses what you really paid when it saw you post it (your gold drops by the deposit); auctions it didn't see you post show an estimate from the vendor price, marked "~". AskAH only lays its own text over the list and never touches the AH window's code, so Post, Buy and Cancel stay unblocked. `/askah deposits off` (or the option in Esc > Options > AddOns > AskAH) hides it.

## How "sell chance" is worked out

For each auction house, the chance that one listing sells before it expires, at the price AskAH suggests (just under the cheapest). It blends:
- **What the Blizzard feed saw on your own auction houses:** every listing is followed from when it appears until it's gone. Gone before its time ran out counts as sold, gone right when its time ran out counts as expired. Per item, AskAH counts how often listings sold by **place in the queue** (the cheapest, or with hours or days of sales listed cheaper) and by **price against the usual price** (from under 80% to over 2.5x).
- **Items like it:** where an item has few listings, it borrows from items of the same kind and quality with similar demand (green armor that barely sells, cloth that sells 25+ a day, ...), then from everything at that AH. This is the gold-guide rule of thumb (trade goods and consumables move, green gear is slow, overpriced listings sit) measured on your houses instead of guessed.
- **Demand vs competition:** units sold per day against units listed.
- **Your own record:** your sales and "Auction expired" mail for the item, and whether it expired before at this price. This counts more than the market numbers: the market's chance weighs as 4 listings, each of your sales as 1 and each of your expiries as 1.5 (the other AH's record at half), and expiring several times in a row with no sale cuts the chance again (x0.75 for each after the first). Relisting is valued with the chance falling after each further expiry, the deposit is the one you really paid last time, and after 2+ expiries in a row with no sale the AH has to beat the vendor by that deposit before AskAH says list it. Otherwise the tooltip says vendor it and why (or disenchant it, when one of your characters has the Enchanting skill for it and the mats are worth more).
- **TradeSkillMaster's region sale rate**, if TSM is installed.
- **Corrected by what really happened to your posts (0.17.1):** a logistic fit of the chances AskAH gave when you posted against what sold (it was too sure: said 96%, 85% sold; said 77%, 45% sold), then a shift per AH and kind of item (gear vs trade goods) from your own sold/expired record. Your gear at the neutral AH sold 0 of 11, so gear there now shows a low chance even for a piece you've never listed.
- **Unproven prices:** when an item already expired at an AH and the lowest listing there is over 3x the other AH and over anything you've been paid for it there, it's valued at 3x the other AH (or 1.25x your best sale there) instead. When both AHs are worth about the same (within 15%) and one is 20+ points surer, AskAH picks the surer one.
- **Hard stop (0.18.2):** if an item expired at an AH 3 times in a row since you last sold it there (or 3+ expiries, more than twice its sales there, and the last one expired), AskAH won't recommend that AH for it, unless the price is now 30%+ under the lowest price it failed at and no higher than it has sold for there.
- **Duplicate sales removed (0.17.1):** a sale mail read once with the buyer blank and once with the name was saved twice. On login the copies are dropped (50 of them, ~46g of sales that never happened).
Without Shift the tooltip shows only the verdict with its price, one "Worth:" line (what one listing is worth at each AH after the cut, lost deposits and the chance it sells, and the vendor price) and at most one short reason.
It then checks itself against what really happened (`/askah accuracy`). Hold Shift on an item to see the reasons, the chance at the usual price behind cheaper listings, and the busiest buying hours at that AH. The feed needs about 2 days after an update to learn how long listings last and to see enough of them expire; until then the chance leans on demand and your own record.

## Hourly Blizzard AH data (no need to stand at the AH)

The feed runs on GitHub Actions every 5 minutes (repo `askah-feed`, PC on or off): it downloads WoW: Forever auction data from Blizzard's web API and writes `FeedData.lua`. `Feed\Sync.ps1` (installed by `Feed\Install-Sync.cmd`, every 5 minutes with no window) downloads the newest `FeedData.lua`, `BlizzData.lua` and `BlizzQuests.lua` into the addons. On login or `/reload`, AskAH merges it into prices, sell rates and the deals window, which then says "Blizzard data from X ago". Sell rates come from auctions that vanish between hourly snapshots while they still had hours left. Forever's houses are shared per ruleset and the API doesn't say which group is which ruleset, so AskAH matches the houses against your own scans and remembers your group (`/askah feed` shows status, `/askah feed group 1-5` sets it). The API isn't documented by Blizzard yet, so it may change.

### Blizzard game data
After each feed run, the feed's `AskStatic.ps1` keeps `BlizzData.lua` up to date with Blizzard's Forever game data: every item (name, quality, vendor prices), gear stats, item sets and all profession recipes with reagents. It only downloads everything again when Blizzard publishes a new game build. AskAH uses it for:
- upgrade checks on items your game hasn't loaded yet
- `/askah upgrades`: gear for sale on your auction houses (hourly feed) that's an upgrade for your spec
- `/askah craft <profession>`: most profitable recipes, AH price minus reagent cost
- tooltips: item set (and how many pieces you wear), which recipes use the item, what it costs to craft
- `/askah blizz`: status
It also writes AskQuest's `BlizzQuests.lua` (real quest gold and reward items).

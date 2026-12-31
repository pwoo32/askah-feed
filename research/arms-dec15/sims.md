# Arms/Fury sims, before vs after the Dec 15 2026 warrior tuning

WoWSims Forever master @ 484de468f (tuning merged in 9043860d). Pre = 2fcbdf78^ (Dec 12). Arms-only revert = HEAD with MS back to 100% and Spearing Strike back to 15 rage cost / 20s CD. Orc, full raid buffs + consumes, 4000 iterations, seed 7, boss lvl 63, 15s duration variance.

Columns: build | fight | DPS | stdev | Mortal Strike % of damage | Spearing Strike %

## pre
```
Arms 2H (p1)|ST 3min|589.0|44.7|MS%=15.0|SS%=3.1
Arms 2H (p1)|ST 1min|622.2|79.1|MS%=14.8|SS%=3.1
Arms 2H (p1)|ST 3min Dragonkin|606.9|45.4|MS%=14.5|SS%=5.9
Arms 2H (p1)|3 targets 3min|792.6|57.7|MS%=7.2|SS%=2.0
Fury DW (p1)|ST 3min|569.9|33.9|MS%=0.0|SS%=0.0
Fury DW (p1)|ST 1min|622.9|63.9|MS%=0.0|SS%=0.0
Fury DW (p1)|ST 3min Dragonkin|569.9|33.9|MS%=0.0|SS%=0.0
Fury DW (p1)|3 targets 3min|740.9|38.6|MS%=0.0|SS%=0.0
Fury 2H (p1)|ST 3min|600.0|49.6|MS%=0.0|SS%=0.0
Fury 2H (p1)|ST 1min|661.9|91.3|MS%=0.0|SS%=0.0
Fury 2H (p1)|ST 3min Dragonkin|600.0|49.6|MS%=0.0|SS%=0.0
Fury 2H (p1)|3 targets 3min|786.1|58.4|MS%=0.0|SS%=0.0
Arms 2H (prebis)|ST 3min|925.3|61.6|MS%=14.0|SS%=2.8
Arms 2H (prebis)|ST 1min|976.0|108.1|MS%=13.8|SS%=2.8
Arms 2H (prebis)|ST 3min Dragonkin|951.2|62.3|MS%=13.6|SS%=5.5
Arms 2H (prebis)|3 targets 3min|1251.2|84.9|MS%=7.6|SS%=1.9
Fury DW (prebis)|ST 3min|974.0|51.5|MS%=0.0|SS%=0.0
Fury DW (prebis)|ST 1min|1065.8|99.1|MS%=0.0|SS%=0.0
Fury DW (prebis)|ST 3min Dragonkin|974.0|51.5|MS%=0.0|SS%=0.0
Fury DW (prebis)|3 targets 3min|1335.6|64.9|MS%=0.0|SS%=0.0
```

## armsrev
```
Arms 2H (p1)|ST 3min|589.1|44.7|MS%=15.0|SS%=3.1
Arms 2H (p1)|ST 1min|622.5|78.7|MS%=14.8|SS%=3.1
Arms 2H (p1)|ST 3min Dragonkin|607.0|45.4|MS%=14.5|SS%=5.9
Arms 2H (p1)|3 targets 3min|792.0|57.7|MS%=7.2|SS%=2.0
Fury DW (p1)|ST 3min|566.9|33.6|MS%=0.0|SS%=1.4
Fury DW (p1)|ST 1min|619.2|63.4|MS%=0.0|SS%=1.4
Fury DW (p1)|ST 3min Dragonkin|574.5|33.8|MS%=0.0|SS%=2.7
Fury DW (p1)|3 targets 3min|733.1|38.8|MS%=0.0|SS%=1.0
Fury 2H (p1)|ST 3min|600.8|49.9|MS%=0.0|SS%=0.0
Fury 2H (p1)|ST 1min|661.8|90.5|MS%=0.0|SS%=0.0
Fury 2H (p1)|ST 3min Dragonkin|600.8|49.9|MS%=0.0|SS%=0.0
Fury 2H (p1)|3 targets 3min|786.6|58.6|MS%=0.0|SS%=0.0
Arms 2H (prebis)|ST 3min|924.2|61.3|MS%=14.0|SS%=2.8
Arms 2H (prebis)|ST 1min|975.0|106.2|MS%=13.8|SS%=2.8
Arms 2H (prebis)|ST 3min Dragonkin|950.1|62.0|MS%=13.6|SS%=5.5
Arms 2H (prebis)|3 targets 3min|1251.0|83.9|MS%=7.6|SS%=1.9
Fury DW (prebis)|ST 3min|973.5|52.4|MS%=0.0|SS%=1.4
Fury DW (prebis)|ST 1min|1064.6|100.8|MS%=0.0|SS%=1.4
Fury DW (prebis)|ST 3min Dragonkin|987.0|52.6|MS%=0.0|SS%=2.8
Fury DW (prebis)|3 targets 3min|1324.2|67.0|MS%=0.0|SS%=1.0
```

## forever
```
Arms 2H (p1)|ST 3min|663.2|43.8|MS%=21.4|SS%=3.6
Arms 2H (p1)|ST 1min|700.3|78.2|MS%=21.1|SS%=3.6
Arms 2H (p1)|ST 3min Dragonkin|686.6|44.4|MS%=20.6|SS%=6.9
Arms 2H (p1)|3 targets 3min|883.3|59.2|MS%=11.3|SS%=2.7
Fury DW (p1)|ST 3min|578.7|33.6|MS%=0.0|SS%=1.8
Fury DW (p1)|ST 1min|631.4|63.7|MS%=0.0|SS%=1.8
Fury DW (p1)|ST 3min Dragonkin|589.0|33.8|MS%=0.0|SS%=3.5
Fury DW (p1)|3 targets 3min|757.9|39.4|MS%=0.0|SS%=1.4
Fury 2H (p1)|ST 3min|600.8|49.9|MS%=0.0|SS%=0.0
Fury 2H (p1)|ST 1min|661.8|90.5|MS%=0.0|SS%=0.0
Fury 2H (p1)|ST 3min Dragonkin|600.8|49.9|MS%=0.0|SS%=0.0
Fury 2H (p1)|3 targets 3min|786.6|58.6|MS%=0.0|SS%=0.0
Arms 2H (prebis)|ST 3min|1016.0|62.0|MS%=19.5|SS%=3.3
Arms 2H (prebis)|ST 1min|1067.4|109.9|MS%=19.3|SS%=3.3
Arms 2H (prebis)|ST 3min Dragonkin|1048.9|62.7|MS%=18.9|SS%=6.3
Arms 2H (prebis)|3 targets 3min|1378.8|86.0|MS%=11.2|SS%=2.5
Fury DW (prebis)|ST 3min|988.0|51.7|MS%=0.0|SS%=1.8
Fury DW (prebis)|ST 1min|1078.6|100.6|MS%=0.0|SS%=1.8
Fury DW (prebis)|ST 3min Dragonkin|1005.5|52.1|MS%=0.0|SS%=3.5
Fury DW (prebis)|3 targets 3min|1364.8|65.9|MS%=0.0|SS%=1.3
```

Note: 'p1' gear sets are the repo's old unenchanted test sets; 'prebis' is the site's Pre-BiS preset.

Harness:
```go
package dps

import (
	"fmt"
	"testing"

	"github.com/wowsims/forever/sim/core"
	"github.com/wowsims/forever/sim/core/proto"
)

func TestZZVerdict(t *testing.T) {
	g := "../../../ui/specs/warrior/dps/gear_sets"
	a := "../../../ui/specs/warrior/dps/apls"
	type build struct {
		name, gear, talents, apl string
	}
	builds := []build{
		{"Arms 2H (p1)", "p1_arms", DefaultArmsTalents, "arms"},
		{"Fury DW (p1)", "p1_fury", DefaultFuryTalents, "fury"},
		{"Fury 2H (p1)", "p1_arms", DefaultFury2HTalents, "fury_2h"},
		{"Arms 2H (prebis)", "prebis_arms", DefaultArmsTalents, "arms"},
		{"Fury DW (prebis)", "prebis_fury", DefaultFuryTalents, "fury"},
	}
	mk := func(n int, dur float64, mob proto.MobType) *proto.Encounter {
		ts := []*proto.Target{}
		for i := 0; i < n; i++ {
			tg := core.FreshDefaultTargetConfig()
			tg.MobType = mob
			ts = append(ts, tg)
		}
		return &proto.Encounter{Duration: dur, DurationVariation: 15, ExecuteProportion_20: 0.2, ExecuteProportion_35: 0.35, Targets: ts}
	}
	encs := []struct {
		name string
		e    *proto.Encounter
	}{
		{"ST 3min", mk(1, 180, proto.MobType_MobTypeUnknown)},
		{"ST 1min", mk(1, 60, proto.MobType_MobTypeUnknown)},
		{"ST 3min Dragonkin", mk(1, 180, proto.MobType_MobTypeDragonkin)},
		{"3 targets 3min", mk(3, 180, proto.MobType_MobTypeUnknown)},
	}
	for _, b := range builds {
		cfg := dpsWarriorSuite()
		cfg.GearSet = core.GetGearSet(g, b.gear)
		cfg.Talents = b.talents
		cfg.Rotation = core.GetAplRotation(a, b.apl)
		for _, e := range encs {
			player := core.WithSpec(&proto.Player{
				Class: cfg.Class, Race: cfg.Race, Equipment: cfg.GearSet.GearSet, Consumables: cfg.Consumables,
				Buffs: core.FullIndividualBuffs, TalentsString: cfg.Talents, Profession1: cfg.Profession1, Profession2: cfg.Profession2,
				Rotation: cfg.Rotation.Rotation,
			}, cfg.SpecOptions.SpecOptions)
			raid := core.SinglePlayerRaidProto(player, core.FullPartyBuffs, core.FullRaidBuffs, core.FullDebuffs)
			rsr := &proto.RaidSimRequest{Raid: raid, Encounter: e.e, SimOptions: &proto.SimOptions{Iterations: 4000, RandomSeed: 7}}
			res := core.RunRaidSim(rsr)
			if res.Error != nil {
				t.Fatalf("%s %s: %s", b.name, e.name, res.Error.Message)
			}
			pm := res.RaidMetrics.Parties[0].Players[0]
			total := 0.0
			for _, ac := range pm.Actions {
				for _, tgt := range ac.Targets {
					total += tgt.Damage
				}
			}
			share := func(id int32) float64 {
				s := 0.0
				for _, ac := range pm.Actions {
					if ac.Id.GetSpellId() == id {
						for _, tgt := range ac.Targets {
							s += tgt.Damage
						}
					}
				}
				return 100 * s / total
			}
			fmt.Printf("RESULT|%s|%s|%.1f|%.1f|MS%%=%.1f|SS%%=%.1f\n", b.name, e.name, pm.Dps.Avg, pm.Dps.Stdev, share(21553), share(1310222))
		}
	}
}
```

## Arms PvP talent variants (post-Dec 15, Destiny + Crusader, lvl 60 plate target 4000 armor, 4000 iters)
| Build | 3m | 30s | 15s |
|---|---|---|---|
| 35/16 Lingering Rage (timesaver) 02313213132215231-05500105 | 1002 | 1048 | 1050 |
| 35/16 Unbridled Wrath instead of LR | 1003 | 1048 | 1047 |
| 35/16 Imp Heroic Strike instead of Imp Hamstring | 1002 | 1049 | 1050 |
| 35/13/3 Iron Will (Blood Craze 2 instead of Enrage) | 1001 | 1042 | 1038 |
| 35/16 ladder-common (Booming Voice 5, Deflection 3, no Imp Charge) | 955 | 1003 | 1008 |
| 32/19 (no Imp Slam, no Imp Charge, +Blood Craze) | 924-926 | 973-980 | 981-985 |
| 35/16 without Spearing Strike | 950 | 994 | 997 |
Ladder data (timesaver, WOWF.IO) still pre-patch as of Dec 16.

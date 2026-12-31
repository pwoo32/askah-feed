package warlock

import (
	"encoding/json"
	"fmt"
	"os"
	"strconv"
	"testing"

	"github.com/wowsims/forever/sim/core"
	"github.com/wowsims/forever/sim/core/proto"
)

type job struct {
	Label, Build, Ctx string
	Items             [][3]int32 // id, suffix, enchant
}

func runJob(j job, iters int32) (float64, float64, *proto.PlayerStats, string) {
	b := core.GetTestBuildFromJSON(proto.Class_ClassWarlock, "../../ui/specs/warlock/dps/builds", j.Build, core.ItemFilter{}, nil, nil)
	eq := &proto.EquipmentSpec{}
	for _, it := range j.Items {
		eq.Items = append(eq.Items, &proto.ItemSpec{Id: it[0], RandomSuffix: it[1], Enchant: it[2]})
	}
	p := core.WithSpec(&proto.Player{Name: "x", Class: proto.Class_ClassWarlock, Race: proto.Race_RaceGnome, Equipment: eq,
		Consumables: b.Consumables, Buffs: b.IndividualBuffs, TalentsString: b.Talents, Profession1: b.Profession1, Profession2: b.Profession2,
		Rotation: b.Rotation.Rotation, DistanceFromTarget: 20, ReactionTimeMs: b.ReactionTimeMs, ChannelClipDelayMs: b.ChannelClipDelayMs}, b.SpecOptions.SpecOptions)
	tg := core.FreshDefaultTargetConfig()
	enc := &proto.Encounter{Duration: 180, DurationVariation: 15, ExecuteProportion_20: 0.2, ExecuteProportion_35: 0.35}
	raidB, partyB, deb := b.RaidBuffs, b.PartyBuffs, b.Debuffs
	if j.Ctx == "dungeon" { // five-man boss: level 61, 60 seconds, own buffs plus an Intellect and Fortitude buff, no flask or elixirs
		tg.Level = 61
		enc.Duration, enc.DurationVariation = 60, 15
		raidB = &proto.RaidBuffs{ArcaneIntellect: true, PowerWordFortitude: true}
		partyB, deb = &proto.PartyBuffs{}, &proto.Debuffs{}
		p.Buffs = &proto.IndividualBuffs{}
		p.Consumables = &proto.ConsumesSpec{}
	}
	enc.Targets = []*proto.Target{tg}
	raid := core.SinglePlayerRaidProto(p, partyB, raidB, deb)
	res := core.RunRaidSim(&proto.RaidSimRequest{Raid: raid, Encounter: enc, SimOptions: &proto.SimOptions{Iterations: iters, RandomSeed: 5}})
	if res.Error != nil {
		return 0, 0, nil, res.Error.Message
	}
	cs := core.ComputeStats(&proto.ComputeStatsRequest{Raid: raid, Encounter: enc})
	d := res.RaidMetrics.Parties[0].Players[0].Dps
	return d.Avg, d.Stdev, cs.RaidStats.Parties[0].Players[0], ""
}

func TestZZAsk(t *testing.T) {
	raw, _ := os.ReadFile(os.Getenv("JOBS"))
	var jobs []job
	if err := json.Unmarshal(raw, &jobs); err != nil {
		t.Fatal(err)
	}
	n, _ := strconv.Atoi(os.Getenv("ITERS"))
	shard, _ := strconv.Atoi(os.Getenv("SHARD"))
	of, _ := strconv.Atoi(os.Getenv("OF"))
	f, _ := os.Create(fmt.Sprintf("%s.%d", os.Getenv("OUT"), shard))
	defer f.Close()
	for i, j := range jobs {
		if i%of != shard {
			continue
		}
		func() {
			defer func() {
				if r := recover(); r != nil {
					fmt.Fprintf(f, "%s\tERR\t%v\n", j.Label, r)
				}
			}()
			d, sd, ps, e := runJob(j, int32(n))
			if e != "" {
				fmt.Fprintf(f, "%s\tERR\t%.200s\n", j.Label, e)
				return
			}
			hit, crit := ps.FinalStats.PseudoStats[proto.PseudoStat_PseudoStatSpellHitPercent], ps.FinalStats.PseudoStats[proto.PseudoStat_PseudoStatSpellCritPercent]
			fmt.Fprintf(f, "%s\t%.2f\t%.1f\t%.2f\t%.2f\n", j.Label, d, sd, hit, crit)
		}()
	}
}

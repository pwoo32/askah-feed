package dps

import (
	"encoding/json"
	"fmt"
	"os"
	"strconv"
	"testing"

	"github.com/wowsims/forever/sim/core"
	"github.com/wowsims/forever/sim/core/proto"
	"github.com/wowsims/forever/sim/core/stats"
)

const gs = "../../../ui/specs/warrior/dps/gear_sets"
const ap = "../../../ui/specs/warrior/dps/apls"

type prof struct {
	Name, Gear, Talents, Apl string
	PvP, DW                  bool
}

var profs = []prof{
	{"ARMS_PVE_user", "zz_user", DefaultArmsTalents, "arms", false, false},
	{"ARMS_PVE_prebis", "prebis_arms", DefaultArmsTalents, "arms", false, false},
	{"ARMS_PVE_bis", "bis_arms", DefaultArmsTalents, "arms", false, false},
	{"ARMS_PVP_user", "zz_user", "02313213132215231-05500105", "arms", true, false},
	{"ARMS_PVP_prebis", "prebis_arms", "02313213132215231-05500105", "arms", true, false},
	{"FURY_PVE_prebis", "prebis_fury", DefaultFuryTalents, "fury", false, true},
	{"FURY_PVE_bis", "bis_fury", DefaultFuryTalents, "fury", false, true},
	{"FURY2H_PVE_prebis", "prebis_fury_2h", DefaultFury2HTalents, "fury_2h", false, false},
	{"FURY2H_PVE_user", "zz_user", DefaultFury2HTalents, "fury_2h", false, false},
	{"FURY_PVP_prebis", "prebis_fury", DefaultFuryTalents, "fury", true, true},
	{"FURY2H_PVP_user", "zz_user", DefaultFury2HTalents, "fury_2h", true, false},
}

func iters() int32 {
	if n, err := strconv.Atoi(os.Getenv("ITERS")); err == nil {
		return int32(n)
	}
	return 3000
}

func mkRaid(p prof, bonus *proto.UnitStats) (*proto.Raid, *proto.Encounter) {
	player := &proto.Player{
		Name: "x", Class: proto.Class_ClassWarrior, Race: proto.Race_RaceGnome,
		Equipment:     core.GetGearSet(gs, p.Gear).GearSet,
		TalentsString: p.Talents, Rotation: core.GetAplRotation(ap, p.Apl).Rotation,
		Profession1: proto.Profession_Engineering, Profession2: proto.Profession_Mining,
		BonusStats: bonus,
	}
	player = core.WithSpec(player, DefaultOptions)
	tg := core.FreshDefaultTargetConfig()
	enc := &proto.Encounter{Duration: 180, DurationVariation: 15, ExecuteProportion_20: 0.2, ExecuteProportion_35: 0.35}
	var raid *proto.Raid
	if p.PvP {
		// lvl 60 plate player: no glancing (level 60), ~4000 armor (no sunder/FF/CoR), short fights, self buffs only
		tg.Level = 60
		tg.Stats = stats.Stats{stats.Armor: 4000}.ToProtoArray()
		tg.CanCrush = false
		enc.Duration, enc.DurationVariation = 30, 10
		player.Consumables = &proto.ConsumesSpec{}
		raid = core.SinglePlayerRaidProto(player, &proto.PartyBuffs{}, &proto.RaidBuffs{BattleShout: 1}, &proto.Debuffs{})
	} else {
		player.Consumables = DefaultConsumables
		player.Buffs = core.FullIndividualBuffs
		raid = core.SinglePlayerRaidProto(player, core.FullPartyBuffs, core.FullRaidBuffs, core.FullDebuffs)
	}
	enc.Targets = []*proto.Target{tg}
	return raid, enc
}

func TestZZWeights(t *testing.T) {
	only := os.Getenv("ONLY")
	out := map[string]map[string][2]float64{}
	weigh := []proto.Stat{proto.Stat_StatStrength, proto.Stat_StatAgility, proto.Stat_StatAttackPower,
		proto.Stat_StatHitRating, proto.Stat_StatCritRating, proto.Stat_StatHasteRating,
		proto.Stat_StatArmorPenetration, proto.Stat_StatExpertiseRating}
	for _, p := range profs {
		if only != "" && only != p.Name {
			continue
		}
		raid, enc := mkRaid(p, nil)
		ps := []proto.PseudoStat{proto.PseudoStat_PseudoStatMainHandDps, proto.PseudoStat_PseudoStatMainHandWeaponSkill}
		if p.DW {
			ps = append(ps, proto.PseudoStat_PseudoStatOffHandDps, proto.PseudoStat_PseudoStatOffHandWeaponSkill)
		}
		req := &proto.StatWeightsRequest{Raid: raid, Player: raid.Parties[0].Players[0], Encounter: enc,
			SimOptions:   &proto.SimOptions{Iterations: iters(), RandomSeed: 11},
			StatsToWeigh: weigh, PseudoStatsToWeigh: ps, EpReferenceStat: proto.Stat_StatStrength}
		res := core.StatWeights(req)
		if res.Error != nil {
			t.Fatalf("%s: %s", p.Name, res.Error.Message)
		}
		m := map[string][2]float64{}
		ref := res.Dps.Weights.Stats[proto.Stat_StatStrength]
		for _, s := range weigh {
			n := res.SampleCounts.Stats[s]
			if n < 1 {
				n = 1
			}
			_ = n
			m[stats.Stat(s).StatName()] = [2]float64{res.Dps.EpValues.Stats[s], res.Dps.EpValuesStdev.Stats[s]}
		}
		for _, s := range ps {
			m[s.String()] = [2]float64{res.Dps.EpValues.PseudoStats[s], res.Dps.EpValuesStdev.PseudoStats[s]}
		}
		m["_dpsPerStr"] = [2]float64{ref, 0}
		out[p.Name] = m
		fmt.Printf("DONE %s\n", p.Name)
	}
	b, _ := json.MarshalIndent(out, "", " ")
	os.WriteFile(os.Getenv("OUT"), b, 0644)
}

// DPS vs a stat offset (hit rating, weapon skill) on one profile.
func TestZZSweep(t *testing.T) {
	name := os.Getenv("ONLY")
	what := os.Getenv("STAT")
	var p prof
	for _, q := range profs {
		if q.Name == name {
			p = q
		}
	}
	out := map[string]float64{}
	{
		raid, enc := mkRaid(p, nil)
		cs := core.ComputeStats(&proto.ComputeStatsRequest{Raid: raid, Encounter: enc})
		ps := cs.RaidStats.Parties[0].Players[0]
		fs := ps.FinalStats
		out["_hitRating"] = fs.Stats[proto.Stat_StatHitRating]
		out["_meleeHitPct"] = fs.PseudoStats[proto.PseudoStat_PseudoStatMeleeHitPercent]
		out["_critRating"] = fs.Stats[proto.Stat_StatCritRating]
		out["_meleeCritPct"] = fs.PseudoStats[proto.PseudoStat_PseudoStatMeleeCritPercent]
		for _, w := range ps.WeaponSkills {
			out["_skill_"+w.Skill.String()] = float64(w.Value)
		}
	}
	for _, off := range []float64{-280, -240, -200, -150, -100, -60, -40, -30, -20, -10, -5, 0, 10, 20, 30, 40, 50, 60, 80, 100} {
		bonus := &proto.UnitStats{Stats: make([]float64, stats.ProtoStatsLen), PseudoStats: make([]float64, stats.PseudoStatsLen)}
		switch what {
		case "skill":
			if off > 20 {
				continue
			}
			bonus.PseudoStats[proto.PseudoStat_PseudoStatMainHandWeaponSkill] = off
		case "hit":
			if off < -60 || off == -280 || off == -240 || off == -200 {
				continue
			}
			bonus.Stats[proto.Stat_StatHitRating] = off
		case "crit":
			if off < -60 || off == -280 || off == -240 || off == -200 {
				continue
			}
			bonus.Stats[proto.Stat_StatCritRating] = off
		}
		raid, enc := mkRaid(p, bonus)
		res := core.RunRaidSim(&proto.RaidSimRequest{Raid: raid, Encounter: enc, SimOptions: &proto.SimOptions{Iterations: iters(), RandomSeed: 5}})
		if res.Error != nil {
			t.Fatal(res.Error.Message)
		}
		out[fmt.Sprint(off)] = res.RaidMetrics.Parties[0].Players[0].Dps.Avg
	}
	b, _ := json.MarshalIndent(out, "", " ")
	os.WriteFile(os.Getenv("OUT"), b, 0644)
}

func TestZZBase(t *testing.T) {
	out := map[string]map[string]float64{}
	for _, p := range profs {
		raid, enc := mkRaid(p, nil)
		res := core.RunRaidSim(&proto.RaidSimRequest{Raid: raid, Encounter: enc, SimOptions: &proto.SimOptions{Iterations: iters(), RandomSeed: 5}})
		if res.Error != nil {
			t.Fatal(res.Error.Message)
		}
		cs := core.ComputeStats(&proto.ComputeStatsRequest{Raid: raid, Encounter: enc})
		ps := cs.RaidStats.Parties[0].Players[0]
		m := map[string]float64{"dps": res.RaidMetrics.Parties[0].Players[0].Dps.Avg,
			"hitRating": ps.FinalStats.Stats[proto.Stat_StatHitRating],
			"hitPct":    ps.FinalStats.PseudoStats[proto.PseudoStat_PseudoStatMeleeHitPercent]}
		for _, w := range ps.WeaponSkills {
			m["skill_"+w.Skill.String()] = float64(w.Value)
		}
		out[p.Name] = m
	}
	b, _ := json.MarshalIndent(out, "", " ")
	os.WriteFile(os.Getenv("OUT"), b, 0644)
}

// SWAPS: JSON {"label": [[gearIndex, itemId], ...]}; prints DPS per label (and "base").
func TestZZSwaps(t *testing.T) {
	name := os.Getenv("ONLY")
	var p prof
	for _, q := range profs {
		if q.Name == name {
			p = q
		}
	}
	var swaps map[string][][2]int32
	json.Unmarshal([]byte(os.Getenv("SWAPS")), &swaps)
	swaps["base"] = nil
	out := map[string]float64{}
	for label, sw := range swaps {
		raid, enc := mkRaid(p, nil)
		eq := raid.Parties[0].Players[0].Equipment
		for _, s := range sw {
			eq.Items[s[0]] = &proto.ItemSpec{Id: s[1]}
		}
		res := core.RunRaidSim(&proto.RaidSimRequest{Raid: raid, Encounter: enc, SimOptions: &proto.SimOptions{Iterations: iters(), RandomSeed: 5}})
		if res.Error != nil {
			t.Fatal(label, res.Error.Message)
		}
		out[label] = res.RaidMetrics.Parties[0].Players[0].Dps.Avg
	}
	b, _ := json.MarshalIndent(out, "", " ")
	os.WriteFile(os.Getenv("OUT"), b, 0644)
}

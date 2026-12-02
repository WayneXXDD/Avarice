using Dalamud.Game.ClientState.JobGauge.Types;
using FFXIVClientStructs.FFXIV.Client.Game;

namespace Avarice.Positional;

internal static unsafe class ViperAnticipation
{
    private static readonly ViperHintRules Rules = new();
    internal static ViperHintSide Current { get; private set; }

    internal static void Reset()
    {
        Rules.Reset();
        Current = ViperHintSide.None;
    }

    // Observe once per framework update, even when the target changes or True North hides drawing.
    // No RSR/Wrath IPC and no extra packet hooks are used by this Viper path.
    internal static void Update()
    {
        var player = Svc.Objects.LocalPlayer;
        var profile = P?.currentProfile;
        if (player == null || player.ClassJob.RowId != 41 || Svc.ClientState.IsPvP ||
            profile == null || !profile.DrawingEnabled || !profile.EnableAnticipatedPie)
        { Reset(); return; }
        var manager = ActionManager.Instance();
        if (manager == null) { Reset(); return; }

        float hunters = 0, swift = 0;
        foreach (var status in player.StatusList)
        {
            if (status.StatusId == 3668) hunters = status.RemainingTime;
            else if (status.StatusId == 3669) swift = status.RemainingTime;
        }
        var gauge = Svc.Gauges.Get<VPRGauge>();
        Current = Rules.Resolve(player.Level, (byte)gauge.DreadCombo, gauge.AnguineTribute,
            manager->Combo.Action, manager->Combo.Timer, hunters, swift);
    }
}

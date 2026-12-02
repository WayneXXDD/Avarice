namespace Avarice.Positional;

internal enum ViperHintSide { None, Rear, Flank }

// Pure PvE state machine. DreadCombo: 1=Vicewinder, 2=Hunter's Coil used,
// 3=Swiftskin's Coil used. 4-6 are the AoE chain; later values are Reawaken.
internal sealed class ViperHintRules
{
    private byte previousDread = byte.MaxValue;
    private ViperHintSide firstCoil;

    internal void Reset() { previousDread = byte.MaxValue; firstCoil = ViperHintSide.None; }

    internal ViperHintSide Resolve(byte level, byte dread, byte tribute, uint comboAction,
        float comboTimer, float huntersInstinct, float swiftscaled)
    {
        if (level < 30 || tribute > 0 || dread > 3 || (dread != 0 && level < 65))
        { Reset(); return ViperHintSide.None; }

        if (dread == 1)
        {
            if (previousDread != 1 || firstCoil == ViperHintSide.None)
                firstCoil = Remaining(swiftscaled) <= Remaining(huntersInstinct)
                    ? ViperHintSide.Rear : ViperHintSide.Flank;
            previousDread = dread;
            return firstCoil;
        }

        previousDread = dread;
        firstCoil = ViperHintSide.None;
        if (dread == 2) return ViperHintSide.Rear;
        if (dread == 3) return ViperHintSide.Flank;

        if (!float.IsFinite(comboTimer) || comboTimer <= 0) return ViperHintSide.None;
        return comboAction switch
        {
            34608 => ViperHintSide.Flank, // Hunter's Sting: both finishers require flank
            34609 => ViperHintSide.Rear,  // Swiftskin's Sting: both finishers require rear
            _ => ViperHintSide.None,
        };
    }

    private static float Remaining(float value) => float.IsFinite(value) ? Math.Max(0, value) : 0;
}

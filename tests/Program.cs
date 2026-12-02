using Avarice.Positional;

int checks = 0;
void Equal(ViperHintSide actual, ViperHintSide expected, string message)
{ checks++; if (actual != expected) throw new Exception(message + ": " + actual + " != " + expected); }
foreach (byte level in new byte[] {30, 50, 64, 65, 80, 100})
foreach (var times in new[] {(0f,0f),(1f,30f),(30f,1f),(10f,10f)})
{
    var r = new ViperHintRules();
    Equal(r.Resolve(level,0,0,34608,20,times.Item1,times.Item2),ViperHintSide.Flank,"Hunter's Sting always continues at flank");
    Equal(r.Resolve(level,0,0,34609,20,times.Item1,times.Item2),ViperHintSide.Rear,"Swiftskin's Sting always continues at rear");
    Equal(r.Resolve(level,0,0,34608,0,times.Item1,times.Item2),ViperHintSide.None,"Expired base combo has no hint");
}
foreach (var c in new[] {
    (10f,20f,ViperHintSide.Flank),(20f,10f,ViperHintSide.Rear),(10f,10f,ViperHintSide.Rear),
    (0f,20f,ViperHintSide.Flank),(20f,0f,ViperHintSide.Rear),(0f,0f,ViperHintSide.Rear)})
{
    var r = new ViperHintRules();
    Equal(r.Resolve(100,1,0,34608,20,c.Item1,c.Item2),c.Item3,"Vicewinder prioritizes shorter buff; tie is rear");
    Equal(r.Resolve(100,1,0,34609,20,c.Item2,c.Item1),c.Item3,"First choice is stable while repositioning and normal combo cannot override it");
    Equal(r.Resolve(100,2,0,34608,20,1,30),ViperHintSide.Rear,"After actual Hunter's Coil the remaining skill is rear");
    Equal(r.Resolve(100,3,0,34609,20,30,1),ViperHintSide.Flank,"After actual Swiftskin's Coil the remaining skill is flank");
    Equal(r.Resolve(100,0,0,0,0,0,0),ViperHintSide.None,"Both Coils completed clears their hint");
    Equal(r.Resolve(100,1,0,0,0,1,30),ViperHintSide.Flank,"Next Vicewinder chooses afresh");
    r.Reset();
    Equal(r.Resolve(100,1,0,0,0,30,1),ViperHintSide.Rear,"Logout/profile/feature reset cannot keep old choice");
}
var state = new ViperHintRules();
Equal(state.Resolve(100,1,0,34609,20,1,30),ViperHintSide.Flank,"Recommend flank first");
Equal(state.Resolve(100,3,0,34609,20,1,30),ViperHintSide.Flank,"Player chose rear first: follow actual cast, leaving flank");
Equal(state.Resolve(100,0,0,34609,20,1,30),ViperHintSide.Rear,"Resume valid basic combo after Coil chain");
Equal(state.Resolve(100,0,0,34608,float.NaN,1,30),ViperHintSide.None,"Invalid combo timer is rejected");
Equal(state.Resolve(100,1,0,0,0,float.NaN,float.PositiveInfinity),ViperHintSide.Rear,"Invalid buff duration falls back safely");
foreach(byte dread in new byte[] {4,5,6,7,8,9,10,255})
    Equal(state.Resolve(100,dread,0,34608,20,1,30),ViperHintSide.None,"AoE/Reawaken states suppress positional suggestions");
Equal(state.Resolve(100,0,5,34608,20,1,30),ViperHintSide.None,"Anguine Tribute suppresses pending normal combo");
foreach(byte level in new byte[] {1,5,20,29})
    Equal(state.Resolve(level,0,0,34608,20,1,30),ViperHintSide.None,"Level sync cannot hint locked finishers");
foreach(byte level in new byte[] {30,50,64})
foreach(byte dread in new byte[] {1,2,3})
    Equal(state.Resolve(level,dread,0,34608,20,1,30),ViperHintSide.None,"Level sync cannot hint locked Coils");
Console.WriteLine($"Passed {checks} Viper branch, Coil choice, override, sequence, reset, expiry and level-sync checks.");

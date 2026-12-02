import subprocess, pathlib
base="b126379aa6958eded03d57a27c317dcd7d76ca93"
def git(*args): return subprocess.check_output(["git",*args])
allowed={"Avarice/Avarice.cs","Avarice/Util.cs","Avarice/Drawing/Functions.cs","Avarice/Avarice.csproj","Avarice/Avarice.json","Avarice/Positional/ViperHintRules.cs","Avarice/Positional/ViperAnticipation.cs"}
changed=set(git("diff","--name-only",base,"--","Avarice").decode().splitlines())
assert changed <= allowed, f"Unapproved runtime changes: {changed-allowed}"
for p in ["Avarice/Configuration","Avarice/ConfigurationWindow","Avarice/Memory.cs","Avarice/StaticData","Avarice/Data"]:
    assert not git("diff",base,"--",p), f"Original v13 behavior/config changed: {p}"
assert not pathlib.Path("Avarice/Positional/Anticipation.cs").exists()
assert not pathlib.Path("Avarice/Data/WrathComboWatcher.cs").exists()
old=git("show",base+":Avarice/Util.cs").decode("utf-8-sig")
new=pathlib.Path("Avarice/Util.cs").read_text("utf-8-sig")
assert old.split("public static bool IsVPRAnticipatedRear()")[0] == new.split("public static bool IsVPRAnticipatedRear()")[0]
old=git("show",base+":Avarice/Avarice.cs").decode("utf-8-sig")
new=pathlib.Path("Avarice/Avarice.cs").read_text("utf-8-sig")
assert new.replace("        ViperAnticipation.Update();\n","").replace("        ViperAnticipation.Reset();\n","") == old
f=pathlib.Path("Avarice/Drawing/Functions.cs").read_text("utf-8-sig")
start=f.index("        // Viper always resolves")
end=f.index("        if (P.currentProfile.UseRotationSolver",start)
old=git("show",base+":Avarice/Drawing/Functions.cs").decode("utf-8-sig")
assert f[:start]+f[end:] == old
assert "ClassJob.RowId == 41" in f[start:end] and "            return;" in f[start:end]
adapter=pathlib.Path("Avarice/Positional/ViperAnticipation.cs").read_text("utf-8")
assert "GetIpc" not in adapter and "ActionWatching" not in adapter and "HookFrom" not in adapter
old=git("show",base+":Avarice/Avarice.csproj").decode("utf-8-sig")
new=pathlib.Path("Avarice/Avarice.csproj").read_text("utf-8-sig")
assert new.replace("<Version>2.2.0.15</Version>","<Version>2.2.0.13</Version>") == old
print("Verified v2.2.0.13 UI/config/dependencies/other-job code, unchanged original packet handling, and Viper-before-RSR routing.")

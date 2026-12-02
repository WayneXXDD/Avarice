<div align="center">
  
<img src="Assets/avarice_icon.png" alt="Avarice IconUrl" width="15%">

# Avarice

Positional feedback with pixel perfect rear/flank tracking, range indicators, and more.

<br />

[![image](https://discordapp.com/api/guilds/1001823907193552978/embed.png?style=banner2)](https://discord.gg/Zzrcc8kmvy)

</div>

## Wayne Viper fix — 2.2.0.15

This build uses upstream **2.2.0.13** (b126379aa6958eded03d57a27c317dcd7d76ca93) as its source baseline. The higher package version permits a normal update; it does not adopt the 2.2.0.14 rewrite.

- Hunter's Sting continuations require flank; Swiftskin's Sting continuations require rear, independently of venom.
- Vicewinder hints use the native Viper gauge, before the normal combo and before optional RSR routing.
- The first Coil recommendation refreshes the shorter Hunter's Instinct / Swiftscaled buff. Ties keep the original rear-first preference. The recommendation stays stable until the actual first Coil; the remaining Coil then determines the next hint.
- Viper does not consume RSR or Wrath advice. Other jobs retain the 2.2.0.13 behavior.
- Existing configuration identity, schema, profiles, UI, fonts, colors, display conditions and True North hiding option are retained.
- Cloud checks verify the preserved baseline and deterministic Viper transitions. Game behavior and FPS require live verification.

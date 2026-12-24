# DERS HOOD — recon

PlaceId: 107245727865756 | GameId: 10788701309 | Creator: oi72m (User)
Name: DERS HOOD (Da Hood clone)

## Remotes (32 in ReplicatedStorage)

### Main channels
- RemoteEvent  ReplicatedStorage.MainRemotes.MainRemoteEvent
- RemoteEvent  ReplicatedStorage.Networking.Remotes.MainRemote
- RemoteEvent  ReplicatedStorage.Networking.Remotes.GenjutsuRemote
- RemoteFunction ReplicatedStorage.MainRemoteFunction
- RemoteFunction ReplicatedStorage.MainRemotes.InvokeServer

### Loadout / economy
- RemoteEvent  ReplicatedStorage.MainRemotes.Loadout
- RemoteFunction ReplicatedStorage.MainRemotes.LoadoutGet
- RemoteFunction ReplicatedStorage.Networking.Functions.SetBounty
- RemoteFunction ReplicatedStorage.SetBounty
- RemoteFunction ReplicatedStorage.ServerLocation
- RemoteEvent  ReplicatedStorage.Remotes.PurchasePrompt
- RemoteFunction ReplicatedStorage.Remotes.RollCrates
- RemoteEvent  ReplicatedStorage.Remotes.Belong
- RemoteEvent  ReplicatedStorage.Remotes.okok
- RemoteEvent  ReplicatedStorage.Remotes.PowerClient
- RemoteEvent  ReplicatedStorage.Remotes.GiftRobux

### Combat / VFX
- RemoteEvent  ReplicatedStorage.Assets.Other.AimVFX.Remotes.AimState
- RemoteEvent  ReplicatedStorage.Assets.Other.AimVFX.Remotes.Fire
- RemoteEvent  ReplicatedStorage.Assets.Other.AimVFX.Remotes.FireFX
- RemoteEvent  ReplicatedStorage.Assets.Other.AimVFX.RifleVisuals
- BindableEvent ReplicatedStorage.Assets.Other.AimVFX.RifleLocal
- RemoteFunction ReplicatedStorage.GreenLanternBazooka.Bazooka.Mouse
- RemoteEvent  ReplicatedStorage.GreenLanternBazooka.Bazooka.FireProjectile

### Misc / unknown
- RemoteEvent  ReplicatedStorage.MainRemotes.OpenCloud
- RemoteEvent  ReplicatedStorage.MainRemotes.Blacklistcrew
- RemoteEvent  ReplicatedStorage.MainRemotes.Hm
- RemoteEvent  ReplicatedStorage.FFF
- RemoteEvent  ReplicatedStorage.NightsStuff
- RemoteEvent  ReplicatedStorage.jujo
- RemoteEvent  ReplicatedStorage.894dc606-91a7-4309-8a20-27f66402954c
- RemoteFunction ReplicatedStorage.894dc606-91a7-4309-8a20-27f66402954c.__FUNCTION
- RemoteFunction ReplicatedStorage.RemoteFunction.RemoteFunction (module folder)
- UnreliableRemoteEvent x1 (in ReplicatedStorage tree)

## Layout notes
- No classic ReplicatedStorage.MainEvent — dispatch likely via MainRemotes.MainRemoteEvent / Networking.Remotes.MainRemote string methods (args not yet mapped).
- Weapons seen: TacticalShotgun, Revolver, Double-Barrel SG, Knife (+ Pizza, TipJar, Wallet tools).
- Key modules: MainModule, SkinModules, GunSoundPlay, Info, Firework.
- Values: MaxArmor/MaxBoxing/MaxMuscle caps, HouseRentValue, JailRadius, BattleRoyale flag.

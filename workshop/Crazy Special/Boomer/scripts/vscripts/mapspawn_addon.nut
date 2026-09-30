// Crazy Boomer early-map fallback loader.
// mapspawn_addon runs before some root systems are ready, so defer to worldspawn.
EntFire("worldspawn", "RunScriptFile", "kirin_crazyboomer_bootstrap", 0.35, null);

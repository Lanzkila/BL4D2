// ============================================================================
// Crazy Boomer compatibility entry
// Version 3.1.0
// Old loaders can keep IncludeScript("crazy_boomer_vslib").
// The real modular startup is owned by kirin_crazyboomer_bootstrap.nut.
// ============================================================================
try { IncludeScript("kirin_crazyboomer_bootstrap", getroottable()); }
catch (e) { printl("[Crazy Boomer] bootstrap include failed: " + e); }

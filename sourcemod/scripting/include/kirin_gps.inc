#if defined _kirin_gps_included
    #endinput
#endif

#define _kirin_gps_included

#define KIRIN_GPS_VERSION "1.0.0"

enum struct KirinGPSSettings
{
    bool Enabled;
    bool Ghost;
    bool Arrows;
    bool Beam;

    float BeamDuration;
}

void KirinGPS_DefaultSettings(KirinGPSSettings settings)
{
    settings.Enabled = false;

    // Ghost boleh ON sebagai visual waypoint.
    settings.Ghost = true;

    // Arrow dan beam sengaja OFF.
    settings.Arrows = false;
    settings.Beam = false;

    settings.BeamDuration = 4.0;
}

void KirinGPS_Start(
    int client,
    KirinGPSSettings settings
)
{
    settings.Enabled = true;

    if (settings.Beam)
    {
        KirinGPS_DrawPath(
            client,
            settings.BeamDuration
        );
    }
}

void KirinGPS_Stop(
    int client,
    KirinGPSSettings settings
)
{
    settings.Enabled = false;
}

void KirinGPS_DrawPath(
    int client,
    float duration
)
{
    if (duration <= 0.0)
        duration = 4.0;

    L4D_Path_To_Goal(
        client,
        duration,
        false,
        true
    );
}

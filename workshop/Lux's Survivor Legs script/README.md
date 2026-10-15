# Lux Survivor Legs — Body View from 2865107042.vpk

This folder now uses the original body position logic from the user-provided VPK.
In that version all survivors use LegsOffsetZ = -20.0; there is NO
CoachCameraSafeZ and NO FemaleTorsoOffsetZ.

Previous Coach-specific camera offsets and female torso offsets have been reverted.
The OffsetLegs function uses the single original LegsOffsetZ value.

The direct user-provided VPK contains SIX files including addonimage.jpg,
addoninfo.txt, legacy_lux_anims.txt, two main VScript sources and
director_base_addon.nut. The generated compatibility VPK retains all six
of these with the EXACT user-provided survivor legs and entity think source,
and replaces ONLY the bootstrap with the shared loader required for the
Kirin Survivor Ladder addon to run alongside Lux Legs.

The repository retains its shared bootstrap and uses the same original camera
offset logic, although it is not claimed to be a byte-for-byte repository copy
of the entire source archive.

Older EMS settings for CoachCameraSafeZ or FemaleTorsoOffsetZ are now ignored.
If needed, set LegsOffsetZ = -20.0 in
left4dead2/ems/survivor_legs/settings.cfg.

The compatibility VPK was checked for valid VPK v1 structure and CRC32;
actual L4D2 gameplay rendering has not been verified.
Original credits: Lux and Shadowysn.

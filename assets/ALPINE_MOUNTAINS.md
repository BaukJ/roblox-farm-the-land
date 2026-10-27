# Alpine mountain scenery

Source: [Mountain by Aerophagia](https://create.roblox.com/store/asset/11386636281/Mountain), a free Roblox Creator Store model acquired by BaukMaster on27 October2026.

Two inspected MeshParts with their SurfaceAppearance maps are retained in AlpineMountains.rbxmx. No scripts, packages, remote code, other models or plugins are included. Keep the original attribution and stock asset ID. Roblox hosts the meshes/textures under their existing asset IDs; no runtime InsertService/HTTP download is used.

Willow Spires and Snowcap Summit replace the eight plain distant wedges. They form two distinct silhouettes behind the village, with green foothills burying their flat bases. Approximately11,222 source triangles across two peaks, plus six simple ellipsoid foothills. Automatic render fidelity, no collision/query/touch or shadow casting; native streaming remains unchanged. Templates stay in ServerStorage, not ReplicatedStorage.

MountainScenery.Upgrade is repeat-safe. VillageDetails calls it for fresh worlds. Build.ps1 embeds the inspected templates and merges their serialized shared strings without referent collisions. tools/UpdateMountains.lua updates an existing editable map without regenerating shops, valley geometry or the camera.

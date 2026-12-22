# HarmonyForge / AG Hymns Dashboard Sync

Pont entre l’app **AG Hymns** et le dashboard web (`ag-hymns-dashboard`).

## Contenu

| Fichier | Rôle |
|---|---|
| `harmonyforge_sync_service.dart` | Cache disque versionné (`ag_hymns_export.json`) des cantiques synchronisés depuis Firestore |
| `harmonyforge_media_service.dart` | Téléchargement et cache local de l’audio (mp3) et des partitions (pdf / images) |

## Flux des paroles

1. **Cache disque** (`HarmonyForgeSyncService`) servi immédiatement au démarrage, avec rafraîchissement silencieux depuis Firestore (`ag_songs`).
2. **Pull-to-refresh** / bouton de mise à jour : récupère la dernière version depuis Firestore (`ag_songs`) et met à jour le cache local.
3. **Fallback hors ligne** : si aucun cache disque n’existe et que le réseau est indisponible au premier lancement, l’app charge `assets/ag_hymns.json`.

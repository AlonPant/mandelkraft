# Postmortem (postmortemkit) - kit 300/300, volet 3 lot 30, socle v6.0. Resume : post-mortem d'incident : chronologie, impact
- Persistance : sauve_etat/charge_etat atomiques (FNV-1a), export_etat/import_etat, purge_expirees, eviction a plafond, ttl, historique 32
- Tests : self_test (6 points), banc 6 fonctions test_*

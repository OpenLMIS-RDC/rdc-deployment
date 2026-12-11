-- =============================================================================
-- Point OpenLMIS dashboard reports at the reporting-stack embedded dashboards.
-- =============================================================================
-- Applied to the source database by deploy-remote.sh on every deploy, after the
-- report service has added report.dashboard_reports.embeddeduuid (rdc-reports
-- 1.3.0). Idempotent. Rows are keyed by id, which is the same on prod and on a
-- UAT restored from the prod snapshot.
--
-- KEEP IN SYNC with superset/assets/embedded.yaml in OpenLMIS-RDC/rdc-reporting.
-- Only embeddeduuid is set: `enabled` stays as each environment has it (the
-- core English dashboards are disabled on prod).
-- =============================================================================

UPDATE report.dashboard_reports r
SET embeddeduuid = m.embeddeduuid
FROM (VALUES
  -- DRC dashboards (rdc-reporting)
  ('2ce38c9b-1dfc-440e-bc97-82644fff645d'::uuid, '3be39da2-6dbc-4f11-b293-24ea5de79c70'), -- Suivi journalier des stocks -> rapport_stock_rdc
  ('d792b514-d1db-428b-a189-6ce065149931'::uuid, '6904a35a-b1a2-431a-a2af-310d831c697b'), -- Suivi mensuel des stocks    -> rapport_stock_superset
  ('2d8deb49-7d8f-4df1-9c2c-5a8614ce433b'::uuid, '4368c095-7456-4631-9bd4-556912e30cbd'), -- Suivi des commandes         -> gestion_des_commandes
  -- Core dashboards (openlmis-reporting) replacing the legacy English ones
  ('824376c3-859a-44b4-9a22-cd818cb9a0b6'::uuid, '09b8733d-8b51-4086-8a4a-552832a608af'), -- Reporting rate and timeliness -> olmis-reporting-rate
  ('bf749b36-eb1b-4e8f-a8b4-323c75e1e62b'::uuid, 'e13d3052-4007-41a3-b710-6c6164eed548'), -- Stock status   -> olmis-stock-status
  ('aec75a9f-2143-4ea4-be85-7ca489d33f05'::uuid, '5bedda81-31cf-4d02-94dd-f3b4e2f09602'), -- Stockouts      -> olmis-stockouts
  ('ea988f1f-2650-47eb-a3df-790a07395626'::uuid, '277d744b-3139-4925-b2a0-357248cb1ca5'), -- Consumption    -> olmis-consumption
  ('1056f357-bc00-403e-8993-5142eb283734'::uuid, '186b49c9-48ff-40f2-9987-7541b6c19ea0'), -- Orders         -> olmis-orders
  ('8c578bf1-ac36-488c-8146-b7aa59e44d2c'::uuid, '6932d394-3664-49cc-af5d-392b50189bb1'), -- Adjustments    -> olmis-adjustments
  ('0048b66b-5cba-48bb-8fd8-90e76a991e9d'::uuid, '27fe38a1-cf8c-48e4-ad69-7d841493d969')  -- Administrative -> olmis-facilities
) AS m(id, embeddeduuid)
WHERE r.id = m.id
  AND r.embeddeduuid IS DISTINCT FROM m.embeddeduuid;

SELECT name, enabled, embeddeduuid FROM report.dashboard_reports ORDER BY name;

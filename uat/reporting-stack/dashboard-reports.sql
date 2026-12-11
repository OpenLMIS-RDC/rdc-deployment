-- =============================================================================
-- Point OpenLMIS dashboard reports at the reporting-stack embedded dashboards.
-- =============================================================================
-- Applied to the source database by deploy-remote.sh on every deploy, after the
-- report service has added report.dashboard_reports.embeddeduuid (rdc-reports
-- 1.3.0). Idempotent.
--
-- Rows are matched by the dashboard slug at the end of their legacy Superset
-- URL (.../superset/dashboard/<slug>), not by id: row ids differ between prod
-- and UAT's own data, while the slugs are the same everywhere (only the host
-- part of the URL changes). Rows without a Superset URL (e.g. the Power BI
-- wrapper) are left alone. Only embeddeduuid is set; `enabled` stays as each
-- environment has it.
--
-- KEEP IN SYNC with superset/assets/embedded.yaml in OpenLMIS-RDC/rdc-reporting.
-- =============================================================================

UPDATE report.dashboard_reports r
SET embeddeduuid = m.embeddeduuid
FROM (VALUES
  -- DRC dashboards (rdc-reporting)
  ('rapport_stock_rdc',             '3be39da2-6dbc-4f11-b293-24ea5de79c70'), -- Suivi journalier des stocks
  ('rapport_stock_superset',        '6904a35a-b1a2-431a-a2af-310d831c697b'), -- Suivi mensuel des stocks
  ('gestion_des_commandes',         '4368c095-7456-4631-9bd4-556912e30cbd'), -- Suivi des commandes
  -- Core dashboards (openlmis-reporting) replacing the legacy English ones
  ('reporting_rate_and_timeliness', '09b8733d-8b51-4086-8a4a-552832a608af'), -- -> olmis-reporting-rate
  ('stock_status',                  'e13d3052-4007-41a3-b710-6c6164eed548'), -- -> olmis-stock-status
  ('stockouts',                     '5bedda81-31cf-4d02-94dd-f3b4e2f09602'), -- -> olmis-stockouts
  ('consumption',                   '277d744b-3139-4925-b2a0-357248cb1ca5'), -- -> olmis-consumption
  ('orders',                        '186b49c9-48ff-40f2-9987-7541b6c19ea0'), -- -> olmis-orders
  ('adjustments',                   '6932d394-3664-49cc-af5d-392b50189bb1'), -- -> olmis-adjustments
  ('administrative',                '27fe38a1-cf8c-48e4-ad69-7d841493d969')  -- -> olmis-facilities
) AS m(slug, embeddeduuid)
WHERE substring(r.url FROM '/superset/dashboard/([^/?#]+)/?$') = m.slug
  AND r.embeddeduuid IS DISTINCT FROM m.embeddeduuid;

SELECT name, enabled, embeddeduuid FROM report.dashboard_reports ORDER BY enabled DESC, name;

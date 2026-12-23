SELECT a.*, b.*
FROM (
  SELECT
    ROUND(COALESCE(AVG(CASE WHEN t > nu - 86400 THEN d END), 0) / 60.0, 1) AS medel_min_24h,
    COUNT(CASE WHEN t > nu - 86400 THEN 1 END) AS antal_24h,
    SUM(CASE WHEN t > nu - 86400 THEN d END) AS tid_24h,
    AVG(CASE WHEN t > nu - 86400 THEN d END) AS medel_24h,
    MAX(CASE WHEN t > nu - 86400 THEN d END) AS langsta_24h,
    MIN(CASE WHEN t > nu - 86400 THEN d END) AS kortaste_24h,
    COUNT(CASE WHEN t > nu - 345600 THEN 1 END) AS antal_96h,
    SUM(CASE WHEN t > nu - 345600 THEN d END) AS tid_96h,
    AVG(CASE WHEN t > nu - 345600 THEN d END) AS medel_96h,
    MAX(CASE WHEN t > nu - 345600 THEN d END) AS langsta_96h,
    MIN(CASE WHEN t > nu - 345600 THEN d END) AS kortaste_96h,
    MAX(CASE WHEN nr <= 5 THEN d END) AS langsta_5,
    MAX(CASE WHEN nr = 1 THEN t END) AS senast_start,
    MAX(CASE WHEN nr = 1 THEN d END) AS senast_tid,
    SUM(MAX(0, t + d - MAX(t, nu - 3600))) AS varme_1h
  FROM (
    SELECT t, nu, COALESCE(t2, nu) - t AS d, ROW_NUMBER() OVER (ORDER BY t DESC) AS nr
    FROM (
      SELECT state, t, nu, fore,
        LEAD(t) OVER (ORDER BY t) AS t2,
        LEAD(state) OVER (ORDER BY t) AS efter
      FROM (
        SELECT s.state, s.last_updated_ts AS t,
          LAG(s.state) OVER (ORDER BY s.last_updated_ts) AS fore,
          CAST(strftime('%s', 'now') AS REAL) AS nu
        FROM states s JOIN states_meta m ON s.metadata_id = m.metadata_id
        WHERE m.entity_id = 'binary_sensor.fjallenspa_heating'
          AND s.state IN ('on', 'off')
      )
      WHERE fore IS NULL OR fore <> state
    )
    WHERE state = 'on' AND fore = 'off' AND (efter IS NULL OR efter = 'off')
  )
) a, (
  SELECT
    SUM(CASE WHEN v <= mal - 1 THEN MAX(0, t2 - MAX(t, nu - 86400)) ELSE 0 END) AS kallt_24h,
    SUM(CASE WHEN v <= mal - 1 THEN MAX(0, t2 - MAX(t, nu - 345600)) ELSE 0 END) AS kallt_96h,
    MAX(nu) - COALESCE(MAX(CASE WHEN v > mal - 1 THEN t2 END), MIN(t)) AS kallt_i_rad,
    MAX(CASE WHEN t <= nu - 10800 AND t2 > nu - 10800 THEN v END) AS temp_3h,
    MAX(CASE WHEN t <= nu - 3600 AND t2 > nu - 3600 THEN v END) AS temp_1h
  FROM (
    SELECT t, nu, v, mal, COALESCE(LEAD(t) OVER (ORDER BY t), nu) AS t2
    FROM (
      SELECT s.last_updated_ts AS t,
        CASE WHEN s.state GLOB '[0-9]*' THEN CAST(s.state AS REAL) END AS v,
        CAST(strftime('%s', 'now') AS REAL) AS nu,
        COALESCE(
          (SELECT CAST(g.state AS REAL)
           FROM states g JOIN states_meta n ON g.metadata_id = n.metadata_id
           WHERE n.entity_id = 'sensor.fjallenspa_real_target_temperature'
             AND g.state GLOB '[0-9]*' AND g.last_updated_ts <= s.last_updated_ts
           ORDER BY g.last_updated_ts DESC LIMIT 1),
          (SELECT CAST(g.state AS REAL)
           FROM states g JOIN states_meta n ON g.metadata_id = n.metadata_id
           WHERE n.entity_id = 'sensor.fjallenspa_real_target_temperature'
             AND g.state GLOB '[0-9]*'
           ORDER BY g.last_updated_ts LIMIT 1)
        ) AS mal
      FROM states s JOIN states_meta m ON s.metadata_id = m.metadata_id
      WHERE m.entity_id = 'sensor.fjallenspa_current_temperature'
    )
  )
) b

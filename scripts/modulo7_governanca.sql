-- Módulo 7: Governança (tags, permissões)
-- Notas do plano Free:
--  - Tags: gravadas via ALTER TABLE SET TAGS, visíveis no Catalog Explorer (UI)
--  - GRANT para grupo 'users' falha (grupos não sincronizados no metastore Free);
--    grants individuais funcionam
--  - Lineage: information_schema.table_lineage não existe no Free; ver UI

-- Tags
ALTER TABLE workspace.pib.pib_ouro_municipios
  SET TAGS ('layer' = 'gold', 'fonte' = 'ibge_sidra');

-- Permissões (o dono já tem tudo; isto é para outros usuários)
GRANT SELECT ON TABLE workspace.pib.pib_ouro_municipios TO `rafagoesdream@gmail.com`;

-- Ver permissões
SHOW GRANTS ON TABLE workspace.pib.pib_ouro_municipios;

-- Ver comentários do catálogo
SELECT table_name, comment
FROM workspace.information_schema.tables
WHERE table_schema = 'pib';

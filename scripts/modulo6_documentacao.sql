-- Módulo 6: Documentação do catálogo (versão gratuita)
-- NOTA: ai_comment_on / ai_query exigem Foundation Model APIs (não disponíveis
-- no plano Free). A alternativa é documentar via SQL (ou gerar as descrições
-- com IA externa, como foi feito aqui).

COMMENT ON TABLE workspace.pib.pib_ouro_municipios
  IS 'PIB e VAB por setor de cada municipio (2010-2021), mil reais. Fonte: IBGE/SIDRA 5938.';
COMMENT ON TABLE workspace.pib.pib_per_capita_ouro
  IS 'PIB per capita por municipio (join PIB x populacao, IBGE).';
COMMENT ON TABLE workspace.pib.pib_silver
  IS 'Camada silver: PIB municipal limpo e tipado.';
COMMENT ON TABLE workspace.pib.populacao_silver
  IS 'Camada silver: populacao residente estimada por municipio.';

-- Consultar comentários
SELECT table_name, comment
FROM workspace.information_schema.tables
WHERE table_schema = 'pib'
ORDER BY table_name;

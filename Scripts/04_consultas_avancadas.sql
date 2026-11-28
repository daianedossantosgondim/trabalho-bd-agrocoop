-- =====================================================================
-- TRABALHO TÉCNICO DE BANCO DE DADOS - UNIPAM
-- Sistema: AgroCoop - Gestão de Cooperativa Agrícola
-- Aluna: Daiane dos Santos Gondim - RA 26002311
-- Arquivo: 04_consultas_avancadas.sql
-- Descrição: 8 consultas SQL avançadas com JOIN, GROUP BY e ORDER BY,
--            cada uma com objetivo, explicação e análise de performance.
-- =====================================================================

USE agrocoop;

-- ---------------------------------------------------------------------
-- C1 - Ranking de produção entregue por cooperado na safra 2024/2025
-- Objetivo: identificar os maiores fornecedores de grãos da cooperativa.
-- Junta recebimento, cooperado e safra; agrupa por cooperado e ordena
-- pelo total de sacas (peso / 60 kg) em ordem decrescente.
-- Performance: o filtro usa safra.descricao (índice UNIQUE) e o JOIN usa
-- recebimento.id_safra e id_cooperado (índices criados pelas FKs). Com
-- grande volume, um índice composto (id_safra, id_cooperado, peso_kg) em
-- recebimento permitiria resolver a consulta só pelo índice (covering index).
-- ---------------------------------------------------------------------
SELECT co.nome                           AS cooperado,
       COUNT(r.id_recebimento)           AS entregas,
       ROUND(SUM(r.peso_kg) / 60, 1)     AS total_sacas
  FROM recebimento r
  JOIN cooperado co ON co.id_cooperado = r.id_cooperado
  JOIN safra s      ON s.id_safra      = r.id_safra
 WHERE s.descricao = '2024/2025'
 GROUP BY co.id_cooperado, co.nome
 ORDER BY total_sacas DESC;

-- ---------------------------------------------------------------------
-- C2 - Produtividade média (kg/ha) por cultura e tipo de solo
-- Objetivo: apoiar o agrônomo a indicar a melhor cultura para cada solo.
-- Encadeia colheita -> plantio -> talhão -> cultura (4 tabelas) e divide a
-- produção pela área do talhão.
-- Performance: todos os JOINs usam PK/FK indexadas. O cálculo é feito por
-- linha antes do agrupamento; em bases grandes, uma view materializada
-- (tabela de resumo atualizada por evento) evitaria recalcular sempre.
-- ---------------------------------------------------------------------
SELECT cu.nome                                         AS cultura,
       t.tipo_solo,
       COUNT(*)                                        AS colheitas,
       ROUND(AVG(ch.quantidade_kg / t.area_ha), 0)     AS produtividade_kg_ha,
       ROUND(AVG(ch.quantidade_kg / t.area_ha) / 60, 1) AS sacas_por_ha
  FROM colheita ch
  JOIN plantio p  ON p.id_plantio  = ch.id_plantio
  JOIN talhao t   ON t.id_talhao   = p.id_talhao
  JOIN cultura cu ON cu.id_cultura = p.id_cultura
 GROUP BY cu.nome, t.tipo_solo
 ORDER BY cu.nome, produtividade_kg_ha DESC;

-- ---------------------------------------------------------------------
-- C3 - Ocupação de cada armazém (percentual da capacidade utilizada)
-- Objetivo: saber onde ainda há espaço para receber a próxima carga.
-- LEFT JOIN garante que armazéns sem nenhum recebimento também apareçam.
-- Performance: usa o índice da FK recebimento.id_armazem. A tabela armazem
-- é pequena; o custo está em somar recebimento, que cresce rápido. Uma
-- coluna "saldo_kg" mantida por trigger tornaria a leitura instantânea.
-- ---------------------------------------------------------------------
SELECT a.nome                                               AS armazem,
       m.nome                                               AS municipio,
       a.capacidade_kg,
       COALESCE(SUM(r.peso_kg), 0)                          AS ocupado_kg,
       ROUND(COALESCE(SUM(r.peso_kg), 0) / a.capacidade_kg * 100, 2) AS ocupacao_pct
  FROM armazem a
  JOIN municipio m        ON m.id_municipio = a.id_municipio
  LEFT JOIN recebimento r ON r.id_armazem   = a.id_armazem
 GROUP BY a.id_armazem, a.nome, m.nome, a.capacidade_kg
 ORDER BY ocupacao_pct DESC;

-- ---------------------------------------------------------------------
-- C4 - Desconto médio aplicado por cultura (qualidade x pagamento)
-- Objetivo: mostrar quanto a umidade/impureza reduzem o valor pago.
-- Compara o valor bruto (peso x preço vigente) com o valor efetivamente pago.
-- Usa subconsulta correlacionada para buscar o preço vigente na data.
-- Performance: a subconsulta roda uma vez por recebimento e se beneficia
-- do índice idx_preco_cultura_data (id_cultura, data_vigencia DESC), que
-- transforma a busca do preço em uma leitura direta no índice.
-- ---------------------------------------------------------------------
SELECT cu.nome                                      AS cultura,
       COUNT(*)                                     AS pagamentos,
       ROUND(AVG(aq.umidade_pct), 2)                AS umidade_media,
       ROUND(SUM(r.peso_kg / 60 *
             (SELECT pc.valor_saca FROM preco_cultura pc
               WHERE pc.id_cultura = r.id_cultura
                 AND pc.data_vigencia <= DATE(r.data_hora)
               ORDER BY pc.data_vigencia DESC LIMIT 1)), 2) AS valor_bruto,
       SUM(pg.valor)                                AS valor_pago,
       ROUND(100 - SUM(pg.valor) / SUM(r.peso_kg / 60 *
             (SELECT pc.valor_saca FROM preco_cultura pc
               WHERE pc.id_cultura = r.id_cultura
                 AND pc.data_vigencia <= DATE(r.data_hora)
               ORDER BY pc.data_vigencia DESC LIMIT 1)) * 100, 2) AS desconto_pct
  FROM pagamento pg
  JOIN recebimento r        ON r.id_recebimento  = pg.id_recebimento
  JOIN analise_qualidade aq ON aq.id_recebimento = r.id_recebimento
  JOIN cultura cu           ON cu.id_cultura     = r.id_cultura
 GROUP BY cu.nome
 ORDER BY desconto_pct DESC;

-- ---------------------------------------------------------------------
-- C5 - Faturamento da loja de insumos por categoria e fornecedor
-- Objetivo: mostrar quais categorias e fornecedores mais vendem.
-- Considera apenas pedidos FATURADOS (exclui abertos e cancelados).
-- Performance: o filtro por status não tem índice próprio; como há poucos
-- status distintos, um índice em pedido_insumo(status) só compensa com
-- muitos registros. Os JOINs usam as FKs indexadas de item_pedido e insumo.
-- ---------------------------------------------------------------------
SELECT ci.nome                                       AS categoria,
       f.razao_social                                AS fornecedor,
       COUNT(DISTINCT pi.id_pedido)                  AS pedidos,
       SUM(ip.quantidade * ip.preco_unitario)        AS faturamento
  FROM item_pedido ip
  JOIN pedido_insumo pi    ON pi.id_pedido     = ip.id_pedido
  JOIN insumo i            ON i.id_insumo      = ip.id_insumo
  JOIN categoria_insumo ci ON ci.id_categoria  = i.id_categoria
  JOIN fornecedor f        ON f.id_fornecedor  = i.id_fornecedor
 WHERE pi.status = 'FATURADO'
 GROUP BY ci.nome, f.razao_social
 ORDER BY faturamento DESC;

-- ---------------------------------------------------------------------
-- C6 - Atendimentos técnicos por profissional, com insumos recomendados
-- Objetivo: medir a carga de trabalho da assistência técnica.
-- LEFT JOIN em recomendacao_tecnica conta também visitas sem recomendação.
-- HAVING filtra apenas profissionais com pelo menos 2 visitas.
-- Performance: visita_tecnica.id_funcionario é FK indexada. Para relatórios
-- por período, um índice composto (id_funcionario, data_visita) evitaria
-- varrer todas as visitas do profissional.
-- ---------------------------------------------------------------------
SELECT f.nome                                  AS profissional,
       c.nome                                  AS cargo,
       COUNT(DISTINCT v.id_visita)             AS visitas,
       COUNT(DISTINCT v.id_propriedade)        AS propriedades_atendidas,
       COUNT(rt.id_recomendacao)               AS recomendacoes
  FROM funcionario f
  JOIN cargo c                    ON c.id_cargo = f.id_cargo
  JOIN visita_tecnica v           ON v.id_funcionario = f.id_funcionario
  LEFT JOIN recomendacao_tecnica rt ON rt.id_visita = v.id_visita
 GROUP BY f.id_funcionario, f.nome, c.nome
HAVING visitas >= 2
 ORDER BY visitas DESC, recomendacoes DESC;

-- ---------------------------------------------------------------------
-- C7 - Uso e receita das máquinas (horas agendadas e valor gerado)
-- Objetivo: avaliar quais máquinas dão mais retorno à cooperativa.
-- Ignora agendamentos cancelados; calcula horas com TIMESTAMPDIFF.
-- Performance: o índice idx_agend_maquina_periodo (id_maquina, data_inicio,
-- data_fim) atende tanto ao JOIN quanto a filtros por período.
-- ---------------------------------------------------------------------
SELECT mq.descricao                                                    AS maquina,
       mq.tipo,
       COUNT(ag.id_agendamento)                                        AS agendamentos,
       COALESCE(SUM(TIMESTAMPDIFF(HOUR, ag.data_inicio, ag.data_fim)), 0) AS horas,
       COALESCE(SUM(TIMESTAMPDIFF(HOUR, ag.data_inicio, ag.data_fim)), 0) * mq.valor_hora AS receita_prevista
  FROM maquina mq
  LEFT JOIN agendamento_maquina ag
         ON ag.id_maquina = mq.id_maquina AND ag.status <> 'CANCELADO'
 GROUP BY mq.id_maquina, mq.descricao, mq.tipo, mq.valor_hora
 ORDER BY receita_prevista DESC;

-- ---------------------------------------------------------------------
-- C8 - Situação financeira consolidada de cada cooperado
-- Objetivo: em uma só linha, quanto o cooperado integralizou em cotas,
-- recebeu pela produção e gastou em insumos (saldo com a cooperativa).
-- Usa tabelas derivadas (subconsultas no FROM) para agregar cada fonte
-- separadamente e só depois juntar - evita a multiplicação de linhas que
-- ocorreria juntando cotas, pagamentos e pedidos diretamente.
-- Performance: cada derivada usa a FK id_cooperado indexada. Esta é a
-- consulta mais pesada do conjunto; em produção seria candidata a uma
-- VIEW ou a uma tabela de resumo atualizada periodicamente.
-- ---------------------------------------------------------------------
SELECT co.nome,
       co.status,
       COALESCE(ct.total_cotas, 0)    AS cotas_integralizadas,
       COALESCE(pg.total_pago, 0)     AS recebido_producao,
       COALESCE(ins.total_compras, 0) AS compras_insumos,
       COALESCE(pg.total_pago, 0) - COALESCE(ins.total_compras, 0) AS saldo_operacional
  FROM cooperado co
  LEFT JOIN (SELECT id_cooperado, SUM(valor) AS total_cotas
               FROM cota_capital GROUP BY id_cooperado) ct
         ON ct.id_cooperado = co.id_cooperado
  LEFT JOIN (SELECT r.id_cooperado, SUM(p.valor) AS total_pago
               FROM pagamento p JOIN recebimento r ON r.id_recebimento = p.id_recebimento
              GROUP BY r.id_cooperado) pg
         ON pg.id_cooperado = co.id_cooperado
  LEFT JOIN (SELECT pi.id_cooperado, SUM(ip.quantidade * ip.preco_unitario) AS total_compras
               FROM pedido_insumo pi JOIN item_pedido ip ON ip.id_pedido = pi.id_pedido
              WHERE pi.status = 'FATURADO'
              GROUP BY pi.id_cooperado) ins
         ON ins.id_cooperado = co.id_cooperado
 ORDER BY saldo_operacional DESC;

-- ---------------------------------------------------------------------
-- Exemplo de análise de performance com EXPLAIN (consulta C1)
-- Resultado obtido nos testes: safra resolvida por 'const' (índice UNIQUE de
-- descricao) e recebimento por 'ref' nos índices das FKs. Cooperado aparece
-- como 'ALL' porque tem só 15 linhas e o otimizador prefere varrê-la; com
-- milhares de cooperados o plano passa a usar a PK (eq_ref).
-- ---------------------------------------------------------------------
EXPLAIN
SELECT co.nome, SUM(r.peso_kg)
  FROM recebimento r
  JOIN cooperado co ON co.id_cooperado = r.id_cooperado
  JOIN safra s      ON s.id_safra      = r.id_safra
 WHERE s.descricao = '2024/2025'
 GROUP BY co.id_cooperado, co.nome;

-- Uso da stored procedure de extrato (extra)
CALL sp_extrato_cooperado(1, 2);

-- Fim das consultas

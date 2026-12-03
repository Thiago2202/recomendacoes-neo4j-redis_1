// Amigos de amigos de Ana que compraram BER-001.
MATCH (origem:Usuario {id: 'u1'})-[:AMIGO_DE]-(contato:Usuario)
      -[:AMIGO_DE]-(candidato:Usuario)-[:COMPROU]->(produto:Produto {id: 'BER-001'})
WHERE candidato <> origem
  AND NOT EXISTS {
    MATCH (origem)-[:AMIGO_DE]-(candidato)
  }
RETURN candidato.id AS usuario_id,
       candidato.nome AS usuario,
       produto.id AS produto_id,
       count(DISTINCT contato) AS amigos_em_comum
ORDER BY amigos_em_comum DESC, usuario_id;

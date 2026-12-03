// Sugere produtos de pessoas que compraram pelo menos um produto em comum com Ana.
MATCH (origem:Usuario {id: 'u1'})-[:COMPROU]->(emComum:Produto)
      <-[:COMPROU]-(vizinho:Usuario)
WHERE vizinho <> origem
WITH DISTINCT origem, vizinho
MATCH (vizinho)-[:COMPROU]->(sugestao:Produto)
WHERE NOT EXISTS {
  MATCH (origem)-[:COMPROU]->(sugestao)
}
RETURN sugestao.id AS produto_id,
       sugestao.nome AS produto,
       count(DISTINCT vizinho) AS compradores
ORDER BY compradores DESC, produto_id;

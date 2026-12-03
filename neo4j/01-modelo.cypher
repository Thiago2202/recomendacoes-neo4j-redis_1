// Identificadores únicos permitem carregar os mesmos exemplos mais de uma vez.
CREATE CONSTRAINT usuario_id_unico IF NOT EXISTS
FOR (usuario:Usuario) REQUIRE usuario.id IS UNIQUE;

CREATE CONSTRAINT produto_id_unico IF NOT EXISTS
FOR (produto:Produto) REQUIRE produto.id IS UNIQUE;

UNWIND [
  {id: 'u1', nome: 'Ana'},
  {id: 'u2', nome: 'Bruno'},
  {id: 'u3', nome: 'Carla'},
  {id: 'u4', nome: 'Diego'},
  {id: 'u5', nome: 'Elisa'},
  {id: 'u6', nome: 'Felipe'},
  {id: 'u7', nome: 'Gabriela'}
] AS registro
MERGE (usuario:Usuario {id: registro.id})
ON CREATE SET usuario.nome = registro.nome;

UNWIND [
  {id: 'CAM-001', nome: 'Camiseta esportiva'},
  {id: 'BER-001', nome: 'Bermuda de corrida'},
  {id: 'BLU-001', nome: 'Blusão corta-vento'},
  {id: 'MEI-001', nome: 'Meias esportivas'}
] AS registro
MERGE (produto:Produto {id: registro.id})
ON CREATE SET produto.nome = registro.nome;

// Cada amizade é gravada uma vez, com o menor ID na origem da aresta.
UNWIND [
  ['u1', 'u2'], ['u1', 'u3'], ['u2', 'u3'], ['u2', 'u4'],
  ['u3', 'u4'], ['u3', 'u5'], ['u5', 'u7']
] AS par
MATCH (primeiro:Usuario {id: par[0]}), (segundo:Usuario {id: par[1]})
MERGE (primeiro)-[:AMIGO_DE]->(segundo);

UNWIND [
  ['u1', 'CAM-001'],
  ['u2', 'CAM-001'], ['u2', 'BER-001'],
  ['u3', 'BER-001'],
  ['u4', 'CAM-001'], ['u4', 'BER-001'], ['u4', 'BLU-001'],
  ['u5', 'CAM-001'], ['u5', 'BER-001'], ['u5', 'BLU-001'], ['u5', 'MEI-001'],
  ['u6', 'BER-001'], ['u6', 'MEI-001'],
  ['u7', 'BER-001']
] AS compra
MATCH (usuario:Usuario {id: compra[0]}), (produto:Produto {id: compra[1]})
MERGE (usuario)-[:COMPROU]->(produto);

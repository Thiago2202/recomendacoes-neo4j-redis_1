# Recomendações com Neo4j e carrinho com Redis

Entregável de Modelagem de Banco de Dados das semanas 09 e 12. O projeto usa dados fictícios de uma loja esportiva e inclui scripts para `cypher-shell` e `redis-cli`.

## Grafo de recomendações

- `Usuario` e `Produto` são os tipos de nós. Cada tipo tem uma restrição de unicidade para o campo `id`.
- `AMIGO_DE` liga dois usuários. Cada amizade é gravada uma vez e consultada nos dois sentidos.
- `COMPROU` aponta do usuário para o produto. Cada aresta indica que aquele usuário comprou aquele produto pelo menos uma vez.

Com o Neo4j local em execução, abra um terminal na pasta deste README. Os comandos usam o banco e o usuário padrão `neo4j`. Informe a senha da sua instância quando o cliente solicitar.

```bash
cypher-shell -a bolt://localhost:7687 -u neo4j -d neo4j -f neo4j/01-modelo.cypher
cypher-shell -a bolt://localhost:7687 -u neo4j -d neo4j -f neo4j/02-amigos-de-amigos.cypher
cypher-shell -a bolt://localhost:7687 -u neo4j -d neo4j -f neo4j/03-recomendacoes.cypher
```

O primeiro script carrega sete usuários, quatro produtos, sete amizades e 14 relações de compra. O uso de `MERGE` permite executar a carga novamente sem duplicar os exemplos.

| Consulta | Resultado esperado |
| --- | --- |
| Quem está a dois saltos de amizade de Ana e comprou a bermuda `BER-001`? | Diego por dois amigos em comum e Elisa por um. |
| O que compraram os usuários que têm compras em comum com Ana? | `BER-001` por 3 usuários, `BLU-001` por 2 e `MEI-001` por 1. |

Na primeira consulta, Bruno e Carla ficam fora porque já são amigos diretos de Ana. Gabriela está a três saltos e também fica fora. Diego aparece uma vez, com dois amigos em comum. Na segunda consulta, cada comprador contribui uma vez por sugestão, e os produtos já comprados por Ana são excluídos. [Padrões de caminho em Cypher](https://neo4j.com/docs/cypher-manual/current/patterns/fixed-length-paths/).

## Cache do carrinho

O padrão de chaves é `cart:user:{id}` para usuários autenticados e `cart:session:{id}` para visitantes. Cada chave aponta para um hash em que o campo é o ID do produto e o valor é a quantidade. Por exemplo, `cart:user:u1` tem o campo `BER-001` com quantidade `2`.

Com uma instância de testes do Redis em execução na porta padrão 6379, rode no Bash:

```bash
redis-cli -e < redis/01-carrinho.redis
redis-cli -e < redis/02-abandono.redis
sleep 6
redis-cli TTL cart:session:demo-abandono
redis-cli -e < redis/03-checkout.redis
```

- **Adicionar e ler.** `HSET` grava as quantidades e `HGETALL` lê todos os itens. A atualização e o TTL de 24 horas são enviados juntos em uma transação `MULTI`/`EXEC`. Nesta demonstração, uma nova atualização reinicia o prazo.
- **Abandono.** O segundo script cria um carrinho de sessão com prazo de cinco segundos. Depois da espera, `TTL` retorna `-2`, indicando que a chave expirou. [Documentação de `EXPIRE`](https://redis.io/docs/latest/commands/expire/) e [de `TTL`](https://redis.io/docs/latest/commands/ttl/).
- **Checkout.** Depois que o pedido é confirmado e gravado no banco principal, execute `DEL` para invalidar a chave do carrinho finalizado. O primeiro `DEL` retorna `1` se removeu a chave e `EXISTS` retorna `0` depois da remoção. Se a compra falhar, o carrinho continua disponível até a expiração.

## Reflexão

No Neo4j, uma consulta pode localizar Ana pelo identificador e percorrer diretamente as relações de amizade até chegar aos compradores do produto. Em um modelo relacional, o mesmo percurso precisa combinar a tabela de amizades consigo mesma para os dois saltos e depois juntar as compras. Índices podem tornar a consulta relacional eficiente, especialmente quando o caminho é curto. À medida que o percurso ganha saltos, navegar por relações no grafo facilita expressar a consulta e pode reduzir o trabalho de combinar conjuntos intermediários. A vantagem depende dos dados, dos índices e da densidade das amizades.

Um carrinho recebe leituras e atualizações frequentes enquanto o cliente navega. O Redis mantém esses dados em memória e o hash permite alterar a quantidade de um produto de forma independente. Isso reduz a latência do carrinho e a carga de gravação no banco principal. O TTL libera espaço quando há abandono, e o pedido confirmado fica no banco persistente. [Documentação do comando `HGETALL`](https://redis.io/docs/latest/commands/hgetall/).

## Entrega

Envie o link deste repositório no portal da disciplina até 10 de dezembro de 2026, às 23h59, conforme o enunciado.

# Guia de Teste - ETAPA 4: Tela de Cardápio (Cliente)

## ✅ O que foi implementado

- ✅ `MenuScreen`: Tela principal do cardápio
- ✅ `ProductCard`: Widget de exibição de produto em grid
- ✅ `CategoryFilter`: Filtro de categorias com chips
- ✅ `PromotionBanner`: Carrossel de produtos em destaque
- ✅ `ProductDetailBottomSheet`: Modal de detalhes do produto com adicionais
- ✅ Sistema de busca em tempo real
- ✅ Filtro por categoria
- ✅ Atualização em tempo real via Stream

## 🧪 Como Testar

### Pré-requisitos

1. ✅ Firebase configurado (ETAPA 1)
2. ✅ Autenticação funcionando (ETAPA 2)
3. ✅ Produtos cadastrados no Firestore (ETAPA 3)
4. ✅ Usuário de teste com role `client`

### Teste 1: Visualização do Cardápio

**Passos:**
1. Execute `flutter run`
2. Faça login com usuário cliente
3. Deve abrir a tela de Cardápio automaticamente

**Verificações:**
- ✅ Ver saudação: "Olá, [Nome]! 👋"
- ✅ Ver campo de busca no topo
- ✅ Ver banner de produtos em destaque (se houver)
- ✅ Ver chips de categorias (Todos, Tradicionais, Especiais, etc.)
- ✅ Ver grid de produtos (2 colunas)
- ✅ Produtos disponíveis têm botão "+"
- ✅ Produtos esgotados aparecem com overlay "ESGOTADO"

### Teste 2: Banner de Promoções

**Passos:**
1. No Firestore, certifique-se de ter produtos com `isFeatured: true`
2. Recarregue o app

**Verificações:**
- ✅ Banner aparece no topo (abaixo da busca)
- ✅ Banner pode ser arrastado horizontalmente (carrossel)
- ✅ Badge "EM DESTAQUE" aparece
- ✅ Imagem de fundo do produto
- ✅ Nome e descrição do produto visíveis
- ✅ Clicar no banner abre detalhes do produto

### Teste 3: Filtro por Categoria

**Passos:**
1. Clique no chip "Tradicionais"
2. Observe que apenas produtos da categoria tradicional aparecem
3. Clique em "Especiais"
4. Observe a mudança
5. Clique em "Todos"
6. Todos os produtos voltam a aparecer

**Verificações:**
- ✅ Filtro funciona
- ✅ Chip selecionado fica verde
- ✅ Transição é instantânea (sem loading)
- ✅ Grid atualiza automaticamente

### Teste 4: Busca de Produtos

**Passos:**
1. Digite "amendoim" no campo de busca
2. Observe que apenas produtos com "amendoim" no nome, descrição ou tags aparecem
3. Digite algo que não existe (ex: "xyz")
4. Deve mostrar "Nenhum produto encontrado"
5. Clique no X para limpar
6. Todos os produtos voltam

**Verificações:**
- ✅ Busca funciona em tempo real (conforme digita)
- ✅ Busca é case-insensitive
- ✅ Busca por nome, descrição e tags
- ✅ Mensagem de "não encontrado" aparece
- ✅ Ícone X para limpar funciona

### Teste 5: Detalhes do Produto

**Passos:**
1. Clique em um produto disponível
2. Bottom sheet abre de baixo para cima
3. Ver:
   - Imagem grande
   - Nome e categoria
   - Descrição completa
   - Preço
   - Lista de adicionais (checkboxes)
   - Campo de observações
   - Controle de quantidade (+/-)
   - Botão "Adicionar - R$ X,XX"
4. Marque alguns adicionais
5. Observe que o preço atualiza
6. Aumente a quantidade
7. Preço multiplica corretamente
8. Digite observações
9. Clique em "Adicionar"

**Verificações:**
- ✅ Modal abre suavemente
- ✅ Pode arrastar para baixo para fechar
- ✅ Imagem carrega corretamente
- ✅ Adicionais podem ser selecionados
- ✅ Adicionais indisponíveis aparecem desabilitados
- ✅ Preço atualiza em tempo real
- ✅ Quantidade +/- funciona
- ✅ Botão "Adicionar" fecha o modal
- ✅ SnackBar aparece confirmando adição

### Teste 6: Pull to Refresh

**Passos:**
1. Na tela de Cardápio, arraste para baixo
2. Indicador de loading aparece
3. Produtos recarregam

**Verificações:**
- ✅ Pull to refresh funciona
- ✅ Loading indicator aparece
- ✅ Produtos atualizam

### Teste 7: Atualização em Tempo Real

**Passos:**
1. Abra o app em um dispositivo
2. Abra o Firebase Console no computador
3. No Firestore, edite um produto (mude o nome ou preço)
4. Observe o app

**Verificações:**
- ✅ Produto atualiza automaticamente no app
- ✅ Não precisa recarregar manualmente

### Teste 8: Estados Vazios e Erros

**Passos:**
1. **Estado vazio**: Remova todos os produtos do Firestore (temporariamente)
   - Deve mostrar "Nenhum produto disponível"
2. **Busca sem resultado**: Digite algo que não existe
   - Deve mostrar "Nenhum produto encontrado"
3. **Sem produtos em destaque**: Remova `isFeatured` de todos
   - Banner não deve aparecer

**Verificações:**
- ✅ Mensagens de estado vazio são claras
- ✅ Ícones apropriados aparecem
- ✅ Não há crashes ou erros

## 🎨 Design e UX

### Visual
- ✅ Tema verde do Guaraná aplicado
- ✅ Cards com sombra e bordas arredondadas
- ✅ Imagens com placeholder e erro tratados
- ✅ Badges de destaque em amarelo
- ✅ Overlay preto em produtos esgotados

### Responsividade
- ✅ Grid de 2 colunas
- ✅ Cards se adaptam ao tamanho da tela
- ✅ Modal ocupa 90% da altura da tela
- ✅ Scrollable quando há muitos produtos

### Performance
- ✅ Imagens em cache (`cached_network_image`)
- ✅ Lazy loading de produtos
- ✅ Filtros não recarregam dados do Firestore

## 🐛 Problemas Comuns

### Banner não aparece
**Solução**: Certifique-se de ter produtos com `isFeatured: true` e `isAvailable: true`

### Imagens não carregam
**Solução**: 
1. Verifique URLs das imagens
2. Use URLs de placeholder (ex: placeholder.co)
3. Verifique permissões do Storage

### Produtos não aparecem
**Solução**:
1. Verifique se `companyId` dos produtos bate com o do usuário
2. Verifique conexão com Firestore
3. Veja logs no console

### Carrinho não funciona
**Normal**: Carrinho será implementado na ETAPA 5

## ✅ Critério de Sucesso

Para considerar a Etapa 4 concluída:

- [x] Cardápio carrega e exibe produtos
- [x] Filtros de categoria funcionam
- [x] Busca filtra em tempo real
- [x] Modal de detalhes abre e mostra todas as informações
- [x] Produtos indisponíveis aparecem esmaecidos
- [x] UI segue Material 3 (verde guaraná)
- [x] Pull to refresh funciona
- [x] Stream atualiza em tempo real
- [x] Estados vazios têm mensagens apropriadas

## 🎯 Próxima Etapa

Após confirmar que tudo está funcionando:
- **ETAPA 5**: Implementar sistema de carrinho e criação de pedidos

Na ETAPA 5, o botão "Adicionar ao Carrinho" vai realmente adicionar produtos ao carrinho, e você poderá finalizar pedidos.

---

**Parabéns!** Você completou a tela de cardápio do cliente. A interface está bonita e funcional! 🎉

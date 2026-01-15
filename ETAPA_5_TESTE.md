# Guia de Teste - ETAPA 5: Sistema de Carrinho e Pedidos

## ✅ O que foi implementado

- ✅ Models: `OrderModel`, `OrderItem`, `OrderStatus`, `PaymentMethod`
- ✅ Repository: `OrdersRepository` + Implementação
- ✅ Provider: `cartProvider` (gerenciamento completo do carrinho local)
- ✅ Tela: `CartScreen` (tela completa com resumo e checkout)
- ✅ Widgets: `CartItemCard`, `PaymentMethodSelector`
- ✅ Integração com `MenuScreen` (badge do carrinho, botão adicionar funciona)
- ✅ Lógica de cálculos (subtotal, taxa de entrega, total)
- ✅ Finalização de pedido no Firestore
- ✅ Suporte a múltiplas formas de pagamento

## 🧪 Como Testar

### Teste 1: Adicionar Produtos ao Carrinho

**Passos:**
1. Execute `flutter run` e faça login
2. Na tela de Cardápio, clique em um produto
3. Modal de detalhes abre
4. Selecione alguns adicionais (ex: Leite Ninho)
5. Digite observações (ex: "Bem gelado")
6. Aumente a quantidade para 2
7. Clique em "Adicionar"

**Verificações:**
- ✅ Modal fecha
- ✅ SnackBar aparece: "[Nome do produto] adicionado ao carrinho!"
- ✅ Badge vermelho aparece no ícone do carrinho no AppBar
- ✅ Badge mostra a quantidade correta (2)

### Teste 2: Visualizar Carrinho

**Passos:**
1. Clique no ícone do carrinho no AppBar
2. Tela do carrinho abre

**Verificações:**
- ✅ Item adicionado aparece na lista
- ✅ Imagem do produto carrega
- ✅ Nome do produto está correto
- ✅ Adicionais aparecem: "Adicionais: Leite Ninho"
- ✅ Observações aparecem: "Obs: Bem gelado"
- ✅ Quantidade está correta (2)
- ✅ Preço total do item está correto (produto + adicionais) x quantidade
- ✅ Subtotal, Taxa de entrega e Total aparecem no resumo

### Teste 3: Manipular Quantidade no Carrinho

**Passos:**
1. No carrinho, clique no botão "+" do item
2. Quantidade aumenta para 3
3. Preço atualiza automaticamente
4. Clique no botão "-"
5. Quantidade diminui para 2

**Verificações:**
- ✅ Quantidade atualiza em tempo real
- ✅ Preço do item atualiza
- ✅ Subtotal e Total atualizam
- ✅ Badge no AppBar atualiza

### Teste 4: Remover Item do Carrinho

**Passos:**
1. No carrinho, clique no botão "-" até a quantidade chegar a 1
2. Clique no botão "-" novamente
3. Item deve ser removido

**Verificações:**
- ✅ Ícone muda para lixeira (delete) quando quantidade é 1
- ✅ Item é removido da lista
- ✅ Totais atualizam
- ✅ Badge do carrinho atualiza ou desaparece se vazio

### Teste 5: Adicionar Múltiplos Produtos

**Passos:**
1. Volte para o Cardápio
2. Adicione produto A (1x, sem adicionais)
3. Adicione produto B (2x, com adicionais)
4. Adicione produto A novamente (1x, COM adicionais)

**Verificações:**
- ✅ Badge mostra quantidade total de itens
- ✅ No carrinho, produto A aparece 2 vezes (uma vez sem adicionais, outra com)
- ✅ Produto B aparece 1 vez
- ✅ Totais calculados corretamente

### Teste 6: Mesmo Produto com Mesmos Adicionais

**Passos:**
1. Adicione produto A (1x, com Leite Ninho)
2. Adicione produto A novamente (1x, com Leite Ninho)

**Verificações:**
- ✅ NO carrinho, produto A aparece 1 vez com quantidade 2
- ✅ Não duplica o item

### Teste 7: Limpar Carrinho

**Passos:**
1. Com itens no carrinho, clique no ícone de lixeira no AppBar da tela do carrinho
2. Dialog de confirmação aparece
3. Clique em "Limpar"

**Verificações:**
- ✅ Dialog aparece
- ✅ Todos os itens são removidos
- ✅ Mensagem "Seu carrinho está vazio" aparece
- ✅ Badge desaparece do AppBar

### Teste 8: Finalizar Pedido

**Passos:**
1. Adicione alguns produtos ao carrinho
2. Abra o carrinho
3. Preencha "Número da Mesa": `5`
4. Preencha "Observações": `Entrega rápida por favor`
5. Selecione forma de pagamento: `PIX`
6. Clique em "Enviar Pedido"

**Verificações:**
- ✅ Loading overlay aparece: "Enviando pedido..."
- ✅ Pedido é criado no Firestore (veja no Firebase Console)
- ✅ SnackBar verde aparece: "Pedido enviado com sucesso!"
- ✅ Carrinho é limpo automaticamente
- ✅ Volta para o Cardápio
- ✅ Badge do carrinho desaparece

### Teste 9: Verificar Pedido no Firestore

**Passos:**
1. No Firebase Console, vá em Firestore Database
2. Abra a collection `orders`
3. Veja o pedido recém-criado

**Verificações:**
- ✅ Documento existe
- ✅ `status` é `pending`
- ✅ `companyId` está correto
- ✅ `userId` e `userName` estão corretos
- ✅ `items` é um array com todos os produtos
- ✅ Cada item tem: `productId`, `productName`, `productPrice`, `quantity`, `selectedAddOns`, `observations`
- ✅ `subtotal`, `deliveryFee`, `total` estão calculados corretamente
- ✅ `paymentMethod` é `pix`
- ✅ `tableNumber` é `5`
- ✅ `observations` contém o texto digitado
- ✅ `createdAt` tem timestamp

### Teste 10: Validações

**Passos:**
1. Adicione produtos ao carrinho
2. Abra o carrinho
3. NÃO selecione forma de pagamento
4. Clique em "Enviar Pedido"

**Verificações:**
- ✅ SnackBar laranja aparece: "Selecione uma forma de pagamento"
- ✅ Pedido não é enviado

### Teste 11: Carrinho Vazio

**Passos:**
1. Com carrinho vazio, clique no ícone do carrinho

**Verificações:**
- ✅ Ícone de carrinho grande (cinza)
- ✅ Mensagem: "Seu carrinho está vazio"
- ✅ Submensagem: "Adicione produtos do cardápio"

## 📊 Estrutura do Pedido no Firestore

```json
{
  "id": "AUTO_GENERATED",
  "companyId": "empresa_teste_001",
  "userId": "USER_UID",
  "userName": "Nome do Cliente",
  "status": "pending",
  "items": [
    {
      "productId": "PRODUCT_ID",
      "productName": "Guaraná Tradicional - 300ml",
      "productPrice": 10.0,
      "productImage": "https://...",
      "quantity": 2,
      "selectedAddOns": ["Leite Ninho", "Paçoca"],
      "addOnsPrice": 3.5,
      "observations": "Bem gelado"
    }
  ],
  "subtotal": 27.0,
  "deliveryFee": 5.0,
  "total": 32.0,
  "paymentMethod": "pix",
  "tableNumber": "5",
  "observations": "Entrega rápida por favor",
  "createdAt": Timestamp,
  "updatedAt": null,
  "completedAt": null
}
```

## 💰 Cálculos

### Item Individual:
```
item_total = (product_price + addOns_total) * quantity
```

### Carrinho:
```
subtotal = soma de todos os item_total
total = subtotal + deliveryFee
```

### Exemplo:
- Produto: R$ 10,00
- Adicionais: R$ 2,00 + R$ 1,50 = R$ 3,50
- Quantidade: 2
- Item Total: (10 + 3.50) x 2 = **R$ 27,00**

- Subtotal: R$ 27,00
- Taxa de entrega: R$ 5,00
- **Total: R$ 32,00**

## 🎨 Design e UX

### Carrinho:
- ✅ Cards de itens com imagem, nome, adicionais, observações
- ✅ Controles +/- responsivos
- ✅ Botão de remover (lixeira) quando quantidade é 1
- ✅ Campos de mesa e observações
- ✅ Seletor de forma de pagamento com ícones
- ✅ Resumo de valores destacado
- ✅ Botão de "Enviar Pedido" grande e verde

### Integração:
- ✅ Badge vermelho no ícone do carrinho
- ✅ Badge atualiza em tempo real
- ✅ Badge desaparece quando carrinho vazio
- ✅ SnackBars informativos

## ✅ Critério de Sucesso

Para considerar a Etapa 5 concluída:

- [x] Adicionar ao carrinho funciona
- [x] Cálculos de preço estão corretos (produto + adicionais) x quantidade
- [x] Remover/alterar quantidade funciona
- [x] Pedido é salvo no Firestore com todos os dados
- [x] Carrinho limpa após envio
- [x] Taxa de entrega é aplicada
- [x] Validação de forma de pagamento funciona
- [x] Badge do carrinho atualiza em tempo real
- [x] UI é limpa e profissional
- [x] Loading states durante envio

## 🐛 Problemas Comuns

### Badge não atualiza
**Solução**: Certifique-se de estar usando Riverpod e que o provider está sendo watched

### Pedido não aparece no Firestore
**Solução**:
1. Verifique autenticação (usuário logado)
2. Verifique permissões do Firestore
3. Veja logs no console

### Cálculos errados
**Solução**: Verifique se os adicionais estão sendo somados corretamente

## 🎯 Próxima Etapa

Após confirmar que tudo está funcionando:
- **ETAPA 6**: Gestão de Cardápio (Admin) - CRUD completo de produtos na interface

Na ETAPA 6, vamos criar a interface para que administradores possam adicionar, editar e deletar produtos, fazer upload de imagens, etc.

---

**Parabéns!** Você completou o sistema de carrinho e pedidos. Clientes podem agora fazer pedidos completos! 🎉

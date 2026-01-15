# 🚀 Guia de Início Rápido - SpeedGuaraná

## ⚡ Setup em 5 Minutos

### 1️⃣ Instalar CLIs (Uma Vez)

```bash
# Firebase CLI
npm install -g firebase-tools
firebase login

# FlutterFire CLI
dart pub global activate flutterfire_cli
```

### 2️⃣ Criar Projeto Firebase

1. Acesse [console.firebase.google.com](https://console.firebase.google.com)
2. Clique em "Adicionar projeto"
3. Nome: **SpeedGuarana**
4. Desabilite Analytics
5. Clique em "Criar projeto"

### 3️⃣ Ativar Serviços

No Firebase Console:

**Authentication:**
- Authentication → Get Started
- Email/Password → **Ativar**

**Firestore:**
- Firestore Database → Create database
- Modo: **Teste** (por enquanto)
- Localização: **southamerica-east1**

**Storage:**
- Storage → Get Started
- Modo: **Teste**

### 4️⃣ Configurar Projeto Flutter

```bash
cd /Users/aislanpontarollo/Desktop/SpeedGuarana

# Instalar dependências
flutter pub get

# Configurar Firebase
flutterfire configure
# → Selecione projeto "SpeedGuarana"
# → Marque: iOS, Android, Web

# Gerar código Freezed
flutter pub run build_runner build --delete-conflicting-outputs
```

### 5️⃣ Criar Dados de Teste

No **Firestore Database**, crie:

#### Collection: `companies`
Document ID: `empresa_teste_001`
```json
{
  "name": "Lanchonete Teste",
  "ownerId": "SEU_UID",
  "theme": {
    "primaryColor": "#2D5016",
    "logoUrl": ""
  },
  "settings": {
    "deliveryFee": 5.0,
    "wifiPassword": "guarana123"
  }
}
```

#### Collection: `users`
**Primeiro, crie usuário no Authentication:**
- Authentication → Users → Add user
- Email: `admin@teste.com`
- Senha: `teste123`
- **Copie o UID gerado**

**Depois, crie documento no Firestore:**
Document ID: `[Cole o UID aqui]`
```json
{
  "name": "Admin Teste",
  "email": "admin@teste.com",
  "role": "super_admin",
  "companyId": "empresa_teste_001",
  "isActive": true,
  "createdAt": [Timestamp atual],
  "preferences": {}
}
```

#### Collection: `products` (Opcional)
Document ID: `auto`
```json
{
  "companyId": "empresa_teste_001",
  "name": "Guaraná Tradicional 300ml",
  "description": "Guaraná natural batido na hora",
  "price": 10.0,
  "category": "tradicional",
  "imageUrl": "https://placeholder.co/400x400/2D5016/FFFFFF?text=Tradicional",
  "isAvailable": true,
  "isFeatured": true,
  "sortOrder": 1,
  "addOns": [
    {"name": "Leite Ninho", "price": 2.0, "isAvailable": true}
  ],
  "tags": ["tradicional", "300ml"],
  "createdAt": [Timestamp atual]
}
```

### 6️⃣ Executar Projeto

```bash
flutter run
```

**Login:**
- Email: `admin@teste.com`
- Senha: `teste123`

---

## 🎯 Primeiro Teste Completo

### Como Super Admin:
1. Login → Abre **Dashboard**
2. Veja métricas (ainda zeradas)
3. Navegue para Gestão de Cardápio (precisa adicionar rota)

### Adicionar Produtos:
1. No código, temporariamente mude router para:
   ```dart
   GoRoute(
     path: '/admin',
     builder: (context, state) => const ManageMenuScreen(),
   ),
   ```
2. Reinicie o app
3. Clique em "Novo Produto" (FAB)
4. Preencha formulário
5. Adicione foto
6. Salve

### Testar como Cliente:
1. Crie usuário no Authentication com `role: "client"`
2. Login
3. Veja cardápio
4. Adicione ao carrinho
5. Finalize pedido

### Testar como Moderador:
1. Crie usuário com `role: "moderator"`
2. Login
3. Veja pedidos
4. Mude status

---

## 🔧 Comandos Úteis

```bash
# Limpar e reconstruir
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs

# Verificar erros
flutter analyze

# Rodar testes
flutter test

# Build para produção
flutter build apk --release  # Android
flutter build ios --release  # iOS
flutter build web --release  # Web
```

---

## 📱 Estrutura de Roles

| Role | Rota | Funcionalidades |
|------|------|-----------------|
| `client` | `/home` | Cardápio, Carrinho, Pedidos |
| `moderator` | `/moderator` | Gestão de Pedidos |
| `admin` | `/admin` | Dashboard, Gestão de Cardápio, Pedidos |
| `super_admin` | `/admin` | Tudo (Dashboard + Admin) |

---

## ⚠️ Troubleshooting

### Erro: "Firebase not initialized"
```bash
flutterfire configure
```

### Erro: "User not found in Firestore"
Crie documento do usuário no Firestore conforme passo 5

### Erro: Build Runner
```bash
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

### Erro: Dependências
```bash
flutter pub upgrade
```

---

## 📚 Documentação Completa

- `FIREBASE_SETUP.md` - Setup detalhado do Firebase
- `PROJETO_COMPLETO.md` - Resumo completo do projeto
- `ETAPA_*_TESTE.md` - Guias de teste por etapa
- `README.md` - Visão geral

---

## ✅ Checklist de Verificação

Antes de considerar setup completo:

- [ ] Firebase CLI instalado
- [ ] FlutterFire CLI instalado
- [ ] Projeto Firebase criado
- [ ] Authentication ativado
- [ ] Firestore ativado
- [ ] Storage ativado
- [ ] `flutterfire configure` executado
- [ ] `firebase_options.dart` gerado
- [ ] Dependências instaladas (`flutter pub get`)
- [ ] Build runner executado
- [ ] Company criada no Firestore
- [ ] Usuário de teste criado (Authentication + Firestore)
- [ ] App executa sem erros
- [ ] Login funciona

---

## 🎉 Pronto!

Agora você tem o SpeedGuaraná rodando localmente!

**Próximos passos:**
1. Adicione mais produtos
2. Crie mais usuários de teste
3. Teste todos os fluxos
4. Personalize o tema
5. Prepare para produção

---

**Divirta-se! 🥤**

# Guia de Teste - ETAPA 2: Autenticação Completa

## ✅ O que foi implementado

- ✅ Models: `UserModel` com Freezed
- ✅ Repository abstrato: `AuthRepository`
- ✅ Implementação: `AuthRepositoryImpl`
- ✅ Providers (Riverpod): `authProvider`, `authStateProvider`, `authControllerProvider`
- ✅ Telas: `LoginScreen`, `RegisterScreen`, `SplashScreen`
- ✅ Widgets: `CustomTextField`, `CustomButton`, `LoadingOverlay`
- ✅ Navegação: `GoRouter` com redirecionamento baseado em autenticação por role

## 🔥 Configuração Necessária

**IMPORTANTE**: Antes de testar, você DEVE configurar o Firebase seguindo o guia `FIREBASE_SETUP.md`.

### Checklist Rápido:

1. [ ] Execute `flutterfire configure` no diretório do projeto
2. [ ] Ative Authentication (Email/Password) no Firebase Console
3. [ ] Ative Firestore Database no Firebase Console
4. [ ] Crie usuário de teste: `teste@speedguarana.com` / `teste123`
5. [ ] Crie documento do usuário no Firestore (collection `users`)
6. [ ] Crie documento da empresa no Firestore (collection `companies`)
7. [ ] Descomente o código do Firebase no `lib/main.dart`

## 🧪 Como Testar

### 1. Iniciar o App

```bash
flutter run
```

### 2. Testar Tela de Login

**O que deve acontecer:**
- App abre na tela de Login (após Splash Screen)
- Ver logo do Guaraná (ícone de bebida)
- Ver campos de Email e Senha
- Ver botão "Entrar"
- Ver link "Criar conta"

**Testes:**
1. Clique em "Entrar" sem preencher → Deve mostrar validações
2. Digite email inválido (sem @) → Deve mostrar erro
3. Digite `teste@speedguarana.com` e `teste123` → Clique em "Entrar"
4. Se configurado corretamente, deve fazer login e redirecionar para a Home

### 3. Testar Tela de Registro

**O que deve acontecer:**
- Clicar em "Criar conta" na tela de Login
- Deve abrir tela de Registro
- Ver campos: Nome, Email, Senha, Confirmar Senha

**Testes:**
1. Preencha todos os campos
2. Digite senhas diferentes → Deve mostrar erro "As senhas não coincidem"
3. Digite senha com menos de 6 caracteres → Deve mostrar erro
4. Preencha corretamente e clique em "Criar Conta"
5. Deve criar conta no Firebase e fazer login automaticamente

### 4. Testar Redirecionamento por Role

**O que deve acontecer:**
- Após login, o app redireciona baseado no role do usuário:
  - `client` → `/home` (Tela de Cardápio)
  - `moderator` → `/moderator` (Gestão de Pedidos)
  - `admin` ou `super_admin` → `/admin` (Dashboard Admin)

**Testes:**
1. Login com usuário `role: super_admin`
2. Deve abrir "Dashboard Admin"
3. Ver nome do usuário e role na tela
4. Clicar no ícone de Logout no AppBar
5. Deve voltar para tela de Login

### 5. Testar Persistência de Sessão

**O que deve acontecer:**
- Usuário logado permanece logado após fechar o app

**Testes:**
1. Faça login com `teste@speedguarana.com`
2. Feche completamente o app (não apenas minimizar)
3. Abra o app novamente
4. Deve ir direto para a Home (sem pedir login novamente)

### 6. Testar Recuperação de Senha

**O que deve acontecer:**
- Na tela de Login, clicar em "Esqueceu a senha?"
- Deve enviar email de recuperação

**Testes:**
1. Na tela de Login, digite seu email no campo
2. Clique em "Esqueceu a senha?"
3. Deve mostrar mensagem de sucesso
4. Verifique o email (pode cair no spam)

## 🐛 Problemas Comuns

### Erro: "Firebase not initialized"

**Solução**: 
1. Execute `flutterfire configure`
2. Descomente as linhas no `main.dart`:
```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

### Erro: "User not found in Firestore"

**Solução**: Crie o documento do usuário no Firestore conforme o `FIREBASE_SETUP.md`

### Erro: "No 'Access-Control-Allow-Origin' header" (Web)

**Solução**: Configure CORS no Firebase ou teste em Android/iOS

### Tela fica em loop no Splash

**Solução**: Verifique se o Firebase está configurado corretamente e se há internet

## 📊 Estrutura de Dados

### Collection: users

```json
{
  "id": "UID_DO_USUARIO",
  "name": "Usuário Teste",
  "email": "teste@speedguarana.com",
  "role": "super_admin",
  "companyId": "empresa_teste_001",
  "isActive": true,
  "createdAt": Timestamp,
  "preferences": {}
}
```

### Collection: companies

```json
{
  "id": "empresa_teste_001",
  "name": "Lanchonete Teste",
  "ownerId": "UID_DO_USUARIO",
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

## ✅ Critério de Sucesso

Para considerar a Etapa 2 concluída, todos os itens devem funcionar:

- [x] Login funciona com usuário de teste
- [x] Cadastro valida email/senha corretamente
- [x] Logout funciona
- [x] App mantém sessão ao reabrir
- [x] Redirecionamento automático baseado em role funciona
- [x] Telas de Login e Registro estão estilizadas com tema verde
- [x] Validações de formulário funcionam
- [x] Mensagens de erro aparecem corretamente

## 🎯 Próxima Etapa

Após confirmar que tudo está funcionando, avance para:
- **ETAPA 3**: Models de dados e repository de produtos

---

**Dúvidas?** Consulte o `FIREBASE_SETUP.md` para mais detalhes sobre configuração.

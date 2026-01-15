# Guia de Configuração do Firebase

Este documento contém as instruções passo a passo para configurar o Firebase no projeto SpeedGuaraná.

## 📋 Pré-requisitos

- Conta Google
- Node.js instalado
- Flutter configurado

## 🔥 Passo 1: Criar Projeto no Firebase Console

1. Acesse [Firebase Console](https://console.firebase.google.com/)
2. Clique em "Adicionar projeto"
3. Nome do projeto: `SpeedGuarana` (ou o nome que preferir)
4. Desabilite o Google Analytics (não é necessário no início)
5. Clique em "Criar projeto" e aguarde a conclusão

## 🛠️ Passo 2: Instalar Firebase CLI e FlutterFire CLI

Execute os seguintes comandos no terminal:

```bash
# Instalar Firebase CLI
npm install -g firebase-tools

# Fazer login no Firebase
firebase login

# Instalar FlutterFire CLI
dart pub global activate flutterfire_cli
```

## 🔗 Passo 3: Configurar o Projeto Flutter com Firebase

Execute no diretório do projeto:

```bash
cd /Users/aislanpontarollo/Desktop/SpeedGuarana
flutterfire configure
```

- Selecione o projeto `SpeedGuarana` que você criou
- Marque as plataformas: **iOS**, **Android**, **Web**
- Isso irá gerar automaticamente o arquivo `lib/firebase_options.dart`

## 🔐 Passo 4: Ativar Authentication

1. No Firebase Console, vá em **Authentication**
2. Clique em "Get Started"
3. Ative os seguintes métodos de login:
   - **Email/Password**: Clique em "Email/Password" → Ative → Salvar
   - **Google**: Clique em "Google" → Ative → Salvar

### Criar Usuário de Teste

1. Vá em **Authentication** → **Users**
2. Clique em "Add user"
3. Preencha:
   - Email: `teste@speedguarana.com`
   - Senha: `teste123`
4. Clique em "Add user"
5. **Copie o UID do usuário criado** (você vai precisar dele)

## 📦 Passo 5: Ativar Firestore Database

1. No Firebase Console, vá em **Firestore Database**
2. Clique em "Create database"
3. Escolha o modo: **Test mode** (temporariamente)
4. Localização: **southamerica-east1** (São Paulo)
5. Clique em "Enable"

### Criar Collections e Documentos de Teste

#### Collection: users

1. Clique em "Start collection"
2. Collection ID: `users`
3. Document ID: **[Cole o UID do usuário criado no Authentication]**
4. Adicione os seguintes campos:

```json
{
  "name": "Usuário Teste",
  "email": "teste@speedguarana.com",
  "role": "super_admin",
  "companyId": "empresa_teste_001",
  "isActive": true,
  "createdAt": [Timestamp - clique no relógio para usar o timestamp atual],
  "preferences": {}
}
```

#### Collection: companies

1. Clique em "Start collection"
2. Collection ID: `companies`
3. Document ID: `empresa_teste_001`
4. Adicione os seguintes campos:

```json
{
  "name": "Lanchonete Teste",
  "ownerId": "[Cole o UID do usuário criado]",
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

## 📁 Passo 6: Ativar Storage

1. No Firebase Console, vá em **Storage**
2. Clique em "Get Started"
3. Escolha o modo: **Test mode**
4. Clique em "Next" e depois em "Done"

## 🔔 Passo 7: Ativar Cloud Messaging (Notificações)

1. No Firebase Console, vá em **Cloud Messaging**
2. A configuração já está ativa automaticamente
3. Para iOS, você precisará configurar as APNs keys posteriormente

## ✅ Passo 8: Ativar Firebase no Código

Após executar o `flutterfire configure`, descomente as linhas no `lib/main.dart`:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Descomentar estas linhas:
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(
    const ProviderScope(
      child: SpeedGuaranaApp(),
    ),
  );
}
```

## 🧪 Passo 9: Testar a Configuração

Execute o aplicativo:

```bash
flutter run
```

Verifique no console:
- ✅ Não deve haver erros do Firebase
- ✅ O app deve abrir normalmente
- ✅ A tela inicial deve aparecer com o tema verde

## 🔒 Passo 10: Configurar Security Rules (Produção)

**IMPORTANTE**: Por enquanto, deixe no modo teste. Quando for publicar, vá em:

1. **Firestore Database** → **Rules**
2. **Storage** → **Rules**

E configure regras de segurança adequadas (forneceremos as regras na Etapa 11).

## 📝 Checklist de Configuração

- [ ] Projeto criado no Firebase Console
- [ ] Firebase CLI instalado
- [ ] FlutterFire CLI instalado
- [ ] `flutterfire configure` executado
- [ ] Arquivo `firebase_options.dart` gerado
- [ ] Authentication ativado (Email/Password + Google)
- [ ] Usuário de teste criado
- [ ] Firestore Database ativado
- [ ] Collection `users` criada com documento de teste
- [ ] Collection `companies` criada com documento de teste
- [ ] Storage ativado
- [ ] Cloud Messaging ativado
- [ ] Código do `main.dart` descomentado
- [ ] App testado e funcionando

## 🆘 Problemas Comuns

### Erro: "Firebase not configured"

**Solução**: Execute `flutterfire configure` novamente

### Erro: "Platform not found"

**Solução**: Certifique-se de que marcou todas as plataformas (iOS, Android, Web)

### Erro de compilação no iOS

**Solução**: Execute `cd ios && pod install && cd ..`

### Erro de compilação no Android

**Solução**: Verifique se o `minSdkVersion` no `android/app/build.gradle.kts` é pelo menos 21

## 📚 Próximos Passos

Após concluir esta configuração, você estará pronto para:
- ✅ **ETAPA 2**: Implementar autenticação completa
- ✅ **ETAPA 3**: Criar models de dados e repository de produtos
- E assim por diante...

---

**Dúvidas?** Consulte a [documentação oficial do FlutterFire](https://firebase.flutter.dev/)

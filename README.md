# SpeedGuaraná 🥤

Sistema Multi-tenancy para Gestão de Lanchonetes desenvolvido em Flutter.

## 📱 Sobre o Projeto

SpeedGuaraná é um aplicativo SaaS completo para gerenciamento de lanchonetes, com suporte a múltiplas empresas (multi-tenancy), gestão de pedidos em tempo real, cardápio digital e muito mais.

## ✨ Funcionalidades

### Para Clientes
- 📋 Cardápio digital interativo
- 🛒 Carrinho de compras
- 🔍 Busca e filtros de produtos
- 📱 Pedidos em tempo real

### Para Moderadores/Garçons
- 📊 Gestão de pedidos em tempo real
- ✅ Atualização de status de pedidos
- 🔔 Notificações de novos pedidos

### Para Administradores
- 📝 CRUD completo de produtos
- 👥 Gestão de equipe
- 📊 Dashboard financeiro
- 📈 Relatórios e exportação (PDF/Excel)
- ⚙️ Configurações da empresa

## 🚀 Tecnologias

- **Flutter** 3.38.4
- **Firebase** (Auth, Firestore, Storage, Messaging)
- **Riverpod** (Gerenciamento de estado)
- **GoRouter** (Navegação)
- **Freezed** (Models imutáveis)
- **Material 3** (Design)

## 📂 Estrutura do Projeto

```
lib/
├── app/                    # Configuração do app
│   ├── app.dart
│   └── theme/             # Tema customizado
├── core/                  # Core do sistema
│   ├── constants/
│   ├── errors/
│   └── services/
├── features/              # Features por domínio
│   ├── auth/             # Autenticação
│   ├── products/         # Produtos
│   ├── orders/           # Pedidos
│   ├── menu/             # Cardápio
│   ├── cart/             # Carrinho
│   ├── admin/            # Administrativo
│   ├── dashboard/        # Dashboard
│   └── reports/          # Relatórios
└── shared/               # Compartilhado
    ├── models/
    └── widgets/
```

## 🔧 Configuração

### Pré-requisitos

- Flutter SDK 3.38.4 ou superior
- Dart 3.10.3 ou superior
- Conta no Firebase
- Node.js (para Firebase Functions)

### Instalação

1. Clone o repositório:
```bash
git clone https://github.com/seu-usuario/speed_guarana.git
cd speed_guarana
```

2. Instale as dependências:
```bash
flutter pub get
```

3. Configure o Firebase:
```bash
# Instale o Firebase CLI
npm install -g firebase-tools
firebase login

# Instale o FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure o projeto
flutterfire configure
```

4. Ative os serviços no Firebase Console:
   - Authentication (Email/Password e Google)
   - Firestore Database
   - Storage
   - Cloud Messaging

5. Execute o projeto:
```bash
flutter run
```

## 🏗️ Build

### Android
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## 🧪 Testes

```bash
# Testes unitários
flutter test

# Code generation (Models)
flutter pub run build_runner build --delete-conflicting-outputs
```

## 📝 Roadmap

- [x] Setup inicial do projeto
- [ ] Autenticação completa
- [ ] Models e repository de produtos
- [ ] Tela de cardápio (cliente)
- [ ] Sistema de carrinho e pedidos
- [ ] Gestão de cardápio (admin)
- [ ] Gestão de pedidos (moderador)
- [ ] Dashboard financeiro
- [ ] Gestão de equipe
- [ ] Relatórios e exportação
- [ ] Funcionalidades avançadas (offline, notificações, QR codes)

## 🎨 Design

O aplicativo utiliza Material 3 com tema customizado nas cores do Guaraná:
- **Primary**: #2D5016 (Verde escuro)
- **Accent**: #6BA83C (Verde claro)

## 📄 Licença

Este projeto é privado e não está licenciado para uso público.

## 👥 Equipe

Desenvolvido com ❤️ por [Seu Nome]

---

**SpeedGuaraná** - Gestão Inteligente para Lanchonetes 🥤
# speedGuarana

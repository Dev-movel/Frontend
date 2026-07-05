# DoaUTF — Frontend Mobile

Aplicativo Flutter da plataforma **DoaUTF**, que conecta alunos da UTFPR para doação de itens entre si.

---

## Pré-requisitos

| Ferramenta | Versão mínima |
|---|---|
| Flutter SDK | 3.11.4 |
| Dart SDK | incluso no Flutter |
| Android Studio / Xcode | para emuladores |
| Backend DoaUTF rodando | `http://localhost:3000` |

> O cadastro é restrito a e-mails `@alunos.utfpr.edu.br`.

---

## Configuração

### 1. Clone o repositório

```bash
git clone https://github.com/Dev-movel/Frontend-DoaUTF.git
cd Frontend-DoaUTF
```

### 2. Instale as dependências

```bash
flutter pub get
```

### 3. Configure a URL do backend

Por padrão o app aponta para `http://localhost:3000`.

Para usar outro endereço, passe a variável na hora de rodar:

```bash
flutter run --dart-define=API_BASE_URL=http://SEU_IP:3000
```

> Em emuladores Android, use `10.0.2.2` no lugar de `localhost`:
> ```bash
> flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000
> ```

---

## Como rodar

```bash
flutter run
```

Para escolher o dispositivo manualmente:

```bash
flutter devices          # lista dispositivos disponíveis
flutter run -d <id>      # roda no dispositivo escolhido
```

Para build de produção:

```bash
# Android
flutter build apk --dart-define=API_BASE_URL=https://api.seudominio.com

# iOS
flutter build ipa --dart-define=API_BASE_URL=https://api.seudominio.com
```

---

## Dependências principais

| Pacote | Uso |
|---|---|
| `dio` | Requisições HTTP / interceptors |
| `flutter_secure_storage` | Armazenamento seguro de tokens |
| `google_fonts` | Tipografia |
| `image_picker` | Seleção de imagens para doações |
| `web_socket_channel` | Chat em tempo real |
| `intl` | Formatação de datas em pt-BR |
| `flutter_svg` | Ícones SVG |
| `flutter_rating_bar` | Avaliações |

---

## Estrutura do projeto

```
lib/
├── main.dart                  # Entrada do app e configuração de rotas
├── config/
│   └── app_config.dart        # URL da API e flags de ambiente
├── auth/
│   └── services/
│       ├── auth_service.dart  # Login, cadastro, verificação, reset de senha
│       ├── api_client.dart    # Cliente Dio global com interceptors
│       ├── token_storage.dart # Persistência de tokens JWT
│       └── admin_service.dart
├── screens/                   # Telas do app
│   ├── home_screen.dart
│   ├── login_screen.dart
│   ├── signup_screen.dart
│   ├── verify_email_screen.dart
│   ├── forgot_password_screen.dart
│   ├── reset_password_screen.dart
│   ├── dashboard_screen.dart
│   ├── feed_screen.dart
│   ├── create_donation_screen.dart
│   ├── profile_screen.dart
│   ├── tela_mapa.dart
│   ├── chat_screen.dart
│   ├── conversas_screen.dart
│   ├── notificacoes_screen.dart
│   ├── premiacoes_screen.dart
│   ├── agendamento_screen.dart
│   ├── admin_dashboard.dart
│   └── main_shell.dart
├── services/                  # Comunicação com a API
│   ├── doacao_service.dart
│   ├── feed_service.dart
│   ├── chat_service.dart
│   ├── usuario_service.dart
│   ├── solicitacao_service.dart
│   ├── notification_service.dart
│   ├── premios_service.dart
│   ├── denuncia_service.dart
│   ├── avaliacao_service.dart
│   ├── agendamento_service.dart
│   └── mapa_controller.dart
├── widgets/                   # Componentes reutilizáveis
├── models/                    # Modelos de dados
├── theme/                     # Cores e estilos globais
└── routes/
    └── app_routes.dart        # Definição de rotas modais
```

---

## Fluxo de autenticação

1. Usuário acessa a home → clica em **Entrar** ou **Cadastre-se** (abre como modal)
2. No cadastro, preenche dados com e-mail `@alunos.utfpr.edu.br`
3. Recebe código de 6 dígitos por e-mail → verifica na tela de confirmação
4. Após verificação bem-sucedida → redirecionado para a home autenticado
5. Tokens JWT (access + refresh) são armazenados com `flutter_secure_storage`
6. O refresh token é usado automaticamente quando o access token expira

---

## O que o backend precisa expor

| Método | Rota | Descrição |
|---|---|---|
| POST | `/auth/register` | Cadastro de usuário |
| POST | `/auth/verify-email` | Verificação do código OTP |
| POST | `/auth/resend-verification` | Reenvio do código OTP |
| POST | `/auth/login` | Login (retorna `accessToken`, `refreshToken`, `isAdmin`) |
| POST | `/auth/refresh` | Renovação do access token |
| POST | `/auth/forgot-password` | Envio do e-mail de recuperação |
| POST | `/auth/reset-password` | Redefinição da senha via token |
| PATCH | `/auth/change-password` | Alteração de senha autenticado |

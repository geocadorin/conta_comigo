# Conta Comigo

Aplicativo de controle financeiro simples e seguro, desenvolvido em **Flutter** com **GetX** e **Supabase**.

---

## O que já está implementado

### 1. Base, Conectividade e Tema (`lib/core/`)
- **Configuração de ambiente (`EnvConfig`)**: leitura de `SUPABASE_URL` e `SUPABASE_ANON_KEY` via `--dart-define` ou `--dart-define-from-file`.
- **Integração com Supabase (`SupabaseService`)**: inicialização do cliente Supabase e validação das variáveis de ambiente no startup.
- **Monitoramento offline (`ConnectivityService` + `OfflineStatusBanner`)**: detecção de conexão em tempo real com banner de aviso no topo das telas e proteção contra envio de dados sem internet.
- **Tratamento de erros (`ErrorMapper`)**: conversão de exceções em mensagens amigáveis para o usuário.
- **Tema e formatação**: paleta de cores própria (`AppColors`), tipografia com `google_fonts` (`AppTheme`), formatação monetária em Real (`CurrencyFormatter`, `MoneyInputFormatter`) e datas localizadas em `pt_BR` (`DateFormatter`).

### 2. Autenticação (`lib/features/auth/`)
- Login com e-mail e senha via Supabase Auth (`LoginPage`, `AuthController`, `AuthRepository`).
- Controle de sessão reativo (redirecionamento automático para `/login` em caso de `signedOut`) e botão de logout na barra superior.

### 3. Navegação Principal (`lib/features/shell/` e `lib/routes/`)
- Rotas nomeadas com GetX (`/login`, `/app`, `/debts/new`, `/debts/detail`).
- `ShellPage` com barra de navegação inferior (`NavigationBar`) dividida em 4 abas: **Início**, **Entradas**, **Dívidas** e **Caixa**.

### 4. Gestão de Dívidas (`lib/features/debts/`)
- **Listagem e filtros (`DebtsPage`)**:
  - Resumo do total restante e do plano semanal das dívidas em aberto.
  - Busca por nome do credor ou descrição.
  - Filtros por status: **Todas**, **Não quitadas**, **Atrasadas** e **Quitadas**.
- **Cadastro de dívida (`DebtFormPage`)**:
  - Registro de credor, descrição, data da dívida, valor original em centavos, plano semanal opcional, dia da semana combinado e próxima data de vencimento.
- **Detalhes, pagamentos e estornos (`DebtDetailPage`)**:
  - Cálculo automático de total líquido pago, saldo restante, percentual de progresso e status (`pendente`, `parcialmentePaga`, `quitada`).
  - Alertas de vencimento (`noPrazo`, `venceEmBreve`, `atrasado`, `semPrazo`, `concluida`).
  - Registro de pagamentos com forma de pagamento, observações e opção de avançar o próximo vencimento.
  - Estorno de pagamentos registrados.

### 5. Banco de Dados (`../supabase/migrations/`)
- Scripts SQL versionados para schema (`001_schema.sql`), políticas de segurança RLS (`002_rls_policies.sql`) e funções RPC (`003_rpc_functions.sql`).

---

## Próximos Blocos (Placeholders no `ShellPage`)

As seguintes abas já possuem estrutura de navegação e estão marcadas para implementação nos próximos blocos:
- **Entradas do Salão** — Bloco 3
- **Início (Painel)** — Bloco 4
- **Meu Caixa e Mais** — Bloco 4

---

## Stack Tecnológica

- **Flutter** (Dart SDK `^3.14.0`)
- **Gerenciamento de estado e rotas**: `get` (`^4.7.2`)
- **Backend / Auth / Banco**: `supabase_flutter` (`^2.8.0`)
- **Formatação e gráficos**: `intl`, `fl_chart`, `google_fonts`
- **Conectividade, armazenamento e logs**: `connectivity_plus`, `flutter_secure_storage`, `logger`
- **Testes e lint**: `flutter_test`, `mocktail`, `flutter_lints`

---

## Estrutura de Pastas

```text
conta_comigo/
├── lib/
│   ├── core/
│   │   ├── config/        # EnvConfig (--dart-define)
│   │   ├── constants/     # AppColors
│   │   ├── errors/        # ErrorMapper
│   │   ├── services/      # ConnectivityService, SupabaseService
│   │   ├── theme/         # AppTheme
│   │   ├── utils/         # Formatadores de moeda e data
│   │   └── widgets/       # OfflineStatusBanner
│   ├── features/
│   │   ├── auth/          # Login, sessão e repositório Auth
│   │   ├── debts/         # Modelos, repositório, controller e páginas de dívidas
│   │   └── shell/         # ShellPage com NavigationBar
│   ├── routes/            # AppRoutes e AppPages
│   ├── app.dart
│   └── main.dart
├── test/
├── env.json               # Variáveis locais (ignorado no .gitignore)
└── pubspec.yaml
```

---

## Como Executar

1. **Configure as variáveis de ambiente** criando o arquivo `env.json` na raiz de `conta_comigo/` (já incluído no `.gitignore`):

```json
{
  "SUPABASE_URL": "https://sua-url.supabase.co",
  "SUPABASE_ANON_KEY": "sua-anon-key"
}
```

2. **Instale as dependências**:

```bash
flutter pub get
```

3. **Execute o aplicativo** (ex.: no Chrome):

```bash
flutter run -d chrome --dart-define-from-file=env.json
```

4. **Análise estática e testes**:

```bash
flutter analyze
flutter test
```

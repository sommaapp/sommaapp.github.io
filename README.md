# Somma — Backend v1

PWA de apoio colaborativo com integração ao Supabase para contas, pedidos, contribuições **simuladas**, histórico e notificações. Implementação e QA concluídas e revisadas em 22/12/2026. **A publicação oficial desta revisão depende da decisão registrada em [docs/LANCAMENTO.md](docs/LANCAMENTO.md)** (piloto oficial com contribuições simuladas × projeto futuro com dinheiro real).

**Não processa dinheiro real.** Não há Pix, carteira, repasse ou cobrança. Os usuários precisam de cadastro real no Supabase; dados e senhas da demonstração local não são importados.

## Preparação

1. Conferir o projeto e os checkpoints em [docs/SETUP_BACKEND_V1.md](docs/SETUP_BACKEND_V1.md).
2. Em `config.js`, usar somente a URL do projeto e a chave pública publishable. Nunca incluir `service_role`, senha de banco ou token administrativo.
3. Site URL salvo como `https://sommaapp.github.io/`; o preview Vercel usado na validação real também consta na allowlist de redirects e deve ser removido quando descontinuado. Custom SMTP da Brevo e os modelos de confirmação e recuperação foram salvos, conferidos e validados com envio real no piloto. Manter a confirmação de e-mail ativa.
4. Para abrir localmente, servir a raiz por HTTP, por exemplo `python3 -m http.server 8080 --bind 127.0.0.1`, e acessar `http://localhost:8080/`.

## Dependências e verificação

Com Node.js 22 ou superior:

```bash
npm ci --prefix tooling --ignore-scripts --no-audit --no-fund
npm --prefix tooling run vendor:check
npm --prefix tooling run test:logic
npm --prefix tooling run test:browser
```

O SDK Supabase é distribuído em `vendor/`, fixado em **2.118.0**, acompanhado de licença, avisos e proveniência. `vendor:sync` reproduz essa cópia a partir do pacote oficial. Os testes de navegador usam Playwright **1.62.1** e aceitam `SOMMA_CHROMIUM_EXECUTABLE`; consulte o guia técnico para execução e limites.

## Estado da validação

O banco tem quatro migrações aplicadas, Security Advisor sem avisos e **56/56 verificações SQL sequenciais aprovadas**, com rollback dos dados de teste. Frontend, após a revisão de 22/12/2026: **20/20 testes de lógica e 20/20 testes Chromium**, zero exceções JavaScript e layouts móveis/desktop inspecionados. O CI em `.github/workflows/ci.yml` repete essas verificações em push na `main` e em pull requests.

Já validados em ambiente real (detalhes e limites em [docs/SETUP_BACKEND_V1.md](docs/SETUP_BACKEND_V1.md)): cadastro com confirmação por e-mail, login, recuperação de senha, SMTP Brevo do piloto, 3 sessões simultâneas com sincronização de perfil e PWA instalada com abertura offline em PC/Chrome e iPhone. **Android/Chrome físico continua sem teste** por indisponibilidade de dispositivo.

A revisão de 22/12/2026 adicionou denúncia de pedido na interface (a tabela `reports` já existia), retorno de e-mails de Auth por ambiente, CSP, metadados de publicação e CI. O checklist de lançamento — incluindo termos/privacidade, moderação das denúncias e a decisão entre piloto simulado e dinheiro real — está em [docs/LANCAMENTO.md](docs/LANCAMENTO.md).

As políticas RLS e as regras de limites, privacidade, prazo, idempotência e taxa devem permanecer no servidor. A confirmação de e-mail não equivale à verificação de identidade.

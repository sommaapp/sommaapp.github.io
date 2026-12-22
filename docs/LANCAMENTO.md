# Somma — revisão e lançamento

Revisão realizada em 22/12/2026 sobre o pacote `sommaapp.github.io-main.zip`.

## O que foi verificado nesta revisão

- Estrutura: PWA estática (HTML/CSS/JavaScript sem build) + Supabase (Auth, Postgres, RLS) + GitHub Pages. Sem Pix ou qualquer movimentação de dinheiro real.
- Sintaxe de `app.js`, `backend.js`, `config.js`, `sw.js` e dos testes: OK.
- Testes de lógica/API: **20/20** (eram 18; +2 do fluxo de denúncia).
- Testes de navegador (Chromium, SDK Supabase real, API interceptada com fixtures): **20/20** (eram 19; +1 do fluxo de denúncia). Zero exceções JavaScript.
- SDK vendorizado: `vendor:check` OK — Supabase JS 2.118.0, 218.252 bytes, SHA-256 confere com o documentado.
- Ícones PWA 192×192 e 512×512 conferidos; JSONs válidos.
- Site público `https://sommaapp.github.io/` conferido em leitura: tela de acesso carrega, aviso de fase de testes/contribuições simuladas visível, sem erro nem carregamento travado. Nenhum login ou cadastro foi tentado nesta revisão.
- Nenhuma chave secreta/`service_role` no frontend; apenas URL do projeto e chave publishable, como esperado.

Os testes automatizados **não** criam contas reais, não enviam e-mails e não alteram o Supabase. Eles não substituem os testes reais já registrados em [SETUP_BACKEND_V1.md](SETUP_BACKEND_V1.md) (Auth de ponta a ponta, SMTP do piloto, 3 sessões simultâneas, PWA em PC/iPhone, 56/56 verificações SQL com rollback).

## Correções e melhorias aplicadas nesta revisão

1. **Denúncia de pedido na interface.** A tabela `reports` e suas regras já existiam no banco, mas não havia como denunciar pela tela. Agora o detalhe de um pedido de outra pessoa tem **Denunciar este pedido**, com motivo, detalhes opcionais, bloqueio de denúncia duplicada em aberto e mensagens claras. Não exige migração nova.
2. **Retorno de e-mails de Auth por ambiente.** Cadastro, recuperação e reenvio agora retornam para a origem onde a pessoa está (produção ou preview autorizado), em vez de sempre para a URL de produção. O Supabase continua rejeitando retornos fora da allowlist.
3. **CSP no `index.html`.** Como o GitHub Pages não permite cabeçalhos personalizados, uma Content-Security-Policy limita scripts ao próprio site e conexões ao próprio site + projeto Supabase configurado. Se a URL do Supabase mudar, atualizar `connect-src` junto com `config.js`.
4. **Metadados de publicação.** Descrição, favicon, Open Graph e manifest completo (`id`, `lang`, `description`, `purpose` dos ícones).
5. **Acessibilidade.** Barras de progresso com `role="progressbar"` e valores; botões de valor com `aria-pressed`.
6. **Cache da PWA.** Assets versionados como `?v=release1` e cache do service worker `somma-app-release-v1.2`, para a atualização chegar a quem já instalou.
7. **CI no GitHub.** `.github/workflows/ci.yml` roda `vendor:check`, testes de lógica e testes de navegador em push na `main` e em pull requests, com permissões mínimas (`contents: read`).
8. **Documentação reconciliada.** README atualizado com o estado validado depois de outubro; documentos históricos ganharam nota de revisão apontando para cá e para o guia técnico.

## Decisão que define o lançamento

O projeto está tecnicamente pronto para publicar **como piloto oficial com contribuições simuladas**. Isso é diferente de sair da fase de testes com dinheiro real:

- **Opção A — piloto oficial simulado:** publicar esta revisão na `main`/GitHub Pages mantendo todos os avisos de simulação. É o caminho que o código atual sustenta.
- **Opção B — dinheiro real (Pix etc.):** exige um projeto novo de pagamentos: provedor de pagamento autorizado, KYC/verificação de identidade, regras antifraude e de estorno, contabilidade, termos e análise jurídica/regulatória. **Não basta remover os avisos de “fase de testes”** — sem isso, a interface prometeria transferências que o sistema não faz.

Enquanto a Opção B não existir, os textos de simulação devem permanecer.

## Pendências antes de abrir cadastro público amplo (Opção A)

- [ ] **Termos de uso e aviso de privacidade** publicados e linkados na tela de cadastro e no perfil, com responsável pelo tratamento dos dados e canal de contato. Hoje o cadastro só pede ciência da fase de testes.
- [ ] **Canal para direitos do titular** (LGPD): como pedir acesso, correção e exclusão da conta/dados. Não há exclusão de conta na interface; definir processo manual documentado ou implementar via função no servidor.
- [ ] **Rotina de moderação:** quem lê a tabela `reports` no Supabase, com que frequência, e como suspende contas/pedidos (`account_status`/`status`). A denúncia agora chega; falta o processo de resposta.
- [ ] **Remover o preview da allowlist de redirects** do Supabase quando ele for descontinuado, mantendo só `https://sommaapp.github.io/`.
- [ ] **Android/Chrome físico:** ainda não testado (limitação conhecida, não bloqueadora do piloto segundo o guia).
- [ ] **Limites dos planos gratuitos:** Supabase Free e Brevo Free (cota diária de e-mails, remetente sem domínio próprio autenticado). Para uso contínuo, avaliar domínio próprio + remetente autenticado e plano pago conforme volume.
- [ ] **Backup e recuperação:** confirmar rotina de backup do banco no plano atual e quem tem acesso administrativo ao Supabase, Brevo e GitHub (evitar ponto único de falha).
- [ ] **Monitoramento:** acompanhar erros de Auth/e-mail e denúncias nos primeiros dias; registrar data e revisão publicada.

## Publicação (quando aprovada)

1. Revisar o diff desta revisão e abrir/atualizar o PR para a `main`.
2. Aguardar o CI verde.
3. Merge na `main` e conferência do GitHub Pages em `https://sommaapp.github.io/` (tela de acesso, aviso de simulação, instalação PWA e atualização de quem já tinha a versão anterior).
4. Teste real controlado pós-publicação com conta autorizada: cadastro → confirmação → login → pedido → contribuição simulada de outra conta → denúncia → recuperação de senha.
5. Registrar neste documento a data, o commit publicado e o resultado do teste pós-publicação.

Nenhum merge, publicação ou alteração no Supabase/Brevo foi feito nesta revisão — apenas o código local foi corrigido e testado.

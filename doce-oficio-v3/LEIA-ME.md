# Doce Ofício v3 · pedido fechado dentro do site

Site em português, inglês e espanhol, com pedido completo no próprio site, painel da confeiteira e backend.

## Estrutura
```
index.html          site em português
en/index.html       site em inglês
es/index.html       site em espanhol
catalogo.js         produtos, tamanhos, sabores e preços (um arquivo só para os 3 idiomas)
manifest.webmanifest + imagens/icon-*.png   permite "adicionar à tela inicial" no celular
painel/index.html   painel da confeiteira (só em português)
supabase/schema.sql tabelas, segurança e funções do backend
```

## O que o site faz
- **Tamanho e sabor** em cada produto, com preço que muda na hora.
- **Pedido completo no site**: dados, data, horário, entrega ou retirada, observações. Sem conversa de ida e volta no WhatsApp.
- **Regras de confeitaria**: antecedência mínima, datas fechadas e limite de encomendas por dia.
- **Sinal por Pix** (copia e cola) com o valor e o código do pedido. A porcentagem fica em `LOJA.pix.sinal`.
- **Código do pedido** e "Acompanhar pedido" (recebido, confirmado, em produção, pronto, entregue).
- **Telefone internacional**: quem digita com `+` (ex.: +1 415 555 2671) é aceito; sem `+`, o site assume Brasil (55).
- **Painel**: lista os pedidos, muda o status, marca sinal pago, fecha datas e abre o WhatsApp do cliente com a mensagem pronta.
- Se o servidor ficar fora do ar, o cliente ainda consegue enviar o pedido pelo WhatsApp.
- Imagens em WebP, metadados de compartilhamento, `hreflang` entre os idiomas, foco de teclado preso dentro da sacola e do modal, modo escuro.

## Modo demonstração (já funciona, sem configurar nada)
Enquanto `BACKEND.url` estiver vazio, os pedidos ficam salvos no navegador (localStorage). Dá para fazer um pedido no site e vê-lo em `painel/` no mesmo navegador. Serve para mostrar o produto a um cliente. Não serve para uso real.

## Publicar
Copie esta pasta inteira para o repositório `doce-oficio` com o nome `doce-oficio-v3` (ao lado da `doce-oficio-v2`). O GitHub Pages publica em `.../doce-oficio/doce-oficio-v3/`.
Os endereços absolutos de `canonical`, `hreflang` e `og:image` assumem esse caminho. Se publicar em outro lugar, troque `https://guilhermemaia1234.github.io/doce-oficio/doce-oficio-v3/` nos três `index.html`.

## Ligar o backend de verdade (Supabase, plano gratuito)
1. Crie um projeto em supabase.com.
2. **SQL Editor**: cole `supabase/schema.sql` e rode. Ele cria as tabelas, a segurança (RLS), as funções e a tabela de preços já preenchida.
3. **Authentication > Users > Add user**: crie o usuário da confeiteira (e-mail e senha).
4. Em **Authentication > Sign In / Providers**, desative "Allow new users to sign up".
5. No SQL Editor, rode: `insert into public.admins (email) values ('email-da-confeiteira');`
6. **Project Settings > API**: copie a **Project URL** e a chave **anon public**.
7. Cole os dois em `BACKEND = { url, key }` no script de **cada** `index.html` (pt, en, es) e de `painel/index.html`.
8. Em cada `index.html`, no bloco `LOJA`: WhatsApp (`whatsapp`), chave Pix (`pix.chave`, `pix.nome`, `pix.cidade`) e troque `demo:true` por `demo:false`.
9. Limite por dia, antecedência e porcentagem do sinal ficam na tabela `config` do Supabase. Mantenha `sinal_percentual` igual a `LOJA.pix.sinal * 100`.

## Mudar produtos e preços
1. Edite `catalogo.js` (vale para os 3 idiomas).
2. Edite o mesmo preço na tabela `produto_precos` do Supabase (Table Editor). **O servidor cobra o preço dessa tabela**, não o que o site envia. Se os dois ficarem diferentes, o cliente vê um valor no site e o pedido sai com o do banco.
3. Produto novo: use um `id` novo no `catalogo.js` e insira as linhas correspondentes em `produto_precos`. Sem a linha, o servidor recusa o pedido.

## Como a segurança funciona
- A chave `anon` fica visível no código do site, e isso é normal. Ela **não lê nem altera tabelas**: só chama as funções `criar_pedido`, `consultar_pedido` e `datas_indisponiveis`.
- Só quem está logado **e** está na tabela `admins` lê e altera pedidos, preços e datas.
- O servidor **ignora o preço enviado pelo site**: busca nome e preço em `produto_precos`, recalcula o total, e recusa produto ou tamanho que não exista.
- Também aplica antecedência, datas fechadas, limite por dia e no máximo 5 pedidos por número a cada 24 horas.
- O cliente só consulta um pedido com **código + WhatsApp** do pedido.

## Limites desta versão
- **O Pix é estático**: o dinheiro cai direto na conta, mas o site não sabe que foi pago. A confeiteira marca "Sinal pago" no painel. Confirmação automática exige um provedor (Mercado Pago, Asaas, Efí) com webhook.
- **A mensagem de WhatsApp é semiautomática**: o botão "Avisar no WhatsApp" abre a conversa com o texto pronto e ela só aperta enviar. O envio 100% automático exige a API oficial do WhatsApp (conta comercial verificada e modelos aprovados) e uma Edge Function disparada quando o status muda.
- O formulário de **orçamento de festa** continua indo para o WhatsApp.
- O **painel** é só em português.
- Eu testei o site e o painel em navegador (com servidor simulado) e o SQL num Postgres local. **Não testei no Supabase real**, então faça um pedido de teste depois de ligar.

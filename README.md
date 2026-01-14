# IYH - In Your Hands - Gestão de Instrumentos Musicais 🎸

Bem-vindo ao repositório do **IYH - In Your Hands**, uma aplicação web **Flutter** premium para gestão de inventário, orçamentos e contratos musicais. O projeto utiliza **Clean Architecture**, **Riverpod** e **Firebase**.

O sistema está **Online**! 🌐
Acesse: [https://sistema-iyh.web.app/](https://sistema-iyh.web.app/)

## 🚀 Status do Projeto
 
 **Versão Atual:** 2.1 (Janeiro 2026)
 **Estado:** Funcional, Branding Atualizado e Hospedagem Ativa.
 **Plataformas:** Web (Otimizado para Desktop e Mobile).
 
 ### ✅ Funcionalidades Implementadas
 
 - **Branding Premium:** Nova logo e tema "IYH - In Your Hands" consistente em todo o app.
 - **Produtos & Inventário:** 
   - Precificação dinâmica (Custo + Margem).
   - **Exportação CSV/Excel**: Download instantâneo de todo o inventário.
   - **Importação via PDF (Hayamax)**: Interface integrada com análise via IA para extração de dados.
 - **Contratos:** 
   - Template profissional de 16 cláusulas.
   - Geração de PDF com visual jurídico, assinaturas e branding.
 - **Orçamentos:** Fluxo completo com datas de reposição e fechamento, exportação comercial vs analítica.
 - **Pedidos:** Sistema de rastreamento de status (Análise -> Entrega).
 - **Dashboard:** BI integrado com gráficos e Assistente de IA de Negócios.

## 🛠️ To-Do (Próximos Passos)

1. [ ] **Integração de DB para Importação Massiva**: Conectar o retorno da IA do PDF Hayamax com a atualização real no Firestore.
2. [ ] **Links Rápidos nos Pedidos**: Adicionar navegação direta do pedido para o orçamento de origem.
3. [ ] **Gráficos Avançados**: Implementar dashboards de sazonalidade e ticket médio.

## ⚙️ Configuração Local

Para rodar o projeto localmente, você precisará criar o arquivo de segredos:
1. Copie `lib/core/services/secrets.template.dart` para `lib/core/services/secrets.dart`.
2. Adicione sua API Key no arquivo criado.
3. Adicione também o arquivo `google-services.json` em `android/app/` se for utilizar o Firebase.

---

## 🧪 Como Testar as Novas Funções

### 1. Exportação de Dados
- Vá em **Produtos**.
- Clique no menu de **3 pontos** no topo direito.
- Selecione **Exportar CSV/Excel**.
- O download do arquivo `iyh_inventario_...csv` deve iniciar.

### 2. Importação Hayamax (IA)
- No mesmo menu de **3 pontos** em **Produtos**, escolha **Importar PDF Hayamax**.
- Selecione um arquivo PDF.
- O sistema exibirá uma prévia dos dados extraídos pela IA para confirmação.

### 3. Contratos
- Gere um orçamento e depois acesse a aba **Contratos**.
- Clique para imprimir o contrato. Verifique a nova logo e o texto jurídico profissional.

---

*Documentação atualizada em 14/01/2026 por Antigravity AI.*
